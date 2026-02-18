package com.neosenth.vihi

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Paint
import android.media.MediaMetadataRetriever
import android.util.Log
import java.io.File
import java.io.FileOutputStream

private const val TAG = "FrameExtractor"
private const val TARGET_WIDTH = 1080
private const val TARGET_HEIGHT = 1920
private const val JPEG_QUALITY = 90

/**
 * Extracts a single frame at [timeMs] (milliseconds), scales to fit 1080×1920 with black padding,
 * optionally draws [overlayPath] on top, applies brightness/contrast, and writes JPEG to [outputPath].
 * Returns output path on success, null on failure.
 */
internal fun extractFrameAtTime(
    videoPath: String,
    timeMs: Int,
    outputPath: String,
    overlayPath: String?,
    brightness: Float,
    contrast: Float
): String? {
    var retriever: MediaMetadataRetriever? = null
    try {
        val file = File(videoPath)
        if (!file.exists()) {
            Log.e(TAG, "Video file not found: $videoPath")
            return null
        }

        retriever = MediaMetadataRetriever()
        retriever.setDataSource(videoPath)
        val timeUs = timeMs.toLong() * 1000L
        val frame = retriever.getFrameAtTime(timeUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
        retriever.release()
        retriever = null

        if (frame == null || frame.width <= 0 || frame.height <= 0) {
            Log.e(TAG, "No frame at $timeMs ms")
            return null
        }

        val outBitmap = Bitmap.createBitmap(TARGET_WIDTH, TARGET_HEIGHT, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(outBitmap)
        canvas.drawColor(android.graphics.Color.BLACK)

        val srcW = frame.width.toFloat()
        val srcH = frame.height.toFloat()
        val dstW = TARGET_WIDTH.toFloat()
        val dstH = TARGET_HEIGHT.toFloat()
        val scale = minOf(dstW / srcW, dstH / srcH)
        val drawW = (srcW * scale).toInt()
        val drawH = (srcH * scale).toInt()
        val left = ((dstW - drawW) / 2f).toInt()
        val top = ((dstH - drawH) / 2f).toInt()

        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        canvas.drawBitmap(frame, null, android.graphics.Rect(left, top, left + drawW, top + drawH), paint)
        frame.recycle()

        if (!overlayPath.isNullOrEmpty()) {
            val overlayFile = File(overlayPath)
            if (overlayFile.exists()) {
                val overlay = android.graphics.BitmapFactory.decodeFile(overlayPath) ?: run {
                    Log.w(TAG, "Could not decode overlay: $overlayPath")
                    null
                }
                if (overlay != null) {
                    canvas.drawBitmap(overlay, 0f, 0f, paint)
                    overlay.recycle()
                }
            }
        }

        val colorMatrix = ColorMatrix(floatArrayOf(
            contrast, 0f, 0f, 0f, brightness,
            0f, contrast, 0f, 0f, brightness,
            0f, 0f, contrast, 0f, brightness,
            0f, 0f, 0f, 1f, 0f
        ))
        paint.colorFilter = ColorMatrixColorFilter(colorMatrix)
        val finalBitmap = Bitmap.createBitmap(TARGET_WIDTH, TARGET_HEIGHT, Bitmap.Config.ARGB_8888)
        val finalCanvas = Canvas(finalBitmap)
        finalCanvas.drawBitmap(outBitmap, 0f, 0f, paint)
        outBitmap.recycle()

        FileOutputStream(outputPath).use { fos ->
            finalBitmap.compress(Bitmap.CompressFormat.JPEG, JPEG_QUALITY, fos)
        }
        finalBitmap.recycle()

        return outputPath
    } catch (e: Exception) {
        Log.e(TAG, "extractFrameAtTime failed", e)
        File(outputPath).takeIf { it.exists() }?.delete()
        return null
    } finally {
        retriever?.release()
    }
}

/**
 * Lightweight frame extraction for timeline thumbnails.
 * Resizes to fit within [maxWidth] x [maxHeight] while maintaining aspect ratio.
 * No overlays or color filters.
 */
internal fun extractThumbnail(
    videoPath: String,
    timeMs: Int,
    outputPath: String,
    quality: Int,
    maxHeight: Int,
    maxWidth: Int
): String? {
    var retriever: MediaMetadataRetriever? = null
    try {
        val file = File(videoPath)
        if (!file.exists()) return null

        retriever = MediaMetadataRetriever()
        retriever.setDataSource(videoPath)
        val timeUs = timeMs.toLong() * 1000L
        // OPTION_CLOSEST_SYNC is faster and sufficient for thumbnails
        val frame = retriever.getFrameAtTime(timeUs, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
        
        if (frame == null) return null

        val originalWidth = frame.width
        val originalHeight = frame.height
        var newWidth = originalWidth
        var newHeight = originalHeight

        if (maxHeight > 0 && maxWidth > 0) {
            // Scale to fit within box
            val ratio = kotlin.math.min(maxWidth.toFloat() / originalWidth, maxHeight.toFloat() / originalHeight)
            newWidth = (originalWidth * ratio).toInt()
            newHeight = (originalHeight * ratio).toInt()
        } else if (maxHeight > 0) {
            val ratio = maxHeight.toFloat() / originalHeight
            newWidth = (originalWidth * ratio).toInt()
            newHeight = maxHeight
        } else if (maxWidth > 0) {
            val ratio = maxWidth.toFloat() / originalWidth
            newWidth = maxWidth
            newHeight = (originalHeight * ratio).toInt()
        }

        val scaledBitmap = if (newWidth != originalWidth || newHeight != originalHeight) {
            Bitmap.createScaledBitmap(frame, newWidth, newHeight, true)
        } else {
            frame
        }
        
        if (scaledBitmap != frame) {
            frame.recycle()
        }

        FileOutputStream(outputPath).use { fos ->
            scaledBitmap.compress(Bitmap.CompressFormat.JPEG, quality, fos)
        }
        
        if (scaledBitmap != frame) {
            scaledBitmap.recycle()
        }

        return outputPath
    } catch (e: Exception) {
        Log.e(TAG, "extractThumbnail failed", e)
        try { File(outputPath).delete() } catch (_: Exception) {}
        return null
    } finally {
        retriever?.release()
    }
}
