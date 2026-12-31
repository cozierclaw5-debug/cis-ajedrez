package org.dominiototal.cis

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        Sonido(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        Video(flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "cis/pantalla").setMethodCallHandler { llamada, respuesta ->
            val encendida = android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
            if (llamada.arguments == true) window.addFlags(encendida) else window.clearFlags(encendida)
            respuesta.success(null)
        }
        // Android solo permite ejecutar programas que se instalan en esta carpeta.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "cis/motor").setMethodCallHandler { llamada, respuesta ->
            if (llamada.method == "ruta") {
                respuesta.success(applicationInfo.nativeLibraryDir + "/libstockfish.so")
            } else {
                respuesta.notImplemented()
            }
        }
        flutterEngine.plugins.add(Voz())
        flutterEngine.plugins.add(PuertaAudiolibro())
        flutterEngine.plugins.add(Enlaces())
    }
}
