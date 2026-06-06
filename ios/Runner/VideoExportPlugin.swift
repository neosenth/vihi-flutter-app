import AVFoundation
import CoreImage
import Flutter
import UIKit

private let targetWidth = 1080
private let targetHeight = 1920
private let audioSampleRate: Int = 44100
private let audioChannels: Int = 2
private let aacBitRate: Int = 128_000
private let frameExtractJpegQuality: CGFloat = 0.9

private func emitFlutterEvent(_ sink: FlutterEventSink?, _ payload: Any) {
  guard let sink else { return }
  if Thread.isMainThread {
    sink(payload)
  } else {
    DispatchQueue.main.async {
      sink(payload)
    }
  }
}

private func loadAssetForReading(_ asset: AVURLAsset) -> String? {
  let keys = ["tracks", "duration", "playable", "readable"]
  let semaphore = DispatchSemaphore(value: 0)
  asset.loadValuesAsynchronously(forKeys: keys) {
    semaphore.signal()
  }
  semaphore.wait()

  for key in keys {
    var error: NSError?
    let status = asset.statusOfValue(forKey: key, error: &error)
    switch status {
    case .loaded:
      continue
    case .failed:
      return error?.localizedDescription ?? "Failed to load asset \(key)"
    case .cancelled:
      return "Loading asset \(key) was cancelled"
    default:
      return "Asset \(key) is not ready"
    }
  }

  if !asset.isReadable {
    return "Source asset is not readable"
  }
  if !asset.isPlayable {
    return "Source asset is not playable"
  }
  let seconds = CMTimeGetSeconds(asset.duration)
  if !seconds.isFinite || seconds <= 0 {
    return "Source asset duration is invalid"
  }
  return nil
}

private func writeJpeg(_ cgImage: CGImage, outputPath: String, quality: CGFloat) -> String? {
  guard let jpegData = UIImage(cgImage: cgImage).jpegData(compressionQuality: quality) else {
    try? FileManager.default.removeItem(atPath: outputPath)
    return nil
  }
  do {
    try jpegData.write(to: URL(fileURLWithPath: outputPath))
    return outputPath
  } catch {
    try? FileManager.default.removeItem(atPath: outputPath)
    return nil
  }
}

private func describeNativeError(_ error: Error?, fallback: String) -> String {
  guard let error else { return fallback }
  let nsError = error as NSError
  var parts = [error.localizedDescription]
  parts.append("domain=\(nsError.domain)")
  parts.append("code=\(nsError.code)")
  if !nsError.userInfo.isEmpty {
    let detail = nsError.userInfo
      .map { "\($0.key)=\($0.value)" }
      .joined(separator: ",")
    parts.append("userInfo=\(detail)")
  }
  return parts.joined(separator: " ")
}

private func outputFileExtension(for fileType: AVFileType) -> String {
  switch fileType {
  case .mp4:
    return "mp4"
  case .mov:
    return "mov"
  case .m4v:
    return "m4v"
  default:
    return "mov"
  }
}

private func outputURLForFileType(_ requestedURL: URL, fileType: AVFileType) -> URL {
  let ext = outputFileExtension(for: fileType)
  if requestedURL.pathExtension.lowercased() == ext {
    return requestedURL
  }
  return requestedURL.deletingPathExtension().appendingPathExtension(ext)
}

private func preferredExportFileTypes(from supportedFileTypes: [AVFileType]) -> [AVFileType] {
  let preferred: [AVFileType] = [.mp4, .mov, .m4v]
  var ordered = preferred.filter { supportedFileTypes.contains($0) }
  for fileType in supportedFileTypes where !ordered.contains(fileType) {
    ordered.append(fileType)
  }
  return ordered
}

private func preferredExportPresets(for asset: AVAsset, requiresVideoComposition: Bool) -> [String] {
  let compatible = AVAssetExportSession.exportPresets(compatibleWith: asset)
  let preferred = requiresVideoComposition
    ? [
        AVAssetExportPresetMediumQuality,
        AVAssetExportPresetHighestQuality,
        AVAssetExportPresetLowQuality,
      ]
    : [
        AVAssetExportPresetMediumQuality,
        AVAssetExportPresetPassthrough,
        AVAssetExportPresetHighestQuality,
        AVAssetExportPresetLowQuality,
      ]
  var ordered = preferred.filter { compatible.contains($0) }
  for preset in compatible where !ordered.contains(preset) {
    ordered.append(preset)
  }
  return ordered
}

private struct MediaInspection {
  let path: String
  let fileExists: Bool
  let fileSizeBytes: Int64
  let durationMs: Int?
  let videoTrackCount: Int
  let audioTrackCount: Int
  let audioDurationMs: Int?
  let audioChannels: Int?
  let audioSampleRate: Int?
  let width: Int?
  let height: Int?
  let rotationDegrees: Int?
  let videoMime: String?
  let audioMime: String?
  let error: String?

  var hasAudioTrack: Bool { audioTrackCount > 0 }

  func hasAudioInRange(startMs: Int, endMs: Int) -> Bool {
    if !hasAudioTrack || endMs <= startMs { return false }
    guard let audioDurationMs, audioDurationMs > 0 else { return true }
    return startMs < audioDurationMs && endMs > 0
  }

  func toChannelMap() -> [String: Any] {
    var map: [String: Any] = [
      "path": path,
      "fileExists": fileExists,
      "fileSizeBytes": fileSizeBytes,
      "videoTrackCount": videoTrackCount,
      "audioTrackCount": audioTrackCount,
    ]
    if let durationMs { map["durationMs"] = durationMs }
    if let audioDurationMs { map["audioDurationMs"] = audioDurationMs }
    if let audioChannels { map["audioChannels"] = audioChannels }
    if let audioSampleRate { map["audioSampleRate"] = audioSampleRate }
    if let width { map["width"] = width }
    if let height { map["height"] = height }
    if let rotationDegrees { map["rotationDegrees"] = rotationDegrees }
    if let videoMime { map["videoMime"] = videoMime }
    if let audioMime { map["audioMime"] = audioMime }
    if let error { map["error"] = error }
    return map
  }
}

private func mediaDurationMs(_ time: CMTime) -> Int? {
  let seconds = CMTimeGetSeconds(time)
  guard seconds.isFinite && seconds > 0 else { return nil }
  return Int((seconds * 1000.0).rounded())
}

private func inspectLocalMedia(path: String) -> MediaInspection {
  let url = URL(fileURLWithPath: path)
  let exists = FileManager.default.fileExists(atPath: path)
  let attrs = try? FileManager.default.attributesOfItem(atPath: path)
  let size = (attrs?[.size] as? NSNumber)?.int64Value ?? 0
  guard exists else {
    return MediaInspection(
      path: path,
      fileExists: false,
      fileSizeBytes: 0,
      durationMs: nil,
      videoTrackCount: 0,
      audioTrackCount: 0,
      audioDurationMs: nil,
      audioChannels: nil,
      audioSampleRate: nil,
      width: nil,
      height: nil,
      rotationDegrees: nil,
      videoMime: nil,
      audioMime: nil,
      error: "file_not_found"
    )
  }

  let asset = AVURLAsset(url: url)
  if let loadError = loadAssetForReading(asset) {
    return MediaInspection(
      path: path,
      fileExists: true,
      fileSizeBytes: size,
      durationMs: mediaDurationMs(asset.duration),
      videoTrackCount: 0,
      audioTrackCount: 0,
      audioDurationMs: nil,
      audioChannels: nil,
      audioSampleRate: nil,
      width: nil,
      height: nil,
      rotationDegrees: nil,
      videoMime: nil,
      audioMime: nil,
      error: loadError
    )
  }

  let videoTracks = asset.tracks(withMediaType: .video)
  let audioTracks = asset.tracks(withMediaType: .audio)
  let firstVideo = videoTracks.first
  let firstAudio = audioTracks.first
  let naturalSize = firstVideo?.naturalSize
  let transform = firstVideo?.preferredTransform ?? .identity
  let rotation = Int(round(atan2(transform.b, transform.a) * 180.0 / .pi))
  let normalizedRotation = ((rotation % 360) + 360) % 360
  let audioDescription: CMAudioFormatDescription?
  if let rawAudioDescription = firstAudio?.formatDescriptions.first {
    audioDescription = rawAudioDescription as! CMAudioFormatDescription
  } else {
    audioDescription = nil
  }
  var channels: Int?
  var sampleRate: Int?
  if let audioDescription {
    let basic = CMAudioFormatDescriptionGetStreamBasicDescription(audioDescription)
    if let basic {
      channels = Int(basic.pointee.mChannelsPerFrame)
      sampleRate = Int(basic.pointee.mSampleRate.rounded())
    }
  }

  return MediaInspection(
    path: path,
    fileExists: true,
    fileSizeBytes: size,
    durationMs: mediaDurationMs(asset.duration),
    videoTrackCount: videoTracks.count,
    audioTrackCount: audioTracks.count,
    audioDurationMs: firstAudio.flatMap { mediaDurationMs($0.timeRange.duration) },
    audioChannels: channels,
    audioSampleRate: sampleRate,
    width: naturalSize.map { Int(abs($0.width).rounded()) },
    height: naturalSize.map { Int(abs($0.height).rounded()) },
    rotationDegrees: normalizedRotation,
    videoMime: firstVideo == nil ? nil : "video",
    audioMime: firstAudio == nil ? nil : "audio",
    error: nil
  )
}

