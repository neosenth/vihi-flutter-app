package com.neosenth.vihi

import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaExtractor
import android.media.MediaFormat
import android.util.Log
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.atomic.AtomicBoolean

private const val TAG = "AudioPipeline"
private const val OUT_SAMPLE_RATE = 44100
private const val OUT_CHANNELS = 2
private const val AAC_BIT_RATE = 128_000
private const val AAC_MIME = MediaFormat.MIMETYPE_AUDIO_AAC

/**
 * Decodes one audio source to 16-bit PCM at native sample rate and channels.
 * Returns (ByteBuffer, sampleRate, channelCount) or null if no audio track or error.
 */
internal fun decodeAudioToPcm(
    path: String,
    startUs: Long,
    durationUs: Long,
    cancelled: AtomicBoolean
): Triple<ByteBuffer, Int, Int>? {
    var extractor: MediaExtractor? = null
    var decoder: MediaCodec? = null
    try {
        extractor = MediaExtractor()
        extractor.setDataSource(path)
        var trackIndex = -1
        for (i in 0 until extractor.trackCount) {
            val format = extractor.getTrackFormat(i)
            val mime = format.getString(MediaFormat.KEY_MIME) ?: continue
            if (mime.startsWith("audio/")) {
                trackIndex = i
                break
            }
        }
        if (trackIndex < 0) return null

        extractor.selectTrack(trackIndex)
        extractor.seekTo(startUs, MediaExtractor.SEEK_TO_CLOSEST_SYNC)
        val format = extractor.getTrackFormat(trackIndex)
        val mime = format.getString(MediaFormat.KEY_MIME) ?: return null
        val sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
        val channelCount = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)

        decoder = MediaCodec.createDecoderByType(mime)
        decoder.configure(format, null, null, 0)
        decoder.start()

        val endUs = startUs + durationUs
        val chunks = mutableListOf<ByteArray>()
        var totalSize = 0
        var inputDone = false
        var outputDone = false

        while (!outputDone && !cancelled.get()) {
            if (!inputDone) {
                val inputIndex = decoder.dequeueInputBuffer(10_000)
                if (inputIndex >= 0) {
                    val buffer = decoder.getInputBuffer(inputIndex) ?: break
                    val sampleSize = extractor.readSampleData(buffer, 0)
                    val sampleTime = extractor.sampleTime
                    if (sampleSize < 0 || sampleTime < 0 || sampleTime >= endUs) {
                        decoder.queueInputBuffer(inputIndex, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                        inputDone = true
                    } else {
                        decoder.queueInputBuffer(inputIndex, 0, sampleSize, sampleTime, 0)
                        extractor.advance()
                    }
                }
            }

            val bufferInfo = MediaCodec.BufferInfo()
            val outputIndex = decoder.dequeueOutputBuffer(bufferInfo, 10_000)
            when {
                outputIndex == MediaCodec.INFO_TRY_AGAIN_LATER -> { }
                outputIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> { }
                outputIndex >= 0 -> {
                    if (bufferInfo.size > 0) {
                        val buf = decoder.getOutputBuffer(outputIndex)!!
                        val copy = ByteArray(bufferInfo.size)
                        buf.position(bufferInfo.offset)
                        buf.get(copy, 0, bufferInfo.size)
                        chunks.add(copy)
                        totalSize += bufferInfo.size
                    }
                    decoder.releaseOutputBuffer(outputIndex, false)
                    if ((bufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) outputDone = true
                }
            }
        }

        decoder.stop()
        decoder.release()
        decoder = null
        extractor.release()
        extractor = null

        if (totalSize == 0) return null
        val out = ByteBuffer.allocate(totalSize).order(ByteOrder.nativeOrder())
        chunks.forEach { out.put(it) }
        out.flip()
        return Triple(out, sampleRate, channelCount)
    } catch (e: Exception) {
        Log.e(TAG, "Decode audio failed: $path", e)
        return null
    } finally {
        decoder?.stop()
        decoder?.release()
        extractor?.release()
    }
}

/**
 * Resamples PCM to 44100 Hz stereo and mixes with volume into a single buffer.
 * Each input is (pcm 16-bit LE, sampleRate, channelCount). Output is 44100 stereo 16-bit.
 */
internal fun resampleAndMix(
    segments: List<Triple<ByteBuffer, Int, Int>>,
    volumes: List<Float>,
    durationUs: Long,
    cancelled: AtomicBoolean,
    offsetsUs: List<Long> = emptyList()
): ByteBuffer? {
    val outFrames = ((durationUs * OUT_SAMPLE_RATE) / 1_000_000).toInt() * OUT_CHANNELS
    val outSize = outFrames * 2
    val mix = ByteBuffer.allocate(outSize).order(ByteOrder.nativeOrder())
    val mixShort = mix.asShortBuffer()

    for (i in segments.indices) {
        if (cancelled.get()) return null
        val (pcm, sampleRate, channelCount) = segments[i]
        val vol = volumes[i].coerceIn(0f, 1f)
        if (vol <= 0f) continue
        val offsetUs = if (i < offsetsUs.size) offsetsUs[i].coerceAtLeast(0L) else 0L
        val offsetFramesOut = ((offsetUs * OUT_SAMPLE_RATE) / 1_000_000L).toInt()
        pcm.rewind()
        val inShort = pcm.asShortBuffer()
        val inFramesTotal = inShort.remaining() / channelCount
        val outFramesStereo = outFrames / OUT_CHANNELS
        for (f in 0 until outFramesStereo) {
            if (f < offsetFramesOut) continue
            val outFrameAfterOffset = f - offsetFramesOut
            val tUs = (f * 1_000_000L) / OUT_SAMPLE_RATE
            if (tUs >= durationUs) break
            val inFrameIdx = (outFrameAfterOffset * sampleRate.toLong()) / OUT_SAMPLE_RATE
            if (inFrameIdx >= inFramesTotal) break
            val inIdx = (inFrameIdx * channelCount).toInt()
            inShort.position(inIdx.coerceAtMost(inShort.capacity() - channelCount))
            var left: Int
            var right: Int
            when (channelCount) {
                1 -> {
                    val s = inShort.get().toInt()
                    left = s
                    right = s
                }
                else -> {
                    left = inShort.get().toInt()
                    right = if (channelCount >= 2) inShort.get().toInt() else left
                }
            }
            val pos = f * OUT_CHANNELS
            if (pos + 1 < mixShort.capacity()) {
                val curL = mixShort.get(pos).toInt()
                val curR = mixShort.get(pos + 1).toInt()
                mixShort.put(pos, (curL + (left * vol).toInt().coerceIn(-32768, 32767)).toShort())
                mixShort.put(pos + 1, (curR + (right * vol).toInt().coerceIn(-32768, 32767)).toShort())
            }
        }
    }
    mix.rewind()
    return mix
}

/**
 * Encodes 16-bit PCM (44100 stereo) to AAC and returns (output format, list of samples with PTS).
 */
internal fun encodePcmToAac(
    pcm: ByteBuffer,
    durationUs: Long,
    cancelled: AtomicBoolean
): Pair<MediaFormat, List<AudioEncodedSample>>? {
    var encoder: MediaCodec? = null
    try {
        val format = MediaFormat.createAudioFormat(AAC_MIME, OUT_SAMPLE_RATE, OUT_CHANNELS).apply {
            setInteger(MediaFormat.KEY_BIT_RATE, AAC_BIT_RATE)
            setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
        }
        encoder = MediaCodec.createEncoderByType(AAC_MIME)
        encoder.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        encoder.start()

        val samples = mutableListOf<AudioEncodedSample>()
        var outputFormat: MediaFormat? = null
        var inputDone = false
        var outputDone = false
        var presentationTimeUs = 0L
        val bufferInfo = MediaCodec.BufferInfo()
        val frameSize = 4096

        while (!outputDone && !cancelled.get()) {
            if (!inputDone) {
                val inputIndex = encoder.dequeueInputBuffer(10_000)
                if (inputIndex >= 0) {
                    val buffer = encoder.getInputBuffer(inputIndex) ?: break
                    buffer.clear()
                    val toRead = minOf(frameSize, pcm.remaining())
                    if (toRead <= 0) {
                        encoder.queueInputBuffer(inputIndex, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                        inputDone = true
                    } else {
                        val chunk = ByteArray(toRead)
                        pcm.get(chunk)
                        buffer.put(chunk)
                        encoder.queueInputBuffer(inputIndex, 0, toRead, presentationTimeUs, 0)
                        presentationTimeUs += (toRead / (OUT_CHANNELS * 2) * 1_000_000L) / OUT_SAMPLE_RATE
                    }
                }
            }

            val outputIndex = encoder.dequeueOutputBuffer(bufferInfo, 10_000)
            when {
                outputIndex == MediaCodec.INFO_TRY_AGAIN_LATER -> { }
                outputIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                    outputFormat = encoder.outputFormat
                }
                outputIndex >= 0 -> {
                    if (bufferInfo.size > 0) {
                        val buf = encoder.getOutputBuffer(outputIndex)!!
                        val copy = ByteBuffer.allocate(bufferInfo.size)
                        buf.position(bufferInfo.offset)
                        copy.put(buf)
                        copy.flip()
                        val info = MediaCodec.BufferInfo().apply {
                            set(0, bufferInfo.size, bufferInfo.presentationTimeUs, bufferInfo.flags)
                        }
                        samples.add(AudioEncodedSample(copy, info))
                    }
                    encoder.releaseOutputBuffer(outputIndex, false)
                    if ((bufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) outputDone = true
                }
            }
        }

        encoder.stop()
        encoder.release()
        encoder = null
        val outFormat = outputFormat ?: format
        return Pair(outFormat, samples)
    } catch (e: Exception) {
        Log.e(TAG, "AAC encode failed", e)
        return null
    } finally {
        encoder?.stop()
        encoder?.release()
    }
}

internal data class AudioEncodedSample(val buffer: ByteBuffer, val info: MediaCodec.BufferInfo)
