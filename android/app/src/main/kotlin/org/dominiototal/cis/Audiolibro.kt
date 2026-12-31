package org.dominiototal.cis

import android.Manifest
import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.graphics.drawable.Icon
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import java.io.File

/**
 * Lee el libro en voz alta con la pantalla apagada. Usa la voz del sistema, sin Internet.
 * Dart deja las frases en un archivo; aquí solo se leen, se cuenta el tiempo y se avisa de por cuál va.
 */
class Audiolibro : Service() {
    companion object {
        const val CANAL = "audiolibro"
        const val PAUSAR = "pausar"
        const val SEGUIR = "seguir"
        const val PARAR = "parar"

        /** El servicio en marcha, si lo hay, y a quién avisar. Solo desde el hilo principal. */
        var activo: Audiolibro? = null
        var avisar: ((Map<String, Any?>) -> Unit)? = null
    }

    private val principal = Handler(Looper.getMainLooper())
    private var habla: TextToSpeech? = null
    private var lista = false
    private var frases = JSONArray()
    private var indice = 0
    private var sonando = false

    /** Cambia con cada pausa o parada: los avisos de lecturas anteriores se descartan. */
    private var vuelta = 0

    /** Milisegundos que faltan para parar y desde cuándo corren. Nulo: hasta que lo paren. */
    private var resta: Long? = null
    private var desde = 0L
    private var velocidad = 1f
    private var tono = 1f
    private var despedida = ""
    private var textoPausar = ""
    private var textoSeguir = ""
    private var textoParar = ""
    private lateinit var sesion: MediaSession
    private lateinit var despierto: PowerManager.WakeLock
    private lateinit var foco: AudioFocusRequest
    private val audio get() = getSystemService(AudioManager::class.java)

