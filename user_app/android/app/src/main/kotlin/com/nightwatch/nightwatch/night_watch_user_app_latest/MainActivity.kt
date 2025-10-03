package com.nightwatch.nightwatch

import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import androidx.annotation.RequiresApi
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity(){
    private val CHANNEL = "alert_channel"
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        handleIntent(intent)

    }
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent) {
        val action = intent.action
        val data = intent.data?.toString()

        if (action == Intent.ACTION_VIEW && data != null) {
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL)
                .invokeMethod("onFireAlert", data)
        }
    }
    @RequiresApi(Build.VERSION_CODES.N_MR1)
    private fun publishShortcuts() {
        val shortcutManager = getSystemService(ShortcutManager::class.java)
        val shortcut = ShortcutInfo.Builder(this, "fire_alert")
            .setShortLabel("Fire Alert")
            .setLongLabel("Send a fire alert")
            .setIntent(Intent(Intent.ACTION_VIEW, Uri.parse("nightwatchresponders://fire_alert")))
            .build()

        shortcutManager?.dynamicShortcuts = listOf(shortcut)
    }
}
