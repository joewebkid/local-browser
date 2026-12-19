**English** | [Русский](README.ru.md)

# Local Browser

Use separate Chrome profiles for different projects in Codex. Create as many as you need. Each ID has its own browser data, output folder and Playwright MCP server. Profiles persist between sessions. Available memory and disk space limit how many you can run at once.

## Shared installer

[Choose one installation method](https://github.com/joewebkid/codex-skills). Git, Codex CLI, Node.js 22.16+.

```sh
npx github:joewebkid/codex-skills install local-browser --en
npx github:joewebkid/codex-skills setup local-browser work --en
```

Windows, Chrome and PowerShell 7. Run `setup local-browser work` to register an isolated profile. Replace work with another ID for each account. Sign in manually. Run the following profile commands from ~/.codex/skills/local-browser when using the shared installer.

## Install on Windows

Use PowerShell 7, Google Chrome, Git and Node.js with npm and npx. The registration shortcut also needs Codex CLI. Run the following in PowerShell 7.

```powershell
npx skills add joewebkid/local-browser -a codex -g
Set-Location "$HOME\.agents\skills\local-browser"
```

For one project, omit `-g` and use the project's `.agents/skills/local-browser` folder. Run the remaining examples from the installed skill folder.

## Create profiles

```powershell
./scripts/profiles.ps1 add studio -Label "Studio"
./scripts/profiles.ps1 add qa-2 -Label "QA"
./scripts/profiles.ps1 add demo
./scripts/profiles.ps1 list
```

These names are examples. No profiles are created by installation. New profiles start empty and run headless by default.

## Connect a profile

Preview the configuration, then register the selected profile for your Codex user account. Register only the profiles you plan to use.

```powershell
./scripts/profiles.ps1 config studio
./scripts/profiles.ps1 register studio
```

Open a new Codex session. The first server startup downloads Playwright MCP through npx. Try this request:

> `$local-browser` Open example.org in the studio profile and report the page title.

## Manage profiles

| Task | PowerShell command |
| --- | --- |
| Inspect paths and server | `./scripts/profiles.ps1 show studio` |
| Check whether Chrome is running | `./scripts/profiles.ps1 status studio` |
| Change the label | `./scripts/profiles.ps1 set studio -Label "Design"` |
| Show Chrome during automation | `./scripts/profiles.ps1 set studio -Mode visible` |
| Restore headless mode | `./scripts/profiles.ps1 set studio -Mode headless` |

Restart the affected MCP server after a mode change. For manual sign-in, upgrades from the old two-profile version, project-only registration and troubleshooting, see the [setup guide](references/setup.md).

[Skill instructions](SKILL.md) · [Profile manager](scripts/profiles.ps1) · [Playwright MCP](https://github.com/microsoft/playwright-mcp)
