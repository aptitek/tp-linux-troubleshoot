#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

deploy_m06() {
  local base log_dir log_file
  base="$(tp_root_path "${TEAM_BASE_DIR}/m06")"
  log_dir="$(tp_root_path "/var/log/${TEAM_LOG_APP}")"
  log_file="${log_dir}/app.log"

  tp_run_priv mkdir -p "${base}" "${log_dir}"

  {
    local i
    for ((i = 1; i <= 400; i++)); do
      printf '2026-12-10T08:00:%02dZ [DEBUG] worker=%s payload=verbose_noise_padding_line_%04d\n' "$((i % 60))" "${TEAM_LOG_APP}" "$i"
    done
    printf '2026-12-10T08:15:00Z [CRITICAL] worker=%s code=ERR_DISK_FLOOD_%s msg="Unbounded log growth detected"\n' "${TEAM_LOG_APP}" "${TEAM_TAG}"
    for ((i = 401; i <= 600; i++)); do
      printf '2026-12-10T08:16:%02dZ [DEBUG] worker=%s payload=verbose_noise_padding_line_%04d\n' "$((i % 60))" "${TEAM_LOG_APP}" "$i"
    done
  } | tp_run_priv tee "${log_file}" >/dev/null

  log_info "M06 prepare : journal verbeux dans ${log_file}. Configurez /etc/logrotate.d/${TEAM_LOG_APP}."
}

deploy_m06
