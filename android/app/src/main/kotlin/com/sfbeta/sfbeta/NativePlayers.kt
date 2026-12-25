package com.sfbeta.sfbeta

import android.content.Context
import android.net.Uri
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.util.concurrent.Executors
import org.videolan.libvlc.LibVLC
import org.videolan.libvlc.Media

/**
 * Yedek oynatıcılar: VLC (libVLC) ve Android'in kendi oynatıcısı. Diğer
 * oynatıcılar bir yayını açamazsa Dart tarafı bunları sırayla dener.
 */
class NativePlayers(
    private val context: Context,
    private val textures: TextureRegistry,
    messenger: BinaryMessenger
) : MethodChannel.MethodCallHandler {

    private interface Engine {
        fun play()
        fun pause()
        fun seekTo(ms: Long)
        fun state(): Map<String, Any>
        fun tracks(kind: String): List<Map<String, Any?>>

        /** [track] null ise altyazı kapanır; diğer türlerde bir şey yapmaz. */
        fun selectTrack(kind: String, track: Int?)
        fun setSpeed(speed: Float)
        fun setVolume(percent: Int)
        fun release()
    }

    private class Entry(val engine: Engine, val texture: TextureRegistry.SurfaceProducer)

    private val channel = MethodChannel(messenger, "sfbeta/players")
    private val players = HashMap<Int, Entry>()

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val id = call.argument<Int>("id") ?: 0
        val engine = players[id]?.engine
        try {
            when (call.method) {
                "create" -> {
                    result.success(create(id, call))
                    return
                }
                "play" -> engine?.play()
                "pause" -> engine?.pause()
                "seekTo" -> engine?.seekTo((call.argument<Number>("ms") ?: 0).toLong())
                "state" -> {
                    result.success(engine?.state())
                    return
                }
                "tracks" -> {
                    result.success(engine?.tracks(call.argument<String>("kind") ?: ""))
                    return
                }
                "selectTrack" -> engine?.selectTrack(
                    call.argument<String>("kind") ?: "", call.argument<Int>("track")
                )
                "speed" -> engine?.setSpeed((call.argument<Number>("speed") ?: 1).toFloat())
                "volume" -> engine?.setVolume(call.argument<Int>("percent") ?: 100)
                "release" -> players.remove(id)?.let {
                    it.engine.release()
                }
                else -> {
                    result.notImplemented()
                    return
                }
            }
            result.success(null)
        } catch (e: Throwable) {
            result.error("player_failed", e.toString(), null)
        }
    }

    private fun create(id: Int, call: MethodCall): Long {
        val url = call.argument<String>("url")!!
        val headers = call.argument<Map<String, String>>("headers") ?: emptyMap()
        val timeout = call.argument<Int>("timeout") ?: 30
        val texture = textures.createSurfaceProducer()
        texture.setSize(WIDTH, HEIGHT)
        try {
            val engine = if (call.argument<String>("kind") == "vlc")
                VlcEngine(id, url, headers, timeout, texture)
            else SystemEngine(id, url, headers, texture)
            players[id] = Entry(engine, texture)
        } catch (e: Throwable) {
            texture.release()
            throw e
        }
        return texture.id()
    }

    private fun send(id: Int, type: String, extra: Map<String, Any?> = emptyMap()) {
        if (players.containsKey(id)) {
            channel.invokeMethod("event", mapOf("id" to id, "type" to type) + extra)
        }
    }

    fun releaseAll() {
        channel.setMethodCallHandler(null)
        val all = players.values.toList()
        players.clear()
        all.forEach { it.engine.release() }
    }

    private inner class VlcEngine(
        id: Int,
        url: String,
        headers: Map<String, String>,
        timeout: Int,
        private val texture: TextureRegistry.SurfaceProducer
    ) : Engine {
        private val vlc: LibVLC
        private val player: org.videolan.libvlc.MediaPlayer

        init {
            // Kitaplık bu işlemci için yoksa libVLC uygulamayı kapatabilir;
            // önce kendimiz deneriz.
            try {
                System.loadLibrary("c++_shared")
            } catch (_: UnsatisfiedLinkError) {
            }
            System.loadLibrary("vlc")
            vlc = LibVLC(
                context,
                arrayListOf(
                    "--no-video-title-show",
                    // Görüntü en-boy oranı korunarak yüzeye çizilir.
                    "--vout=gles2,none",
                    "--network-caching=1500",
                    "--http-reconnect"
                )
            )
            player = org.videolan.libvlc.MediaPlayer(vlc)
            val out = player.getVLCVout()
            out.setVideoSurface(texture.getSurface(), null)
            out.setWindowSize(WIDTH, HEIGHT)
            out.attachViews()
            player.setEventListener(org.videolan.libvlc.MediaPlayer.EventListener { e ->
                when (e.type) {
                    org.videolan.libvlc.MediaPlayer.Event.Playing -> send(id, "playing")
                    org.videolan.libvlc.MediaPlayer.Event.Paused -> send(id, "paused")
                    org.videolan.libvlc.MediaPlayer.Event.TimeChanged -> send(id, "started")
                    org.videolan.libvlc.MediaPlayer.Event.Vout ->
                        if (e.getVoutCount() > 0) send(id, "started")
                    org.videolan.libvlc.MediaPlayer.Event.Buffering ->
                        send(id, "buffering", mapOf("value" to (e.getBuffering() < 100f)))
                    org.videolan.libvlc.MediaPlayer.Event.EndReached -> send(id, "ended")
                    org.videolan.libvlc.MediaPlayer.Event.EncounteredError ->
                        send(id, "error", mapOf("message" to "VLC yayını açamadı"))
                }
            })
            val media = Media(vlc, Uri.parse(url))
            media.setHWDecoderEnabled(true, false)
            for ((key, value) in headers) {
                when (key.lowercase()) {
                    "user-agent" -> media.addOption(":http-user-agent=$value")
                    "referer" -> media.addOption(":http-referrer=$value")
                }
            }
            media.addOption(":ipv4-timeout=${timeout * 1000}")
            player.setMedia(media)
            media.release()
            player.play()
        }

        override fun play() {
            player.play()
        }

        override fun pause() {
            player.pause()
        }

        override fun seekTo(ms: Long) {
            player.setTime(ms)
        }

        override fun state(): Map<String, Any> {
            val video = player.getCurrentVideoTrack()
            return mapOf(
                "position" to maxOf(0L, player.getTime()),
                "duration" to maxOf(0L, player.getLength()),
                "width" to (video?.width ?: 0),
                "height" to (video?.height ?: 0)
            )
        }

        override fun tracks(kind: String): List<Map<String, Any?>> {
            val (list, current) = when (kind) {
                "audio" -> player.getAudioTracks() to player.getAudioTrack()
                "subtitle" -> player.getSpuTracks() to player.getSpuTrack()
                else -> player.getVideoTracks() to player.getVideoTrack()
            }
            // -1 "kapalı" seçeneğidir; onu uygulama kendisi gösterir.
            return list.orEmpty().filter { it.id >= 0 }.map {
                mapOf("id" to it.id, "name" to it.name, "selected" to (it.id == current))
            }
        }

        override fun selectTrack(kind: String, track: Int?) {
            when (kind) {
                "audio" -> if (track != null) player.setAudioTrack(track)
                "subtitle" -> player.setSpuTrack(track ?: -1)
                "video" -> if (track != null) player.setVideoTrack(track)
            }
        }

        override fun setSpeed(speed: Float) {
            player.setRate(speed)
        }

        override fun setVolume(percent: Int) {
            player.setVolume(percent)
        }

        override fun release() {
            player.setEventListener(null as org.videolan.libvlc.MediaPlayer.EventListener?)
            // Durdurma ağı bekleyebilir; ekranı dondurmasın.
            background.execute {
                try {
                    player.stop()
                    player.getVLCVout().detachViews()
                    player.release()
                    vlc.release()
                } catch (_: Throwable) {
                }
                main.post { texture.release() }
            }
        }
    }

    private inner class SystemEngine(
        id: Int,
        url: String,
        headers: Map<String, String>,
        private val texture: TextureRegistry.SurfaceProducer
    ) : Engine {
        private val player = android.media.MediaPlayer()
        private var prepared = false
        private var speed = 1f

        init {
            player.setSurface(texture.getSurface())
            player.setOnPreparedListener {
                prepared = true
                it.start()
                send(id, "playing")
                send(id, "started")
            }
            player.setOnVideoSizeChangedListener { _, w, h ->
                if (w > 0 && h > 0) {
                    send(id, "size", mapOf("aspect" to w.toDouble() / h.toDouble()))
                }
            }
            player.setOnInfoListener { _, what, _ ->
                when (what) {
                    android.media.MediaPlayer.MEDIA_INFO_BUFFERING_START ->
                        send(id, "buffering", mapOf("value" to true))
                    android.media.MediaPlayer.MEDIA_INFO_BUFFERING_END,
                    android.media.MediaPlayer.MEDIA_INFO_VIDEO_RENDERING_START ->
                        send(id, "buffering", mapOf("value" to false))
                }
                false
            }
            player.setOnCompletionListener { send(id, "ended") }
            player.setOnErrorListener { _, what, extra ->
                send(id, "error", mapOf("message" to "Android oynatıcı hatası ($what, $extra)"))
                true
            }
            player.setDataSource(context, Uri.parse(url), headers)
            player.prepareAsync()
        }

        override fun play() {
            if (!prepared) return
            player.start()
            if (speed != 1f) applySpeed()
        }

        override fun pause() {
            if (prepared) player.pause()
        }

        override fun seekTo(ms: Long) {
            if (prepared) player.seekTo(ms.toInt())
        }

        override fun state(): Map<String, Any> =
            if (!prepared) emptyMap()
            else mapOf(
                "position" to player.currentPosition,
                "duration" to maxOf(0, player.duration),
                "width" to player.videoWidth,
                "height" to player.videoHeight
            )

        override fun tracks(kind: String): List<Map<String, Any?>> {
            if (!prepared || kind != "audio") return emptyList()
            val type = android.media.MediaPlayer.TrackInfo.MEDIA_TRACK_TYPE_AUDIO
            val current = player.getSelectedTrack(type)
            return player.trackInfo.withIndex()
                .filter { it.value.trackType == type }
                .map {
                    mapOf(
                        "id" to it.index,
                        "name" to "",
                        "language" to it.value.language,
                        "selected" to (it.index == current)
                    )
                }
        }

        override fun selectTrack(kind: String, track: Int?) {
            if (prepared && kind == "audio" && track != null) player.selectTrack(track)
        }

        override fun setSpeed(speed: Float) {
            this.speed = speed
            // Duraklatılmışken hız vermek yayını başlatır; oynayınca verilir.
            if (prepared && player.isPlaying) applySpeed()
        }

        private fun applySpeed() {
            player.playbackParams = player.playbackParams.setSpeed(speed)
        }

        override fun setVolume(percent: Int) {
            player.setVolume(percent / 100f, percent / 100f)
        }

        override fun release() {
            player.setOnErrorListener(null)
            player.setOnCompletionListener(null)
            background.execute {
                try {
                    player.release()
                } catch (_: Throwable) {
                }
                main.post { texture.release() }
            }
        }
    }

    private companion object {
        const val WIDTH = 1920
        const val HEIGHT = 1080
        val background = Executors.newCachedThreadPool()
        val main = android.os.Handler(android.os.Looper.getMainLooper())
    }
}
