#!/usr/bin/env bash
set -euo pipefail

module_script_for_id() {
  local norm_id="$1"
  local script_dir="${TP_SCRIPT_DIR}"
  case "$norm_id" in
    M01) printf '%s/lib/modules/m01_fs_links.sh' "$script_dir" ;;
    M02) printf '%s/lib/modules/m02_pipes_vars.sh' "$script_dir" ;;
    M03) printf '%s/lib/modules/m03_processes.sh' "$script_dir" ;;
    M04) printf '%s/lib/modules/m04_users_pam.sh' "$script_dir" ;;
    M05) printf '%s/lib/modules/m05_web_nginx.sh' "$script_dir" ;;
    M06) printf '%s/lib/modules/m06_logs_rotate.sh' "$script_dir" ;;
    M07) printf '%s/lib/modules/m07_bash_cron.sh' "$script_dir" ;;
    M08) printf '%s/lib/modules/m08_systemd.sh' "$script_dir" ;;
    M09) printf '%s/lib/modules/m09_wayland_pipewire.sh' "$script_dir" ;;
    *) return 1 ;;
  esac
}

record_module_deployed() {
  local norm_id="$1"
  local state_dir
  state_dir="$(tp_root_path "/var/lib/tp-linux")"
  tp_run_priv mkdir -p "$state_dir"
  printf '%s\n' "${TEAM_TAG}" | tp_run_priv tee "${state_dir}/deployed_${norm_id}" >/dev/null
}

maybe_offer_ticket() {
  local norm_id="$1"
  local title cat_type
  title="$(catalog_field "$norm_id" 6)"
  cat_type="$(catalog_field "$norm_id" 5)"

  if [[ "${TP_NO_PROMPT:-0}" == "1" || ! -t 0 ]]; then
    log_info "Pensez a creer votre ticket : ./tp-cli new-issue --module ${norm_id} --type ${cat_type} \"Diagnostic ${norm_id}\""
    return 0
  fi

  local answer
  read -r -p "Voulez-vous creer immediatement un premier ticket dans issues/ pour ${norm_id} ? [o/N] " answer
  if [[ "$answer" =~ ^[oOyY]$ ]]; then
    cmd_new_issue --module "$norm_id" --type "$cat_type" --severity "high" "${title}"
  fi
}

cmd_deploy() {
  validate_team_file
  derive_team_env

  local raw_id="${1:-}"
  [[ -n "$raw_id" ]] || die "Usage : ./tp-cli deploy <M01..M09>"

  local norm_id mod_script
  norm_id="$(catalog_normalize_id "$raw_id")"
  catalog_exists "$norm_id" || die "Module inconnu : '$raw_id'. Lancez ./tp-cli list pour voir les 9 modules."

  mod_script="$(module_script_for_id "$norm_id")"
  [[ -f "$mod_script" ]] || die "Script de module introuvable : $mod_script"

  if [[ "${TP_NO_PROMPT:-0}" != "1" ]]; then
    warn_snapshot
  fi

  log_info "Deploiement du module ${norm_id} (graine equipe : ${TEAM_TAG})..."
  bash "$mod_script"
  record_module_deployed "$norm_id"
  log_ok "Module ${norm_id} deploye avec succes."
  maybe_offer_ticket "$norm_id"
}
