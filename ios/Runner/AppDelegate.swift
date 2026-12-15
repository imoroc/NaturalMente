import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let audio = AudioNatural()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let canal = FlutterMethodChannel(
      name: "naturalmente/audio",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    canal.setMethodCallHandler(audio.atender)
  }
}

/// El mismo canal de archivos que Android y web. La sesión ambiental
/// respeta el interruptor de silencio y la música de otras aplicaciones.
private final class AudioNatural {
  private var efectos: [String: AVAudioPlayer] = [:]
  private var musica: AVAudioPlayer?
  private var configurado = false

  func atender(_ llamada: FlutterMethodCall, resultado: @escaping FlutterResult) {
    let args = llamada.arguments as? [String: Any] ?? [:]
    let volumen = (args["volumen"] as? NSNumber)?.floatValue ?? 1
    do {
      if !configurado {
        try AVAudioSession.sharedInstance().setCategory(.ambient)
        configurado = true
      }
      switch llamada.method {
      case "precargarArchivo", "reproducirArchivo":
        guard let id = args["id"] as? String,
              let bytes = args["bytes"] as? FlutterStandardTypedData else {
          resultado(nil)
          return
        }
        if efectos[id] == nil {
          let nuevo = try AVAudioPlayer(data: bytes.data)
          nuevo.prepareToPlay()
          efectos[id] = nuevo
        }
        if llamada.method == "reproducirArchivo", let efecto = efectos[id] {
          for otro in args["cortar"] as? [String] ?? [] {
            efectos[otro]?.pause()
          }
          efecto.currentTime = 0
          efecto.volume = volumen
          efecto.play()
        }
      case "iniciarMusicaArchivo":
        if let bytes = args["bytes"] as? FlutterStandardTypedData {
          let bucle = try AVAudioPlayer(data: bytes.data)
          bucle.numberOfLoops = -1
          bucle.volume = 0.55 * volumen
          musica = bucle
          bucle.play()
        }
      case "detenerMusicaPcm":
        musica?.stop()
        musica = nil
      case "volumenMusica":
        musica?.volume = 0.55 * volumen
      default:
        resultado(FlutterMethodNotImplemented)
        return
      }
      resultado(nil)
    } catch {
      resultado(FlutterError(code: "audio", message: error.localizedDescription, details: nil))
    }
  }
}
