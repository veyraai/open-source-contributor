# Phase 4 — Opportunity Consolidation and Scoring

Purpose: turn verified findings into a ranked Contribution Opportunity Report
and get an explicit user selection (Gate G2). Scoring is a transparent aid for
the user's decision — it is not a promise of maintainer acceptance. **Never
guarantee that maintainers will accept any contribution.**

## Hard filters (apply before scoring)

Drop or flag findings that:
- violate the repository's `CONTRIBUTING.md` or license,
- require more time than the user's stated budget by a wide margin (flag, do
  not silently drop),
- were refuted in verification,
- are pure style churn with no functional value,
- touch areas the maintainers have explicitly frozen (per issue/PR comments).

Serious security findings are **never** dropped: they are always offered, with
responsible-disclosure guidance if they should not be fixed publicly.

## Weighted rubric

Score each opportunity 1–5 per criterion, multiply by the weight, sum to a
0–100 total. Show the scorecard, not just the total.

| Criterion | Weight | What 5 looks like | What 1 looks like |
| :- | :- | :- | :- |
| Technical importance | 0.20 | Core correctness, security, or data-integrity issue | Cosmetic nit |
| Evidence strength | 0.15 | Confirmed with reproduction and failing test | Speculative hypothesis |
| Real-world impact | 0.20 | Affects many users or critical paths | Affects nobody measurable |
| Career relevance | 0.15 | Directly exercises the user's target-field skills | Unrelated to their field |
| Learning value | 0.10 | Teaches deeply, stretches the user appropriately | Nothing new |
| Feasibility | 0.10 | Clear reproduction, testable, fits tooling | Cannot be validated locally |
| Guidelines fit | 0.05 | Matches an explicit maintainer request | Maintainers signaled "don't" |
| Risk / effort | 0.05 | Small focused diff, low regression risk | Invasive, wide blast radius |

Tiers: **A** ≥ 80 (strongly recommend), **B** 65–79 (recommend), **C** 50–64
(possible), **D** < 50 (mention briefly, not recommended).

Adjustment rules:
- Career relevance uses the approved profile (Q1/Q3/Q5/Q10), never the
  experience level. Ambition (Q6) shifts the recommended tier, not the
  discovery set.
- If two opportunities tie, prefer the one with stronger evidence, then the
  one the Learning Mentor can teach better.

## Contribution Opportunity Report template

```markdown
# Contribution Opportunity Report — <owner/repo>

Investigation summary: <3–6 lines: size, stack, test baseline, CI health,
what could not be verified locally.>

## Recommended opportunities

### 1. <OSC-BUG-012> Fix <title>  — Score 87 (Tier A)
- **What:** <one-paragraph description>
- **Why it matters:** <users/maintainers consequence>
- **Evidence:** <confirmed — file:line, repro steps, failing test> / <likely — hypothesis>
- **Proposed implementation:** <what the change would accomplish, approach>
- **Files expected to change:** <list>
- **Skills exercised:** <...> · **Career fit:** <why, from profile>
- **Difficulty:** 3/5 · **Estimated effort:** <hours/days> vs budget <budget>
- **Validation plan:** <tests/benchmarks that would prove the fix>
- **Risks:** <...>

### 2. ...

## Also considered (Tier C/D) — one line each.

## Not actionable here — security findings to report responsibly, if any.

Select ONE opportunity to implement (or tell me to stop). Nothing in the
repository will be modified until you approve a specific opportunity.
```

## Selection (Gate G2)

1. Present the report. Answer questions (involve the Learning Mentor if the
   user wants depth on any option).
2. Record the user's selection verbatim, including any scope constraints they
   add ("fix A but don't touch B").
3. Write `state.selected_opportunity` (id + approved objective + constraints)
   to `osc-state.json`.
4. If the user selects zero opportunities, persist state and end the run
   gracefully — that is a valid outcome.
