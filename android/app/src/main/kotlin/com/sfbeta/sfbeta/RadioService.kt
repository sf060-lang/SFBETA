package com.sfbeta.sfbeta

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaMetadata
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * Radyo ve Araç Modu çalarken uygulamayı ayakta tutar; bildirimi ve
 * direksiyon/kulaklık tuşlarını yönetir. Sesi uygulamanın kendisi çalar.
 */
class RadioService : Service() {
    companion object {
        private const val CHANNEL = "radyo"
        private const val NOTE = 41

        /** Tuşlara basılınca uygulamaya iletilir. */
        var commands: ((String) -> Unit)? = null

        private var instance: RadioService? = null
        private var title = ""
        private var text = ""
        private var state = "paused"

        /** Gösterilecek bir yayın var mı? */
        var active = false
            private set

        fun show(context: Context, title: String, text: String, state: String) {
            this.title = title
            this.text = text
            this.state = state
            active = true
            val running = instance
            if (running != null) {
                running.refresh()
                return
            }
            try {
                context.startService(Intent(context, RadioService::class.java))
            } catch (e: Exception) {
                // Uygulama arkadayken başlatılamaz; yayın yine de çalar.
            }
        }

        fun hide(context: Context) {
            active = false
            context.stopService(Intent(context, RadioService::class.java))
        }
    }

    private lateinit var session: MediaSession
    private lateinit var audio: AudioManager
    private lateinit var wake: PowerManager.WakeLock
    private var focusRequest: AudioFocusRequest? = null
    private var focused = false

    private val attributes: AudioAttributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()

    private val focusListener = AudioManager.OnAudioFocusChangeListener { change ->
        when (change) {
            // Başka bir müzik ya da video uygulaması açıldı.
            AudioManager.AUDIOFOCUS_LOSS -> {
                focused = false
                send("pause")
            }
            // Arama ya da yol tarifi: yayın sürer, ses kısa süre susar.
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> send("mute")
            AudioManager.AUDIOFOCUS_GAIN -> {
                focused = true
                send("unmute")
            }
        }
    }

    /** Kulaklık çıkınca ya da Bluetooth kopunca ses dışarı verilmesin. */
    private val unplugged = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = send("pause")
    }

    private fun send(command: String) {
        commands?.invoke(command)
    }

    override fun onBind(intent: Intent?): IBinder? = null

    @Suppress("DEPRECATION")
    override fun onCreate() {
        super.onCreate()
        instance = this
        audio = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        wake = (getSystemService(Context.POWER_SERVICE) as PowerManager)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "sfbeta:radyo")
        wake.setReferenceCounted(false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .createNotificationChannel(
                    NotificationChannel(
                        CHANNEL, "Radyo", NotificationManager.IMPORTANCE_LOW
                    )
                )
        }
        session = MediaSession(this, "SFBETA")
        session.setFlags(
            MediaSession.FLAG_HANDLES_MEDIA_BUTTONS or
                MediaSession.FLAG_HANDLES_TRANSPORT_CONTROLS
        )
        session.setCallback(object : MediaSession.Callback() {
            override fun onPlay() = send("play")
            override fun onPause() = send("pause")
            override fun onStop() = send("stop")
            override fun onSkipToNext() = send("next")
            override fun onSkipToPrevious() = send("previous")
        })
        session.isActive = true
        registerReceiver(unplugged, IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY))
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val command = intent?.action
        if (command != null) send(command)
        if (active) refresh() else stopSelf()
        return START_NOT_STICKY
    }

    private fun refresh() {
        val playing = state != "paused"
        session.setMetadata(
            MediaMetadata.Builder()
                .putString(MediaMetadata.METADATA_KEY_TITLE, title)
                .putString(MediaMetadata.METADATA_KEY_ARTIST, text)
                .build()
        )
        session.setPlaybackState(
            PlaybackState.Builder()
                .setActions(
                    PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or
                        PlaybackState.ACTION_PLAY_PAUSE or PlaybackState.ACTION_STOP or
                        PlaybackState.ACTION_SKIP_TO_NEXT or
                        PlaybackState.ACTION_SKIP_TO_PREVIOUS
                )
                .setState(
                    when (state) {
                        "playing" -> PlaybackState.STATE_PLAYING
                        "connecting" -> PlaybackState.STATE_BUFFERING
                        else -> PlaybackState.STATE_PAUSED
                    },
                    PlaybackState.PLAYBACK_POSITION_UNKNOWN, 1f
                )
                .build()
        )
        if (playing) {
            wake.acquire(12 * 60 * 60 * 1000L)
            requestFocus()
        } else if (wake.isHeld) {
            wake.release()
        }
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTE, notification(playing),
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                )
            } else {
                startForeground(NOTE, notification(playing))
            }
        } catch (e: Exception) {
            // Sistem izin vermezse yayın yine de çalar.
        }
    }

    @Suppress("DEPRECATION")
    private fun requestFocus() {
        if (focused) return
        val answer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = focusRequest ?: AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                .setAudioAttributes(attributes)
                .setOnAudioFocusChangeListener(focusListener)
                .build()
                .also { focusRequest = it }
            audio.requestAudioFocus(request)
        } else {
            audio.requestAudioFocus(
                focusListener, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN
            )
        }
        focused = answer == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    @Suppress("DEPRECATION")
    private fun abandonFocus() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focusRequest?.let { audio.abandonAudioFocusRequest(it) }
        } else {
            audio.abandonAudioFocus(focusListener)
        }
        focused = false
    }

    private fun action(icon: Int, label: String, command: String): Notification.Action {
        val intent = PendingIntent.getService(
            this, command.hashCode(),
            Intent(this, RadioService::class.java).setAction(command),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        @Suppress("DEPRECATION")
        return Notification.Action.Builder(icon, label, intent).build()
    }

    @Suppress("DEPRECATION")
    private fun notification(playing: Boolean): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            Notification.Builder(this, CHANNEL) else Notification.Builder(this)
        packageManager.getLaunchIntentForPackage(packageName)?.let {
            builder.setContentIntent(
                PendingIntent.getActivity(this, 0, it, PendingIntent.FLAG_IMMUTABLE)
            )
        }
        return builder
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setContentTitle(title)
            .setContentText(text)
            .setOngoing(playing)
            .setShowWhen(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .addAction(action(android.R.drawable.ic_media_previous, "Önceki", "previous"))
            .addAction(
                if (playing) action(android.R.drawable.ic_media_pause, "Duraklat", "pause")
                else action(android.R.drawable.ic_media_play, "Oynat", "play")
            )
            .addAction(action(android.R.drawable.ic_media_next, "Sonraki", "next"))
            .addAction(
                action(android.R.drawable.ic_menu_close_clear_cancel, "Kapat", "stop")
            )
            .setStyle(
                Notification.MediaStyle()
                    .setMediaSession(session.sessionToken)
                    .setShowActionsInCompactView(0, 1, 2)
            )
            .build()
    }

    /** Uygulama son uygulamalardan kapatılınca yayın da durur. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        send("stop")
        stopSelf()
    }

    override fun onDestroy() {
        instance = null
        unregisterReceiver(unplugged)
        abandonFocus()
        if (wake.isHeld) wake.release()
        session.release()
        super.onDestroy()
    }
}
