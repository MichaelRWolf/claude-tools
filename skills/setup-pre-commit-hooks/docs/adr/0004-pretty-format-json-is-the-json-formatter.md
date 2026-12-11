# ADR-0004: Use `pretty-format-json` as the only JSON formatter

**Status:** Accepted

## Context

Repos that commit JSON want key order normalized. Two tools can do it: the pre-commit-hooks `pretty-format-json` hook, and Python's `python3 -m json.tool --sort-keys`. Choosing between them per task caused inconsistent results. The snippet in `snippets/json.yaml` and SKILL.md also listed `--sort-keys` for `pretty-format-json`, which is not a valid flag. The hook would reject that argument.

## Decision

Use `pretty-format-json` from pre-commit-hooks for all repo JSON formatting. Configure it with `--autofix` only. The hook sorts keys by default, so no sort flag is needed. Use `--no-sort-keys` only when the original order must be kept.

Do not use `python3 -m json.tool` to reformat repo JSON. It has different flags and does not match the hook.

## Alternatives considered

**`python3 -m json.tool --sort-keys`** -- rejected. It is a second formatter with different flags. Running it by hand produces output the hook may then rewrite again.

**`jq -S .`** -- rejected. It is not in the pre-commit config, so it adds a tool the hook pipeline does not run.

## Consequences

- One formatter. Hand-run output matches what the hook writes at commit time.
- The `--sort-keys` reference is removed from SKILL.md. The snippet keeps `--autofix` only.
- If a future pre-commit-hooks release changes the default sort behavior, revisit this ADR.
- The number follows the repo-wide sequence (ADR-0001 to ADR-0003 live in `docs/adr/`), so IDs stay unique across both logs.
