package com.sfbeta.sfbeta

import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var nativePlayers: NativePlayers? = null

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        nativePlayers?.releaseAll()
        nativePlayers = null
        RadioService.commands = null
        RadioService.hide(applicationContext)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** Radyo çalarken geri tuşu uygulamayı kapatmaz, arkaya alır. */
    override fun popSystemNavigator(): Boolean =
        if (RadioService.active) moveTaskToBack(true) else super.popSystemNavigator()

    /** Televizyonda önce TV arayüzü aranır. Uygulama kurulu değilse null. */
    private fun launchIntent(name: String?): Intent? =
        if (name == null) null
        else packageManager.getLeanbackLaunchIntentForPackage(name)
            ?: packageManager.getLaunchIntentForPackage(name)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        nativePlayers = NativePlayers(
            applicationContext,
            flutterEngine.renderer,
            flutterEngine.dartExecutor.binaryMessenger
        )
        val radio = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sfbeta/radio")
        RadioService.commands = { radio.invokeMethod(it, null) }
        radio.setMethodCallHandler { call, result ->
            when (call.method) {
                "show" -> {
                    RadioService.show(
                        applicationContext,
                        call.argument<String>("title") ?: "",
                        call.argument<String>("text") ?: "",
                        call.argument<String>("state") ?: "paused"
                    )
                    result.success(null)
                }
                "hide" -> {
                    RadioService.hide(applicationContext)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sfbeta/apps")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "vpnActive" -> {
                        val cm = getSystemService(Context.CONNECTIVITY_SERVICE)
                            as ConnectivityManager
                        val caps = cm.getNetworkCapabilities(cm.activeNetwork)
                        result.success(
                            caps?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) ?: false
                        )
                    }
                    "installed" ->
                        result.success(launchIntent(call.argument<String>("package")) != null)
                    "open" -> {
                        val intent = launchIntent(call.argument<String>("package"))
                        if (intent != null) startActivity(intent)
                        result.success(intent != null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sfbeta/updater")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canInstall" -> result.success(
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                            packageManager.canRequestPackageInstalls() else true
                    )
                    "openInstallSettings" -> {
                        val opened = try {
                            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                                Intent(
                                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    Uri.parse("package:$packageName")
                                )
                            else Intent(Settings.ACTION_SECURITY_SETTINGS)
                            startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                            true
                        } catch (e: Exception) {
                            false
                        }
                        result.success(opened)
                    }
                    "install" -> {
                        try {
                            val file = File(call.argument<String>("path")!!)
                            val uri = FileProvider.getUriForFile(
                                this, "$packageName.updates", file
                            )
                            val intent = Intent(Intent.ACTION_VIEW)
                                .setDataAndType(uri, "application/vnd.android.package-archive")
                                .addFlags(
                                    Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                        Intent.FLAG_ACTIVITY_NEW_TASK
                                )
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("install_failed", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
