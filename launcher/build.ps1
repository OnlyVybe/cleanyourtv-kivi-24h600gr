# Сборка лончера tv-home под Android 7.1 (SDK 25) и установка на ТВ — версия для Windows.
# Linux/macOS: launcher/build.sh
#
#   powershell -File launcher\build.ps1            собрать и установить
#   powershell -File launcher\build.ps1 -Build     только собрать
#
# Нужны JAVA_HOME (JDK 17) и ANDROID_HOME с build-tools\34.0.0 и platforms\android-30.
# Пример:
#   $env:JAVA_HOME='C:\jdk-17'; $env:ANDROID_HOME='C:\Android\Sdk'; $env:TV_HOST='<ip>'
#   powershell -File launcher\build.ps1
#
# Файл сохранён в UTF-8 с BOM: Windows PowerShell 5.1 без BOM читает его как ANSI и падает
# на кириллице в сообщениях. Не пересохраняйте без BOM.
param(
    [switch]$Build,
    [string]$TvHost = $env:TV_HOST
)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$repo = Split-Path -Parent $here

if (-not $env:JAVA_HOME)    { throw 'Set JAVA_HOME (JDK 17), e.g. C:\jdk-17' }
if (-not $env:ANDROID_HOME) { throw 'Set ANDROID_HOME (must contain build-tools\34.0.0 and platforms\android-30)' }
$JDK = $env:JAVA_HOME
$BT  = Join-Path $env:ANDROID_HOME 'build-tools\34.0.0'
$JAR = Join-Path $env:ANDROID_HOME 'platforms\android-30\android.jar'
if (-not (Test-Path (Join-Path $BT 'aapt2.exe'))) { throw "No $BT\aapt2.exe - check ANDROID_HOME" }
if (-not (Test-Path $JAR)) { throw "No $JAR - install platforms;android-30" }
$env:PATH = "$JDK\bin;$BT;" + $env:PATH

Set-Location $here
Remove-Item build -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path build\gen, build\classes, build\dex | Out-Null

# 1. Ресурсы
& "$BT\aapt2.exe" compile --dir res -o build\res.zip
if ($LASTEXITCODE -ne 0) { throw 'aapt2 compile failed' }
& "$BT\aapt2.exe" link -o build\base.apk -I $JAR --manifest AndroidManifest.xml --java build\gen -A assets --min-sdk-version 25 --target-sdk-version 25 build\res.zip
if ($LASTEXITCODE -ne 0) { throw 'aapt2 link failed' }

# 2. Код. -encoding UTF-8 обязателен: в исходнике кириллица.
$srcs = @(Get-ChildItem -Recurse -Path src, build\gen -Filter *.java | ForEach-Object { $_.FullName })
& "$JDK\bin\javac.exe" -nowarn -encoding UTF-8 --release 8 -classpath $JAR -d build\classes $srcs
if ($LASTEXITCODE -ne 0) { throw 'javac failed' }

# 3. dex
$classes = @(Get-ChildItem -Recurse -Path build\classes -Filter *.class | ForEach-Object { $_.FullName })
& "$BT\d8.bat" --min-api 25 --lib $JAR --output build\dex $classes
if ($LASTEXITCODE -ne 0) { throw 'd8 failed' }

# 4. dex внутрь APK
Copy-Item build\base.apk build\unsigned.apk -Force
& "$JDK\bin\jar.exe" uf build\unsigned.apk -C build\dex classes.dex

# 5. Windows-aapt2 пишет пути ресурсов с обратными слэшами (assets\wallpapers\01.jpg), Android ищет
#    прямые (assets/wallpapers/01.jpg) - без этого шага фон остаётся градиентом вместо фотографии.
$py = Join-Path $repo 'tools\venv\Scripts\python.exe'
if (-not (Test-Path $py)) { $py = 'python' }
& $py (Join-Path $here 'fix_assets.py') build\unsigned.apk build\fixed.apk
if ($LASTEXITCODE -ne 0) { Copy-Item build\unsigned.apk build\fixed.apk -Force }

# 6. Выравнивание и подпись
& "$BT\zipalign.exe" -f 4 build\fixed.apk build\aligned.apk
if ($LASTEXITCODE -ne 0) { throw 'zipalign failed' }
if (-not (Test-Path debug.keystore)) {
    # keytool пишет ход генерации в stderr, а при ErrorActionPreference='Stop' PowerShell считает это
    # ошибкой. Ослабляем режим на время вызова и проверяем результат по файлу.
    $ErrorActionPreference = 'Continue'
    & "$JDK\bin\keytool.exe" -genkeypair -keystore debug.keystore -storepass android -keypass android -alias tvhome -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=tvhome" 2>&1 | Out-Null
    $ErrorActionPreference = 'Stop'
    if (-not (Test-Path debug.keystore)) { throw 'keytool failed to create debug.keystore' }
}
& "$BT\apksigner.bat" sign --ks debug.keystore --ks-pass pass:android --out build\tvhome.apk build\aligned.apk
if ($LASTEXITCODE -ne 0) { throw 'apksigner failed' }
Write-Output ("Built build\tvhome.apk ({0} bytes)" -f (Get-Item build\tvhome.apk).Length)

if ($Build) { return }

# 7. Установка и проверка, что Home действительно переключился
if (-not $TvHost) { throw 'Pass -TvHost <ip> or set $env:TV_HOST' }
$tvPy = Join-Path $repo 'tools\tv.py'
if (-not (Test-Path $py)) { throw 'No venv: python -m venv tools\venv; tools\venv\Scripts\pip install -r tools\requirements.txt' }
$env:TV_HOST = $TvHost

& $py -I $tvPy --push build\tvhome.apk /data/local/tmp/tvhome.apk
& $py -I $tvPy 'pm install -r /data/local/tmp/tvhome.apk'
& $py -I $tvPy 'rm -f /data/local/tmp/tvhome.apk'
& $py -I $tvPy 'cmd package set-home-activity --user 0 com.mihir.tvhome/.MainActivity'
& $py -I $tvPy 'input keyevent KEYCODE_HOME'
Start-Sleep -Seconds 4

$focus = (& $py -I $tvPy 'dumpsys window | grep mCurrentFocus' 2>$null) -join "`n"
if ($focus -match 'com\.mihir\.tvhome') {
    Write-Output 'OK: Home is now com.mihir.tvhome'
} else {
    Write-Warning ("Home did not switch. On screen now:" + [Environment]::NewLine + $focus)
    Write-Warning 'The stock launcher is untouched. Restore Home with: cmd package set-home-activity --user 0 com.kivi.launcher_v2/.ui.home.HomeActivity'
    exit 1
}
