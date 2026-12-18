**English** | [Русский](setup.ru.md) · [Project Orchestrator](../README.md)

# Profile setup and upgrades

## Storage and naming

Use a stable ID of 1–48 lowercase ASCII letters, digits, underscores or hyphens, starting with a letter. Labels can contain spaces and Unicode. Changing a label preserves the ID, MCP name and data. A new ID always starts clean.

The manager stores each profile under `%LOCALAPPDATA%\CodexLocalBrowser\profiles\p-<id>\`. The folder contains `profile.json`, `chrome\` and `output\`. This storage is shared by installations under the same Windows account. Choose distinct IDs across projects when separation matters. Browser profiles separate site storage but share OS permissions. Keep these folders private and outside version control.

## Connect to Codex

Use `./scripts/profiles.ps1 register studio` to add the user-level server `local_browser_studio` through Codex CLI. Repeat for each desired ID. The command refuses duplicate names. A project-only skill installation does not restrict this registration to the project.

For manual setup, run `./scripts/profiles.ps1 config studio` and merge the printed block once into the appropriate Codex configuration. Use the project's `.codex/config.toml` for a trusted project if supported by your client. The block contains an absolute path to this installation. Review it before sharing. After moving the skill, update that path. Restart the affected server or open a fresh Codex session.

The launcher uses `npx --yes @playwright/mcp@0.0.88` with a dedicated user data directory. Internet access is required on first launch. It does not import cookies or require a manually assigned debugging port.

## Manual sign-in

1. Close the selected browser with its MCP `browser_close` tool. Check `./scripts/profiles.ps1 status studio`. Leave other profiles alone.
2. Run `./scripts/start-browser.ps1 -Profile studio -Visible`. Sign in directly in that window. Close the window before reconnecting through MCP.
3. Ask Codex to verify the account on the site before acting. A running process does not confirm the active account.

## Upgrade from work/test

The previous version used `profiles.json`, fixed ports and a separate Chrome launcher. The new version does not read those settings or move existing data. Retain the old installation separately if you still need it. Retire old MCP entries pointing at the replaced scripts before using the new workflow. Recreate desired IDs with `add`, register them and sign in again. The old `-Profile both` shortcut is retired. Use separate servers for concurrent work.

## Troubleshooting

- If the ID is unknown, check `list` under the same Windows account. If the server is absent, check `codex mcp list` and the script path.
- If the browser is busy, release the existing window for that ID. Use one active browser per profile. Never delete locks or end all Chrome processes.
- To disconnect a user-level server, run `codex mcp remove local_browser_studio` for that specific ID. This retains profile data. Remove project-specific entries from the corresponding configuration. No profile deletion command is provided.
- Run `./scripts/test-profiles.ps1` for a local settings test using temporary storage. It does not open Chrome or register servers.
