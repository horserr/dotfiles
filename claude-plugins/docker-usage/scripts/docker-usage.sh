#!/usr/bin/env bash
# Read-only Docker activity sampler.
# Exit status is zero for a completed report, including unavailable Docker.

set -euo pipefail

interval=10
cpu_threshold=0.5

usage() {
  cat <<'EOF'
Usage: docker-usage.sh [--interval SECONDS] [--cpu-threshold PERCENT]

Take two read-only `docker stats` snapshots and compare CPU, network I/O,
block I/O, and process-count changes. A quiet sample does not prove that a
service is unused.
EOF
}

fail_usage() {
  printf 'error: %s\n\n' "$1" >&2
  usage >&2
  exit 64
}

while (($# > 0)); do
  case "$1" in
    --interval)
      (($# >= 2)) || fail_usage '--interval requires a value'
      [[ "$2" =~ ^[1-9][0-9]*$ ]] || fail_usage '--interval must be a positive integer'
      ((10#$2 <= 86400)) || fail_usage '--interval must not exceed 86400 seconds'
      interval=$2
      shift 2
      ;;
    --cpu-threshold)
      (($# >= 2)) || fail_usage '--cpu-threshold requires a value'
      [[ "$2" =~ ^[0-9]+([.][0-9]+)?$ ]] || fail_usage '--cpu-threshold must be a non-negative number'
      cpu_threshold=$2
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      fail_usage "unknown option: $1"
      ;;
  esac
done

if ! command -v awk >/dev/null 2>&1; then
  printf 'Docker usage check (read-only)\n'
  printf 'Engine: unavailable for this helper because awk is required\n'
  exit 0
fi

if ! awk -v value="$cpu_threshold" 'BEGIN { exit !((value + 0) <= 100000) }'; then
  fail_usage '--cpu-threshold must not exceed 100000'
fi

printf 'Docker usage check (read-only)\n'
printf 'Sample interval: %ss; CPU activity threshold: %s%%\n' "$interval" "$cpu_threshold"

if ! command -v docker >/dev/null 2>&1; then
  printf 'Engine: unavailable (docker is not installed or not on PATH)\n'
  exit 0
fi

if ! docker info >/dev/null 2>&1; then
  printf 'Engine: unavailable or unreachable\n'
  printf 'No container activity verdict can be made. Check the Docker service, socket, and active context.\n'
  exit 0
fi

if ! container_ids=$(docker ps -q 2>/dev/null); then
  printf 'Engine: reachable, but the running-container list could not be read\n'
  exit 0
fi

if [[ -z "$container_ids" ]]; then
  printf 'Engine: reachable\n'
  printf 'Running containers: 0\n'
  printf 'Verdict: Docker is running, but no containers are currently running.\n'
  exit 0
fi

# Convert a Docker stats byte value such as 1.2MB or 42kB to an integer.
to_bytes() {
  local value=${1//,/}
  local number unit factor

  value=${value//[[:space:]]/}
  if [[ "$value" =~ ^([0-9]+([.][0-9]+)?)([A-Za-z]+)?$ ]]; then
    number=${BASH_REMATCH[1]}
    unit=${BASH_REMATCH[3]:-B}
  else
    printf '0\n'
    return
  fi

  case "${unit,,}" in
    b) factor=1 ;;
    kb) factor=1000 ;;
    mb) factor=1000000 ;;
    gb) factor=1000000000 ;;
    tb) factor=1000000000000 ;;
    kib) factor=1024 ;;
    mib) factor=1048576 ;;
    gib) factor=1073741824 ;;
    tib) factor=1099511627776 ;;
    *) factor=1 ;;
  esac

  awk -v number="$number" -v factor="$factor" 'BEGIN { printf "%.0f\n", number * factor }'
}

# Sum both sides of Docker's "read / written" representation.
io_total() {
  local value=$1
  local part part_bytes total=0
  local -a parts

  IFS='/' read -r -a parts <<< "$value"
  for part in "${parts[@]}"; do
    part_bytes=$(to_bytes "$part")
    total=$((total + part_bytes))
  done
  printf '%s\n' "$total"
}

