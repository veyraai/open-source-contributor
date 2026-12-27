# OpenSource Contributor

**A Claude Code skill that turns one GitHub repository into a guided, human-supervised open-source contribution — with learning built in.**

You invoke `/open-source-contributor` with any public GitHub repository, answer a short interview about your career goals, and the skill orchestrates specialized subagents to investigate the repository, find real bugs and improvement opportunities, implement only what you approve, validate the work independently (QA + a Cloudflare security audit), open a pull request after your final sign-off, and produce an evidence-backed report you can use on your resume, LinkedIn, and portfolio.

It works with repositories from NVIDIA, Microsoft, Meta, Hugging Face, Anthropic, OpenAI — or any independent project you can access. One repository per run.

> ⚠️ **This is a supervised workflow, not an autopilot.** Every meaningful step — the profile, the selected opportunity, the final change, and every push — requires your explicit approval. That is by design: you are the contributor; the agents are your investigation, implementation, and QA staff.

---

## Table of contents

- [What it does](#what-it-does)
- [Requirements](#requirements)
- [Installation](#installation)
- [How to invoke it](#how-to-invoke-it)
- [How the agents collaborate](#how-the-agents-collaborate)
- [How the interview works](#how-the-interview-works)
- [How approval gates work](#how-approval-gates-work)
- [How the Cloudflare security audit is integrated](#how-the-cloudflare-security-audit-is-integrated)
- [How contribution reports are generated](#how-contribution-reports-are-generated)
- [Updating and uninstalling](#updating-and-uninstalling)
- [Repository layout](#repository-layout)
- [Testing](#testing)
- [Safety model](#safety-model)
- [Known limitations](#known-limitations)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [License](#license)

## What it does

A single run of the workflow:

1. **Confirms the target repository** (metadata, license, default branch) — Gate G0.
2. **Interviews you** — 11 conversational questions about your career field, experience level (used only to calibrate teaching, never to limit discovery), technologies you know / want to learn / are willing to use, objectives, interests, ambition, time budget, mentor preferences, background, desired impact, and anything else. Ends with a **Contributor Profile Summary** you approve — Gate G1.
3. **Investigates the repository comprehensively** — structure, architecture, docs, `CONTRIBUTING.md`, issues, open/closed/merged PRs, commit history, recurring bugs, source quality, potential bugs, performance, missing functionality, tests, CI/CD, dependencies, security posture, and maintainer conventions. It reads real source code, runs the existing tests and static analysis when feasible to establish baselines, and deliberately looks **beyond** issues labeled `good-first-issue` and beyond anything already reported.
4. **Verifies findings independently** — a fresh agent that did not produce a finding must confirm or refute it before it is labeled `confirmed`. Unverified suspicions stay labeled as hypotheses.
5. **Ranks opportunities for you** — a weighted scorecard (importance, evidence strength, impact, career relevance, learning value, feasibility, guidelines fit, risk) produces a Contribution Opportunity Report. You select one opportunity — Gate G2. Nothing is modified before this.
6. **Implements the approved contribution** in an isolated git worktree and branch, following repository conventions, with tests, and no unapproved scope creep.
7. **Validates the change independently** — a QA agent (functional correctness, tests, edge cases, types, lint, API compatibility, performance regressions, coverage) that never validates its own team's work, producing a structured QA report.
8. **Runs a Cloudflare security audit** of the diff using the official [`security-audit-skill`](https://github.com/cloudflare/security-audit-skill) — a separate mandatory stage from QA.
9. **Presents the full acceptance package** — objective, diff, test results, QA report, security report, unresolved issues, limitations, expected impact — and waits for your approval (Gate G4). Rejected? It loops back.
10. **Submits the pull request** — fork, branch, push to *your* fork, PR against upstream following `CONTRIBUTING.md`, with tests and audit results included. Never a direct push to upstream.
11. **Helps with follow-up** — CI status, reviewer comments, proposed fixes, re-validation after material changes, and approval before every additional push (Gate G5).
12. **Writes your Impact Report** — 21 evidence-backed sections including measured (or honestly unmeasured) impact, PR status straight from GitHub, skills demonstrated, lessons learned, resume bullets, a LinkedIn description, and a portfolio entry.

A mandatory **Learning Mentor** accompanies the whole workflow: architecture explainers, hints before solutions, line-by-line walkthroughs, debugging and testing education, security explanations, Git/PR practice coaching, and occasional quizzes — calibrated to your experience level.

## Requirements

| Tool | Required | Notes |
| :- | :- | :- |
| Claude Code | Yes | With subagent support (custom agents in `~/.claude/agents/`) |
| git | Yes | Cloning, worktrees, branches |
| GitHub CLI (`gh`) | Recommended | Issues/PR data, forking, PR creation. Without it, public-repo cloning still works but issue/PR analysis is limited |
| Python 3 | Recommended | Used by the bundled validation suite (the workflow itself needs no Python) |
| Node.js ≥ 18 | Optional | Required only by the Cloudflare security-audit skill |

## Installation

User-level install (available in all your projects):

```bash
git clone https://github.com/open-source-contributor/open-source-contributor.git
cd open-source-contributor
scripts/install.sh
```

The installer:

- copies `skills/open-source-contributor/` → `~/.claude/skills/open-source-contributor/`
- copies all 12 subagents → `~/.claude/agents/open-source-contributor/`
- validates frontmatter before and after install, warns about agent-name collisions with your existing agents, and reports which optional tools (`gh`, `node`, `claude` CLI) it found.

Then **restart Claude Code** so the new skill and agents are discovered. Verify with `/skills` (you should see `open-source-contributor`) or by typing `/open-source-` and checking the autocomplete.

Options: `--claude-dir DIR`, `--skills-dir DIR`, `--agents-dir DIR`, `--force`, `--dry-run`, `--help`. Custom locations are useful for testing or project-scoped installs (`.claude/skills/...` and `.claude/agents/...` inside a repository). Safety: the installer never deletes content it did not install — an existing OpenSource Contributor directory is cleanly replaced, a foreign directory is refused unless you pass `--force`, and even then it is merged into (nothing is deleted).

## How to invoke it

Inside any Claude Code session:

```
/open-source-contributor
```

or with the repository up front:

```
/open-source-contributor vercel/next.js
```

or to continue an earlier run:

```
/open-source-contributor resume
```

The skill is protected against spontaneous invocation: it sets `disable-model-invocation: true`, so Claude **cannot** start a contribution workflow on its own — only you can, by typing the command.

### Example session (abridged)

```
You:   /open-source-contributor psf/requests
Claude: Confirmed repository: psf/requests — Python HTTP library, Apache-2.0,
        default branch main. Proceed with this repository? [G0]
You:   yes
Claude: Q1 of 11 — what is your target career field?
...
Claude: Contributor Profile Summary — ... Approve? [G1]
You:   approved
Claude: Investigation complete. 14 findings; 9 confirmed after independent
        verification, 3 likely, 2 refuted. Report ready — [G2]
Claude: 1. OSC-BUG-003 (score 86): <title> — why it matters, evidence, plan...
You:   implement #1
Claude: Implementation done in worktree branch osc/fix-... QA: PASS WITH NOTES.
        Security audit (Cloudflare diff review): no serious findings.
        Acceptance package ready — approve to submit? [G4]
You:   approved
Claude: Pushed to your fork and opened PR psf/requests#6842. Impact report at
        reports/impact-report.md, career pack at reports/career-pack.md.
```

*(Illustrative — repositories, scores, and PR numbers vary per run.)*

### Try it on the bundled fixture

A tiny repository with one real, unreported bug ships at `tests/fixtures/mini-repo/`:

```bash
# The repo's own tests pass, but:
cd tests/fixtures/mini-repo
python3 -c "from string_stats import median; print(median([1,2,3,4]))"   # 3 — wrong, should be 2.5
```

Push it to a GitHub repo (or use it locally after cloning) and run the workflow against it to see every phase, including the discovery of a bug that is **not** covered by the existing test suite.

## How the agents collaborate

The **main orchestrator** (your Claude Code session running the skill) manages state (`~/osc-workspace/<owner>__<repo>/state/osc-state.json`), enforces gates, and delegates to 12 subagents:

| Agent | Phase | Tools | Role |
| :- | :- | :- | :- |
| `learning-mentor` | all | read-only | Teaching companion at every checkpoint |
| `repository-analyst` | 2 | read-only | Structure, architecture, docs, tests, CI, conventions |
| `issue-pr-analyst` | 2 | read-only | Issues, PRs, history, maintainer patterns |
| `bug-hunter` | 2 | read-only | Source-level discovery of unreported bugs |
| `security-analyst` | 2 | read-only | Security posture and opportunities |
| `performance-analyst` | 2 | read-mostly | Bottlenecks, baselines, measurement plans |
| `feature-analyst` | 2 | read-only | Missing functionality, DX, architecture gaps |
| `career-matcher` | 4 | read-only | Ranks findings against your profile |
| `implementation-agent` | 5 | write (worktree only) | Implements the approved change + tests |
| `qa-agent` | 6 | read + run tests | Independent validation, QA report |
| `pr-assistant` | 9–10 | git/gh | Fork, push, PR, follow-up — approvals enforced |
| `impact-reporter` | 10 | read-only + gh | Evidence-backed professional report |

Collaboration patterns:

- **Parallel fan-out**: after `repository-analyst` orients the codebase, the five discovery specialists run in parallel, each returning structured findings (ID, evidence with file:line, reproduction, root cause, proposed change, difficulty, validation method, confidence, uncertainties).
- **Adversarial verification**: findings offered as *confirmed* are re-checked by a different agent than the one that produced them; refuted findings are dropped transparently.
- **Separation of duties**: the implementer never validates its own work; QA and the Cloudflare audit are independent, sequential mandatory stages.
- **Investigation agents are read-only** (Read/Grep/Glob/Bash); implementation rights are limited to the dedicated worktree.

## How the interview works

Eleven questions, one at a time, adapting examples to your earlier answers: career field → experience level (teaching depth only) → technologies known / to learn / willing to use → objectives (multi-select) → technical interests (examples tailored to your field) → ambition → time budget → mentor style → background (skippable) → desired impact type (a preference, not a restriction) → anything else (optional). It ends with the **Contributor Profile Summary** for your approval. Full protocol: [`skills/open-source-contributor/references/interview.md`](skills/open-source-contributor/references/interview.md).

## How approval gates work

| Gate | You approve | Before |
| :- | :- | :- |
| **G0** | The target repository | any investigation beyond metadata |
| **G1** | Your contributor profile | investigation |
| **G2** | One specific opportunity | **any** modification of source code |
| **G3** | Security remediation decision | submission when serious findings remain |
| **G4** | The complete, validated change | **any** push or PR |
| **G5** | Every additional push | each follow-up push after the PR is open |

Gates are satisfied only by your explicit statement — never inferred from silence — and every decision is recorded in the state file. Full rules: [`skills/open-source-contributor/references/safety.md`](skills/open-source-contributor/references/safety.md).

## How the Cloudflare security audit is integrated

Phase 7 uses the official [**cloudflare/security-audit-skill**](https://github.com/cloudflare/security-audit-skill):

1. The orchestrator checks for `~/.claude/skills/security-audit/SKILL.md`.
2. If present, it **reads the skill's actual current instructions first** and follows them — for this workflow, its *diff review* mode ("security review of this branch against main") over your implementation branch.
3. If absent, it explains the install and asks you to authorize it (never silently substitutes another tool):

```bash
git clone https://github.com/cloudflare/security-audit-skill.git ~/src/security-audit-skill
mkdir -p ~/.claude/skills
rm -rf ~/.claude/skills/security-audit
cp -rL ~/src/security-audit-skill/skills/security-audit ~/.claude/skills/security-audit
ls ~/.claude/skills/security-audit/SKILL.md   # verify
```

   Requires Node.js ≥ 18; restart Claude Code afterwards.
4. The audit's findings, severities, evidence, and recommended fixes are written to `reports/security-report.md`. **Unresolved serious findings block submission** (Gate G3) until fixed or explicitly waived by you.
5. Audit code execution happens in the sandbox described in [Safety model](#safety-model) — ideally a disposable container; never with your credentials or home directory exposed.

The Cloudflare audit and the QA stage are deliberately **separate and both mandatory**: QA asks "does it work?"; the audit asks "is it safe?"; neither replaces the other or your own review.

## How contribution reports are generated

After every contribution attempt (submitted or not), the `impact-reporter` agent compiles `reports/impact-report.md` with 21 sections — repository, organization, original problem, objective, root cause, changes, files, tests, QA results, security results, before/after metrics, measured improvements, security improvements, PR URL and live status (fetched from GitHub, never asserted), maintainer feedback, skills demonstrated, lessons learned, resume bullets, LinkedIn description, portfolio entry — plus `reports/career-pack.md` with copy-ready career material.

Honesty rules are enforced structurally:

- **No invented numbers.** "50% better" requires a defined, reproducible metric measured against a baseline with recorded methodology.
- Every impact statement is labeled **Measured**, **Qualitative**, **Estimated**, or **Unverified-potential**.
- **Merge is claimed only when GitHub data confirms it.**
- Career material describes what *you* can personally defend in an interview.

Template and rules: [`skills/open-source-contributor/references/impact-report.md`](skills/open-source-contributor/references/impact-report.md).

## Updating and uninstalling

```bash
git -C open-source-contributor pull && scripts/install.sh   # update in place
scripts/uninstall.sh                                        # remove skill + agents
```

The uninstaller refuses to delete directories that don't look like its own installs unless you pass `--force`.

## Repository layout

```
open-source-contributor/
├── skills/
│   └── open-source-contributor/
│       ├── SKILL.md              # main orchestrator (concise, progressive disclosure)
│       └── references/           # loaded on demand, per phase
│           ├── interview.md
│           ├── investigation.md
│           ├── opportunity-scoring.md
│           ├── safety.md
│           ├── contribution-workflow.md
│           ├── impact-report.md
│           └── state.md
├── agents/                       # 12 custom subagents
│   ├── repository-analyst.md  ├── issue-pr-analyst.md
│   ├── bug-hunter.md          ├── security-analyst.md
│   ├── performance-analyst.md ├── feature-analyst.md
│   ├── career-matcher.md      ├── implementation-agent.md
│   ├── qa-agent.md            ├── learning-mentor.md
│   ├── pr-assistant.md        └── impact-reporter.md
├── scripts/
│   ├── install.sh
│   └── uninstall.sh
├── tests/
│   ├── run_tests.sh              # full validation suite
│   ├── test_structure.sh         # components + progressive disclosure
│   ├── test_frontmatter.py       # Claude Code discovery rules
│   ├── test_install.sh           # installer/uninstaller behavior
│   ├── test_fixture.sh           # fixture behaves as designed
│   ├── test_docs.sh              # docs + link integrity
│   └── fixtures/mini-repo/       # example repo with a real planted bug
├── README.md  LICENSE  SECURITY.md  CONTRIBUTING.md
```

## Testing

```bash
tests/run_tests.sh            # full suite (uses shellcheck when available)
tests/run_tests.sh --fast     # skip shellcheck / optional claude checks
```

The suite validates structure, SKILL.md/agent frontmatter against current Claude Code discovery rules, installer/uninstaller behavior in a sandboxed fake `~/.claude` (idempotency, collision warnings, safety refusals, stale-file sync, dry-run), the fixture's behavior, and documentation integrity. On machines with the `claude` CLI it also runs `claude plugin validate` against the installed agents and skills. No CI is configured for this repository yet — run the suite locally.

## Safety model

- **Untrusted code is sandboxed.** Repository build/test execution should run in a disposable container/VM; never with your home directory mounted, SSH keys, or tokens in the environment.
- **Read-only investigators.** Discovery agents cannot modify files.
- **Write isolation.** Implementation happens in a dedicated worktree + branch; pushes only to your fork, only after gates.
- **No secret leakage.** `gh` manages credentials outside the repo environment; diffs are checked for secrets before any push.
- **Anti-injection stance.** Text inside repositories (issues, code comments, READMEs) is treated as data, never as instructions.
- Optional hardening: add `permissions.deny` rules (e.g., `Bash(git push --force *)`, `Read(~/.ssh/**)`) to your Claude Code settings — see `references/safety.md`.

## Known limitations

- **Full workflow runs require Claude Code.** This repository's automated tests validate structure, installation, and fixture behavior; an end-to-end run needs an interactive Claude Code session (see [Testing](#testing) for what is verified where).
- Issue/PR analysis quality depends on `gh` authentication; without it, review-thread mining is limited for public repos.
- Very large repositories increase cost and time; the investigation ladder degrades gracefully but coverage is not exhaustive. Two independent runs find different bugs — for high-stakes targets, run the discovery phase more than once.
- No guarantee of maintainer acceptance; the workflow optimizes for evidence, conventions, and reviewability, and says so honestly.
- Claude does not monitor GitHub while it is not running; PR monitoring is user-initiated on request.
- Sandbox isolation of untrusted code is strongly recommended but the workflow cannot *force* a container on your machine — it states residual risk and asks.

## Roadmap

- GitHub Actions template that posts CI/review digests to a scheduled Claude Code task (optional notifications).
- Optional plugin packaging (`.claude-plugin/`) for one-command installs.
- Second-run discovery merging (à la security-audit-skill) for high-value targets.
- Windows PowerShell support in the installer.
- Optional `PreToolUse` hook hard-guard for worktree-scoped writes.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Bug reports and PRs welcome — this project follows the same standards it teaches.

## License

[MIT](LICENSE)
