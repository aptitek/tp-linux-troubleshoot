#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

ensure_team_accounts() {
  if tp_is_sandboxed_root; then
    return 0
  fi
  if ! getent group "${TEAM_GROUP}" >/dev/null 2>&1; then
    tp_run_priv groupadd "${TEAM_GROUP}"
  fi
  if ! id -u "${TEAM_USER}" >/dev/null 2>&1; then
    tp_run_priv useradd -m -s /bin/bash -G "${TEAM_GROUP}" "${TEAM_USER}"
  fi
}

deploy_m04() {
  local base pam_dir pam_file
  base="$(tp_root_path "${TEAM_BASE_DIR}/m04")"
  pam_dir="$(tp_root_path "/etc/pam.d")"
  pam_file="${pam_dir}/tp-gate-${TEAM_TAG}"

  ensure_team_accounts
  tp_run_priv mkdir -p "${base}/shared_drop" "${base}/bin" "${base}/secrets" "${pam_dir}"

  printf '#!/usr/bin/env bash\nset -euo pipefail\necho "helper %s"\n' "${TEAM_TAG}" |
    tp_run_priv tee "${base}/bin/helper_tool" >/dev/null
  printf 'SECRET_KEY=vault_%s\n' "${TEAM_TAG}" |
    tp_run_priv tee "${base}/secrets/vault.key" >/dev/null

  tp_run_priv chmod 0777 "${base}/shared_drop"
  tp_run_priv chmod 4755 "${base}/bin/helper_tool"
  tp_run_priv chmod 0644 "${base}/secrets/vault.key"

  if ! tp_is_sandboxed_root; then
    tp_run_priv chgrp -R "${TEAM_GROUP}" "${base}/shared_drop" "${base}/secrets"
  fi

  cat <<EOF | tp_run_priv tee "${pam_file}" >/dev/null
#%PAM-1.0
# Service PAM dedie au TP (equipe ${TEAM_TAG}) — NE PAS modifier common-auth
auth requisite pam_deny.so
auth sufficient pam_unix.so
account required pam_permit.so
session required pam_unix.so
EOF

  log_info "M04 prepare : droits dans ${base} et politique PAM dans ${pam_file}."
}

deploy_m04
