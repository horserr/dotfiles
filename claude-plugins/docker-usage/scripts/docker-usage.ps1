#!/usr/bin/env pwsh
# Read-only Docker activity sampler for PowerShell.
# Exit status is zero for a completed report, including unavailable Docker.

[CmdletBinding()]
param(
    [ValidateRange(1, 86400)]
    [int]$IntervalSeconds = 10,

    [ValidateRange(0, 100000)]
    [double]$CpuThreshold = 0.5
)

function Show-Usage {
    @'
Usage: docker-usage.ps1 [-IntervalSeconds SECONDS] [-CpuThreshold PERCENT]

Take two read-only docker stats snapshots and compare CPU, network I/O,
block I/O, and process-count changes. A quiet sample does not prove that a
service is unused.
'@
}

function ConvertTo-Bytes {
    param([AllowNull()][string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return [int64]0
    }

    $clean = $Value.Trim().Replace(',', '')
    $match = [regex]::Match($clean, '^(?<number>[0-9]+(?:\.[0-9]+)?)\s*(?<unit>[A-Za-z]+)?$')
    if (-not $match.Success) {
        return [int64]0
    }

    $number = [double]::Parse($match.Groups['number'].Value, [Globalization.CultureInfo]::InvariantCulture)
    $unit = $match.Groups['unit'].Value.ToLowerInvariant()
    $factor = switch ($unit) {
        '' { 1 }
        'b' { 1 }
        'kb' { 1000 }
        'mb' { 1000000 }
        'gb' { 1000000000 }
        'tb' { 1000000000000 }
        'kib' { 1024 }
        'mib' { 1048576 }
        'gib' { 1073741824 }
        'tib' { 1099511627776 }
        default { 1 }
    }

    return [int64][math]::Round($number * $factor)
}

function Get-IoTotal {
    param([AllowNull()][string]$Value)

    $total = [int64]0
    foreach ($part in ($Value -split '/')) {
        $total += ConvertTo-Bytes $part
    }
    return $total
}

function ConvertTo-CpuPercent {
    param([AllowNull()][string]$Value)

    $clean = ($Value -replace '%', '').Trim()
    $parsed = [double]0
    if ([double]::TryParse($clean, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$parsed)) {
        return $parsed
    }
    return [double]0
}

function Format-Delta {
    param([int64]$Value)

    if ($Value -gt 0) { return "+$Value B" }
    return "$Value B"
}

function Get-DockerStatsSnapshot {
    $snapshot = @{}
    $format = '{{.ID}}|{{.Name}}|{{.CPUPerc}}|{{.NetIO}}|{{.BlockIO}}|{{.PIDs}}'
    $lines = @(docker stats --no-stream --format $format 2>$null)
    if ($LASTEXITCODE -ne 0) {
        throw 'docker stats failed'
    }

    foreach ($line in $lines) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $fields = $line -split '\|', 6
        if ($fields.Count -lt 6) { continue }

        $snapshot[$fields[0]] = [pscustomobject]@{
            Name = $fields[1]
            Cpu = ConvertTo-CpuPercent $fields[2]
            Net = Get-IoTotal $fields[3]
            Block = Get-IoTotal $fields[4]
            Pids = [int]($fields[5] -as [int])
        }
    }
    return $snapshot
}

Write-Output 'Docker usage check (read-only)'
Write-Output "Sample interval: ${IntervalSeconds}s; CPU activity threshold: ${CpuThreshold}%"

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Output 'Engine: unavailable (docker is not installed or not on PATH)'
    exit 0
}

$null = docker info 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Output 'Engine: unavailable or unreachable'
    Write-Output 'No container activity verdict can be made. Check the Docker service, socket, and active context.'
    exit 0
}

$containerIds = @(docker ps -q 2>$null)
if ($LASTEXITCODE -ne 0) {
    Write-Output 'Engine: reachable, but the running-container list could not be read'
    exit 0
}

if ($containerIds.Count -eq 0 -or [string]::IsNullOrWhiteSpace(($containerIds -join ''))) {
    Write-Output 'Engine: reachable'
    Write-Output 'Running containers: 0'
    Write-Output 'Verdict: Docker is running, but no containers are currently running.'
    exit 0
}

try {
    $first = Get-DockerStatsSnapshot
} catch {
    Write-Output 'Engine: reachable, but Docker stats could not be collected'
    Write-Output 'No activity verdict can be made. The Docker context may have changed or stats may be unavailable.'
    exit 0
}

Start-Sleep -Seconds $IntervalSeconds

try {
    $second = Get-DockerStatsSnapshot
} catch {
    Write-Output 'Engine: reachable, but the second Docker stats snapshot failed'
    Write-Output 'No activity verdict can be made.'
    exit 0
}

$activeCount = 0
Write-Output 'Engine: reachable'
Write-Output 'Container activity (second snapshot compared with first):'
'{0,-12} {1,-24} {2,-9} {3,-16} {4,-16} {5,-8} {6}' -f 'ID', 'NAME', 'CPU', 'NET DELTA', 'BLOCK DELTA', 'PIDS', 'SIGNALS'
'{0,-12} {1,-24} {2,-9} {3,-16} {4,-16} {5,-8} {6}' -f ('-' * 12), ('-' * 24), ('-' * 9), ('-' * 16), ('-' * 16), ('-' * 8), ('-' * 7)

foreach ($id in $second.Keys) {
    $current = $second[$id]
    $baseline = $first[$id]
    if ($null -eq $baseline) {
        $baseline = [pscustomobject]@{ Cpu = 0; Net = 0; Block = 0; Pids = 0 }
    }

    $netDelta = [int64]$current.Net - [int64]$baseline.Net
    $blockDelta = [int64]$current.Block - [int64]$baseline.Block
    $signals = [System.Collections.Generic.List[string]]::new()
    if ($current.Cpu -ge $CpuThreshold) { $signals.Add('cpu') }
    if ($netDelta -gt 0) { $signals.Add('network') }
    if ($blockDelta -gt 0) { $signals.Add('block-io') }
    if ($current.Pids -ne $baseline.Pids) { $signals.Add('pids') }

    if ($signals.Count -gt 0) {
        $activeCount++
        $signalText = $signals -join ', '
    } else {
        $signalText = 'none observed'
    }

    '{0,-12} {1,-24} {2,-9:N2} {3,-16} {4,-16} {5,-8} {6}' -f `
        $id.Substring(0, [Math]::Min(12, $id.Length)),
        $current.Name.Substring(0, [Math]::Min(24, $current.Name.Length)),
        $current.Cpu,
        (Format-Delta $netDelta),
        (Format-Delta $blockDelta),
        $current.Pids,
        $signalText
}

Write-Output "Running containers sampled: $($second.Count)"
Write-Output "Containers with activity signals: $activeCount"
if ($activeCount -gt 0) {
    Write-Output 'Verdict: activity was observed during the sample window.'
} else {
    Write-Output 'Verdict: no activity was observed during the sample window. This does not prove that the containers are unused; request-driven services may be idle between requests.'
}
