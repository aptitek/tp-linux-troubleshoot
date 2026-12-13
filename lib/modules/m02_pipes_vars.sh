#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

deploy_m02() {
  local base log_file
  base="$(tp_root_path "${TEAM_BASE_DIR}/m02")"
  log_file="${base}/raw_events.log"
  tp_run_priv mkdir -p "${base}"

  local h_alpha="srv-alpha-${TEAM_TAG:0:2}"
  local h_beta="srv-beta-${TEAM_TAG:2:2}"
  local h_gamma="srv-gamma-${TEAM_TAG:4:2}"

  {
    local i
    for ((i = 1; i <= 7; i++)); do
      printf '2026-12-10T10:0%d:00Z LEVEL=ERROR HOST=%s CODE=E503 TAG=%s msg="timeout"\n' "$i" "$h_alpha" "${TEAM_TAG}"
    done
    for ((i = 1; i <= 4; i++)); do
      printf '2026-12-10T11:0%d:00Z LEVEL=ERROR HOST=%s CODE=E500 TAG=%s msg="crash"\n' "$i" "$h_beta" "${TEAM_TAG}"
    done
    for ((i = 1; i <= 3; i++)); do
      printf '2026-12-10T12:0%d:00Z LEVEL=ERROR HOST=%s CODE=E404 TAG=%s msg="missing"\n' "$i" "$h_gamma" "${TEAM_TAG}"
    done
    for ((i = 1; i <= 12; i++)); do
      printf '2026-12-10T13:%02d:00Z LEVEL=INFO  HOST=%s CODE=OK   TAG=%s msg="health"\n' "$i" "$h_alpha" "${TEAM_TAG}"
    done
    for ((i = 1; i <= 6; i++)); do
      printf '2026-12-10T14:%02d:00Z LEVEL=WARN  HOST=%s CODE=W201 TAG=%s msg="slow"\n' "$i" "$h_beta" "${TEAM_TAG}"
    done
  } | tp_run_priv tee "${log_file}" >/dev/null

  log_info "M02 prepare : journal brut disponible dans ${log_file}."
}

deploy_m02
