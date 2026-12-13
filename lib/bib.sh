#!/usr/bin/env bash
set -euo pipefail

ensure_references_bib() {
  local workdir="${1:-${TP_WORKDIR:-.}}"
  local bib_file="${workdir}/references.bib"
  if [[ -f "$bib_file" ]]; then
    return 0
  fi

  cat <<'EOF' >"$bib_file"
% Bibliographie du TP Administration Systeme Linux (format BibLaTeX/BibTeX compatible Pandoc)
% Citez vos sources dans issues/NNN-*.md avec [@cle_citation] puis declarez chaque cle ici.

@manual{man_systemd_service,
  title        = {systemd.service(5) — Service unit configuration},
  organization = {freedesktop.org},
  url          = {https://www.freedesktop.org/software/systemd/man/systemd.service.html},
  urldate      = {2026-12-01}
}

@online{ubuntu_logrotate,
  title        = {Ubuntu Server Documentation — Logrotate},
  organization = {Canonical},
  url          = {https://ubuntu.com/server/docs/how-to-manage-log-files},
  urldate      = {2026-12-01}
}
EOF
}

list_bib_keys() {
  local bib_file="$1"
  awk '/^@[A-Za-z]+\{[^,]+,/ {
    line=$0
    sub(/^@[A-Za-z]+\{/, "", line)
    sub(/,.*/, "", line)
    gsub(/[[:space:]]/, "", line)
    print line
  }' "$bib_file" | LC_ALL=C sort -u
}

extract_pandoc_keys_from_file() {
  local md_file="$1"
  sed -E "s/\`[^\`]*\`//g" "$md_file" |
    grep -oE '\[@[A-Za-z0-9_:-]+([;,[[:space:]]+@[A-Za-z0-9_:-]+)*\]' 2>/dev/null |
    grep -oE '@[A-Za-z0-9_:-]+' |
    sed 's/^@//' |
    LC_ALL=C sort -u || true
}

check_file_citations() {
  local file="$1"
  local defined_keys="$2"
  local missing=0
  local key
  while IFS= read -r key; do
    [[ -z "$key" ]] && continue
    if ! printf '%s\n' "$defined_keys" | grep -qxF "$key"; then
      log_err "Citation Pandoc [@${key}] introuvable dans references.bib (fichier : ${file})"
      missing=$((missing + 1))
    fi
  done < <(extract_pandoc_keys_from_file "$file")
  printf '%d' "$missing"
}

validate_pandoc_citations() {
  local workdir="${1:-${TP_WORKDIR:-.}}"
  local bib_file="${workdir}/references.bib"
  [[ -f "$bib_file" ]] || die "Fichier references.bib introuvable a la racine. Lancez ./tp-cli init-team."

  local defined_keys missing_count=0 file file_missing
  defined_keys="$(list_bib_keys "$bib_file")"

  if [[ -f "${workdir}/README.md" ]]; then
    file_missing="$(check_file_citations "${workdir}/README.md" "$defined_keys")"
    missing_count=$((missing_count + file_missing))
  fi

  shopt -s nullglob
  for file in "${workdir}/issues/"[0-9][0-9][0-9]-*.md; do
    file_missing="$(check_file_citations "$file" "$defined_keys")"
    missing_count=$((missing_count + file_missing))
  done
  shopt -u nullglob

  if [[ "$missing_count" -gt 0 ]]; then
    die "Validation bibliographique echouee : ${missing_count} cle(s) Pandoc manquante(s) dans references.bib."
  fi
  log_ok "Toutes les citations Pandoc [@cle] sont coherentes avec references.bib."
}