    private val cascos = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) = pausar()
    }

    override fun onBind(i: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        activo = this
        getSystemService(NotificationManager::class.java).createNotificationChannel(NotificationChannel(CANAL, "Audiolibro", NotificationManager.IMPORTANCE_LOW))
        despierto = getSystemService(PowerManager::class.java).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "cis:audiolibro").apply { setReferenceCounted(false) }
        val atributos = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build()
        // Con una llamada u otro audio se pausa; no vuelve sola.
        foco = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN).setAudioAttributes(atributos).setWillPauseWhenDucked(true)
            .setOnAudioFocusChangeListener({ if (it < 0) pausar() }, principal).build()
        sesion = MediaSession(this, "cis-audiolibro").apply {
            setCallback(object : MediaSession.Callback() {
                override fun onPlay() = seguir()
                override fun onPause() = pausar()
                override fun onStop() = parar()
            }, principal)
            isActive = true
        }
        // Al quitar los audífonos no debe sonar por el altavoz.
        registerReceiver(cascos, IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY))
    }

    override fun onStartCommand(i: Intent?, banderas: Int, id: Int): Int {
        when (i?.action) {
            PAUSAR -> pausar()
            SEGUIR -> seguir()
            PARAR -> parar()
            else -> if (i == null) stopSelf() else empezar(i)
        }
        return START_NOT_STICKY
    }

    private fun empezar(i: Intent) {
        callar()
        indice = 0
        resta = i.getLongExtra("tiempo", 0).takeIf { it > 0 }
        velocidad = i.getFloatExtra("velocidad", 1f)
        tono = i.getFloatExtra("tono", 1f)
        despedida = i.getStringExtra("despedida").orEmpty()
        textoPausar = i.getStringExtra("textoPausar").orEmpty()
        textoSeguir = i.getStringExtra("textoSeguir").orEmpty()
        textoParar = i.getStringExtra("textoParar").orEmpty()
        frases = try {
            JSONArray(File(i.getStringExtra("ruta")!!).readText())
        } catch (e: Exception) {
            JSONArray()
        }
        mostrar()
        if (frases.length() == 0) return parar()
        if (lista) return seguir()
        habla?.shutdown()
        var nueva: TextToSpeech? = null
        nueva = TextToSpeech(this) { estado ->
            principal.post {
                if (activo !== this || habla !== nueva) return@post
                val voz = nueva?.let(::vozEspanola)
                if (estado != TextToSpeech.SUCCESS || voz == null || nueva!!.setVoice(voz) != TextToSpeech.SUCCESS) {
                    parar(fallo = "sin voz")
                } else {
                    lista = true
                    nueva!!.setOnUtteranceProgressListener(escucha)
                    seguir()
                }
            }
        }
        habla = nueva
    }

    private val escucha = object : UtteranceProgressListener() {
        override fun onStart(id: String) = en(id) { n ->
            indice = n
            avisar()
            // La siguiente ya queda en la cola: así no hay silencios de más.
            if (!acabado()) poner(n + 1)
        }
        override fun onDone(id: String) = en(id) { n -> if (n + 1 >= frases.length()) parar() else if (acabado()) despedir() }
        @Deprecated("Lo exige la clase")
        override fun onError(id: String) = en(id) { parar(fallo = "voz") }
        override fun onError(id: String, codigo: Int) = en(id) { parar(fallo = "voz") }
        private fun en(id: String, f: (Int) -> Unit) {
            principal.post {
                val (v, n) = id.split(':')
                if (v.toInt() != vuelta || !sonando) return@post
                if (n == "fin") parar() else f(n.toInt())
            }
        }
    }

    private fun gastado() = if (sonando) SystemClock.elapsedRealtime() - desde else 0
    private fun quedan() = resta?.let { maxOf(0, it - gastado()) }
    private fun acabado() = quedan() == 0L

    private fun poner(n: Int, cola: Int = TextToSpeech.QUEUE_ADD) {
        if (n >= frases.length()) return
        if (habla?.speak(frases.getString(n), cola, Bundle(), "$vuelta:$n") != TextToSpeech.SUCCESS) parar(fallo = "voz")
    }

    private fun despedir() {
        habla?.speak(despedida, TextToSpeech.QUEUE_FLUSH, Bundle(), "$vuelta:fin")
    }

    private fun callar() {
        resta = quedan()
        sonando = false
        vuelta++
        habla?.stop()
    }

    fun pausar() {
        if (!sonando) return
        callar()
        audio.abandonAudioFocusRequest(foco)
        if (despierto.isHeld) despierto.release()
        mostrar()
        avisar()
    }

    fun seguir() {
        if (sonando || !lista || frases.length() == 0) return
        if (audio.requestAudioFocus(foco) != AudioManager.AUDIOFOCUS_REQUEST_GRANTED) return avisar()
        // El tope evita gastar la batería si algo se queda a medias.
        despierto.acquire((resta ?: TOPE) + 600_000)
        sonando = true
        vuelta++
        desde = SystemClock.elapsedRealtime()
        habla!!.setSpeechRate(velocidad)
        habla!!.setPitch(tono)
        poner(indice, TextToSpeech.QUEUE_FLUSH)
        mostrar()
        avisar()
    }

    fun parar(fallo: String? = null) {
        callar()
        avisar?.invoke(mapOf("indice" to indice, "estado" to "parado", "fallo" to fallo))
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    fun estado() = mapOf("indice" to indice, "estado" to if (sonando) "suena" else "pausa", "quedan" to quedan())
    private fun avisar() {
        avisar?.invoke(estado())
    }

    private fun mostrar() {
        fun orden(que: String) = PendingIntent.getService(this, que.hashCode(), Intent(this, Audiolibro::class.java).setAction(que), PendingIntent.FLAG_IMMUTABLE)
        fun boton(icono: Int, texto: String, que: String) = Notification.Action.Builder(Icon.createWithResource(this, icono), texto, orden(que)).build()
        val n = Notification.Builder(this, CANAL)
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setContentTitle("Nieve")
            .setContentText("Audiolibro")
            .setOngoing(sonando)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setContentIntent(PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE))
            .addAction(if (sonando) boton(android.R.drawable.ic_media_pause, textoPausar, PAUSAR) else boton(android.R.drawable.ic_media_play, textoSeguir, SEGUIR))
            .addAction(boton(android.R.drawable.ic_menu_close_clear_cancel, textoParar, PARAR))
            .setStyle(Notification.MediaStyle().setMediaSession(sesion.sessionToken).setShowActionsInCompactView(0, 1))
            .build()
        sesion.setPlaybackState(
            PlaybackState.Builder().setActions(PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or PlaybackState.ACTION_PLAY_PAUSE or PlaybackState.ACTION_STOP)
                .setState(if (sonando) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED, PlaybackState.PLAYBACK_POSITION_UNKNOWN, 1f).build(),
        )
        if (Build.VERSION.SDK_INT >= 29) startForeground(AVISO, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK) else startForeground(AVISO, n)
    }

    /** Si la persona cierra la app desde la lista de recientes, también se calla. */
    override fun onTaskRemoved(i: Intent?) = parar()

    override fun onDestroy() {
        sonando = false
        vuelta++
        habla?.shutdown()
        habla = null
        audio.abandonAudioFocusRequest(foco)
        unregisterReceiver(cascos)
        sesion.release()
        if (despierto.isHeld) despierto.release()
        if (activo === this) activo = null
        super.onDestroy()
    }
}

