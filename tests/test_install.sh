#!/usr/bin/env bash
# tests/test_install.sh — installer and uninstaller behavior in a sandboxed
# fake Claude Code config directory.
set -u
# shellcheck source=tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

TMP="$(mktemp -d /tmp/osc-test-install.XXXXXX)"
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT

CLAUDE="$TMP/claude"
INSTALL="$REPO_ROOT/scripts/install.sh"
UNINSTALL="$REPO_ROOT/scripts/uninstall.sh"

# 1. Install into a fresh config dir.
if bash "$INSTALL" --claude-dir "$CLAUDE" >"$TMP/out1.txt" 2>&1; then
  t_pass "install.sh exits 0 on a fresh config dir"
else
  t_fail "install.sh exits 0 on a fresh config dir" "$(tail -n 5 "$TMP/out1.txt")"
fi
assert_file "$CLAUDE/skills/open-source-contributor/SKILL.md" "skill installed at <claude>/skills/open-source-contributor/SKILL.md"
assert_dir "$CLAUDE/agents/open-source-contributor" "agents installed at <claude>/agents/open-source-contributor/"

n_src="$(find "$REPO_ROOT/agents" -maxdepth 1 -name '*.md' -type f | wc -l | tr -d ' ')"
n_dst="$(find "$CLAUDE/agents/open-source-contributor" -name '*.md' -type f | wc -l | tr -d ' ')"
assert_eq "$n_src" "$n_dst" "all agent files copied ($n_src)"
for a in repository-analyst bug-hunter qa-agent learning-mentor; do
  assert_file "$CLAUDE/agents/open-source-contributor/$a.md" "agent installed: $a.md"
done

# 2. Installed tree must pass the same frontmatter validation Claude Code
#    applies (discovery check), using the installed root.
if command -v python3 >/dev/null 2>&1; then
  if python3 "$REPO_ROOT/tests/test_frontmatter.py" --root "$CLAUDE" >"$TMP/fm.txt" 2>&1; then
    t_pass "installed skill + agents pass frontmatter validation"
  else
    t_fail "installed skill + agents pass frontmatter validation" "$(tail -n 8 "$TMP/fm.txt")"
  fi
fi

# 3. Idempotency: installing twice must succeed and not duplicate.
if bash "$INSTALL" --claude-dir "$CLAUDE" >"$TMP/out2.txt" 2>&1; then
  t_pass "install.sh is idempotent (second run exits 0)"
else
  t_fail "install.sh is idempotent (second run exits 0)" "$(tail -n 5 "$TMP/out2.txt")"
fi
n_dst2="$(find "$CLAUDE/agents/open-source-contributor" -name '*.md' -type f | wc -l | tr -d ' ')"
assert_eq "$n_src" "$n_dst2" "second install does not duplicate agents"

# 4. Name-collision warning against a foreign agent elsewhere.
mkdir -p "$CLAUDE/agents"
printf -- '---\nname: repository-analyst\ndescription: A foreign agent with a clashing name.\n---\nbody\n' > "$CLAUDE/agents/foreign-repo-analyst.md"
bash "$INSTALL" --claude-dir "$CLAUDE" >"$TMP/out3.txt" 2>&1 || t_fail "third install exits 0" ""
assert_contains "$(cat "$TMP/out3.txt")" "defines name 'repository-analyst'" "installer warns about agent name collisions"

# 5. Uninstall removes both directories and is graceful when absent.
if bash "$UNINSTALL" --claude-dir "$CLAUDE" >"$TMP/out4.txt" 2>&1; then
  t_pass "uninstall.sh exits 0"
else
  t_fail "uninstall.sh exits 0" "$(tail -n 5 "$TMP/out4.txt")"
fi
[ ! -e "$CLAUDE/skills/open-source-contributor" ] && t_pass "skill dir removed" || t_fail "skill dir removed" "still present"
[ ! -e "$CLAUDE/agents/open-source-contributor" ] && t_pass "agents dir removed" || t_fail "agents dir removed" "still present"

if bash "$UNINSTALL" --claude-dir "$CLAUDE" >"$TMP/out5.txt" 2>&1; then
  t_pass "uninstall is graceful when nothing is installed"
else
  t_fail "uninstall is graceful when nothing is installed" "$(tail -n 5 "$TMP/out5.txt")"
fi

# 6. Uninstall safety: refuses to delete a foreign directory without --force.
mkdir -p "$CLAUDE/skills/open-source-contributor"
printf -- '---\nname: something-else\ndescription: Not ours.\n---\n' > "$CLAUDE/skills/open-source-contributor/SKILL.md"
if bash "$UNINSTALL" --claude-dir "$CLAUDE" >"$TMP/out6.txt" 2>&1; then
  t_fail "uninstall refuses foreign skill dir without --force" "it deleted a directory that is not ours"
else
  t_pass "uninstall refuses foreign skill dir without --force"
fi
[ -f "$CLAUDE/skills/open-source-contributor/SKILL.md" ] && t_pass "foreign skill dir untouched" || t_fail "foreign skill dir untouched" "deleted"

# 7. Dry-run writes nothing.
rm -rf "$CLAUDE"
if bash "$INSTALL" --claude-dir "$CLAUDE" --dry-run >"$TMP/out7.txt" 2>&1; then
  t_pass "install.sh --dry-run exits 0"
else
  t_fail "install.sh --dry-run exits 0" "$(tail -n 5 "$TMP/out7.txt")"
fi
[ ! -e "$CLAUDE/skills" ] && t_pass "dry run writes nothing" || t_fail "dry run writes nothing" "skills dir created"

summary_and_exit "install"
