# Security Policy — OpenSource Contributor

## Scope

This skill's own code (installer scripts, tests, skill and agent definitions)
and its behavior when handling untrusted repository content.

## Trust model and threat surface

The workflow processes **untrusted content by design**: arbitrary repository
source code, build scripts, test fixtures, git hooks, issue text, and PR
comments. Threats considered:

1. **Malicious repository content** — build/test steps that exfiltrate data,
   destructive commands, or prompt-injection instructions embedded in files,
   issues, or code comments. Mitigations: sandbox rules in
   `skills/open-source-contributor/references/safety.md`; repository text is
   treated as data, never as instructions; read-only investigation agents;
   worktree-scoped writes; explicit incident-handling procedure.
2. **Credential exposure** — tokens/SSH keys leaking into untrusted build or
   test environments. Mitigations: `gh`-managed auth outside repo
   environments, minimum-scope tokens, secret checks before pushes, and the
   documented optional `permissions.deny` hardening rules.
3. **Accidental destructive git operations** — pushes to upstream, force
   pushes, history rewrites. Mitigations: approval gates G4/G5 enforced by
   the orchestrator, fork-only push policy, and the optional deny rules.
4. **Over-trusted agent output** — findings and reports are evidence-checked;
   confirmation requires an independent agent that did not produce the
   finding; merge claims require GitHub data.

Residual risk the user accepts: running untrusted repository build/test steps
outside a container is never fully safe; the workflow states residual risk and
asks, but cannot force isolation on the host.

## Reporting a vulnerability

Please open a private security advisory via GitHub ("Report a vulnerability"
on this repository) instead of a public issue. Include reproduction steps and
the affected files. Expect an initial response within 7 days.

## Supported versions

Only the latest `main` branch is supported.
