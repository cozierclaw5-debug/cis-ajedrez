package org.dominiototal.cis

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.nio.ByteBuffer
import java.util.concurrent.Executors

/** Saca cuadros sueltos de un video que eligió la persona, fuera del hilo de la pantalla. */
class Video(mensajes: BinaryMessenger) {
    private val hilo = Executors.newSingleThreadExecutor()
    private val principal = Handler(Looper.getMainLooper())
    private var video: MediaMetadataRetriever? = null

    init {
        MethodChannel(mensajes, "cis/video").setMethodCallHandler { llamada, respuesta ->
            hilo.execute {
                try {
                    val r: Any? = when (llamada.method) {
                        "abrir" -> abrir(llamada.argument<String>("ruta")!!)
                        "cuadro" -> cuadro(llamada.argument<Number>("ms")!!.toLong())
                        "cerrar" -> cerrar()
                        else -> null
                    }
                    principal.post { respuesta.success(r) }
                } catch (e: Throwable) {
                    principal.post { respuesta.error("video", e.message ?: e.toString(), null) }
                }
            }
        }
    }

    private fun abrir(ruta: String): Long {
        cerrar()
        val v = MediaMetadataRetriever()
        v.setDataSource(ruta)
        video = v
        return v.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLong() ?: 0L
    }

    private fun cuadro(ms: Long): Map<String, Any>? {
        val v = video ?: return null
        val us = ms * 1000
        val original = (if (Build.VERSION.SDK_INT >= 27) {
            v.getScaledFrameAtTime(us, MediaMetadataRetriever.OPTION_CLOSEST, 1280, 1280)
        } else {
            v.getFrameAtTime(us, MediaMetadataRetriever.OPTION_CLOSEST)
        }) ?: return null
        val b = if (original.config == Bitmap.Config.ARGB_8888) original else original.copy(Bitmap.Config.ARGB_8888, false)
        val bytes = ByteBuffer.allocate(b.width * b.height * 4)
        b.copyPixelsToBuffer(bytes)
        return mapOf("ancho" to b.width, "alto" to b.height, "rgba" to bytes.array())
    }

    private fun cerrar(): Any? {
        video?.release()
        video = null
        return null
    }
}
