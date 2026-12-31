set -x; mkdir -p cap; f() { adb exec-out screencap -p > cap/$1.png; }
adb install -r *.apk || exit 1
adb logcat -c
adb shell monkey -p org.dominiototal.cis.gratis -c android.intent.category.LAUNCHER 1; sleep 25; f a1-abierta
adb shell pidof org.dominiototal.cis.gratis; r=$?
adb logcat -d | grep -E "FATAL|AndroidRuntime|flutter" | tail -40 > cap/registro.txt
exit $r
