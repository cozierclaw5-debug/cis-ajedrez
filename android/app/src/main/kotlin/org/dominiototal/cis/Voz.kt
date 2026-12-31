package org.dominiototal.cis

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.speech.tts.Voice
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import org.json.JSONArray
import org.json.JSONObject
import org.vosk.LibVosk
import org.vosk.LogLevel
import org.vosk.Model
import org.vosk.Recognizer
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import java.util.concurrent.Executors
import java.util.zip.ZipInputStream
import kotlin.concurrent.thread

/** Archivos del modelo de voz. No depende de Android. */
object ModeloVoz {
    const val DIRECCION = "https://huggingface.co/rhasspy/vosk-models/resolve/main/es/vosk-model-small-es-0.42.zip"
    const val SUMA = "09b239888f633ef2f0b4e09736e3d9936acfd810bc65d53fad45261762c6511f"
    const val TAMANO = 39_817_833L
    private const val TOPE = 200_000_000L

    /** Copia [de] en [a] y devuelve su SHA-256. Se corta si llega más de lo previsto o si [seguir] dice que no. */
    fun guardar(de: InputStream, a: File, tope: Long, seguir: () -> Boolean, avance: (Long) -> Unit): String {
        val suma = MessageDigest.getInstance("SHA-256")
        a.outputStream().use { salida ->
            val b = ByteArray(1 shl 16)
            var total = 0L
            while (true) {
                if (!seguir()) throw IOException("Descarga cancelada.")
                val n = de.read(b)
                if (n < 0) break
                total += n
                if (total > tope) throw IOException("El archivo recibido no es el esperado.")
                suma.update(b, 0, n)
                salida.write(b, 0, n)
                avance(total)
            }
        }
        return suma.digest().joinToString("") { "%02x".format(it) }
    }

    /** Descomprime en [destino], sin la carpeta de primer nivel. Rechaza las rutas que se salgan de ella. */
    fun descomprimir(zip: InputStream, destino: File) {
        val raiz = destino.canonicalPath + File.separator
        var total = 0L
        ZipInputStream(zip).use { z ->
            while (true) {
                val e = z.nextEntry ?: break
                val f = File(destino, e.name.substringAfter('/', e.name))
                if (e.name.startsWith("/") || ".." in e.name.split('/') || !(f.canonicalPath + File.separator).startsWith(raiz)) throw IOException("El archivo contiene una ruta no permitida.")
                if (e.isDirectory) {
                    f.mkdirs()
                    continue
                }
                f.parentFile?.mkdirs()
                f.outputStream().use { salida ->
                    val b = ByteArray(1 shl 16)
                    while (true) {
                        val n = z.read(b)
                        if (n < 0) break
                        total += n
                        if (total > TOPE) throw IOException("El archivo descomprimido es demasiado grande.")
                        salida.write(b, 0, n)
                    }
                }
            }
        }
    }
}

/** Solo valen las voces españolas ya instaladas que no usan la red. */
fun vozEspanola(t: TextToSpeech): Voice? {
    val voces = try {
        t.voices.orEmpty()
    } catch (e: RuntimeException) {
        emptySet<Voice>() // Algunos motores fallan al enumerarlas.
    }
    return voces
        .filter { it.locale.language == "es" && !it.isNetworkConnectionRequired && TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED !in it.features.orEmpty() }
        .maxByOrNull { (if (it.locale.country == java.util.Locale.getDefault().country) 1000 else 0) + it.quality }
}

/**
 * Oído (Vosk) y habla (la voz del sistema) de Nieve. Ambos funcionan sin Internet.
 * El audio se analiza en memoria: no se guarda ni se envía. Solo se conecta para descargar el modelo.
 */
class Voz : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler, EventChannel.StreamHandler, PluginRegistry.RequestPermissionsResultListener {
    private lateinit var contexto: Context
    private lateinit var canal: MethodChannel
    private lateinit var canalEventos: EventChannel
    private val principal = Handler(Looper.getMainLooper())

    /** El modelo y los reconocedores solo se tocan desde este hilo. */
    private val trabajo = Executors.newSingleThreadExecutor()
    private var eventos: EventChannel.EventSink? = null
    private var actividad: ActivityPluginBinding? = null
    private var permiso: MethodChannel.Result? = null
    private var modelo: Model? = null

