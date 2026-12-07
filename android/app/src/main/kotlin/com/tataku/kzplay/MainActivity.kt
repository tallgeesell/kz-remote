// SPDX-License-Identifier: AGPL-3.0-only
package com.tataku.kzplay

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.util.Base64
import android.view.InputDevice
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.Surface
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.io.File
import java.security.KeyStore
import java.security.cert.X509Certificate

object KzNative {
    init {
        System.loadLibrary("kzplay_native")
    }

    @JvmStatic
    external fun setSurface(sessionPtr: Long, surface: Surface?)

    /** Takes ownership of [fd] (seekable, rw). Recording begins at the next keyframe. */
    @JvmStatic
    external fun recordStart(sessionPtr: Long, fd: Int): Boolean

    /** Finishes the MP4. Returns video frames written (0 = nothing usable). */
    @JvmStatic
    external fun recordStop(sessionPtr: Long): Long

    /** "방금 30초 저장" buffer on/off. */
    @JvmStatic
    external fun replayEnable(sessionPtr: Long, on: Boolean)

    /** Writes the buffered last ~30 s to [fd] (ownership passes). Blocking. Returns video frames written. */
    @JvmStatic
    external fun replaySave(sessionPtr: Long, fd: Int): Long
}

/**
 * Exports the system trust store as a PEM bundle for OpenSSL/curl inside chiaki
 * (PSN hole punching verifies TLS peers; Android has no CA file path OpenSSL can read).
 * Only system CAs — user-installed CAs are intentionally not trusted here.
 */
object CaBundle {
    fun export(context: Context): String {
        val out = File(context.filesDir, "cacert.pem")
        val ks = KeyStore.getInstance("AndroidCAStore")
        ks.load(null)
        val sb = StringBuilder()
        for (alias in ks.aliases()) {
            if (!alias.startsWith("system:")) continue
            val cert = ks.getCertificate(alias) as? X509Certificate ?: continue
            sb.append("-----BEGIN CERTIFICATE-----\n")
            sb.append(Base64.encodeToString(cert.encoded, Base64.DEFAULT))
            sb.append("-----END CERTIFICATE-----\n")
        }
        val tmp = File(context.filesDir, "cacert.pem.tmp")
        tmp.writeText(sb.toString())
        if (!tmp.renameTo(out)) {
            out.delete()
            tmp.renameTo(out)
        }
        return out.absolutePath
    }
}

/** Hands a Flutter texture's Surface to the native MediaCodec decoder of a session; screenshots and recording. */
class KzVideo(private val context: Context, private val registry: TextureRegistry) {
    private var producer: TextureRegistry.SurfaceProducer? = null
    private var sessionPtr = 0L
    private var width = 0
    private var height = 0
    private var recordingFile: File? = null
    private var recordingSince = 0L

    fun create(width: Int, height: Int): Long {
        release()
        this.width = width
        this.height = height
        val p = registry.createSurfaceProducer()
        p.setSize(width, height)
        p.setCallback(object : TextureRegistry.SurfaceProducer.Callback {
            override fun onSurfaceAvailable() {
                if (sessionPtr != 0L) KzNative.setSurface(sessionPtr, p.surface)
            }

            override fun onSurfaceCleanup() {
                if (sessionPtr != 0L) KzNative.setSurface(sessionPtr, null)
            }
        })
        producer = p
        return p.id()
    }

    fun attach(ptr: Long) {
        sessionPtr = ptr
        producer?.let { KzNative.setSurface(ptr, it.surface) }
        if (replayOn) KzNative.replayEnable(ptr, true)
    }

    fun detach() {
        replayThread?.join() // a 30-second save still reads the session's buffer: let it finish first
        replayThread = null
        if (sessionPtr != 0L) {
            stopRecording() // session is ending: finish the file before the native side goes away
            KzNative.setSurface(sessionPtr, null)
        }
        sessionPtr = 0L
    }

    fun release() {
        detach()
        producer?.release()
        producer = null
    }

    // ------------------------------------------------------------------ screenshot

