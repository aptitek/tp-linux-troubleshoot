#!/usr/bin/env bash
set -euo pipefail

source "${TP_SCRIPT_DIR}/lib/common.sh"

deploy_m05() {
  local web_root
  web_root="$(tp_root_path "/var/www/tp-${TEAM_TAG}")"

  tp_run_priv mkdir -p "${web_root}"
  cat <<EOF | tp_run_priv tee "${web_root}/index.html" >/dev/null
<!DOCTYPE html>
<html lang="fr">
<head><meta charset="utf-8"><title>TP Linux ${TEAM_TAG}</title></head>
<body>
  <h1>Service Web TP Linux — Equipe ${TEAM_TAG}</h1>
  <p>Port attendu : ${TEAM_PORT}</p>
</body>
</html>
EOF

  tp_run_priv chmod 0777 "${web_root}"
  tp_run_priv chmod 0666 "${web_root}/index.html"

  log_info "M05 (Construction) prepare : racine web ${web_root} (droits trop permissifs), port attendu ${TEAM_PORT}."
  log_info "Installez/configurez Nginx avec un VirtualHost dans /etc/nginx/sites-available/tp-${TEAM_TAG}.conf."
}

deploy_m05
