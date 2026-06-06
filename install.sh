#!/usr/bin/env bash
# Lightweight installer for the /sure confidence-gate skill.

set -euo pipefail

REPO_URL="${SURE_SKILL_REPO_URL:-https://github.com/endlessblink/claude-sure-skill.git}"
SKILL_NAME="sure"
FORCE=0
SCOPE="user"
TARGETS="claude,codex"
TMP_FILES=()

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Installs the /sure skill.

Default:
  - installs to ~/.claude/skills/sure/SKILL.md
  - installs to ~/.codex/skills/sure/SKILL.md

Options:
  --claude-only      Install only for Claude Code
  --codex-only       Install only for Codex
  --project          Install into ./.claude/skills/sure for this repo/project
  --force            Replace an existing installed SKILL.md
  -h, --help         Show this help

One-command install:
  curl -fsSL https://raw.githubusercontent.com/endlessblink/claude-sure-skill/main/install.sh | bash
EOF
}

log() {
  printf '==> %s\n' "$*" >&2
}

warn() {
  printf 'WARN: %s\n' "$*" >&2
}

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --claude-only)
        TARGETS="claude"
        shift
        ;;
      --codex-only)
        TARGETS="codex"
        shift
        ;;
      --project)
        SCOPE="project"
        TARGETS="claude"
        shift
        ;;
      --force)
        FORCE=1
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        die "Unknown option: $1"
        ;;
    esac
  done
}

read_local_skill() {
  local script_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

  if [[ -f "${script_dir}/skills/${SKILL_NAME}/SKILL.md" ]]; then
    cat "${script_dir}/skills/${SKILL_NAME}/SKILL.md"
    return 0
  fi

  return 1
}

read_remote_skill() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "${REPO_URL%.git}/raw/main/skills/${SKILL_NAME}/SKILL.md"
    return
  fi

  if command -v git >/dev/null 2>&1; then
    local tmpdir
    tmpdir="$(mktemp -d)"
    TMP_FILES+=("$tmpdir")
    git clone --depth 1 "$REPO_URL" "$tmpdir/repo" >/dev/null
    cat "$tmpdir/repo/skills/${SKILL_NAME}/SKILL.md"
    return
  fi

  die "Need curl or git to fetch the skill"
}

install_skill_file() {
  local target_file="$1"
  local tmp_file="$2"

  mkdir -p "$(dirname "$target_file")"

  if [[ -e "$target_file" && "$FORCE" -ne 1 ]]; then
    warn "Skipping existing ${target_file} (use --force to replace)"
    return
  fi

  cp "$tmp_file" "$target_file"
  log "Installed ${target_file}"
}

install_targets() {
  local tmp_file="$1"

  if [[ "$SCOPE" == "project" ]]; then
    install_skill_file ".claude/skills/${SKILL_NAME}/SKILL.md" "$tmp_file"
    return
  fi

  case ",${TARGETS}," in
    *,claude,*)
      install_skill_file "${HOME}/.claude/skills/${SKILL_NAME}/SKILL.md" "$tmp_file"
      ;;
  esac

  case ",${TARGETS}," in
    *,codex,*)
      install_skill_file "${HOME}/.codex/skills/${SKILL_NAME}/SKILL.md" "$tmp_file"
      ;;
  esac
}

main() {
  parse_args "$@"

  local tmp_file
  tmp_file="$(mktemp)"
  TMP_FILES+=("$tmp_file")
  trap 'for path in "${TMP_FILES[@]}"; do rm -rf "$path"; done' EXIT

  if ! read_local_skill > "$tmp_file"; then
    log "Fetching /sure skill from GitHub"
    read_remote_skill > "$tmp_file"
  fi

  install_targets "$tmp_file"

  printf '\n/sure is installed.\n'
  printf 'Restart or reload Claude Code/Codex, then run: /sure\n'
}

main "$@"
