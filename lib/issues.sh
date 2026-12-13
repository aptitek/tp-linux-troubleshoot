#!/usr/bin/env bash
set -euo pipefail

next_issue_number() {
  local issues_dir="$1"
  local max_num=0
  local f base num
  shopt -s nullglob
  for f in "${issues_dir}/"[0-9][0-9][0-9]-*.md; do
    base="$(basename "$f")"
    num=$((10#${base:0:3}))
    if [[ "$num" -gt "$max_num" ]]; then
      max_num="$num"
    fi
  done
  shopt -u nullglob
  printf '%03d' $((max_num + 1))
}

issue_frontmatter_field() {
  local file="$1"
  local key="$2"
  awk -v k="$key" '
    NR==1 && /^---$/ { in_fm=1; next }
    in_fm && /^---$/ { exit }
    in_fm && $0 ~ "^" k ":" {
      sub("^" k ":[[:space:]]*", "")
      gsub(/^"|"$|^\x27|\x27$/, "")
      print
      exit
    }
  ' "$file"
}

validate_issue_type() {
  case "$1" in
    incident | bug-config | performance | security-pam | build-deployment | automation)
      return 0
      ;;
    *)
      die "Type d'issue invalide : '$1' (attendu : incident|bug-config|performance|security-pam|build-deployment|automation)."
      ;;
  esac
}

validate_issue_severity() {
  case "$1" in
    critical | high | medium | low)
      return 0
      ;;
    *)
      die "Severite invalide : '$1' (attendu : critical|high|medium|low)."
      ;;
  esac
}

first_team_member_label() {
  local team_file
  team_file="$(team_file_path)"
  parse_team_members "$team_file" | head -n 1 | awk -F'|' '{printf "%s %s (@%s)", $2, $1, $3}'
}

render_issue_file() {
  local template="$1"
  local dest="$2"
  local issue_id="$3"
  local meta="$4"
  local title mod_arg type_arg sev_arg assignee
  IFS='|' read -r title mod_arg type_arg sev_arg <<<"$meta"
  assignee="$(first_team_member_label)"

  sed \
    -e "s|ISSUE-000|${issue_id}|g" \
    -e "s|Titre court et precis de l'incident ou du sous-probleme|${title}|g" \
    -e "s|Titre court et precis|${title}|g" \
    -e "s|M00-module|${mod_arg}|g" \
    -e "s|type: \"incident\"|type: \"${type_arg}\"|g" \
    -e "s|severity: \"medium\"|severity: \"${sev_arg}\"|g" \
    -e "s|Prenom NOM (@github)|${assignee}|g" \
    "$template" >"$dest"
}

cmd_new_issue() {
  validate_team_file
  local workdir="${TP_WORKDIR:-.}"
  local mod_arg="M00-general" type_arg="incident" sev_arg="medium" title=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --module)
        mod_arg="$(catalog_full_slug "$2" 2>/dev/null || printf '%s' "$2")"
        shift 2
        ;;
      --type)
        type_arg="$2"
        shift 2
        ;;
      --severity)
        sev_arg="$2"
        shift 2
        ;;
      -*) die "Option inconnue pour new-issue : $1" ;;
      *)
        title="$1"
        shift
        ;;
    esac
  done

  [[ -n "$title" ]] || die "Usage : ./tp-cli new-issue [--module M06] [--type incident] [--severity high] \"Titre\""
  validate_issue_type "$type_arg"
  validate_issue_severity "$sev_arg"

  local issues_dir="${workdir}/issues"
  local template="${issues_dir}/_TEMPLATE.md"
  [[ -f "$template" ]] || die "Template introuvable : $template"

  local num slug dest issue_id
  num="$(next_issue_number "$issues_dir")"
  slug="$(slugify "$title")"
  dest="${issues_dir}/${num}-${slug:-ticket}.md"
  issue_id="ISSUE-${num}"

  render_issue_file "$template" "$dest" "$issue_id" "${title}|${mod_arg}|${type_arg}|${sev_arg}"
  log_ok "Ticket cree : ${dest} (${issue_id})"
  sync_readme_dashboard "$workdir"
}