private struct ExportSegment {
  let videoPath: String
  let trimStartMs: Int
  let trimEndMs: Int

  var durationMs: Int { max(0, trimEndMs - trimStartMs) }
}

private struct AudioTrackSpec {
  let path: String
  let startMs: Int
  let endMs: Int
  let muted: Bool
  let volume: Float
}

private enum ExportProfile {
  case ultra
  case balanced
  case safe

  static func fromRaw(_ raw: String?) -> ExportProfile {
    switch raw?.lowercased() {
    case "safe": return .safe
    case "balanced": return .balanced
    default: return .ultra
    }
  }

  var outputWidth: Int {
    switch self {
    case .ultra: return 1080
    case .balanced: return 720
    case .safe: return 540
    }
  }

  var outputHeight: Int {
    switch self {
    case .ultra: return 1920
    case .balanced: return 1280
    case .safe: return 960
    }
  }

  var bitrate: Int {
    switch self {
    case .ultra: return 8_000_000
    case .balanced: return 5_000_000
    case .safe: return 2_500_000
    }
  }

  var frameRate: Int {
    switch self {
    case .safe: return 24
    default: return 30
    }
  }
}

/// Standardized export configuration that supersedes ExportProfile.
/// Explicit config fields take precedence; missing fields fall back to ExportProfile.
private struct ExportConfig {
  let outputWidth: Int
  let outputHeight: Int
  let bitrate: Int
  let frameRate: Int
  let speedMultiplier: Float
  let removeAudio: Bool

  var profileLabel: String {
    "\(outputWidth)x\(outputHeight)@\(bitrate / 1000)kbps_\(frameRate)fps_\(speedMultiplier)x"
  }

  static func fromArgs(_ args: [String: Any], fallback profile: ExportProfile) -> ExportConfig {
    let width = (args["configOutputWidth"] as? NSNumber)?.intValue ?? profile.outputWidth
    let height = (args["configOutputHeight"] as? NSNumber)?.intValue ?? profile.outputHeight
    let bitrate = (args["configBitrate"] as? NSNumber)?.intValue ?? profile.bitrate
    let fps = (args["configFrameRate"] as? NSNumber)?.intValue ?? profile.frameRate
    let speed = (args["configSpeedMultiplier"] as? NSNumber)?.floatValue ?? 1.0
    let removeAudio = (args["configRemoveAudio"] as? NSNumber)?.boolValue ?? false
    return ExportConfig(
      outputWidth: max(2, width),
      outputHeight: max(2, height),
      bitrate: max(500_000, bitrate),
      frameRate: max(1, min(120, fps)),
      speedMultiplier: max(0.25, min(8.0, speed)),
      removeAudio: removeAudio
    )
  }
}

// MARK: - Phase 5: Extract frame (thumbnails)

private func buildFrameComposition(videoPath: String) -> (AVMutableComposition, AVAsset)? {
  let videoURL = URL(fileURLWithPath: videoPath)
  guard FileManager.default.fileExists(atPath: videoPath) else { return nil }
  let asset = AVURLAsset(url: videoURL)
  if let error = loadAssetForReading(asset) {
    print("Video frame asset load failed: \(error)")
    return nil
  }
  guard let srcVideoTrack = asset.tracks(withMediaType: .video).first else { return nil }
  let composition = AVMutableComposition()
  guard let dstVideoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    return nil
  }
  do {
    try dstVideoTrack.insertTimeRange(
      CMTimeRange(start: .zero, duration: asset.duration),
      of: srcVideoTrack,
      at: .zero
    )
    dstVideoTrack.preferredTransform = srcVideoTrack.preferredTransform
  } catch {
    return nil
  }
  return (composition, asset)
}

private struct ColorTuning {
  let saturation: CGFloat
  let brightness: CGFloat
  let contrast: CGFloat
  let redScale: CGFloat
  let greenScale: CGFloat
  let blueScale: CGFloat
}

private func resolvedColorTuning(filterId: String?, brightness: Float, contrast: Float) -> ColorTuning {
  var saturation: CGFloat = 1.0
  var redScale: CGFloat = 1.0
  var greenScale: CGFloat = 1.0
  var blueScale: CGFloat = 1.0
  let normalized = filterId?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
  switch normalized {
  case "bw":
    saturation = 0.0
  case "vivid":
    saturation = 1.25
  case "warm":
    redScale = 1.08
    blueScale = 0.92
  case "cool":
    redScale = 0.92
    blueScale = 1.08
  case "vintage":
    saturation = 0.8
    redScale = 1.06
    blueScale = 0.9
  default:
    break
  }
  let normalizedBrightness = CGFloat(max(-1.0, min(1.0, brightness)))
  let normalizedContrast = CGFloat(max(0.5, min(2.0, contrast)))
  return ColorTuning(
    saturation: saturation,
    brightness: normalizedBrightness,
    contrast: normalizedContrast,
    redScale: redScale,
    greenScale: greenScale,
    blueScale: blueScale
  )
}

private func normalizedColorMatrix(_ values: [CGFloat]?) -> [CGFloat]? {
  guard let values, values.count == 20 else { return nil }
  return values.map { $0.isFinite ? $0 : 0.0 }
}

private func buildFrameVideoComposition(
  composition: AVMutableComposition,
  renderSize: CGSize,
  overlayPath: String?,
  filterId: String?,
  filterMatrix: [CGFloat]?,
  brightness: Float,
  contrast: Float,
  frameRate: Int = 30
) -> AVVideoComposition {
  let normalizedMatrix = normalizedColorMatrix(filterMatrix)
  let effectiveFilterId = normalizedMatrix == nil ? filterId : nil
  let tuning = resolvedColorTuning(filterId: effectiveFilterId, brightness: brightness, contrast: contrast)
  let hasOverlay = overlayPath != nil && !(overlayPath?.isEmpty ?? true)
  let hasColorAdjustments =
    abs(tuning.brightness) > 0.01 ||
    abs(tuning.contrast - 1.0) > 0.01 ||
    abs(tuning.saturation - 1.0) > 0.01
  let hasRgbScaleAdjustments =
    abs(tuning.redScale - 1.0) > 0.01 ||
    abs(tuning.greenScale - 1.0) > 0.01 ||
    abs(tuning.blueScale - 1.0) > 0.01
  var overlayImage: CIImage?
  if hasOverlay, let overlayPath, FileManager.default.fileExists(atPath: overlayPath),
     let image = UIImage(contentsOfFile: overlayPath)?.cgImage {
    let base = CIImage(cgImage: image)
    let sx = renderSize.width / max(1.0, base.extent.width)
    let sy = renderSize.height / max(1.0, base.extent.height)
    overlayImage = base.transformed(by: CGAffineTransform(scaleX: sx, y: sy))
  }
  let brightnessValue = tuning.brightness
  let contrastValue = tuning.contrast
  let saturationValue = tuning.saturation
  let videoComposition = AVMutableVideoComposition(asset: composition) { request in
    var source = request.sourceImage
    let sourceExtent = source.extent
    let sx = renderSize.width / max(1.0, sourceExtent.width)
    let sy = renderSize.height / max(1.0, sourceExtent.height)
    let scale = min(sx, sy)
    let drawW = sourceExtent.width * scale
    let drawH = sourceExtent.height * scale
    let offsetX = (renderSize.width - drawW) / 2
    let offsetY = (renderSize.height - drawH) / 2
    let normalized = source.transformed(
      by: CGAffineTransform(translationX: -sourceExtent.origin.x, y: -sourceExtent.origin.y)
        .scaledBy(x: scale, y: scale)
        .translatedBy(x: offsetX / max(scale, 0.0001), y: offsetY / max(scale, 0.0001))
    )
    let black = CIImage(color: CIColor(red: 0, green: 0, blue: 0))
      .cropped(to: CGRect(origin: .zero, size: renderSize))
    var output = normalized.composited(over: black)
    if let matrix = normalizedMatrix {
      // Canonical path: final matrix already includes filter + adjustments.
      if let filter = CIFilter(name: "CIColorMatrix") {
        filter.setValue(output, forKey: kCIInputImageKey)
        filter.setValue(CIVector(x: matrix[0], y: matrix[1], z: matrix[2], w: matrix[3]), forKey: "inputRVector")
        filter.setValue(CIVector(x: matrix[5], y: matrix[6], z: matrix[7], w: matrix[8]), forKey: "inputGVector")
        filter.setValue(CIVector(x: matrix[10], y: matrix[11], z: matrix[12], w: matrix[13]), forKey: "inputBVector")
        filter.setValue(CIVector(x: matrix[15], y: matrix[16], z: matrix[17], w: matrix[18]), forKey: "inputAVector")
        filter.setValue(
          CIVector(
            x: matrix[4] / 255.0,
            y: matrix[9] / 255.0,
            z: matrix[14] / 255.0,
            w: matrix[19] / 255.0
          ),
          forKey: "inputBiasVector"
        )
        if let filtered = filter.outputImage {
          output = filtered
        }
      }
    } else {
      if hasColorAdjustments, let filter = CIFilter(name: "CIColorControls") {
        filter.setValue(output, forKey: kCIInputImageKey)
        filter.setValue(brightnessValue, forKey: kCIInputBrightnessKey)
        filter.setValue(contrastValue, forKey: kCIInputContrastKey)
        filter.setValue(saturationValue, forKey: kCIInputSaturationKey)
        if let filtered = filter.outputImage {
          output = filtered
        }
      }
      if hasRgbScaleAdjustments, let matrix = CIFilter(name: "CIColorMatrix") {
        matrix.setValue(output, forKey: kCIInputImageKey)
        matrix.setValue(CIVector(x: tuning.redScale, y: 0, z: 0, w: 0), forKey: "inputRVector")
        matrix.setValue(CIVector(x: 0, y: tuning.greenScale, z: 0, w: 0), forKey: "inputGVector")
        matrix.setValue(CIVector(x: 0, y: 0, z: tuning.blueScale, w: 0), forKey: "inputBVector")
        matrix.setValue(CIVector(x: 0, y: 0, z: 0, w: 1), forKey: "inputAVector")
        if let filtered = matrix.outputImage {
          output = filtered
        }
      }
    }
    if let overlay = overlayImage {
      output = overlay.composited(over: output)
    }
    request.finish(with: output.cropped(to: CGRect(origin: .zero, size: renderSize)), context: nil)
  }
  videoComposition.renderSize = renderSize
  videoComposition.frameDuration = CMTime(value: 1, timescale: CMTimeScale(max(1, frameRate)))
  return videoComposition
}