    /** Copies the last decoded frame (game picture only, no on-screen pad) into Pictures/KZ remote. */
    fun screenshot(done: (String?, String?) -> Unit) {
        val surface = producer?.surface
        if (surface == null || !surface.isValid || width <= 0) { done(null, "no_video"); return }
        val bmp = android.graphics.Bitmap.createBitmap(width, height, android.graphics.Bitmap.Config.ARGB_8888)
        val handler = android.os.Handler(android.os.Looper.getMainLooper())
        android.view.PixelCopy.request(surface, bmp, { r ->
            if (r != android.view.PixelCopy.SUCCESS) { bmp.recycle(); done(null, "copy_$r"); return@request }
            Thread {
                val err = try { Watermark.stamp(context, bmp); saveImage(bmp); null } catch (e: Exception) { e.message ?: "save" }
                bmp.recycle()
                handler.post { done(if (err == null) "ok" else null, err) }
            }.start()
        }, handler)
    }

    private fun stamp() = java.text.SimpleDateFormat("yyyyMMdd_HHmmss", java.util.Locale.US).format(java.util.Date())

    private fun saveImage(bmp: android.graphics.Bitmap) {
        val name = "KZPlay_${stamp()}.jpg"
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, name)
            put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
            if (Build.VERSION.SDK_INT >= 29) {
                put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/KZ remote")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            } else {
                val dir = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES), "KZ remote").apply { mkdirs() }
                @Suppress("DEPRECATION")
                put(MediaStore.Images.Media.DATA, File(dir, name).absolutePath)
            }
        }
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: throw IllegalStateException("insert")
        try {
            resolver.openOutputStream(uri)!!.use { out ->
                if (!bmp.compress(android.graphics.Bitmap.CompressFormat.JPEG, 95, out)) throw IllegalStateException("encode")
            }
            if (Build.VERSION.SDK_INT >= 29) {
                resolver.update(uri, ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }, null, null)
            }
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }

    // ------------------------------------------------------------------ recording

    val isRecording get() = recordingFile != null

    /** Starts writing the raw stream into a cache file; the watermarked copy goes to Movies/KZ remote on stop. */
    fun startRecording(): String? {
        if (sessionPtr == 0L) return "no_session"
        if (recordingFile != null) return null
        val dir = File(context.cacheDir, "rec").apply { mkdirs() }
        val f = File(dir, "KZremote_${stamp()}.mp4")
        val pfd = try {
            android.os.ParcelFileDescriptor.open(f, android.os.ParcelFileDescriptor.MODE_READ_WRITE or
                android.os.ParcelFileDescriptor.MODE_CREATE or android.os.ParcelFileDescriptor.MODE_TRUNCATE)
        } catch (e: Exception) { null } ?: return "open"
        if (!KzNative.recordStart(sessionPtr, pfd.detachFd())) { f.delete(); return "start" }
        recordingFile = f
        recordingSince = android.os.SystemClock.elapsedRealtime()
        return null
    }

    /**
     * Returns recorded seconds, or -1 if nothing usable was written.
     * The app icon is burned in afterwards in the background; a toast says when it lands in the gallery.
     */
    fun stopRecording(): Long {
        val f = recordingFile ?: return -1
        recordingFile = null
        val frames = if (sessionPtr != 0L) KzNative.recordStop(sessionPtr) else 0L
        if (frames <= 0) { f.delete(); return -1 }
        finishVideo(f)
        return (android.os.SystemClock.elapsedRealtime() - recordingSince) / 1000
    }

    // ------------------------------------------------------------------ "방금 30초 저장"

    private var replayThread: Thread? = null
    private var replayOn = false

    fun setReplay(on: Boolean) {
        replayOn = on
        if (sessionPtr != 0L) KzNative.replayEnable(sessionPtr, on)
    }

    /** Saves the buffered last ~30 s. [done] gets null on success (saving continues in the background) or an error code. */
    fun saveReplay(done: (String?) -> Unit) {
        val ptr = sessionPtr
        if (ptr == 0L || !replayOn) { done("off"); return }
        if (replayThread != null) { done("busy"); return }
        val dir = File(context.cacheDir, "rec").apply { mkdirs() }
        val f = File(dir, "KZremote_${stamp()}_30s.mp4")
        val pfd = try {
            android.os.ParcelFileDescriptor.open(f, android.os.ParcelFileDescriptor.MODE_READ_WRITE or
                android.os.ParcelFileDescriptor.MODE_CREATE or android.os.ParcelFileDescriptor.MODE_TRUNCATE)
        } catch (e: Exception) { null }
        if (pfd == null) { done("open"); return }
        val main = android.os.Handler(android.os.Looper.getMainLooper())
        val fd = pfd.detachFd()
        replayThread = Thread {
            val frames = KzNative.replaySave(ptr, fd)
            main.post {
                replayThread = null
                if (frames <= 0) { f.delete(); done("empty") } else { finishVideo(f); done(null) }
            }
        }.also { it.start() }
    }

    /** Burns in the watermark, then copies into Movies/KZ remote; a toast says when it is there. Main thread. */
    private fun finishVideo(f: File) {
        val main = android.os.Handler(android.os.Looper.getMainLooper())
        Watermark.processVideo(context, f, width, height) { out, stamped ->
            Thread {
                val ok = try { saveVideo(out ?: f, f.name); true } catch (e: Exception) { false }
                out?.delete()
                f.delete()
                val res = KzLocale.wrap(context).resources
                val msg = res.getString(when {
                    !ok -> R.string.kz_rec_failed
                    stamped -> R.string.kz_rec_saved
                    else -> R.string.kz_rec_saved_plain
                })
                main.post { android.widget.Toast.makeText(context, msg, android.widget.Toast.LENGTH_SHORT).show() }
            }.start()
        }
    }

    private fun saveVideo(src: File, name: String) {
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Video.Media.DISPLAY_NAME, name)
            put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
            if (Build.VERSION.SDK_INT >= 29) {
                put(MediaStore.Video.Media.RELATIVE_PATH, "${Environment.DIRECTORY_MOVIES}/KZ remote")
                put(MediaStore.Video.Media.IS_PENDING, 1)
            } else {
                val dir = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES), "KZ remote").apply { mkdirs() }
                @Suppress("DEPRECATION")
                put(MediaStore.Video.Media.DATA, File(dir, name).absolutePath)
            }
        }
        val uri = resolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, values) ?: throw IllegalStateException("insert")
        try {
            resolver.openOutputStream(uri)!!.use { out -> src.inputStream().use { it.copyTo(out) } }
            if (Build.VERSION.SDK_INT >= 29) {
                resolver.update(uri, ContentValues().apply { put(MediaStore.Video.Media.IS_PENDING, 0) }, null, null)
            }
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }
}

