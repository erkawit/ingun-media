package com.ingun.media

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
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaMetadata
import android.media.MediaMetadataRetriever
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import kotlin.concurrent.thread

/** What plays now, for the lock screen, headset buttons and other apps' sound. Main thread only. */
object Playback {
    /** Tells the app which button was pressed; set while it is alive. */
    var send: ((String, Double) -> Unit)? = null

    var title = ""
    var artist = ""
    var playing = false
    var art: Bitmap? = null
    var session: MediaSession? = null
    private var artOf = ""
    private var focus: AudioFocusRequest? = null
    private var focused = false

    /** Paused by a call or another app, and to go on after it. */
    private var interrupted = false

    fun press(name: String, at: Double = 0.0) {
        if (name != "pause") interrupted = false
        send?.invoke(name, at)
    }

    fun show(c: Context, a: Map<String, Any?>?) {
        if (a == null) {
            playing = false
            interrupted = false
            leaveFocus(c)
            session?.release()
            session = null
            art = null
            artOf = ""
            return PlaybackService.stop(c)
        }
        fun text(k: String) = a[k] as? String ?: ""
        fun ms(k: String) = ((a[k] as? Number ?: 0).toDouble() * 1000).toLong()
        title = text("title")
        artist = text("artist")
        val was = playing
        playing = a["playing"] == true
        val s = session ?: MediaSession(c, "IngUn Media").also {
            it.setCallback(Buttons)
            it.setSessionActivity(PlaybackService.open(c))
            session = it
        }
        val path = text("path")
        if (path != artOf) {
            artOf = path
            art = null
            if (a["video"] != true) findArt(c, path)
        }
        s.setMetadata(
            MediaMetadata.Builder()
                .putString(MediaMetadata.METADATA_KEY_TITLE, title)
                .putString(MediaMetadata.METADATA_KEY_ARTIST, artist)
                .putString(MediaMetadata.METADATA_KEY_ALBUM, text("album"))
                .putLong(MediaMetadata.METADATA_KEY_DURATION, ms("duration"))
                .putBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART, art)
                .build(),
        )
        s.setPlaybackState(
            PlaybackState.Builder()
                .setActions(
                    PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or PlaybackState.ACTION_PLAY_PAUSE or PlaybackState.ACTION_STOP or
                        PlaybackState.ACTION_SKIP_TO_NEXT or PlaybackState.ACTION_SKIP_TO_PREVIOUS or PlaybackState.ACTION_SEEK_TO,
                )
                .setState(if (playing) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED, ms("position"), (a["speed"] as? Number ?: 1).toFloat())
                .build(),
        )
        s.isActive = true
        if (playing) {
            if (!focused || interrupted) takeFocus(c)
            interrupted = false
        } else if (was && !interrupted) {
            leaveFocus(c)
        }
        PlaybackService.update(c)
    }

    private object Buttons : MediaSession.Callback() {
        override fun onPlay() = press("play")
        override fun onPause() = press("pause")
        override fun onStop() = press("stop")
        override fun onSkipToNext() = press("next")
        override fun onSkipToPrevious() = press("previous")
        override fun onSeekTo(pos: Long) = press("seek", pos / 1000.0)
    }

    // Two apps should not sound at once. Android itself lowers the volume for
    // short messages.
    private val onFocus = AudioManager.OnAudioFocusChangeListener { change ->
        when (change) {
            AudioManager.AUDIOFOCUS_LOSS -> {
                interrupted = false
                focused = false
                if (playing) send?.invoke("pause", 0.0)
            }
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> if (playing) {
                interrupted = true
                send?.invoke("pause", 0.0)
            }
            AudioManager.AUDIOFOCUS_GAIN -> if (interrupted) press("play")
        }
    }

    private fun takeFocus(c: Context) {
        val m = c.getSystemService(AudioManager::class.java)
        val r = if (Build.VERSION.SDK_INT >= 26) {
            val f = focus ?: AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                .setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
                .setOnAudioFocusChangeListener(onFocus)
                .build().also { focus = it }
            m.requestAudioFocus(f)
        } else {
            @Suppress("DEPRECATION")
            m.requestAudioFocus(onFocus, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN)
        }
        focused = r == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        // During a phone call Android says no.
        if (!focused) send?.invoke("pause", 0.0)
    }

    private fun leaveFocus(c: Context) {
        if (!focused) return
        focused = false
        val m = c.getSystemService(AudioManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) {
            focus?.let { m.abandonAudioFocusRequest(it) }
        } else {
            @Suppress("DEPRECATION")
            m.abandonAudioFocus(onFocus)
        }
    }

    private fun findArt(c: Context, path: String) {
        if (!path.startsWith("/")) return
        thread {
            val found = try {
                val r = MediaMetadataRetriever()
                try {
                    r.setDataSource(path)
                    r.embeddedPicture?.let(::shrink)
                } finally {
                    r.release()
                }
            } catch (_: Exception) {
                // A format Android does not know; the engine still plays it.
                null
            } ?: return@thread
            Handler(Looper.getMainLooper()).post {
                val s = session
                if (artOf != path || s == null) return@post
                art = found
                s.controller.metadata?.let { s.setMetadata(MediaMetadata.Builder(it).putBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART, found).build()) }
                PlaybackService.update(c)
            }
        }
    }

    /** At most about 512 pixels: large pictures do not fit through to the system. */
    private fun shrink(data: ByteArray): Bitmap? {
        val o = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(data, 0, data.size, o)
        var n = 1
        while (maxOf(o.outWidth, o.outHeight) / n > 768) n *= 2
        return BitmapFactory.decodeByteArray(data, 0, data.size, BitmapFactory.Options().apply { inSampleSize = n })
    }
}

