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
#   --force            Allow installing into an existing FOREIGN directory
#                      (merges this skill's files in; never deletes anything)
#   --dry-run          Show what would be installed without changing anything
#   -h, --help         Show this help
#
# Installs:
#   <skills-dir>/open-source-contributor/          (main skill + references)
#   <agents-dir>/open-source-contributor/*.md      (12 subagents)
#
# Safety: directories that are not ours are never deleted. An existing
# open-source-contributor installation is replaced (clean update); a foreign
# directory is only touched with --force, and then by merge only. User-level
# install (the default) makes the skill available in all projects.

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
FORCE=0

usage() { sed -n '2,22p' "$0"; }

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

[ -n "$CLAUDE_DIR" ] || die "empty --claude-dir"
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
# Destination classification and safety guards.
#   fresh    : destination does not exist or is empty        -> normal install
#   ours     : destination holds an earlier install of ours  -> clean update
#   foreign  : destination exists with other content         -> refuse
#              unless --force (then merge, never delete)
# ---------------------------------------------------------------------------
classify_dest() { # classify_dest DEST KIND  -> echoes: fresh|ours|foreign
  local dest="$1" kind="$2"
  [ -e "$dest" ] || { echo "fresh"; return 0; }
  # An existing but empty directory counts as fresh.
  if [ -z "$(ls -A "$dest" 2>/dev/null)" ]; then echo "fresh"; return 0; fi
  case "$kind" in
    skill)
      if [ -f "$dest/SKILL.md" ] && grep -qs "name: open-source-contributor" "$dest/SKILL.md"; then
        echo "ours"
      else
        echo "foreign"
      fi
      ;;
    agents)
      # grep -rls exits 0 iff at least one .md file contains our marker.
      # (find -exec cannot be used here: its exit status does not reflect
      # whether the executed command matched.)
      if grep -rls "open-source-contributor" "$dest" --include='*.md' >/dev/null 2>&1; then
        echo "ours"
      else
        echo "foreign"
      fi
      ;;
  esac
}

guard_dest() { # guard_dest DEST KIND
  local dest="$1" kind="$2" mode
  [ -n "$dest" ] || die "$kind destination is empty"
  [ "$dest" = "/" ] && die "refusing to use '/' as the $kind destination"
  case "$dest" in
    "/"|"/etc"|"/usr"|"/var"|"/bin"|"/sbin"|"/lib"|"/lib64"|"/boot"|"/dev"|"/proc"|"/sys"|"/run")
      die "refusing to use system directory '$dest' as the $kind destination" ;;
  esac
  mode="$(classify_dest "$dest" "$kind")"
  if [ "$mode" = "foreign" ] && [ "$FORCE" -ne 1 ]; then
    die "$kind destination '$dest' exists and does not look like an OpenSource Contributor install.
       Re-run with --force to merge this skill's files into it (nothing is deleted), or pick another destination."
  fi
  echo "$mode"
}

SKILL_MODE="$(guard_dest "$SKILLS_DEST" "skill")"
AGENTS_MODE="$(guard_dest "$AGENTS_DEST" "agents")"

# ---------------------------------------------------------------------------
# Plan
# ---------------------------------------------------------------------------
# update_skill: used for a clean update of an "ours" directory only.
copy_tree() {
  local src="$1" dest="$2" mode="$3"
  if [ "$DRY_RUN" -eq 1 ]; then
    log "  would copy: $src -> $dest"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  # Only wipe directories that are provably ours ("ours" update). A "fresh"
  # destination has nothing to wipe; a forced merge into a foreign directory
  # must never delete existing content.
  if [ "$mode" = "ours" ]; then
    rm -rf "$dest"
    cp -R "$src" "$dest"
  elif [ "$mode" = "foreign" ]; then
    # Merge: copy the skill's *contents* into the existing directory without
    # touching anything already there.
    mkdir -p "$dest"
    cp -R "$src/." "$dest/"
  else
    cp -R "$src" "$dest"
  fi
}

log "OpenSource Contributor installer v$VERSION"
log "  skill  source: $SKILL_SRC"
log "  agents source: $AGENTS_SRC"
log "  skill  dest:   $SKILLS_DEST  [mode: $SKILL_MODE]"
log "  agents dest:   $AGENTS_DEST  [mode: $AGENTS_MODE]"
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
      case "$other" in "$AGENTS_DEST"/*) continue ;; esac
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
copy_tree "$SKILL_SRC" "$SKILLS_DEST" "$SKILL_MODE"
for f in "${AGENT_FILES[@]}"; do
  base="$(basename "$f")"
  if [ "$DRY_RUN" -eq 1 ]; then
    log "  would copy: $f -> $AGENTS_DEST/$base"
  else
    mkdir -p "$AGENTS_DEST"
    cp "$f" "$AGENTS_DEST/$base"
  fi
done

# Stale-file sync: when updating a directory that is ours, remove agent files
# from earlier versions that no longer exist in the source (e.g. a renamed or
# retired agent). Never runs for fresh or forced-merge installs.
if [ "$DRY_RUN" -ne 1 ] && [ "$AGENTS_MODE" = "ours" ]; then
  while IFS= read -r installed; do
    base="$(basename "$installed")"
    keep=0
    for f in "${AGENT_FILES[@]}"; do
      [ "$(basename "$f")" = "$base" ] && { keep=1; break; }
    done
    if [ "$keep" -eq 0 ]; then
      rm -f "$installed"
      log "  removed stale agent file from a previous version: $base"
    fi
  done < <(find "$AGENTS_DEST" -maxdepth 1 -name '*.md' -type f)
fi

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
  # `claude plugin validate` checks the components in a directory using the
  # same loader rules as at startup. It must target the agents/skills ROOTS —
  # a nested directory is interpreted as a plugin root and reported as a
  # missing manifest. Failures may come from the user's other agents/skills,
  # so they are informational, not fatal.
  for target in agents skills; do
    if claude plugin validate "$CLAUDE_DIR/$target" >/dev/null 2>&1; then
      log "  claude plugin validate on $target dir: OK"
    else
      warn "  claude plugin validate reported problems in $CLAUDE_DIR/$target (may be pre-existing files of yours; run it manually for details)"
    fi
  done
else
  log "  claude    : not found on PATH (install Claude Code, then restart it)"
fi

log ""
log "Done. Next steps:"
log "  1. (Re)start Claude Code so the new skill and agents are discovered."
log "  2. In any project, run: /open-source-contributor <owner/repo>"
log "  3. Optional: install the Cloudflare security-audit skill — see README.md."
