#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

deploy_m09() {
  local base env_d user_systemd
  base="$(tp_root_path "${TEAM_BASE_DIR}/m09")"
  env_d="$(tp_root_path "${HOME}/.config/environment.d")"
  user_systemd="$(tp_root_path "${HOME}/.config/systemd/user")"

  tp_run_priv mkdir -p "${base}"
  mkdir -p "${env_d}" "${user_systemd}"

  cat <<EOF >"${env_d}/99-tp-wayland-${TEAM_TAG}.conf"
# Configuration session utilisateur corrompue (TP M09)
# TTY et terminal restent pleinement operationnels.
WAYLAND_DISPLAY=wayland-broken-${TEAM_TAG}
XDG_RUNTIME_DIR=/tmp/invalid-runtime-${TEAM_TAG}
EOF

  ln -sfn /dev/null "${user_systemd}/tp-pipewire-bridge-${TEAM_TAG}.service"

  cat <<EOF >"${user_systemd}/tp-pipewire-bridge-${TEAM_TAG}.service.broken"
[Unit]
Description=TP PipeWire User Session Bridge (${TEAM_TAG})
After=pipewire.socket

[Service]
Type=oneshot
Environment=XDG_RUNTIME_DIR=/tmp/invalid-runtime-${TEAM_TAG}
ExecStart=/usr/bin/env sh -c 'echo PIPEWIRE_OK_${TEAM_TAG}'

[Install]
WantedBy=default.target
EOF

  log_info "M09 prepare (sans impacter les TTY/terminaux)."
  log_info "Inspectez ${env_d}/99-tp-wayland-${TEAM_TAG}.conf et systemctl --user (tp-pipewire-bridge-${TEAM_TAG}.service)."
}

deploy_m09
