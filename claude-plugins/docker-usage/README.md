# docker-usage

A read-only Claude Code plugin for checking whether a Docker engine and its
running containers show recent activity. It is intended for servers accessed
through SSH, but also includes a PowerShell helper for Windows hosts.

## What it checks

The check:

- Confirms that the Docker CLI and engine are reachable.
- Reports when no containers are running.
- Takes two `docker stats --no-stream` snapshots, ten seconds apart by default.
- Checks the current CPU percentage and compares network I/O, block I/O, and
  process-count changes between the snapshots.
- Reports activity signals without stopping, restarting, inspecting, or removing
  containers.

A quiet sample means that no activity was observed during that interval. It does
not prove that a container is unused: request-driven services can be idle
between requests, and some workloads do not produce a strong signal in
`docker stats`.

## Install

From the local marketplace:

```text
/plugin marketplace add ~/.config/.dotfiles/claude-plugins
/plugin install docker-usage@dotfiles
```

On a server, install the marketplace checkout using the path or repository URL
available on that server.

## Use

Run the on-demand command:

```text
/docker-usage:check
```

The command selects the PowerShell helper on Windows and the Bash helper on
Linux and other POSIX hosts. The Bash helper is the preferred path for Linux
servers. It honors the active Docker context and `DOCKER_HOST`; it does not
contact any other context or change Docker state.

Run the helpers directly when a custom sample window is useful:

```bash
bash scripts/docker-usage.sh --interval 30 --cpu-threshold 0.5
```

```powershell
.\scripts\docker-usage.ps1 -IntervalSeconds 30 -CpuThreshold 0.5
```

The helpers return a report and use exit status zero for normal reports,
including an unavailable Docker engine. Invalid helper arguments return a
non-zero status.

## Requirements

- Bash helper: Bash, `awk`, and Docker CLI on the target server.
- PowerShell helper: PowerShell and Docker CLI on the target Windows host.
- A Docker context with permission to run `docker info`, `docker ps`, and
  `docker stats`.

No daemon socket is mounted by this plugin, and no background monitor or alert
service is installed.

## Security and privacy

The helpers invoke only read-only Docker commands. They do not send metrics to
an external service and do not persist container names, statistics, or logs.
Docker CLI output can still contain sensitive container names; treat command
output as operational data.

## Development note

The local development environment does not have Docker installed, so Docker
runtime testing is intentionally not performed here. Validate on a Docker host
by running the command and the helper directly.
