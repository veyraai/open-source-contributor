#!/usr/bin/env bash
# install.sh — install the open-source-contributor skill and subagents.
#
# Usage:
#   scripts/install.sh [options]
#
# Options:
#   --claude-dir DIR   Claude Code config dir (default: $CLAUDE_DIR or ~/.claude)
#   --skills-dir DIR   Override skill destination directory
#   --agents-dir DIR   Override agents destination directory
#   --dry-run          Show what would be installed without changing anything
#   -h, --help         Show this help
#
# Installs:
#   <skills-dir>/open-source-contributor/          (main skill + references)
#   <agents-dir>/open-source-contributor/*.md      (12 subagents)
#
# User-level install (the default) makes the skill available in all projects.

set -euo pipefail

VERSION="1.0.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILL_SRC="$REPO_ROOT/skills/open-source-contributor"
AGENTS_SRC="$REPO_ROOT/agents"

DEFAULT_CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
CLAUDE_DIR="$DEFAULT_CLAUDE_DIR"
SKILLS_DEST="$CLAUDE_DIR/skills/open-source-contributor"
AGENTS_DEST="$CLAUDE_DIR/agents/open-source-contributor"
DRY_RUN=0

usage() { sed -n '2,20p' "$0"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --claude-dir) CLAUDE_DIR="$2"; SKILLS_DEST="$CLAUDE_DIR/skills/open-source-contributor"; AGENTS_DEST="$CLAUDE_DIR/agents/open-source-contributor"; shift 2 ;;
    --skills-dir) SKILLS_DEST="$2"; shift 2 ;;
    --agents-dir) AGENTS_DEST="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

log()  { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }

[ -f "$SKILL_SRC/SKILL.md" ] || die "skill source not found at $SKILL_SRC/SKILL.md"
[ -d "$AGENTS_SRC" ] || die "agents source not found at $AGENTS_SRC"

# Paths may contain spaces (e.g. a working directory like "OpenSource
# Contributor"), so agent file lists are newline-delimited arrays.
mapfile -t AGENT_FILES < <(find "$AGENTS_SRC" -maxdepth 1 -name '*.md' -type f | sort)
[ "${#AGENT_FILES[@]}" -gt 0 ] || die "no agent .md files found in $AGENTS_SRC"

# ---------------------------------------------------------------------------
# Frontmatter sanity checks on the sources (fail fast before installing)
# ---------------------------------------------------------------------------
check_frontmatter() {
  local file="$1" kind="$2"
  local first_line name_line
  first_line="$(head -n 1 "$file")"
  [ "$first_line" = "---" ] || die "$kind frontmatter must start with '---': $file"
  name_line="$(grep -m1 '^name:' "$file" || true)"
  [ -n "$name_line" ] || die "$kind is missing a 'name:' field: $file"
  grep -q '^description:' "$file" || die "$kind is missing a 'description:' field: $file"
}

check_frontmatter "$SKILL_SRC/SKILL.md" "skill"
for f in "${AGENT_FILES[@]}"; do
  check_frontmatter "$f" "agent"
done

# Skill must be manually invocable only.
grep -q '^disable-model-invocation: true' "$SKILL_SRC/SKILL.md" ||
  die "SKILL.md must set 'disable-model-invocation: true' (manual-invocation protection)"

# ---------------------------------------------------------------------------
# Plan
# ---------------------------------------------------------------------------
copy_tree() {
  local src="$1" dest="$2"
  if [ "$DRY_RUN" -eq 1 ]; then
    log "  would copy: $src -> $dest"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  cp -R "$src" "$dest"
}

log "OpenSource Contributor installer v$VERSION"
log "  skill  source: $SKILL_SRC"
log "  agents source: $AGENTS_SRC"
log "  skill  dest:   $SKILLS_DEST"
log "  agents dest:   $AGENTS_DEST"
[ "$DRY_RUN" -eq 1 ] && log "  (dry run — nothing will be written)"
log ""

