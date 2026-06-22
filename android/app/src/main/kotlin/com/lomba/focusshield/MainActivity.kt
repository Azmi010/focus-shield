package com.lomba.focusshield

import android.app.ActivityManager
import android.app.AppOpsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.lomba.focusshield/screentime"
    private var methodChannel: MethodChannel? = null

    private val timeUpdateReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val limitType = intent.getStringExtra("limitType") ?: "daily"
            val secondsToday = intent.getIntExtra("secondsToday", 0)
            val secondsWeek = intent.getIntExtra("secondsWeek", 0)
            val limitSeconds = intent.getIntExtra("limitSeconds", 60 * 60)
            val isLocked = intent.getBooleanExtra("isLocked", false)

            runOnUiThread {
                methodChannel?.invokeMethod("onTimeUpdate", mapOf(
                    "limitType" to limitType,
                    "secondsToday" to secondsToday,
                    "secondsWeek" to secondsWeek,
                    "limitSeconds" to limitSeconds,
                    "isLocked" to isLocked
                ))
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "startService" -> {
                    val limitType = call.argument<String>("limitType") ?: "daily"
                    val limitMinutes = call.argument<Int>("limitMinutes") ?: 60
                    val limitHours = call.argument<Int>("limitHours") ?: 60
                    val pin = call.argument<String>("pin") ?: "1234"
                    
                    // Save state
                    val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
                    sharedPref.edit().apply {
                        putBoolean("service_enabled", true)
                        putString("limit_type", limitType)
                        putInt("original_limit_minutes", limitMinutes)
                        putInt("limit_hours_weekly", limitHours)
                        putString("unlock_pin", pin)
                        if (limitType == "weekly") {
                            putInt("limit_seconds", limitHours * 60 * 60)
                        } else {
                            putInt("limit_seconds", limitMinutes * 60)
                        }
                        apply()
                    }

                    val serviceIntent = Intent(this, ScreenTimeService::class.java).apply {
                        putExtra("limitType", limitType)
                        putExtra("limitMinutes", limitMinutes)
                        putExtra("limitHours", limitHours)
                        putExtra("pin", pin)
                    }

                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(serviceIntent)
                    } else {
                        startService(serviceIntent)
                    }
                    result.success(true)
                }
                "stopService" -> {
                    val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
                    sharedPref.edit().putBoolean("service_enabled", false).apply()

                    val serviceIntent = Intent(this, ScreenTimeService::class.java)
                    stopService(serviceIntent)
                    result.success(true)
                }
                "isServiceRunning" -> {
                    result.success(isServiceRunning(ScreenTimeService::class.java))
                }
                "checkOverlayPermission" -> {
                    result.success(checkOverlayPermission())
                }
                "requestOverlayPermission" -> {
                    requestOverlayPermission()
                    result.success(true)
                }
                "checkUsageStatsPermission" -> {
                    result.success(checkUsageStatsPermission())
                }
                "requestUsageStatsPermission" -> {
                    requestUsageStatsPermission()
                    result.success(true)
                }
                "getScreenTimeToday" -> {
                    val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
                    val limitType = sharedPref.getString("limit_type", "daily") ?: "daily"
                    val secondsToday = sharedPref.getInt("seconds_today", 0)
                    val secondsWeek = sharedPref.getInt("seconds_week", 0)
                    val limitSeconds = sharedPref.getInt("limit_seconds", 60 * 60)
                    val isLocked = if (limitType == "weekly") {
                        secondsWeek >= limitSeconds
                    } else {
                        secondsToday >= limitSeconds
                    }
                    result.success(mapOf(
                        "limitType" to limitType,
                        "secondsToday" to secondsToday,
                        "secondsWeek" to secondsWeek,
                        "limitSeconds" to limitSeconds,
                        "isLocked" to isLocked
                    ))
                }
                "updateLimit" -> {
                    val limitType = call.argument<String>("limitType") ?: "daily"
                    val limitMinutes = call.argument<Int>("limitMinutes")
                    val limitHours = call.argument<Int>("limitHours")
                    val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
                    sharedPref.edit().apply {
                        putString("limit_type", limitType)
                        if (limitMinutes != null) {
                            putInt("original_limit_minutes", limitMinutes)
                        }
                        if (limitHours != null) {
                            putInt("limit_hours_weekly", limitHours)
                        }
                        if (limitType == "weekly") {
                            val hours = limitHours ?: sharedPref.getInt("limit_hours_weekly", 60)
                            putInt("limit_seconds", hours * 60 * 60)
                        } else {
                            val mins = limitMinutes ?: sharedPref.getInt("original_limit_minutes", 60)
                            putInt("limit_seconds", mins * 60)
                        }
                        apply()
                    }
                    
                    if (isServiceRunning(ScreenTimeService::class.java)) {
                        val serviceIntent = Intent(this, ScreenTimeService::class.java).apply {
                            putExtra("limitType", limitType)
                            if (limitMinutes != null) putExtra("limitMinutes", limitMinutes)
                            if (limitHours != null) putExtra("limitHours", limitHours)
                        }
                        startService(serviceIntent)
                    }
                    result.success(true)
                }
                "updatePin" -> {
                    val pin = call.argument<String>("pin") ?: "1234"
                    val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
                    sharedPref.edit().putString("unlock_pin", pin).apply()

                    if (isServiceRunning(ScreenTimeService::class.java)) {
                        val serviceIntent = Intent(this, ScreenTimeService::class.java).apply {
                            putExtra("pin", pin)
                        }
                        startService(serviceIntent)
                    }
                    result.success(true)
                }
                "resetScreenTime" -> {
                    val seconds = call.argument<Int>("seconds") ?: 0
                    val limitTypeInput = call.argument<String>("limitType")
                    val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
                    val limitType = limitTypeInput ?: sharedPref.getString("limit_type", "daily") ?: "daily"
                    
                    sharedPref.edit().apply {
                        if (limitType == "weekly") {
                            putInt("seconds_week", seconds)
                        } else {
                            putInt("seconds_today", seconds)
                        }
                        apply()
                    }

                    if (isServiceRunning(ScreenTimeService::class.java)) {
                        val serviceIntent = Intent(this, ScreenTimeService::class.java).apply {
                            putExtra("setSeconds", seconds)
                            putExtra("limitType", limitType)
                        }
                        startService(serviceIntent)
                    }
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onStart() {
        super.onStart()
        val filter = IntentFilter("com.lomba.focusshield.TIME_UPDATE")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(timeUpdateReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(timeUpdateReceiver, filter)
        }
    }

    override fun onStop() {
        super.onStop()
        try {
            unregisterReceiver(timeUpdateReceiver)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    @Suppress("DEPRECATION")
    private fun isServiceRunning(serviceClass: Class<*>): Boolean {
        val manager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        for (service in manager.getRunningServices(Integer.MAX_VALUE)) {
            if (serviceClass.name == service.service.className) {
                return true
            }
        }
        return false
    }

    private fun checkOverlayPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(this)
        } else {
            true
        }
    }

    private fun requestOverlayPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")
            )
            startActivity(intent)
        }
    }

    private fun checkUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                android.os.Process.myUid(),
                packageName
            )
        } else {
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                android.os.Process.myUid(),
                packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun requestUsageStatsPermission() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        startActivity(intent)
    }
}
