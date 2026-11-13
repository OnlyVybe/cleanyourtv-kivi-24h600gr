# KIVI 24H600GR — проверенный список деблоата

| | |
|---|---|
| Модель | KIVI 24H600GR |
| `ro.product.device` | `KiviTv` |
| Платформа | Realtek ATV |
| Android | 7.1.1 (SDK 25) |
| Сборка | `RealtekATV-userdebug 7.1.1 NMF26Q eng.chens.20200911.093525 test-keys` |
| Экран | 1280×720 |
| RAM | 1 ГБ |
| Стоковый лончер | `com.kivi.launcher_v2` |
| Новый лончер | `com.mihir.tvhome` |

## Применение

```bash
export TV_HOST=<tv ip>

# 1. Бэкап
mkdir -p backup
tools/venv/bin/python tools/tv.py 'pm list packages'     > backup/packages.txt
tools/venv/bin/python tools/tv.py 'pm list packages -d'  > backup/disabled.txt
tools/venv/bin/python tools/tv.py 'getprop'              > backup/getprop.txt
tools/venv/bin/python tools/tv.py 'settings list global' > backup/settings-global.txt

# 2. Деблоат (Windows: tools\disable.ps1 ...)
tools/disable.sh examples/kivi-24h600gr/debloat.txt

# 3. Перезагрузка и сверка
tools/venv/bin/python tools/tv.py 'sync'
sleep 15
tools/venv/bin/python tools/tv.py --reboot
tools/venv/bin/python tools/tv.py 'pm list packages -d'

# 4. Откат, если что-то не так
tools/restore.sh examples/kivi-24h600gr/debloat.txt com.kivi.launcher_v2
```

## Что отключается

20 пакетов, все — `pm disable-user --user 0`, ничего не удаляется:

- **предзагруженные приложения**: браузер, галерея, диктофон, камера, печать, живые обои Landscape,
  тестовое приложение AV-захвата;
- **простаивающие Google-сервисы**: wallpaper pickers, Instant Apps, Feedback, BugReportSender,
  Device Health (Turbo), партнёрские виджеты и кастомайзеры Leanback;
- **выбор владельца**: `tv.lsoft.android.allinclusive_stb`, `com.google.android.katniss`
  (голосовой поиск);
- **старый лончер** `com.wezom.kivilauncher` из `/system/app/demo` (не Home).

## Что НЕЛЬЗЯ отключать на этой модели

| Пакет | Почему |
|---|---|
| `com.kivi.launcher_v2` | Home, и только там «Источники» → «Кабельное ТВ» |
| `com.wezom.kiviremoteserver` | Экранная клавиатура (IME) **и** сервис `IPlayerControl` для стокового лончера |
| `com.realtek.dtv`, `com.realtek.tv.atv`, `com.realtek.tv.hdmitvinput`, `com.realtek.tv.avtvinput`, `com.realtek.tv.vgatvinput`, `com.realtek.tv.ypptvinput` | Тюнер и все входы |
| `com.android.tv`, `com.android.tv.settings` | Запуск каналов и меню настроек ТВ |
| `com.android.bluetooth`, `com.android.inputdevices` | Пульт, Bluetooth-сопряжение |
| `com.kivi.authorizer` | Токен для KIVI Update |
| `com.hikeen.keyboardplate` | Привилегированное приложение клавиатуры |
| `com.android.vending`, `com.google.android.gms`, `com.google.android.gsf` | Play Store и сервисы |
| `com.adups.fota*`, `com.redhotapp.kiviupdate`, `com.realsil.ota` | Обновления прошивки и наушников |
| `com.rtk.android.miracast`, `com.funshion.airplay`, `com.funshion.tvdlnarender` | Трансляция с телефона |
| `com.hikeen.factorymenu` | Заводское меню: не запускать и не трогать |

## Особенности этой прошивки

- `ro.adb.secure` **не задан**: пока включена отладка, порт 5555 даёт shell любому в сети, без
  подтверждения.
- `adbd` поднимается при загрузке: если включили отладку в работающем ТВ, порт может открыться
  только после перезагрузки.
- IP по DHCP меняется после перезагрузки — закрепите адрес в роутере.
- Проверки `Home` в `disable.ps1` работают: `cmd package query-activities` отвечает корректно.
- Тюнер: каналы хранятся в базе тюнера, не в пакетах. **Автонастройка перезаписывает список
  каналов** — без необходимости не запускайте.

## Проверенный результат

- 20 пакетов отключены, после перезагрузки все остались отключёнными (прошивка их не включает
  обратно).
- Home — `com.mihir.tvhome`, переживает перезагрузку.
- Кабельное ТВ, HDMI, AV, VGA, YPP, тюнер — работают.
- Стресс-тест: 10 приложений × 3 цикла запуск → Home, ANR нет, падений нет, ~290 МБ свободно
  из 1 ГБ.
