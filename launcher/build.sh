#!/usr/bin/env bash
# Сборка лончера tv-home под Android 7.1 (SDK 25) и установка на ТВ — версия для Linux/macOS.
# Windows: launcher/build.ps1
#
#   ./launcher/build.sh            собрать и установить
#   ./launcher/build.sh --build    только собрать
#
# Нужны JAVA_HOME (JDK 17) и ANDROID_HOME с build-tools/34.0.0 и platforms/android-30.
set -euo pipefail
cd "$(dirname "$0")"

JAVA_HOME="${JAVA_HOME:?задайте JAVA_HOME, например /usr/lib/jvm/java-17-openjdk}"
ANDROID_HOME="${ANDROID_HOME:?задайте ANDROID_HOME, где лежат build-tools/34.0.0 и platforms/android-30}"
export PATH="$JAVA_HOME/bin:$PATH"

BT="$ANDROID_HOME/build-tools/34.0.0"
JAR="$ANDROID_HOME/platforms/android-30/android.jar"
[ -x "$BT/aapt2" ] || { echo "нет $BT/aapt2 — проверьте ANDROID_HOME" >&2; exit 1; }
[ -f "$JAR" ]      || { echo "нет $JAR — установите platforms;android-30" >&2; exit 1; }

B=build
rm -rf "$B" && mkdir -p "$B/gen" "$B/classes" "$B/dex"

# 1. Ресурсы
"$BT/aapt2" compile --dir res -o "$B/res.zip"
"$BT/aapt2" link -o "$B/base.apk" -I "$JAR" --manifest AndroidManifest.xml \
  --java "$B/gen" -A assets --min-sdk-version 25 --target-sdk-version 25 "$B/res.zip"

# 2. Код. -encoding UTF-8 обязателен: в исходнике кириллица.
javac -nowarn -encoding UTF-8 -source 8 -target 8 -classpath "$JAR" -d "$B/classes" \
  $(find src "$B/gen" -name '*.java')

# 3. dex
"$BT/d8" --min-api 25 --lib "$JAR" --output "$B/dex" $(find "$B/classes" -name '*.class')

# 4. упаковка dex в APK
cp "$B/base.apk" "$B/unsigned.apk"
(cd "$B/dex" && zip -q -u ../unsigned.apk classes.dex)

# 5. Windows-aapt2 пишет пути ресурсов с обратными слэшами; на всякий случай прогоняем фикс
python3 fix_assets.py "$B/unsigned.apk" "$B/fixed.apk" 2>/dev/null || cp "$B/unsigned.apk" "$B/fixed.apk"

# 6. выравнивание и подпись
"$BT/zipalign" -f 4 "$B/fixed.apk" "$B/aligned.apk"
[ -f debug.keystore ] || keytool -genkeypair -keystore debug.keystore -storepass android \
  -keypass android -alias tvhome -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=tvhome" >/dev/null 2>&1
"$BT/apksigner" sign --ks debug.keystore --ks-pass pass:android --out "$B/tvhome.apk" "$B/aligned.apk"
echo "собрано $B/tvhome.apk ($(wc -c < "$B/tvhome.apk") байт)"

[ "${1:-}" = "--build" ] && exit 0

# 7. Установка и проверка, что Home действительно переключился
PY=../tools/venv/bin/python
[ -x "$PY" ] || PY=../tools/venv/Scripts/python.exe
[ -x "$PY" ] || { echo "нет venv: python3 -m venv tools/venv && tools/venv/bin/pip install -r tools/requirements.txt" >&2; exit 1; }
: "${TV_HOST:?задайте TV_HOST=<ip телевизора>}"

"$PY" -I ../tools/tv.py --push "$B/tvhome.apk" /data/local/tmp/tvhome.apk
"$PY" -I ../tools/tv.py 'pm install -r /data/local/tmp/tvhome.apk'
"$PY" -I ../tools/tv.py 'rm -f /data/local/tmp/tvhome.apk'
"$PY" -I ../tools/tv.py 'cmd package set-home-activity --user 0 com.mihir.tvhome/.MainActivity'
"$PY" -I ../tools/tv.py 'input keyevent KEYCODE_HOME'
sleep 4

FOCUS=$("$PY" -I ../tools/tv.py 'dumpsys window | grep mCurrentFocus' || true)
if printf '%s' "$FOCUS" | grep -q 'com.mihir.tvhome'; then
  echo "OK: Home теперь com.mihir.tvhome"
else
  echo "ВНИМАНИЕ: Home не переключился. Сейчас на экране:" >&2
  printf '%s\n' "$FOCUS" >&2
  echo "Стоковый лончер не тронут. Вернуть Home: cmd package set-home-activity --user 0 com.kivi.launcher_v2/.ui.home.HomeActivity" >&2
  exit 1
fi
