package org.ayilavan.thiruppugazh

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer
import java.nio.LongBuffer
import java.util.concurrent.Executors
import kotlin.math.pow
import kotlin.math.roundToInt

/**
 * Speaks Tamil on the phone, with no network, using the Kuyil voice model
 * (Zhagaram Labs) and the PiVo vocoder through ONNX Runtime.
 *
 * Dart sends phone ids with a stretch and a minimum length for each; this
 * returns the audio and how long each phone lasts, and plays it.
 */
class KuyilVoice(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, CHANNEL)
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private val player = Executors.newSingleThreadExecutor()
    private val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    // Touched only on [worker].
    private var models: Models? = null

    /** The clip playing now. Replaced or cancelled on the main thread. */
    @Volatile private var playback: Playback? = null
    private var focus: AudioFocusRequest? = null

    private class Models(val acoustic: OrtSession, val conditioning: OrtSession, val step: OrtSession)

    private class Playback {
        @Volatile var cancelled = false
    }

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "synthesize" -> synthesize(call, result)
                "play" -> play(call.arguments as ByteArray, result)
                "stop" -> {
                    stop()
                    result.success(null)
                }
                "release" -> {
                    stop()
                    worker.execute { closeModels() }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        stop()
        worker.execute { closeModels() }
        worker.shutdown()
        player.shutdown()
    }

    // region Synthesis

    private fun synthesize(call: MethodCall, result: MethodChannel.Result) {
        val tokens = call.argument<LongArray>("tokens")!!
        val stretch = call.argument<FloatArray>("stretch")!!
        val floor = call.argument<LongArray>("floor")!!
        val voice = call.argument<Int>("voice")!!
        worker.execute {
            try {
                val started = System.nanoTime()
                val (pcm, durations) = speak(tokens, stretch, floor, voice.toLong())
                val ms = (System.nanoTime() - started) / 1_000_000
                Log.d(TAG, "${pcm.size / 32} ms of speech in $ms ms")
                main.post { result.success(mapOf("pcm" to pcm, "durations" to durations)) }
            } catch (e: Throwable) {
                // Throwable: a missing native library is an Error, not an Exception.
                Log.e(TAG, "Speech failed", e)
                main.post { result.error("speech", e.message, null) }
            }
        }
    }

    private fun loadModels(env: OrtEnvironment): Models = models ?: run {
        fun open(name: String): OrtSession {
            val bytes = context.assets.open("kuyil/$name").use { it.readBytes() }
            return OrtSession.SessionOptions().use {
                // Tiny models: more threads only add overhead.
                it.setIntraOpNumThreads(1)
                env.createSession(bytes, it)
            }
        }
        Models(open("acoustic.onnx"), open("conditioning.onnx"), open("vocoder_step.onnx")).also { models = it }
    }

    private fun closeModels() {
        models?.run {
            acoustic.close()
            conditioning.close()
            step.close()
        }
        models = null
    }

    private fun speak(tokens: LongArray, stretch: FloatArray, floor: LongArray, voice: Long): Pair<ByteArray, LongArray> {
        val env = OrtEnvironment.getEnvironment()
        val m = loadModels(env)
        val shape = longArrayOf(1, tokens.size.toLong())
        val inputs = mapOf(
            "tokens" to OnnxTensor.createTensor(env, LongBuffer.wrap(tokens), shape),
            "voice" to OnnxTensor.createTensor(env, LongBuffer.wrap(longArrayOf(voice)), longArrayOf(1)),
            "stretch" to OnnxTensor.createTensor(env, FloatBuffer.wrap(stretch), shape),
            "floor" to OnnxTensor.createTensor(env, LongBuffer.wrap(floor), shape),
        )
        val features: FloatArray
        val durations: LongArray
        try {
            m.acoustic.run(inputs).use { out ->
                features = floats(out.get(0) as OnnxTensor)
                val d = (out.get(1) as OnnxTensor).longBuffer
                durations = LongArray(d.remaining()).also { d.get(it) }
            }
        } finally {
            inputs.values.forEach { it.close() }
        }
        return vocode(env, m, features) to durations
    }

    /**
     * PiVo's loop: each 10 ms frame, seen with its neighbours, gives four
     * steps of 40 samples; the vocoder's state goes from step to step.
     */
    private fun vocode(env: OrtEnvironment, m: Models, features: FloatArray): ByteArray {
        val frames = features.size / FEATURES
        val pcm = ByteBuffer.allocate(frames * FRAME_SAMPLES * 2).order(ByteOrder.LITTLE_ENDIAN)
        if (frames == 0) return pcm.array()

        // The first and last frames are repeated at the edges.
        val padded = FloatArray((frames + 2) * FEATURES)
        features.copyInto(padded, FEATURES)
        features.copyInto(padded, 0, 0, FEATURES)
        features.copyInto(padded, (frames + 1) * FEATURES, (frames - 1) * FEATURES, frames * FEATURES)
        val periods = LongArray(frames + 2) {
            val pitch = padded[it * FEATURES + PITCH].coerceIn(-10f, 10f)
            Math.rint(256.0 / 2.0.pow(pitch + 1.5)).coerceIn(32.0, 255.0).toLong()
        }

        val n = (frames + 2).toLong()
        val conditioning = OnnxTensor.createTensor(env, FloatBuffer.wrap(padded), longArrayOf(1, n, FEATURES.toLong())).use { f ->
            OnnxTensor.createTensor(env, LongBuffer.wrap(periods), longArrayOf(1, n)).use { p ->
                m.conditioning.run(mapOf("features" to f, "periods" to p)).use { floats(it.get(0) as OnnxTensor) }
            }
        }

        val zeros = STATES.map { (_, size) ->
            OnnxTensor.createTensor(env, FloatBuffer.allocate(size), longArrayOf(1, size.toLong()))
        }
        var state: List<OnnxTensor> = zeros
        var previous: OrtSession.Result? = null
        val samples = FloatArray(STEP_SAMPLES)
        var last = 0.0
        try {
            for (frame in 0 until frames) {
                OnnxTensor.createTensor(env, LongBuffer.wrap(longArrayOf(periods[frame + 1])), longArrayOf(1)).use { period ->
                    for (step in 0 until 4) {
                        val at = frame * 4 * STEP_CONDITIONING + step * STEP_CONDITIONING
                        val slice = FloatBuffer.wrap(conditioning, at, STEP_CONDITIONING).slice()
                        val out = OnnxTensor.createTensor(env, slice, longArrayOf(1, STEP_CONDITIONING.toLong())).use { c ->
                            val inputs = HashMap<String, OnnxTensor>()
                            inputs["conditioning"] = c
                            inputs["period"] = period
                            STATES.forEachIndexed { i, (name, _) -> inputs[name] = state[i] }
                            m.step.run(inputs)
                        }
                        // The old state belongs to the previous result, so
                        // that is closed only now that it has been read.
                        previous?.close()
                        previous = out
                        state = STATES.indices.map { out.get(it + 1) as OnnxTensor }
                        (out.get(0) as OnnxTensor).floatBuffer.get(samples)
                        for (s in samples) {
                            last = s + DE_EMPHASIS * last
                            pcm.putShort((last.coerceIn(-1.0, 1.0) * 32767).roundToInt().toShort())
                        }
                    }
                }
            }
        } finally {
            previous?.close()
            zeros.forEach { it.close() }
        }
        return pcm.array()
    }

    private fun floats(t: OnnxTensor): FloatArray =
        t.floatBuffer.let { b -> FloatArray(b.remaining()).also { b.get(it) } }

    // endregion

    // region Playback

    /** Answers true when the clip was heard to its end, false when stopped. */
    private fun play(pcm: ByteArray, result: MethodChannel.Result) {
        playback?.cancelled = true
        if (pcm.isEmpty()) {
            result.success(true)
            return
        }
        if (!takeFocus()) {
            result.success(false)
            return
        }
        val current = Playback()
        playback = current
        player.execute {
            try {
                playClip(pcm, current)
                main.post { result.success(!current.cancelled) }
            } catch (e: Exception) {
                Log.e(TAG, "Playback failed", e)
                main.post { result.error("playback", e.message, null) }
            }
        }
    }

    private fun playClip(pcm: ByteArray, current: Playback) {
        val track = AudioTrack.Builder()
            .setAudioAttributes(attributes)
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(SAMPLE_RATE)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build(),
            )
            .setTransferMode(AudioTrack.MODE_STATIC)
            .setBufferSizeInBytes(pcm.size)
            .build()
        try {
            track.write(pcm, 0, pcm.size)
            val total = pcm.size / 2
            // Never wait forever if the phone's audio stalls.
            val deadline = System.nanoTime() + (total * 1000L / SAMPLE_RATE + 3000) * 1_000_000
            track.play()
            while (!current.cancelled && track.playbackHeadPosition < total && System.nanoTime() < deadline) {
                val ms = track.playbackHeadPosition * 1000L / SAMPLE_RATE
                main.post { if (!current.cancelled) channel.invokeMethod("position", ms) }
                Thread.sleep(POSITION_INTERVAL_MS)
            }
            if (current.cancelled) track.pause()
        } finally {
            track.release()
        }
    }

    private fun stop() {
        playback?.cancelled = true
        playback = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let { audio.abandonAudioFocusRequest(it) }
            focus = null
        }
    }

    /** Pauses other apps' sound; a call or another player then stops ours. */
    private fun takeFocus(): Boolean {
        // Before Android 8 the voice simply mixes with other sound.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || focus != null) return true
        val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
            .setAudioAttributes(attributes)
            .setWillPauseWhenDucked(true)
            .setOnAudioFocusChangeListener({ change -> if (change < 0) stop() }, main)
            .build()
        if (audio.requestAudioFocus(request) != AudioManager.AUDIOFOCUS_REQUEST_GRANTED) return false
        focus = request
        return true
    }

    private val attributes: AudioAttributes by lazy {
        AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()
    }

    // endregion

    companion object {
        private const val TAG = "KuyilVoice"
        private const val CHANNEL = "org.ayilavan.thiruppugazh/voice"
        private const val SAMPLE_RATE = 16000
        private const val FEATURES = 20
        private const val PITCH = 18
        private const val FRAME_SAMPLES = 160
        private const val STEP_SAMPLES = 40
        private const val STEP_CONDITIONING = 80
        private const val DE_EMPHASIS = 0.85
        private const val POSITION_INTERVAL_MS = 40L

        /** The vocoder's state, in the order the model returns it. */
        private val STATES = listOf("memory" to 256, "gru1" to 160, "gru2" to 128, "gru3" to 128, "frame_state" to 164)
    }
}
