[English](README.md) | **Русский**

# Local Browser

Создавайте отдельные профили Chrome для разных проектов в Codex. У каждого профиля свои данные браузера, папка результатов и сервер Playwright MCP. Настройки сохраняются между сеансами. Фиксированного лимита профилей нет. Количество одновременно работающих окон зависит от памяти и свободного места на диске.

## Единый установщик

[Выберите один способ установки](https://github.com/joewebkid/codex-skills/blob/main/README.ru.md). Git, Codex CLI, Node.js 22.16+.

```sh
npx github:joewebkid/codex-skills install local-browser --ru
npx github:joewebkid/codex-skills setup local-browser work --ru
```

Windows, Chrome и PowerShell 7. Команда `setup local-browser work` регистрирует отдельный профиль. Меняйте work для каждого аккаунта. Входите вручную. При единой установке команды управления профилями запускайте из ~/.codex/skills/local-browser.

## Установка в Windows

Понадобятся PowerShell 7, Google Chrome, Git и Node.js с npm и npx. Для команды регистрации также нужен Codex CLI. Выполните в PowerShell 7:

```powershell
npx skills add joewebkid/local-browser -a codex -g
Set-Location "$HOME\.agents\skills\local-browser"
```

Для одного проекта уберите `-g` и перейдите в папку `.agents/skills/local-browser` внутри проекта. Все дальнейшие команды выполняются из папки установленного навыка.

## Создание профилей

```powershell
./scripts/profiles.ps1 add studio -Label "Studio"
./scripts/profiles.ps1 add qa-2 -Label "QA"
./scripts/profiles.ps1 add demo
./scripts/profiles.ps1 list
```

Названия приведены для примера. При установке готовые профили не создаются. Каждый новый профиль начинает работу с чистого браузера и по умолчанию запускается без окна.

## Подключение профиля

Посмотрите настройки и зарегистрируйте выбранный профиль для своей учётной записи Codex. Подключайте только нужные профили.

```powershell
./scripts/profiles.ps1 config studio
./scripts/profiles.ps1 register studio
```

Откройте новую сессию Codex. При первом запуске сервера npx загрузит Playwright MCP. Пример запроса:

> `$local-browser` Открой example.org в профиле studio и покажи заголовок страницы.

## Управление профилями

| Задача | Команда PowerShell |
| --- | --- |
| Посмотреть пути и имя сервера | `./scripts/profiles.ps1 show studio` |
| Проверить, запущен ли Chrome | `./scripts/profiles.ps1 status studio` |
| Изменить название | `./scripts/profiles.ps1 set studio -Label "Дизайн"` |
| Показывать окно при автоматизации | `./scripts/profiles.ps1 set studio -Mode visible` |
| Вернуть фоновый режим | `./scripts/profiles.ps1 set studio -Mode headless` |

После смены режима перезапустите соответствующий MCP-сервер. Вход на сайт вручную, переход со старой версии, подключение в одном проекте и решение проблем описаны в [руководстве по настройке](references/setup.ru.md).

[Инструкции навыка на английском](SKILL.md) · [Управление профилями](scripts/profiles.ps1) · [Playwright MCP](https://github.com/microsoft/playwright-mcp)
