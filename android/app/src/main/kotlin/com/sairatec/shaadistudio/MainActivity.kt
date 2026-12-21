package com.sairatec.shaadistudio

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import android.provider.MediaStore
import androidx.core.content.FileProvider
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.framework.image.ByteBufferExtractor
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.imagesegmenter.ImageSegmenter
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.roundToInt
import java.util.concurrent.Executors

/** The segmenter found too little of a person to keep. */
class NoPersonException : Exception()

class MainActivity : FlutterActivity() {
    private val io = Executors.newSingleThreadExecutor()
    private val shareDir by lazy { File(cacheDir, "shared_cards").apply { mkdirs() } }
    private val prefs by lazy { getSharedPreferences("studio", MODE_PRIVATE) }
    private var pending: Pair<ByteArray, MethodChannel.Result>? = null
    private val saveRequest = 442
    private val photoRequest = 443
    private val folderRequest = 444
    private val photoDir by lazy { File(filesDir, "photos").apply { mkdirs() } }
    // Results waiting for the photo picker or the folder picker.
    private val waiting = mutableMapOf<Int, MethodChannel.Result>()
    // Created on first use, on the io thread only.
    private var segmenter: ImageSegmenter? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.sairatec.shaadistudio/files")
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "read" -> work(result) { prefs.getString(call.arguments as String, null) }
                    "write" -> work(result) {
                        val key = requireNotNull(call.argument<String>("key"))
                        val value = requireNotNull(call.argument<String>("value"))
                        check(prefs.edit().putString(key, value).commit())
                        null
                    }
                    "save" -> {
                        if (pending != null) {
                            result.error("busy", "Save in progress", null)
                        } else {
                            val bytes = requireNotNull(call.argument<ByteArray>("bytes"))
                            val pdf = call.argument<Boolean>("pdf") == true
                            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = if (pdf) "application/pdf" else "image/png"
                                putExtra(Intent.EXTRA_TITLE, if (pdf) "Invitation.pdf" else "Invitation.png")
                            }
                            pending = Pair(bytes, result)
                            try {
                                startActivityForResult(intent, saveRequest)
                            } catch (e: Exception) {
                                pending = null
                                throw e
                            }
                        }
                    }
                    "photoDir" -> work(result) { photoDir.absolutePath }
                    "pickPhoto" -> pick(photoRequest, result) {
                        if (Build.VERSION.SDK_INT >= 33) {
                            Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*")
                        } else {
                            Intent(Intent.ACTION_GET_CONTENT).setType("image/*")
                                .addCategory(Intent.CATEGORY_OPENABLE)
                        }
                    }
                    "removeBackground" -> {
                        val name = call.arguments as String
                        work(result) { removeBackground(name) }
                    }
                    "pickFolder" -> pick(folderRequest, result) {
                        Intent(Intent.ACTION_OPEN_DOCUMENT_TREE)
                    }
                    "saveToFolder" -> {
                        val tree = Uri.parse(requireNotNull(call.argument<String>("folder")))
                        val name = requireNotNull(call.argument<String>("name"))
                        val bytes = requireNotNull(call.argument<ByteArray>("bytes"))
                        work(result) {
                            val parent = DocumentsContract.buildDocumentUriUsingTree(
                                tree, DocumentsContract.getTreeDocumentId(tree),
                            )
                            val file = requireNotNull(
                                DocumentsContract.createDocument(contentResolver, parent, "image/png", name),
                            )
                            requireNotNull(contentResolver.openOutputStream(file, "w")).use { it.write(bytes) }
                            null
                        }
                    }
                    "share" -> {
                        val bytes = requireNotNull(call.argument<ByteArray>("bytes"))
                        io.execute {
                            try {
                                purgeOldShares()
                                val file = File.createTempFile("invitation-", ".png", shareDir)
                                file.writeBytes(bytes)
                                val uri = FileProvider.getUriForFile(this, "$packageName.cards", file)
                                val share = Intent(Intent.ACTION_SEND).apply {
                                    type = "image/png"
                                    putExtra(Intent.EXTRA_STREAM, uri)
                                    clipData = ClipData.newRawUri("Invitation", uri)
                                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                }
                                runOnUiThread {
                                    try {
                                        startActivity(Intent.createChooser(share, null))
                                        result.success(null)
                                    } catch (e: Exception) { fail(result, e) }
                                }
                            } catch (e: Exception) { fail(result, e) }
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) { fail(result, e) }
        }
        io.execute { purgeOldShares() }
    }

    private fun purgeOldShares() {
        val cutoff = System.currentTimeMillis() - 24L * 60 * 60 * 1000
        shareDir.listFiles()?.filter { it.lastModified() < cutoff }?.forEach { it.delete() }
    }

    /** Starts a system picker, answering [result] in onActivityResult. */
    private fun pick(request: Int, result: MethodChannel.Result, intent: () -> Intent) {
        if (waiting.containsKey(request)) {
            result.error("busy", "Picker already open", null)
            return
        }
        waiting[request] = result
        try {
            try {
                startActivityForResult(intent(), request)
            } catch (e: ActivityNotFoundException) {
                if (request != photoRequest) throw e
                // Some devices lack the system photo picker: use any image source.
                startActivityForResult(
                    Intent(Intent.ACTION_GET_CONTENT).setType("image/*").addCategory(Intent.CATEGORY_OPENABLE),
                    request,
                )
            }
        } catch (e: Exception) {
            waiting.remove(request)
            throw e
        }
    }

    /** Copies a picked photo, upright and at most 1600 pixels, into [photoDir]. */
    private fun importPhoto(uri: Uri): String {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        contentResolver.openInputStream(uri).use { BitmapFactory.decodeStream(it, null, bounds) }
        require(bounds.outWidth > 0 && bounds.outHeight > 0) { "Not an image" }
        var sample = 1
        while (maxOf(bounds.outWidth, bounds.outHeight) / (sample * 2) >= 1600) sample *= 2
        val decoded = requireNotNull(
            contentResolver.openInputStream(uri).use {
                BitmapFactory.decodeStream(it, null, BitmapFactory.Options().apply { inSampleSize = sample })
            },
        )
        val orientation = contentResolver.openInputStream(uri)?.use {
            ExifInterface(it).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
        } ?: ExifInterface.ORIENTATION_NORMAL
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.postScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> { matrix.postRotate(90f); matrix.postScale(-1f, 1f) }
            ExifInterface.ORIENTATION_TRANSVERSE -> { matrix.postRotate(270f); matrix.postScale(-1f, 1f) }
        }
        val upright = if (matrix.isIdentity) decoded else
            Bitmap.createBitmap(decoded, 0, 0, decoded.width, decoded.height, matrix, true)
        val file = File.createTempFile("photo-", ".jpg", photoDir)
        try {
            file.outputStream().use { check(upright.compress(Bitmap.CompressFormat.JPEG, 88, it)) }
        } catch (e: Exception) {
            file.delete()
            throw e
        }
        return file.name
    }

    private fun segmenter(): ImageSegmenter = segmenter ?: run {
        val key = FlutterInjector.instance().flutterLoader()
            .getLookupKeyForAsset("assets/models/selfie_segmenter.tflite")
        val bytes = assets.open(key).use { it.readBytes() }
        val model = ByteBuffer.allocateDirect(bytes.size).order(ByteOrder.nativeOrder())
        model.put(bytes).rewind()
        val options = ImageSegmenter.ImageSegmenterOptions.builder()
            .setBaseOptions(BaseOptions.builder().setModelAssetBuffer(model).build())
            .setRunningMode(RunningMode.IMAGE)
            .setOutputConfidenceMasks(true)
            .setOutputCategoryMask(false)
            .build()
        ImageSegmenter.createFromOptions(this, options).also { segmenter = it }
    }

    /**
     * Keeps only the people in a photo from [photoDir], on the device, and
     * saves them as a new transparent PNG. Returns the new file name.
     */
    private fun removeBackground(name: String): String {
        require(!name.contains('/'))
        val source = requireNotNull(BitmapFactory.decodeFile(File(photoDir, name).path))
        val scale = minOf(1f, 1024f / maxOf(source.width, source.height))
        val sized = if (scale < 1f) {
            Bitmap.createScaledBitmap(
                source, (source.width * scale).roundToInt(), (source.height * scale).roundToInt(), true,
            )
        } else source
        val photo = if (sized.config == Bitmap.Config.ARGB_8888) sized else sized.copy(Bitmap.Config.ARGB_8888, false)
        val masks = segmenter().segment(BitmapImageBuilder(photo).build()).confidenceMasks().get()
        val w = photo.width
        val h = photo.height
        val pixels = IntArray(w * h)
        photo.getPixels(pixels, 0, w, 0, 0, w, h)
        var kept = 0
        try {
            // The model has one category, "selfie": each value is the chance
            // that the pixel belongs to a person.
            val mask = masks[0]
            val person = ByteBufferExtractor.extract(mask).order(ByteOrder.nativeOrder()).asFloatBuffer()
            for (y in 0 until h) {
                val row = (y * mask.height / h) * mask.width
                for (x in 0 until w) {
                    val p = person.get(row + x * mask.width / w)
                    // Smooth the edge between 0.35 and 0.65 to avoid a hard cut.
                    val t = ((p - .35f) / .3f).coerceIn(0f, 1f)
                    val alpha = (t * t * (3 - 2 * t) * 255).roundToInt()
                    if (alpha > 127) kept++
                    val i = y * w + x
                    pixels[i] = (alpha shl 24) or (pixels[i] and 0x00ffffff)
                }
            }
        } finally {
            masks.forEach { it.close() }
        }
        if (kept < w * h / 100) throw NoPersonException()
        val cutout = Bitmap.createBitmap(pixels, w, h, Bitmap.Config.ARGB_8888)
        val file = File.createTempFile("cutout-", ".png", photoDir)
        try {
            file.outputStream().use { check(cutout.compress(Bitmap.CompressFormat.PNG, 100, it)) }
        } catch (e: Exception) {
            file.delete()
            throw e
        }
        return file.name
    }

    private fun fail(result: MethodChannel.Result, e: Exception) {
        val code = if (e is NoPersonException) "noPerson" else "storage"
        runOnUiThread { result.error(code, e.javaClass.simpleName, null) }
    }

    private fun work(result: MethodChannel.Result, block: () -> Any?) {
        io.execute {
            try {
                val value = block()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) { fail(result, e) }
        }
    }

    @Deprecated("FlutterActivity delegates Android activity results to this callback")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        val picked = data?.data.takeIf { resultCode == Activity.RESULT_OK }
        when (requestCode) {
            photoRequest -> {
                val result = waiting.remove(requestCode) ?: return
                if (picked == null) result.success(null) else work(result) { importPhoto(picked) }
                return
            }
            folderRequest -> {
                val result = waiting.remove(requestCode) ?: return
                result.success(picked?.toString())
                return
            }
        }
        if (requestCode != saveRequest) return
        val (bytes, result) = pending ?: return
        pending = null
        val destination = data?.data
        if (resultCode != Activity.RESULT_OK || destination == null) {
            result.success(false)
            return
        }
        work(result) {
            requireNotNull(contentResolver.openOutputStream(destination, "w")).use { it.write(bytes) }
            true
        }
    }

    override fun onDestroy() {
        io.execute { segmenter?.close() }
        io.shutdown()
        super.onDestroy()
    }
}