    /** Escucha en marcha. Cambiarla termina la anterior. */
    @Volatile private var turno = 0
    @Volatile private var descargando = false
    private var habla: TextToSpeech? = null
    private var hayHabla = false

    private val carpeta get() = File(contexto.noBackupFilesDir, "voz-es")

    override fun onAttachedToEngine(b: FlutterPlugin.FlutterPluginBinding) {
        contexto = b.applicationContext
        canal = MethodChannel(b.binaryMessenger, "cis/voz").also { it.setMethodCallHandler(this) }
        canalEventos = EventChannel(b.binaryMessenger, "cis/voz/eventos").also { it.setStreamHandler(this) }
    }

    override fun onDetachedFromEngine(b: FlutterPlugin.FlutterPluginBinding) {
        turno = 0
        descargando = false
        canal.setMethodCallHandler(null)
        canalEventos.setStreamHandler(null)
        eventos = null
        habla?.shutdown()
        habla = null
        trabajo.execute { cerrarModelo() }
        trabajo.shutdown()
    }

    override fun onListen(argumentos: Any?, salida: EventChannel.EventSink) {
        eventos = salida
    }

    override fun onCancel(argumentos: Any?) {
        eventos = null
    }

    private fun avisar(vararg datos: Pair<String, Any?>) {
        val m = mapOf(*datos)
        principal.post { eventos?.success(m) }
    }

    override fun onMethodCall(c: MethodCall, r: MethodChannel.Result) {
        when (c.method) {
            "preparar" -> preparar(r)
            "descargar" -> descargar(r)
            "cancelarDescarga" -> {
                descargando = false
                r.success(null)
            }
            "borrarModelo" -> {
                turno = 0
                trabajo.execute {
                    cerrarModelo()
                    carpeta.deleteRecursively()
                    principal.post { r.success(null) }
                }
            }
            "permiso" -> pedirPermiso(r)
            "escuchar" -> escuchar(c, r)
            "detener" -> {
                turno = 0
                r.success(null)
            }
            "decir" -> decir(c, r)
            "callar" -> {
                habla?.stop()
                r.success(null)
            }
            else -> r.notImplemented()
        }
    }

    // Modelo

    private fun cerrarModelo() {
        modelo?.close()
        modelo = null
    }

    private fun descargar(r: MethodChannel.Result) {
        if (descargando) return r.error("ocupado", "Ya se está descargando.", null)
        descargando = true
        thread(name = "descarga-voz") {
            val zip = File(contexto.cacheDir, "voz-es.zip")
            val nueva = File(contexto.noBackupFilesDir, "voz-es.nueva")
            var fallo: String? = null
            try {
                val con = URL(ModeloVoz.DIRECCION).openConnection() as HttpURLConnection
                con.connectTimeout = 20_000
                con.readTimeout = 30_000
                val suma = try {
                    if (con.responseCode != 200) throw IOException("El servidor respondió ${con.responseCode}.")
                    var ultimo = -1L
                    con.inputStream.use { de ->
                        ModeloVoz.guardar(de, zip, ModeloVoz.TAMANO, { descargando }) { n ->
                            val pct = n * 100 / ModeloVoz.TAMANO
                            if (pct != ultimo) avisar("tipo" to "descarga", "avance" to pct / 100.0)
                            ultimo = pct
                        }
                    }
                } finally {
                    con.disconnect()
                }
                if (suma != ModeloVoz.SUMA) throw IOException("El archivo descargado está dañado o no es el esperado. No se ha instalado.")
                nueva.deleteRecursively()
                zip.inputStream().use { ModeloVoz.descomprimir(it, nueva) }
                if (!descargando) throw IOException("Descarga cancelada.")
                carpeta.deleteRecursively()
                if (!nueva.renameTo(carpeta)) throw IOException("No se pudo guardar el modelo de voz.")
            } catch (e: IOException) {
                // Los mensajes propios están en español; los de la red se resumen.
                fallo = if (e.javaClass == IOException::class.java && e.message != null) e.message else "No se pudo descargar. Compruebe su conexión y vuelva a intentarlo."
            } finally {
                zip.delete()
                nueva.deleteRecursively()
            }
            val cancelada = !descargando
            descargando = false
            principal.post {
                if (fallo == null) r.success(true) else if (cancelada) r.success(false) else r.error("descarga", fallo, null)
            }
        }
    }

