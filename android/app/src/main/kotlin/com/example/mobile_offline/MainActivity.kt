package com.example.mobile_offline

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "asl/offline/landmarks"
    private lateinit var handBridge: HandLandmarkerBridge

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        handBridge = HandLandmarkerBridge(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "initializeHandLandmarker" -> {
                        try {
                            handBridge.initialize()
                            result.success(null)
                        } catch (e: Exception) {
                            result.error(
                                "init_failed",
                                "Failed to initialize hand landmarker. Ensure android/app/src/main/assets/hand_landmarker.task exists. Root error: ${e.message}",
                                null
                            )
                        }
                    }
                    "processFrame" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        if (bytes == null) {
                            result.error("bad_args", "Missing frame bytes", null)
                            return@setMethodCallHandler
                        }

                        val payload = handBridge.processFrame(bytes)
                        result.success(payload)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        handBridge.close()
        super.onDestroy()
    }
}
