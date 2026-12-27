# Phases 2–3 — Repository Investigation and Verification

Goal: build a truthful, evidence-backed picture of the repository and discover
real contribution opportunities — including ones **not yet reported by anyone**.
Investigate actual source code, never just the README or issue labels. Do not
restrict discovery to `good-first-issue`.

## Data collection playbook

Prefer `gh` (authenticated) and fall back gracefully:

- `gh repo view <owner/repo> --json name,owner,description,primaryLanguage,licenseInfo,defaultBranchRef,stargazerCount`
- `gh api repos/<owner>/<repo>/contents` and raw file reads via the clone
- `gh issue list -R <owner/repo> --state open --limit 100 --json number,title,labels,author,createdAt`
- `gh pr list -R <owner/repo> --state all --limit 100 --json number,title,state,author,reviews`
- `gh pr view <n> -R <owner/repo> --comments` (maintainer review patterns)
- `gh api repos/<owner>/<repo>/commits?per_page=50` (history, cadence, hotspots)
- `gh run list -R <owner/repo> --limit 20` (CI health)

Without `gh`: use the local clone (`git log`, `git shortlog -sn`,
`git log --numstat`), and `WebFetch` on public GitHub pages for issues/PRs.
Record which signals were unavailable and why in the investigation summary.

## Checklist (all 18 areas)

Delegate to agents as mapped in SKILL.md; the orchestrator consolidates.

1. Repository structure — tree, size, module layout.
2. Architecture and modules — how components interact, entry points.
3. Languages and frameworks — versions, build system, lockfiles.
4. README and technical documentation — stated invariants vs reality.
5. CONTRIBUTING.md and contribution rules — commit style, DCO/CLA, test
   requirements, PR etiquette. **These rules bind the implementation.**
6. Open issues — themes, unassigned tractable ones, stale ones.
7. Open, closed, and merged PRs — what gets accepted vs rejected, and why.
8. Commit history — hotspots, fix frequency, churn.
9. Previously fixed and recurring bugs — regression patterns.
10. Source-code quality — error handling, complexity, dead code, TODO/FIXME.
11. Potential bugs — from reading source (bug-hunter).
12. Performance bottlenecks — algorithms, I/O, memory, N+1s, lock contention.
13. Missing functionality — gaps users complain about, incomplete features.
14. Testing infrastructure — framework, coverage gaps, flaky tests.
15. CI/CD pipelines — what CI enforces, how long, what it misses.
16. Dependencies — outdated, vulnerable, or heavy dependencies.
17. Existing security posture — validation, auth, secrets handling, sandboxing.
18. Maintainer conventions and review feedback — tone, expectations, response
    time.

## Environment setup and baselines (feasibility ladder)

Attempt in order; stop at the first level that works and record the level:

1. Shallow clone: `git clone --depth 50 https://github.com/<owner>/<repo>.git <workspace>/repo`
2. Identify the toolchain (language version managers, package managers).
3. Install dependencies **inside the sandbox** (see safety.md): venv,
   `npm ci`, `cargo build`, etc. Skip heavyweight native builds that fail;
   document why.
4. Run the existing test suite: record pass/fail counts and runtime — this is
   the **baseline**.
5. Run relevant static analysis the repo itself uses (linters, type checkers).
6. Reproduce at least one reported bug from the issues, when feasible.
7. Run a representative benchmark if the repo has one (performance baseline).
8. Examine coverage configuration if present.

If a step cannot be done, say so plainly in the investigation summary and in
the QA report ("tests could not be run locally because …; CI status used
instead"). Never fabricate baseline numbers.

## Finding contract

Every discovery agent returns findings as a JSON array (and the orchestrator
saves them under `<workspace>/findings/<area>.json`, one file per area plus
`findings/index.json`). Required fields per finding:

```json
{
  "id": "OSC-<AREA>-<NN>",          // AREA: REPO, ISSUE, BUG, SEC, PERF, FEAT
  "title": "short imperative title",
  "description": "what is wrong or missing",
  "evidence": [
    {"file": "src/x.py", "lines": "120-135", "snippet": "...",
     "source": "file read | gh api | test run | doc"}
  ],
  "reproduction": "steps or null",
  "root_cause": "explanation, or null when only a hypothesis exists",
  "hypothesis": "when root cause is unproven",
  "impact": "concrete consequence for users/maintainers",
  "proposed_change": "what the improvement would do",
  "skills_required": ["..."],
  "career_relevance": {"field": "...", "why": "..."},
  "difficulty": 3,                   // 1 (trivial) – 5 (hard)
  "estimated_effort": "hours | days",
  "validation_method": "how it would be proven fixed",
  "confidence": "confirmed | likely | speculative",
  "verification": {"verifier": "agent-name", "verdict": "pending",
                    "notes": ""},
  "uncertainties": ["what could make this wrong"]
}
```

Rules: evidence must cite real files and line ranges from the clone; a finding
without evidence is discarded; "confirmed" may only be set after Phase 3
verification (except for facts directly observed, e.g. a failing test).

## Phase 3 — Independent verification

For each finding that will be offered to the user as `confirmed`:

1. Dispatch a **fresh read-only specialist that did not produce the finding**
   (e.g., a bug-hunter finding is verified by `repository-analyst` or
   `security-analyst`, and vice versa). Give the verifier the finding JSON and
   the clone path; ask it to actively try to **refute** the finding.
2. Set `verification.verdict` to `confirmed`, `refuted`, or `uncertain` with
   notes. Refuted findings are dropped (kept only in `findings/rejected.json`
   for transparency). Uncertain findings downgrade `confidence` to `likely`.
3. Never let the producing agent verify its own finding.
4. Re-check duplicates and overlaps after verification; merge related findings
   into one with combined evidence.

The consolidated output of Phase 3 is `<workspace>/findings/index.json` —
one entry per surviving finding with id, title, confidence, difficulty,
estimated effort, and one-line impact. This index feeds Phase 4.