private func extractFrameAtTime(videoPath: String, timeMs: Int, outputPath: String, overlayPath: String?, filterId: String?, filterMatrix: [CGFloat]?, brightness: Float, contrast: Float) -> String? {
  guard let (composition, sourceAsset) = buildFrameComposition(videoPath: videoPath) else { return nil }
  let generator = AVAssetImageGenerator(asset: composition)
  generator.appliesPreferredTrackTransform = true
  generator.requestedTimeToleranceBefore = .zero
  generator.requestedTimeToleranceAfter = CMTime(seconds: 0.1, preferredTimescale: 600)
  generator.videoComposition = buildFrameVideoComposition(
    composition: composition,
    renderSize: CGSize(width: targetWidth, height: targetHeight),
    overlayPath: overlayPath,
    filterId: filterId,
    filterMatrix: filterMatrix,
    brightness: brightness,
    contrast: contrast
  )

  let timeSec = min(max(0.0, Double(timeMs) / 1000.0), max(0.0, CMTimeGetSeconds(sourceAsset.duration) - 0.001))
  let time = CMTime(seconds: timeSec, preferredTimescale: 600)
  do {
    let cgOut = try generator.copyCGImage(at: time, actualTime: nil)
    return writeJpeg(cgOut, outputPath: outputPath, quality: frameExtractJpegQuality)
  } catch {
    try? FileManager.default.removeItem(atPath: outputPath)
    return nil
  }
}

private func extractThumbnail(
  videoPath: String,
  timeMs: Int,
  outputPath: String,
  filterId: String?,
  filterMatrix: [CGFloat]?,
  brightness: Float,
  contrast: Float,
  quality: Int,
  maxHeight: Int,
  maxWidth: Int
) -> String? {
  let jpegQuality = CGFloat(max(1, min(100, quality))) / 100.0
  if let (composition, sourceAsset) = buildFrameComposition(videoPath: videoPath) {
    let generator = AVAssetImageGenerator(asset: composition)
    generator.appliesPreferredTrackTransform = true
    generator.requestedTimeToleranceBefore = CMTime(seconds: 0.1, preferredTimescale: 600)
    generator.requestedTimeToleranceAfter = CMTime(seconds: 0.1, preferredTimescale: 600)
    if normalizedColorMatrix(filterMatrix) != nil {
      let renderSize: CGSize = {
        guard let srcVideoTrack = sourceAsset.tracks(withMediaType: .video).first else {
          return CGSize(width: 1080, height: 1920)
        }
        let transformed = srcVideoTrack.naturalSize.applying(srcVideoTrack.preferredTransform)
        let width = max(1.0, abs(transformed.width))
        let height = max(1.0, abs(transformed.height))
        return CGSize(width: width, height: height)
      }()
      generator.videoComposition = buildFrameVideoComposition(
        composition: composition,
        renderSize: renderSize,
        overlayPath: nil,
        filterId: filterId,
        filterMatrix: filterMatrix,
        brightness: brightness,
        contrast: contrast
      )
    }

    if maxHeight > 0 || maxWidth > 0 {
      let w = maxWidth > 0 ? CGFloat(maxWidth) : CGFloat.greatestFiniteMagnitude
      let h = maxHeight > 0 ? CGFloat(maxHeight) : CGFloat.greatestFiniteMagnitude
      generator.maximumSize = CGSize(width: w, height: h)
    }

    let timeSec = min(max(0.0, Double(timeMs) / 1000.0), max(0.0, CMTimeGetSeconds(sourceAsset.duration) - 0.001))
    let time = CMTime(seconds: timeSec, preferredTimescale: 600)
    do {
      let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
      if let path = writeJpeg(cgImage, outputPath: outputPath, quality: jpegQuality) {
        return path
      }
    } catch {
      print("Thumbnail composition generation failed: \(error)")
    }
  }

  let asset = AVURLAsset(url: URL(fileURLWithPath: videoPath))
  if let error = loadAssetForReading(asset) {
    print("Thumbnail direct asset load failed: \(error)")
    return nil
  }
  let generator = AVAssetImageGenerator(asset: asset)
  generator.appliesPreferredTrackTransform = true
  generator.requestedTimeToleranceBefore = CMTime(seconds: 0.5, preferredTimescale: 600)
  generator.requestedTimeToleranceAfter = CMTime(seconds: 0.5, preferredTimescale: 600)
  if maxHeight > 0 || maxWidth > 0 {
    let w = maxWidth > 0 ? CGFloat(maxWidth) : CGFloat.greatestFiniteMagnitude
    let h = maxHeight > 0 ? CGFloat(maxHeight) : CGFloat.greatestFiniteMagnitude
    generator.maximumSize = CGSize(width: w, height: h)
  }
  let timeSec = min(max(0.0, Double(timeMs) / 1000.0), max(0.0, CMTimeGetSeconds(asset.duration) - 0.001))
  let time = CMTime(seconds: timeSec, preferredTimescale: 600)
  do {
    let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
    return writeJpeg(cgImage, outputPath: outputPath, quality: jpegQuality)
  } catch {
    print("Thumbnail direct generation failed: \(error)")
  }
  return nil
}

private enum ExportOutcome {
  case success(path: String)
  case error(String)
}

// MARK: - Plugin & stream handler

final class VideoExportPlugin: NSObject {
  private let exportQueue = DispatchQueue(label: "com.neosenth.vihi.video_export")
  private var eventSink: FlutterEventSink?
  private var thumbnailEventSink: FlutterEventSink?
  private var cancelledThumbnailRequests = Set<String>()
  private let thumbnailCancellationLock = NSLock()
  private var cancelled = false

  private func isAllowedOutputPath(_ path: String) -> Bool {
    let target = URL(fileURLWithPath: path).standardizedFileURL.path
    let temp = URL(fileURLWithPath: NSTemporaryDirectory()).standardizedFileURL.path
    let caches = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first ?? ""
    let docs = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first ?? ""
    let allowedRoots = [temp, caches, docs]
      .map { URL(fileURLWithPath: $0).standardizedFileURL.path }
      .filter { !$0.isEmpty }
    return allowedRoots.contains { root in
      let normalizedRoot = root.hasSuffix("/") ? root : root + "/"
      let normalizedTarget = target.hasSuffix("/") ? target : target + "/"
      return normalizedTarget.hasPrefix(normalizedRoot)
    }
  }

  private func splitError(_ err: String?) -> (String, String) {
    guard let err, !err.isEmpty else { return ("E_UNKNOWN", "Export failed") }
    guard let idx = err.firstIndex(of: "|") else { return ("E_UNKNOWN", err) }
    let code = String(err[..<idx])
    let msg = String(err[err.index(after: idx)...])
    return (code.isEmpty ? "E_UNKNOWN" : code, msg.isEmpty ? "Export failed" : msg)
  }

