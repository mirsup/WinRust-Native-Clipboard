# Native Clipboard · WinRust

[English](README.md) · [Скачать native-win-v.txt](https://github.com/mirsup/WinRust-Native-Clipboard/releases/latest/download/native-win-v.txt) · [Сообщить о проблеме](https://github.com/mirsup/WinRust-Native-Clipboard/issues)

**Win + V** открывает штатный журнал буфера обмена Windows вместо текстового меню WinRust. Изображениями, закреплением и вставкой управляет Windows.

**Обязательно:** Параметры Windows → Система → Буфер обмена → включите **«Журнал буфера обмена»**. Панель WinRust должна быть запущена.

## Установка одним файлом

1. Сохраните **[native-win-v.txt](https://github.com/mirsup/WinRust-Native-Clipboard/releases/latest/download/native-win-v.txt)** в `%APPDATA%\WinRust\mods\`. Оставьте расширение `.txt`. Скачивать ZIP, вводить команды и копировать хеш не нужно.
2. Выйдите из учётной записи Windows и войдите снова. WinRust выполняет автозапуск при старте `rs-launcher`, а не в момент копирования файла. При установке из магазина команда запускалась бы сразу.
3. Проверьте предложение скачать программу, нажмите **«Да»** и подтвердите запрос Windows (UAC) для `NativeWinVSetup.exe` под своей учётной записью. Неподписанный **обработчик Win + V запускается от имени администратора**, чтобы сочетание работало и поверх окон с повышенными правами, например «Пуска» WinRust. При отказе установка отменяется.

Работа горячей клавиши проверена на Windows 11 x64 с WinRust 0.8.4. На Windows 10 x64 1809+ [API](https://learn.microsoft.com/uwp/api/windows.ui.viewmanagement.core.coreinputview.tryshow) доступен и функция, скорее всего, будет работать, но это не проверено. Нужны Windows PowerShell 5.1, .NET Framework 4.x, учётная запись администратора с включённым UAC. При захвате ввода удалённым клиентом и на защищённом экране UAC работа не гарантируется.

## Что устанавливается

[Мод](store/bootstrap.ps1) скачивает [установщик](src/HotkeySetup.cs) конкретной версии с GitHub Releases и сверяет его SHA-256 с хешем в моде **до запроса прав администратора**. Программа уже внутри установщика. Проверенная копия помещается в защищённый каталог Program Files. В Планировщике создаются видимые задания без самостоятельного триггера входа. Без SYSTEM, хранения паролей и изменения файлов WinRust.

Запуском управляет WinRust. Перед каждым запуском мод проверяет SHA-256 самой утилиты. Повторно скачивать файлы и подтверждать UAC не нужно. Если хеш не совпал, программа не запускается и не заменяется. Важно доверять источнику мода: это стороннее дополнение, а не официальный компонент WinRust.

Утилита устанавливает низкоуровневый обработчик клавиатуры для Win + V. Другие нажатия пропускает без записи. Она вызывает `CoreInputViewKind.Clipboard` и не читает, не сохраняет и не очищает буфер. Сбор истории в самом WinRust не отключается.

## Удаление и обновление

Удалите `.txt`, чтобы отключить следующие запуски. Для остановки и удаления программы и заданий скачайте **[NativeWinVSetup.exe](https://github.com/mirsup/WinRust-Native-Clipboard/releases/latest/download/NativeWinVSetup.exe)** из установленного релиза, нажмите правой кнопкой → **«Запуск от имени администратора»** и подтвердите удаление. Перед обновлением удалите предыдущую версию. Если использовали старый режим администратора v1.1.0, сначала выполните `./elevated.ps1 -Remove` из того ZIP. Не совмещайте варианты автозапуска.

<details><summary>Офлайн-пакет и сборка</summary>

В [ZIP](https://github.com/mirsup/WinRust-Native-Clipboard/releases/latest) сохранён вариант без скачивания и повышения прав. Из распакованной папки от обычного пользователя запустите `./install.ps1`, для удаления — `./uninstall.ps1`. Такой вариант может не работать поверх повышенных окон. Он использует `mod/native-win-v.txt`, а не онлайн-мод из релиза.

Соберите обработчик: `CC=gcc bash ./build.sh` (MSYS2 UCRT64). В Windows PowerShell выполните `./scripts/package.ps1`, `./scripts/test.ps1`, `./scripts/store-mod.ps1` и `./scripts/test-store.ps1`. [GitHub Actions](https://github.com/mirsup/WinRust-Native-Clipboard/actions) формирует `.txt` и хеши из конкретной сборки с тегом. В основной ветке `store/native-win-v.txt` — копия опубликованного файла. В CI подтверждения пользователя и запуск задания моделируются, UAC автоматически не подтверждается.

</details>

[MIT](LICENSE) · [Native Snipping Tool](https://github.com/mirsup/WinRust-Native-Snipping-Tool) · [PWA Icons](https://github.com/mirsup/WinRust-PWA-Icons)