/** KZ remote 아이콘+타이포 로고 워터마크(오른쪽 아래). 스크린샷은 바로 그리고, 녹화는 끝난 뒤 다시 구워서 넣는다. */
object Watermark {
    private const val SIZE = 0.08f    // 워터마크 높이 = 화면 짧은 변의 8% (가로는 비율대로)
    private const val MARGIN = 0.025f // 가장자리 여백 = 짧은 변의 2.5%
    private const val ALPHA = 0.85f

    private fun icon(context: Context, px: Int): android.graphics.Bitmap {
        val opts = android.graphics.BitmapFactory.Options().apply { inScaled = false }
        val src = android.graphics.BitmapFactory.decodeResource(context.resources, R.drawable.kz_watermark, opts)
        val out = android.graphics.Bitmap.createScaledBitmap(src, (src.width.toLong() * px / src.height).toInt().coerceAtLeast(1), px, true)
        if (out !== src) src.recycle()
        return out
    }

    fun stamp(context: Context, bmp: android.graphics.Bitmap) {
        val short = minOf(bmp.width, bmp.height)
        val px = (short * SIZE).toInt().coerceAtLeast(24)
        val margin = (short * MARGIN).toInt()
        val ic = icon(context, px)
        val paint = android.graphics.Paint(android.graphics.Paint.FILTER_BITMAP_FLAG).apply { alpha = (255 * ALPHA).toInt() }
        android.graphics.Canvas(bmp).drawBitmap(ic, (bmp.width - margin - ic.width).toFloat(), (bmp.height - margin - ic.height).toFloat(), paint)
        ic.recycle()
    }