render_issues_index_table() {
  local issues_dir="$1"
  printf '| ID | Titre | Module | Type | Severite | Statut |\n'
  printf '| :--- | :--- | :--- | :--- | :--- | :--- |\n'

  local count=0
  local f base id title mod itype sev status
  shopt -s nullglob
  for f in "${issues_dir}/"[0-9][0-9][0-9]-*.md; do
    count=$((count + 1))
    base="$(basename "$f")"
    id="$(issue_frontmatter_field "$f" "id")"
    title="$(issue_frontmatter_field "$f" "title")"
    mod="$(issue_frontmatter_field "$f" "module")"
    itype="$(issue_frontmatter_field "$f" "type")"
    sev="$(issue_frontmatter_field "$f" "severity")"
    status="$(issue_frontmatter_field "$f" "status")"
    printf "| %s | [%s](issues/%s) | \`%s\` | \`%s\` | \`%s\` | \`%s\` |\n" \
      "${id:-N/A}" "${title:-$base}" "$base" "${mod:-N/A}" "${itype:-N/A}" "${sev:-N/A}" "${status:-open}"
  done
  shopt -u nullglob

  if [[ "$count" -eq 0 ]]; then
    printf "| - | *Aucun ticket cree pour le moment (\`./tp-cli new-issue\`)* | - | - | - | - |\n"
  fi
}

sync_readme_dashboard() {
  local workdir="${1:-${TP_WORKDIR:-.}}"
  validate_team_file
  derive_team_env

  local readme="${workdir}/README.md"
  local bilan_block="(A completer par l'equipe avant le rendu final : ce qui a bien fonctionne, les plus gros blocages rencontres, et ce que vous retenez de la demarche de diagnostic.)"

  if [[ -f "$readme" ]] && grep -q '<!-- >>> bilan-equipe >>> -->' "$readme"; then
    bilan_block="$(awk '/<!-- >>> bilan-equipe >>> -->/{flag=1;next}/<!-- <<< bilan-equipe <<< -->/{flag=0}flag' "$readme")"
  fi

  {
    printf '# Tableau de Bord — TP Administration Systeme Linux\n\n'
    printf "**Date limite de rendu** : \`%s\` (horodatage Git faisant foi).\n\n" "$TP_DEADLINE_HUMAN"
    printf '## Equipe (1 a 3 membres maximum)\n\n'
    render_team_markdown_table
    printf "\n- **Identifiant deterministe (graine)** : \`%s\`\n" "$TEAM_TAG"
    printf -- "- **Port Web attribue (M05)** : \`%s\`\n\n" "$TEAM_PORT"
    printf "## Issue Tracker (\`issues/\`)\n\n"
    printf '<!-- >>> issues-index >>> -->\n'
    render_issues_index_table "${workdir}/issues"
    printf '<!-- <<< issues-index <<< -->\n\n'
    printf '## Bilan reflexif de l'\''equipe\n\n'
    printf '<!-- >>> bilan-equipe >>> -->\n'
    printf '%s\n' "$bilan_block"
    printf '<!-- <<< bilan-equipe <<< -->\n'
  } >"$readme"

  log_ok "README.md synchronise avec TEAM.yml et les tickets de issues/."
}

is_issue_complete() {
  local file="$1"
  if grep -q '(A completer)' "$file"; then
    return 1
  fi
  if ! grep -q '^## 1\.' "$file" || ! grep -q '^## 2\.' "$file" || ! grep -q '^## 3\.' "$file"; then
    return 1
  fi
  if ! grep -q '^## 4\.' "$file" || ! grep -q '^## 5\.' "$file" || ! grep -q '^## 6\.' "$file"; then
    return 1
  fi
  return 0
}
