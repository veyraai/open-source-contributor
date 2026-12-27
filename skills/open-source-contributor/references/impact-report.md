# Phase 10 — Impact Report

The Impact Reporter is a mandatory core component. Produce
`<workspace>/reports/impact-report.md` at the end of **every** contribution
attempt (submitted or stopped), from evidence in the workspace only.

## Evidence and honesty requirements

- **Never invent impact percentages.** Do not claim "made the security system
  50% better" unless a clearly defined, reproducible metric produced exactly
  that number.
- Every measured claim needs: baseline, metric definition, methodology,
  after-measurement, comparison, limitations, and how to reproduce.
- Classify every impact statement:
  - **Measured** — instrumented before/after numbers with methodology.
  - **Qualitative** — defensible non-numeric statements ("adds coverage for
    an previously untested parser path").
  - **Estimated** — labeled reasoning ("likely reduces lookup time; not
    benchmarked here").
  - **Unverified-potential** — explicitly labeled as such.
- Never claim a merge unless GitHub data confirms it (`state: MERGED`,
  `mergeCommit`, `mergedAt`).
- Resume/LinkedIn/portfolio text must reflect **what the user personally
  did** (they directed, reviewed, and learned; Claude assisted). Use "I"
  statements only for things the user can defend in an interview.

## Report template (21 sections)

```markdown
# Contribution Report — <title>

1.  **Repository:** <name> — <URL>
2.  **Organization/company:** <owner> (independent project | org)
3.  **Original problem:** <the defect or gap, from verified evidence>
4.  **Contribution objective:** <verbatim from Gate G2 + user constraints>
5.  **Root cause:** <verified explanation>
6.  **Technical changes:** <behavioral summary>
7.  **Files/components changed:** <list with reasons>
8.  **Tests added:** <names + what each proves>
9.  **QA results:** <verdict, key numbers, path to qa-report.md>
10. **Security audit results:** <Cloudflare audit verdict, findings, path>
11. **Before-and-after metrics:** <baseline → after, with units and method>
12. **Measured performance/reliability improvements:** <or "none measured — here is why">
13. **Security improvements (evidence-backed):** <or "none claimed">
14. **Pull request URL:** <url or "not submitted">
15. **Current PR status:** <Open|Merged|Closed|not submitted, as of <date>, from GitHub data>
16. **Maintainer feedback:** <summary + how it was addressed, or "none yet">
17. **Skills demonstrated:** <mapped to the contributor profile>
18. **Lessons learned:** <from the Learning Mentor checkpoints and QA/security loops>
19. **Resume-ready bullet points:** <2–4 bullets, see rules below>
20. **LinkedIn-ready description:** <1 short paragraph, first person, honest>
21. **Portfolio-ready project entry:** <problem, approach, stack, outcome, evidence links>
```

## Measurement methodology (when improvements are claimed)

1. Establish the baseline (Phase 2: test suite, benchmark, coverage).
2. Define the metric precisely (what, units, conditions, dataset).
3. Record methodology (commands, environment, repetitions, variance).
4. Measure after implementation under identical conditions.
5. Compare and report the delta with its limitations.
6. Keep raw outputs in `<workspace>/reports/benchmarks/` for reproducibility.

If measurement was impossible, write exactly that and downgrade the claim to
Qualitative or Unverified-potential.

## Resume bullets — rules

- Lead with action verbs; name the technology and the concrete change.
- Include one verifiable artifact (PR URL) where possible.
- Never inflate: no "improved performance by X%" without the measurement.
- Scale honestly: "identified and fixed an input-validation bug in <repo>
  (<PR URL>)" is a strong, defensible bullet; "hardened the security of a
  major open-source project" is not, unless evidence supports it.

Examples (illustrative patterns, to be adapted to real evidence):

- "Fixed a <class> bug in <repository> (<language>, <LOC> change) that caused
  <concrete behavior>; added regression tests; PR: <URL>."
- "Performed independent QA and security review of the change using a
  structured audit workflow; <N> tests added, all passing in CI."

## Storage

- `<workspace>/reports/impact-report.md` — the full report.
- `<workspace>/reports/career-pack.md` — the resume bullets, LinkedIn
  description, and portfolio entry extracted for easy copying.
- Update `osc-state.json` (`phase: reported`) and offer the user a rendered
  walkthrough via the Learning Mentor.
