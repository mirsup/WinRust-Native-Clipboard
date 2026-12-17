# Native Clipboard · WinRust

[English](README.md) · [Скачать](https://github.com/mirsup/WinRust-Native-Clipboard/releases/latest) · [Сообщить о проблеме](https://github.com/mirsup/WinRust-Native-Clipboard/issues)

**Win + V** открывает штатный журнал буфера обмена Windows вместо текстового меню WinRust. Элементами журнала, изображениями, закреплением и вставкой управляет Windows. Утилита не читает, не очищает, не сохраняет и не отправляет содержимое буфера.

**Проверено:** Windows 11 x64, WinRust 0.8.4. **На Windows 10 x64 версии 1809 и новее, скорее всего, будет работать, но это не проверено.** Нужный [API Microsoft](https://learn.microsoft.com/uwp/api/windows.ui.viewmanagement.core.coreinputview.tryshow) доступен с 1809. Это не гарантирует работу панели без Проводника.

### Перед установкой

Включите **Параметры → Система → Буфер обмена → Журнал буфера обмена**. Нужна запущенная панель WinRust. Нажмите Win + V, выберите элемент и проверьте вставку в исходное окно. Повторите через 30 секунд. Ctrl + V и другие сочетания не переназначаются.

### Как это работает

Утилита на C устанавливает низкоуровневый обработчик клавиатуры для Win + V, когда работает `topbar`. Остальные нажатия передаются дальше без записи. При нажатии клавиши Windows обработчик обновляется, поскольку WinRust периодически обновляет собственный. Отдельный поток запрашивает у Windows `CoreInputViewKind.Clipboard` (5). Собственный сбор истории в WinRust утилита не отключает.

`NativeWinV.exe --show` разово вызывает панель без привязки, `--stop` завершает фоновую копию. Если разовый вызов работает, а сочетание нет, проверьте другие менеджеры горячих клавиш, права запущенных программ и версию WinRust.

## Установка — выберите один вариант

### Один файл мода (с загрузкой EXE)

Сохраните [native-win-v.txt](https://raw.githubusercontent.com/mirsup/WinRust-Native-Clipboard/main/store/native-win-v.txt) в `%APPDATA%\WinRust\mods\`, затем выйдите из учётной записи Windows и войдите снова. Не перезаписывайте существующий мод. Это предложение для каталога, а не официальное одобрение WinRust.

[Команда PowerShell](store/bootstrap.ps1) запрашивает согласие перед скачиванием неподписанного **NativeWinV.exe v1.0.0** из GitHub Releases. По умолчанию выбрано «Нет». SHA-256 зафиксирован в моде и проверяется перед установкой и каждым запуском. Проверенная копия работает без сети. При несовпадении файл не запускается и не заменяется. Автообновления нет. Чтобы удалить эту версию, удалите мод, остановите программу (`--stop`) и удалите `%LOCALAPPDATA%\WinRust\NativeWinV\NativeWinV.exe`. Хеш защищает от подмены EXE, но не от вредоносного мода или издателя.

### Офлайн-мод из ZIP

1. Скачайте **`WinRust-Native-Clipboard-windows-x64.zip`** и `SHA256SUMS.txt` из [Releases](https://github.com/mirsup/WinRust-Native-Clipboard/releases/latest). Сравните `Get-FileHash .\WinRust-Native-Clipboard-windows-x64.zip` с SHA-256 для ZIP. Архив *Source code* не содержит готовой программы.
2. Распакуйте ZIP, проверьте скрипты и запустите `./install.ps1` в PowerShell из распакованной папки от обычного пользователя. Права администратора и онлайн-установщик не нужны. Цифровой подписи у EXE нет.
3. Скрипт копирует `NativeWinV.exe` в `%LOCALAPPDATA%\WinRust\NativeWinV\`, ставит [мод автозапуска](mod/native-win-v.txt) в `%APPDATA%\WinRust\mods\native-win-v.txt` и запускает утилиту. При следующих входах её запускает `rs-launcher` из WinRust.

**Вручную:** скопируйте EXE и файл мода по указанным путям, создав папки при необходимости, затем один раз запустите EXE. Сам `.txt` не содержит, не скачивает и не компилирует программу. `-CompanionOnly` устанавливает только EXE, если модом вы управляете отдельно. `-NoStart` пропускает первый запуск.

**Удаление или обновление:** перед установкой новой версии запустите `./uninstall.ps1` из того же распакованного ZIP. Если ставили с `-CompanionOnly`, укажите его снова. Удаление одного мода отключает автозапуск, но не останавливает работающую программу. Скрипты не заменяют и не удаляют отличающиеся файлы. Файлы WinRust не меняются.

## Сборка и проверка

С MinGW-w64 выполните `CC=gcc bash ./build.sh` в MSYS2 UCRT64 либо `sh ./build.sh` на Linux с `x86_64-w64-mingw32-gcc`. Результат — `build/NativeWinV.exe`. В Windows выполните `./scripts/package.ps1` и `./scripts/test.ps1` для проверки ZIP во временном профиле без запуска утилиты. [GitHub Actions](https://github.com/mirsup/WinRust-Native-Clipboard/actions) собирает код при изменении `main` и в PR. Тег `v*` публикует ZIP, EXE и SHA-256. Автопроверки не заменяют ручную проверку в WinRust.

Независимое дополнение для [WinRust](https://github.com/Lemxy/WinRust), не официальный компонент. [Лицензия MIT](LICENSE). Другие утилиты: [Native Snipping Tool](https://github.com/mirsup/WinRust-Native-Snipping-Tool) · [PWA Icons](https://github.com/mirsup/WinRust-PWA-Icons).
