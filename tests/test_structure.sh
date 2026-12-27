#!/usr/bin/env bash
# tests/test_structure.sh — the repository contains every required component
# and the SKILL.md follows the progressive-disclosure rules.
set -u
# shellcheck source=tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

SKILL="$REPO_ROOT/skills/open-source-contributor/SKILL.md"
REF="$REPO_ROOT/skills/open-source-contributor/references"
AGENTS="$REPO_ROOT/agents"

assert_file "$SKILL" "SKILL.md exists"
for f in interview investigation opportunity-scoring safety contribution-workflow impact-report state; do
  assert_file "$REF/$f.md" "reference exists: references/$f.md"
done

for a in repository-analyst issue-pr-analyst bug-hunter security-analyst \
         performance-analyst feature-analyst career-matcher implementation-agent \
         qa-agent learning-mentor pr-assistant impact-reporter; do
  assert_file "$AGENTS/$a.md" "agent exists: $a.md"
done

for d in README.md LICENSE SECURITY.md CONTRIBUTING.md scripts/install.sh scripts/uninstall.sh tests/run_tests.sh; do
  assert_file "$REPO_ROOT/$d" "project file exists: $d"
done

# SKILL.md stays under the recommended 500 lines.
lines="$(wc -l < "$SKILL" | tr -d ' ')"
if [ "$lines" -le 500 ]; then t_pass "SKILL.md is concise ($lines <= 500 lines)"; else t_fail "SKILL.md is concise" "$lines lines"; fi

# Every reference file is discoverable from SKILL.md (progressive disclosure).
skill_text="$(cat "$SKILL")"
for f in interview investigation opportunity-scoring safety contribution-workflow impact-report state; do
  assert_contains "$skill_text" "references/$f.md" "SKILL.md links references/$f.md"
done

# Every agent appears in the orchestrator roster.
for a in repository-analyst issue-pr-analyst bug-hunter security-analyst \
         performance-analyst feature-analyst career-matcher implementation-agent \
         qa-agent learning-mentor pr-assistant impact-reporter; do
  assert_contains "$skill_text" "\`$a\`" "SKILL.md roster includes $a"
done

# Key safety content is present.
assert_contains "$skill_text" "disable-model-invocation" "manual-invocation protection referenced"
assert_contains "$skill_text" "HUMAN-SUPERVISED" "human-supervised mode declared"

summary_and_exit "structure"
