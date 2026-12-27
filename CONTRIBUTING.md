# Contributing to OpenSource Contributor

Thanks for helping improve this skill. This project practices what it
teaches: evidence, focused changes, and tests.

## Development setup

```bash
git clone https://github.com/open-source-contributor/open-source-contributor.git
cd open-source-contributor
tests/run_tests.sh          # must pass before any PR
```

Optional but recommended: `shellcheck`, `python3` (with PyYAML for full
frontmatter parsing), and the `claude` CLI for the discovery check.

## Ground rules

1. **Run the test suite.** `tests/run_tests.sh` must pass; add tests for any
   behavior you add (structure, frontmatter rules, installer behavior, docs).
2. **Keep SKILL.md concise.** The orchestrator file should stay under 500
   lines; put detail in `references/` and load it per phase (progressive
   disclosure).
3. **Agent files are self-contained.** Subagents cannot rely on skill
   reference files, so each agent's method and output contract lives in its
   own file. Duplicated contracts (e.g., the finding schema) are intentional.
4. **Frontmatter discipline.** Only documented Claude Code fields; agents
   need `name` + `description`; names must not contain `:`; keep
   `disable-model-invocation: true` on the main skill.
5. **Safety gates are non-negotiable.** PRs must not weaken approval gates
   (G0–G5), read-only restrictions on investigators, or the Cloudflare-audit
   requirement. Proposals to change them need clear motivation.
6. **Honest documentation.** No invented benchmark claims, no "tested"
   statements for things that were not run.
7. Commit messages follow Conventional Commits (`feat:`, `fix:`,
   `docs:`, `test:`, `refactor:`).

## Pull requests

- One logical change per PR; keep diffs reviewable.
- Describe what changed, why, and how you validated it (paste test output).
- Update `README.md` when behavior or structure changes.
- New agent files must be added to `tests/test_structure.sh` and, if they
  change the roster, to `SKILL.md`'s agent table.

## Reporting issues

Include: what you invoked, the repository (if applicable), the phase, expected
vs actual behavior, and any state file / log excerpts (redact secrets).