private const val AVISO = 7301
private const val TOPE = 12 * 3_600_000L

/** Une la app con el servicio. */
class PuertaAudiolibro : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {
    private lateinit var contexto: Context
    private lateinit var canal: MethodChannel
    private var actividad: Activity? = null

    override fun onAttachedToEngine(b: FlutterPlugin.FlutterPluginBinding) {
        contexto = b.applicationContext
        canal = MethodChannel(b.binaryMessenger, "cis/audiolibro").also { it.setMethodCallHandler(this) }
        Audiolibro.avisar = { canal.invokeMethod("cambio", it) }
    }

    override fun onDetachedFromEngine(b: FlutterPlugin.FlutterPluginBinding) {
        canal.setMethodCallHandler(null)
        Audiolibro.avisar = null
    }

    override fun onMethodCall(c: MethodCall, r: MethodChannel.Result) {
        when (c.method) {
            "empezar" -> {
                // Sin este permiso también suena; solo no se ven los botones fuera de la app.
                val a = actividad
                if (Build.VERSION.SDK_INT >= 33 && a != null && a.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                    a.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), AVISO)
                }
                val i = Intent(contexto, Audiolibro::class.java)
                    .putExtra("ruta", c.argument<String>("ruta"))
                    .putExtra("tiempo", c.argument<Number>("tiempo")?.toLong() ?: 0L)
                    .putExtra("velocidad", c.argument<Double>("velocidad")!!.toFloat())
                    .putExtra("tono", c.argument<Double>("tono")!!.toFloat())
                for (k in listOf("despedida", "textoPausar", "textoSeguir", "textoParar")) i.putExtra(k, c.argument<String>(k))
                try {
                    contexto.startForegroundService(i)
                    r.success(null)
                } catch (e: IllegalStateException) {
                    r.error("audiolibro", "El teléfono no dejó empezar el audiolibro.", null)
                }
            }
            "pausar" -> r.success(Audiolibro.activo?.pausar().let { null })
            "seguir" -> r.success(Audiolibro.activo?.seguir().let { null })
            "parar" -> r.success(Audiolibro.activo?.parar().let { null })
            "estado" -> r.success(Audiolibro.activo?.estado())
            else -> r.notImplemented()
        }
    }

    override fun onAttachedToActivity(b: ActivityPluginBinding) {
        actividad = b.activity
    }
    override fun onReattachedToActivityForConfigChanges(b: ActivityPluginBinding) = onAttachedToActivity(b)
    override fun onDetachedFromActivity() {
        actividad = null
    }
    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()
}
