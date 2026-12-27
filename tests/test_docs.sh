#!/usr/bin/env bash
# tests/test_docs.sh — documentation completeness and internal link integrity.
set -u
# shellcheck source=tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

README="$REPO_ROOT/README.md"
assert_file "$README" "README.md exists"

doc="$(cat "$README")"
for heading in \
  "What it does" "Installation" "How to invoke" "agents collaborate" \
  "Interview" "approval gates work" "Cloudflare" "Impact report"; do
  assert_contains "$doc" "$heading" "README covers: $heading"
done

assert_contains "$(cat "$REPO_ROOT/LICENSE")" "MIT" "LICENSE is MIT"
assert_contains "$(cat "$REPO_ROOT/SECURITY.md")" "security" "SECURITY.md present"
assert_contains "$(cat "$REPO_ROOT/CONTRIBUTING.md")" "test" "CONTRIBUTING.md mentions tests"

# Every relative markdown link in README.md must resolve.
link_fail=0
while IFS= read -r link; do
  target="$REPO_ROOT/$link"
  if [ ! -e "$target" ]; then
    printf 'FAIL broken README link: %s\n' "$link" >&2
    link_fail=$((link_fail + 1))
  fi
done < <(grep -oE '\]\(([^):]+\.md)\)' "$README" | sed -E 's/^\]\(//; s/\)$//' | sort -u)

if [ "$link_fail" -eq 0 ]; then t_pass "all relative README links resolve"; else t_fail "all relative README links resolve" "$link_fail broken"; fi

# Reference files must not link to nonexistent files either.
ref_fail=0
while IFS= read -r f; do
  dir="$(dirname "$f")"
  while IFS= read -r link; do
    case "$link" in
      http*|\$*) continue ;;
    esac
    if [ ! -e "$dir/$link" ] && [ ! -e "$REPO_ROOT/$link" ]; then
      printf 'FAIL broken link in %s: %s\n' "$f" "$link" >&2
      ref_fail=$((ref_fail + 1))
    fi
  done < <(grep -oE '\]\(([^):]+\.md)\)' "$f" | sed -E 's/^\]\(//; s/\)$//' | sort -u)
done < <(find "$REPO_ROOT/skills" -name '*.md' -type f)

if [ "$ref_fail" -eq 0 ]; then t_pass "all skill/reference links resolve"; else t_fail "all skill/reference links resolve" "$ref_fail broken"; fi

summary_and_exit "docs"
