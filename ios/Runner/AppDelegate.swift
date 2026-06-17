import AVFoundation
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

    configureAudioSession()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Configures the shared audio session and recovers it after interruptions
  /// (phone calls, other audio apps, Siri) and route changes (Bluetooth /
  /// headphones). Without this, an interruption can deactivate the session and
  /// leave AVPlayer (video_player) unable to render — a black screen that only
  /// an app restart clears. `.mixWithOthers` matches the Dart-side
  /// VideoPlayerOptions(mixWithOthers: true).
  private func configureAudioSession() {
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playback, mode: .moviePlayback, options: [.mixWithOthers])
    } catch {
      NSLog("[AppDelegate] AVAudioSession setCategory failed: \(error)")
    }

    let center = NotificationCenter.default
    center.addObserver(
      self,
      selector: #selector(handleAudioSessionInterruption(_:)),
      name: AVAudioSession.interruptionNotification,
      object: session
    )
    center.addObserver(
      self,
      selector: #selector(handleAudioRouteChange(_:)),
      name: AVAudioSession.routeChangeNotification,
      object: session
    )
  }

  @objc private func handleAudioSessionInterruption(_ notification: Notification) {
    guard
      let info = notification.userInfo,
      let rawType = info[AVAudioSessionInterruptionTypeKey] as? UInt,
      let type = AVAudioSession.InterruptionType(rawValue: rawType)
    else { return }

    if type == .ended {
      // Reactivate so AVPlayer pipelines can render again. Dart resumes the
      // actual playback when the surface is visible.
      do {
        try AVAudioSession.sharedInstance().setActive(true)
      } catch {
        NSLog("[AppDelegate] AVAudioSession reactivate failed: \(error)")
      }
    }
  }

  @objc private func handleAudioRouteChange(_ notification: Notification) {
    guard
      let info = notification.userInfo,
      let rawReason = info[AVAudioSessionRouteChangeReasonKey] as? UInt,
      let reason = AVAudioSession.RouteChangeReason(rawValue: rawReason)
    else { return }

    switch reason {
    case .newDeviceAvailable, .oldDeviceUnavailable, .override:
      try? AVAudioSession.sharedInstance().setActive(true)
    default:
      break
    }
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
        result(self.availableShareTargets())
      case "shareTextToTarget":
        let args = call.arguments as? [String: Any]
        let packageName = (args?["packageName"] as? String ?? "")
          .trimmingCharacters(in: .whitespacesAndNewlines)
        let text = (args?["text"] as? String ?? "")
        self.shareText(toPackage: packageName, text: text, result: result)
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

  // MARK: - Share targets
  //
  // iOS does not allow apps to enumerate installed apps or their share
  // extensions (there is no equivalent to Android's queryIntentActivities).
  // Instead we surface a curated set of well-known messaging apps that we can
  // detect via canOpenURL (their schemes are declared in Info.plist's
  // LSApplicationQueriesSchemes) and open with their documented share deep
  // links. Anything not in this list is still reachable through the system
  // share sheet (the "More" button, handled by share_plus on the Dart side).
  private struct IOSShareTarget {
    let packageName: String
    let label: String
    let brandKey: String
    let probeScheme: String
    let shareURLBuilder: (String) -> String
  }

  // packageName values mirror the Android package ids so the Dart-side brand
  // styling (shareTargetVisualSpecFor) matches identically across platforms.
  private func iosShareTargets() -> [IOSShareTarget] {
    return [
      IOSShareTarget(
        packageName: "com.whatsapp",
        label: "WhatsApp",
        brandKey: "whatsapp",
        probeScheme: "whatsapp://app",
        shareURLBuilder: { "whatsapp://send?text=\($0)" }
      ),
      IOSShareTarget(
        packageName: "org.telegram.messenger",
        label: "Telegram",
        brandKey: "telegram",
        probeScheme: "tg://msg",
        shareURLBuilder: { "tg://msg_url?url=\($0)" }
      ),
      IOSShareTarget(
        packageName: "com.facebook.orca",
        label: "Messenger",
        brandKey: "messenger",
        probeScheme: "fb-messenger://",
        shareURLBuilder: { "fb-messenger://share?link=\($0)" }
      ),
      IOSShareTarget(
        packageName: "com.apple.MobileSMS",
        label: "Messages",
        brandKey: "messages",
        probeScheme: "sms://",
        shareURLBuilder: { "sms:&body=\($0)" }
      ),
      IOSShareTarget(
        packageName: "com.twitter.android",
        label: "X",
        brandKey: "x",
        probeScheme: "twitter://app",
        shareURLBuilder: { "twitter://post?message=\($0)" }
      ),
      IOSShareTarget(
        packageName: "com.google.android.gm",
        label: "Gmail",
        brandKey: "gmail",
        probeScheme: "googlegmail://",
        shareURLBuilder: { "googlegmail://co?body=\($0)" }
      ),
    ]
  }

  private func encodeShareText(_ text: String) -> String {
    let allowed = CharacterSet(
      charactersIn:
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    )
    return text.addingPercentEncoding(withAllowedCharacters: allowed) ?? text
  }

  private func availableShareTargets() -> [[String: String]] {
    var targets: [[String: String]] = []
    for target in iosShareTargets() {
      guard let probeURL = URL(string: target.probeScheme) else { continue }
      if UIApplication.shared.canOpenURL(probeURL) {
        targets.append([
          "packageName": target.packageName,
          "label": target.label,
          "brandKey": target.brandKey,
          "iconBase64": "",
        ])
      }
    }
    return targets
  }

  private func shareText(
    toPackage packageName: String,
    text: String,
    result: @escaping FlutterResult
  ) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !packageName.isEmpty, !trimmed.isEmpty,
      let target = iosShareTargets().first(where: { $0.packageName == packageName })
    else {
      result(false)
      return
    }
    let encoded = encodeShareText(trimmed)
    guard let url = URL(string: target.shareURLBuilder(encoded)),
      UIApplication.shared.canOpenURL(url)
    else {
      result(false)
      return
    }
    UIApplication.shared.open(url, options: [:]) { success in
      result(success)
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
