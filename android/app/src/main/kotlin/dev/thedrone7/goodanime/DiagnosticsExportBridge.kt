package dev.thedrone7.goodanime

import android.content.ContentValues
import android.content.Context
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.OutputStream

object DiagnosticsExportBridge {
    const val CHANNEL_NAME = "dev.thedrone7.goodanime/diagnostics_export"
    private const val MIME_TYPE_NDJSON = "application/x-ndjson"
    private const val COPY_BUFFER_SIZE = 16 * 1024

    fun saveToDownloads(
        context: Context,
        sourcePath: String,
        fileName: String,
        onComplete: (Result<Map<String, Any>>) -> Unit,
    ) {
        val mainHandler = Handler(Looper.getMainLooper())
        val appContext = context.applicationContext

        val worker = Thread {
            val outcome = runCatching {
                val sourceFile = File(sourcePath)
                if (!sourceFile.exists() || !sourceFile.isFile) {
                    throw IllegalArgumentException("Source log file does not exist")
                }
                val cacheCanonical = appContext.cacheDir.canonicalFile
                val sourceCanonical = sourceFile.canonicalFile
                val cachePrefix = cacheCanonical.path + File.separator
                if (!sourceCanonical.path.startsWith(cachePrefix)) {
                    throw IllegalArgumentException("Source file must reside in app cache directory")
                }

                val safeName = sanitizeFileName(fileName)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    saveViaMediaStore(appContext, sourceCanonical, safeName)
                } else {
                    saveViaExternalDownloads(appContext, sourceCanonical, safeName)
                }
            }
            mainHandler.post { onComplete(outcome) }
        }
        worker.isDaemon = true
        worker.start()
    }

    private fun sanitizeFileName(raw: String): String {
        val trimmed = raw.trim()
        if (trimmed.isEmpty() || trimmed == "." || trimmed == ".." ||
            trimmed.contains("..") || trimmed.contains('/') ||
            trimmed.contains('\\') || trimmed.contains('\u0000')
        ) {
            throw IllegalArgumentException("Invalid export file name")
        }
        if (!trimmed.endsWith(".jsonl")) {
            throw IllegalArgumentException("Export file name must end with .jsonl")
        }
        return trimmed
    }

    private fun saveViaMediaStore(
        context: Context,
        sourceFile: File,
        safeName: String,
    ): Map<String, Any> {
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, safeName)
            put(MediaStore.Downloads.MIME_TYPE, MIME_TYPE_NDJSON)
            put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
            put(MediaStore.Downloads.IS_PENDING, 1)
        }

        val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: throw IllegalStateException("Could not create MediaStore entry")

        try {
            val output = resolver.openOutputStream(uri)
                ?: throw IllegalStateException("Could not open MediaStore output stream")
            output.use { stream ->
                copyFile(sourceFile, stream)
            }

            val completedValues = ContentValues().apply {
                put(MediaStore.Downloads.IS_PENDING, 0)
            }
            val updated = resolver.update(uri, completedValues, null, null)
            if (updated == 0) {
                throw IllegalStateException("Could not finalize MediaStore entry")
            }

            return mapOf(
                "saved" to true,
                "displayName" to safeName,
                "location" to "Downloads/$safeName",
            )
        } catch (error: Throwable) {
            try {
                resolver.delete(uri, null, null)
            } catch (_: Throwable) {
            }
            throw error
        }
    }

    private fun saveViaExternalDownloads(
        context: Context,
        sourceFile: File,
        safeName: String,
    ): Map<String, Any> {
        val dir = context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)
            ?: throw IllegalStateException("Downloads directory is unavailable")
        if (!dir.exists() && !dir.mkdirs()) {
            throw IllegalStateException("Could not create Downloads directory")
        }

        val destFile = File(dir, safeName)
        FileOutputStream(destFile).use { stream ->
            copyFile(sourceFile, stream)
        }

        return mapOf(
            "saved" to true,
            "displayName" to safeName,
            "location" to destFile.absolutePath,
        )
    }

    private fun copyFile(sourceFile: File, outputStream: OutputStream) {
        val buffer = ByteArray(COPY_BUFFER_SIZE)
        FileInputStream(sourceFile).use { input ->
            while (true) {
                val read = input.read(buffer)
                if (read <= 0) break
                outputStream.write(buffer, 0, read)
            }
            outputStream.flush()
        }
    }
}
