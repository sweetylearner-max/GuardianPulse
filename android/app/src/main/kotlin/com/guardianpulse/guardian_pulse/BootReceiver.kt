package com.guardianpulse.guardian_pulse

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences

/**
 * Restarts the Flutter app's background service on device reboot.
 * Only restarts if GuardianPulse was active before shutdown.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        val prefs: SharedPreferences =
            context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

        // Check the 'is_active' flag saved by Flutter shared_preferences
        // Flutter stores keys with "flutter." prefix
        val isActive = prefs.getBoolean("flutter.is_active", false)

        if (isActive) {
            // Launch the main activity in background mode
            val launchIntent = context.packageManager
                .getLaunchIntentForPackage(context.packageName)
                ?.apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    putExtra("auto_start", true)
                }
            if (launchIntent != null) {
                context.startActivity(launchIntent)
            }
        }
    }
}
