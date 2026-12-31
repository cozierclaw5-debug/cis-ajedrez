set -x; mkdir -p cap; f() { timeout 20 adb exec-out screencap -p > cap/$1.png; }; t() { timeout 10 adb shell input tap $1 $2; sleep 5; }
timeout 240 adb install -r prueba.apk || exit 1
adb logcat -c
timeout 30 adb shell monkey -p org.dominiototal.cis.gratis -c android.intent.category.LAUNCHER 1; sleep 30; f a1-abierta
t 991 138; f a2-inicio; t 506 1938; t 617 990; f a3-inicio; t 324 2160; f a4-libros; t 540 2160; f a5-entrenar; t 739 2160; f a6-analizar; t 324 2160; t 108 2160; t 1016 136; f a7-menu
timeout 10 adb shell pidof org.dominiototal.cis.gratis; r=$?
timeout 20 adb logcat -d | grep -E "FATAL|AndroidRuntime|flutter|DEBUG" | tail -60 > cap/registro.txt
exit $r
