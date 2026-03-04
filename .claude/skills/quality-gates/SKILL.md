---
name: quality-gates
description: Run quality gates (black, isort, mypy, pylint, pytest). Use "no tests" option to skip pytest. ALL gates must pass.
---

# Quality Gates - ALL MUST PASS

## The Gates

| Gate | Tool | Requirement |
|------|------|-------------|
| Formatting | black | Auto-fixed |
| Imports | isort | Auto-fixed |
| Types | mypy | No errors |
| Linting | pylint | Score > 9.0 |
| Tests | pytest | 100% pass |

## Quick Command (No Tests)

```bash
cd /Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/JDE/totals_comparison
black modules/ tests/ config.py run.py && isort modules/ tests/ config.py run.py && mypy modules/ config.py run.py && pylint modules/ config.py run.py --fail-under=9.0 --max-line-length=100
```

## Quick Command (With Tests)

```bash
cd /Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/JDE/totals_comparison
black modules/ tests/ config.py run.py && isort modules/ tests/ config.py run.py && mypy modules/ config.py run.py && pylint modules/ config.py run.py --fail-under=9.0 --max-line-length=100 && pytest -v
```

## Individual Gates

```bash
# Formatting
black modules/ tests/ config.py run.py

# Imports
isort modules/ tests/ config.py run.py

# Type checking
mypy modules/ config.py run.py

# Linting (score > 9.0)
pylint modules/ config.py run.py --fail-under=9.0 --max-line-length=100

# Tests
pytest -v
```

## If Any Fails

1. Fix the reported issues
2. Re-run the failing gate
3. Don't proceed until ALL pass

## NEVER

- Skip gates
- Use `# noqa` or `# type: ignore` to bypass
- Use `# pylint: disable` to bypass
- Lower the pylint threshold
- Mark tests as skip
- Ignore warnings because they are "pre-existing"

## ZERO SILENT FAILURES ⭐⭐⭐ ABSOLUTE

**Silent failure = invisible bug. Every operation MUST fail loudly.**

- DB connections MUST raise on failure — never return empty defaults
- File operations MUST verify output — check file exists, has content, has correct structure
- API calls MUST check response body — not just status code
- Config loading MUST fail if required values missing — never silently use empty defaults
- Test environments MUST have same config as production — same .env, same DB access
- If a test passes suspiciously fast, INVESTIGATE — it may be silently failing
