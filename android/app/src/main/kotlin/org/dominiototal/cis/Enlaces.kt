package org.dominiototal.cis

import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/** Entrega a la app las direcciones «cis://» de los códigos impresos. La app decide qué hace con ellas. */
class Enlaces : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler, PluginRegistry.NewIntentListener {
    private lateinit var canal: MethodChannel
    private var actividad: ActivityPluginBinding? = null
    private var pendiente: String? = null

    /** Verdadero desde que la app pregunta por primera vez: antes, el enlace espera. */
    private var atiende = false

    override fun onAttachedToEngine(b: FlutterPlugin.FlutterPluginBinding) {
        canal = MethodChannel(b.binaryMessenger, "cis/enlaces").also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(b: FlutterPlugin.FlutterPluginBinding) = canal.setMethodCallHandler(null)

    override fun onMethodCall(c: MethodCall, r: MethodChannel.Result) {
        if (c.method != "pendiente") return r.notImplemented()
        atiende = true
        r.success(pendiente)
        pendiente = null
    }

    private fun recibir(i: Intent?): Boolean {
        val u = i?.takeIf { it.action == Intent.ACTION_VIEW && it.scheme == "cis" }?.dataString ?: return false
        // Se gasta una vez: al girar la pantalla no se abre de nuevo.
        i.data = null
        if (atiende) canal.invokeMethod("abrir", u) else pendiente = u
        return true
    }

    override fun onNewIntent(i: Intent) = recibir(i)
    override fun onAttachedToActivity(b: ActivityPluginBinding) {
        actividad = b
        b.addOnNewIntentListener(this)
        recibir(b.activity.intent)
    }
    override fun onReattachedToActivityForConfigChanges(b: ActivityPluginBinding) = onAttachedToActivity(b)
    override fun onDetachedFromActivity() {
        actividad?.removeOnNewIntentListener(this)
        actividad = null
    }
    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()
}
