# cleanyourtv for KIVI 24H600GR — деблоат Android TV 7.1.1 и Apple TV-style лончер

Готовый набор для **KIVI 24H600GR** (`KiviTv`, Realtek, Android 7.1.1, SDK 25, 1 ГБ RAM):
список отключённых пакетов, собранный и проверенный на реальном ТВ лончер в стиле Apple TV
с русским интерфейсом, инструменты с защитными проверками и документация со всеми найденными
подводными камнями этой прошивки.

Это ответвление двух проектов — **[mihirgupta0900/tv-home](https://github.com/mihirgupta0900/tv-home)**
(сам лончер) и **[Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv)** (процедура, инструменты,
правила безопасности). См. [CREDITS.md](CREDITS.md).

> **Главное, что нужно знать заранее:** на Android 7.1 лончер из cleanyourtv не устанавливается
> (`minSdk 26`), поэтому здесь лежит адаптированная сборка tv-home под `minSdk 25`. А вход в
> Google-аккаунт на этой прошивке **не работает** и починить его без перепрошивки нельзя:
> прошивка запрещает менять системный WebView. Подробности — в
> [docs/KNOWN-LIMITS.md](docs/KNOWN-LIMITS.md).

---

## Скриншоты

**До → после** (стоковый лончер KIVI → новый домашний экран):

![До и после](screenshots/before-after.png)

| Домашний экран | Входы | Все приложения |
|---|---|---|
| ![Дом](screenshots/01-home.png) | ![Входы](screenshots/02-inputs.png) | ![Сетка](screenshots/03-apps-grid.png) |

| Кабельное ТВ | Кинопоиск | Play Store |
|---|---|---|
| ![Кабельное ТВ](screenshots/05-cable-tv.png) | ![Кинопоиск](screenshots/04-kinopoisk.png) | ![Play Store](screenshots/06-play-store.png) |

---

## Что это даёт

| | До | После |
|---|---|---|
| Домашний экран | Стоковый KIVI-лончер с рекламными полками | Лончер в стиле Apple TV: часы, дата, фотообои, док, сетка приложений, «Входы» |
| Язык интерфейса лончера | Английский | Русский |
| Предзагруженный мусор | 20 активных пакетов | Отключены (`pm disable-user`, обратимо) |
| Свободное место | ~1.7 ГБ | ~2.2 ГБ |
| Отзывчивость | стандартные анимации | 0.5×, YouTube и лончер скомпилированы AOT |
| Google Play services | 12.2.21 (2018) | 26.44.63 (последняя ветка для API 25) |
| Google Play Store | 8.7.08 (заводская) | 48.8.07 `[8]` (последняя TV-сборка, работающая на 7.1) |

Кабельное ТВ, тюнер, HDMI/AV/VGA/YPP входы, пульт, клавиатура и Play Services **не тронуты**.

---

## Как это сделать — два пути

### Через ИИ-ассистента (проще всего)

Подойдёт любой: **Claude Code**, **Codex** (OpenAI), **Gemini CLI**, **Antigravity CLI** или
**DeepSeek Harness**. Компьютер должен быть в той же Wi-Fi, что и телевизор, с установленными
Python 3, JDK 17 и Android SDK (build-tools 34 + platform `android.jar`) — именно из этого
ассистент собирает лончер.

| Где | Что сделать |
|---|---|
| **1. На телевизоре** | «Настройки» → «О телевизоре» → нажмите **OK** на «Сборка» 7 раз → назад → «Для разработчиков» → включите **Отладку по USB**. Если есть «Отладка по сети/ADB» — включите и её. Не выключайте телевизор. |
| **2. На компьютере** | Клонируйте репозиторий и откройте эту папку в ассистенте: `git clone https://github.com/OnlyVybe/cleanyourtv-kivi-24h600gr`, затем вставьте промт ниже и подставьте модель телевизора. |
| **3. Следуйте** | На ТВ подтвердите «Разрешить отладку по USB», затем отвечайте на вопросы: какие приложения используете, что положить в док, оставить ли голосового помощника, Chromecast и обновления. |

Промт (намеренно короткий — ассистент доработает детали сам):

```text
My Android TV is slow and full of ads. Model: <MODEL>. Find it on my Wi-Fi, connect over ADB,
and debloat it: disable the manufacturer's ads, telemetry and junk (reversibly, never uninstall),
asking me first about apps and features I might use. Then build and install the Apple TV-style
home screen from this repo — a dock of my favourite apps and rotating nature wallpapers. Back up
before changing anything, check every step with screenshots from the TV, and give me a restore
script on the way out.

Heads-up from people who've done this: use the adb-shell Python package if macOS blocks adb; on
Google TV also disable com.google.android.tungsten.setupwraith or it hijacks the Home button; and
test the Home button from inside an app.
```

**Клонирование важно:** ассистент берёт `tools/` и `launcher/` из этого репозитория, а не пишет
свои. В них уже заложены резервная копия, Home guard, проверки драйверов входов и запись
восстановления — то, что не даёт окирпичить ТВ.

Лончер здесь собран под Android **7.1** (`minSdk 25`): он подойдёт и на 8.0+. Для Android 6.0
и ниже лончер не установится — ассистент ограничится деблоатом (см.
[docs/KNOWN-LIMITS.md](docs/KNOWN-LIMITS.md)).

---

### Вручную (пошагово)

### 1. Подготовка ТВ

1. Настройки → **Для разработчиков** → **Отладка по USB** (на этой прошивке она же открывает
   сетевой ADB на порту 5555).
2. Узнайте IP телевизора: Настройки → Сеть → ваша сеть.

Если пункта «Для разработчиков» нет: Настройки → О телевизоре → нажать **Сборка** 7 раз.

### 2. Компьютер

Нужен Python 3.9+ (Windows/Linux/macOS). Бинарник `adb` **не требуется**: подключение идёт через
Python-пакет `adb-shell`.

```bash
python -m venv tools/venv
tools/venv/bin/pip install -r tools/requirements.txt        # Linux/macOS
tools\venv\Scripts\pip install -r tools\requirements.txt    # Windows
```

### 3. Резервная копия — обязательно

```bash
export TV_HOST=<tv ip>
tools/venv/bin/python tools/tv.py 'pm list packages'        > backup/packages.txt
tools/venv/bin/python tools/tv.py 'pm list packages -d'     > backup/disabled.txt
tools/venv/bin/python tools/tv.py 'getprop'                 > backup/getprop.txt
tools/venv/bin/python tools/tv.py 'settings list global'    > backup/settings-global.txt
tools/venv/bin/python tools/tv.py 'settings list secure'    > backup/settings-secure.txt
tools/venv/bin/python tools/tv.py 'settings list system'    > backup/settings-system.txt
```

`backup/` уже в `.gitignore`: там серийные номера и идентификаторы.

### 4. Лончер

Самый быстрый путь — взять собранный APK из раздела **Releases** и поставить его:
[docs/INSTALL-APK.md](docs/INSTALL-APK.md) (там же SHA-256 и откат).

Если хотите собрать сами:

```bash
# Linux/macOS
./launcher/build.sh
# Windows
powershell -File launcher/build.ps1
```

Скрипт собирает APK через `aapt2` + `javac` + `d8` + `zipalign` + `apksigner` (Gradle не нужен),
затем ставит его на ТВ, делает домашним экраном и проверяет, что Home действительно переключился.

Нужны: **JDK 17**, **Android build-tools 34**, **platform android-30** (`android.jar`).
Пути задаются переменными `JAVA_HOME`, `ANDROID_HOME` — подробности в [docs/launcher.md](docs/launcher.md).

### 5. Деблоат

```bash
export TV_HOST=<tv ip>
tools/disable.ps1 examples/kivi-24h600gr/debloat.txt      # Windows
tools/disable.sh  examples/kivi-24h600gr/debloat.txt      # Linux/macOS
```

Скрипт сам проверяет, что список не отключает Home, драйверы входов и обработчики каналов, и
отказывается работать, если это так. Каждое изменение пишется в запись восстановления.

### 6. Перезагрузка и сверка

```bash
tools/venv/bin/python tools/tv.py 'sync'
sleep 15                      # Android пишет состояние пакетов на диск с задержкой
tools/venv/bin/python tools/tv.py --reboot
tools/venv/bin/python tools/tv.py 'pm list packages -d'    # сравните со своим списком
```

### 7. Закрыть отладку

```bash
tools/venv/bin/python tools/tv.py 'settings put global adb_enabled 0'
tools/venv/bin/python tools/adb-closed.py <tv ip>          # должно сказать «port is closed»
```

На этой прошивке `ro.adb.secure` не задан: пока отладка включена, **любое устройство в вашей сети
может получить shell без пароля**. Порт 5555 — plaintext.

---

## Установка приложений без Google-аккаунта

Вход в Play на 7.1 не работает (см. [docs/KNOWN-LIMITS.md](docs/KNOWN-LIMITS.md)), поэтому
приложения ставятся APK-файлами:

```bash
tools/venv/bin/python tools/tv.py --push app.apk /data/local/tmp/app.apk
tools/venv/bin/python tools/tv.py 'pm install -r /data/local/tmp/app.apk'
```

Для `.apkm`/`.apks` (split-APK) — через сессию установки:

```bash
tools/venv/bin/python tools/tv.py 'pm install-create -r -S 200000000'
tools/venv/bin/python tools/tv.py 'pm install-write <session> base /data/local/tmp/base.apk'
tools/venv/bin/python tools/tv.py 'pm install-write <session> split_config.armeabi_v7a /data/local/tmp/split.apk'
tools/venv/bin/python tools/tv.py 'pm install-commit <session>'
```

Проверенные версии для Android 7.1 — в [docs/APPS.md](docs/APPS.md).

---

## Что в репозитории

```
launcher/                     Лончер tv-home, адаптированный под SDK 25, с русским интерфейсом
  src/.../MainActivity.java   один файл: док, сетка, часы, обои, пилюли, меню входов
  res/values/config.xml       док, скрытые приложения, пакет для «Кабельного ТВ», число колонок
  assets/wallpapers/          12 фотообоев (CC BY-SA, см. WALLPAPER-CREDITS.md)
  build.ps1 / build.sh        сборка и установка без Gradle
  fix_assets.py               правит пути ресурсов, которые Windows-aapt2 пишет с обратными слэшами
tools/                        Инструменты cleanyourtv с защитными проверками
  tv.py                       ADB-клиент на adb-shell: probe, shell, скриншоты, push/pull, batch
  disable.ps1                 деблоат по списку с проверками Home, входов и обработчиков
  restore.ps1                 откат по записи состояния
  recovery.py                 запись и воспроизведение состояний пакетов
  adb-closed.py               проверка, что порт ADB закрыт
examples/kivi-24h600gr/       Проверенный список деблоата и карточка устройства
docs/                         Подробности: сборка, известные ограничения, приложения, отладка
themes/                       Готовые конфигурации лончера (док, колонки) + инструмент применения
addons/                       Каркас небольших приложений рядом с лончером
PROMPT.md                     Шаблон промта для ассистента на другой модели ТВ
CREDITS.md                    Кем вдохновлено; что взято и что изменено
CONTRIBUTING.md               Как добавить свою модель и свой список
SECURITY.md                   Куда сообщать об утечках данных и проблемах безопасности
```

### Темы и модули

- **[themes/](themes/)** — готовые варианты конфигурации лончера. Сейчас одна тема,
  [`dark-classic`](themes/dark-classic/): 5 приложений в доке, 5 колонок, стандартные фотообои.
  Применяется одной командой (тема копируется в `launcher/` и APK пересобирается):

  ```powershell
  powershell -File tools\apply-theme.ps1 -Theme dark-classic
  ```

- **[addons/](addons/)** — каркас для своих маленьких приложений рядом с лончером. Любое
  установленное приложение с `LEANBACK_LAUNCHER` и так видно в сетке, поэтому модуль нужен не для
  «попадания на экран», а чтобы держать служебные вещи отдельно от кода лончера. Шаблон —
  [`addons/example-card`](addons/example-card/), собирается и ставится так:

  ```powershell
  powershell -File addons\example-card\build.ps1
  ```

---

## Восстановление телевизора

Сохраните список, который применяли. Одна строка возвращает телевизор в исходное состояние:

```bash
TV_HOST=<tv ip> tools/restore.sh  examples/kivi-24h600gr/debloat.txt com.kivi.launcher_v2
# Windows:
$env:TV_HOST='<tv ip>'; tools\restore.ps1 -Stock com.kivi.launcher_v2 examples\kivi-24h600gr\debloat.txt
```

Второй аргумент — пакет стокового лончера, к нему вернётся Home. Для этой модели это
`com.kivi.launcher_v2`; если не укажете его, `restore.ps1` попробует разрешить Home сам.

| Что | Как |
|---|---|
| Сначала записывается | До первого изменения `tools/disable.ps1` пишет, как выглядел телевизор, в `~/.cleanyourtv/` (`recovery-<ip>-<id>.json`). |
| При восстановлении всё возвращается | Пакет, который вы отключили сами, остаётся отключённым, а Home возвращается к компоненту, которому принадлежал. |
| Лончер остаётся установленным | `restore` возвращает пакеты и Home, но не удаляет приложение. Чтобы лончер исчез: `pm uninstall com.mihir.tvhome` или «Настройки ТВ» → «Приложения». |
| Нет компьютера? | Если ТВ недоступен, пакеты можно включить на самом телевизоре: «Настройки» → «Приложения» → нужное приложение → «Включить». |

Если записи нет (например, список применяли вручную через `tools/tv.py`), `restore.ps1` включит
все пакеты из файла и предупредит об этом. Подробнее — [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

---

## Когда что-то идёт не так

Полный список — [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md), известные ограничения — в
[docs/KNOWN-LIMITS.md](docs/KNOWN-LIMITS.md). Главное:

- 🍎 **macOS пишет «Нет маршрута к хосту», хотя порт открыт.** Это «Локальная сеть» в
  конфиденциальности macOS: разрешение принадлежит приложению терминала, а не клиенту, поэтому
  и обычный `adb`, и `tools/tv.py` не видят подсеть. Разрешите доступ в «Системные настройки» →
  «Конфиденциальность и безопасность» → «Локальная сеть», затем закройте и снова откройте терминал.
- 🔁 **Не запускайте поиск каналов «ради интереса».** На этой модели автонастройка (Антенна или
  Кабель) перезаписывает список каналов тюнера, и прежний вернуть можно только повторным поиском
  в правильном источнике. Списки каналов не входят в бэкап пакетов.
- 🧱 **Не отключайте стоковый лончер `com.kivi.launcher_v2`.** В нём живут «Источники» и
  «Кабельное ТВ»; без него кабельное ТВ из интерфейса не открыть. Поэтому его и нет в списке
  деблоата — замена Home тут не требует его отключения.
- 🔌 **`ro.adb.secure` на этой прошивке не задан:** пока включена отладка, порт 5555 открыт любому
  в сети без пароля. Закрывайте её после работы и проверяйте:
  `tools/adb-closed.py <tv ip>` должен сказать «port is closed».
- ⚠️ **Застряли с Home?** Вернуть стоковый экран:
  `tools/tv.py 'cmd package set-home-activity --user 0 com.kivi.launcher_v2/.ui.home.HomeActivity'`
  (или включить пакет: `tools/tv.py 'pm enable --user 0 com.kivi.launcher_v2'`).

---

## Вопросы, которые задают люди

**Я не программирую и у меня нет ноутбука. Могу ли я всё равно это сделать?**
С готовым APK из [Releases](https://github.com/OnlyVybe/cleanyourtv-kivi-24h600gr/releases) —
да, но установка всё равно требует ADB-команды с компьютера. Без компьютера остаётся:
приложения с открытым исходным кодом, сделанные сообществом вокруг списков
[cleanyourtv](https://cleanyour.tv/app) — они работают с их списками, не с этим репозиторием,
и не поддерживаются нами. Для этого телевизора проще всего телефон с приложением **KIVI Remote**
(пульт) и вход через «Настройки» → «Приложения» для возврата пакетов.

**Это безопасно? Может ли вывести телевизор из строя?**
Ничего не прошивается, не рутируется и не удаляется: пакеты отключаются в профиле пользователя.
Риск — отключить то, на что опирается телевизор, поэтому список собран и проверен на этом же
железе, применяется батчами и с готовой записью восстановления. Даже без инструментов пакеты
включаются в «Настройки» → «Приложения». Если ТВ не загружается — сброс к заводским настройкам
через меню восстановления.

**Что насчёт обновлений прошивки?**
Апдейтеры (`com.adups.fota`, `com.redhotapp.kiviupdate`, `com.realsil.ota`) специально **не**
отключены, поэтому обновления приходят как обычно. После установки обновления часть пакетов может
вернуться — просто примените список заново. Более новой прошивки для этой модели, чем текущая
(сентябрь 2020), производитель не выпускал: см. [docs/KNOWN-LIMITS.md](docs/KNOWN-LIMITS.md).

**Не сломаются ли приложения?**
Приложения ставятся и работают как обычно — лончер только выводит список установленных и запускает
их через стандартные intent'ы. Play Store не затронут (хотя войти в аккаунт на 7.1 нельзя,
см. [docs/KNOWN-LIMITS.md](docs/KNOWN-LIMITS.md)). Проверенные версии приложений —
[docs/APPS.md](docs/APPS.md).

**Как изменить порядок приложений в доке?**
Док задаётся в `launcher/res/values/config.xml` (массив `dock_apps`) или в теме
`themes/<имя>/config.xml`, затем пересборка — [docs/launcher.md](docs/launcher.md),
[themes/README.md](themes/README.md). В самой сетке приложений порядок алфавитный.

**Можно ли сделать это для кого-то в другом доме?**
Только если у вас есть приватный канал до их сети (например, Tailscale на вашем компьютере в их
доме). **Ни в коем случае не открывайте порт ADB на их роутере.** Отдельного гайда по удалённой
работе в этом репозитории нет; общий подход описан в
[docs/cleanyourtv REMOTE.md](https://github.com/Gathin23/cleanyourtv/blob/main/docs/REMOTE.md).

**Разве доступ через ADB не является дырой в безопасности?**
Это одно явное нажатие «разрешить доступ с этого компьютера», как при разработке Android-приложений.
Сетевой ADB — незашифрованный порт 5555, а на этой прошивке любое устройство в локальной сети
получает оболочку без подтверждения. Поэтому закрывайте отладку по завершении:

1. На телевизоре: «Для разработчиков» → выключите **Отладку по USB** (если есть «Отладка по
   сети/ADB» или «Wireless debugging» — тоже).
2. Перезагрузите ТВ и убедитесь, что порт исчез:
   `tools/adb-closed.py <tv ip>` должен сообщить, что порт закрыт.

Лончер продолжает работать без отладки.

**Может ли это блокировать рекламу внутри приложений?**
На Android 7.1 — **нет**. Private DNS появился в Android 9, здесь его нет: команды
`settings put global private_dns_mode hostname` запишутся, но не заработают. Работают только
фильтрация на роутере (AdGuard DNS / AdGuard Home / Pi-hole) или статический DNS в настройках
Wi-Fi телевизора. Рекламу YouTube не блокирует ни один из способов.

**Есть ли в настройках телевизора переключатели, которые тоже стоит использовать?**
Да, и для них не нужен ADB: «Конфиденциальность» → **рекламный идентификатор** (сбросить или
отказаться от персонализации) и **«Использование и диагностика»** — выключить. Это дополняет
деблоат, а не заменяет его.

**AirPlay?**
Не из этого репозитория. Для iPhone есть сторонние решения (например,
[jqssun/android-airplay-server](https://github.com/jqssun/android-airplay-server)), но они не
проверялись на этом ТВ. На этой модели штатно работают **Miracast** и приёмники
**DLNA/AirPlay** (`com.funshion.airplay`, `com.funshion.tvdlnarender`) — их мы не отключали.

**Можно ли просто скачать APK?**
Да — [Releases](https://github.com/OnlyVybe/cleanyourtv-kivi-24h600gr/releases), там же SHA-256.
Но помните: APK — это только домашний экран; ускорение даёт деблоат из «Вручную (пошагово)».

**Сломается ли кабельное ТВ?** Нет, если не запускать поиск каналов. Тюнер и списки каналов живут
в `com.realtek.dtv` / `com.realtek.tv.atv`, они не в списке. **Не запускайте «Автонастройку» ради
эксперимента:** она перезаписывает список каналов, и вернуть прежний можно только повторным поиском
в правильном источнике (Антенна или Кабель).

**Почему в доке нет Кинопоиска/Wink?** Они есть в `config.xml` — если приложение не установлено,
оно просто пропускается. Впишите свои пакеты.

**Можно ли на другую модель KIVI?** Скорее всего да, но список пакетов сверяйте: он собран под
эту прошивку. Начните с `PROMPT.md`.

**Нужен ли root?** Нет. Нигде не используется.

---

## Лицензия

Код — **MIT** (см. [LICENSE](LICENSE)). Фотографии обоев — **CC BY-SA**, авторы перечислены в
[launcher/WALLPAPER-CREDITS.md](launcher/WALLPAPER-CREDITS.md), их нельзя перелицензировать под MIT.

## Благодарности

Собрано на плечах двух проектов — [подробно в CREDITS.md](CREDITS.md):

- **[mihirgupta0900/tv-home](https://github.com/mihirgupta0900/tv-home)** — сам лончер: док, сетка,
  часы, обои, меню входов. Здесь он адаптирован под Android 7.1 и переведён на русский.
- **[Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv)** — процедура, инструменты
  (`tv.py`, `disable.ps1`, `recovery.py`, `adb-closed.py`) и правила, которые не дают убить ТВ.

---

## Участие и безопасность

- Нашли ошибку или хотите добавить свою модель? — [CONTRIBUTING.md](CONTRIBUTING.md).
- Утечка личных данных или проблема безопасности? — сообщите приватно по [SECURITY.md](SECURITY.md).
