# shellcheck shell=bash
# tests/lib.sh — tiny assertion helpers shared by the test scripts.

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$TESTS_DIR/.." && pwd)"

_PASS=0
_FAIL=0

t_pass() { _PASS=$((_PASS + 1)); printf 'ok   %s\n' "$1"; }
t_fail() { _FAIL=$((_FAIL + 1)); printf 'FAIL %s\n' "$1" >&2; [ -n "${2:-}" ] && printf '     -> %s\n' "$2" >&2; return 0; }

assert_eq() { # assert_eq EXPECTED ACTUAL LABEL
  if [ "$1" = "$2" ]; then t_pass "$3"; else t_fail "$3" "expected '$1', got '$2'"; fi
}
assert_contains() { # assert_contains HAYSTACK NEEDLE LABEL
  if printf '%s' "$1" | grep -qF -- "$2"; then t_pass "$3"; else t_fail "$3" "substring not found: $2"; fi
}
assert_file() {
  if [ -f "$1" ]; then t_pass "$2"; else t_fail "$2" "missing file: $1"; fi
}
assert_dir() {
  if [ -d "$1" ]; then t_pass "$2"; else t_fail "$2" "missing dir: $1"; fi
}
summary_and_exit() {
  printf '\n%s: %d passed, %d failed\n' "$1" "$_PASS" "$_FAIL"
  [ "$_FAIL" -eq 0 ]
}
