#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

deploy_m03() {
  local base runaway_script keeper_script
  base="$(tp_root_path "${TEAM_BASE_DIR}/m03")"
  runaway_script="${base}/runaway_${TEAM_TAG}.sh"
  keeper_script="${base}/worker_keep_${TEAM_TAG}.sh"

  tp_run_priv mkdir -p "${base}"

  cat <<'EOF' | tp_run_priv tee "${runaway_script}" >/dev/null
#!/usr/bin/env bash
set -euo pipefail
log_file="$1"
while true; do
  printf '%s [RUNAWAY] busy tick\n' "$(date -u '+%H:%M:%S')" >>"$log_file"
  sleep 2
done
EOF

  cat <<'EOF' | tp_run_priv tee "${keeper_script}" >/dev/null
#!/usr/bin/env bash
set -euo pipefail
while true; do
  sleep 5
done
EOF

  tp_run_priv chmod 0755 "${runaway_script}" "${keeper_script}"

  if tp_is_sandboxed_root; then
    printf '999999\n' >"${base}/runaway.pid"
    printf '999998\n' >"${base}/keeper.pid"
  else
    tp_run_priv touch "${base}/runaway.log"
    tp_run_priv chmod 0666 "${base}/runaway.log"
    nohup bash "${runaway_script}" "${base}/runaway.log" >/dev/null 2>&1 &
    printf '%s\n' "$!" | tp_run_priv tee "${base}/runaway.pid" >/dev/null
    nohup nice -n 0 bash "${keeper_script}" >/dev/null 2>&1 &
    printf '%s\n' "$!" | tp_run_priv tee "${base}/keeper.pid" >/dev/null
  fi

  log_info "M03 prepare dans ${base} (processus fou + worker legitime a diagnostiquer)."
}

deploy_m03
