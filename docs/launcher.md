# Лончер: сборка и настройка

Лончер — это один Java-файл `launcher/src/com/mihir/tvhome/MainActivity.java` плюс ресурсы.
Собирается **без Gradle**: `aapt2` компилирует ресурсы, `javac` — код, `d8` — dex, `apksigner` — подпись.

## Что нужно

| Инструмент | Версия | Откуда |
|---|---|---|
| JDK | 17 | [Adoptium Temurin 17](https://adoptium.net/temurin/releases/?version=17) |
| Android build-tools | 34.0.0 | `sdkmanager "build-tools;34.0.0"` |
| Android platform | android-30 (`android.jar`) | `sdkmanager "platforms;android-30"` |

`platforms;android-34` подойдёт не всегда: его `android.jar` есть не во всех зеркалах, а для компиляции
достаточно android-30 — targetSdk лончера всё равно 25.

## Сборка

Раскладка по умолчанию — переменные окружения:

```
JAVA_HOME        .../jdk-17
ANDROID_HOME     .../Android/Sdk        # внутри: build-tools/34.0.0 и platforms/android-30
```

Скрипт `launcher/build.ps1` (Windows) делает всё сам, включая установку на ТВ. Linux/macOS —
`launcher/build.sh`. Можно задать пути явно:

```powershell
$env:JAVA_HOME='C:\jdk-17'
$env:ANDROID_HOME='C:\Android\Sdk'
powershell -File launcher/build.ps1
```

Скрипт собирает `launcher/build/tvhome.apk`, ставит его, назначает домашним экраном и проверяет,
что Home действительно переключился (`dumpsys window | grep mCurrentFocus`). Если проверка не
прошла — стоковый лончер не трогается.

### Особенность Windows: пути в assets

`aapt2.exe` на Windows записывает файлы из `-A assets` с **обратными** слэшами
(`assets\wallpapers\01.jpg`). Android ищет прямые (`assets/wallpapers/01.jpg`) и не находит обои —
фон остаётся градиентом. `launcher/fix_assets.py` переписывает имена внутри уже собранного APK;
`build.ps1` вызывает его между `zip` и `zipalign`. На Linux/macOS шаг безвреден.

## Настройка без правки кода

Всё в `launcher/res/values/config.xml`:

```xml
<string-array name="dock_apps">          <!-- док, слева направо; отсутствующие пропускаются -->
    <item>tv.okko.androidtv</item>
    <item>com.google.android.youtube.tv</item>
    <item>ru.kinopoisk.tv</item>
    <item>ru.rt.video.app.tv</item>
    <item>org.videolan.vlc</item>
</string-array>

<string-array name="hidden_apps"/>        <!-- пакеты, скрытые из сетки -->

<string name="live_tv_package">com.kivi.launcher_v2</string>   <!-- пункт «Кабельное ТВ» -->
<string name="input_picker_package">com.kivi.launcher_v2</string>

<integer name="columns">5</integer>       <!-- плиток в ряду -->
```

Пакеты приложений этой модели:

| Приложение | Пакет |
|---|---|
| YouTube | `com.google.android.youtube.tv` |
| Okko | `tv.okko.androidtv` |
| Kinopoisk | `ru.kinopoisk.tv` |
| Wink TV | `ru.rt.video.app.tv` |
| VLC | `org.videolan.vlc` |
| Megogo | `net.megogo.tv.preinstall` |
| «Всё включено» (LSoft) | `tv.lsoft.android.allinclusive_stb` |
| Медиабраузер | `com.rtk.mediabrowser` |
| Miracast | `com.rtk.android.miracast` |
| Настройки ТВ | `com.android.tv.settings` |
| Стоковый лончер KIVI | `com.kivi.launcher_v2` |

После правки — пересобрать и установить заново (`pm install -r`), лончер перезапустится сам.

Зачем `live_tv_package` указывает на **стоковый лончер**: на этой прошивке «Источники» и
«Кабельное ТВ» открываются из KIVI-лончера, а не из `com.android.tv`. Пункт «Кабельное ТВ»
в выпадающем меню «Входы» открывает штатный лончер — это единственный надёжный путь к кабельному
ТВ, не ломающий тюнер.

## Что изменено относительно tv-home

Чтобы не пришлось искать это по diff:

1. **`minSdk` / `targetSdk` → 25.** В оригинале 30. С `minSdk 30` установка на Android 7.1
   отклоняется с `INSTALL_FAILED_OLDER_SDK`.
2. **`getChangedPackages()` под проверкой версии.** Два места: в `onResume()` и в `buildApps()`.
   Метод появился в API 26; на 7.1 он бросал бы `NoSuchMethodError` при каждом возврате на Home.
3. **Русские строки** — приветствие, пилюли, «ВСЕ ПРИЛОЖЕНИЯ», «Кабельное ТВ», «Все источники…»,
   «Нет сети».
4. **`live_tv_package` / `input_picker_package`** → `com.kivi.launcher_v2`.
5. **Док и число колонок** под этот ТВ.
6. **Обои починены** через `fix_assets.py` (см. выше).

## Как это выглядит

![Домашний экран](../screenshots/01-home.png)

![Меню входов](../screenshots/02-inputs.png)
