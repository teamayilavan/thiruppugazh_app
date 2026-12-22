package org.ayilavan.thiruppugazh

import android.content.Context
import org.json.JSONObject

/** The bundled sticker pack, read straight from the APK (no Flutter engine needed). */
object StickerPack {
    const val ASSET_DIR = "flutter_assets/assets/stickers"

    /** WhatsApp requires the authority to begin with the package name. */
    fun authority(context: Context) = "${context.packageName}.stickercontentprovider"

    fun contents(context: Context): JSONObject =
        JSONObject(context.assets.open("$ASSET_DIR/contents.json").bufferedReader().use { it.readText() })

    fun pack(context: Context): JSONObject =
        contents(context).getJSONArray("sticker_packs").getJSONObject(0)
}
