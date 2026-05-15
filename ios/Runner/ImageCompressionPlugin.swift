import Flutter
import Foundation
import ImageIO
import UniformTypeIdentifiers
import UIKit

final class ImageCompressionPlugin: NSObject {
  private static let maxConvertedDimension: CGFloat = 4096
  private let queue = DispatchQueue(label: "com.neosenth.vihi.image_compression", qos: .userInitiated)

  func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "compressToJpeg":
      guard let args = call.arguments as? [String: Any],
            let inputPath = args["inputPath"] as? String,
            let outputPath = args["outputPath"] as? String else {
        result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing image compression paths", details: nil))
        return
      }

      let quality = Self.intValue(args["quality"], defaultValue: 85).clamped(to: 1...100)
      let maxWidth = Self.optionalPositiveInt(args["maxWidth"])
      let maxHeight = Self.optionalPositiveInt(args["maxHeight"])

      queue.async {
        do {
          let path = try autoreleasepool {
            try self.compressToJpeg(
              inputPath: inputPath,
              outputPath: outputPath,
              quality: quality,
              maxWidth: maxWidth,
              maxHeight: maxHeight
            )
          }
          DispatchQueue.main.async {
            result(path)
          }
        } catch {
          try? FileManager.default.removeItem(atPath: outputPath)
          DispatchQueue.main.async {
            result(
              FlutterError(
                code: "IMAGE_COMPRESSION_FAILED",
                message: error.localizedDescription,
                details: nil
              )
            )
          }
        }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func compressToJpeg(
    inputPath: String,
    outputPath: String,
    quality: Int,
    maxWidth: Int?,
    maxHeight: Int?
  ) throws -> String {
    let inputURL = URL(fileURLWithPath: inputPath)
    let outputURL = URL(fileURLWithPath: outputPath)

    guard FileManager.default.fileExists(atPath: inputPath) else {
      throw ImageCompressionError.inputNotFound
    }

    guard let source = CGImageSourceCreateWithURL(inputURL as CFURL, nil) else {
      throw ImageCompressionError.decodeFailed
    }

    let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
    let sourceWidth = Self.cgFloatValue(properties?[kCGImagePropertyPixelWidth])
    let sourceHeight = Self.cgFloatValue(properties?[kCGImagePropertyPixelHeight])
    let maxPixelSize = Self.maxPixelSize(
      sourceWidth: sourceWidth,
      sourceHeight: sourceHeight,
      maxWidth: maxWidth,
      maxHeight: maxHeight
    )

    let thumbnailOptions: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
      kCGImageSourceShouldCacheImmediately: true,
    ]

    guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary) else {
      throw ImageCompressionError.decodeFailed
    }

    try FileManager.default.createDirectory(
      at: outputURL.deletingLastPathComponent(),
      withIntermediateDirectories: true
    )

    guard let destination = CGImageDestinationCreateWithURL(
      outputURL as CFURL,
      UTType.jpeg.identifier as CFString,
      1,
      nil
    ) else {
      throw ImageCompressionError.outputCreationFailed
    }

    let destinationOptions: [CFString: Any] = [
      kCGImageDestinationLossyCompressionQuality: Double(quality) / 100.0,
    ]
    CGImageDestinationAddImage(destination, image, destinationOptions as CFDictionary)

    guard CGImageDestinationFinalize(destination) else {
      throw ImageCompressionError.outputCreationFailed
    }

    return outputPath
  }

  private static func intValue(_ value: Any?, defaultValue: Int) -> Int {
    if let value = value as? Int {
      return value
    }
    if let value = value as? NSNumber {
      return value.intValue
    }
    return defaultValue
  }

  private static func optionalPositiveInt(_ value: Any?) -> Int? {
    let parsed = intValue(value, defaultValue: 0)
    return parsed > 0 ? parsed : nil
  }

  private static func cgFloatValue(_ value: Any?) -> CGFloat? {
    if let value = value as? CGFloat {
      return value
    }
    if let value = value as? NSNumber {
      return CGFloat(value.doubleValue)
    }
    return nil
  }

  private static func maxPixelSize(
    sourceWidth: CGFloat?,
    sourceHeight: CGFloat?,
    maxWidth: Int?,
    maxHeight: Int?
  ) -> Int {
    guard let sourceWidth, let sourceHeight, sourceWidth > 0, sourceHeight > 0 else {
      return max(maxWidth ?? 4096, maxHeight ?? 4096)
    }

    let widthLimit = CGFloat(maxWidth ?? Int(min(sourceWidth, maxConvertedDimension)))
    let heightLimit = CGFloat(maxHeight ?? Int(min(sourceHeight, maxConvertedDimension)))
    let scale = min(1.0, widthLimit / sourceWidth, heightLimit / sourceHeight)
    return max(1, Int(ceil(max(sourceWidth * scale, sourceHeight * scale))))
  }
}

private enum ImageCompressionError: LocalizedError {
  case inputNotFound
  case decodeFailed
  case outputCreationFailed

  var errorDescription: String? {
    switch self {
    case .inputNotFound:
      return "Input image file was not found."
    case .decodeFailed:
      return "Input image could not be decoded."
    case .outputCreationFailed:
      return "Compressed JPEG could not be written."
    }
  }
}

private extension Comparable {
  func clamped(to range: ClosedRange<Self>) -> Self {
    min(max(self, range.lowerBound), range.upperBound)
  }
}
