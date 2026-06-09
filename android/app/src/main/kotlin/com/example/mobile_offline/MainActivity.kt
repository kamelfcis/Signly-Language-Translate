package com.example.mobile_offline

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "asl/offline/landmarks"
    private lateinit var handBridge: HandLandmarkerBridge
    private val frameExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        handBridge = HandLandmarkerBridge(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "initializeHandLandmarker" -> {
                        // MediaPipe JNI/static init must run on the main thread (crashes on
                        // background executors on Android 15/16 with 16 KB page sizes).
                        mainHandler.post {
                            if (isFinishing) {
                                result.error("init_failed", "Activity is finishing", null)
                                return@post
                            }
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
                    }
                    "isHandLandmarkerInitialized" -> {
                        result.success(handBridge.isInitialized())
                    }
                    "processFrame" -> {
                        if (!handBridge.isInitialized()) {
                            result.success(null)
                            return@setMethodCallHandler
                        }

                        val bytes = call.argument<ByteArray>("bytes")
                        if (bytes == null) {
                            result.error("bad_args", "Missing frame bytes", null)
                            return@setMethodCallHandler
                        }

                        frameExecutor.execute {
                            val payload = try {
                                handBridge.processFrame(bytes)
                            } catch (_: Exception) {
                                null
                            }
                            if (!isFinishing) {
                                mainHandler.post { result.success(payload) }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        frameExecutor.shutdown()
        handBridge.close()
        super.onDestroy()
    }
}
