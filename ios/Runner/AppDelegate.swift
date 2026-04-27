import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let configChannelName = "com.neosenth.vihi/app_config"
  private let shareTargetsChannelName = "com.neosenth.vihi/share_targets"
  private let videoExportChannelName = "com.neosenth.vihi/video_export"
  private let videoExportProgressChannelName = "com.neosenth.vihi/video_export_progress"
  private let mediaProcessingChannelName = "com.neosenth.vihi/media_processing"
  private let phoneNumberHintChannelName = "com.neosenth.vihi/phone_number_hint"
  private let videoExportPlugin = VideoExportPlugin()
  private var backgroundTaskId: UIBackgroundTaskIdentifier = .invalid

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
      case "getMapsApiKey":
        let apiKey = (Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String)?
          .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        result(apiKey)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let shareTargetsChannel = FlutterMethodChannel(name: shareTargetsChannelName, binaryMessenger: controller.binaryMessenger)
    shareTargetsChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "getShareTargets":
        result([])
      case "shareTextToTarget":
        result(false)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let phoneNumberHintChannel = FlutterMethodChannel(name: phoneNumberHintChannelName, binaryMessenger: controller.binaryMessenger)
    phoneNumberHintChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "requestPhoneNumberHint":
        result(["status": "unsupported"])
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

    let mediaProcessingChannel = FlutterMethodChannel(name: mediaProcessingChannelName, binaryMessenger: controller.binaryMessenger)
    mediaProcessingChannel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { result(FlutterError(code: "UNAVAILABLE", message: "AppDelegate deallocated", details: nil)); return }
      switch call.method {
      case "acquireWakeLock":
        if self.backgroundTaskId == .invalid {
          self.backgroundTaskId = UIApplication.shared.beginBackgroundTask(withName: "media_processing") { [weak self] in
            if let taskId = self?.backgroundTaskId, taskId != .invalid {
              UIApplication.shared.endBackgroundTask(taskId)
              self?.backgroundTaskId = .invalid
            }
          }
        }
        result(true)
      case "releaseWakeLock":
        if self.backgroundTaskId != .invalid {
          UIApplication.shared.endBackgroundTask(self.backgroundTaskId)
          self.backgroundTaskId = .invalid
        }
        result(true)
      case "updatePhase":
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
