package com.ingun.media

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.OpenableColumns
import java.io.File
import java.io.FileNotFoundException

/** Shows the system's installer a downloaded version of this app. No other file can be read here. */
class NewVersion : ContentProvider() {
    companion object {
        const val TYPE = "application/vnd.android.package-archive"
        fun authority(c: Context) = "${c.packageName}.update"
        private fun root(c: Context) = File(c.filesDir, "updates").canonicalFile

        /** The address of [file], or null if it is not such a version. */
        fun uri(c: Context, file: File): Uri? {
            val f = file.canonicalFile
            if (f.parentFile?.parentFile != root(c) || f.extension != "apk" || !f.isFile) return null
            return Uri.Builder().scheme("content").authority(authority(c)).appendPath(f.parentFile!!.name).appendPath(f.name).build()
        }
    }

    private fun file(uri: Uri): File? {
        val c = context ?: return null
        val parts = uri.pathSegments
        if (parts.size != 2) return null
        val f = File(File(root(c), parts[0]), parts[1]).canonicalFile
        return f.takeIf { uri(c, it) != null }
    }

    override fun onCreate() = true
    override fun getType(uri: Uri) = TYPE
    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        if (mode != "r") throw FileNotFoundException(mode)
        return ParcelFileDescriptor.open(file(uri) ?: throw FileNotFoundException(), ParcelFileDescriptor.MODE_READ_ONLY)
    }

    override fun query(uri: Uri, projection: Array<out String>?, selection: String?, args: Array<out String>?, order: String?): Cursor? {
        val f = file(uri) ?: return null
        val columns = projection ?: arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
        return MatrixCursor(columns).apply {
            addRow(columns.map {
                when (it) {
                    OpenableColumns.DISPLAY_NAME -> f.name
                    OpenableColumns.SIZE -> f.length()
                    else -> null
                }
            })
        }
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun update(uri: Uri, values: ContentValues?, selection: String?, args: Array<out String>?) = 0
    override fun delete(uri: Uri, selection: String?, args: Array<out String>?) = 0
}
