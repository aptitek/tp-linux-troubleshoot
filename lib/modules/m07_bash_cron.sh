#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

deploy_m07() {
  local base
  base="$(tp_root_path "${TEAM_BASE_DIR}/m07")"

  tp_run_priv mkdir -p "${base}/source_data" "${base}/backups"
  printf 'APP_ENV=prod\nTEAM=%s\n' "${TEAM_TAG}" | tp_run_priv tee "${base}/source_data/config.ini" >/dev/null
  printf 'STATE=ok-%s\n' "${TEAM_TAG}" | tp_run_priv tee "${base}/source_data/state.dat" >/dev/null

  log_info "M07 prepare dans ${base}."
  log_info "Creez le script defensif ${TEAM_BASE_DIR}/m07/${TEAM_CRON_TAG}.sh et sa tache /etc/cron.d/${TEAM_CRON_TAG}."
}

deploy_m07
