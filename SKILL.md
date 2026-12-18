---
name: local-browser
description: Manage named, independent Chrome profiles on Windows for Codex and Playwright MCP. Create a clean profile, inspect its settings, register its MCP server on request, or use a specified profile for browser work. Supports multiple persistent profiles and headless or visible operation.
---

# Local Browser

Use the user's language. Resolve the scripts relative to this SKILL.md and run them in PowerShell 7 on Windows. The [setup guide](references/setup.md) covers installation and upgrades.

## Select the profile

1. Run `./scripts/profiles.ps1 list`. Match the user's requested profile to its ID or an unambiguous label. If the choice affects the account and remains unclear, ask. Never silently substitute a different profile.
2. Run `./scripts/profiles.ps1 show <id>` to check the server name and mode. Use only its `local_browser_<id>` server. A profile starts empty and has its own persistent Chrome directory and output folder.
3. Before any account-specific operation, confirm the active account and target on the site. A profile label alone cannot establish identity. Stop on mismatch. Follow the user's existing scope of authorization.

## Configure on request

- Create a clean profile with `./scripts/profiles.ps1 add <id> -Label "Display name"`. Use a stable lowercase ID. Do not import existing browser data or credentials.
- Preview a TOML block with `./scripts/profiles.ps1 config <id>`. Use `register` only when authorized to add a user-level Codex MCP server. Never overwrite an existing registration. Start a new Codex session after registration.
- Use `set <id> -Mode visible` or `set <id> -Mode headless` only for requested changes. Headless is the default. Restart the affected MCP server for changes to take effect.
- For manual login, close only the selected profile through its MCP browser_close tool first. With the user's request for interactive access, run `./scripts/start-browser.ps1 -Profile <id> -Visible`. Let the user sign in and close that window before resuming automation. Never collect passwords or authentication codes.

## Operate and verify

Playwright MCP starts Chrome on demand. Do not launch a separate Chrome instance for routine automation. Run `status <id>` through profiles.ps1 to check whether Chrome is running. Distinguish that result from MCP availability and site authentication. If a directory is in use, wait for the owner to release it. Do not kill unrelated processes or remove locks.

Use separate IDs for concurrent work. Keep browser data, screenshots and logs private. Do not open network debugging ports. Confirm the result on the site before reporting success. If a change has an uncertain outcome, inspect the target before retrying.