  private func telemetry(
    sink: FlutterEventSink?,
    stage: String,
    status: String,
    code: String? = nil,
    profile: String? = nil,
    details: [String: Any] = [:]
  ) {
    var payload: [String: Any] = [
      "type": "telemetry",
      "platform": "ios",
      "engine": "avcomposition",
      "stage": stage,
      "status": status,
      "deviceModel": UIDevice.current.model,
      "systemVersion": UIDevice.current.systemVersion
    ]
    if let code, !code.isEmpty { payload["code"] = code }
    if let profile, !profile.isEmpty { payload["profile"] = profile }
    details.forEach { payload[$0.key] = $0.value }
    emitFlutterEvent(sink, payload)
  }

  func setEventSink(_ sink: FlutterEventSink?) {
    eventSink = sink
  }

  func setThumbnailEventSink(_ sink: FlutterEventSink?) {
    thumbnailEventSink = sink
  }

  private func markThumbnailRequestCancelled(_ requestId: String) {
    thumbnailCancellationLock.lock()
    cancelledThumbnailRequests.insert(requestId)
    thumbnailCancellationLock.unlock()
  }

  private func clearThumbnailRequestCancellation(_ requestId: String) {
    thumbnailCancellationLock.lock()
    cancelledThumbnailRequests.remove(requestId)
    thumbnailCancellationLock.unlock()
  }

  private func isThumbnailRequestCancelled(_ requestId: String) -> Bool {
    thumbnailCancellationLock.lock()
    let cancelled = cancelledThumbnailRequests.contains(requestId)
    thumbnailCancellationLock.unlock()
    return cancelled
  }

