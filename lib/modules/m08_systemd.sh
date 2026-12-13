#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

deploy_m08() {
  local base env_dir unit_dir worker
  base="$(tp_root_path "${TEAM_BASE_DIR}/m08")"
  env_dir="$(tp_root_path "/etc/default")"
  unit_dir="$(tp_root_path "/etc/systemd/system")"
  worker="${base}/worker.sh"

  tp_run_priv mkdir -p "${base}" "${env_dir}" "${unit_dir}"

  cat <<EOF | tp_run_priv tee "${worker}" >/dev/null
#!/usr/bin/env bash
set -euo pipefail
: "\${TP_TOKEN:?TP_TOKEN non defini}"
printf 'READY:%s:%s\n' "${TEAM_TAG}" "\${TP_TOKEN}" >"${TEAM_BASE_DIR}/m08/status.out"
while true; do
  sleep 30
done
EOF
  tp_run_priv chmod 0755 "${worker}"

  printf 'TP_TOKEN=valid_%s\n' "${TEAM_TAG}" | tp_run_priv tee "${env_dir}/${TEAM_SVC}" >/dev/null

  cat <<EOF | tp_run_priv tee "${unit_dir}/${TEAM_SVC}.service" >/dev/null
[Unit]
Description=TP Linux Critical Worker (${TEAM_TAG})
Requires=nonexistent-phantom.target
After=nonexistent-phantom.target

[Service]
Type=simple
User=nobody_missing_user
EnvironmentFile=/etc/default/wrong-env-file
ExecStart=/opt/tp-linux/wrong-path/worker.sh
Restart=no

[Install]
WantedBy=multi-user.target
EOF

  if ! tp_is_sandboxed_root && command -v systemctl >/dev/null 2>&1; then
    tp_run_priv systemctl daemon-reload || true
  fi

  log_info "M08 prepare : unite defaillante ${unit_dir}/${TEAM_SVC}.service et worker ${worker}."
}

deploy_m08
