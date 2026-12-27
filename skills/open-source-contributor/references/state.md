# Workflow State and Resume

State makes the workflow interruptible and resumable, and prevents re-asking
questions the user already answered.

## Location

`<workspace>/state/osc-state.json` where workspace is
`~/osc-workspace/<owner>__<repo>/`.

## Directory layout

```
~/osc-workspace/<owner>__<repo>/
├── repo/           # clone of the target repository (upstream remote)
├── worktree/       # isolated implementation worktree + branch osc/<slug>
├── findings/       # findings per area + index.json + rejected.json
├── reports/        # qa-report.md, security-report.md, impact-report.md,
│                   # career-pack.md, benchmarks/
└── state/
    ├── osc-state.json
    └── profile.md  # approved contributor profile (full text)
```

## osc-state.json schema

```json
{
  "schema_version": 1,
  "skill_version": "1.0.0",
  "repo": {"owner": "...", "name": "...", "url": "...",
            "default_branch": "...", "license": "..."},
  "phase": "initialized",
  "gates": {
    "G0": {"status": "approved", "at": "ISO-8601"},
    "G1": {"status": "pending"},
    "G2": {"status": "pending"},
    "G3": {"status": "not-applicable"},
    "G4": {"status": "pending"},
    "G5": {"status": "not-applicable"}
  },
  "profile": {"career_field": "...", "experience_level": "...",
               "tech_known": [], "tech_learning": [], "tech_willing": [],
               "objectives": [], "interests": [], "ambition": "...",
               "time_budget": "...", "mentor_style": "...",
               "impact_preferences": [], "notes": ""},
  "selected_opportunity": null,
  "verification": {"confirmed": 0, "likely": 0, "refuted": 0},
  "implementation": {"worktree": "...", "branch": "osc/...",
                      "base_sha": "...", "files_changed": []},
  "qa": {"report": "reports/qa-report.md", "verdict": null},
  "security": {"report": "reports/security-report.md",
                "cloudflare_skill_present": false, "verdict": null},
  "submission": {"pr_url": null, "pr_number": null, "head_branch": null,
                  "fork": null},
  "followups": [],
  "history": [{"at": "ISO-8601", "event": "phase -> investigating"}]
}
```

Phase enum (in order):
`initialized, confirmed_repo, profile_approved, investigating,
findings_verified, awaiting_selection, implementing, qa, security_audit,
awaiting_acceptance, submitted, follow_up, reported, closed, aborted`.

Append to `history` at every phase transition and gate decision.

## Resume procedure

When invoked with `resume` (or when the user asks to continue an earlier
contribution):

1. Ask for the repository (or read it from the most recent workspace under
   `~/osc-workspace/` if exactly one exists).
2. Read `osc-state.json` and `profile.md`. If missing/corrupt, say so and
   start fresh — never guess state.
3. Summarize: repo, phase, gates passed, selected opportunity, PR URL if any.
4. Ask the user to confirm the resume point. Do not silently continue.
5. Continue the SKILL.md workflow from that phase. Approved gates stay
   approved; never re-ask G0–G4, but **always re-confirm G5** before any new
   push.
6. Re-verify the environment still exists (worktree, branch, remotes) before
   resuming implementation work; recreate what is missing from state.

## Follow-up log

Each follow-up appends to `followups`:
`{"at": "...", "kind": "ci|review|revision|push", "summary": "...",
"approval": "G5 approved by user", "result": "..."}` — this feeds the
maintainer-feedback section of the impact report.

## Cleanup

On `closed` (merged/closed/waived), offer to: keep everything (default),
archive the workspace (tar), or delete throwaway artifacts (worktree, clone)
while retaining `state/`, `findings/`, and `reports/`. Never delete without
explicit user approval.
