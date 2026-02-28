---
name: tdd-workflow
description: Enforce TDD workflow when implementing features, fixing bugs, or writing code. Use when user says "implement", "add feature", "create", "fix", "build". Ensures Spec → Test → Implement → Verify cycle.
---

# TDD Workflow - MANDATORY

Use this workflow for ALL code changes. No exceptions.

## The Cycle

```
SPEC → TEST → IMPLEMENT → VERIFY
```

### Step 1: SPEC (MUST BE A DOCUMENT)
**Create a specification file** at `specs/<feature_name>_spec.md`

The spec document MUST include:
- **Purpose:** Why does this feature exist?
- **Data Model:** Tables, fields, types, constraints
- **Functions:** For each function:
  - Name and signature
  - Input parameters with types and validation rules
  - Output with exact structure
  - Edge cases and error handling
- **Integration:** How it connects to existing code
- **Examples:** Concrete input/output examples with real values

**PLATINUM RULE — SPEC MAINTENANCE ⭐⭐⭐:**
1. The spec MUST be saved as a file (not just discussed in chat)
2. ALL main specs that reference the changed area MUST be updated
3. This includes: `retrigger_web_app_spec.md`, `retrigger_web_app_api.md`,
   `serve_cli_spec.md`, or any other parent/sibling spec affected
4. Spec updates are PART OF THE WORK — not optional, not "later"
5. A feature is NOT DONE until all specs are consistent

**STOP and get user approval on the spec document before proceeding to tests.**

### Step 2: TEST (Write FIRST)
```python
def test_feature_name(self):
    """Test: [what it tests]"""
    # Arrange
    input_data = ...

    # Act
    result = function_under_test(input_data)

    # Assert - SPECIFIC values, not just types!
    assert result == expected_value  # ✅ GOOD
    # assert result is not None       # ❌ BAD
```

**Test MUST fail first** with `NotImplementedError` or `AssertionError`.

### Step 3: IMPLEMENT
Write code to pass the tests, following the spec exactly.

### Step 4: VERIFY
```bash
pytest tests/path/to/test.py -v
mypy src/
pylint src/
```

## PROHIBITED

| Don't | Why |
|-------|-----|
| Write code before test | Violates TDD |
| `pytest.skip()` | False confidence |
| `# type: ignore` | Hides real issues |
| `# noqa` | Hides real issues |
| `assert x is not None` | Proves nothing |
| `assert isinstance(x, list)` | Empty list passes |

## REQUIRED

| Do | Example |
|----|---------|
| Exact assertions | `assert len(items) == 5` |
| Real fixtures | `tests/fixtures/` files |
| Specific values | `assert ("GET", "/api/users") in paths` |
| File verification | Read output files, check content |

## Quality Gates (ALL must pass)

```bash
pytest           # 100% pass
mypy src/        # No errors
pylint src/      # Score >= 9.0
black src/       # Formatted
isort src/       # Sorted
```

## Ask Before Proceeding

If implementing a feature, ask yourself:
1. "Do I have a failing test?" → If no, write test first
2. "Is my assertion specific?" → If vague, make it exact
3. "Would this catch a bug?" → If broken code passes, test is wrong

## NO MOCKS UNLESS EXPLICITLY APPROVED!!!
1. Mocking is a code smell
2. Mocks hide real issues
3. If you need to mock, ask for approval first!!!

## NO HARDCODED VALUES!!!
1. Hardcoded values hide real issues
2. Tests may fail if data changes
3. __If you need to use a hardcoded value, ask for approval first!!!__

## TESTS MUST VERIFY BUSINESS LOGIC!!! ⭐⭐⭐ CRITICAL

**This is the #1 purpose of tests. A test that doesn't verify business logic is WORTHLESS.**

### What "verify business logic" means:
- Tests must prove the FEATURE WORKS end-to-end, not just that code runs
- Tests must exercise the REAL production path, not a simplified mock
- Tests must verify OBSERVABLE OUTCOMES that matter to the business

### Examples:

**❌ BAD — tests infrastructure, not business logic:**
```python
# "Does the function return without crashing?"
def test_generate_report():
    result = generate()
    assert result is not None  # Proves NOTHING about business logic
```

**✅ GOOD — tests business logic end-to-end:**
```python
# "Does generate actually CREATE a report, and can dependent features USE it?"
def test_generate_then_find_errors_works():
    # 1. No report exists
    assert report_status()["exists"] is False
    # 2. Generate creates one
    generate_report()
    assert report_status()["exists"] is True
    # 3. Dependent feature NOW WORKS
    result = find_errors("pattern")
    assert result.status_code == 200  # Not 404!
```

### Rules:
1. **Every feature must have a test that proves the feature works**
2. **If feature A depends on feature B, test the chain A→B**
3. **Test the USER's workflow, not internal implementation details**
4. **If a user reported "X doesn't work", the test must reproduce that exact scenario**
5. **Integration tests > unit tests for business logic verification**

## ZERO SILENT FAILURES!!! ⭐⭐⭐ ABSOLUTE — NO EXCEPTIONS

**A function that fails silently is WORSE than a function that crashes. Silent failure = invisible bug = corrupted data = hours of debugging.**

### The Rule:
- **Every operation that can fail MUST fail LOUDLY** — raise an exception, return an error, log an error
- **NEVER swallow exceptions** — no bare `except: pass`, no `try/except` that returns default
- **NEVER trust exit codes alone** — verify the ACTUAL OUTPUT (file exists? has content? has correct structure?)
- **NEVER assume success** — if DB connection fails, the code MUST crash, not produce empty results

### In Tests:
- **Tests MUST detect silent failures** — don't just check status code, verify CONTENT
- **If a test passes too fast, it's suspicious** — real DB queries take time, real generation takes time
- **Verify output has REAL data** — a 200 OK with empty data is a SILENT FAILURE
- **Test the NEGATIVE case** — what happens when DB is down? When file is missing? It must CRASH, not silently succeed

### Examples:

**❌ SILENT DEATH — the worst bug:**
```python
def generate_report():
    try:
        data = query_database()  # Fails - no credentials
    except Exception:
        data = pd.DataFrame()    # Silently returns empty!
    data.to_excel("report.xlsx") # Creates empty file!
    return 0                     # "Success"!
```

**✅ LOUD FAILURE — the only acceptable behavior:**
```python
def generate_report():
    data = query_database()      # Fails → exception propagates → CRASH
    if data.empty:
        raise RuntimeError("No data returned from database")
    data.to_excel("report.xlsx")
    return 0
```

**❌ BAD TEST — doesn't catch silent failure:**
```python
def test_auto_generate():
    resp = post("/find-errors", json={"pattern": "X"})
    assert resp.status_code == 200  # Passes with EMPTY report!
```

**✅ GOOD TEST — catches silent failure:**
```python
def test_auto_generate():
    resp = post("/find-errors", json={"pattern": "X"})
    assert resp.status_code == 200
    # Verify report was ACTUALLY generated with REAL data
    status = get("/report/status")
    assert status["exists"] is True
    assert status["date"] is not None
    # Download and verify it has real sheets
    report = get("/report/download")
    assert len(report.content) > 1000  # Real report is not tiny
```

### In Production Code:
1. **DB connections MUST raise on failure** — never return empty defaults
2. **File operations MUST verify output** — check file size, check content
3. **API calls MUST check response body** — not just status code
4. **Config loading MUST fail if required values missing** — never use empty defaults for DB credentials
5. **Test environments MUST have same config as production** — copy .env, same DB access