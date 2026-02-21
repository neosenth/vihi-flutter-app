import AVFoundation
import AudioToolbox
import CoreImage
import Flutter
import UIKit

private let targetWidth = 1080
private let targetHeight = 1920
private let audioSampleRate: Int = 44100
private let audioChannels: Int = 2
private let aacBitRate: Int = 128_000
private let frameExtractJpegQuality: CGFloat = 0.9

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

// MARK: - Phase 5: Extract frame (thumbnails)

private func extractFrameAtTime(videoPath: String, timeMs: Int, outputPath: String, overlayPath: String?, brightness: Float, contrast: Float) -> String? {
  let videoURL = URL(fileURLWithPath: videoPath)
  guard FileManager.default.fileExists(atPath: videoPath) else { return nil }
  let asset = AVURLAsset(url: videoURL)
  let generator = AVAssetImageGenerator(asset: asset)
  generator.appliesPreferredTrackTransform = true
  generator.requestedTimeToleranceBefore = .zero
  generator.requestedTimeToleranceAfter = CMTime(seconds: 0.1, preferredTimescale: 600)
  let time = CMTime(seconds: Double(timeMs) / 1000, preferredTimescale: 600)
  var resultImage: CGImage?
  let semaphore = DispatchSemaphore(value: 0)
  generator.generateCGImagesAsynchronously(forTimes: [NSValue(time: time)]) { _, cgImage, _, _, _ in
    resultImage = cgImage
    semaphore.signal()
  }
  semaphore.wait()
  guard let cgImage = resultImage else { return nil }

  let srcW = CGFloat(cgImage.width)
  let srcH = CGFloat(cgImage.height)
  let scale = min(CGFloat(targetWidth) / srcW, CGFloat(targetHeight) / srcH)
  let drawW = srcW * scale
  let drawH = srcH * scale
  let offsetX = (CGFloat(targetWidth) - drawW) / 2
  let offsetY = (CGFloat(targetHeight) - drawH) / 2

  let srcImage = CIImage(cgImage: cgImage)
  let scaleTransform = CGAffineTransform(scaleX: scale, y: scale)
  let moveTransform = CGAffineTransform(translationX: offsetX, y: offsetY)
  let scaledImage = srcImage.transformed(by: scaleTransform.concatenating(moveTransform))
  let blackRect = CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight)
  let blackImage = CIImage(color: CIColor(red: 0, green: 0, blue: 0)).cropped(to: blackRect)
  var composite = scaledImage.composited(over: blackImage)

  let brightnessVal = CGFloat(brightness / 100.0)
  let contrastVal = CGFloat(contrast)
  if let filter = CIFilter(name: "CIColorMatrix") {
    filter.setValue(composite, forKey: kCIInputImageKey)
    filter.setValue(CIVector(x: contrastVal, y: 0, z: 0, w: brightnessVal), forKey: "inputRVector")
    filter.setValue(CIVector(x: 0, y: contrastVal, z: 0, w: brightnessVal), forKey: "inputGVector")
    filter.setValue(CIVector(x: 0, y: 0, z: contrastVal, w: brightnessVal), forKey: "inputBVector")
    filter.setValue(CIVector(x: 0, y: 0, z: 0, w: 1), forKey: "inputAVector")
    if let outImg = filter.outputImage { composite = outImg }
  }

  if let overlayPath = overlayPath, FileManager.default.fileExists(atPath: overlayPath),
     let uiImage = UIImage(contentsOfFile: overlayPath), let overlayCg = uiImage.cgImage {
    let overlayImg = CIImage(cgImage: overlayCg)
    let overlayFlipped = overlayImg.transformed(by: CGAffineTransform(scaleX: 1, y: -1).translatedBy(x: 0, y: -CGFloat(targetHeight)))
    composite = overlayFlipped.composited(over: composite)
  }

  let ciContext = CIContext(options: [.useSoftwareRenderer: false])
  let renderRect = CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight)
  let cropped = composite.cropped(to: renderRect)
  guard let cgOut = ciContext.createCGImage(cropped, from: renderRect) else {
    try? FileManager.default.removeItem(atPath: outputPath)
    return nil
  }
  guard let jpegData = UIImage(cgImage: cgOut).jpegData(compressionQuality: frameExtractJpegQuality) else {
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

private func extractThumbnail(videoPath: String, timeMs: Int, outputPath: String, quality: Int, maxHeight: Int, maxWidth: Int) -> String? {
  let videoURL = URL(fileURLWithPath: videoPath)
  guard FileManager.default.fileExists(atPath: videoPath) else { return nil }
  let asset = AVURLAsset(url: videoURL)
  let generator = AVAssetImageGenerator(asset: asset)
  generator.appliesPreferredTrackTransform = true
  generator.requestedTimeToleranceBefore = .zero
  generator.requestedTimeToleranceAfter = CMTime(seconds: 0.1, preferredTimescale: 600)
  
  if maxHeight > 0 || maxWidth > 0 {
      let w = maxWidth > 0 ? CGFloat(maxWidth) : CGFloat.infinity
      let h = maxHeight > 0 ? CGFloat(maxHeight) : CGFloat.infinity
      generator.maximumSize = CGSize(width: w, height: h)
  }

  let time = CMTime(seconds: Double(timeMs) / 1000, preferredTimescale: 600)
  
  do {
      let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
      let uiImage = UIImage(cgImage: cgImage)
      if let data = uiImage.jpegData(compressionQuality: CGFloat(quality) / 100.0) {
          try data.write(to: URL(fileURLWithPath: outputPath))
          return outputPath
      }
  } catch {
      print("Thumbnail generation failed: \(error)")
  }
  return nil
}

// MARK: - Plugin & stream handler

final class VideoExportPlugin: NSObject {
  private let exportQueue = DispatchQueue(label: "com.neosenth.vihi.video_export")
  private var eventSink: FlutterEventSink?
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
      "stage": stage,
      "status": status,
      "deviceModel": UIDevice.current.model,
      "systemVersion": UIDevice.current.systemVersion
    ]
    if let code, !code.isEmpty { payload["code"] = code }
    if let profile, !profile.isEmpty { payload["profile"] = profile }
    details.forEach { payload[$0.key] = $0.value }
    sink?(payload)
  }

  func setEventSink(_ sink: FlutterEventSink?) {
    eventSink = sink
  }

  func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "export":
      handleExport(call: call, result: result)
    case "cancelExport":
      cancelled = true
      result(nil)
    case "extractFrameAtTime":
      handleExtractFrameAtTime(call: call, result: result)
    case "extractThumbnail":
      handleExtractThumbnail(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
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
    let quality = (args["quality"] as? NSNumber)?.intValue ?? 75
    let maxHeight = (args["maxHeight"] as? NSNumber)?.intValue ?? 0
    let maxWidth = (args["maxWidth"] as? NSNumber)?.intValue ?? 0
    
    exportQueue.async {
      let pathOrNil = extractThumbnail(videoPath: videoPath, timeMs: timeMs, outputPath: outputPath, quality: quality, maxHeight: maxHeight, maxWidth: maxWidth)
      DispatchQueue.main.async {
        if let path = pathOrNil {
          result(["path": path])
        } else {
          result(["error": "Failed to extract thumbnail"])
        }
      }
    }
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
    let brightness = (args["brightness"] as? NSNumber)?.floatValue ?? 0
    let contrast = (args["contrast"] as? NSNumber)?.floatValue ?? 1.0
    exportQueue.async {
      let pathOrNil = extractFrameAtTime(videoPath: videoPath, timeMs: timeMs, outputPath: outputPath, overlayPath: overlayPath, brightness: brightness, contrast: contrast)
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
    let brightness = (args["brightness"] as? NSNumber)?.floatValue ?? 0
    let contrast = (args["contrast"] as? NSNumber)?.floatValue ?? 1.0
    let musicPath = args["musicPath"] as? String
    let voicePath = args["voicePath"] as? String
    let muteOriginal = (args["muteOriginal"] as? NSNumber)?.boolValue ?? false
    let muteMusic = (args["muteMusic"] as? NSNumber)?.boolValue ?? false
    let muteVoiceover = (args["muteVoiceover"] as? NSNumber)?.boolValue ?? false
    let exportProfile = ExportProfile.fromRaw(args["exportProfile"] as? String)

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

    let sessionId = UUID().uuidString
    cancelled = false
    let sink = eventSink
    result(["started": true, "sessionId": sessionId])

    exportQueue.async { [weak self] in
      guard let self = self else { return }
      self.telemetry(
        sink: sink,
        stage: "export",
        status: "start",
        profile: (args["exportProfile"] as? String) ?? "ultra"
      )
      let runner = VideoExportRunner(
        videoPath: resolvedVideoPath,
        trimStartMs: trimStartMs,
        trimEndMs: trimEndMs,
        segments: exportSegments,
        outputPath: outputPath,
        overlayPath: overlayPath,
        brightness: brightness,
        contrast: contrast,
        musicPath: musicPath,
        voicePath: voicePath,
        muteOriginal: muteOriginal,
        muteMusic: muteMusic,
        muteVoiceover: muteVoiceover,
        exportProfile: exportProfile,
        audioTracks: audioTracks,
        eventSink: sink,
        isCancelled: { [weak self] in self?.cancelled ?? true }
      )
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

      let outcome = runner.run()
      if self.cancelled {
        self.telemetry(sink: sink, stage: "export", status: "error", code: "E_CANCELLED")
        sink?(["cancelled": true])
      } else if case .error(let msg) = outcome {
        let (code, message) = self.splitError(msg)
        self.telemetry(sink: sink, stage: "export", status: "error", code: code)
        sink?(["error": ["code": code, "message": message]])
      } else if case .success(let path) = outcome {
        let attrs = try? FileManager.default.attributesOfItem(atPath: path)
        let bytes = (attrs?[.size] as? NSNumber)?.intValue ?? 0
        self.telemetry(
          sink: sink,
          stage: "export",
          status: "ok",
          profile: (args["exportProfile"] as? String) ?? "ultra",
          details: ["outputBytes": bytes]
        )
      }
    }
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

// MARK: - Audio pipeline (Phase 4.8)

private struct AudioSegment {
  let data: Data
  let sampleRate: Int
  let channelCount: Int
}

private func decodeAudioToPcm(assetURL: URL, startSeconds: Double, durationSeconds: Double, isCancelled: () -> Bool) -> AudioSegment? {
  let asset = AVURLAsset(url: assetURL)
  guard let track = asset.tracks(withMediaType: .audio).first else { return nil }
  let startTime = CMTime(seconds: startSeconds, preferredTimescale: 600)
  let timeRange = CMTimeRange(start: startTime, duration: CMTime(seconds: durationSeconds, preferredTimescale: 600))
  guard let reader = try? AVAssetReader(asset: asset) else { return nil }
  reader.timeRange = timeRange
  let outputSettings: [String: Any] = [
    AVFormatIDKey: kAudioFormatLinearPCM,
    AVLinearPCMIsBigEndianKey: false,
    AVLinearPCMIsFloatKey: false,
    AVLinearPCMBitDepthKey: 16,
    "AVLinearPCMIsNonInterleaved": false
  ]
  let output = AVAssetReaderTrackOutput(track: track, outputSettings: outputSettings)
  reader.add(output)
  guard reader.startReading() else { return nil }
  var chunks = Data()
  var sampleRate: Int = 44100
  var channelCount: Int = 2
  while let sampleBuffer = output.copyNextSampleBuffer(), !isCancelled() {
    guard let formatDesc = CMSampleBufferGetFormatDescription(sampleBuffer) else { continue }
    let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(formatDesc)
    guard let basic = asbd?.pointee else { continue }
    sampleRate = Int(basic.mSampleRate)
    channelCount = Int(basic.mChannelsPerFrame)
    guard let block = CMSampleBufferGetDataBuffer(sampleBuffer) else { continue }
    var length = 0
    var dataPtr: UnsafeMutablePointer<Int8>?
    guard CMBlockBufferGetDataPointer(block, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &length, dataPointerOut: &dataPtr) == noErr,
          let ptr = dataPtr, length > 0 else { continue }
    chunks.append(Data(bytes: ptr, count: length))
  }
  guard chunks.count > 0 else { return nil }
  return AudioSegment(data: chunks, sampleRate: sampleRate, channelCount: channelCount)
}

private func resampleAndMix(
  segments: [AudioSegment],
  volumes: [Float],
  durationSeconds: Double,
  isCancelled: () -> Bool,
  offsetsSeconds: [Double] = []
) -> Data? {
  let outFrames = Int(durationSeconds * Double(audioSampleRate)) * audioChannels
  let outBytes = outFrames * 2
  var mix = Data(count: outBytes)
  mix.withUnsafeMutableBytes { mixPtr in
    guard let base = mixPtr.baseAddress?.assumingMemoryBound(to: Int16.self) else { return }
    for (idx, seg) in segments.enumerated() {
      if isCancelled() { return }
      let vol = (idx < volumes.count) ? min(1.0, max(0, Double(volumes[idx]))) : 1.0
      if vol <= 0 { continue }
      let offsetSec = idx < offsetsSeconds.count ? max(0, offsetsSeconds[idx]) : 0
      let offsetFrames = Int(offsetSec * Double(audioSampleRate))
      let inRate = seg.sampleRate
      let inCh = seg.channelCount
      let inFramesTotal = seg.data.count / (2 * inCh)
      let outFramesStereo = outFrames / audioChannels
      seg.data.withUnsafeBytes { inPtr in
        guard let inBase = inPtr.baseAddress?.assumingMemoryBound(to: Int16.self) else { return }
        for f in 0..<outFramesStereo {
          if f < offsetFrames { continue }
          let outFrameAfterOffset = f - offsetFrames
          let tSec = Double(f) / Double(audioSampleRate)
          if tSec >= durationSeconds { break }
          let inFrameIdx = Int((Double(outFrameAfterOffset) * Double(inRate)) / Double(audioSampleRate))
          if inFrameIdx >= inFramesTotal { break }
          let inIdx = inFrameIdx * inCh
          var left: Int32
          var right: Int32
          if inCh == 1 {
            let s = Int32(inBase[inIdx])
            left = s
            right = s
          } else {
            left = Int32(inBase[inIdx])
            right = inCh >= 2 ? Int32(inBase[inIdx + 1]) : left
          }
          let pos = f * audioChannels
          let curL = Int32(base[pos])
          let curR = Int32(base[pos + 1])
          base[pos] = Int16(clamping: curL + Int32(Double(left) * vol))
          base[pos + 1] = Int16(clamping: curR + Int32(Double(right) * vol))
        }
      }
    }
  }
  return mix
}

private func encodePcmToAac(pcmData: Data, durationSeconds: Double, isCancelled: () -> Bool) -> [(CMSampleBuffer, CMTime)]? {
  var inputDesc = AudioStreamBasicDescription(
    mSampleRate: Float64(audioSampleRate),
    mFormatID: kAudioFormatLinearPCM,
    mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked,
    mBytesPerPacket: UInt32(audioChannels * 2),
    mFramesPerPacket: 1,
    mBytesPerFrame: UInt32(audioChannels * 2),
    mChannelsPerFrame: UInt32(audioChannels),
    mBitsPerChannel: 16,
    mReserved: 0
  )
  var outputDesc = AudioStreamBasicDescription(
    mSampleRate: Float64(audioSampleRate),
    mFormatID: kAudioFormatMPEG4AAC,
    mFormatFlags: 0,
    mBytesPerPacket: 0,
    mFramesPerPacket: 1024,
    mBytesPerFrame: 0,
    mChannelsPerFrame: UInt32(audioChannels),
    mBitsPerChannel: 0,
    mReserved: 0
  )
  var converter: AudioConverterRef?
  guard AudioConverterNew(&inputDesc, &outputDesc, &converter) == noErr, let conv = converter else { return nil }
  defer { AudioConverterDispose(conv) }

  var cookieSize: UInt32 = 0
  AudioConverterGetPropertyInfo(conv, kAudioConverterCompressionMagicCookie, &cookieSize, nil)
  var cookie = [UInt8](repeating: 0, count: Int(cookieSize))
  if cookieSize > 0 {
    AudioConverterGetProperty(conv, kAudioConverterCompressionMagicCookie, &cookieSize, &cookie)
  }

  let bytesPerInputPacket = 1024 * (audioChannels * 2)
  var offset = 0
  var presentationTime = CMTime.zero
  let ptsIncrement = CMTime(value: 1024, timescale: CMTimeScale(audioSampleRate))
  var result: [(CMSampleBuffer, CMTime)] = []

  var maxOutSize: UInt32 = 768
  var propSize = UInt32(MemoryLayout<UInt32>.size)
  AudioConverterGetProperty(conv, kAudioConverterPropertyMaximumOutputPacketSize, &propSize, &maxOutSize)

  while offset + bytesPerInputPacket <= pcmData.count, !isCancelled() {
    let inChunk = pcmData.subdata(in: offset..<(offset + bytesPerInputPacket))
    offset += bytesPerInputPacket
    var outData = Data(count: Int(maxOutSize))
    var outSize = UInt32(maxOutSize)
    let status = inChunk.withUnsafeBytes { inPtr in
      outData.withUnsafeMutableBytes { outPtr in
        AudioConverterConvertBuffer(conv, UInt32(bytesPerInputPacket), UnsafeMutableRawPointer(mutating: inPtr.baseAddress!), &outSize, outPtr.baseAddress!)
      }
    }
    if status != noErr { break }
    if outSize == 0 { break }
    outData = outData.prefix(Int(outSize))
    var formatDesc: CMFormatDescription?
    var asbdCopy = outputDesc
    CMAudioFormatDescriptionCreate(allocator: kCFAllocatorDefault, asbd: &asbdCopy, layoutSize: 0, layout: nil, magicCookieSize: Int(cookieSize), magicCookie: &cookie, extensions: nil, formatDescriptionOut: &formatDesc)
    guard let format = formatDesc else { break }
    var blockBuffer: CMBlockBuffer?
    outData.withUnsafeBytes { ptr in
      guard let base = ptr.baseAddress else { return }
      CMBlockBufferCreateWithMemoryBlock(allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: outData.count, blockAllocator: kCFAllocatorDefault, customBlockSource: nil, offsetToData: 0, dataLength: outData.count, flags: 0, blockBufferOut: &blockBuffer)
      CMBlockBufferReplaceDataBytes(with: base, blockBuffer: blockBuffer!, offsetIntoDestination: 0, dataLength: outData.count)
    }
    guard let block = blockBuffer else { break }
    var sampleBuffer: CMSampleBuffer?
    var timing = CMSampleTimingInfo(duration: ptsIncrement, presentationTimeStamp: presentationTime, decodeTimeStamp: .invalid)
    var sampleSize = Int(outSize)
    CMSampleBufferCreate(allocator: kCFAllocatorDefault, dataBuffer: block, dataReady: true, makeDataReadyCallback: nil, refcon: nil, formatDescription: format, sampleCount: 1, sampleTimingEntryCount: 1, sampleTimingArray: &timing, sampleSizeEntryCount: 1, sampleSizeArray: &sampleSize, sampleBufferOut: &sampleBuffer)
    if let sb = sampleBuffer {
      result.append((sb, presentationTime))
    }
    presentationTime = CMTimeAdd(presentationTime, ptsIncrement)
  }
  return result.isEmpty ? nil : result
}

// MARK: - Export runner

private enum ExportOutcome {
  case success(path: String)
  case error(String)
}

private final class VideoExportRunner {
  let videoPath: String
  let trimStartMs: Int
  let trimEndMs: Int
  let segments: [ExportSegment]
  let outputPath: String
  let overlayPath: String?
  let brightness: Float
  let contrast: Float
  let musicPath: String?
  let voicePath: String?
  let muteOriginal: Bool
  let muteMusic: Bool
  let muteVoiceover: Bool
  let exportProfile: ExportProfile
  let audioTracks: [AudioTrackSpec]
  let eventSink: FlutterEventSink?
  let isCancelled: () -> Bool

  private var outputWidth: Int { exportProfile.outputWidth }
  private var outputHeight: Int { exportProfile.outputHeight }
  private var outputBitrate: Int { exportProfile.bitrate }
  private var outputFrameRate: Int { exportProfile.frameRate }

  private func fail(_ code: String, _ message: String) -> String {
    return "\(code)|\(message)"
  }

  init(videoPath: String, trimStartMs: Int, trimEndMs: Int, segments: [ExportSegment], outputPath: String,
       overlayPath: String?, brightness: Float, contrast: Float,
       musicPath: String?, voicePath: String?, muteOriginal: Bool, muteMusic: Bool, muteVoiceover: Bool,
       exportProfile: ExportProfile,
       audioTracks: [AudioTrackSpec] = [],
       eventSink: FlutterEventSink?, isCancelled: @escaping () -> Bool) {
    self.videoPath = videoPath
    self.trimStartMs = max(0, trimStartMs)
    self.trimEndMs = max(trimStartMs, trimEndMs)
    if segments.isEmpty {
      self.segments = [
        ExportSegment(
          videoPath: videoPath,
          trimStartMs: max(0, trimStartMs),
          trimEndMs: max(trimStartMs, trimEndMs)
        )
      ]
    } else {
      self.segments = segments.filter { !$0.videoPath.isEmpty }.map {
        ExportSegment(
          videoPath: $0.videoPath,
          trimStartMs: max(0, $0.trimStartMs),
          trimEndMs: max(max(0, $0.trimStartMs), $0.trimEndMs)
        )
      }
    }
    self.outputPath = outputPath
    self.overlayPath = overlayPath
    self.brightness = brightness
    self.contrast = contrast
    self.musicPath = musicPath
    self.voicePath = voicePath
    self.muteOriginal = muteOriginal
    self.muteMusic = muteMusic
    self.muteVoiceover = muteVoiceover
    self.exportProfile = exportProfile
    self.audioTracks = audioTracks
    self.eventSink = eventSink
    self.isCancelled = isCancelled
  }

  func run() -> ExportOutcome {
    let runStartMs = Int(Date().timeIntervalSince1970 * 1000)
    func telemetry(
      stage: String,
      status: String,
      code: String? = nil,
      details: [String: Any] = [:]
    ) {
      var payload: [String: Any] = [
        "type": "telemetry",
        "platform": "ios",
        "stage": stage,
        "status": status,
        "profile": {
          switch exportProfile {
          case .ultra: return "ultra"
          case .balanced: return "balanced"
          case .safe: return "safe"
          }
        }(),
        "elapsedMs": Int(Date().timeIntervalSince1970 * 1000) - runStartMs
      ]
      if let code, !code.isEmpty { payload["code"] = code }
      details.forEach { payload[$0.key] = $0.value }
      DispatchQueue.main.async { self.eventSink?(payload) }
    }

    telemetry(stage: "export", status: "start")
    let effectiveSegments = segments.filter { $0.durationMs > 0 }
    guard !effectiveSegments.isEmpty else { return .error(fail("E_INVALID_TRIM", "Invalid trim range")) }
    for seg in effectiveSegments where !FileManager.default.fileExists(atPath: seg.videoPath) {
      return .error(fail("E_NOT_FOUND", "Video file not found"))
    }
    let trimDurationMs = effectiveSegments.reduce(0) { $0 + $1.durationMs }
    guard trimDurationMs > 0 else { return .error(fail("E_INVALID_TRIM", "Invalid trim range")) }

    let outputURL = URL(fileURLWithPath: outputPath)
    if FileManager.default.fileExists(atPath: outputPath) {
      try? FileManager.default.removeItem(at: outputURL)
    }

    guard let writer = try? AVAssetWriter(outputURL: outputURL, fileType: .mp4) else {
      return .error(fail("E_WRITER", "Could not create asset writer"))
    }

    let videoSettings: [String: Any] = [
      AVVideoCodecKey: AVVideoCodecType.h264,
      AVVideoWidthKey: outputWidth,
      AVVideoHeightKey: outputHeight,
      AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: outputBitrate,
        AVVideoExpectedSourceFrameRateKey: outputFrameRate
      ]
    ]
    let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
    videoInput.expectsMediaDataInRealTime = false
    guard writer.canAdd(videoInput) else {
      return .error(fail("E_WRITER_INPUT", "Video writer input could not be added"))
    }
    writer.add(videoInput)

    let needOriginal = !muteOriginal
    let needMusic = (musicPath != nil && !musicPath!.isEmpty && !muteMusic)
    let needVoice = (voicePath != nil && !voicePath!.isEmpty && !muteVoiceover)
    let hasExtraTracks = !audioTracks.isEmpty
    let hasAnyAudio = needOriginal || needMusic || needVoice || hasExtraTracks
    var audioSamples: [(CMSampleBuffer, CMTime)] = []
    var audioInput: AVAssetWriterInput?

    if hasAnyAudio {
      let trimDurationSec = Double(trimDurationMs) / 1000
      var mixSegments: [AudioSegment] = []
      var volumes: [Float] = []
      var offsetsSeconds: [Double] = []
      if needOriginal {
        if let originalTimeline = buildOriginalTimelineAudio(segments: effectiveSegments) {
          mixSegments.append(originalTimeline)
          volumes.append(1)
          offsetsSeconds.append(0)
        }
      }
      if needMusic, let path = musicPath, FileManager.default.fileExists(atPath: path), !isCancelled() {
        let url = URL(fileURLWithPath: path)
        if let seg = decodeAudioToPcm(assetURL: url, startSeconds: 0, durationSeconds: trimDurationSec, isCancelled: isCancelled) {
          mixSegments.append(seg)
          volumes.append(1)
          offsetsSeconds.append(0)
        }
      }
      if needVoice, let path = voicePath, FileManager.default.fileExists(atPath: path), !isCancelled() {
        let url = URL(fileURLWithPath: path)
        if let seg = decodeAudioToPcm(assetURL: url, startSeconds: 0, durationSeconds: trimDurationSec, isCancelled: isCancelled) {
          mixSegments.append(seg)
          volumes.append(1)
          offsetsSeconds.append(0)
        }
      }
      
      // Phase 4.5: Multi-track audio mixing
      for track in audioTracks {
        if isCancelled() { break }
        if track.muted { continue }
        if track.startMs >= trimDurationMs { continue }
        let trackDurationMs = max(0, track.endMs - track.startMs)
        guard trackDurationMs > 0 else { continue }
        
        // Decode the file from source start; timeline placement is handled by offsetsSeconds in mixing.
        
        let url = URL(fileURLWithPath: track.path)
        guard FileManager.default.fileExists(atPath: track.path) else { continue }
        
        if let seg = decodeAudioToPcm(assetURL: url, startSeconds: 0, durationSeconds: Double(trackDurationMs) / 1000.0, isCancelled: isCancelled) {
          mixSegments.append(AudioSegment(data: seg.data, sampleRate: seg.sampleRate, channelCount: seg.channelCount))
          volumes.append(track.volume)
          offsetsSeconds.append(Double(track.startMs) / 1000.0)
        }
      }

      if !mixSegments.isEmpty, !isCancelled(),
         let mixed = resampleAndMix(
           segments: mixSegments,
           volumes: volumes,
           durationSeconds: trimDurationSec,
           isCancelled: isCancelled,
           offsetsSeconds: offsetsSeconds
         ),
         let encoded = encodePcmToAac(pcmData: mixed, durationSeconds: trimDurationSec, isCancelled: isCancelled), !encoded.isEmpty {
        audioSamples = encoded
        let audioSettings: [String: Any] = [
          AVFormatIDKey: kAudioFormatMPEG4AAC,
          AVSampleRateKey: audioSampleRate,
          AVNumberOfChannelsKey: audioChannels,
          AVEncoderBitRateKey: aacBitRate
        ]
        audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: audioSettings)
        audioInput?.expectsMediaDataInRealTime = false
        if let audioInput, writer.canAdd(audioInput) {
          writer.add(audioInput)
        } else {
          audioInput = nil
          audioSamples.removeAll()
        }
      }
      if hasAnyAudio && audioSamples.isEmpty {
        return .error(fail("E_AUDIO", "Failed to produce audio track"))
      }
    }

    let pixelBufferAttributes: [String: Any] = [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
      kCVPixelBufferWidthKey as String: outputWidth,
      kCVPixelBufferHeightKey as String: outputHeight
    ]
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(
      assetWriterInput: videoInput,
      sourcePixelBufferAttributes: pixelBufferAttributes
    )

    writer.startWriting()
    writer.startSession(atSourceTime: .zero)

    let ciContext = CIContext(options: [.useSoftwareRenderer: false])
    var overlayImage: CIImage?
    if let overlayPath = overlayPath, FileManager.default.fileExists(atPath: overlayPath),
       let uiImage = UIImage(contentsOfFile: overlayPath),
       let cgImage = uiImage.cgImage {
      overlayImage = CIImage(cgImage: cgImage)
    }

    let totalDurationSec = Double(trimDurationMs) / 1000
    var lastProgressReport: Double = 0
    let finished = DispatchSemaphore(value: 0)
    var finalOutcome: ExportOutcome = .error(fail("E_UNKNOWN", "Unknown"))
    var audioIndex = 0
    var segmentTimelineOffsetSec: Double = 0
    let minVideoFrameStep = 1.0 / 60000.0
    var lastVideoPtsSec = -1.0
    let readerOutputSettings: [String: Any] = [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
    ]

    for seg in effectiveSegments where !isCancelled() {
      telemetry(
        stage: "segment",
        status: "start",
        details: [
          "pathHash": seg.videoPath.hashValue,
          "startMs": seg.trimStartMs,
          "endMs": seg.trimEndMs
        ]
      )
      let videoURL = URL(fileURLWithPath: seg.videoPath)
      let asset = AVURLAsset(url: videoURL)
      guard let track = asset.tracks(withMediaType: .video).first else {
        audioInput?.markAsFinished()
        videoInput.markAsFinished()
        writer.cancelWriting()
        try? FileManager.default.removeItem(at: outputURL)
        return .error(fail("E_NO_VIDEO_TRACK", "No video track"))
      }
      guard let reader = try? AVAssetReader(asset: asset) else {
        audioInput?.markAsFinished()
        videoInput.markAsFinished()
        writer.cancelWriting()
        try? FileManager.default.removeItem(at: outputURL)
        return .error(fail("E_READER", "Could not create asset reader"))
      }
      let trimStart = CMTime(seconds: Double(seg.trimStartMs) / 1000, preferredTimescale: 600)
      let trimDuration = CMTime(seconds: Double(seg.durationMs) / 1000, preferredTimescale: 600)
      let trackTransform = track.preferredTransform
      reader.timeRange = CMTimeRange(start: trimStart, duration: trimDuration)
      let trackOutput = AVAssetReaderTrackOutput(track: track, outputSettings: readerOutputSettings)
      reader.add(trackOutput)
      guard reader.startReading() else {
        audioInput?.markAsFinished()
        videoInput.markAsFinished()
        writer.cancelWriting()
        try? FileManager.default.removeItem(at: outputURL)
        return .error(fail("E_READER_START", "Could not start asset reader"))
      }

      while !isCancelled() {
        guard videoInput.isReadyForMoreMediaData else {
          Thread.sleep(forTimeInterval: 0.01)
          continue
        }
        var reachedSegmentEnd = false
        autoreleasepool {
          guard let sampleBuffer = trackOutput.copyNextSampleBuffer() else {
            reachedSegmentEnd = true
            return
          }
          let presentationTime = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
          let frameTime = CMTimeGetSeconds(presentationTime) - CMTimeGetSeconds(trimStart)
          if frameTime < 0 { return }

          guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
          guard let processed = self.processFrame(
            source: pixelBuffer,
            trackTransform: trackTransform,
            overlay: overlayImage,
            brightness: self.brightness,
            contrast: self.contrast,
            context: ciContext
          ) else { return }

          var timelineTime = segmentTimelineOffsetSec + frameTime
          if timelineTime <= lastVideoPtsSec {
            timelineTime = lastVideoPtsSec + minVideoFrameStep
          }
          lastVideoPtsSec = timelineTime
          let outTime = CMTime(seconds: timelineTime, preferredTimescale: 60000)
          while let audioIn = audioInput, audioIndex < audioSamples.count, CMTimeCompare(audioSamples[audioIndex].1, outTime) <= 0 {
            while !audioIn.isReadyForMoreMediaData { Thread.sleep(forTimeInterval: 0.005) }
            if !audioIn.append(audioSamples[audioIndex].0) {
              audioInput?.markAsFinished()
              videoInput.markAsFinished()
              writer.cancelWriting()
              try? FileManager.default.removeItem(at: outputURL)
              finalOutcome = .error(fail("E_AUDIO_APPEND", "Failed to append audio sample"))
              return
            }
            audioIndex += 1
          }
          if !adaptor.append(processed, withPresentationTime: outTime) {
            audioInput?.markAsFinished()
            videoInput.markAsFinished()
            writer.cancelWriting()
            try? FileManager.default.removeItem(at: outputURL)
            finalOutcome = .error(fail("E_WRITER_APPEND", "Failed to append frame"))
            return
          }
          let progress = min(1.0, timelineTime / totalDurationSec)
          if progress - lastProgressReport >= 0.01 {
            lastProgressReport = progress
            DispatchQueue.main.async { self.eventSink?(["progress": progress]) }
          }
        }
        if reachedSegmentEnd { break }
        if case .error = finalOutcome { return finalOutcome }
      }
      if reader.status == .failed {
        audioInput?.markAsFinished()
        videoInput.markAsFinished()
        writer.cancelWriting()
        try? FileManager.default.removeItem(at: outputURL)
        telemetry(stage: "segment", status: "error", code: "E_READER")
        return .error(fail("E_READER", reader.error?.localizedDescription ?? "Failed reading segment"))
      }
      telemetry(stage: "segment", status: "ok")
      segmentTimelineOffsetSec += Double(seg.durationMs) / 1000
    }

    if !isCancelled() {
      while let audioIn = audioInput, audioIndex < audioSamples.count {
        if !audioIn.isReadyForMoreMediaData { Thread.sleep(forTimeInterval: 0.01); continue }
        if !audioIn.append(audioSamples[audioIndex].0) {
          audioInput?.markAsFinished()
          videoInput.markAsFinished()
          writer.cancelWriting()
          try? FileManager.default.removeItem(at: outputURL)
          return .error(fail("E_AUDIO_APPEND", "Failed to append audio sample"))
        }
        audioIndex += 1
      }
    }

    audioInput?.markAsFinished()
    videoInput.markAsFinished()
    if isCancelled() {
      writer.cancelWriting()
      try? FileManager.default.removeItem(at: outputURL)
      telemetry(stage: "export", status: "error", code: "E_CANCELLED")
      return .error(fail("E_CANCELLED", "cancelled"))
    }
    writer.finishWriting {
      if writer.status == .completed {
        let outPath = self.outputPath
        let fileExists = FileManager.default.fileExists(atPath: outPath)
        let fileSize = (try? FileManager.default.attributesOfItem(atPath: outPath)[.size] as? NSNumber)?.intValue ?? 0
        if fileExists && fileSize > 0 {
          let outAsset = AVURLAsset(url: URL(fileURLWithPath: outPath))
          if !outAsset.tracks(withMediaType: .video).isEmpty {
            finalOutcome = .success(path: outPath)
            telemetry(
              stage: "export",
              status: "ok",
              details: [
                "outputBytes": fileSize,
                "width": outputWidth,
                "height": outputHeight,
                "fps": outputFrameRate,
                "bitrate": outputBitrate
              ]
            )
            DispatchQueue.main.async { self.eventSink?(["path": outPath]) }
          } else {
            finalOutcome = .error(self.fail("E_OUTPUT_INVALID", "Export output has no playable video track"))
            telemetry(stage: "export", status: "error", code: "E_OUTPUT_INVALID")
            try? FileManager.default.removeItem(at: outputURL)
          }
        } else {
          finalOutcome = .error(self.fail("E_OUTPUT_INVALID", "Export output file missing or empty"))
          telemetry(stage: "export", status: "error", code: "E_OUTPUT_INVALID")
          try? FileManager.default.removeItem(at: outputURL)
        }
      } else if writer.status == .failed, let err = writer.error {
        finalOutcome = .error(self.fail("E_WRITER", err.localizedDescription))
        telemetry(stage: "export", status: "error", code: "E_WRITER")
        try? FileManager.default.removeItem(at: outputURL)
      }
      finished.signal()
    }
    finished.wait()
    return finalOutcome
  }

  private func buildOriginalTimelineAudio(segments: [ExportSegment]) -> AudioSegment? {
    var normalizedChunks: [Data] = []
    var totalBytes = 0
    for seg in segments {
      if isCancelled() { return nil }
      let videoURL = URL(fileURLWithPath: seg.videoPath)
      let startSeconds = Double(seg.trimStartMs) / 1000
      let durationSeconds = Double(seg.durationMs) / 1000
      guard durationSeconds > 0 else { continue }
      guard let decoded = decodeAudioToPcm(
        assetURL: videoURL,
        startSeconds: startSeconds,
        durationSeconds: durationSeconds,
        isCancelled: isCancelled
      ) else { continue }
      guard let normalized = resampleAndMix(
        segments: [decoded],
        volumes: [1],
        durationSeconds: durationSeconds,
        isCancelled: isCancelled
      ) else { continue }
      normalizedChunks.append(normalized)
      totalBytes += normalized.count
    }
    guard totalBytes > 0 else { return nil }
    var timeline = Data(capacity: totalBytes)
    normalizedChunks.forEach { timeline.append($0) }
    return AudioSegment(data: timeline, sampleRate: audioSampleRate, channelCount: audioChannels)
  }

  private func processFrame(
    source: CVPixelBuffer,
    trackTransform: CGAffineTransform,
    overlay: CIImage?,
    brightness: Float,
    contrast: Float,
    context: CIContext
  ) -> CVPixelBuffer? {
    let transformed = CIImage(cvPixelBuffer: source).transformed(by: trackTransform)
    let extent = transformed.extent
    let normalizedSource = transformed.transformed(
      by: CGAffineTransform(translationX: -extent.origin.x, y: -extent.origin.y)
    )
    let w = max(1, abs(extent.width))
    let h = max(1, abs(extent.height))
    let scale = min(CGFloat(outputWidth) / w, CGFloat(outputHeight) / h)
    let newW = w * scale
    let newH = h * scale
    let offsetX = (CGFloat(outputWidth) - newW) / 2
    let offsetY = (CGFloat(outputHeight) - newH) / 2

    let scaleTransform = CGAffineTransform(scaleX: scale, y: scale)
    let moveTransform = CGAffineTransform(translationX: offsetX, y: offsetY)
    let scaledImage = normalizedSource.transformed(by: scaleTransform.concatenating(moveTransform))

    let blackRect = CGRect(x: 0, y: 0, width: outputWidth, height: outputHeight)
    let blackImage = CIImage(color: CIColor(red: 0, green: 0, blue: 0)).cropped(to: blackRect)
    var composite = scaledImage.composited(over: blackImage)

    let brightnessVal = CGFloat(brightness / 100.0)
    let contrastVal = CGFloat(contrast)
    if let filter = CIFilter(name: "CIColorMatrix") {
      filter.setValue(composite, forKey: kCIInputImageKey)
      filter.setValue(CIVector(x: contrastVal, y: 0, z: 0, w: brightnessVal), forKey: "inputRVector")
      filter.setValue(CIVector(x: 0, y: contrastVal, z: 0, w: brightnessVal), forKey: "inputGVector")
      filter.setValue(CIVector(x: 0, y: 0, z: contrastVal, w: brightnessVal), forKey: "inputBVector")
      filter.setValue(CIVector(x: 0, y: 0, z: 0, w: 1), forKey: "inputAVector")
      if let outImg = filter.outputImage {
        composite = outImg
      }
    }

    if let overlay = overlay {
      let overlayScaled = overlay.transformed(by: CGAffineTransform(scaleX: 1, y: -1).translatedBy(x: 0, y: -CGFloat(outputHeight)))
      composite = overlayScaled.composited(over: composite)
    }

    var outBuffer: CVPixelBuffer?
    let attrs: [String: Any] = [
      kCVPixelBufferCGImageCompatibilityKey as String: true,
      kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
    ]
    CVPixelBufferCreate(
      kCFAllocatorDefault,
      outputWidth,
      outputHeight,
      kCVPixelFormatType_32BGRA,
      attrs as CFDictionary,
      &outBuffer
    )
    guard let buffer = outBuffer else { return nil }
    let rect = CGRect(x: 0, y: 0, width: outputWidth, height: outputHeight)
    context.render(composite, to: buffer, bounds: rect, colorSpace: CGColorSpaceCreateDeviceRGB())
    return buffer
  }
}
