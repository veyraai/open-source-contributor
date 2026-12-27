#!/usr/bin/env bash
# uninstall.sh — remove the open-source-contributor skill and subagents.
#
# Usage:
#   scripts/uninstall.sh [options]
#
# Options:
#   --claude-dir DIR   Claude Code config dir (default: $CLAUDE_DIR or ~/.claude)
#   --skills-dir DIR   Override skill directory to remove
#   --agents-dir DIR   Override agents directory to remove
#   --force            Remove even if the directories do not look like ours
#   --dry-run          Show what would be removed without deleting anything
#   -h, --help         Show this help

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC2034  # REPO_ROOT kept for symmetry/debugging
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

DEFAULT_CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
CLAUDE_DIR="$DEFAULT_CLAUDE_DIR"
SKILLS_DEST="$CLAUDE_DIR/skills/open-source-contributor"
AGENTS_DEST="$CLAUDE_DIR/agents/open-source-contributor"
FORCE=0
DRY_RUN=0

usage() { sed -n '2,17p' "$0"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --claude-dir) CLAUDE_DIR="$2"; SKILLS_DEST="$CLAUDE_DIR/skills/open-source-contributor"; AGENTS_DEST="$CLAUDE_DIR/agents/open-source-contributor"; shift 2 ;;
    --skills-dir) SKILLS_DEST="$2"; shift 2 ;;
    --agents-dir) AGENTS_DEST="$2"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

log()  { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }

looks_like_ours() {
  local dir="$1" marker="$2"
  [ -d "$dir" ] || return 1
  grep -qs "$marker" "$dir"/*.md 2>/dev/null
}

remove_dir() {
  local dir="$1" marker="$2" label="$3"
  if [ ! -d "$dir" ]; then
    log "$label: not installed ($dir) — nothing to do"
    return 0
  fi
  if ! looks_like_ours "$dir" "$marker"; then
    if [ "$FORCE" -ne 1 ]; then
      die "$label directory does not look like an OpenSource Contributor install: $dir (use --force to remove anyway)"
    fi
    warn "$label directory does not look like ours; removing anyway (--force)"
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    log "$label: would remove $dir"
    return 0
  fi
  rm -rf "$dir"
  # Remove now-empty parent dirs we may have created (skills/, agents/).
  rmdir "$(dirname "$dir")" 2>/dev/null || true
  log "$label: removed $dir"
}

log "OpenSource Contributor uninstaller"
[ "$DRY_RUN" -eq 1 ] && log "(dry run — nothing will be deleted)"
log ""

remove_dir "$SKILLS_DEST" "name: open-source-contributor" "skill"
remove_dir "$AGENTS_DEST" "open-source-contributor" "agents"

log ""
log "Done. Restart Claude Code so the removal takes effect."
