package com.example.user_feedback_app

import android.content.ContentValues
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterFragmentActivity // required by local_auth
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

class MainActivity : FlutterFragmentActivity() {

    private val channelName = "com.example.user_feedback_app/media_store"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "saveToDownloads") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val source = call.argument<String>("sourcePath")
                val name = call.argument<String>("fileName")
                val mime = call.argument<String>("mimeType") ?: "application/octet-stream"
                val sub = call.argument<String>("subFolder") ?: ""
                if (source == null || name == null) {
                    result.error("BAD_ARGS", "sourcePath and fileName are required", null)
                    return@setMethodCallHandler
                }

                // Copy off the main thread so large videos don't freeze the UI.
                Thread {
                    try {
                        val saved = saveToDownloads(source, name, mime, sub)
                        runOnUiThread { result.success(saved) }
                    } catch (e: Exception) {
                        runOnUiThread { result.error("SAVE_FAILED", e.message, null) }
                    }
                }.start()
            }
    }

    private fun saveToDownloads(
        sourcePath: String,
        fileName: String,
        mimeType: String,
        subFolder: String,
    ): Map<String, String> {
        val relativeDir = "${Environment.DIRECTORY_DOWNLOADS}/FeedbackApp/$subFolder"
        val source = File(sourcePath)
        if (!source.exists()) throw IOException("Source file not found")

        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // Scoped storage: MediaStore.Downloads, no permission needed.
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, relativeDir)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val resolver = contentResolver
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IOException("Could not create MediaStore entry")

            resolver.openOutputStream(uri).use { out ->
                if (out == null) throw IOException("Could not open output stream")
                source.inputStream().use { it.copyTo(out) }
            }

            values.clear()
            values.put(MediaStore.MediaColumns.IS_PENDING, 0)
            resolver.update(uri, values, null, null)

            mapOf("uri" to uri.toString(), "path" to "$relativeDir/$fileName")
        } else {
            // Android 9 and below: write to the public Downloads directory.
            val dir = File(
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS),
                "FeedbackApp/$subFolder",
            )
            if (!dir.exists() && !dir.mkdirs()) throw IOException("Could not create folder")
            val dest = File(dir, fileName)
            source.copyTo(dest, overwrite = true)
            MediaScannerConnection.scanFile(this, arrayOf(dest.absolutePath), arrayOf(mimeType), null)

            mapOf("uri" to Uri.fromFile(dest).toString(), "path" to "$relativeDir/$fileName")
        }
    }
}
