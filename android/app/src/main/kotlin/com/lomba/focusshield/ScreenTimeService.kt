package com.lomba.focusshield

import android.app.*
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.text.InputType
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.core.app.NotificationCompat
import java.text.SimpleDateFormat
import java.util.*

class ScreenTimeService : Service() {

    private val CHANNEL_ID = "ScreenTimeServiceChannel"
    private val NOTIFICATION_ID = 8888

    private var windowManager: WindowManager? = null
    private var overlayView: LinearLayout? = null
    private var isOverlayShown = false

    private var limitSeconds = 60 * 60 // Default 1 hour
    private var totalSecondsToday = 0
    private var unlockPin = "1234" // Default PIN

    private val handler = Handler(Looper.getMainLooper())
    private var runnable: Runnable? = null
    private var isScreenOn = true

    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_SCREEN_ON -> {
                    isScreenOn = true
                    startTracking()
                }
                Intent.ACTION_SCREEN_OFF -> {
                    isScreenOn = false
                    stopTracking()
                }
                Intent.ACTION_USER_PRESENT -> {
                    isScreenOn = true
                    startTracking()
                }
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager

        // Register screen state receiver
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        registerReceiver(screenReceiver, filter)

        // Load configuration and cached screentime
        loadConfig()
        resetDailyTimerIfNewDay()

        // Create Notification Channel
        createNotificationChannel()

        // Start Foreground Service
        val notification = createNotification("Focus Shield Aktif", "Mengawasi waktu penggunaan perangkat Anda.")
        startForeground(NOTIFICATION_ID, notification)

