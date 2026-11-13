# РЈСЃС‚Р°РЅРѕРІРєР° РіРѕС‚РѕРІРѕРіРѕ APK

Р•СЃР»Рё РЅРµ С…РѕС‡РµС‚СЃСЏ СЃРѕР±РёСЂР°С‚СЊ Р»РѕРЅС‡РµСЂ СЃР°РјРѕРјСѓ вЂ” РІРѕР·СЊРјРёС‚Рµ СЃРѕР±СЂР°РЅРЅС‹Р№ APK РёР· СЂР°Р·РґРµР»Р° **Releases** СЌС‚РѕРіРѕ
СЂРµРїРѕР·РёС‚РѕСЂРёСЏ Рё РїРѕСЃС‚Р°РІСЊС‚Рµ С‡РµСЂРµР· ADB.

## Р¤Р°Р№Р»

```
tvhome-kivi-24h600gr.apk     4 670 749 Р±Р°Р№С‚
SHA-256                      c415aa23fd33de0c271fa23ffdf33aa72441494aae10e5416cdf5c9160009750
package                      com.mihir.tvhome
versionName / versionCode    1.0 / 1
minSdk / targetSdk           25 / 25
```

РџСЂРѕРІРµСЂСЊС‚Рµ РєРѕРЅС‚СЂРѕР»СЊРЅСѓСЋ СЃСѓРјРјСѓ РїРµСЂРµРґ СѓСЃС‚Р°РЅРѕРІРєРѕР№:

```powershell
Get-FileHash .\tvhome-kivi-24h600gr.apk -Algorithm SHA256     # Windows
sha256sum tvhome-kivi-24h600gr.apk                           # Linux/macOS
```

## РЈСЃС‚Р°РЅРѕРІРєР°

```bash
export TV_HOST=<tv ip>          # Windows: $env:TV_HOST='<tv ip>'

python -m venv tools/venv
tools/venv/bin/pip install -r tools/requirements.txt

tools/venv/bin/python tools/tv.py --push tvhome-kivi-24h600gr.apk /data/local/tmp/tvhome.apk
tools/venv/bin/python tools/tv.py 'pm install -r /data/local/tmp/tvhome.apk'
tools/venv/bin/python tools/tv.py 'rm -f /data/local/tmp/tvhome.apk'
tools/venv/bin/python tools/tv.py 'cmd package set-home-activity --user 0 com.mihir.tvhome/.MainActivity'
tools/venv/bin/python tools/tv.py 'input keyevent KEYCODE_HOME'
tools/venv/bin/python tools/tv.py 'dumpsys window | grep mCurrentFocus'
```

РџРѕСЃР»РµРґРЅСЏСЏ РєРѕРјР°РЅРґР° РґРѕР»Р¶РЅР° РїРѕРєР°Р·Р°С‚СЊ `com.mihir.tvhome/...MainActivity`. Р•СЃР»Рё РїРѕРєР°Р·С‹РІР°РµС‚ СЃС‚РѕРєРѕРІС‹Р№
Р»РѕРЅС‡РµСЂ вЂ” РїРµСЂРµР·Р°РіСЂСѓР·РёС‚Рµ РўР’ Рё РїСЂРѕРІРµСЂСЊС‚Рµ СЃРЅРѕРІР°.

## Р§С‚Рѕ РЅСѓР¶РЅРѕ: РґРµР±Р»РѕР°С‚ С‚РѕР¶Рµ

APK вЂ” СЌС‚Рѕ С‚РѕР»СЊРєРѕ РґРѕРјР°С€РЅРёР№ СЌРєСЂР°РЅ. Р§С‚РѕР±С‹ РўР’ РїРµСЂРµСЃС‚Р°Р» С‚РѕСЂРјРѕР·РёС‚СЊ, РїСЂРёРјРµРЅРёС‚Рµ СЃРїРёСЃРѕРє:
[`examples/kivi-24h600gr/debloat.txt`](../examples/kivi-24h600gr/debloat.txt) С‡РµСЂРµР· `tools/disable.ps1`
(Windows) РёР»Рё `tools/disable.sh` (Linux/macOS). РџРѕРґСЂРѕР±РЅРѕСЃС‚Рё вЂ” РІ [README](../README.md).

## РћС‚РєР°С‚

```bash
# РІРµСЂРЅСѓС‚СЊ СЃС‚РѕРєРѕРІС‹Р№ РґРѕРјР°С€РЅРёР№ СЌРєСЂР°РЅ Рё СѓР±СЂР°С‚СЊ Р»РѕРЅС‡РµСЂ
tools/venv/bin/python tools/tv.py 'cmd package set-home-activity --user 0 com.kivi.launcher_v2/.ui.home.HomeActivity'
tools/venv/bin/python tools/tv.py 'pm uninstall com.mihir.tvhome'
```

РЎС‚РѕРєРѕРІС‹Р№ Р»РѕРЅС‡РµСЂ СЌС‚РёРј СЂРµРїРѕР·РёС‚РѕСЂРёРµРј РЅРёРєРѕРіРґР° РЅРµ РѕС‚РєР»СЋС‡Р°РµС‚СЃСЏ, РїРѕСЌС‚РѕРјСѓ РІРѕР·РІСЂР°С‚ РІСЃРµРіРґР° РІРѕР·РјРѕР¶РµРЅ.

## Р’Р°Р¶РЅРѕ РїСЂРѕ РїРѕРґРїРёСЃСЊ

APK РїРѕРґРїРёСЃР°РЅ РѕС‚Р»Р°РґРѕС‡РЅС‹Рј РєР»СЋС‡РѕРј (`CN=tvhome`), РєРѕС‚РѕСЂРѕРіРѕ РЅРµС‚ РІ СЂРµРїРѕР·РёС‚РѕСЂРёРё. Р•СЃР»Рё РІС‹ СЃРѕР±РµСЂС‘С‚Рµ Р»РѕРЅС‡РµСЂ
СЃР°РјРё (`launcher/build.ps1`), РїРѕРґРїРёСЃСЊ Р±СѓРґРµС‚ РґСЂСѓРіРѕР№ вЂ” Android РѕС‚РєР°Р¶РµС‚СЃСЏ РѕР±РЅРѕРІР»СЏС‚СЊ С‡СѓР¶РѕР№ APK РїРѕРІРµСЂС…
РјРѕРµРіРѕ. РўРѕРіРґР° СЃРЅР°С‡Р°Р»Р° СѓРґР°Р»РёС‚Рµ СѓСЃС‚Р°РЅРѕРІР»РµРЅРЅС‹Р№:

```bash
tools/venv/bin/python tools/tv.py 'pm uninstall com.mihir.tvhome'
```

Р”Р»СЏ СѓСЃС‚Р°РЅРѕРІРєРё СЃРѕР±СЃС‚РІРµРЅРЅРѕР№ СЃР±РѕСЂРєРё РѕС‚Р»Р°РґРѕС‡РЅР°СЏ РїРѕРґРїРёСЃСЊ вЂ” РЅРѕСЂРјР°Р»СЊРЅС‹Р№ РІС‹Р±РѕСЂ: Р»РѕРЅС‡РµСЂ РЅРµ РїСѓР±Р»РёРєСѓРµС‚СЃСЏ
РІ РјР°РіР°Р·РёРЅР°С… Рё РЅРµ С‚СЂРµР±СѓРµС‚ РґРѕРІРµСЂРµРЅРЅРѕР№ РїРѕРґРїРёСЃРё.
