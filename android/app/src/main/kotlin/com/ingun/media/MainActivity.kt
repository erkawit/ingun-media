package com.ingun.media

import android.Manifest
import android.app.Activity
import android.app.PictureInPictureParams
import android.content.ActivityNotFoundException
import android.content.ContentUris
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.provider.Settings
import android.util.Base64
import android.util.Rational
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.security.KeyStore
import kotlin.concurrent.thread

/** The Android half of lib/native.dart. */
class MainActivity : FlutterActivity() {
    private companion object {
        const val PICK_FILES = 71
        const val PICK_FOLDER = 72
        const val SAVE = 73
        const val MEDIA = 74
        const val MOST_TEXT = 8 * 1024 * 1024
    }

    private var channel: MethodChannel? = null

    /** Files that came before the app was listening. */
    private var early: MutableList<String>? = mutableListOf()
    private val waiting = mutableMapOf<Int, MethodChannel.Result>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val c = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ingun/native")
        c.setMethodCallHandler(::handle)
        channel = c
        Playback.send = { name, at -> c.invokeMethod("button", mapOf("name" to name, "at" to at)) }
        take(intent)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        Playback.send = null
        Playback.show(applicationContext, null)
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        take(intent)
    }

    /** Another app asks to play something. */
    private fun take(i: Intent?) {
        if (i?.action != Intent.ACTION_VIEW || i.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val uri = i.data ?: return
        // Our own sample, which only served to choose the default app.
        if (uri.authority == Sample.authority(this) || uri.authority == NewVersion.authority(this)) return
        val path = (if (uri.scheme == "file") uri.path else uri.toString()) ?: return
        // Files of this app are nobody else's to point at.
        if (uri.scheme == "file" && inside(path)) return
        early?.add(path) ?: channel?.invokeMethod("openPaths", mapOf("paths" to listOf(path)))
    }

    private fun inside(path: String): Boolean = try {
        File(path).canonicalPath.startsWith(File(applicationInfo.dataDir).canonicalPath + "/")
    } catch (_: IOException) {
        true
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        fun text(k: String) = call.argument<String>(k) ?: ""
        when (call.method) {
            "ready" -> {
                result.success(early ?: emptyList<String>())
                early = null
            }
            "isSetup" -> result.success(false)
            "pickFiles" -> ask(PICK_FILES, result, Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "*/*"
                val ext = call.argument<List<String>>("ext") ?: emptyList()
                // Subtitles and settings files have no type every phone agrees on.
                if (ext.size > 20) putExtra(Intent.EXTRA_MIME_TYPES, Types.pick)
                putExtra(Intent.EXTRA_ALLOW_MULTIPLE, call.argument<Boolean>("many") == true)
            })
            "pickFolder" -> ask(PICK_FOLDER, result, Intent(Intent.ACTION_OPEN_DOCUMENT_TREE))
            "saveAs" -> ask(SAVE, result, Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = if (text("name").endsWith(".txt")) "text/plain" else "application/octet-stream"
                putExtra(Intent.EXTRA_TITLE, text("name"))
            })
            "writeText" -> work(result) {
                contentResolver.openOutputStream(Uri.parse(text("path")), "wt")?.use { it.write(text("text").toByteArray()) } != null
            }
            "readText" -> work(result) {
                contentResolver.openInputStream(Uri.parse(text("path")))?.use { s ->
                    val out = ByteArray(MOST_TEXT)
                    var n = 0
                    while (n < MOST_TEXT) {
                        val got = s.read(out, n, MOST_TEXT - n)
                        if (got < 0) break
                        n += got
                    }
                    String(out, 0, n)
                }
            }
            "authorities" -> work(result) { authorities() }
            "nameOf" -> work(result) { nameOf(Uri.parse(text("path"))) }
            "pip" -> result.success(small(call.argument<Int>("width") ?: 16, call.argument<Int>("height") ?: 9))
            "hasMedia" -> result.success(hasMedia())
            "requestMedia" -> {
                if (hasMedia()) return result.success(true)
                waiting.put(MEDIA, result)?.success(false)
                requestPermissions(media, MEDIA)
            }
            "mediaIndex" -> work(result) { index() }
            "openUrl" -> {
                val u = Uri.parse(text("url"))
                if (u.scheme == "https") start(Intent(Intent.ACTION_VIEW, u))
                result.success(null)
            }
            "installApk" -> result.success(installApk(text("path")))
            "isDefault" -> result.success(opener(text("kind")) == packageName)
            "defaultNow" -> result.success(otherDefault(text("kind"))?.let { packageManager.getApplicationLabel(packageManager.getApplicationInfo(it, 0)).toString() })
            "makeDefault" -> result.success(makeDefault(text("kind")))
            "nowPlaying" -> {
                @Suppress("UNCHECKED_CAST")
                Playback.show(applicationContext, call.arguments as? Map<String, Any?>)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** Slow work, away from the screen's thread. */
    private fun work(result: MethodChannel.Result, f: () -> Any?) {
        thread {
            val r = try {
                Result.success(f())
            } catch (e: Exception) {
                // Whoever holds the file may refuse in ways of its own.
                Result.failure(e)
            }
            runOnUiThread { r.fold({ result.success(it) }, { result.error("failed", it.message, null) }) }
        }
    }

    /** The certificates this phone came with, in one file, as the engine reads them. */
    private fun authorities(): String {
        val store = KeyStore.getInstance("AndroidCAStore").apply { load(null) }
        val file = File(noBackupFilesDir, "authorities.pem")
        val fresh = File(noBackupFilesDir, "authorities.new")
        fresh.bufferedWriter().use { out ->
            for (name in store.aliases()) {
                // Ones the person added serve to look inside connections, and apps leave them out.
                if (!name.startsWith("system:")) continue
                val der = store.getCertificate(name)?.encoded ?: continue
                out.write("-----BEGIN CERTIFICATE-----\n")
                out.write(Base64.encodeToString(der, Base64.DEFAULT))
                out.write("-----END CERTIFICATE-----\n")
            }
        }
        if (!fresh.renameTo(file)) throw IOException("rename")
        return file.path
    }

    private fun start(i: Intent): Boolean = try {
        startActivity(i)
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    /** Hands a downloaded version of this app to the system's installer, which asks the person. */
    private fun installApk(path: String): Boolean {
        val uri = NewVersion.uri(this, File(path)) ?: return false
        return start(Intent(Intent.ACTION_VIEW).setDataAndType(uri, NewVersion.TYPE).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
    }

    // Files and folders

    private fun ask(code: Int, result: MethodChannel.Result, i: Intent) {
        waiting.put(code, result)?.success(null)
        try {
            startActivityForResult(i, code)
        } catch (_: ActivityNotFoundException) {
            waiting.remove(code)?.success(null)
        }
    }

    @Deprecated("Flutter's activity has no newer way")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        val result = waiting.remove(requestCode)
        if (result == null) {
            @Suppress("DEPRECATION")
            return super.onActivityResult(requestCode, resultCode, data)
        }
        if (resultCode != Activity.RESULT_OK || data == null) return result.success(null)
        when (requestCode) {
            PICK_FILES -> {
                val clip = data.clipData
                val all = if (clip != null) (0 until clip.itemCount).mapNotNull { clip.getItemAt(it).uri } else listOfNotNull(data.data)
                // So that the queue still plays after the app was closed. Android keeps a limited number.
                for (u in all.take(100)) {
                    try {
                        contentResolver.takePersistableUriPermission(u, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    } catch (_: SecurityException) {
                    }
                }
                result.success(all.map { it.toString() })
            }
            PICK_FOLDER -> result.success(data.data?.let(::folderPath))
            else -> result.success(data.data?.toString())
        }
    }

    /** "primary:Music" is /storage/emulated/0/Music; cards have a number instead. */
    private fun folderPath(tree: Uri): String? {
        if (tree.authority != "com.android.externalstorage.documents") return null
        val (volume, rest) = DocumentsContract.getTreeDocumentId(tree).split(":", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
        val root = if (volume == "primary") Environment.getExternalStorageDirectory().path else "/storage/$volume"
        return File(root, rest).path
    }

    private fun nameOf(uri: Uri): String? =
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { if (it.moveToFirst()) it.getString(0) else null }

    // The phone's own list of music and videos

    private val media = if (Build.VERSION.SDK_INT >= 33) {
        arrayOf(Manifest.permission.READ_MEDIA_AUDIO, Manifest.permission.READ_MEDIA_VIDEO)
    } else {
        arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE)
    }

    private fun hasMedia() = media.any { checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == MEDIA) waiting.remove(MEDIA)?.success(hasMedia())
    }

    @Suppress("DEPRECATION") // DATA is the path, which the engine reads directly.
    private fun index(): List<Map<String, Any?>> {
        val out = mutableListOf<Map<String, Any?>>()
        for ((where, music) in listOf(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI to true, MediaStore.Video.Media.EXTERNAL_CONTENT_URI to false)) {
            val columns = listOfNotNull(
                MediaStore.MediaColumns._ID,
                MediaStore.MediaColumns.DATA,
                MediaStore.MediaColumns.TITLE,
                "duration",
                if (music) MediaStore.Audio.Media.ARTIST else null,
            ).toTypedArray()
            // Ringtones and alarms are not music.
            val only = if (music) "${MediaStore.Audio.Media.IS_RINGTONE} = 0 AND ${MediaStore.Audio.Media.IS_NOTIFICATION} = 0 AND ${MediaStore.Audio.Media.IS_ALARM} = 0" else null
            contentResolver.query(where, columns, only, null, "${MediaStore.MediaColumns.DATE_ADDED} DESC")?.use { c ->
                while (c.moveToNext()) {
                    val artist = if (music) c.getString(4) else null
                    out += mapOf(
                        "path" to (c.getString(1) ?: ContentUris.withAppendedId(where, c.getLong(0)).toString()),
                        "title" to if (music) c.getString(2) else null,
                        "artist" to artist?.takeIf { it != MediaStore.UNKNOWN_STRING },
                        "ms" to c.getLong(3),
                    )
                }
            }
        }
        return out
    }

    // The small window

    private fun small(width: Int, height: Int): Boolean {
        if (Build.VERSION.SDK_INT < 26 || !packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)) return false
        // Android takes shapes from 1:2.39 to 2.39:1.
        val shape = (width.coerceAtLeast(1).toDouble() / height.coerceAtLeast(1)).coerceIn(0.42, 2.38)
        return try {
            enterPictureInPictureMode(PictureInPictureParams.Builder().setAspectRatio(Rational((shape * 1000).toInt(), 1000)).build())
        } catch (_: IllegalStateException) {
            // Switched off for this app in the settings.
            false
        }
    }

    override fun onPictureInPictureModeChanged(on: Boolean, newConfig: Configuration) {
        super.onPictureInPictureModeChanged(on, newConfig)
        channel?.invokeMethod("pip", mapOf("on" to on))
    }

    // Default app. Android lets only the person choose, in the list it shows
    // when a file is opened and nothing has been chosen before.

    private fun sample(kind: String) = Intent(Intent.ACTION_VIEW)
        .setDataAndType(Sample.uri(this, kind), if (kind == "music") "audio/mpeg" else "video/mp4")
        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)

    private fun opener(kind: String): String? = packageManager.resolveActivity(sample(kind), PackageManager.MATCH_DEFAULT_ONLY)?.activityInfo?.packageName

    /** The app that opens them now without asking, or null if Android would show its list. */
    private fun otherDefault(kind: String): String? {
        val now = opener(kind) ?: return null
        val real = packageManager.queryIntentActivities(sample(kind), PackageManager.MATCH_DEFAULT_ONLY).any { it.activityInfo.packageName == now }
        return now.takeIf { real && it != packageName }
    }

    private fun makeDefault(kind: String): Boolean {
        val other = otherDefault(kind) ?: return start(sample(kind))
        return start(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", other, null)))
    }

    /** Back on the first page keeps the music playing. */
    override fun popSystemNavigator(): Boolean = moveTaskToBack(true)
}
