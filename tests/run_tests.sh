#!/usr/bin/env bash
# tests/run_tests.sh — run the full validation suite for this repository.
#
#   tests/run_tests.sh [--fast]
#
# --fast skips shellcheck and the claude-CLI discovery step (when available).
set -u

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$TESTS_DIR/.." && pwd)"
cd "$REPO_ROOT"

FAST=0
[ "${1:-}" = "--fast" ] && FAST=1

overall_fail=0
have() { command -v "$1" >/dev/null 2>&1; }

echo "==================================================================="
echo " OpenSource Contributor — validation suite"
echo "==================================================================="

# --- 0. Static checks -------------------------------------------------------
echo
echo "== bash syntax =="
syntax_fail=0
while IFS= read -r f; do
  if bash -n "$f" 2>/tmp/osc-bashn.err; then
    printf 'ok   bash -n %s\n' "${f#"$REPO_ROOT"/}"
  else
    printf 'FAIL bash -n %s\n     -> %s\n' "${f#"$REPO_ROOT"/}" "$(cat /tmp/osc-bashn.err)" >&2
    syntax_fail=$((syntax_fail + 1))
  fi
done < <(find "$REPO_ROOT/scripts" "$TESTS_DIR" -maxdepth 1 -name '*.sh' -type f | sort)
[ "$syntax_fail" -eq 0 ] || overall_fail=1

if [ "$FAST" -eq 0 ] && have shellcheck; then
  echo
  echo "== shellcheck =="
  if shellcheck -x "$REPO_ROOT/scripts"/*.sh "$TESTS_DIR"/*.sh 2>/tmp/osc-shellcheck.err; then
    echo "ok   shellcheck clean"
  else
    echo "FAIL shellcheck reported problems" >&2
    sed 's/^/     /' /tmp/osc-shellcheck.err >&2
    overall_fail=1
  fi
elif [ "$FAST" -eq 0 ]; then
  echo
  echo "skip: shellcheck not installed"
fi

# --- 1. Structure ------------------------------------------------------------
run_suite() {
  local name="$1"
  echo
  echo "== $name =="
  if bash "$TESTS_DIR/$name"; then
    return 0
  else
    overall_fail=1
    return 1
  fi
}

run_suite test_structure.sh

# --- 2. Frontmatter validation (Claude Code discovery rules) ----------------
echo
echo "== frontmatter =="
if have python3; then
  if python3 "$TESTS_DIR/test_frontmatter.py"; then
    :
  else
    overall_fail=1
  fi
else
  echo "FAIL python3 not available; cannot run frontmatter validation" >&2
  overall_fail=1
fi

# --- 3. Installer / uninstaller ---------------------------------------------
run_suite test_install.sh

# --- 4. Fixture behavior ----------------------------------------------------
run_suite test_fixture.sh

# --- 5. Documentation -------------------------------------------------------
run_suite test_docs.sh

# --- 6. Optional: real Claude Code discovery check ---------------------------
# `claude plugin validate <agents-root>` parses every agent and skill file with
# the same loader rules Claude Code applies at startup. Validate the *roots*
# (a nested directory would be interpreted as a plugin root).
echo
echo "== claude CLI discovery (optional) =="
if have claude; then
  TMP_CLAUDE="$(mktemp -d /tmp/osc-claude-check.XXXXXX)"
  if bash "$REPO_ROOT/scripts/install.sh" --claude-dir "$TMP_CLAUDE/.claude" >/dev/null 2>&1; then
    for target in agents skills; do
      if claude plugin validate "$TMP_CLAUDE/.claude/$target" >/tmp/osc-claude-validate.txt 2>&1; then
        echo "ok   claude plugin validate accepts the installed $target"
      else
        echo "FAIL claude plugin validate rejected the installed $target" >&2
        sed 's/^/     /' /tmp/osc-claude-validate.txt >&2
        overall_fail=1
      fi
    done
  else
    echo "FAIL install into temp claude dir failed" >&2
    overall_fail=1
  fi
  rm -rf "$TMP_CLAUDE"
else
  echo "skip: claude CLI not on PATH (run this on a machine with Claude Code)"
fi

echo
echo "==================================================================="
if [ "$overall_fail" -eq 0 ]; then
  echo " ALL TESTS PASSED"
else
  echo " SOME TESTS FAILED — see FAIL lines above"
fi
echo "==================================================================="
exit "$overall_fail"
