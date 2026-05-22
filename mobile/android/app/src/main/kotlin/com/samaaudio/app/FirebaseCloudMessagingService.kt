package com.samaaudio.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import androidx.core.app.NotificationManagerCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

class FirebaseCloudMessagingService : FirebaseMessagingService() {

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    override fun onNewToken(token: String) {
        super.onNewToken(token)
        // Send token to server for push notifications
    }

    override fun onMessageReceived(message: RemoteMessage) {
        super.onMessageReceived(message)

        val notification = message.notification
        val data = message.data

        if (data.isNotEmpty()) {
            handleDataMessage(data)
        }

        notification?.let {
            // Handle notification message
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "sama_audio_default",
                "Sama Audio",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Default notification channel for Sama Audio"
                enableVibration(true)
            }

            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun handleDataMessage(data: Map<String, String>) {
        val type = data["type"] ?: return

        when (type) {
            "incoming_call" -> {
                // Handle incoming call notification
            }
            "missed_call" -> {
                // Handle missed call notification
            }
            "recharge_success" -> {
                // Handle recharge success notification
            }
            "review_received" -> {
                // Handle new review notification
            }
        }
    }
}