  func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "export":
      handleExport(call: call, result: result)
    case "cancelExport":
      cancelled = true
      result(nil)
    case "getVideoDuration":
      handleGetVideoDuration(call: call, result: result)
    case "inspectMedia":
      handleInspectMedia(call: call, result: result)
    case "extractFrameAtTime":
      handleExtractFrameAtTime(call: call, result: result)
    case "extractThumbnail":
      handleExtractThumbnail(call: call, result: result)
    case "batchExtractThumbnails":
      handleBatchExtractThumbnails(call: call, result: result)
    case "streamExtractThumbnails":
      handleStreamExtractThumbnails(call: call, result: result)
    case "cancelThumbnailExtraction":
      handleCancelThumbnailExtraction(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handleGetVideoDuration(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let videoPath = args["videoPath"] as? String else {
      result(["error": "videoPath required"])
      return
    }
    exportQueue.async {
      let url = URL(fileURLWithPath: videoPath)
      guard FileManager.default.fileExists(atPath: videoPath) else {
        DispatchQueue.main.async { result(["error": "Video file not found"]) }
        return
      }
      let asset = AVURLAsset(url: url)
      let seconds = CMTimeGetSeconds(asset.duration)
      DispatchQueue.main.async {
        if seconds.isFinite && seconds > 0 {
          result(["durationMs": Int((seconds * 1000.0).rounded())])
        } else {
          result(["error": "Video duration unavailable"])
        }
      }
    }
  }

  private func handleInspectMedia(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let path = args["path"] as? String else {
      result(["error": "path required"])
      return
    }
    exportQueue.async {
      let inspection = inspectLocalMedia(path: path).toChannelMap()
      DispatchQueue.main.async {
        result(inspection)
      }
    }
  }

  private func handleExtractThumbnail(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let videoPath = args["videoPath"] as? String,
          let outputPath = args["outputPath"] as? String else {
      result(["error": "videoPath and outputPath required"])
      return
    }
    let timeMs = (args["timeMs"] as? NSNumber)?.intValue ?? 0
    let filterId = args["filterId"] as? String
    let filterMatrix = (args["filterMatrix"] as? [NSNumber])?.map { CGFloat(truncating: $0) }
    let brightness = (args["brightness"] as? NSNumber)?.floatValue ?? 0
    let contrast = (args["contrast"] as? NSNumber)?.floatValue ?? 1.0
    let quality = (args["quality"] as? NSNumber)?.intValue ?? 75
    let maxHeight = (args["maxHeight"] as? NSNumber)?.intValue ?? 0
    let maxWidth = (args["maxWidth"] as? NSNumber)?.intValue ?? 0
    
    exportQueue.async {
      let pathOrNil = extractThumbnail(
        videoPath: videoPath,
        timeMs: timeMs,
        outputPath: outputPath,
        filterId: filterId,
        filterMatrix: filterMatrix,
        brightness: brightness,
        contrast: contrast,
        quality: quality,
        maxHeight: maxHeight,
        maxWidth: maxWidth
      )
      DispatchQueue.main.async {
        if let path = pathOrNil {
          result(["path": path])
        } else {
          result(["error": "Failed to extract thumbnail"])
        }
      }
    }
  }

  private func handleBatchExtractThumbnails(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let videoPath = args["videoPath"] as? String,
          let requests = args["requests"] as? [[String: Any]] else {
      result(["error": "videoPath and requests required"])
      return
    }
    exportQueue.async {
      let videoURL = URL(fileURLWithPath: videoPath)
      guard FileManager.default.fileExists(atPath: videoPath) else {
        DispatchQueue.main.async { result(["error": "Video file not found"]) }
        return
      }
      let asset = AVURLAsset(url: videoURL)
      if let loadError = loadAssetForReading(asset) {
        DispatchQueue.main.async { result(["error": loadError]) }
        return
      }
      let generator = AVAssetImageGenerator(asset: asset)
      generator.appliesPreferredTrackTransform = true
      generator.requestedTimeToleranceBefore = CMTime(seconds: 0.25, preferredTimescale: 600)
      generator.requestedTimeToleranceAfter = CMTime(seconds: 0.25, preferredTimescale: 600)

      let assetDuration = CMTimeGetSeconds(asset.duration)
      var paths: [String] = []

      for req in requests {
        guard let outputPath = req["outputPath"] as? String else { continue }
        let timeMs = (req["timeMs"] as? NSNumber)?.intValue ?? 0
        let quality = (req["quality"] as? NSNumber)?.intValue ?? 75
        let maxWidth = (req["maxWidth"] as? NSNumber)?.intValue ?? 0
        let maxHeight = (req["maxHeight"] as? NSNumber)?.intValue ?? 0

        if maxHeight > 0 || maxWidth > 0 {
          let w = maxWidth > 0 ? CGFloat(maxWidth) : CGFloat.greatestFiniteMagnitude
          let h = maxHeight > 0 ? CGFloat(maxHeight) : CGFloat.greatestFiniteMagnitude
          generator.maximumSize = CGSize(width: w, height: h)
        } else {
          generator.maximumSize = .zero
        }

        let timeSec = min(max(0.0, Double(timeMs) / 1000.0), max(0.0, assetDuration - 0.001))
        let time = CMTime(seconds: timeSec, preferredTimescale: 600)

        do {
          let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
          if let path = writeJpeg(
            cgImage,
            outputPath: outputPath,
            quality: CGFloat(max(1, min(100, quality))) / 100.0
          ) {
            paths.append(path)
          } else {
            try? FileManager.default.removeItem(atPath: outputPath)
          }
        } catch {
          // Skip failed frames, continue batch
        }
      }

      DispatchQueue.main.async {
        result(["paths": paths])
      }
    }
  }

  private func handleStreamExtractThumbnails(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let videoPath = args["videoPath"] as? String,
          let requests = args["requests"] as? [[String: Any]] else {
      result(["error": "videoPath and requests required"])
      return
    }
    let rawRequestId = (args["requestId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
    let requestId = rawRequestId?.isEmpty == false ? rawRequestId! : UUID().uuidString

    clearThumbnailRequestCancellation(requestId)
    result(["started": true, "requestId": requestId])

    exportQueue.async { [weak self] in
      guard let self else { return }
      let videoURL = URL(fileURLWithPath: videoPath)
      guard FileManager.default.fileExists(atPath: videoPath) else {
        emitFlutterEvent(self.thumbnailEventSink, [
          "type": "thumbnail",
          "requestId": requestId,
          "error": "Video file not found"
        ])
        emitFlutterEvent(self.thumbnailEventSink, [
          "type": "thumbnail",
          "requestId": requestId,
          "done": true
        ])
        return
      }

      let asset = AVURLAsset(url: videoURL)
      if let loadError = loadAssetForReading(asset) {
        emitFlutterEvent(self.thumbnailEventSink, [
          "type": "thumbnail",
          "requestId": requestId,
          "error": loadError
        ])
        emitFlutterEvent(self.thumbnailEventSink, [
          "type": "thumbnail",
          "requestId": requestId,
          "done": true
        ])
        return
      }

      let generator = AVAssetImageGenerator(asset: asset)
      generator.appliesPreferredTrackTransform = true
      generator.requestedTimeToleranceBefore = CMTime(seconds: 0.25, preferredTimescale: 600)
      generator.requestedTimeToleranceAfter = CMTime(seconds: 0.25, preferredTimescale: 600)
      let assetDuration = CMTimeGetSeconds(asset.duration)

      for req in requests {
        if self.isThumbnailRequestCancelled(requestId) { break }
        guard let outputPath = req["outputPath"] as? String else { continue }
        let index = (req["index"] as? NSNumber)?.intValue
        let timeMs = (req["timeMs"] as? NSNumber)?.intValue ?? 0
        let quality = (req["quality"] as? NSNumber)?.intValue ?? 75
        let maxWidth = (req["maxWidth"] as? NSNumber)?.intValue ?? 0
        let maxHeight = (req["maxHeight"] as? NSNumber)?.intValue ?? 0

        if maxHeight > 0 || maxWidth > 0 {
          let w = maxWidth > 0 ? CGFloat(maxWidth) : CGFloat.greatestFiniteMagnitude
          let h = maxHeight > 0 ? CGFloat(maxHeight) : CGFloat.greatestFiniteMagnitude
          generator.maximumSize = CGSize(width: w, height: h)
        } else {
          generator.maximumSize = .zero
        }

        let timeSec = min(max(0.0, Double(timeMs) / 1000.0), max(0.0, assetDuration - 0.001))
        let time = CMTime(seconds: timeSec, preferredTimescale: 600)

        do {
          let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
          if let path = writeJpeg(
            cgImage,
            outputPath: outputPath,
            quality: CGFloat(max(1, min(100, quality))) / 100.0
          ) {
            var event: [String: Any] = [
              "type": "thumbnail",
              "requestId": requestId,
              "path": path,
              "outputPath": outputPath
            ]
            if let index { event["index"] = index }
            emitFlutterEvent(self.thumbnailEventSink, event)
          } else {
            try? FileManager.default.removeItem(atPath: outputPath)
          }
        } catch {
          try? FileManager.default.removeItem(atPath: outputPath)
        }
      }

      self.clearThumbnailRequestCancellation(requestId)
      emitFlutterEvent(self.thumbnailEventSink, [
        "type": "thumbnail",
        "requestId": requestId,
        "done": true
      ])
    }
  }

  private func handleCancelThumbnailExtraction(call: FlutterMethodCall, result: @escaping FlutterResult) {
    if let args = call.arguments as? [String: Any],
       let requestId = args["requestId"] as? String,
       !requestId.isEmpty {
      markThumbnailRequestCancelled(requestId)
    }
    result(true)
  }

  private func handleExtractFrameAtTime(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let videoPath = args["videoPath"] as? String,
          let outputPath = args["outputPath"] as? String else {
      result(["error": "videoPath and outputPath required"])
      return
    }
    let timeMs = (args["timeMs"] as? NSNumber)?.intValue ?? 0
    let overlayPath = args["overlayPath"] as? String
    let filterId = args["filterId"] as? String
    let filterMatrix = (args["filterMatrix"] as? [NSNumber])?.map { CGFloat(truncating: $0) }
    let brightness = (args["brightness"] as? NSNumber)?.floatValue ?? 0
    let contrast = (args["contrast"] as? NSNumber)?.floatValue ?? 1.0
    exportQueue.async {
      let pathOrNil = extractFrameAtTime(videoPath: videoPath, timeMs: timeMs, outputPath: outputPath, overlayPath: overlayPath, filterId: filterId, filterMatrix: filterMatrix, brightness: brightness, contrast: contrast)
      DispatchQueue.main.async {
        if let path = pathOrNil {
          result(["path": path])
        } else {
          result(["error": "Failed to extract frame"])
        }
      }
    }
  }

  private func handleExport(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let outputPath = args["outputPath"] as? String else {
      result(["error": ["code": "E_ARGS", "message": "outputPath required"]])
      return
    }
    guard isAllowedOutputPath(outputPath) else {
      result(["error": ["code": "E_PATH", "message": "outputPath must be inside app sandbox"]])
      return
    }
    var videoPath: String?
    var trimStartMs = 0
    var trimEndMs = 0
    var exportSegments: [ExportSegment] = []
    if let segments = args["segments"] as? [[String: Any]], !segments.isEmpty {
      let first = segments[0]
      videoPath = first["videoPath"] as? String
      trimStartMs = (first["trimStartMs"] as? NSNumber)?.intValue ?? 0
      trimEndMs = (first["trimEndMs"] as? NSNumber)?.intValue ?? 0
      exportSegments = segments.compactMap { raw in
        guard let path = raw["videoPath"] as? String, !path.isEmpty else { return nil }
        let start = max(0, (raw["trimStartMs"] as? NSNumber)?.intValue ?? 0)
        let end = max(start, (raw["trimEndMs"] as? NSNumber)?.intValue ?? 0)
        return ExportSegment(videoPath: path, trimStartMs: start, trimEndMs: end)
      }
    } else {
      videoPath = args["videoPath"] as? String
      trimStartMs = (args["trimStartMs"] as? NSNumber)?.intValue ?? 0
      trimEndMs = (args["trimEndMs"] as? NSNumber)?.intValue ?? 0
      if let resolvedVideoPath = videoPath, !resolvedVideoPath.isEmpty {
        exportSegments = [
          ExportSegment(
            videoPath: resolvedVideoPath,
            trimStartMs: max(0, trimStartMs),
            trimEndMs: max(trimStartMs, trimEndMs)
          )
        ]
      }
    }
    guard let resolvedVideoPath = videoPath, !resolvedVideoPath.isEmpty else {
      result(["error": ["code": "E_ARGS", "message": "videoPath required"]])
      return
    }
    let overlayPath = args["overlayPath"] as? String
    let filterId = args["filterId"] as? String
    let filterMatrix = (args["filterMatrix"] as? [NSNumber])?.map { CGFloat(truncating: $0) }
    let brightness = (args["brightness"] as? NSNumber)?.floatValue ?? 0
    let contrast = (args["contrast"] as? NSNumber)?.floatValue ?? 1.0
    let musicPath = args["musicPath"] as? String
    let voicePath = args["voicePath"] as? String
    let muteOriginal = (args["muteOriginal"] as? NSNumber)?.boolValue ?? false
    let muteMusic = (args["muteMusic"] as? NSNumber)?.boolValue ?? false
    let muteVoiceover = (args["muteVoiceover"] as? NSNumber)?.boolValue ?? false
    let exportProfile = ExportProfile.fromRaw(args["exportProfile"] as? String)
    let exportConfig = ExportConfig.fromArgs(args, fallback: exportProfile)
    let expectAudioOutput = (args["expectAudioOutput"] as? NSNumber)?.boolValue ?? false
    let foregroundPhase = args["foregroundPhase"] as? String
    let preferExportSession = foregroundPhase == "ai_preview_export"
    let effectiveMuteOriginal = muteOriginal || exportConfig.removeAudio
    let effectiveMuteMusic = muteMusic || exportConfig.removeAudio
    let effectiveMuteVoiceover = muteVoiceover || exportConfig.removeAudio

    var audioTracks: [AudioTrackSpec] = []
    if let rawTracks = args["audioTracks"] as? [[String: Any]] {
      audioTracks = rawTracks.compactMap { dict in
        guard let path = dict["path"] as? String, !path.isEmpty else { return nil }
        let startMs = (dict["startMs"] as? NSNumber)?.intValue ?? 0
        let endMs = (dict["endMs"] as? NSNumber)?.intValue ?? 0
        let muted = (dict["muted"] as? NSNumber)?.boolValue ?? false
        let vol = (dict["vol"] as? NSNumber)?.floatValue ?? 1.0
        return AudioTrackSpec(path: path, startMs: max(0, startMs), endMs: max(0, endMs), muted: muted, volume: vol)
      }
    }
    let effectiveAudioTracks: [AudioTrackSpec] = exportConfig.removeAudio ? [] : audioTracks

    let sessionId = UUID().uuidString
    cancelled = false
    let sink = eventSink
    result(["started": true, "sessionId": sessionId])

    exportQueue.async { [weak self] in
      guard let self = self else { return }
      var backgroundTask: UIBackgroundTaskIdentifier = .invalid
      DispatchQueue.main.sync {
        backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "video_export") { [weak self] in
          self?.cancelled = true
        }
      }
      defer {
        if backgroundTask != .invalid {
          DispatchQueue.main.async {
            UIApplication.shared.endBackgroundTask(backgroundTask)
          }
        }
      }

      let engineTag = "avcomposition"
      self.telemetry(
        sink: sink,
        stage: "export",
        status: "start",
        profile: exportConfig.profileLabel,
        details: ["engine": engineTag]
      )

      let outcome = AVCompositionExportEngine(
        segments: exportSegments,
        outputPath: outputPath,
        overlayPath: overlayPath,
        filterId: filterId,
        filterMatrix: filterMatrix,
        brightness: brightness,
        contrast: contrast,
        musicPath: musicPath,
        voicePath: voicePath,
        muteOriginal: effectiveMuteOriginal,
        muteMusic: effectiveMuteMusic,
        muteVoiceover: effectiveMuteVoiceover,
        exportConfig: exportConfig,
        expectAudioOutput: expectAudioOutput,
        audioTracks: effectiveAudioTracks,
        preferExportSession: preferExportSession,
        sink: sink,
        isCancelled: { [weak self] in self?.cancelled ?? true }
      ).run()

      if self.cancelled {
        self.telemetry(
          sink: sink,
          stage: "export",
          status: "error",
          code: "E_CANCELLED",
          details: [
            "engine": engineTag,
            "expectAudioOutput": expectAudioOutput,
            "segmentCount": exportSegments.count,
            "audioTrackCount": effectiveAudioTracks.count
          ]
        )
        emitFlutterEvent(sink, ["cancelled": true])
      } else if case .error(let msg) = outcome {
        let (code, message) = self.splitError(msg)
        self.telemetry(
          sink: sink,
          stage: "export",
          status: "error",
          code: code,
          profile: exportConfig.profileLabel,
          details: [
            "engine": engineTag,
            "expectAudioOutput": expectAudioOutput,
            "reason": message,
            "segmentCount": exportSegments.count,
            "audioTrackCount": effectiveAudioTracks.count
          ]
        )
        emitFlutterEvent(sink, ["error": ["code": code, "message": message]])
      } else if case .success(let path) = outcome {
        let attrs = try? FileManager.default.attributesOfItem(atPath: path)
        let bytes = (attrs?[.size] as? NSNumber)?.intValue ?? 0
        self.telemetry(
          sink: sink,
          stage: "export",
          status: "ok",
          profile: exportConfig.profileLabel,
          details: [
            "outputBytes": bytes,
            "engine": engineTag,
            "expectAudioOutput": expectAudioOutput,
            "segmentCount": exportSegments.count,
            "audioTrackCount": effectiveAudioTracks.count
          ]
        )
      }
    }
  }
}

private final class AVCompositionExportEngine {
  let segments: [ExportSegment]
  let outputPath: String
  let overlayPath: String?
  let filterId: String?
  let filterMatrix: [CGFloat]?
  let brightness: Float
  let contrast: Float
  let musicPath: String?
  let voicePath: String?
  let muteOriginal: Bool
  let muteMusic: Bool
  let muteVoiceover: Bool
  let exportConfig: ExportConfig
  let expectAudioOutput: Bool
  let audioTracks: [AudioTrackSpec]
  let preferExportSession: Bool
  let sink: FlutterEventSink?
  let isCancelled: () -> Bool

  init(
    segments: [ExportSegment],
    outputPath: String,
    overlayPath: String?,
    filterId: String?,
    filterMatrix: [CGFloat]?,
    brightness: Float,
    contrast: Float,
    musicPath: String?,
    voicePath: String?,
    muteOriginal: Bool,
    muteMusic: Bool,
    muteVoiceover: Bool,
    exportConfig: ExportConfig,
    expectAudioOutput: Bool,
    audioTracks: [AudioTrackSpec],
    preferExportSession: Bool,
    sink: FlutterEventSink?,
    isCancelled: @escaping () -> Bool
  ) {
    self.segments = segments
    self.outputPath = outputPath
    self.overlayPath = overlayPath
    self.filterId = filterId
    self.filterMatrix = filterMatrix
    self.brightness = brightness
    self.contrast = contrast
    self.musicPath = musicPath
    self.voicePath = voicePath
    self.muteOriginal = muteOriginal
    self.muteMusic = muteMusic
    self.muteVoiceover = muteVoiceover
    self.exportConfig = exportConfig
    self.expectAudioOutput = expectAudioOutput
    self.audioTracks = audioTracks
    self.preferExportSession = preferExportSession
    self.sink = sink
    self.isCancelled = isCancelled
  }

  private func runExportSessionFallback(
    composition: AVMutableComposition,
    videoComposition: AVVideoComposition?,
    audioMixInputParams: [AVMutableAudioMixInputParameters],
    outputURL: URL,
    duration: CMTime,
    preserveAudioExpected: Bool
  ) -> (path: String?, error: String?) {
    guard !isCancelled() else { return (nil, "Export cancelled") }
    let presets = preferredExportPresets(
      for: composition,
      requiresVideoComposition: videoComposition != nil
    )
    guard !presets.isEmpty else {
      return (nil, "No compatible AVAssetExportSession presets")
    }

    var lastError = "AVAssetExportSession failed"
    for preset in presets {
      guard !isCancelled() else { return (nil, "Export cancelled") }
      guard let probe = AVAssetExportSession(asset: composition, presetName: preset) else {
        lastError = "Could not create AVAssetExportSession preset=\(preset)"
        continue
      }
      let fileTypes = preferredExportFileTypes(from: probe.supportedFileTypes)
      if fileTypes.isEmpty {
        lastError = "No compatible output file types for preset=\(preset)"
        continue
      }

      for fileType in fileTypes {
        guard !isCancelled() else { return (nil, "Export cancelled") }
        guard let exporter = AVAssetExportSession(asset: composition, presetName: preset) else {
          lastError = "Could not create AVAssetExportSession preset=\(preset)"
          continue
        }
        let actualOutputURL = outputURLForFileType(outputURL, fileType: fileType)
        try? FileManager.default.removeItem(at: outputURL)
        try? FileManager.default.removeItem(at: actualOutputURL)
        exporter.outputURL = actualOutputURL
        exporter.outputFileType = fileType
        exporter.shouldOptimizeForNetworkUse = true
        exporter.timeRange = CMTimeRange(start: .zero, duration: duration)
        exporter.videoComposition = videoComposition
        if !audioMixInputParams.isEmpty {
          let audioMix = AVMutableAudioMix()
          audioMix.inputParameters = audioMixInputParams
          exporter.audioMix = audioMix
        }

        emitFlutterEvent(sink, ["progress": 0.05])
        let semaphore = DispatchSemaphore(value: 0)
        exporter.exportAsynchronously {
          semaphore.signal()
        }

        while semaphore.wait(timeout: .now() + 0.1) == .timedOut {
          if isCancelled() {
            exporter.cancelExport()
            return (nil, "Export cancelled")
          }
        }

        guard exporter.status == .completed else {
          let fallback = "AVAssetExportSession failed status=\(exporter.status.rawValue) preset=\(preset) fileType=\(fileType.rawValue)"
          lastError = describeNativeError(exporter.error, fallback: fallback)
          try? FileManager.default.removeItem(at: actualOutputURL)
          continue
        }
        let path = actualOutputURL.path
        let attrs = try? FileManager.default.attributesOfItem(atPath: path)
        let bytes = (attrs?[.size] as? NSNumber)?.intValue ?? 0
        guard bytes > 0 else {
          lastError = "AVAssetExportSession produced an empty output preset=\(preset) fileType=\(fileType.rawValue)"
          try? FileManager.default.removeItem(at: actualOutputURL)
          continue
        }
        if preserveAudioExpected && !inspectLocalMedia(path: path).hasAudioTrack {
          lastError = "AVAssetExportSession produced an output with no audio track"
          try? FileManager.default.removeItem(at: actualOutputURL)
          continue
        }
        emitFlutterEvent(sink, ["progress": 1.0])
        return (path, nil)
      }
    }
    return (nil, lastError)
  }

  func run() -> ExportOutcome {
    let effectiveSegments = segments.filter { $0.durationMs > 0 }
    guard !effectiveSegments.isEmpty else {
      return .error("E_INVALID_TRIM|No valid segments provided")
    }
    for seg in effectiveSegments {
      let inputUrl = URL(fileURLWithPath: seg.videoPath)
      guard FileManager.default.fileExists(atPath: inputUrl.path) else {
        return .error("E_NOT_FOUND|Video file not found: \(seg.videoPath)")
      }
    }

    let trimDurationMs = effectiveSegments.reduce(0) { $0 + $1.durationMs }
    guard trimDurationMs > 0 else {
      return .error("E_INVALID_TRIM|Invalid trim range")
    }

    let composition = AVMutableComposition()
    guard let dstVideoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
      return .error("E_WRITER|Failed to create video composition track")
    }
    var dstOriginalAudioTrack: AVMutableCompositionTrack?
    if !muteOriginal {
      dstOriginalAudioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
    }
    var insertedOriginalAudio = false

    var cursor = CMTime.zero
    for seg in effectiveSegments {
      let asset = AVURLAsset(url: URL(fileURLWithPath: seg.videoPath))
      if let loadError = loadAssetForReading(asset) {
        return .error("E_READER|\(loadError)")
      }
      guard let srcVideoTrack = asset.tracks(withMediaType: .video).first else {
        return .error("E_NO_VIDEO_TRACK|No video track in source")
      }
      let start = CMTime(value: CMTimeValue(seg.trimStartMs), timescale: 1000)
      let assetDuration = asset.duration
      guard CMTimeCompare(assetDuration, .zero) > 0,
            CMTimeCompare(start, assetDuration) < 0 else {
        return .error("E_INVALID_TRIM|Selected range starts after the clip ends")
      }
      let requestedDuration = CMTime(value: CMTimeValue(seg.durationMs), timescale: 1000)
      let maxReadableDuration = CMTimeSubtract(assetDuration, start)
      let duration = CMTimeMinimum(requestedDuration, maxReadableDuration)
      guard CMTimeCompare(duration, .zero) > 0 else {
        return .error("E_INVALID_TRIM|Invalid trim range")
      }
      do {
        try dstVideoTrack.insertTimeRange(CMTimeRange(start: start, duration: duration), of: srcVideoTrack, at: cursor)
        dstVideoTrack.preferredTransform = srcVideoTrack.preferredTransform
      } catch {
        return .error("E_READER|Failed reading source tracks")
      }
      if !muteOriginal,
         let srcAudioTrack = asset.tracks(withMediaType: .audio).first,
         let dstAudio = dstOriginalAudioTrack {
        let inspection = inspectLocalMedia(path: seg.videoPath)
        if inspection.hasAudioInRange(startMs: seg.trimStartMs, endMs: seg.trimEndMs) {
          let audioDurationMs = inspection.audioDurationMs
          let copyDuration: CMTime
          if let audioDurationMs, audioDurationMs > seg.trimStartMs {
            let readableAudioMs = audioDurationMs - seg.trimStartMs
            copyDuration = CMTimeMinimum(
              duration,
              CMTime(value: CMTimeValue(readableAudioMs), timescale: 1000)
            )
          } else {
            copyDuration = duration
          }
          if CMTimeCompare(copyDuration, .zero) > 0 {
            do {
              try dstAudio.insertTimeRange(
                CMTimeRange(start: start, duration: copyDuration),
                of: srcAudioTrack,
                at: cursor
              )
              insertedOriginalAudio = true
            } catch {
              return .error("E_AUDIO_DROPPED|Audio could not be preserved in the exported video")
            }
          }
        }
      }
      cursor = CMTimeAdd(cursor, duration)
    }

    // Apply speed multiplier by time-scaling all composition tracks
    let speedMultiplier = exportConfig.speedMultiplier
    if speedMultiplier != 1.0 {
      let originalDuration = cursor
      let scaledDuration = CMTimeMultiplyByFloat64(
        originalDuration,
        multiplier: Float64(1.0 / speedMultiplier)
      )
      let fullRange = CMTimeRange(start: .zero, duration: originalDuration)
      dstVideoTrack.scaleTimeRange(fullRange, toDuration: scaledDuration)
      if let dstAudio = dstOriginalAudioTrack {
        dstAudio.scaleTimeRange(fullRange, toDuration: scaledDuration)
      }
      cursor = scaledDuration
    }
    if !insertedOriginalAudio, let dstAudio = dstOriginalAudioTrack {
      composition.removeTrack(dstAudio)
      dstOriginalAudioTrack = nil
    }

    var audioMixInputParams: [AVMutableAudioMixInputParameters] = []
    var appendedExternalAudio = false
    func appendExternalAudio(path: String?, startMs: Int, endMs: Int, volume: Float) {
      guard let path, !path.isEmpty else { return }
      guard FileManager.default.fileExists(atPath: path) else { return }
      let boundedStartMs = max(0, startMs)
      let boundedEndMs = min(max(endMs, boundedStartMs), trimDurationMs)
      let playDurationMs = boundedEndMs - boundedStartMs
      guard playDurationMs > 0 else { return }

      let asset = AVURLAsset(url: URL(fileURLWithPath: path))
      guard let srcAudio = asset.tracks(withMediaType: .audio).first else { return }
      guard let dstAudio = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else { return }

      let insertAt = CMTime(value: CMTimeValue(boundedStartMs), timescale: 1000)
      let srcDuration = asset.duration
      let maxCopy = CMTimeMinimum(srcDuration, CMTime(value: CMTimeValue(playDurationMs), timescale: 1000))
      guard CMTimeCompare(maxCopy, .zero) > 0 else { return }

      do {
        try dstAudio.insertTimeRange(CMTimeRange(start: .zero, duration: maxCopy), of: srcAudio, at: insertAt)
        let params = AVMutableAudioMixInputParameters(track: dstAudio)
        params.setVolume(max(0, volume), at: insertAt)
        audioMixInputParams.append(params)
        appendedExternalAudio = true
      } catch {
        return
      }
    }

    if !muteMusic {
      appendExternalAudio(path: musicPath, startMs: 0, endMs: trimDurationMs, volume: 1.0)
    }
    if !muteVoiceover {
      appendExternalAudio(path: voicePath, startMs: 0, endMs: trimDurationMs, volume: 1.0)
    }
    for track in audioTracks where !track.muted {
      appendExternalAudio(
        path: track.path,
        startMs: track.startMs,
        endMs: track.endMs,
        volume: track.volume
      )
    }

    if !muteOriginal, let originalTrack = dstOriginalAudioTrack {
      let params = AVMutableAudioMixInputParameters(track: originalTrack)
      params.setVolume(1.0, at: .zero)
      audioMixInputParams.append(params)
    }

    let hasOriginalAudio = !muteOriginal && insertedOriginalAudio
    let preserveAudioExpected = expectAudioOutput || hasOriginalAudio || appendedExternalAudio
    if expectAudioOutput && !(hasOriginalAudio || appendedExternalAudio) {
      emitFlutterEvent(sink, [
        "type": "telemetry",
        "platform": "ios",
        "stage": "preflight",
        "status": "error",
        "engine": "avcomposition",
        "code": "E_AUDIO_DROPPED",
        "profile": exportConfig.profileLabel,
        "expectAudioOutput": true,
        "removeAudio": exportConfig.removeAudio,
        "muteOriginal": muteOriginal,
        "segmentCount": effectiveSegments.count,
        "audioTrackCount": audioTracks.count
      ])
      return .error("E_AUDIO_DROPPED|Audio could not be preserved in the exported video")
    }

    guard CMTimeCompare(composition.duration, .zero) > 0 else {
      return .error("E_NO_VIDEO_TRACK|No video track in source")
    }

    let hasOverlay = overlayPath != nil && !(overlayPath?.isEmpty ?? true)
    let normalizedMatrix = normalizedColorMatrix(filterMatrix)
    let effectiveFilterId = normalizedMatrix == nil ? filterId : nil
    let tuning = resolvedColorTuning(filterId: effectiveFilterId, brightness: brightness, contrast: contrast)
    let hasColorAdjustments =
      abs(tuning.brightness) > 0.01 ||
      abs(tuning.contrast - 1.0) > 0.01 ||
      abs(tuning.saturation - 1.0) > 0.01
    let hasRgbScaleAdjustments =
      abs(tuning.redScale - 1.0) > 0.01 ||
      abs(tuning.greenScale - 1.0) > 0.01 ||
      abs(tuning.blueScale - 1.0) > 0.01
    let videoComposition = buildFrameVideoComposition(
      composition: composition,
      renderSize: CGSize(width: exportConfig.outputWidth, height: exportConfig.outputHeight),
      overlayPath: hasOverlay ? overlayPath : nil,
      filterId: effectiveFilterId,
      filterMatrix: normalizedMatrix,
      brightness: hasColorAdjustments || hasRgbScaleAdjustments || normalizedMatrix != nil ? brightness : 0,
      contrast: hasColorAdjustments || hasRgbScaleAdjustments || normalizedMatrix != nil ? contrast : 1,
      frameRate: exportConfig.frameRate
    )

    let outUrl = URL(fileURLWithPath: outputPath)
    try? FileManager.default.removeItem(at: outUrl)

    let exportDurationTime = composition.duration
    let exportDurationSeconds = CMTimeGetSeconds(exportDurationTime)
    guard exportDurationSeconds.isFinite && exportDurationSeconds > 0 else {
      return .error("E_INVALID_TRIM|Composed video duration is invalid")
    }

    if preferExportSession {
      let exportSessionResult = runExportSessionFallback(
        composition: composition,
        videoComposition: videoComposition,
        audioMixInputParams: audioMixInputParams,
        outputURL: outUrl,
        duration: exportDurationTime,
        preserveAudioExpected: preserveAudioExpected
      )
      if let path = exportSessionResult.path {
        emitFlutterEvent(sink, [
          "type": "telemetry",
          "platform": "ios",
          "stage": "export",
          "status": "ok",
          "engine": "avexportsession_primary",
          "profile": exportConfig.profileLabel
        ])
        emitFlutterEvent(sink, ["path": path])
        return .success(path: path)
      }
      emitFlutterEvent(sink, [
        "type": "telemetry",
        "platform": "ios",
        "stage": "export",
        "status": "warning",
        "engine": "avexportsession_primary",
        "profile": exportConfig.profileLabel,
        "reason": exportSessionResult.error ?? "AVAssetExportSession failed"
      ])
      try? FileManager.default.removeItem(at: outUrl)
    }

    guard let reader = try? AVAssetReader(asset: composition) else {
      return .error("E_READER|Could not create asset reader")
    }
    let videoTracks = composition.tracks(withMediaType: .video)
    guard !videoTracks.isEmpty else {
      return .error("E_NO_VIDEO_TRACK|No video track in source")
    }
    let videoOutputSettings: [String: Any] = [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
    ]
    let videoOutput = AVAssetReaderVideoCompositionOutput(
      videoTracks: videoTracks,
      videoSettings: videoOutputSettings
    )
    videoOutput.videoComposition = videoComposition
    guard reader.canAdd(videoOutput) else {
      return .error("E_READER_START|Could not configure video reader output")
    }
    reader.add(videoOutput)

    var audioOutput: AVAssetReaderAudioMixOutput?
    let readableAudioTracks = composition.tracks(withMediaType: .audio)
    if !readableAudioTracks.isEmpty {
      let audioOutputSettings: [String: Any] = [
        AVFormatIDKey: kAudioFormatLinearPCM,
        AVLinearPCMBitDepthKey: 16,
        AVLinearPCMIsBigEndianKey: false,
        AVLinearPCMIsFloatKey: false,
        AVLinearPCMIsNonInterleaved: false
      ]
      let out = AVAssetReaderAudioMixOutput(
        audioTracks: readableAudioTracks,
        audioSettings: audioOutputSettings
      )
      if !audioMixInputParams.isEmpty {
        let mix = AVMutableAudioMix()
        mix.inputParameters = audioMixInputParams
        out.audioMix = mix
      }
      if reader.canAdd(out) {
        reader.add(out)
        audioOutput = out
      } else if preserveAudioExpected {
        return .error("E_AUDIO|Could not configure audio reader output")
      }
    }
    reader.timeRange = CMTimeRange(start: .zero, duration: exportDurationTime)

    guard let writer = try? AVAssetWriter(outputURL: outUrl, fileType: .mp4) else {
      return .error("E_WRITER|Could not create asset writer")
    }
    let videoSettings: [String: Any] = [
      AVVideoCodecKey: AVVideoCodecType.h264,
      AVVideoWidthKey: exportConfig.outputWidth,
      AVVideoHeightKey: exportConfig.outputHeight,
      AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: exportConfig.bitrate,
        AVVideoExpectedSourceFrameRateKey: exportConfig.frameRate
      ]
    ]
    let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
    videoInput.expectsMediaDataInRealTime = false
    guard writer.canAdd(videoInput) else {
      return .error("E_WRITER_INPUT|Video writer input could not be added")
    }
    writer.add(videoInput)

    var audioInput: AVAssetWriterInput?
    if audioOutput != nil {
      let audioSettings: [String: Any] = [
        AVFormatIDKey: kAudioFormatMPEG4AAC,
        AVSampleRateKey: audioSampleRate,
        AVNumberOfChannelsKey: audioChannels,
        AVEncoderBitRateKey: aacBitRate
      ]
      let inAudio = AVAssetWriterInput(mediaType: .audio, outputSettings: audioSettings)
      inAudio.expectsMediaDataInRealTime = false
      if writer.canAdd(inAudio) {
        writer.add(inAudio)
        audioInput = inAudio
      } else if preserveAudioExpected {
        return .error("E_AUDIO|Could not configure audio writer input")
      }
    }

    guard writer.startWriting() else {
      return .error("E_WRITER|Could not start asset writer")
    }
    guard reader.startReading() else {
      let readerStartMessage = describeNativeError(reader.error, fallback: "Could not start asset reader")
      writer.cancelWriting()
      try? FileManager.default.removeItem(at: outUrl)
      let fallbackResult = runExportSessionFallback(
        composition: composition,
        videoComposition: videoComposition,
        audioMixInputParams: audioMixInputParams,
        outputURL: outUrl,
        duration: exportDurationTime,
        preserveAudioExpected: preserveAudioExpected
      )
      if let fallback = fallbackResult.path {
        emitFlutterEvent(sink, [
          "type": "telemetry",
          "platform": "ios",
          "stage": "export",
          "status": "ok",
          "engine": "avexportsession_fallback",
          "profile": exportConfig.profileLabel,
          "readerStartFallback": true
        ])
        emitFlutterEvent(sink, ["path": fallback])
        return .success(path: fallback)
      }
      let fallbackMessage = fallbackResult.error ?? "AVAssetExportSession fallback failed"
      return .error("E_READER_START|\(readerStartMessage); fallback=\(fallbackMessage)")
    }
    writer.startSession(atSourceTime: .zero)

    let writeQueue = DispatchQueue(label: "com.neosenth.vihi.avcomposition.writer")
    let completionGroup = DispatchGroup()
    var writeError: String?
    var videoDone = false
    var audioDone = (audioOutput == nil || audioInput == nil)
    let durationSec = max(0.001, exportDurationSeconds)

    completionGroup.enter()
    videoInput.requestMediaDataWhenReady(on: writeQueue) {
      while videoInput.isReadyForMoreMediaData {
        if self.isCancelled() {
          writeError = "E_CANCELLED|Export cancelled"
          videoInput.markAsFinished()
          videoDone = true
          completionGroup.leave()
          return
        }
        guard let sample = videoOutput.copyNextSampleBuffer() else {
          videoInput.markAsFinished()
          videoDone = true
          completionGroup.leave()
          return
        }
        let pts = CMSampleBufferGetPresentationTimeStamp(sample)
        let progress = max(0.0, min(1.0, CMTimeGetSeconds(pts) / durationSec))
        emitFlutterEvent(self.sink, ["progress": progress])
        if !videoInput.append(sample) {
          writeError = "E_WRITER_APPEND|Failed to append video sample"
          videoInput.markAsFinished()
          videoDone = true
          completionGroup.leave()
          return
        }
      }
    }

    if let audioOutput, let audioInput {
      completionGroup.enter()
      audioInput.requestMediaDataWhenReady(on: writeQueue) {
        while audioInput.isReadyForMoreMediaData {
          if self.isCancelled() {
            writeError = "E_CANCELLED|Export cancelled"
            audioInput.markAsFinished()
            audioDone = true
            completionGroup.leave()
            return
          }
          guard let sample = audioOutput.copyNextSampleBuffer() else {
            audioInput.markAsFinished()
            audioDone = true
            completionGroup.leave()
            return
          }
          if !audioInput.append(sample) {
            writeError = "E_AUDIO_APPEND|Failed to append audio sample"
            audioInput.markAsFinished()
            audioDone = true
            completionGroup.leave()
            return
          }
        }
      }
    }

    while !(videoDone && audioDone) {
      if isCancelled() {
        writeError = "E_CANCELLED|Export cancelled"
        break
      }
      usleep(50_000)
    }
    completionGroup.wait()

    if let writeError {
      reader.cancelReading()
      writer.cancelWriting()
      return .error(writeError)
    }
    if reader.status == .failed {
      writer.cancelWriting()
      return .error("E_READER|\(reader.error?.localizedDescription ?? "Reader failed")")
    }

    let finishSem = DispatchSemaphore(value: 0)
    writer.finishWriting {
      finishSem.signal()
    }
    finishSem.wait()

    if writer.status != .completed {
      return .error("E_WRITER|\(writer.error?.localizedDescription ?? "Export failed")")
    }
    let attrs = try? FileManager.default.attributesOfItem(atPath: outputPath)
    let bytes = (attrs?[.size] as? NSNumber)?.intValue ?? 0
    if bytes <= 0 {
      return .error("E_OUTPUT_INVALID|Output file is missing or empty")
    }
    if preserveAudioExpected && !inspectLocalMedia(path: outputPath).hasAudioTrack {
      return .error("E_AUDIO_DROPPED|Audio could not be preserved in the exported video")
    }
    emitFlutterEvent(sink, [
      "type": "telemetry",
      "platform": "ios",
      "stage": "audio",
      "status": "ok",
      "engine": "avcomposition",
      "strategy": muteOriginal ? "muted" : "avcomposition_native",
      "fallbackAttempted": "none",
      "fallbackResult": "none",
    ])
    emitFlutterEvent(sink, ["path": outputPath])
    return .success(path: outputPath)
  }
}

final class VideoExportProgressStreamHandler: NSObject, FlutterStreamHandler {
  private let plugin: VideoExportPlugin

  init(plugin: VideoExportPlugin) {
    self.plugin = plugin
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    plugin.setEventSink(events)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    plugin.setEventSink(nil)
    return nil
  }
}

final class VideoThumbnailEventsStreamHandler: NSObject, FlutterStreamHandler {
  private let plugin: VideoExportPlugin

  init(plugin: VideoExportPlugin) {
    self.plugin = plugin
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    plugin.setThumbnailEventSink(events)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    plugin.setThumbnailEventSink(nil)
    return nil
  }
}
