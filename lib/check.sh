#!/usr/bin/env bash
set -euo pipefail

check_binary_path() {
  printf '%s/bin/tp-check' "${TP_SCRIPT_DIR}"
}

ensure_check_binary() {
  local bin_path
  bin_path="$(check_binary_path)"
  if [[ -x "$bin_path" ]]; then
    return 0
  fi

  local src_c="${TP_SCRIPT_DIR}/teacher/checker/tp-check.c"
  if [[ -f "$src_c" ]] && command -v gcc >/dev/null 2>&1; then
    mkdir -p "${TP_SCRIPT_DIR}/bin"
    gcc -std=gnu11 -O2 -s -Wall -Wextra -o "$bin_path" "$src_c"
    return 0
  fi

  return 1
}

check_binary_available() {
  ensure_check_binary
}

run_check_json() {
  local bin_path
  bin_path="$(check_binary_path)"
  "$bin_path" --seed "$TEAM_SEED" --json
}

cmd_check() {
  validate_team_file
  derive_team_env

  if ! ensure_check_binary; then
    die "Moteur de verification bin/tp-check introuvable ou non executable."
  fi

  local bin_path target_mod
  bin_path="$(check_binary_path)"
  target_mod="${1:-}"

  if [[ -n "$target_mod" ]]; then
    local norm_id
    norm_id="$(catalog_normalize_id "$target_mod")"
    catalog_exists "$norm_id" || die "Module inconnu : '$target_mod'."
    "$bin_path" --seed "$TEAM_SEED" --module "$norm_id"
  else
    "$bin_path" --seed "$TEAM_SEED"
  fi
}