    /** Must be called on the main thread. [done] runs on the main thread with (output or null, watermarked?). */
    @androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
    fun processVideo(context: Context, src: File, w: Int, h: Int, done: (File?, Boolean) -> Unit) {
        val out = File(src.parentFile, src.nameWithoutExtension + "_wm.mp4")
        try {
            val short = minOf(w, h).coerceAtLeast(1)
            val px = (short * SIZE).toInt().coerceAtLeast(24)
            val mx = 2f * short * MARGIN / w
            val my = 2f * short * MARGIN / h
            val settings = androidx.media3.effect.StaticOverlaySettings.Builder()
                .setOverlayFrameAnchor(1f, -1f)             // 아이콘의 오른쪽 아래 모서리를
                .setBackgroundFrameAnchor(1f - mx, -1f + my) // 화면 오른쪽 아래(여백 안쪽)에
                .setAlphaScale(ALPHA)
                .build()
            val overlay = androidx.media3.effect.BitmapOverlay.createStaticBitmapOverlay(icon(context, px), settings)
            val effects = androidx.media3.transformer.Effects(
                listOf(),
                listOf(androidx.media3.effect.OverlayEffect(listOf<androidx.media3.effect.TextureOverlay>(overlay))),
            )
            val item = androidx.media3.transformer.EditedMediaItem.Builder(androidx.media3.common.MediaItem.fromUri(Uri.fromFile(src)))
                .setEffects(effects)
                .build()
            val transformer = androidx.media3.transformer.Transformer.Builder(context)
                .setVideoMimeType(androidx.media3.common.MimeTypes.VIDEO_H264)
                .setAudioMimeType(androidx.media3.common.MimeTypes.AUDIO_AAC)
                .addListener(object : androidx.media3.transformer.Transformer.Listener {
                    override fun onCompleted(composition: androidx.media3.transformer.Composition, result: androidx.media3.transformer.ExportResult) {
                        done(out, true)
                    }

                    override fun onError(
                        composition: androidx.media3.transformer.Composition,
                        result: androidx.media3.transformer.ExportResult,
                        exception: androidx.media3.transformer.ExportException,
                    ) {
                        android.util.Log.w("KzWatermark", "export failed", exception)
                        out.delete()
                        done(null, false) // 워터마크 실패해도 녹화는 잃지 않는다
                    }
                })
                .build()
            transformer.start(item, out.absolutePath)
        } catch (e: Exception) {
            android.util.Log.w("KzWatermark", "start failed", e)
            out.delete()
            done(null, false)
        }
    }
}

/** The app's own language choice (set from Dart), so native toasts match it. null = system. */
object KzLocale {
    @Volatile var tag: String? = null

    fun wrap(context: Context): Context {
        val t = tag ?: return context
        val conf = android.content.res.Configuration(context.resources.configuration)
        conf.setLocale(java.util.Locale.forLanguageTag(t))
        return context.createConfigurationContext(conf)
    }
}

