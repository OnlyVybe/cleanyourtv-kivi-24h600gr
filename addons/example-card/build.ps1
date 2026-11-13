# Build one add-on module and (optionally) install it. ASCII only for host-encoding safety.
#   powershell -File addons\example-card\build.ps1            build only
#   $env:TV_HOST='<ip>'; powershell -File addons\example-card\build.ps1 -Install
param([switch]$Install)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$repo = Split-Path -Parent (Split-Path -Parent $here)

if (-not $env:JAVA_HOME)    { throw 'Set JAVA_HOME (JDK 17)' }
if (-not $env:ANDROID_HOME) { throw 'Set ANDROID_HOME (build-tools\34.0.0, platforms\android-30)' }
$JDK = $env:JAVA_HOME
$BT  = Join-Path $env:ANDROID_HOME 'build-tools\34.0.0'
$JAR = Join-Path $env:ANDROID_HOME 'platforms\android-30\android.jar'
$env:PATH = "$JDK\bin;$BT;" + $env:PATH

Set-Location $here
Remove-Item build -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path build\gen, build\classes, build\dex | Out-Null

& "$BT\aapt2.exe" compile --dir res -o build\res.zip
if ($LASTEXITCODE -ne 0) { throw 'aapt2 compile failed' }
& "$BT\aapt2.exe" link -o build\base.apk -I $JAR --manifest AndroidManifest.xml --java build\gen --min-sdk-version 25 --target-sdk-version 25 build\res.zip
if ($LASTEXITCODE -ne 0) { throw 'aapt2 link failed' }

$srcs = @(Get-ChildItem -Recurse -Path src, build\gen -Filter *.java | ForEach-Object { $_.FullName })
& "$JDK\bin\javac.exe" -nowarn -encoding UTF-8 --release 8 -classpath $JAR -d build\classes $srcs
if ($LASTEXITCODE -ne 0) { throw 'javac failed' }

$classes = @(Get-ChildItem -Recurse -Path build\classes -Filter *.class | ForEach-Object { $_.FullName })
& "$BT\d8.bat" --min-api 25 --lib $JAR --output build\dex $classes
if ($LASTEXITCODE -ne 0) { throw 'd8 failed' }

Copy-Item build\base.apk build\unsigned.apk -Force
& "$JDK\bin\jar.exe" uf build\unsigned.apk -C build\dex classes.dex
& "$BT\zipalign.exe" -f 4 build\unsigned.apk build\aligned.apk
if ($LASTEXITCODE -ne 0) { throw 'zipalign failed' }

if (-not (Test-Path debug.keystore)) {
    $ErrorActionPreference = 'Continue'
    & "$JDK\bin\keytool.exe" -genkeypair -keystore debug.keystore -storepass android -keypass android -alias card -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=card" 2>&1 | Out-Null
    $ErrorActionPreference = 'Stop'
}
& "$BT\apksigner.bat" sign --ks debug.keystore --ks-pass pass:android --out build\card.apk build\aligned.apk
if ($LASTEXITCODE -ne 0) { throw 'apksigner failed' }
Write-Output ("Built build\card.apk ({0} bytes)" -f (Get-Item build\card.apk).Length)

if (-not $Install) { return }
if (-not $env:TV_HOST) { throw 'Set $env:TV_HOST before -Install' }
$py = Join-Path $repo 'tools\venv\Scripts\python.exe'
if (-not (Test-Path $py)) { throw 'No venv: python -m venv tools\venv; pip install -r tools\requirements.txt' }
& $py -I (Join-Path $repo 'tools\tv.py') --push build\card.apk /data/local/tmp/card.apk
& $py -I (Join-Path $repo 'tools\tv.py') 'pm install -r /data/local/tmp/card.apk'
& $py -I (Join-Path $repo 'tools\tv.py') 'rm -f /data/local/tmp/card.apk'
Write-Output 'Installed. It shows up in the launcher grid.'