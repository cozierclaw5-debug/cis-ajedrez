package org.dominiototal.cis

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Sonidos cortos del tablero. Se cargan desde los recursos de Flutter la primera vez que hacen falta. */
class Sonido(private val contexto: Context, mensajero: BinaryMessenger) {
    private val salida = SoundPool.Builder()
        .setMaxStreams(4)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        ).build()
    private val muestras = HashMap<String, Int>()
    private val listas = HashSet<Int>()

    /** Lo que se pidió antes de terminar de cargar, y cuándo. */
    private val enEspera = HashMap<Int, Long>()

    init {
        // SoundPool avisa en este mismo hilo, el principal.
        salida.setOnLoadCompleteListener { _, muestra, estado ->
            if (estado == 0) listas.add(muestra)
            val pedida = enEspera.remove(muestra)
            // Un sonido que llega tarde confunde más que ayuda.
            if (estado == 0 && pedida != null && System.currentTimeMillis() - pedida < 300) sonar(muestra)
        }
        MethodChannel(mensajero, "cis/sonido").setMethodCallHandler { llamada, respuesta ->
            when (llamada.method) {
                "preparar" -> {
                    llamada.arguments<List<String>>()?.forEach { cargar(it) }
                    respuesta.success(null)
                }
                "tocar" -> {
                    llamada.arguments<String>()?.let { cargar(it) }?.let {
                        if (it in listas) sonar(it) else enEspera[it] = System.currentTimeMillis()
                    }
                    respuesta.success(null)
                }
                else -> respuesta.notImplemented()
            }
        }
    }

    private fun sonar(muestra: Int) {
        salida.play(muestra, 1f, 1f, 1, 0, 1f)
    }

    /** Nulo si el archivo no se puede leer: la app sigue en silencio. */
    private fun cargar(recurso: String): Int? = muestras[recurso] ?: try {
        val ruta = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(recurso)
        contexto.assets.openFd(ruta).use { salida.load(it, 1) }.also { muestras[recurso] = it }
    } catch (_: java.io.IOException) {
        null
    }
}
