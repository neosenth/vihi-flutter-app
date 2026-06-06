import Flutter
import UIKit
import GoogleMaps
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let configChannelName = "com.neosenth.vihi/app_config"
  private let shareTargetsChannelName = "com.neosenth.vihi/share_targets"
  private let videoExportChannelName = "com.neosenth.vihi/video_export"
  private let videoExportProgressChannelName = "com.neosenth.vihi/video_export_progress"
  private let videoThumbnailEventsChannelName = "com.neosenth.vihi/video_thumbnail_events"
  private let mediaProcessingChannelName = "com.neosenth.vihi/media_processing"
  private let phoneNumberHintChannelName = "com.neosenth.vihi/phone_number_hint"
  private let imageCompressionChannelName = "com.neosenth.vihi/image_compression"
  private let videoExportPlugin = VideoExportPlugin()
  private let imageCompressionPlugin = ImageCompressionPlugin()
  private var backgroundTaskId: UIBackgroundTaskIdentifier = .invalid

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let apiKey = mapsApiKey()
    if !apiKey.isEmpty {
      GMSServices.provideAPIKey(apiKey)
    }

    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SelfieCapturePlugin") {
      SelfieCapturePlugin.register(with: registrar)
    }
    configureApplicationChannels(binaryMessenger: engineBridge.applicationRegistrar.messenger())
  }

  private func configureApplicationChannels(binaryMessenger: FlutterBinaryMessenger) {
    let configChannel = FlutterMethodChannel(name: configChannelName, binaryMessenger: binaryMessenger)
    configChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "isMapsApiKeyConfigured":
        let apiKey = self.mapsApiKey()
        result(apiKey.isEmpty == false)
      case "getMapsApiKey":
        result(self.mapsApiKey())
      case "getMapsPlatformHeaders":
        result(self.mapsPlatformHeaders())
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let shareTargetsChannel = FlutterMethodChannel(name: shareTargetsChannelName, binaryMessenger: binaryMessenger)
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

    let phoneNumberHintChannel = FlutterMethodChannel(name: phoneNumberHintChannelName, binaryMessenger: binaryMessenger)
    phoneNumberHintChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "requestPhoneNumberHint":
        result(["status": "unsupported"])
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let videoExportChannel = FlutterMethodChannel(name: videoExportChannelName, binaryMessenger: binaryMessenger)
    videoExportChannel.setMethodCallHandler { [weak self] call, result in
      self?.videoExportPlugin.handleMethodCall(call, result: result)
    }

    let videoExportProgressChannel = FlutterEventChannel(name: videoExportProgressChannelName, binaryMessenger: binaryMessenger)
    videoExportProgressChannel.setStreamHandler(VideoExportProgressStreamHandler(plugin: videoExportPlugin))

    let videoThumbnailEventsChannel = FlutterEventChannel(name: videoThumbnailEventsChannelName, binaryMessenger: binaryMessenger)
    videoThumbnailEventsChannel.setStreamHandler(VideoThumbnailEventsStreamHandler(plugin: videoExportPlugin))

    let imageCompressionChannel = FlutterMethodChannel(name: imageCompressionChannelName, binaryMessenger: binaryMessenger)
    imageCompressionChannel.setMethodCallHandler { [weak self] call, result in
      self?.imageCompressionPlugin.handleMethodCall(call, result: result)
    }

    let mediaProcessingChannel = FlutterMethodChannel(name: mediaProcessingChannelName, binaryMessenger: binaryMessenger)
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
  }

  private func mapsApiKey() -> String {
    for key in ["GMSApiKey", "GMSApiKeyFallback"] {
      let infoPlistKey = (Bundle.main.object(forInfoDictionaryKey: key) as? String)?
        .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      if isUsableMapsApiKey(infoPlistKey) {
        return infoPlistKey
      }
    }
    return bundledDotEnvMapsApiKey()
  }

  private func isUsableMapsApiKey(_ value: String) -> Bool {
    return !value.isEmpty && !value.contains("$(")
  }

  private func mapsPlatformHeaders() -> [String: String] {
    guard let bundleIdentifier = Bundle.main.bundleIdentifier?
      .trimmingCharacters(in: .whitespacesAndNewlines),
      !bundleIdentifier.isEmpty else {
      return [:]
    }
    return ["X-Ios-Bundle-Identifier": bundleIdentifier]
  }

  private func bundledDotEnvMapsApiKey() -> String {
    let envURL = Bundle.main.bundleURL
      .appendingPathComponent("Frameworks/App.framework/flutter_assets/.env")
    guard let contents = try? String(contentsOf: envURL, encoding: .utf8) else {
      return ""
    }

    var valuesByKey: [String: String] = [:]
    for rawLine in contents.components(separatedBy: .newlines) {
      let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
      if line.isEmpty || line.hasPrefix("#") {
        continue
      }

      let parts = line.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
      guard parts.count == 2 else {
        continue
      }
      let key = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
      guard key == "GOOGLE_MAPS_IOS_API_KEY" || key == "GOOGLE_MAPS_API_KEY" else {
        continue
      }

      var value = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
      if value.count >= 2 {
        let first = value.first
        let last = value.last
        if (first == "\"" && last == "\"") || (first == "'" && last == "'") {
          value.removeFirst()
          value.removeLast()
        }
      }
      valuesByKey[key] = value
    }

    for key in ["GOOGLE_MAPS_IOS_API_KEY", "GOOGLE_MAPS_API_KEY"] {
      let value = valuesByKey[key] ?? ""
      if isUsableMapsApiKey(value) {
        return value
      }
    }

    return ""
  }
}
