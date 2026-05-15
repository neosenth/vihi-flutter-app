package com.neosenth.vihi

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

class ImageCompressionPlugin : MethodChannel.MethodCallHandler {
  private val executor: ExecutorService = Executors.newSingleThreadExecutor()
  private val mainHandler = Handler(Looper.getMainLooper())

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "compressToJpeg" -> handleCompressToJpeg(call, result)
      else -> result.notImplemented()
    }
  }

  fun shutdown() {
    executor.shutdown()
  }

  private fun handleCompressToJpeg(call: MethodCall, result: MethodChannel.Result) {
    val inputPath = call.argument<String>("inputPath")
    val outputPath = call.argument<String>("outputPath")
    if (inputPath.isNullOrBlank() || outputPath.isNullOrBlank()) {
      result.error("INVALID_ARGUMENTS", "Missing image compression paths", null)
      return
    }

    val quality = (call.argument<Int>("quality") ?: DefaultQuality).coerceIn(1, 100)
    val maxWidth = call.argument<Int>("maxWidth")?.takeIf { it > 0 }
    val maxHeight = call.argument<Int>("maxHeight")?.takeIf { it > 0 }

    executor.execute {
      try {
        val path = compressToJpeg(
          inputPath = inputPath,
          outputPath = outputPath,
          quality = quality,
          maxWidth = maxWidth,
          maxHeight = maxHeight
        )
        mainHandler.post { result.success(path) }
      } catch (error: Exception) {
        File(outputPath).delete()
        mainHandler.post {
          result.error(
            "IMAGE_COMPRESSION_FAILED",
            error.message ?: "Image compression failed",
            null
          )
        }
      }
    }
  }

  private fun compressToJpeg(
    inputPath: String,
    outputPath: String,
    quality: Int,
    maxWidth: Int?,
    maxHeight: Int?
  ): String {
    val inputFile = File(inputPath)
    if (!inputFile.isFile) {
      throw IllegalArgumentException("Input image file was not found.")
    }

    val bounds = BitmapFactory.Options().apply {
      inJustDecodeBounds = true
    }
    BitmapFactory.decodeFile(inputFile.absolutePath, bounds)
    if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
      throw IllegalArgumentException("Input image could not be decoded.")
    }

    val orientation = readExifOrientation(inputFile.absolutePath)
    val swapsDimensions = swapsDimensions(orientation)
    val displayWidth = if (swapsDimensions) bounds.outHeight else bounds.outWidth
    val displayHeight = if (swapsDimensions) bounds.outWidth else bounds.outHeight
    val target = targetSize(displayWidth, displayHeight, maxWidth, maxHeight)

    val decodeOptions = BitmapFactory.Options().apply {
      inPreferredConfig = Bitmap.Config.ARGB_8888
      inSampleSize = calculateInSampleSize(
        width = bounds.outWidth,
        height = bounds.outHeight,
        targetWidth = if (swapsDimensions) target.height else target.width,
        targetHeight = if (swapsDimensions) target.width else target.height
      )
    }

    val decoded = BitmapFactory.decodeFile(inputFile.absolutePath, decodeOptions)
      ?: throw IllegalArgumentException("Input image could not be decoded.")

    var working = decoded
    val oriented = applyExifOrientation(decoded, orientation)
    if (oriented !== decoded) {
      decoded.recycle()
      working = oriented
    }

    val resized = resizeIfNeeded(working, target.width, target.height)
    if (resized !== working) {
      working.recycle()
    }

    try {
      val outputFile = File(outputPath)
      outputFile.parentFile?.mkdirs()
      FileOutputStream(outputFile).use { output ->
        if (!resized.compress(Bitmap.CompressFormat.JPEG, quality, output)) {
          throw IllegalStateException("Compressed JPEG could not be written.")
        }
      }
      return outputFile.absolutePath
    } finally {
      resized.recycle()
    }
  }

  private fun readExifOrientation(path: String): Int {
    return try {
      ExifInterface(path).getAttributeInt(
        ExifInterface.TAG_ORIENTATION,
        ExifInterface.ORIENTATION_NORMAL
      )
    } catch (_: Exception) {
      ExifInterface.ORIENTATION_NORMAL
    }
  }

  private fun targetSize(
    width: Int,
    height: Int,
    maxWidth: Int?,
    maxHeight: Int?
  ): Size {
    val widthLimit = maxWidth ?: min(width, MaxConvertedDimension)
    val heightLimit = maxHeight ?: min(height, MaxConvertedDimension)
    if (width <= widthLimit && height <= heightLimit) {
      return Size(width, height)
    }

    val scale = min(widthLimit.toDouble() / width, heightLimit.toDouble() / height)
    return Size(
      width = max(1, (width * scale).roundToInt()),
      height = max(1, (height * scale).roundToInt())
    )
  }

  private fun calculateInSampleSize(
    width: Int,
    height: Int,
    targetWidth: Int,
    targetHeight: Int
  ): Int {
    if (targetWidth <= 0 || targetHeight <= 0) return 1
    val widthRatio = ceil(width.toDouble() / targetWidth).toInt()
    val heightRatio = ceil(height.toDouble() / targetHeight).toInt()
    val ratio = max(1, max(widthRatio, heightRatio))
    var sampleSize = 1
    while (sampleSize * 2 <= ratio) {
      sampleSize *= 2
    }
    return sampleSize
  }

  private fun resizeIfNeeded(bitmap: Bitmap, maxWidth: Int, maxHeight: Int): Bitmap {
    if (bitmap.width <= maxWidth && bitmap.height <= maxHeight) {
      return bitmap
    }
    val scale = min(maxWidth.toDouble() / bitmap.width, maxHeight.toDouble() / bitmap.height)
    val width = max(1, (bitmap.width * scale).roundToInt())
    val height = max(1, (bitmap.height * scale).roundToInt())
    return Bitmap.createScaledBitmap(bitmap, width, height, true)
  }

  private fun applyExifOrientation(bitmap: Bitmap, orientation: Int): Bitmap {
    val matrix = Matrix()
    when (orientation) {
      ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.preScale(-1f, 1f)
      ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
      ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.preScale(1f, -1f)
      ExifInterface.ORIENTATION_TRANSPOSE -> {
        matrix.postRotate(90f)
        matrix.preScale(-1f, 1f)
      }
      ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
      ExifInterface.ORIENTATION_TRANSVERSE -> {
        matrix.postRotate(-90f)
        matrix.preScale(-1f, 1f)
      }
      ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(-90f)
      else -> return bitmap
    }
    return Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
  }

  private fun swapsDimensions(orientation: Int): Boolean {
    return orientation == ExifInterface.ORIENTATION_TRANSPOSE ||
      orientation == ExifInterface.ORIENTATION_ROTATE_90 ||
      orientation == ExifInterface.ORIENTATION_TRANSVERSE ||
      orientation == ExifInterface.ORIENTATION_ROTATE_270
  }

  private data class Size(val width: Int, val height: Int)

  private companion object {
    const val DefaultQuality = 85
    const val MaxConvertedDimension = 4096
  }
}
