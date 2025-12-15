package com.chrono.chrono

import android.app.Activity
import android.content.Intent
import androidx.appcompat.app.AppCompatActivity
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.chrono.video_editor"

    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "native_android_editVideo") {
                val inputPath: String? = call.argument("inputPath")
                if (inputPath != null) {
                    val intent = Intent(this, VideoEditorActivity::class.java).apply {
                        putExtra("inputPath", inputPath)
                    }
                    startActivityForResult(intent, VIDEO_EDITOR_REQUEST_CODE)
                } else {
                    result.error("INVALID_PATH", "Video path is null", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == VIDEO_EDITOR_REQUEST_CODE && resultCode == Activity.RESULT_OK) {
            val outputPath = data?.getStringExtra("outputPath")
            flutterEngine?.dartExecutor?.binaryMessenger?.let {
                MethodChannel(it, CHANNEL)
                    .invokeMethod("onVideoEdited", outputPath)
            }
        }
    }

    companion object {
        private const val VIDEO_EDITOR_REQUEST_CODE = 101
    }
}
