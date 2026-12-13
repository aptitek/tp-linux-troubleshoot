#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

deploy_m01() {
  local base
  base="$(tp_root_path "${TEAM_BASE_DIR}/m01")"

  tp_run_priv mkdir -p "${base}/releases/v1" "${base}/releases/v2" "${base}/staging" "${base}/archive"

  printf 'VERSION=1.0-deprecated\n' | tp_run_priv tee "${base}/releases/v1/app.conf" >/dev/null
  printf 'VERSION=2.0-%s\nMODE=production\n' "${TEAM_TAG}" | tp_run_priv tee "${base}/releases/v2/app.conf" >/dev/null

  tp_run_priv ln -sfn "releases/v99-missing" "${base}/current"
  tp_run_priv ln -sfn "/nonexistent/legacy/app.conf" "${base}/etc_link"

  printf 'stale temp 1\n' | tp_run_priv tee "${base}/staging/orphan_1.tmp" >/dev/null
  printf 'stale temp 2\n' | tp_run_priv tee "${base}/staging/orphan_2.tmp" >/dev/null
  printf 'KEEP=true\nTEAM=%s\n' "${TEAM_TAG}" | tp_run_priv tee "${base}/staging/keep.conf" >/dev/null

  log_info "M01 prepare dans ${base} (symlinks casses + fichiers temporaires a nettoyer)."
}

deploy_m01
