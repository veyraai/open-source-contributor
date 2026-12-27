# Phases 5–9 — Implementation, QA, Security, Acceptance, Submission

## Phase 5 — Implementation protocol

Setup (orchestrator or implementation-agent, from the workspace):

```bash
cd <workspace>/repo
git remote add upstream https://github.com/<owner>/<repo>.git   # if not present
git fetch upstream --tags
BASE=$(git rev-parse upstream/<default-branch>)
git worktree add -b osc/<short-slug> <workspace>/worktree "$BASE"
```

Brief the `implementation-agent` with: the approved objective verbatim (plus
user constraints), the finding JSON with verified evidence, the relevant
`CONTRIBUTING.md` rules, the language/framework conventions observed during
investigation, and the worktree path. Its rules:

- Understand the repository's conventions first (formatting, naming, test
  layout, commit message style — e.g., conventional commits or DCO sign-off).
- Implement the approved scope only. No unapproved features, no unrelated
  refactoring, no drive-by reformatting.
- Preserve existing behavior unless the approved objective requires changing
  it.
- Add or update tests that would fail before the change and pass after.
- Keep the diff focused and reviewable.
- Never push. Never commit secrets.
- Report: every file modified with a one-line reason, every behavioral change,
  every decision that a reviewer might question, and anything left undone.

Commit style: small logical commits, messages matching the repository's
convention, signed off if the repo requires DCO (`git commit -s`).

## Phase 6 — Independent QA protocol

The `qa-agent` works from the worktree **without** access to the
implementation agent's reasoning, and validates:

1. Functional correctness against the approved objective.
2. Unit tests (new and existing), integration tests, regression tests.
3. Edge cases and adversarial inputs the implementation may have missed.
4. Type checking and linting per repo config.
5. API compatibility (no unintended breaking changes).
6. Performance regression check against the Phase 2 baseline (when a
   benchmark exists).
7. Test coverage delta for the changed code.
8. The core question: **does the change actually solve the original problem?**

QA report (returned in full by the `qa-agent` and persisted by the
orchestrator to `<workspace>/reports/qa-report.md`) template:

```markdown
# QA Report — <opportunity id>
- Verdict: PASS | PASS WITH NOTES | FAIL
- Environment: <what could and could not run, and why>
- Commands run and results: <list with exit codes>
- New tests: <count, names>
- Existing tests: <pass/fail counts vs baseline>
- Edge cases probed: <list, incl. any that failed>
- Static analysis: <tool, result>
- Coverage delta: <if measurable>
- Performance: <comparison vs baseline or "not measurable because …">
- Does it solve the approved objective? <assessment>
- Defects found: <list or none>
- Limitations of this QA: <honest list>
```

Failed tests are investigated and either resolved (loop to Phase 5) or
clearly reported to the user — never hidden.

## Phase 7 — Security audit

Executed per `references/safety.md` (Cloudflare skill detection, invocation,
report). Output: `<workspace>/reports/security-report.md`. Unresolved serious
findings → Gate G3 decision.

## Phase 8 — Final acceptance package (Gate G4)

Present in this order, then wait for an explicit approve/reject:

1. Original approved objective (verbatim) + user constraints.
2. Summary of modifications (behavioral, not file-by-file).
3. Files changed (`git diff --stat` plus the full diff for review).
4. Test results (new + baseline comparison).
5. QA report (or a faithful summary + path).
6. Cloudflare security report (or a faithful summary + path).
7. Unresolved issues and limitations (QA + security + environment).
8. Expected impact — with honest labels: Measured / Qualitative / Estimated /
   Unverified-potential.

If rejected: capture feedback, loop to Phase 5, re-run QA and security on the
revised diff.

## Phase 9 — Submission protocol (only after G4)

Handled by `pr-assistant`:

1. Verify authentication: `gh auth status`. Check scopes; if missing, explain
   exactly what the user must run (`gh auth login`, fork permissions).
2. Determine ownership: if the user owns the upstream repo and policy allows,
   a branch + PR there is acceptable; otherwise fork
   (`gh repo fork <owner>/<repo> --clone=false`).
3. Push the contribution branch to the user's fork:
   `git push -u fork osc/<short-slug>`. Never push to upstream directly.
4. Open the PR against `upstream/<default-branch>` with a description that
   includes: problem, root cause, the change, test evidence, security audit
   outcome, and `Fixes #<issue>` when an issue exists.
5. Follow `CONTRIBUTING.md` precisely (templates, DCO/CLA, PR title style).
6. Save `state.pr_url`, `state.pr_number`, and branch names to
   `osc-state.json`.
7. If submission is impossible (auth, CLA, frozen repo), explain precisely
   what is missing and preserve everything locally (branch + patch file) so
   the user can submit manually.

PR body skeleton:

```markdown
## Problem
<from the approved objective>

## Root cause
<verified explanation>

## Changes
<behavioral summary>

## Testing
<test evidence, baseline comparison>

## Security review
<Cloudflare audit outcome for this diff>

## Checklist
- [ ] Followed CONTRIBUTING.md
- [ ] Tests added/updated
- [ ] No unrelated changes
```

## PR follow-up (Phase 10, user-initiated)

- CI status on request: `gh pr checks <n> -R <owner/repo>`,
  `gh run view <id> --log-failed`.
- Reviewer comments: `gh pr view <n> -R <owner/repo> --comments`; the
  Learning Mentor explains the feedback and what maintainers typically want.
- Material modifications requested → loop: implementation → QA → security →
  **Gate G5 approval before every push**.
- Be explicit: Claude does not monitor GitHub while it is not running.
  Suggest (as future enhancements) GitHub notifications or a scheduled
  Actions-based checker the user can adopt.
- On merge: record the merge commit via GitHub data only (`gh pr view --json
  state,mergedAt,mergeCommit`) — never claim a merge without that
  confirmation.
