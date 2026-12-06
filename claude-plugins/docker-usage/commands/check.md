---
description: Check whether running Docker containers show recent activity without changing them
argument-hint: ""
allowed-tools: Bash
---

Run the plugin's read-only Docker activity helper and interpret its report.

!`case "$(uname -s 2>/dev/null)" in MINGW*|MSYS*|CYGWIN*) pwsh -NoProfile -File "${CLAUDE_PLUGIN_ROOT}/scripts/docker-usage.ps1" ;; *) bash "${CLAUDE_PLUGIN_ROOT}/scripts/docker-usage.sh" ;; esac`

Report the result concisely. Distinguish these states:

- Docker is unavailable or unreachable.
- Docker is reachable but no containers are running.
- One or more containers showed activity during the sample window.
- No activity was observed during the sample window.

Treat "no activity observed" as a limited observation, not proof that a service is unused. Mention the sampling interval, the signals observed, and any limitations. Do not stop, restart, inspect interactively, or remove containers as part of this command.
