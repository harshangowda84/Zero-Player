package com.example.direct_flow_player

import io.flutter.embedding.android.FlutterActivity
import android.os.Bundle
import android.view.WindowManager
import android.os.Build
import android.util.Log

class MainActivity : FlutterActivity() {
    private val TAG = "MainActivity"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Enable hardware acceleration and high refresh rate optimizations
        enablePerformanceOptimizations()
    }

    private fun enablePerformanceOptimizations() {
        try {
            // Enable hardware acceleration
            window.addFlags(WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED)
            
            // For Android 11 and above, enable high refresh rate
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                // Request highest refresh rate available (120Hz+)
                window.attributes = window.attributes.apply {
                    preferredRefreshRate = 120f // Request 120Hz if available
                }
                Log.d(TAG, "Requested 120Hz refresh rate")
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                // For older Android versions, ensure hardware acceleration
                window.addFlags(WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED)
                Log.d(TAG, "Enabled hardware acceleration for older Android")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Performance optimization failed: ${e.message}")
        }
    }
}
