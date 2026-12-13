#!/usr/bin/env bash
set -euo pipefail

collect_deployed_modules() {
  local entry id marker
  for entry in "${TP_MODULES[@]}"; do
    id="${entry%%|*}"
    marker="$(tp_root_path "/var/lib/tp-linux/deployed_${id}")"
    if [[ -f "$marker" ]]; then
      printf '%s\n' "$id"
    fi
  done
}

has_ticket_for_module() {
  local issues_dir="$1"
  local mod="$2"
  local f
  shopt -s nullglob
  for f in "${issues_dir}/"[0-9][0-9][0-9]-*.md; do
    if issue_frontmatter_field "$f" "module" | grep -qi "^${mod}"; then
      shopt -u nullglob
      return 0
    fi
  done
  shopt -u nullglob
  return 1
}

verify_issues_cover_modules() {
  local workdir="$1"
  local issues_dir="${workdir}/issues"
  local total_issues=0 incomplete=0 f

  shopt -s nullglob
  for f in "${issues_dir}/"[0-9][0-9][0-9]-*.md; do
    total_issues=$((total_issues + 1))
    if ! is_issue_complete "$f"; then
      log_err "Ticket incomplet (contient encore '(A completer)' ou sections manquantes) : $f"
      incomplete=$((incomplete + 1))
    fi
  done
  shopt -u nullglob

  [[ "$total_issues" -gt 0 ]] || die "Aucun ticket trouve dans issues/. Creez au moins un ticket avec ./tp-cli new-issue."
  [[ "$incomplete" -eq 0 ]] || die "${incomplete} ticket(s) incomplet(s) detecte(s) dans issues/."

  local mod
  while IFS= read -r mod; do
    [[ -z "$mod" ]] && continue
    has_ticket_for_module "$issues_dir" "$mod" || die "Module ${mod} deploye mais aucun ticket correspondant trouve dans issues/."
  done < <(collect_deployed_modules)

  log_ok "${total_issues} ticket(s) valides et complets dans issues/."
}

cmd_collect() {
  local workdir="${TP_WORKDIR:-.}"
  validate_team_file
  derive_team_env

  verify_issues_cover_modules "$workdir"
  validate_pandoc_citations "$workdir"
  sync_readme_dashboard "$workdir"

  local check_json="{}"
  if check_binary_available; then
    check_json="$(run_check_json)"
  fi

  local ts git_head evidence_dir evidence_file payload_hash
  ts="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  git_head="$(git -C "$workdir" rev-parse HEAD 2>/dev/null || printf 'uncommitted')"
  evidence_dir="${workdir}/.tp-evidence"
  mkdir -p "$evidence_dir"
  evidence_file="${evidence_dir}/collect-${TEAM_TAG}.json"

  local issue_count
  issue_count="$(find "${workdir}/issues" -maxdepth 1 -name '[0-9][0-9][0-9]-*.md' | wc -l | tr -d ' ')"

  payload_hash="$(printf '%s|%s|%s|%s|%s' "$TEAM_SEED" "$ts" "$git_head" "$issue_count" "$check_json" | sha256sum | awk '{print $1}')"

  cat <<EOF >"$evidence_file"
{
  "team_tag": "${TEAM_TAG}",
  "team_seed_prefix": "${TEAM_SEED:0:16}",
  "team_port": ${TEAM_PORT},
  "collected_at_utc": "${ts}",
  "deadline_paris": "${TP_DEADLINE_ISO}",
  "git_head": "${git_head}",
  "issue_count": ${issue_count},
  "check_summary": ${check_json},
  "fingerprint_sha256": "${payload_hash}"
}
EOF

  log_ok "Empreinte technique horodatee generee : ${evidence_file}"
  log_info "Pensez a committer et pousser avant le ${TP_DEADLINE_HUMAN}."
}
