#!/usr/bin/env bash
set -euo pipefail

export TP_DEADLINE_HUMAN="dimanche 3 janvier 2027 a 23h59 (Europe/Paris)"
export TP_DEADLINE_ISO="2027-01-03 23:59:59"

log_info() {
  printf '[INFO] %s\n' "$1"
}

log_ok() {
  printf '[OK]   %s\n' "$1"
}

log_warn() {
  printf '[WARN] %s\n' "$1" >&2
}

log_err() {
  printf '[ERR]  %s\n' "$1" >&2
}

die() {
  log_err "$1"
  exit 1
}

tp_root_path() {
  local rel_path="$1"
  local root_prefix="${TP_ROOT:-}"
  printf '%s%s' "${root_prefix%/}" "$rel_path"
}

tp_is_sandboxed_root() {
  [[ -n "${TP_ROOT:-}" ]]
}

tp_run_priv() {
  if tp_is_sandboxed_root || [[ "${EUID}" -eq 0 ]]; then
    "$@"
    return $?
  fi
  if command -v sudo >/dev/null 2>&1; then
    sudo "$@"
    return $?
  fi
  die "Privilege administrateur requis pour executer : $*"
}

warn_snapshot() {
  printf '\n'
  log_warn "SECURITE VIRTUALBOX : Prenez un Snapshot de votre VM Elementary OS avant de deployer une panne !"
  log_warn "Dans VirtualBox : Machine -> Prendre un instantane (Snapshot)."
  printf '\n'
}

require_cmd() {
  local cmd_name="$1"
  local pkg_hint="${2:-$1}"
  if ! command -v "$cmd_name" >/dev/null 2>&1; then
    die "Commande requise introuvable : '$cmd_name'. Installez-la via : sudo apt update && sudo apt install -y $pkg_hint"
  fi
}

slugify() {
  local raw="$1"
  printf '%s' "$raw" |
    tr '[:upper:]' '[:lower:]' |
    sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//' |
    cut -c1-48
}
