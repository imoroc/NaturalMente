package com.naturalmente.naturalmente

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.media.MediaPlayer
import android.media.SoundPool
import android.os.Build
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val vibrador: Vibrator? by lazy {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
    }
    private val ejecutorAudio = Executors.newCachedThreadPool()
    private val cacheSonidos = ConcurrentHashMap<String, ByteArray>()
    private val cacheArchivos = ConcurrentHashMap<String, File>()
    @Volatile
    private var pistaMusica: AudioTrack? = null
    @Volatile
    private var reproductorMusica: MediaPlayer? = null
    @Volatile
    private var musicaActiva: Boolean = false
    @Volatile
    private var volumenMusica: Float = 1f

    // Efectos cortos: se cargan una vez y suenan sin la espera de MediaPlayer.
    // Todo lo de SoundPool ocurre en el hilo principal, donde llega el canal.
    private var poolEfectos: SoundPool? = null
    private val sonidosPool = HashMap<String, Int>()
    private val sonidosCargados = HashSet<Int>()
    private val esperandoCarga = HashMap<Int, () -> Unit>()
    private val flujosEfecto = HashMap<String, Int>()
    private val pistasEfecto = ConcurrentHashMap<String, AudioTrack>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Los botones de Flutter piden el clic del sistema en cada toque. La app
        // ya tiene su propio sonido, que respeta el ajuste y el volumen: sin esto
        // sonarían dos clics, y uno de ellos aunque el sonido esté apagado.
        window.decorView.isSoundEffectsEnabled = false
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "naturalmente/haptica"
        ).setMethodCallHandler { llamada, resultado ->
            if (llamada.method == "acierto") {
                try {
                    resultado.success(vibrarAcierto(llamada.argument<Boolean>("finalDeNivel") == true))
                } catch (_: SecurityException) {
                    resultado.error("vibracion_no_disponible", "Vibración no disponible", null)
                }
            } else {
                resultado.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "naturalmente/audio"
        ).setMethodCallHandler { llamada, resultado ->
            when (llamada.method) {
                "precargarArchivo" -> {
                    val id = llamada.argument<String>("id") ?: "efecto"
                    val bytes = llamada.argument<ByteArray>("bytes")
                    val ext = llamada.argument<String>("ext") ?: "mp3"
                    if (bytes != null && bytes.isNotEmpty()) {
                        sonidoEnPool(id, bytes, ext)
                    }
                    resultado.success(null)
                }
                "reproducirArchivo" -> {
                    val id = llamada.argument<String>("id") ?: "efecto"
                    val bytes = llamada.argument<ByteArray>("bytes")
                    val ext = llamada.argument<String>("ext") ?: "mp3"
                    if (bytes != null && bytes.isNotEmpty()) {
                        reproducirArchivo(id, bytes, ext, volumenDe(llamada.argument("volumen")), cortesDe(llamada.argument("cortar")))
                    }
                    resultado.success(null)
                }
                "iniciarMusicaArchivo" -> {
                    val bytes = llamada.argument<ByteArray>("bytes")
                    val ext = llamada.argument<String>("ext") ?: "mp3"
                    volumenMusica = volumenDe(llamada.argument("volumen"))
                    if (bytes != null && bytes.isNotEmpty()) {
                        iniciarMusicaArchivo(bytes, ext)
                    }
                    resultado.success(null)
                }
                "reproducirPcm" -> {
                    val id = llamada.argument<String>("id")
                    val pcmRecibido = llamada.argument<ByteArray>("pcm")
                    val sampleRate = llamada.argument<Int>("sampleRate") ?: 44100
                    val pcm = if (pcmRecibido != null && pcmRecibido.isNotEmpty()) {
                        if (id != null) {
                            cacheSonidos[id] = pcmRecibido
                        }
                        pcmRecibido
                    } else if (id != null) {
                        cacheSonidos[id]
                    } else {
                        null
                    }
                    if (pcm != null && pcm.isNotEmpty()) {
                        reproducirPcm(id ?: "efecto", pcm, sampleRate, volumenDe(llamada.argument("volumen")), cortesDe(llamada.argument("cortar")))
                    }
                    resultado.success(null)
                }
                "iniciarMusicaPcm" -> {
                    val pcm = llamada.argument<ByteArray>("pcm")
                    val sampleRate = llamada.argument<Int>("sampleRate") ?: 44100
                    volumenMusica = volumenDe(llamada.argument("volumen"))
                    if (pcm != null && pcm.isNotEmpty()) {
                        iniciarMusicaPcm(pcm, sampleRate)
                    }
                    resultado.success(null)
                }
                "volumenMusica" -> {
                    volumenMusica = volumenDe(llamada.argument("volumen"))
                    aplicarVolumenMusica()
                    resultado.success(null)
                }
                "detenerMusicaPcm" -> {
                    detenerMusicaPcm()
                    resultado.success(null)
                }
                else -> resultado.notImplemented()
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun vibrarAcierto(finalDeNivel: Boolean): Boolean {
        val motor = vibrador ?: return false
        if (!motor.hasVibrator()) return false
        val tiempos = if (finalDeNivel) longArrayOf(0, 32, 92, 58) else longArrayOf(0, 38)
        val amplitudes = if (finalDeNivel) intArrayOf(0, 140, 0, 210) else intArrayOf(0, 155)
        val atributos = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        // Sustituye un pulso anterior si llegan dos aciertos seguidos.
        motor.cancel()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val efecto = if (motor.hasAmplitudeControl()) {
                VibrationEffect.createWaveform(tiempos, amplitudes, -1)
            } else {
                VibrationEffect.createWaveform(tiempos, -1)
            }
            motor.vibrate(efecto, atributos)
        } else {
            motor.vibrate(tiempos, -1, atributos)
        }
        return true
    }

    private fun volumenDe(valor: Any?): Float =
        ((valor as? Number)?.toFloat() ?: 1f).coerceIn(0f, 1f)

    private fun cortesDe(valor: Any?): List<String> =
        (valor as? List<*>)?.filterIsInstance<String>() ?: emptyList()

    private fun pool(): SoundPool = poolEfectos ?: SoundPool.Builder()
        .setMaxStreams(6)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
        )
        .build()
        .also { nuevo ->
            nuevo.setOnLoadCompleteListener { _, sonido, estado ->
                val pendiente = esperandoCarga.remove(sonido)
                if (estado == 0) {
                    sonidosCargados.add(sonido)
                    pendiente?.invoke()
                }
            }
            poolEfectos = nuevo
        }

    private fun sonidoEnPool(id: String, bytes: ByteArray, ext: String): Int {
        val clave = "$id.$ext"
        sonidosPool[clave]?.let { return it }
        val archivo = cacheArchivos.getOrPut(clave) {
            File(cacheDir, "sonido_$clave").also {
                if (!it.exists() || it.length() != bytes.size.toLong()) it.writeBytes(bytes)
            }
        }
        return pool().load(archivo.absolutePath, 1).also { sonidosPool[clave] = it }
    }

    /// Para los efectos que se nombran y que aún suenen. Así el «ding» del
    /// acierto no se mezcla con el clic del botón que lo provocó.
    private fun cortarEfectos(ids: Collection<String>) {
        for (id in ids) {
            flujosEfecto.remove(id)?.let { poolEfectos?.stop(it) }
            pistasEfecto.remove(id)?.let {
                try {
                    it.pause()
                    it.flush()
                } catch (_: Throwable) {
                }
            }
        }
    }

    private fun reproducirArchivo(
        id: String,
        bytes: ByteArray,
        ext: String,
        volumen: Float,
        cortar: List<String>,
    ) {
        try {
            val sonido = sonidoEnPool(id, bytes, ext)
            val tocar: () -> Unit = {
                cortarEfectos(cortar + id)
                val flujo = pool().play(sonido, volumen, volumen, 1, 0, 1f)
                if (flujo != 0) flujosEfecto[id] = flujo
            }
            if (sonido in sonidosCargados) tocar() else esperandoCarga[sonido] = tocar
        } catch (_: Throwable) {
        }
    }

    @Synchronized
    private fun iniciarMusicaArchivo(bytes: ByteArray, ext: String) {
        musicaActiva = true
        ejecutorAudio.execute {
            synchronized(this) {
                try {
                    reproductorMusica?.let {
                        if (it.isPlaying) return@synchronized
                        it.release()
                    }
                    val archivo = File(cacheDir, "musica_fondo.$ext")
                    if (!archivo.exists() || archivo.length().toInt() != bytes.size) {
                        archivo.writeBytes(bytes)
                    }
                    val mp = MediaPlayer()
                    mp.setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_MEDIA)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build()
                    )
                    mp.setDataSource(archivo.absolutePath)
                    mp.isLooping = true
                    mp.setVolume(0.55f * volumenMusica, 0.55f * volumenMusica)
                    mp.prepare()
                    if (musicaActiva) {
                        mp.start()
                        reproductorMusica = mp
                    } else {
                        mp.release()
                    }
                } catch (_: Throwable) {
                }
            }
        }
    }

    private fun reproducirPcm(
        id: String,
        pcm: ByteArray,
        sampleRate: Int,
        volumen: Float,
        cortar: List<String>,
    ) {
        cortarEfectos(cortar + id)
        ejecutorAudio.execute {
            try {
                val minBuffer = AudioTrack.getMinBufferSize(
                    sampleRate,
                    AudioFormat.CHANNEL_OUT_MONO,
                    AudioFormat.ENCODING_PCM_16BIT
                )
                val tamanoBuffer = if (minBuffer > pcm.size) minBuffer else pcm.size
                val datos = if (tamanoBuffer > pcm.size) pcm.copyOf(tamanoBuffer) else pcm
                val pista = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_MEDIA)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build()
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(sampleRate)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build()
                    )
                    .setBufferSizeInBytes(datos.size)
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .build()
                pista.write(datos, 0, datos.size)
                pista.setVolume(volumen)
                pistasEfecto[id] = pista
                pista.play()
                val duracionMs = (datos.size.toLong() * 500L) / sampleRate.toLong() + 80L
                Thread.sleep(duracionMs)
                pistasEfecto.remove(id, pista)
                pista.stop()
                pista.release()
            } catch (_: Throwable) {
            }
        }
    }

    @Synchronized
    private fun iniciarMusicaPcm(pcm: ByteArray, sampleRate: Int) {
        musicaActiva = true
        ejecutorAudio.execute {
            synchronized(this) {
                try {
                    pistaMusica?.let {
                        if (it.playState == AudioTrack.PLAYSTATE_PLAYING) {
                            return@synchronized
                        }
                        it.release()
                    }
                    val totalFrames = pcm.size / 2
                    val pista = AudioTrack.Builder()
                        .setAudioAttributes(
                            AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_MEDIA)
                                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                                .build()
                        )
                        .setAudioFormat(
                            AudioFormat.Builder()
                                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                                .setSampleRate(sampleRate)
                                .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                                .build()
                        )
                        .setBufferSizeInBytes(pcm.size)
                        .setTransferMode(AudioTrack.MODE_STATIC)
                        .build()
                    pista.write(pcm, 0, pcm.size)
                    pista.setLoopPoints(0, totalFrames, -1)
                    pista.setVolume(0.65f * volumenMusica)
                    if (musicaActiva) {
                        pista.play()
                        pistaMusica = pista
                    } else {
                        pista.release()
                    }
                } catch (_: Throwable) {
                }
            }
        }
    }

    @Synchronized
    private fun aplicarVolumenMusica() {
        try {
            reproductorMusica?.setVolume(0.55f * volumenMusica, 0.55f * volumenMusica)
            pistaMusica?.setVolume(0.65f * volumenMusica)
        } catch (_: Throwable) {
        }
    }

    @Synchronized
    private fun detenerMusicaPcm() {
        musicaActiva = false
        try {
            reproductorMusica?.let {
                if (it.isPlaying) {
                    it.stop()
                }
                it.release()
            }
        } catch (_: Throwable) {
        } finally {
            reproductorMusica = null
        }
        try {
            pistaMusica?.let {
                if (it.playState == AudioTrack.PLAYSTATE_PLAYING) {
                    it.stop()
                }
                it.release()
            }
        } catch (_: Throwable) {
        } finally {
            pistaMusica = null
        }
    }

    override fun onPause() {
        vibrador?.cancel()
        try {
            reproductorMusica?.let {
                if (it.isPlaying) {
                    it.pause()
                }
            }
            pistaMusica?.let {
                if (it.playState == AudioTrack.PLAYSTATE_PLAYING) {
                    it.pause()
                }
            }
        } catch (_: Throwable) {
        }
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        if (musicaActiva) {
            try {
                reproductorMusica?.start()
                pistaMusica?.play()
            } catch (_: Throwable) {
            }
        }
    }

    override fun onDestroy() {
        detenerMusicaPcm()
        poolEfectos?.release()
        poolEfectos = null
        super.onDestroy()
    }
}
