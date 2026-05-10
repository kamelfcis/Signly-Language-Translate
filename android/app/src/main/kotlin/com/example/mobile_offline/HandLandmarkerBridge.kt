package com.example.mobile_offline

import android.content.Context
import android.graphics.BitmapFactory
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.handlandmarker.HandLandmarker
import com.google.mediapipe.tasks.vision.handlandmarker.HandLandmarkerResult
import java.io.ByteArrayInputStream

class HandLandmarkerBridge(private val context: Context) {
    private var handLandmarker: HandLandmarker? = null

    fun initialize(modelAssetPath: String = "hand_landmarker.task") {
        if (handLandmarker != null) return
        // Fail fast with a clear message if the model asset is missing.
        context.assets.open(modelAssetPath).use { }

        val baseOptions = BaseOptions.builder()
            .setModelAssetPath(modelAssetPath)
            .build()

        val options = HandLandmarker.HandLandmarkerOptions.builder()
            .setBaseOptions(baseOptions)
            .setRunningMode(RunningMode.IMAGE)
            .setNumHands(1)
            .setMinHandDetectionConfidence(0.3f)
            .setMinHandPresenceConfidence(0.3f)
            .setMinTrackingConfidence(0.3f)
            .build()
        handLandmarker = HandLandmarker.createFromOptions(context, options)
    }

    fun processFrame(frameBytes: ByteArray): Map<String, Any>? {
        val landmarker = handLandmarker ?: return null

        val bitmap = BitmapFactory.decodeStream(ByteArrayInputStream(frameBytes)) ?: return null
        val mpImage = BitmapImageBuilder(bitmap).build()
        val result: HandLandmarkerResult = landmarker.detect(mpImage)
        if (result.landmarks().isEmpty()) {
            return null
        }

        val firstHand = result.landmarks()[0]
        val xs = firstHand.map { it.x().toDouble() }
        val ys = firstHand.map { it.y().toDouble() }
        if (xs.size < 21 || ys.size < 21) {
            return null
        }

        val minX = xs.minOrNull() ?: return null
        val minY = ys.minOrNull() ?: return null
        val features = ArrayList<Double>(42)
        for (i in 0 until 21) {
            features.add(xs[i] - minX)
            features.add(ys[i] - minY)
        }

        return mapOf(
            "features42" to features,
            "ts" to System.currentTimeMillis()
        )
    }

    fun close() {
        handLandmarker?.close()
        handLandmarker = null
    }
}