# ---------------------------------------------------------------------------
# Warn about agent name collisions with existing agents elsewhere
# ---------------------------------------------------------------------------
AGENT_ROOT="$(dirname "$AGENTS_DEST")"
mkdir -p "$AGENT_ROOT"
if [ -d "$AGENT_ROOT" ]; then
  for f in "${AGENT_FILES[@]}"; do
    aname="$(sed -n 's/^name:[[:space:]]*//p' "$f" | head -n1 | tr -d '"')"
    while IFS= read -r other; do
      [ "$other" = "$f" ] && continue
      case "$other" in "$AGENTS_SRC"/*) continue ;; esac
      if grep -qs "^name:[[:space:]]*${aname}[[:space:]]*$" "$other"; then
        warn "an existing agent defines name '$aname' outside this skill: $other"
        warn "  -> Claude Code resolves collisions by location priority; rename one if conflicts appear."
      fi
    done < <(find "$AGENT_ROOT" -name '*.md' -type f 2>/dev/null)
  done
fi

# ---------------------------------------------------------------------------
# Install
# ---------------------------------------------------------------------------
copy_tree "$SKILL_SRC" "$SKILLS_DEST"
for f in "${AGENT_FILES[@]}"; do
  base="$(basename "$f")"
  if [ "$DRY_RUN" -eq 1 ]; then
    log "  would copy: $f -> $AGENTS_DEST/$base"
  else
    mkdir -p "$AGENTS_DEST"
    cp "$f" "$AGENTS_DEST/$base"
  fi
done

if [ "$DRY_RUN" -eq 1 ]; then
  log ""
  log "Dry run complete. Re-run without --dry-run to install."
  exit 0
fi

# ---------------------------------------------------------------------------
# Post-install verification
# ---------------------------------------------------------------------------
fail=0
[ -f "$SKILLS_DEST/SKILL.md" ] || { warn "skill SKILL.md missing after install"; fail=1; }
[ "$(find "$AGENTS_DEST" -name '*.md' -type f | wc -l | tr -d ' ')" -eq "$(find "$AGENTS_SRC" -name '*.md' -type f | wc -l | tr -d ' ')" ] ||
  { warn "agent count mismatch after install"; fail=1; }
for f in "${AGENT_FILES[@]}"; do
  base="$(basename "$f")"
  [ -f "$AGENTS_DEST/$base" ] || { warn "agent missing after install: $base"; fail=1; }
done
[ "$fail" -eq 0 ] || die "installation verification failed"

log ""
log "Installed:"
log "  skill : $SKILLS_DEST/SKILL.md"
log "  agents: $AGENTS_DEST ($(find "$AGENTS_DEST" -name '*.md' -type f | wc -l | tr -d ' ') files)"

# ---------------------------------------------------------------------------
# Environment checks (informational)
# ---------------------------------------------------------------------------
have() { command -v "$1" >/dev/null 2>&1; }
log ""
log "Environment:"
have git   && log "  git       : $(git --version)" || warn "  git       : NOT FOUND (required)"
have gh    && log "  gh        : $(gh --version | head -n1)" || warn "  gh        : not found — GitHub API data (issues/PRs) will be limited; install https://cli.github.com and run 'gh auth login'"
have node  && log "  node      : $(node --version)" || warn "  node      : not found — required by the optional Cloudflare security-audit skill (Node >= 18)"
have python3 && log "  python3   : $(python3 --version)" || log "  python3   : not found (optional)"
if have claude; then
  log "  claude    : detected"
  if claude plugin validate "$AGENTS_DEST" >/dev/null 2>&1; then
    log "  claude plugin validate on agents dir: OK"
  else
    warn "  'claude plugin validate' could not validate $AGENTS_DEST (check 'claude --debug' if agents do not load)"
  fi
else
  log "  claude    : not found on PATH (install Claude Code, then restart it)"
fi

log ""
log "Done. Next steps:"
log "  1. (Re)start Claude Code so the new skill and agents are discovered."
log "  2. In any project, run: /open-source-contributor <owner/repo>"
log "  3. Optional: install the Cloudflare security-audit skill — see README.md."
