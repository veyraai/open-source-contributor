# Phase 1 — Interview and Contributor Profile

Purpose: collect everything needed to (a) match opportunities to the user's
career, (b) calibrate the Learning Mentor, and (c) write an honest impact
report later. The interview is **conversational, one question at a time**.
Use the `AskUserQuestion` tool with sensible options plus free text; when the
answer is long-form, just ask in prose. Never re-ask a question the user has
already answered, and never ask two numbered questions in one message.

Adapt examples to the user's previous answers (e.g., tailor technical areas to
the chosen career field). Keep each question short. Total interview time should
feel like minutes, not an interrogation.

## Question sequence

**Q1 — Target career field.** "What is your target career field?" Examples:
AI Engineer, Software Engineer, Cybersecurity Engineer, Backend Developer,
Frontend Developer, DevOps Engineer, Data Engineer, or a custom field.

**Q2 — Experience level.** Beginner, intermediate, advanced, or professional.
After they answer, restate the rule: this only changes how much the Learning
Mentor teaches and explains — it never limits which repositories,
technologies, or ambitious opportunities are considered.

**Q3 — Technologies.** Three explicit categories:
1. Know now (languages, frameworks, tools).
2. Want to learn.
3. Willing to use for this contribution even if new.

**Q4 — Objectives for contributing.** Multiple selections allowed: strengthen
a resume; demonstrate expertise; learn new technologies; build a credible
contribution history; solve real-world problems; contribute to important
projects; develop professional relationships; other.

**Q5 — Technical areas of interest.** Provide examples adapted to Q1, e.g.:
- AI Engineer: inference performance, training pipelines, model APIs, data
  loading, quantization, GPU kernels, SDK ergonomics.
- Cybersecurity: input validation, auth/authz, sandboxing, supply chain,
  memory safety, protocol handling.
- Backend: API design, concurrency, databases, caching, reliability.
- Frontend: rendering, accessibility, bundling, state management, DX.
- DevOps: CI/CD, containers, observability, infrastructure-as-code.
This is a prioritization preference, not a restriction.

**Q6 — Ambition level.** Unrestricted opportunities / high-impact work /
balanced contributions / learning-focused work. Never use this answer to
prohibit difficult contributions; it only weights the ranking.

**Q7 — Time budget.** A few hours / several days / a week / several weeks / no
fixed deadline. This sets the estimated-effort ceiling for recommended
opportunities, not a discovery filter.

**Q8 — Learning Mentor style.** Default behaviors (confirm or adjust):
explanations, hints before solutions, code walkthroughs, implementation
reasoning, debugging help, testing education, occasional quizzes. Ask about
preferred depth and frequency; ask if quizzes are welcome.

**Q9 — Background (skippable).** Previous GitHub contributions, personal
projects, internships, professional experience. Offer to skip.

**Q10 — Desired impact type.** Security, performance, reliability, new
functionality, developer experience, documentation, architecture. This is a
prioritization preference, not a restriction.

**Q11 — Anything else (optional).** Open-ended: constraints, accessibility
needs, communication preferences, context about why this repository matters to
them.

## Contributor Profile Summary template

After Q11, render the profile in this shape and ask for approval (Gate G1):

```markdown
# Contributor Profile Summary

- **Repository:** <owner/repo>
- **Target career field:** <field>
- **Experience level:** <level> (used for teaching depth only)
- **Technologies known:** <list>
- **Technologies to learn:** <list>
- **Willing to use:** <list>
- **Objectives:** <prioritized list>
- **Technical interests:** <list>
- **Ambition:** <level> (ranking weight only)
- **Time budget:** <budget>
- **Mentor style:** <settings, incl. quiz frequency>
- **Background:** <summary or "not provided">
- **Preferred impact types:** <list>
- **Other notes:** <text or "none">

Is this accurate? Approve, or tell me what to change.
```

On approval: save the full profile to `<workspace>/state/profile.md`, embed a
condensed version (career field, level, tech lists, objectives, interests,
time budget, mentor style) in `osc-state.json`, and proceed to Phase 2.

On corrections: update and re-confirm once — do not loop through the whole
interview again.