    // Permiso del micrófono

    private fun hayPermiso() = contexto.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED

    private fun pedirPermiso(r: MethodChannel.Result) {
        val a = actividad?.activity
        if (hayPermiso()) return r.success(true)
        if (a == null || permiso != null) return r.success(false)
        permiso = r
        a.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), PETICION)
    }

    override fun onRequestPermissionsResult(codigo: Int, permisos: Array<out String>, resultado: IntArray): Boolean {
        if (codigo != PETICION) return false
        permiso?.success(resultado.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        permiso = null
        return true
    }

    // Oído

    private fun escuchar(c: MethodCall, r: MethodChannel.Result) {
        if (!hayPermiso()) return r.error("permiso", "Falta el permiso del micrófono.", null)
        if (!carpeta.isDirectory) return r.error("modelo", "Falta descargar el modelo de voz.", null)
        val yo = c.argument<Int>("turno")!!
        val frases = c.argument<List<String>>("frases")
        val libre = c.argument<Boolean>("libre")!!
        val pausada = c.argument<Boolean>("pausada")!!
        habla?.stop()
        turno = yo
        r.success(null)
        trabajo.execute {
            if (turno != yo) return@execute
            val fallo = try {
                oir(yo, frases, libre, pausada)
                null
            } catch (e: Throwable) {
                // Incluye los fallos al cargar la biblioteca: la app sigue por escrito.
                "No se pudo escuchar. (${e.message ?: e.javaClass.simpleName})"
            }
            avisar("tipo" to "detenido", "turno" to yo, "error" to fallo)
        }
    }

    private fun oir(yo: Int, frases: List<String>?, libre: Boolean, pausada: Boolean) {
        LibVosk.setLogLevel(LogLevel.WARNINGS)
        val m = modelo ?: Model(carpeta.path).also { modelo = it }
        val conFrases = if (frases == null) null else Recognizer(m, HZ, JSONArray(frases + "[unk]").toString())
        val abierto = if (libre || conFrases == null) Recognizer(m, HZ) else null
        val todos = listOfNotNull(abierto, conFrases)
        var microfono: AudioRecord? = null
        try {
            for (x in todos) {
                x.setWords(true)
                if (pausada) x.setEndpointerMode(2)
            }
            val minimo = AudioRecord.getMinBufferSize(HZ.toInt(), AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
            @Suppress("MissingPermission") // Se comprueba en [escuchar].
            val mic = AudioRecord(MediaRecorder.AudioSource.VOICE_RECOGNITION, HZ.toInt(), AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, maxOf(minimo, HZ.toInt()))
            microfono = mic
            if (mic.state != AudioRecord.STATE_INITIALIZED) throw IOException("el micrófono está ocupado")
            mic.startRecording()
            val b = ShortArray(HZ.toInt() / 10)
            var parcial = ""
            while (turno == yo) {
                val n = mic.read(b, 0, b.size)
                if (n < 0) throw IOException("el micrófono dejó de funcionar")
                // Se evalúan los dos: el operador «o» no debe saltarse el segundo.
                val fin = todos.map { it.acceptWaveForm(b, n) }.any { it }
                if (turno != yo) break
                if (fin) {
                    val (texto, _) = leer(abierto?.finalResult)
                    val (frase, confianza) = leer(conFrases?.finalResult)
                    todos.forEach { it.reset() }
                    parcial = ""
                    if (texto.isNotEmpty() || frase.isNotEmpty()) avisar("tipo" to "oido", "turno" to yo, "libre" to texto, "gramatica" to frase, "confianza" to confianza, "fin" to true)
                } else {
                    val p = JSONObject((abierto ?: conFrases)!!.partialResult).optString("partial")
                    if (p != parcial) avisar("tipo" to "oido", "turno" to yo, "libre" to if (abierto != null) p else "", "gramatica" to if (abierto != null) "" else p, "confianza" to 0.0, "fin" to false)
                    parcial = p
                }
            }
        } finally {
            microfono?.run {
                if (recordingState == AudioRecord.RECORDSTATE_RECORDING) stop()
                release()
            }
            todos.forEach { it.close() }
        }
    }

    /** Texto y confianza de la palabra menos segura. */
    private fun leer(resultado: String?): Pair<String, Double> {
        val d = JSONObject(resultado ?: return "" to 0.0)
        val palabras = d.optJSONArray("result") ?: return d.optString("text") to 0.0
        return d.optString("text") to (0 until palabras.length()).minOf { palabras.getJSONObject(it).optDouble("conf", 0.0) }
    }

    // Habla

    private fun preparar(r: MethodChannel.Result) {
        fun contestar() = r.success(mapOf("modelo" to carpeta.isDirectory, "habla" to hayHabla))
        // Se busca otra vez si faltaba: la persona puede haber instalado una voz.
        if (habla != null && hayHabla) return contestar()
        habla?.shutdown()
        var nueva: TextToSpeech? = null
        nueva = TextToSpeech(contexto) { estado ->
            principal.post {
                hayHabla = estado == TextToSpeech.SUCCESS && elegirVoz(nueva!!)
                contestar()
            }
        }
        habla = nueva
    }

    private fun elegirVoz(t: TextToSpeech): Boolean {
        val v = vozEspanola(t) ?: return false
        if (t.setVoice(v) != TextToSpeech.SUCCESS) return false
        t.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(id: String) {}
            override fun onDone(id: String) = terminar(id, true)
            @Deprecated("Lo exige la clase")
            override fun onError(id: String) = terminar(id, false)
            override fun onError(id: String, codigo: Int) = terminar(id, false)
            override fun onStop(id: String, empezada: Boolean) = terminar(id, false)
            private fun terminar(id: String, bien: Boolean) {
                // Solo el último trozo lleva el número de la frase, salvo que falle uno.
                val (frase, ultimo) = id.split(':')
                if (ultimo == "1" || !bien) avisar("tipo" to "dicho", "frase" to frase.toInt(), "bien" to bien)
            }
        })
        return true
    }

    private fun decir(c: MethodCall, r: MethodChannel.Result) {
        val t = habla
        if (t == null || !hayHabla) return r.error("habla", "No hay una voz española instalada.", null)
        turno = 0
        t.setSpeechRate(c.argument<Double>("velocidad")!!.toFloat())
        t.setPitch(c.argument<Double>("tono")!!.toFloat())
        val frase = c.argument<Int>("frase")!!
        val trozos = c.argument<String>("texto")!!.split('\n').flatMap { it.chunked(TextToSpeech.getMaxSpeechInputLength() - 1) }.filter { it.isNotBlank() }
        val bien = trozos.withIndex().all { (i, x) ->
            t.speak(x, if (i == 0) TextToSpeech.QUEUE_FLUSH else TextToSpeech.QUEUE_ADD, Bundle(), "$frase:${if (i == trozos.lastIndex) 1 else 0}") == TextToSpeech.SUCCESS
        }
        if (bien) r.success(null) else r.error("habla", "La voz del sistema no respondió.", null)
    }

    // Pantalla: al dejar de verse la app, se deja de escuchar y de hablar.

    private val ciclo = object : android.app.Application.ActivityLifecycleCallbacks {
        override fun onActivityPaused(a: Activity) {
            if (a !== actividad?.activity) return
            turno = 0
            habla?.stop()
        }
        override fun onActivityCreated(a: Activity, b: Bundle?) {}
        override fun onActivityStarted(a: Activity) {}
        override fun onActivityResumed(a: Activity) {}
        override fun onActivityStopped(a: Activity) {}
        override fun onActivitySaveInstanceState(a: Activity, b: Bundle) {}
        override fun onActivityDestroyed(a: Activity) {}
    }

    override fun onAttachedToActivity(b: ActivityPluginBinding) {
        actividad = b
        b.addRequestPermissionsResultListener(this)
        b.activity.application.registerActivityLifecycleCallbacks(ciclo)
    }

    override fun onDetachedFromActivity() {
        turno = 0
        actividad?.activity?.application?.unregisterActivityLifecycleCallbacks(ciclo)
        actividad?.removeRequestPermissionsResultListener(this)
        actividad = null
        permiso?.success(false)
        permiso = null
    }

    override fun onReattachedToActivityForConfigChanges(b: ActivityPluginBinding) = onAttachedToActivity(b)
    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    private companion object {
        const val HZ = 16000f
        const val PETICION = 7301
    }
}
