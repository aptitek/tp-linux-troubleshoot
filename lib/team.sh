#!/usr/bin/env bash
set -euo pipefail

team_file_path() {
  printf '%s/TEAM.yml' "${TP_WORKDIR:-.}"
}

is_placeholder_value() {
  local val
  val="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
  case "$val" in
    "" | "nom" | "prenom" | "dupont" | "jean" | "exemple" | "example" | "user" | "github" | "todo" | "tbd" | "change-me" | "votre-pseudo" | "mon-pseudo")
      return 0
      ;;
  esac
  if [[ "$val" == *"<"* || "$val" == *">"* || "$val" == *"placeholder"* ]]; then
    return 0
  fi
  return 1
}

parse_team_members() {
  local team_file="$1"
  awk '
    /^[[:space:]]*-[[:space:]]*nom:/ {
      sub(/^[[:space:]]*-[[:space:]]*nom:[[:space:]]*/, ""); gsub(/^"|"$|^\x27|\x27$/, ""); nom=$0; next
    }
    /^[[:space:]]*prenom:/ {
      sub(/^[[:space:]]*prenom:[[:space:]]*/, ""); gsub(/^"|"$|^\x27|\x27$/, ""); prenom=$0; next
    }
    /^[[:space:]]*github:/ {
      sub(/^[[:space:]]*github:[[:space:]]*/, ""); gsub(/^"|"$|^\x27|\x27$/, ""); gsub(/^@/, ""); gh=$0;
      printf "%s|%s|%s\n", nom, prenom, gh;
      nom=""; prenom=""; gh=""
    }
  ' "$team_file"
}

validate_member_fields() {
  local nom="$1"
  local prenom="$2"
  local github="$3"
  local idx="$4"

  if is_placeholder_value "$nom" || is_placeholder_value "$prenom" || is_placeholder_value "$github"; then
    die "TEAM.yml invalide (membre #$idx) : valeurs vides ou d'exemple refusees."
  fi
  if [[ ! "$nom" =~ ^[A-Z][A-Z[:space:]\'-]{1,40}$ ]]; then
    die "TEAM.yml invalide (membre #$idx) : le NOM ('$nom') doit etre en MAJUSCULES (ex: MARTIN)."
  fi
  if [[ ! "$github" =~ ^[A-Za-z0-9]([A-Za-z0-9-]{0,37}[A-Za-z0-9])?$ ]]; then
    die "TEAM.yml invalide (membre #$idx) : pseudo GitHub invalide ('$github')."
  fi
}

validate_team_file() {
  local team_file
  team_file="$(team_file_path)"
  if [[ ! -f "$team_file" ]]; then
    die "Fichier TEAM.yml introuvable. Lancez d'abord : ./tp-cli init-team"
  fi

  local count=0
  local nom prenom github
  while IFS='|' read -r nom prenom github; do
    [[ -z "$nom$prenom$github" ]] && continue
    count=$((count + 1))
    validate_member_fields "$nom" "$prenom" "$github" "$count"
  done < <(parse_team_members "$team_file")

  if [[ "$count" -lt 1 ]]; then
    die "TEAM.yml invalide : au moins 1 membre est requis."
  fi
  if [[ "$count" -gt 3 ]]; then
    die "TEAM.yml invalide : 3 membres MAXIMUM par groupe ($count detectes)."
  fi
}

derive_team_env() {
  validate_team_file
  local team_file canonical hash_hex port_hex port_dec
  team_file="$(team_file_path)"
  canonical="$(parse_team_members "$team_file" | tr '[:upper:]' '[:lower:]' | LC_ALL=C sort | paste -sd ';' -)"
  hash_hex="$(printf '%s' "$canonical" | sha256sum | awk '{print $1}')"

  export TEAM_SEED="$hash_hex"
  export TEAM_TAG="${hash_hex:0:6}"
  port_hex="${hash_hex:0:4}"
  port_dec=$((16#${port_hex}))
  export TEAM_PORT=$((8100 + (port_dec % 800)))
  export TEAM_USER="tpops_${TEAM_TAG:0:4}"
  export TEAM_GROUP="tpaudit_${TEAM_TAG:0:4}"
  export TEAM_SVC="tp-worker-${TEAM_TAG:0:4}"
  export TEAM_LOG_APP="tp-noisy-${TEAM_TAG:0:4}"
  export TEAM_CRON_TAG="tp-backup-${TEAM_TAG:0:4}"
  export TEAM_BASE_DIR="/opt/tp-linux/${TEAM_TAG}"
}

render_team_markdown_table() {
  local team_file
  team_file="$(team_file_path)"
  printf '| NOM | Prenom | GitHub |\n'
  printf '| :--- | :--- | :--- |\n'
  local nom prenom github
  while IFS='|' read -r nom prenom github; do
    [[ -z "$nom$prenom$github" ]] && continue
    printf "| %s | %s | \`@%s\` |\n" "$nom" "$prenom" "$github"
  done < <(parse_team_members "$team_file")
}

prompt_member() {
  local idx="$1"
  local nom prenom github
  read -r -p "Membre $idx - NOM (en MAJUSCULES, ex: MARTIN) : " nom
  read -r -p "Membre $idx - Prenom (ex: Camille) : " prenom
  read -r -p "Membre $idx - Pseudo GitHub (sans @) : " github
  nom="$(printf '%s' "$nom" | tr '[:lower:]' '[:upper:]')"
  github="${github#@}"
  validate_member_fields "$nom" "$prenom" "$github" "$idx"
  printf '  - nom: "%s"\n    prenom: "%s"\n    github: "%s"\n' "$nom" "$prenom" "$github"
}

cmd_init_team() {
  local workdir="${TP_WORKDIR:-.}"
  local team_file="${workdir}/TEAM.yml"
  local count_str count i

  log_info "Initialisation de l'equipe (1 a 3 membres maximum)."
  read -r -p "Nombre de membres dans le groupe (1, 2 ou 3) : " count_str
  if [[ ! "$count_str" =~ ^[1-3]$ ]]; then
    die "Nombre de membres invalide : '$count_str' (attendu : 1, 2 ou 3)."
  fi
  count="$count_str"

  {
    printf '# Identification obligatoire du groupe (1 a 3 membres maximum)\n'
    printf 'deadline: "%s"\n' "$TP_DEADLINE_ISO"
    printf 'members:\n'
    for ((i = 1; i <= count; i++)); do
      prompt_member "$i"
    done
  } >"$team_file"

  derive_team_env
  ensure_references_bib "$workdir"
  mkdir -p "${workdir}/issues"
  sync_readme_dashboard "$workdir"

  log_ok "TEAM.yml genere (graine equipe : ${TEAM_TAG}, port web : ${TEAM_PORT})."
  log_ok "Dashboard README.md initialise et references.bib pret."
}
