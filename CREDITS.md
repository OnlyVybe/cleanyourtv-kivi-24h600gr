# Благодарности, кем вдохновлено

Этот репозиторий не появился бы без двух открытых проектов. Ниже честно: что взято из каждого,
что изменено и на чём всё проверено.

---

## [mihirgupta0900/tv-home](https://github.com/mihirgupta0900/tv-home)

**Что это.** Минималистичный лончер для Android TV на одном Java-файле: док, сетка приложений,
часы, фотообои, меню входов, сборка без Gradle.

**Что взято:**

- `launcher/src/com/mihir/tvhome/MainActivity.java` — вся основа домашнего экрана (док, сетка,
  анимации фокуса и glow, часы и приветствие, смена обоев, пилюли Inputs/Wi-Fi/Settings, выпадающее
  меню входов через `TvInputManager`);
- `launcher/AndroidManifest.xml`, `launcher/res/values/styles.xml`, `launcher/res/drawable/ic_home.xml`;
- схема конфигурации `res/values/config.xml` (`dock_apps`, `hidden_apps`, `live_tv_package`,
  `input_picker_package`, `columns`);
- 12 фотообоев из `launcher/assets/wallpapers/` (лицензии — в
  [launcher/WALLPAPER-CREDITS.md](launcher/WALLPAPER-CREDITS.md), CC BY-SA, авторы перечислены);
- подход к сборке: `aapt2` → `javac` → `d8` → `zipalign` → `apksigner`, без Gradle.

**Что изменено здесь (полный список — в [docs/launcher.md](docs/launcher.md)):**

1. `minSdk`/`targetSdk` 30 → **25**, чтобы APK вообще устанавливался на Android 7.1.
2. Два вызова `PackageManager.getChangedPackages()` (API 26) обёрнуты в проверку
   `Build.VERSION.SDK_INT >= 26` — иначе приложение падало бы с `NoSuchMethodError` на 7.1.
3. Русский интерфейс: «ДОБРОЙ НОЧИ / ДОБРОЕ УТРО / ДОБРЫЙ ДЕНЬ / ДОБРЫЙ ВЕЧЕР», «Входы»,
   «Настройки», «ВСЕ ПРИЛОЖЕНИЯ», «Кабельное ТВ», «Все источники…», «Нет сети».
4. `live_tv_package` → стоковый лончер KIVI, чтобы из нового меню открывалось «Кабельное ТВ»
   (в оригинале там `com.android.tv`).
5. `fix_assets.py`: Windows-`aapt2` кладёт ресурсы как `assets\wallpapers\01.jpg`, Android ищет
   `assets/wallpapers/01.jpg` — скрипт переписывает имена при упаковке.
6. Док собран под конкретный ТВ: Okko, YouTube, Кинопоиск, Wink TV, VLC; `columns = 5`.
7. Стоковый лончер **не отключается** (в оригинальном `setup.sh` его отключают) — см. ниже.

**Что сознательно не взято:**

- `tools/disable.sh`, `restore.sh`, `find-tv.sh`, `tv.py`, `type.sh` — вместо них используются
  инструменты cleanyourtv: у них есть проверки Home, драйверов входов и обработчиков каналов,
  которых в tv-home нет;
- `setup.sh` — он отключает стоковый лончер, а на этой прошивке там же живёт «Кабельное ТВ»;
- короткий `PROMPT.md` и `examples/tcl-google-tv-g07/` — относятся к другим устройствам.

**Лицензия tv-home:** MIT. Copyright (c) Mihir Gupta. Текст лицензии сохранён в
[docs/licenses/tv-home-LICENSE.txt](docs/licenses/tv-home-LICENSE.txt).

---

## [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv)

**Что это.** Проект деблоата Android TV/Google TV: процедура для ассистента, инструменты с защитными
проверками, каталог проверенных списков для сотен моделей и лончер для Android 8+.

**Что взято:**

- **Процедура** (`PROMPT.md`, `AGENTS.md`): бэкап до изменений → малые батчи → скриншот после
  каждого → `sync` и пауза перед перезагрузкой → сверка `pm list packages -d` после ребута →
  закрытие ADB с проверкой порта;
- **правила безопасности**: только `pm disable-user`, никогда `pm uninstall`; никогда не отключать
  ядро Android и TV-middleware; никогда не запускать заводские меню; спрашивать про приложения,
  которыми пользуются;
- **инструменты** (с сохранением авторства): `tools/tv.py`, `tools/disable.ps1`,
  `tools/restore.ps1`, `tools/recovery.py`, `tools/adb-closed.py`, `tools/requirements.txt`;
- **знания** из `docs/faq.md`, `docs/TROUBLESHOOTING.md`: поведение сетевого ADB, `ro.adb.secure`,
  почему нельзя менять `minSdk`, как проверять порт после выключения отладки.

**Что изменено:**

- из `tools/disable.ps1` убрана зависимость от структуры каталогов cleanyourtv, пути приведены
  к этому репозиторию;
- добавлен `examples/kivi-24h600gr/` — проверенный список для этой модели (его нет в upstream);
- добавлены `docs/`, которых в upstream нет: сборка лончера под 7.1, известные ограничения
  прошивки, совместимость приложений.

**Что не взято:**

- лончер cleanyourtv (`com.gathin.tvhome`, `minSdk 26`) — не устанавливается на SDK 25;
- `themes/` и `addons/` — работают только с тем лончером;
- `examples/` upstream — для этой модели списка нет, ближайшие Realtek/Hikeen относятся к другим
  платформам;
- `tools/bench.py`, `trace.py`, `theme.sh`, `manage.py` и прочие — не нужны для этой задачи
  (в upstream они служат для замеров и разработки их лончера).

**Лицензия cleanyourtv:** MIT. Copyright (c) Gathin23. Текст лицензии сохранён в
[docs/licenses/cleanyourtv-LICENSE.txt](docs/licenses/cleanyourtv-LICENSE.txt).

---

## Обои

12 фотографий взяты из tv-home и распространяются по **CC BY-SA 3.0/4.0**; авторы и ссылки на
оригиналы на Wikimedia Commons перечислены в
[launcher/WALLPAPER-CREDITS.md](launcher/WALLPAPER-CREDITS.md). Они **не** покрываются MIT-лицензией
этого репозитория: при переиспользовании сохраняйте атрибуцию и ту же лицензию.

---

## Проверено на

KIVI 24H600GR (`KiviTv`, Realtek, Android 7.1.1, SDK 25, 1280×720, 1 ГБ RAM),
сборка `RealtekATV-userdebug 7.1.1 NMF26Q`. Все шаги выполнялись на реальном телевизоре по
сетевому ADB, каждый этап проверялся скриншотами с ТВ и перезагрузками.
