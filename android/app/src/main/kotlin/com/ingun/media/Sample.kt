package com.ingun.media

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.content.res.AssetFileDescriptor
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.provider.OpenableColumns

/** Two tiny files that are opened to make Android ask which app should play such files. Nothing else can be read here. */
class Sample : ContentProvider() {
    companion object {
        fun authority(c: Context) = "${c.packageName}.sample"
        fun uri(c: Context, kind: String): Uri = Uri.parse("content://${authority(c)}/${if (kind == "music") "sample.mp3" else "sample.mp4"}")
    }

    private fun id(uri: Uri) = when (uri.path) {
        "/sample.mp3" -> R.raw.sample_music
        "/sample.mp4" -> R.raw.sample_video
        else -> null
    }

    override fun onCreate() = true
    override fun getType(uri: Uri): String? = when (uri.path) {
        "/sample.mp3" -> "audio/mpeg"
        "/sample.mp4" -> "video/mp4"
        else -> null
    }

    override fun openAssetFile(uri: Uri, mode: String): AssetFileDescriptor? = if (mode == "r") id(uri)?.let { context?.resources?.openRawResourceFd(it) } else null

    override fun query(uri: Uri, projection: Array<out String>?, selection: String?, args: Array<out String>?, order: String?): Cursor? {
        val size = id(uri)?.let { context?.resources?.openRawResourceFd(it)?.use { f -> f.length } } ?: return null
        val columns = projection ?: arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
        return MatrixCursor(columns).apply {
            addRow(columns.map {
                when (it) {
                    OpenableColumns.DISPLAY_NAME -> uri.lastPathSegment
                    OpenableColumns.SIZE -> size
                    else -> null
                }
            })
        }
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun update(uri: Uri, values: ContentValues?, selection: String?, args: Array<out String>?) = 0
    override fun delete(uri: Uri, selection: String?, args: Array<out String>?) = 0
}
