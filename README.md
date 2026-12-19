# Color Panic

Минимальный проект Roblox на Luau. Карта и объекты в `Workspace` редактируются и сохраняются в Roblox Studio.

| Исходники | Путь в Explorer |
| --- | --- |
| `src/client` | `StarterPlayer > StarterPlayerScripts > Client` |
| `src/server` | `ServerScriptService > Server` |
| `src/shared` | `ReplicatedStorage > Shared` |

Rojo создаёт по папке для каждого каталога исходников. Для будущих скриптов используйте расширения `.client.luau` и `.server.luau`, для модулей — `.luau`.

## CLI и проверка сборки

Для проекта проверен Rojo 7.8.1. На Windows можно скачать архив для своей архитектуры из [официального релиза](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.1) и распаковать `rojo.exe` в `.tools/rojo` в корне репозитория. Если Rojo уже доступен в `PATH`, в командах ниже достаточно писать `rojo`.

В PowerShell из корня репозитория выполните:

```powershell
.\.tools\rojo\rojo.exe --version
New-Item -ItemType Directory -Force build | Out-Null
.\.tools\rojo\rojo.exe build -o "build/Color Panic.rbxl"
```

Файл сборки содержит дерево из `default.project.json`. Для работы с картой откройте существующий плейс в Roblox Studio.

## Синхронизация со Studio

1. Выполните `.\.tools\rojo\rojo.exe plugin install` и перезапустите Roblox Studio. Другие способы описаны в [инструкции Rojo](https://rojo.space/docs/installation/).
2. Откройте существующий плейс в режиме редактирования.
3. Из корня репозитория запустите `.\.tools\rojo\rojo.exe serve` и оставьте терминал открытым.
4. В Studio откройте **Plugins → Rojo**. Подключитесь к `localhost:34872` или к адресу, указанному в терминале. Проверьте предлагаемые изменения перед подтверждением подключения.
5. Проверьте три папки по таблице в Explorer. Сохранение файлов в Cursor отправляет изменения в Studio. Для остановки отключитесь в плагине и нажмите **Ctrl+C** в терминале.