cpu_value() {
  local value=${1%\%}
  awk -v value="$value" 'BEGIN { printf "%.4f\n", value + 0 }'
}

format_delta() {
  local value=$1
  if ((value > 0)); then
    printf '+%s B' "$value"
  elif ((value < 0)); then
    printf '%s B' "$value"
  else
    printf '0 B'
  fi
}

declare -A first_name first_cpu first_net first_block first_pids

declare -A second_name second_cpu second_net second_block second_pids

collect_snapshot() {
  local target=$1
  local line id name cpu net block pids
  local stats_format='{{.ID}}\t{{.Name}}\t{{.CPUPerc}}\t{{.NetIO}}\t{{.BlockIO}}\t{{.PIDs}}'
  local stats

  if ! stats=$(docker stats --no-stream --format "$stats_format" 2>/dev/null); then
    return 1
  fi

  while IFS=$'\t' read -r id name cpu net block pids; do
    [[ -n "$id" ]] || continue
    if [[ "$target" == first ]]; then
      first_name["$id"]="$name"
      first_cpu["$id"]="$(cpu_value "$cpu")"
      first_net["$id"]="$(io_total "$net")"
      first_block["$id"]="$(io_total "$block")"
      first_pids["$id"]="${pids:-0}"
    else
      second_name["$id"]="$name"
      second_cpu["$id"]="$(cpu_value "$cpu")"
      second_net["$id"]="$(io_total "$net")"
      second_block["$id"]="$(io_total "$block")"
      second_pids["$id"]="${pids:-0}"
    fi
  done <<< "$stats"
}

if ! collect_snapshot first; then
  printf 'Engine: reachable, but Docker stats could not be collected\n'
  printf 'No activity verdict can be made. The Docker context may have changed or stats may be unavailable.\n'
  exit 0
fi

sleep "$interval"

if ! collect_snapshot second; then
  printf 'Engine: reachable, but the second Docker stats snapshot failed\n'
  printf 'No activity verdict can be made.\n'
  exit 0
fi

active_count=0
seen_count=0
printf 'Engine: reachable\n'
printf 'Container activity (second snapshot compared with first):\n'
printf '%-12s %-24s %-9s %-16s %-16s %-8s %s\n' 'ID' 'NAME' 'CPU' 'NET DELTA' 'BLOCK DELTA' 'PIDS' 'SIGNALS'
printf '%-12s %-24s %-9s %-16s %-16s %-8s %s\n' '------------' '------------------------' '---------' '----------------' '----------------' '--------' '-------'

for id in "${!second_name[@]}"; do
  seen_count=$((seen_count + 1))
  name=${second_name[$id]}
  cpu=${second_cpu[$id]}
  net_delta=$((second_net[$id] - ${first_net[$id]:-0}))
  block_delta=$((second_block[$id] - ${first_block[$id]:-0}))
  pids=${second_pids[$id]}
  first_pid_count=${first_pids[$id]:-0}
  signals=()

  if awk -v value="$cpu" -v threshold="$cpu_threshold" 'BEGIN { exit !((value + 0) >= (threshold + 0)) }'; then
    signals+=("cpu")
  fi
  if ((net_delta > 0)); then
    signals+=("network")
  fi
  if ((block_delta > 0)); then
    signals+=("block-io")
  fi
  if [[ "$pids" != "$first_pid_count" ]]; then
    signals+=("pids")
  fi

  if ((${#signals[@]} > 0)); then
    active_count=$((active_count + 1))
    signal_text=$(IFS=', '; printf '%s' "${signals[*]}")
  else
    signal_text='none observed'
  fi

  printf '%-12s %-24s %-9s %-16s %-16s %-8s %s\n' \
    "${id:0:12}" "${name:0:24}" "${cpu}%" "$(format_delta "$net_delta")" \
    "$(format_delta "$block_delta")" "$pids" "$signal_text"
done

printf 'Running containers sampled: %s\n' "$seen_count"
printf 'Containers with activity signals: %s\n' "$active_count"
if ((active_count > 0)); then
  printf 'Verdict: activity was observed during the sample window.\n'
else
  printf 'Verdict: no activity was observed during the sample window. This does not prove that the containers are unused; request-driven services may be idle between requests.\n'
fi
