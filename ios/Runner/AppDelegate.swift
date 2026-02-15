import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let configChannelName = "com.neosenth.vihi/app_config"
  private let videoExportChannelName = "com.neosenth.vihi/video_export"
  private let videoExportProgressChannelName = "com.neosenth.vihi/video_export_progress"
  private let videoExportPlugin = VideoExportPlugin()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let apiKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String,
       !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      GMSServices.provideAPIKey(apiKey)
    }
    GeneratedPluginRegistrant.register(with: self)

    guard let controller = window?.rootViewController as? FlutterViewController else {
      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    let configChannel = FlutterMethodChannel(name: configChannelName, binaryMessenger: controller.binaryMessenger)
    configChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "isMapsApiKeyConfigured":
        let apiKey = (Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String)?
          .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        result(apiKey.isEmpty == false)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let videoExportChannel = FlutterMethodChannel(name: videoExportChannelName, binaryMessenger: controller.binaryMessenger)
    videoExportChannel.setMethodCallHandler { [weak self] call, result in
      self?.videoExportPlugin.handleMethodCall(call, result: result)
    }

    let videoExportProgressChannel = FlutterEventChannel(name: videoExportProgressChannelName, binaryMessenger: controller.binaryMessenger)
    videoExportProgressChannel.setStreamHandler(VideoExportProgressStreamHandler(plugin: videoExportPlugin))

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
