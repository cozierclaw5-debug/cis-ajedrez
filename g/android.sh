set -x; mkdir -p cap; f() { timeout 20 adb exec-out screencap -p > cap/$1.png; }; t() { timeout 10 adb shell input tap $1 $2; sleep 4; }
timeout 30 adb shell getprop ro.product.cpu.abilist
timeout 240 adb install -r *.apk || { f a0-sin-instalar; exit 1; }
adb logcat -c
timeout 20 adb shell settings put system show_touches 0
timeout 30 adb shell monkey -p org.dominiototal.cis.gratis -c android.intent.category.LAUNCHER 1; sleep 30; f a1-abierta
t 980 210; f a2-inicio
timeout 10 adb shell pidof org.dominiototal.cis.gratis; r=$?
timeout 20 adb logcat -d | grep -E "FATAL|AndroidRuntime|flutter|DEBUG" | tail -60 > cap/registro.txt
exit $r