class MainActivity : FlutterActivity() {
    private var video: KzVideo? = null
    private var pendingLaunchAction: String? = null // from the home screen widget

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        pendingLaunchAction = intent?.getStringExtra(KzWidget.EXTRA_ACTION)
        super.onCreate(savedInstanceState)
        // 디버그 빌드 전용 시험: adb shell am start -n com.tataku.kzplay/.MainActivity --es kz_wm_test /data/local/tmp/x.mp4
        val wmTest = intent?.getStringExtra("kz_wm_test")
        if (wmTest != null && (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0) {
            val tmp = File(cacheDir, "wmtest.mp4").also { File(wmTest).copyTo(it, overwrite = true) }
            val r = android.media.MediaMetadataRetriever().apply { setDataSource(tmp.absolutePath) }
            val w = r.extractMetadata(android.media.MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toInt() ?: 1280
            val h = r.extractMetadata(android.media.MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)?.toInt() ?: 720
            r.release()
            Watermark.processVideo(this, tmp, w, h) { out, ok ->
                val f = out ?: tmp
                val ex = android.media.MediaExtractor().apply { setDataSource(f.absolutePath) }
                val tracks = (0 until ex.trackCount).joinToString { ex.getTrackFormat(it).getString(android.media.MediaFormat.KEY_MIME) ?: "?" }
                ex.release()
                android.util.Log.i("KzWmTest", "done ok=$ok file=${f.absolutePath} size=${f.length()} tracks=[$tracks]")
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra(KzWidget.EXTRA_ACTION)?.let { pendingLaunchAction = it }
    }
    private var padSink: EventChannel.EventSink? = null

    // physical gamepad state (ChiakiControllerButton bits)
    private var padButtons = 0
    private var padL2 = 0          // analog trigger
    private var padR2 = 0
    private var padL2Digital = 0   // digital trigger (e.g. Switch-mode ZL/ZR)
    private var padR2Digital = 0
    private var lastPadDescriptor: String? = null
    private var swapFace = false
    private var padLx = 0f
    private var padLy = 0f
    private var padRx = 0f
    private var padRy = 0f
    private var hatButtons = 0

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        KzNative // load the .so before Dart opens it with dart:ffi
        val v = KzVideo(applicationContext, flutterEngine.renderer)
        video = v
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "kzplay/video").setMethodCallHandler { call, result ->
            when (call.method) {
                "create" -> result.success(v.create(call.argument<Int>("width")!!, call.argument<Int>("height")!!))
                "attach" -> { v.attach((call.argument<Number>("session")!!).toLong()); result.success(null) }
                "detach" -> { v.detach(); result.success(null) }
                "release" -> { v.release(); result.success(null) }
                "streaming" -> { setStreaming(call.argument<Boolean>("on") == true); result.success(null) }
                "screenshot" -> withLegacyStorage(result) {
                    v.screenshot { ok, err -> if (ok != null) result.success(true) else result.error("screenshot", err, null) }
                }
                "recordStart" -> withLegacyStorage(result) {
                    val err = v.startRecording()
                    if (err == null) result.success(true) else result.error("record", err, null)
                }
                "recordStop" -> result.success(v.stopRecording())
                "replayEnable" -> { v.setReplay(call.argument<Boolean>("on") == true); result.success(null) }
                "replaySave" -> withLegacyStorage(result) {
                    v.saveReplay { err -> if (err == null) result.success(true) else result.error("replay", err, null) }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(messenger, "kzplay/system").setMethodCallHandler { call, result ->
            when (call.method) {
                "caBundle" -> Thread {
                    try {
                        val path = CaBundle.export(applicationContext)
                        runOnUiThread { result.success(path) }
                    } catch (e: Exception) {
                        runOnUiThread { result.error("ca", e.message, null) }
                    }
                }.start()
                "localNetwork" -> requestLocalNetwork(result)
                "deviceId" -> result.success(
                    android.provider.Settings.Secure.getString(contentResolver, android.provider.Settings.Secure.ANDROID_ID)
                )
                "toggleSwapFace" -> {
                    swapFace = !swapFace
                    lastPadDescriptor?.let {
                        getSharedPreferences("gamepad", MODE_PRIVATE).edit().putBoolean("swap:$it", swapFace).apply()
                    }
                    result.success(swapFace)
                }
                "setLocale" -> {
                    KzLocale.tag = call.argument<String>("tag")
                    result.success(null)
                }
                "rotation" -> result.success(
                    if (Build.VERSION.SDK_INT >= 30) display?.rotation ?: 0
                    else @Suppress("DEPRECATION") windowManager.defaultDisplay.rotation
                )
                "setLastConsole" -> {
                    KzWidget.saveLast(applicationContext, call.argument<String>("kind")!!, call.argument<String>("id")!!,
                        call.argument<String>("name") ?: "")
                    result.success(null)
                }
                "takeLaunchAction" -> {
                    val a = pendingLaunchAction
                    pendingLaunchAction = null
                    val last = KzWidget.last(applicationContext)
                    result.success(if (a == null || last == null) null else last + ("action" to a))
                }
                "takeSharedText" -> {
                    result.success(ShareReceiverActivity.pendingText)
                    ShareReceiverActivity.pendingText = null
                }
                "openUrl" -> {
                    try {
                        startActivity(Intent(Intent.ACTION_VIEW, android.net.Uri.parse(call.argument<String>("url"))))
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("open", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
        EventChannel(messenger, "kzplay/gamepad").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { padSink = events }
            override fun onCancel(arguments: Any?) { padSink = null }
        })
    }

    // ------------------------------------------------------------------ LAN permission

    private var pendingLocalNet: MethodChannel.Result? = null

    /** Permissions needed to talk to consoles on the same Wi-Fi (broadcast discovery, LAN stream). */
    private fun localNetPermissions(): Array<String> {
        val list = mutableListOf<String>()
        if (android.os.Build.VERSION.SDK_INT >= 33) list += "android.permission.NEARBY_WIFI_DEVICES"
        // Android 17 local network protection (not in compileSdk 36 yet -> plain string)
        if (android.os.Build.VERSION.SDK_INT >= 37) list += "android.permission.ACCESS_LOCAL_NETWORK"
        return list.toTypedArray()
    }

    private fun requestLocalNetwork(result: MethodChannel.Result) {
        val missing = localNetPermissions().filter {
            checkSelfPermission(it) != android.content.pm.PackageManager.PERMISSION_GRANTED
        }
        if (missing.isEmpty()) { result.success(true); return }
        pendingLocalNet?.success(false)
        pendingLocalNet = result
        requestPermissions(missing.toTypedArray(), 4711)
    }

    // ------------------------------------------------------------------ gallery (Android 9 and older need a permission)

    private var pendingStorage: Pair<MethodChannel.Result, () -> Unit>? = null

    private fun withLegacyStorage(result: MethodChannel.Result, action: () -> Unit) {
        val perm = android.Manifest.permission.WRITE_EXTERNAL_STORAGE
        if (Build.VERSION.SDK_INT >= 29 || checkSelfPermission(perm) == android.content.pm.PackageManager.PERMISSION_GRANTED) {
            action(); return
        }
        pendingStorage?.first?.error("storage", "superseded", null)
        pendingStorage = result to action
        requestPermissions(arrayOf(perm), 4712)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 4712) {
            val p = pendingStorage ?: return
            pendingStorage = null
            if (grantResults.firstOrNull() == android.content.pm.PackageManager.PERMISSION_GRANTED) p.second()
            else p.first.error("storage", "denied", null)
            return
        }
        if (requestCode != 4711) return
        val granted = localNetPermissions().all {
            checkSelfPermission(it) == android.content.pm.PackageManager.PERMISSION_GRANTED
        }
        pendingLocalNet?.success(granted)
        pendingLocalNet = null
    }

    override fun onDestroy() {
        video?.release()
        super.onDestroy()
    }

    private fun setStreaming(on: Boolean) {
        val controller = WindowCompat.getInsetsController(window, window.decorView)
        if (on) {
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            controller.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            controller.hide(WindowInsetsCompat.Type.systemBars())
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            controller.show(WindowInsetsCompat.Type.systemBars())
        }
    }

    // ------------------------------------------------------------------ physical gamepad

    private fun isGamepad(source: Int) =
        (source and InputDevice.SOURCE_GAMEPAD) == InputDevice.SOURCE_GAMEPAD ||
            (source and InputDevice.SOURCE_JOYSTICK) == InputDevice.SOURCE_JOYSTICK

    /**
     * Controllers in Nintendo (Switch Pro) mode report by Nintendo label: an Xbox-labelled
     * pad like GameSir X5s then arrives with A<->B and X<->Y swapped by position.
     * Default to swapping for Nintendo-mode devices; the user can flip it per device.
     */
    private fun trackDevice(event: android.view.InputEvent) {
        val dev = event.device ?: return
        val desc = dev.descriptor
        if (desc == lastPadDescriptor) return
        lastPadDescriptor = desc
        val prefs = getSharedPreferences("gamepad", MODE_PRIVATE)
        swapFace = if (prefs.contains("swap:$desc")) prefs.getBoolean("swap:$desc", false)
        else dev.vendorId == 0x057e || dev.name.contains("Nintendo", ignoreCase = true)
    }

    private fun remap(keyCode: Int): Int = if (!swapFace) keyCode else when (keyCode) {
        KeyEvent.KEYCODE_BUTTON_A -> KeyEvent.KEYCODE_BUTTON_B
        KeyEvent.KEYCODE_BUTTON_B -> KeyEvent.KEYCODE_BUTTON_A
        KeyEvent.KEYCODE_BUTTON_X -> KeyEvent.KEYCODE_BUTTON_Y
        KeyEvent.KEYCODE_BUTTON_Y -> KeyEvent.KEYCODE_BUTTON_X
        else -> keyCode
    }

    private fun buttonBit(keyCode: Int): Int = when (keyCode) {
        KeyEvent.KEYCODE_BUTTON_A -> 1 shl 0        // cross
        KeyEvent.KEYCODE_BUTTON_B -> 1 shl 1        // circle
        KeyEvent.KEYCODE_BUTTON_X -> 1 shl 2        // square
        KeyEvent.KEYCODE_BUTTON_Y -> 1 shl 3        // triangle
        KeyEvent.KEYCODE_DPAD_LEFT -> 1 shl 4
        KeyEvent.KEYCODE_DPAD_RIGHT -> 1 shl 5
        KeyEvent.KEYCODE_DPAD_UP -> 1 shl 6
        KeyEvent.KEYCODE_DPAD_DOWN -> 1 shl 7
        KeyEvent.KEYCODE_BUTTON_L1 -> 1 shl 8
        KeyEvent.KEYCODE_BUTTON_R1 -> 1 shl 9
        KeyEvent.KEYCODE_BUTTON_THUMBL -> 1 shl 10
        KeyEvent.KEYCODE_BUTTON_THUMBR -> 1 shl 11
        KeyEvent.KEYCODE_BUTTON_START -> 1 shl 12    // options
        KeyEvent.KEYCODE_BUTTON_SELECT -> 1 shl 13   // share/create
        KeyEvent.KEYCODE_BUTTON_MODE -> 1 shl 15     // PS
        KeyEvent.KEYCODE_BUTTON_C -> 1 shl 14        // Switch capture -> touchpad click
        else -> 0
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (padSink != null && isGamepad(event.source)) {
            trackDevice(event)
            val down = event.action == KeyEvent.ACTION_DOWN
            val key = remap(event.keyCode)
            when (key) {
                KeyEvent.KEYCODE_BUTTON_L2 -> { padL2Digital = if (down) 255 else 0; emitPad("${KeyEvent.keyCodeToString(event.keyCode)} ${if (down) "DOWN" else "UP"}", event.device?.name); return true }
                KeyEvent.KEYCODE_BUTTON_R2 -> { padR2Digital = if (down) 255 else 0; emitPad("${KeyEvent.keyCodeToString(event.keyCode)} ${if (down) "DOWN" else "UP"}", event.device?.name); return true }
            }
            val raw = "${KeyEvent.keyCodeToString(event.keyCode)} ${if (down) "DOWN" else "UP"}"
            android.util.Log.i("KZPad", "${event.device?.name}: $raw")
            val bit = buttonBit(key)
            if (bit != 0) {
                padButtons = if (down) padButtons or bit else padButtons and bit.inv()
                emitPad(raw, event.device?.name)
                return true
            }
            if (event.repeatCount == 0) emitPad(raw, event.device?.name) // unknown key: still show it in the tester
        }
        return super.dispatchKeyEvent(event)
    }

    override fun dispatchGenericMotionEvent(event: MotionEvent): Boolean {
        if (padSink != null && isGamepad(event.source) && event.action == MotionEvent.ACTION_MOVE) {
            trackDevice(event)
            padLx = event.getAxisValue(MotionEvent.AXIS_X)
            padLy = event.getAxisValue(MotionEvent.AXIS_Y)
            padRx = event.getAxisValue(MotionEvent.AXIS_Z)
            padRy = event.getAxisValue(MotionEvent.AXIS_RZ)
            val lt = maxOf(event.getAxisValue(MotionEvent.AXIS_LTRIGGER), event.getAxisValue(MotionEvent.AXIS_BRAKE))
            val rt = maxOf(event.getAxisValue(MotionEvent.AXIS_RTRIGGER), event.getAxisValue(MotionEvent.AXIS_GAS))
            padL2 = (lt.coerceIn(0f, 1f) * 255).toInt()
            padR2 = (rt.coerceIn(0f, 1f) * 255).toInt()
            val hx = event.getAxisValue(MotionEvent.AXIS_HAT_X)
            val hy = event.getAxisValue(MotionEvent.AXIS_HAT_Y)
            var hat = 0
            if (hx < -0.5f) hat = hat or (1 shl 4)
            if (hx > 0.5f) hat = hat or (1 shl 5)
            if (hy < -0.5f) hat = hat or (1 shl 6)
            if (hy > 0.5f) hat = hat or (1 shl 7)
            hatButtons = hat
            emitPad(null, event.device?.name)
            return true
        }
        return super.dispatchGenericMotionEvent(event)
    }

    private fun axis(v: Float): Int = (v.coerceIn(-1f, 1f) * 32767).toInt()

    private fun emitPad(raw: String? = null, device: String? = null) {
        padSink?.success(
            mapOf(
                "raw" to raw,
                "device" to device,
                "swap" to swapFace,
                "buttons" to (padButtons or hatButtons),
                "l2" to maxOf(padL2, padL2Digital),
                "r2" to maxOf(padR2, padR2Digital),
                "lx" to axis(padLx),
                "ly" to axis(padLy),
                "rx" to axis(padRx),
                "ry" to axis(padRy),
            )
        )
    }
}