/** Keeps the sound going while the app is in the background, and shows the notification with its buttons. */
class PlaybackService : Service() {
    companion object {
        private const val CHANNEL = "playing"
        private const val ID = 1
        private const val BUTTON = "button"

        /** How long a paused song stays ready before Android may put the app to sleep. */
        private const val REST = 10 * 60 * 1000L
        private var running: PlaybackService? = null

        /** Starts that Android has not delivered yet. Main thread only. */
        private var starting = 0
        private var finished = false

        fun open(c: Context): PendingIntent = PendingIntent.getActivity(
            c, 0, Intent(c, MainActivity::class.java).setAction(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE,
        )

        fun update(c: Context) {
            finished = false
            running?.let { return it.refresh() }
            if (!Playback.playing || starting > 0) return
            val i = Intent(c, PlaybackService::class.java)
            try {
                if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(i) else c.startService(i)
                starting++
            } catch (_: IllegalStateException) {
                // Android refuses a new service while the app is in the background.
            }
        }

        fun stop(c: Context) {
            finished = true
            // Android ends the app when a service stops before it could show
            // its notice, so one that is just starting stops itself.
            if (starting == 0) c.stopService(Intent(c, PlaybackService::class.java))
        }
    }

    private var lock: PowerManager.WakeLock? = null
    private val later = Handler(Looper.getMainLooper())

    /** Headphones pulled out: silence instead of the loudspeaker. */
    private val unplugged = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) {
            if (i.action == AudioManager.ACTION_AUDIO_BECOMING_NOISY && Playback.playing) Playback.press("pause")
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        running = this
        registerReceiver(unplugged, IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY))
        if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(NotificationChannel(CHANNEL, "IngUn Media", NotificationManager.IMPORTANCE_LOW).apply { setShowBadge(false) })
        }
        lock = getSystemService(PowerManager::class.java).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "ingun:playing").apply { setReferenceCounted(false) }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val name = intent?.getStringExtra(BUTTON)
        if (name != null) {
            Playback.press(name)
            if (Playback.send == null) stopSelf()
            return START_NOT_STICKY
        }
        starting = (starting - 1).coerceAtLeast(0)
        foreground()
        refresh()
        if (finished) stopSelf()
        return START_NOT_STICKY
    }

    private var front = false

    fun refresh() {
        later.removeCallbacksAndMessages(null)
        if (Playback.playing) {
            foreground()
            @Suppress("WakelockTimeout") // Until paused; an album may be long.
            lock?.acquire()
        } else {
            lock?.release()
            getSystemService(NotificationManager::class.java).notify(ID, notice())
            if (front) {
                later.postDelayed({
                    front = false
                    stopForeground(STOP_FOREGROUND_DETACH)
                }, REST)
            }
        }
    }

    private fun foreground() {
        try {
            if (Build.VERSION.SDK_INT >= 29) startForeground(ID, notice(), ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK) else startForeground(ID, notice())
            front = true
        } catch (_: IllegalStateException) {
            // Not allowed from the background after a long rest; the sound plays on.
        }
    }

    private fun button(icon: Int, name: String, label: String): Notification.Action = Notification.Action.Builder(
        Icon.createWithResource(this, icon), label,
        PendingIntent.getService(this, name.hashCode(), Intent(this, PlaybackService::class.java).putExtra(BUTTON, name), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT),
    ).build()

    private fun notice(): Notification {
        @Suppress("DEPRECATION")
        val b = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(this, CHANNEL) else Notification.Builder(this)
        b.setContentTitle(Playback.title)
            .setContentText(Playback.artist)
            .setSmallIcon(R.drawable.ic_stat)
            .setLargeIcon(Playback.art)
            .setColor(0xFF7A1FD1.toInt())
            .setOngoing(Playback.playing)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(Notification.CATEGORY_TRANSPORT)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setContentIntent(open(this))
            .addAction(button(R.drawable.ic_previous, "previous", "Previous"))
            .addAction(if (Playback.playing) button(R.drawable.ic_pause, "pause", "Pause") else button(R.drawable.ic_play, "play", "Play"))
            .addAction(button(R.drawable.ic_next, "next", "Next"))
        val style = Notification.MediaStyle().setShowActionsInCompactView(0, 1, 2)
        Playback.session?.let { style.setMediaSession(it.sessionToken) }
        return b.setStyle(style).build()
    }

    /** Swiped away from the list of recent apps. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        Playback.press("pause")
        Playback.show(applicationContext, null)
        stopSelf()
    }

    override fun onDestroy() {
        running = null
        later.removeCallbacksAndMessages(null)
        unregisterReceiver(unplugged)
        lock?.release()
        stopForeground(STOP_FOREGROUND_REMOVE)
        getSystemService(NotificationManager::class.java).cancel(ID)
        super.onDestroy()
    }
}
