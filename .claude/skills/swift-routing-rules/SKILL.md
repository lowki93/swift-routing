---
name: swift-routing-rules
description: Project rules for swift-routing (Swift conventions and testing rules from ai-rules/). Load for any step that writes or reviews Swift code or tests in this repo.
---

# swift-routing rules

These are the project's codestyle rules. They are the source of truth: read the files, do not work from memory.

Resolve paths from the repository root of the checkout you are working in (the main checkout or a worktree; both contain `ai-rules/`).

## Always read

- `ai-rules/swift_conventions.md`: naming, structure and Swift conventions for all Swift code.

## Read when the task touches tests

- `ai-rules/testing.md`: Swift Testing structure (`struct` per domain, `enum` to group behaviors), naming (`givenX_whenY_thenZ` or `stateDescription_return_result`), stability rules and the test commands (one `--filter` run per target).

## Read when the task touches docs or articles

- `ai-rules/docc_articles.md`: DocC articles, placement and verification. Only for DocC work.

## Rules

- If a rule in these files conflicts with a skill or a brief, the rule file wins for this repo.
- Do not load the workflow files (`linear_flow.md`, `planning.md`, `versionning.md`, `medium_articles.md`) for code or review steps; they govern process, not code.
