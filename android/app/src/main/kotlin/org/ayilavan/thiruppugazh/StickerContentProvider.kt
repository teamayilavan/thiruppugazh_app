package org.ayilavan.thiruppugazh

import android.content.ContentProvider
import android.content.ContentValues
import android.content.UriMatcher
import android.content.res.AssetFileDescriptor
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import java.io.FileNotFoundException
import org.json.JSONObject

/** WhatsApp's sticker protocol: the pack's details, its stickers and their files. */
class StickerContentProvider : ContentProvider() {
    private val matcher by lazy {
        val authority = StickerPack.authority(context!!)
        UriMatcher(UriMatcher.NO_MATCH).apply {
            addURI(authority, "metadata", METADATA)
            addURI(authority, "metadata/*", METADATA_ONE)
            addURI(authority, "stickers/*", STICKERS)
            addURI(authority, "stickers_asset/*/*", ASSET)
        }
    }

    override fun onCreate() = true

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor {
        val context = context!!
        val contents = StickerPack.contents(context)
        val pack = StickerPack.pack(context)
        val known = uri.lastPathSegment == pack.getString("identifier")
        val cursor = when (matcher.match(uri)) {
            METADATA -> metadata(contents, pack)
            METADATA_ONE -> if (known) metadata(contents, pack) else MatrixCursor(METADATA_COLUMNS)
            STICKERS -> stickers(pack, known)
            else -> throw IllegalArgumentException("Unknown URI: $uri")
        }
        cursor.setNotificationUri(context.contentResolver, uri)
        return cursor
    }

    private fun metadata(contents: JSONObject, pack: JSONObject): MatrixCursor {
        val cursor = MatrixCursor(METADATA_COLUMNS)
        cursor.addRow(
            arrayOf<Any>(
                pack.getString("identifier"),
                pack.getString("name"),
                pack.getString("publisher"),
                pack.getString("tray_image_file"),
                contents.optString("android_play_store_link"),
                contents.optString("ios_app_store_link"),
                pack.optString("publisher_email"),
                pack.optString("publisher_website"),
                pack.optString("privacy_policy_website"),
                pack.optString("license_agreement_website"),
                pack.getString("image_data_version"),
                if (pack.optBoolean("avoid_cache")) 1 else 0,
                if (pack.optBoolean("animated_sticker_pack")) 1 else 0,
            ),
        )
        return cursor
    }

    private fun stickers(pack: JSONObject, known: Boolean): MatrixCursor {
        val cursor = MatrixCursor(
            arrayOf("sticker_file_name", "sticker_emoji", "sticker_accessibility_text"),
        )
        if (!known) return cursor
        val stickers = pack.getJSONArray("stickers")
        for (i in 0 until stickers.length()) {
            val sticker = stickers.getJSONObject(i)
            val emojis = sticker.getJSONArray("emojis")
            cursor.addRow(
                arrayOf<Any>(
                    sticker.getString("image_file"),
                    (0 until emojis.length()).joinToString(",") { emojis.getString(it) },
                    sticker.optString("accessibility_text"),
                ),
            )
        }
        return cursor
    }

    override fun openAssetFile(uri: Uri, mode: String): AssetFileDescriptor {
        val context = context!!
        val segments = uri.pathSegments
        if (matcher.match(uri) != ASSET || mode != "r") throw FileNotFoundException(uri.toString())
        val pack = StickerPack.pack(context)
        val name = segments[2]
        // Only the tray and the listed stickers are served.
        val stickers = pack.getJSONArray("stickers")
        val listed = name == pack.getString("tray_image_file") ||
            (0 until stickers.length()).any { stickers.getJSONObject(it).getString("image_file") == name }
        if (segments[1] != pack.getString("identifier") || !listed) {
            throw FileNotFoundException(uri.toString())
        }
        return context.assets.openFd("${StickerPack.ASSET_DIR}/$name")
    }

    override fun getType(uri: Uri): String {
        val authority = StickerPack.authority(context!!)
        return when (matcher.match(uri)) {
            METADATA -> "vnd.android.cursor.dir/vnd.$authority.metadata"
            METADATA_ONE -> "vnd.android.cursor.item/vnd.$authority.metadata"
            STICKERS -> "vnd.android.cursor.dir/vnd.$authority.stickers"
            ASSET -> if (uri.lastPathSegment!!.endsWith(".png")) "image/png" else "image/webp"
            else -> throw IllegalArgumentException("Unknown URI: $uri")
        }
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri =
        throw UnsupportedOperationException()

    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?): Int =
        throw UnsupportedOperationException()

    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int =
        throw UnsupportedOperationException()

    private companion object {
        const val METADATA = 1
        const val METADATA_ONE = 2
        const val STICKERS = 3
        const val ASSET = 4
        val METADATA_COLUMNS = arrayOf(
            "sticker_pack_identifier",
            "sticker_pack_name",
            "sticker_pack_publisher",
            "sticker_pack_icon",
            "android_play_store_link",
            "ios_app_download_link",
            "sticker_pack_publisher_email",
            "sticker_pack_publisher_website",
            "sticker_pack_privacy_policy_website",
            "sticker_pack_license_agreement_website",
            "image_data_version",
            "whatsapp_will_not_cache_stickers",
            "animated_sticker_pack",
        )
    }
}
