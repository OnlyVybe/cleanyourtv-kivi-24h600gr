# Отладка: проблемы этой модели и что делать

Собрано по реальной сессии на KIVI 24H600GR. Общие вопросы cleanyourtv — в их
[`docs/TROUBLESHOOTING.md`](https://github.com/Gathin23/cleanyourtv/blob/main/docs/TROUBLESHOOTING.md).

---

## Подключение

### Порт 5555 закрыт, хотя отладка включена

На этой прошивке `adbd` поднимается при загрузке. Если включили «Отладку по USB» в уже работающем
ТВ — порт может не открыться до перезагрузки. Перезагрузите ТВ (не выключение, а именно
перезагрузка) и проверьте снова.

### IP телевизора изменился

DHCP выдаёт новый адрес после перезагрузки. Найдите ТВ заново:

```bash
# Windows
arp -a
# или перебором порта 5555 по подсети
```

Если ТВ часто меняет адрес — закрепите его в роутере по MAC или задайте статический IP в настройках
Wi-Fi телевизора.

### `adb` не установлен

Он и не нужен: `tools/tv.py` работает через Python-пакет `adb-shell`. Если очень хочется обычный
`adb` — поставьте platform-tools, но все инструкции здесь рассчитаны на `tools/tv.py`.

---

## Кабельное ТВ и тюнер

### «Не подключено», список каналов пуст

Скорее всего запускалась автонастройка **не на том источнике** (Антенна вместо Кабеля) — она
перезаписывает список каналов. Список хранится не в пакетах, а в базе тюнера, и бэкап пакетов его
не восстанавливает.

**Как вернуть:**

1. Подключите антенный/кабельный кабель в гнездо **ANT IN**.
2. Настройки → Каналы → **Цифровая настройка** (не «аналоговая»).
3. Выберите источник: **Кабель** для кабельного, **Антенна** для эфирного.
4. Запустите автонастройку и дождитесь завершения.

Если сканирование находит 0 каналов на обоих источниках — проверьте кабель и сигнал: без сигнала
на входе ни один поиск ничего не найдёт, и заводской сброс тут не поможет.

### Где вообще живёт «Кабельное ТВ»

На этой прошивке — в стоковом лончере KIVI (`com.kivi.launcher_v2`): «Источники» → «Кабельное ТВ».
Поэтому в конфиге нового лончера `live_tv_package` указывает на него, и стоковый лончер остаётся
включённым. **Не отключайте `com.kivi.launcher_v2`.**

Железо тюнера: `com.realtek.dtv` (DVB), `com.realtek.tv.atv` (аналог), `com.realtek.tv.hdmitvinput`,
`com.realtek.tv.avtvinput`, `com.realtek.tv.vgatvinput`, `com.realtek.tv.ypptvinput`.
Все они вне списка деблоата.

### Не запускайте заводские меню

`com.hikeen.factorymenu` и подобные (`com.*.fac.*`, `mediatek.factorymenu.ui`) не открывайте даже
«посмотреть»: на некоторых платах открытие переключает заводской флаг, после которого следующая
загрузка отключает Play Services, Netflix и Chromecast, и вернуть их из shell нельзя.
`dumpsys package <name>` расскажет о пакете, ничего не запуская.

---

## Лончер

### Чёрный или градиентный фон вместо фотографий

Не попали файлы обоев в APK. Проверьте:

```bash
jar tf launcher/build/tvhome.apk | grep wallpapers | head -3
```

Должно быть `assets/wallpapers/01.jpg` (прямые слэши). Если видите `assets\wallpapers\01.jpg` —
запустите `launcher/fix_assets.py` и подпишите APK заново (или просто используйте `build.ps1`,
он делает это сам).

### Текст в лончере пришёл «кракозябрами»

Исходник пересохранён в windows-1251. Файл должен быть **UTF-8 без BOM**, а `javac` вызываться
с `-encoding UTF-8` (`build.ps1` и `build.sh` это делают). Если правите `MainActivity.java` в
PowerShell — не используйте `Set-Content` без `-Encoding UTF8`, он ломает кириллицу.

### Home не переключается на новый лончер

```bash
tools/venv/bin/python tools/tv.py 'cmd package set-home-activity --user 0 com.mihir.tvhome/.MainActivity'
tools/venv/bin/python tools/tv.py 'input keyevent KEYCODE_HOME'
tools/venv/bin/python tools/tv.py 'dumpsys window | grep mCurrentFocus'
```

Должно быть `com.mihir.tvhome/...MainActivity`. Если Home открывает стоковый лончер — на некоторых
прошивках `set-home-activity` отвечает `Success` и ничего не делает; тогда проверьте, что
`cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME`
возвращает новый лончер, и перезагрузите ТВ.

### Вернуть стоковый домашний экран

```bash
tools/venv/bin/python tools/tv.py 'cmd package set-home-activity --user 0 com.kivi.launcher_v2/.ui.home.HomeActivity'
tools/venv/bin/python tools/tv.py 'pm uninstall com.mihir.tvhome'
```

---

## Производительность

### ТВ стал задумчивым после установки лончера

Проверьте, что деблоат применён: `pm list packages -d` должен показывать ваш список. Без деблоата
на 1 ГБ RAM стоковые сервисы конкурируют с лончером.

### Компиляция приложений занимает вечность

`cmd package compile -m speed -f` на крупных APK идёт десятками минут и грузит ТВ (load average ~20).
Остановить: перезагрузка. Имеет смысл только для лончера и YouTube.

### Не хватает места

```bash
tools/venv/bin/python tools/tv.py 'rm -f /data/local/tmp/*.apk'
tools/venv/bin/python tools/tv.py 'df -h /data'
```

После установки APK в `/data/local/tmp` остаются копии — они не удаляются сами. В одной сессии
их накопилось 674 МБ.

---

## Скриншоты

### `--screenshot` возвращает 0 байт

Так ведут себя Live TV, HDMI-входы и некоторые стриминговые приложения — экран защищён от захвата.
Это не поломка. Проверяйте по `dumpsys window | grep mCurrentFocus` (на этой прошивке есть
`mCurrentFocus`, а строки `mResumedActivity` может не быть).

### На скриншоте «застывший» старый кадр

`screencap` вернул прошлый кадр. Сверьте `mCurrentFocus` в `dumpsys window`, при необходимости
`am force-stop <package>` и снимите заново.

---

## Отладка и безопасность

### Порт 5555 открыт без пароля

На этой прошивке `ro.adb.secure` не задан — это значит, что пока включена «Отладка по USB»,
**любое устройство в сети** может получить shell без подтверждения. Порт не шифруется.

Закрывать так:

```bash
tools/venv/bin/python tools/tv.py 'settings put global adb_enabled 0'
tools/venv/bin/python tools/adb-closed.py <tv ip>     # ждём "port is closed"
```

Выключение тумблера рвёт соединение сразу, поэтому команда вернёт таймаут — это нормально,
проверка ниже и есть настоящая проверка. Если `adb-closed.py` отвечает «could not connect» вместо
«refused» — подождите 10–15 секунд и повторите: только отказ означает, что порт закрыт.

### `uiautomator dump` иногда не отвечает

Если на экране идёт анимация или видео, дамп не снимается («could not get idle state»). Подождите
или снимите дамп в статичном меню.
