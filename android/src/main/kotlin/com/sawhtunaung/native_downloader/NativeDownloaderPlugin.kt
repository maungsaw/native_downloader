package com.sawhtunaung.native_downloader
import android.content.ContentValues
import android.content.Context
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.webkit.MimeTypeMap
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream

class NativeDownloaderPlugin: FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var bootstrapChannel: MethodChannel
    private var customChannel: MethodChannel? = null
    private lateinit var messenger: BinaryMessenger
    private lateinit var context: Context

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        messenger = flutterPluginBinding.binaryMessenger
        
        bootstrapChannel = MethodChannel(messenger, "plugins.yourdomain.com/native_downloader_bootstrap")
        bootstrapChannel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "registerCustomChannel") {
            val customName = call.argument<String>("name")

            if (customName != null) {
                customChannel = MethodChannel(messenger, customName)
                customChannel?.setMethodCallHandler { customCall, customResult ->
                    if (customCall.method == "saveToDownloads") {
                        val tempFilePath = customCall.argument<String>("tempFilePath")
                        val fileName = customCall.argument<String>("fileName")
                        
                        if (tempFilePath != null && fileName != null) {
                            val success = saveFileToPublicDownloads(tempFilePath, fileName)
                            customResult.success(success)
                        } else {
                            customResult.error("BAD_ARGS", "Missing file tracking configurations", null)
                        }
                    } else {
                        customResult.notImplemented()
                    }
                }
                result.success(true)
            } else {
                result.error("INVALID_NAME", "Channel name configuration string was null", null)
            }
        } else {
            result.notImplemented()
        }
    }

    private fun saveFileToPublicDownloads(tempFilePath: String, fileName: String): Boolean {
        val srcFile = File(tempFilePath)
        if (!srcFile.exists()) return false

        val resolver = context.contentResolver
        val extension = MimeTypeMap.getFileExtensionFromUrl(fileName) ?: srcFile.extension
        var mimeType = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension.lowercase())
        
        if (mimeType == null) {
            mimeType = "application/octet-stream"
        }

        val contentValues = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
            }
        }

        val uri: Uri? = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, contentValues)

        return uri?.let { targetUri ->
            try {
                resolver.openOutputStream(targetUri)?.use { outputStream ->
                    FileInputStream(srcFile).use { inputStream ->
                        inputStream.copyTo(outputStream)
                    }
                }
                true
            } catch (e: Exception) {
                e.printStackTrace()
                false
            }
        } ?: false
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        bootstrapChannel.setMethodCallHandler(null)
        customChannel?.setMethodCallHandler(null)
    }
}