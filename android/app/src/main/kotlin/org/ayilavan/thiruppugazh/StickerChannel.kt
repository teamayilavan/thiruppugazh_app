package org.ayilavan.thiruppugazh

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Offers the sticker pack to WhatsApp and WhatsApp Business. */
class StickerChannel(private val activity: Activity) {
    private var pending: MethodChannel.Result? = null

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "org.ayilavan.thiruppugazh/stickers").setMethodCallHandler { call, result ->
            when (call.method) {
                "isAdded" -> {
                    val apps = installed()
                    result.success(apps.isNotEmpty() && apps.all { hasPack(it) })
                }
                "addPack" -> addPack(result)
                else -> result.notImplemented()
            }
        }
    }

    private fun installed() = listOf("com.whatsapp", "com.whatsapp.w4b").filter {
        try {
            activity.packageManager.getApplicationInfo(it, 0).enabled
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun hasPack(app: String): Boolean {
        val uri = Uri.Builder()
            .scheme("content")
            .authority("$app.provider.sticker_whitelist_check")
            .appendPath("is_whitelisted")
            .appendQueryParameter("authority", StickerPack.authority(activity))
            .appendQueryParameter("identifier", StickerPack.pack(activity).getString("identifier"))
            .build()
        return try {
            activity.contentResolver.query(uri, null, null, null, null)?.use {
                it.moveToFirst() && it.getInt(it.getColumnIndexOrThrow("result")) == 1
            } ?: false
        } catch (e: Exception) {
            Log.w(TAG, "Could not ask $app about the pack", e)
            false
        }
    }

    private fun addPack(result: MethodChannel.Result) {
        val apps = installed()
        if (apps.isEmpty()) return result.success("noWhatsApp")
        if (pending != null) return result.success("cancelled")
        val missing = apps.filterNot { hasPack(it) }
        if (missing.isEmpty()) return result.success("added")
        val pack = StickerPack.pack(activity)
        val intent = Intent("com.whatsapp.intent.action.ENABLE_STICKER_PACK")
            .putExtra("sticker_pack_id", pack.getString("identifier"))
            .putExtra("sticker_pack_authority", StickerPack.authority(activity))
            .putExtra("sticker_pack_name", pack.getString("name"))
        // With one WhatsApp lacking it, go straight there; otherwise let the user choose.
        val request = missing.singleOrNull()?.let { intent.setPackage(it) }
            ?: Intent.createChooser(intent, null)
        try {
            pending = result
            activity.startActivityForResult(request, REQUEST)
        } catch (e: ActivityNotFoundException) {
            pending = null
            result.success("noWhatsApp")
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        val error = data?.getStringExtra("validation_error")
        if (error != null) Log.e(TAG, "WhatsApp refused the pack: $error")
        pending?.success(
            when {
                resultCode == Activity.RESULT_OK -> "added"
                error != null -> "failed"
                else -> "cancelled"
            },
        )
        pending = null
        return true
    }

    private companion object {
        const val TAG = "Stickers"
        const val REQUEST = 200
    }
}
