package com.lomba.focusshield

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            val sharedPref = context.getSharedPreferences("FocusShieldPrefs", Context.MODE_PRIVATE)
            val isEnabled = sharedPref.getBoolean("service_enabled", false)
            
            if (isEnabled) {
                val limitMinutes = sharedPref.getInt("original_limit_minutes", 60)
                val pin = sharedPref.getString("unlock_pin", "1234") ?: "1234"
                
                val serviceIntent = Intent(context, ScreenTimeService::class.java).apply {
                    putExtra("limitMinutes", limitMinutes)
                    putExtra("pin", pin)
                }
                
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(serviceIntent)
                } else {
                    context.startService(serviceIntent)
                }
            }
        }
    }
}
