#!/usr/bin/env bash
set -euo pipefail

# Format: ID|SHORT_NAME|STARS|POINTS|CATEGORY|TITLE
readonly -a TP_MODULES=(
  "M01|fs-links|⭐|1.5|incident|Commandes de base, Arborescence & Liens symboliques"
  "M02|pipes-vars|⭐⭐|3.0|automation|Ligne de commande avancee, Pipes, Variables & Nested Commands"
  "M03|processes|⭐⭐|3.0|performance|Gestion des Processus (fuites, CPU, zombies)"
  "M04|users-pam|⭐⭐⭐|4.5|security-pam|Utilisateurs, Permissions avancees & /etc/pam.d/"
  "M05|web-nginx|⭐⭐|3.0|build-deployment|Construction : Service Web Nginx & VirtualHost"
  "M06|logs-rotate|⭐⭐|3.0|incident|Analyse de Logs (journalctl, /var/log) & Logrotate"
  "M07|bash-cron|⭐⭐|3.0|automation|Scripting Bash defensif & Automatisation Cron"
  "M08|systemd|⭐⭐⭐|4.5|incident|Systemd severe : Unite critique defaillante"
  "M09|wayland-pipewire|⭐⭐⭐|4.5|incident|Session Graphique & Audio : Wayland & PipeWire"
)

catalog_normalize_id() {
  local raw="$1"
  printf '%s' "$raw" | tr '[:lower:]' '[:upper:]' | cut -d'-' -f1
}

catalog_lookup_line() {
  local norm_id
  norm_id="$(catalog_normalize_id "$1")"
  local entry
  for entry in "${TP_MODULES[@]}"; do
    if [[ "${entry%%|*}" == "$norm_id" ]]; then
      printf '%s\n' "$entry"
      return 0
    fi
  done
  return 1
}

catalog_exists() {
  catalog_lookup_line "$1" >/dev/null 2>&1
}

catalog_field() {
  local mod_id="$1"
  local field_idx="$2"
  local line
  line="$(catalog_lookup_line "$mod_id")" || return 1
  printf '%s' "$line" | cut -d'|' -f"$field_idx"
}

catalog_full_slug() {
  local mod_id="$1"
  local norm_id short_name
  norm_id="$(catalog_field "$mod_id" 1)" || return 1
  short_name="$(catalog_field "$mod_id" 2)" || return 1
  printf '%s-%s' "$norm_id" "$short_name"
}

module_state_label() {
  local norm_id="$1"
  local marker
  marker="$(tp_root_path "/var/lib/tp-linux/deployed_${norm_id}")"
  if [[ -f "$marker" ]]; then
    printf 'deploye'
  else
    printf 'non-deploye'
  fi
}

cmd_list() {
  printf '%-6s %-18s %-6s %-6s %-13s %s\n' "ID" "MODULE" "DIFF" "PTS" "ETAT" "TITRE"
  printf '%s\n' "------------------------------------------------------------------------------------------------"
  local entry id short stars pts title state
  for entry in "${TP_MODULES[@]}"; do
    IFS='|' read -r id short stars pts _ title <<<"$entry"
    state="$(module_state_label "$id")"
    printf '%-6s %-18s %-6s %-6s %-13s %s\n' "$id" "${id}-${short}" "$stars" "$pts" "$state" "$title"
  done
  printf '%s\n' "------------------------------------------------------------------------------------------------"
  printf 'Total catalogue : 30.0 points (note plafonnee ou bonus > 20/20 selon bareme de SUJET.md)\n'
  printf 'Date limite de rendu : %s\n' "$TP_DEADLINE_HUMAN"
}
