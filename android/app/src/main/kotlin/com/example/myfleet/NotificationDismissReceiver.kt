package com.example.myfleet

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class NotificationDismissReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action == "NOTIFICATION_DISMISSED") {
            MainActivity.notifyDismissal()
        }
    }
}