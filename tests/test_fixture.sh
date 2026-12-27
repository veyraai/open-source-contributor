#!/usr/bin/env bash
# tests/test_fixture.sh — the mini-repo fixture behaves as designed:
# its own test suite passes (healthy baseline) while a real, unreported bug
# is present in the source — exactly the scenario the workflow hunts for.
set -u
# shellcheck source=tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

FIXTURE="$REPO_ROOT/tests/fixtures/mini-repo"

assert_file "$FIXTURE/string_stats.py" "fixture source exists"
assert_file "$FIXTURE/test_string_stats.py" "fixture tests exist"
assert_file "$FIXTURE/README.md" "fixture README exists"
assert_file "$FIXTURE/CONTRIBUTING.md" "fixture CONTRIBUTING.md exists"

if ! command -v python3 >/dev/null 2>&1; then
  printf 'skip: python3 not available; fixture behavior checks skipped\n'
  summary_and_exit "fixture"
  exit $?
fi

# 1. Healthy baseline: the fixture's own test suite passes.
TMP_TEST_OUT="$(mktemp)"
if (cd "$FIXTURE" && python3 -m unittest discover) >"$TMP_TEST_OUT" 2>&1; then
  t_pass "fixture test suite passes (baseline green)"
else
  t_fail "fixture test suite passes (baseline green)" "$(tail -n 5 "$TMP_TEST_OUT")"
fi
rm -f "$TMP_TEST_OUT"

# 2. The planted bug is real: median of an even-length list is wrong.
if python3 -c "
import sys; sys.path.insert(0, '$FIXTURE')
from string_stats import median
assert median([1, 2, 3, 4]) == 2.5, 'median even-length case is correct'
"; then
  t_fail "planted bug present: median([1,2,3,4]) should NOT equal 2.5" "fixture bug appears fixed — restore the planted bug"
else
  t_pass "planted bug present: median([1,2,3,4]) returns the wrong value"
fi

# 3. The README promises behavior the code does not deliver (documentation gap).
assert_contains "$(cat "$FIXTURE/README.md")" "lists of any length" "fixture README advertises any-length median (doc/behavior gap)"

# 4. The existing tests miss the even case (coverage gap the workflow would find).
tests_text="$(cat "$FIXTURE/test_string_stats.py")"
if printf '%s' "$tests_text" | grep -q "median(\[1, 2, 3, 4\])"; then
  t_fail "fixture tests miss the even-length case" "unexpected coverage found"
else
  t_pass "fixture tests miss the even-length case (coverage gap)"
fi

summary_and_exit "fixture"