        // Start Tracking
        startTracking()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        intent?.let {
            if (it.hasExtra("limitMinutes")) {
                val limitMinutes = it.getIntExtra("limitMinutes", 60)
                limitSeconds = limitMinutes * 60
            }
            if (it.hasExtra("pin")) {
                unlockPin = it.getStringExtra("pin") ?: "1234"
            }
            if (it.hasExtra("setSeconds")) {
                totalSecondsToday = it.getIntExtra("setSeconds", 0)
                saveTime()
            } else if (it.getBooleanExtra("resetTime", false)) {
                totalSecondsToday = 0
                saveTime()
            }
            // Dynamic limits update check
            checkLimitAndShowOverlayIfNeeded()
            updateNotification()
        }
        return START_STICKY
    }

    private fun startTracking() {
        if (runnable != null) return

        runnable = object : Runnable {
            override fun run() {
                if (isScreenOn) {
                    resetDailyTimerIfNewDay()
                    totalSecondsToday++
                    saveTime()

                    // Broadcast updated time to app if it is open
                    sendTimeUpdateBroadcast()

                    checkLimitAndShowOverlayIfNeeded()
                }
                handler.postDelayed(this, 1000)
            }
        }
        handler.post(runnable!!)
    }

    private fun stopTracking() {
        runnable?.let {
            handler.removeCallbacks(it)
            runnable = null
        }
    }

    private fun checkLimitAndShowOverlayIfNeeded() {
        if (totalSecondsToday >= limitSeconds) {
            showOverlay()
        } else {
            hideOverlay()
        }
    }

    private fun showOverlay() {
        if (isOverlayShown) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !android.provider.Settings.canDrawOverlays(this)) {
            // Can't show overlay without permission
            return
        }

        val context = this
        handler.post {
            try {
                val windowParams = WindowManager.LayoutParams(
                    WindowManager.LayoutParams.MATCH_PARENT,
                    WindowManager.LayoutParams.MATCH_PARENT,
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                    } else {
                        @Suppress("DEPRECATION")
                        WindowManager.LayoutParams.TYPE_PHONE
                    },
                    WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON,
                    PixelFormat.TRANSLUCENT
                ).apply {
                    gravity = Gravity.CENTER
                }

                // Programmatic Premium Blocker UI Design
                overlayView = LinearLayout(context).apply {
                    orientation = LinearLayout.VERTICAL
                    gravity = Gravity.CENTER
                    setBackgroundColor(Color.parseColor("#121212")) // Premium Dark theme
                    setPadding(50, 50, 50, 50)

                    // Prevent Back key dismiss
                    isFocusable = true
                    isFocusableInTouchMode = true
                    setOnKeyListener { _, keyCode, event ->
                        if (keyCode == KeyEvent.KEYCODE_BACK) {
                            true // Intercept and consume back key press
                        } else {
                            false
                        }
                    }
                }

                // Shield Icon/Emoji
                val iconView = TextView(context).apply {
                    text = "🛡️"
                    textSize = 64f
                    gravity = Gravity.CENTER
                    setPadding(0, 0, 0, 20)
                }

                // Title
                val titleView = TextView(context).apply {
                    text = "Focus Shield"
                    textSize = 28f
                    setTextColor(Color.WHITE)
                    gravity = Gravity.CENTER
                    setPadding(0, 0, 0, 10)
                    typeface = android.graphics.Typeface.DEFAULT_BOLD
                }

                // Subtitle
                val subtitleView = TextView(context).apply {
                    text = "Batas Waktu Penggunaan Tercapai"
                    textSize = 18f
                    setTextColor(Color.parseColor("#E0E0E0"))
                    gravity = Gravity.CENTER
                    setPadding(0, 0, 0, 40)
                }

                // Description
                val descView = TextView(context).apply {
                    text = "Anda telah mencapai limit waktu harian yang ditentukan. Silakan letakkan handphone Anda atau minta akses darurat ke orang tua/pemilik PIN."
                    textSize = 14f
                    setTextColor(Color.parseColor("#9E9E9E"))
                    gravity = Gravity.CENTER
                    setPadding(20, 0, 20, 60)
                }

                // PIN Input
                val pinInput = EditText(context).apply {
                    hint = "Masukkan PIN untuk akses tambahan"
                    setHintTextColor(Color.parseColor("#616161"))
                    setTextColor(Color.WHITE)
                    inputType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD
                    gravity = Gravity.CENTER
                    textSize = 16f
                    setPadding(20, 30, 20, 30)
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                    ).apply {
                        setMargins(40, 0, 40, 40)
                    }
                    // Styling border/background programmatically
                    setBackgroundColor(Color.parseColor("#1F1F1F"))
                }

                // Button Layout (Horizontal)
                val buttonLayout = LinearLayout(context).apply {
                    orientation = LinearLayout.HORIZONTAL
                    gravity = Gravity.CENTER
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.MATCH_PARENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT
                    )
                }

                // Grace Time Button (+15 Min)
                val graceBtn = Button(context).apply {
                    text = "+15 Menit"
                    setTextColor(Color.WHITE)
                    setBackgroundColor(Color.parseColor("#3F51B5")) // Premium Blue Accent
                    layoutParams = LinearLayout.LayoutParams(
                        0,
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                        1f
                    ).apply {
                        setMargins(20, 0, 20, 0)
                    }
                    setOnClickListener {
                        val enteredPin = pinInput.text.toString()
                        if (enteredPin == unlockPin) {
                            // Add 15 minutes of grace time
                            limitSeconds += 15 * 60
                            saveConfig()
                            hideOverlay()
                            Toast.makeText(context, "Akses tambahan 15 menit diberikan!", Toast.LENGTH_SHORT).show()
                        } else {
                            Toast.makeText(context, "PIN Salah!", Toast.LENGTH_SHORT).show()
                            pinInput.setText("")
                        }
                    }
                }

                // Full Unlock Button
                val unlockBtn = Button(context).apply {
                    text = "Buka Penuh"
                    setTextColor(Color.WHITE)
                    setBackgroundColor(Color.parseColor("#4CAF50")) // Green
                    layoutParams = LinearLayout.LayoutParams(
                        0,
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                        1f
                    ).apply {
                        setMargins(20, 0, 20, 0)
                    }
                    setOnClickListener {
                        val enteredPin = pinInput.text.toString()
                        if (enteredPin == unlockPin) {
                            // Deactivate blocking by setting limit to a huge number for today
                            limitSeconds = 24 * 60 * 60 // 24 hours
                            saveConfig()
                            hideOverlay()
                            Toast.makeText(context, "Akses dibuka penuh untuk hari ini!", Toast.LENGTH_SHORT).show()
                        } else {
                            Toast.makeText(context, "PIN Salah!", Toast.LENGTH_SHORT).show()
                            pinInput.setText("")
                        }
                    }
                }

                buttonLayout.addView(graceBtn)
                buttonLayout.addView(unlockBtn)

                overlayView?.addView(iconView)
                overlayView?.addView(titleView)
                overlayView?.addView(subtitleView)
                overlayView?.addView(descView)
                overlayView?.addView(pinInput)
                overlayView?.addView(buttonLayout)

                windowManager?.addView(overlayView, windowParams)
                isOverlayShown = true
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    private fun hideOverlay() {
        if (!isOverlayShown) return
        handler.post {
            try {
                overlayView?.let {
                    windowManager?.removeView(it)
                }
                overlayView = null
                isOverlayShown = false
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    private fun sendTimeUpdateBroadcast() {
        val intent = Intent("com.lomba.focusshield.TIME_UPDATE").apply {
            putExtra("secondsToday", totalSecondsToday)
            putExtra("limitSeconds", limitSeconds)
            putExtra("isLocked", isOverlayShown)
            setPackage(packageName)
        }
        sendBroadcast(intent)
    }

    private fun resetDailyTimerIfNewDay() {
        val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
        val todayStr = getTodayDateString()
        val lastSavedDate = sharedPref.getString("last_saved_date", "")

        if (todayStr != lastSavedDate) {
            totalSecondsToday = 0
            // Also restore original limit
            val originalLimitMinutes = sharedPref.getInt("original_limit_minutes", 60)
            limitSeconds = originalLimitMinutes * 60

            sharedPref.edit().apply {
                putString("last_saved_date", todayStr)
                putInt("limit_seconds", limitSeconds)
                putInt("seconds_today", totalSecondsToday)
                apply()
            }
        }
    }

    private fun getTodayDateString(): String {
        val dateFormat = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault())
        return dateFormat.format(Date())
    }

    private fun loadConfig() {
        val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
        val todayStr = getTodayDateString()
        val lastSavedDate = sharedPref.getString("last_saved_date", "")

        if (todayStr == lastSavedDate) {
            totalSecondsToday = sharedPref.getInt("seconds_today", 0)
            limitSeconds = sharedPref.getInt("limit_seconds", 60 * 60)
        } else {
            totalSecondsToday = 0
            val originalLimitMinutes = sharedPref.getInt("original_limit_minutes", 60)
            limitSeconds = originalLimitMinutes * 60
        }
        unlockPin = sharedPref.getString("unlock_pin", "1234") ?: "1234"
    }

    private fun saveTime() {
        val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
        sharedPref.edit().apply {
            putInt("seconds_today", totalSecondsToday)
            putString("last_saved_date", getTodayDateString())
            apply()
        }
    }

    private fun saveConfig() {
        val sharedPref = getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
        sharedPref.edit().apply {
            putInt("limit_seconds", limitSeconds)
            putString("unlock_pin", unlockPin)
            apply()
        }
    }

    private fun updateNotification() {
        val minutesToday = totalSecondsToday / 60
        val limitMinutes = limitSeconds / 60
        val notification = createNotification(
            "Focus Shield Aktif",
            "Penggunaan hari ini: $minutesToday m / Batas: $limitMinutes m"
        )
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.notify(NOTIFICATION_ID, notification)
    }

    private fun createNotification(title: String, content: String): Notification {
        val notificationIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, notificationIntent,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT else PendingIntent.FLAG_UPDATE_CURRENT
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(content)
            .setSmallIcon(android.R.drawable.ic_lock_idle_lock) // System lock icon
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val serviceChannel = NotificationChannel(
                CHANNEL_ID,
                "Focus Shield Monitor Channel",
                NotificationManager.IMPORTANCE_LOW
            )
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(serviceChannel)
        }
    }

    override fun onDestroy() {
        stopTracking()
        hideOverlay()
        unregisterReceiver(screenReceiver)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }
}
