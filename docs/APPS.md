# Приложения: проверенные версии для Android 7.1

Вход в Google на этой прошивке не работает ([почему](KNOWN-LIMITS.md)), поэтому приложения
ставятся APK-файлами через ADB. Здесь — версии, которые реально проверены на KIVI 24H600GR.

**Правило выбора APK для этого ТВ:** архитектура `arm-v7a` (`armeabi-v7a`), `minSdk ≤ 25`,
Android TV-вариант, если он есть. Для Play-компонентов вариант кодируется цифрами в номере
сборки, например `080306`: `08` — Android TV, `03` — arm-v7a, `06` — 320 dpi.

---

## Что работает

| Приложение | Пакет | Версия | Заметки |
|---|---|---|---|
| **Kinopoisk** (Android TV) | `ru.kinopoisk.tv` | **2.192.3** (`versionCode 85298`) | Работает. Более новые (2.246.4, 2.274.1) падают на 7.1 |
| **Wink TV** | `ru.rt.video.app.tv` | 1.45.3.2 | Ставится и рисует интерфейс, но клиент не проходит текущий API Wink |
| **VK Видео** | `com.vk.vkvideo` | 1.51 | Ставится, падает на старте (нужен API 28) |
| **YouTube** | `com.google.android.youtube.tv` | заводская | Работает, обновляется через Play только с аккаунтом |
| **Okko** | `tv.okko.androidtv` | заводская | Работает |
| **VLC** | `org.videolan.vlc` | заводская | Работает |
| **TeamViewer QuickSupport** | `com.teamviewer.quicksupport.market` | заводская | Работает |
| **Медиабраузер** | `com.rtk.mediabrowser` | заводская | USB-накопители |
| **Miracast** | `com.rtk.android.miracast` | заводская | Трансляция экрана |
| **Google Play services** | `com.google.android.gms` | **26.44.63** (`080306`) | Последняя ветка с `minSdk 24`; снимает предупреждения «out of date» |
| **Google Play Store** | `com.android.vending` | **48.8.07** `[8]` | Последняя TV-сборка, работающая на 7.1. Версия `[0]` — телефонная, без `TvMainActivity` |

---

## Установка обычного APK

```bash
export TV_HOST=<tv ip>
tools/venv/bin/python tools/tv.py --push app.apk /data/local/tmp/app.apk
tools/venv/bin/python tools/tv.py 'pm install -r /data/local/tmp/app.apk'
```

`Success` в ответе — установлено. Если ответ `Failure [INSTALL_FAILED_OLDER_SDK]` — версия не
подходит, ищите старее. Если `INSTALL_FAILED_VERSION_DOWNGRADE` — сначала удалите текущую:
`pm uninstall <package>` (для системного приложения это откатывает обновление к заводской версии).

## Установка .apkm / .apks (split-APK)

На Android 7 нет `pm install-multiple`, поэтому — через сессию:

```bash
# 1. распакуйте бандл
python -c "import zipfile;zipfile.ZipFile('app.apkm').extractall('app/')"

# 2. перенесите все .apk из app/
tools/venv/bin/python tools/tv.py --push app/base.apk /data/local/tmp/base.apk
tools/venv/bin/python tools/tv.py --push app/split_config.armeabi_v7a.apk /data/local/tmp/split_abi.apk
tools/venv/bin/python tools/tv.py --push app/split_config.xhdpi.apk /data/local/tmp/split_dpi.apk
# при наличии языковых сплитов — тоже

# 3. создайте сессию (размер — с запасом) и залейте сплиты
tools/venv/bin/python tools/tv.py 'pm install-create -r -S 200000000'
#   -> Success: created install session [123456789]
tools/venv/bin/python tools/tv.py 'pm install-write 123456789 base /data/local/tmp/base.apk'
tools/venv/bin/python tools/tv.py 'pm install-write 123456789 abi /data/local/tmp/split_abi.apk'
tools/venv/bin/python tools/tv.py 'pm install-write 123456789 dpi /data/local/tmp/split_dpi.apk'
tools/venv/bin/python tools/tv.py 'pm install-commit 123456789'
```

## Обновление системных компонентов

`pm install -r` поверх системного пакета ставится как обычное обновление. Откат — `pm uninstall <package>`:
Android вернёт заводскую версию из `/system`.

Порядок для Play:

```bash
# Play services (ставится поверх, работает после перезагрузки)
tools/venv/bin/python tools/tv.py --push gms.apk /data/local/tmp/gms.apk
tools/venv/bin/python tools/tv.py 'pm install -r /data/local/tmp/gms.apk'
tools/venv/bin/python tools/tv.py --reboot

# Play Store: проверить, что сборка телевизионная
tools/venv/bin/python tools/tv.py 'cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LEANBACK_LAUNCHER com.android.vending'
# должно быть com.android.vending/com.google.android.finsky.tvmainactivity.TvMainActivity
```

Если ответил `No activity found` — сборка телефонная, откатывайте:
`pm uninstall com.android.vending`.

---

## Где брать APK

- **APKMirror** — самый полный архив версий, есть фильтры по архитектуре, `minSdk` и dpi. Требует
  браузера (Cloudflare не пускает автоматические загрузки).
- **APKPure** — отдаёт только последние версии пакета; для старых используйте `?versionCode=<код>`.
- **RuStore** (`rustore.ru`) — на карточке приложения указана минимальная версия Android; полезно
  как проверка перед скачиванием. TV-клиент RuStore требует Android 8, на 7.1 не ставится.
- **Официальные сайты** — например `mobile.rt.ru` для Wink (но там только актуальная сборка).

Проверяйте скачанное перед установкой:

```bash
tools/venv/bin/python -c "from pyaxmlparser import APK; a=APK('app.apk'); print(a.package, a.version_name, a.get_min_sdk_version())"
```

`pip install pyaxmlparser` нужен один раз.

Не ставьте модифицированные сборки («mod», «premium», «взломанные»): это риск для аккаунтов,
а на ТВ без recovery — и для самой системы.
