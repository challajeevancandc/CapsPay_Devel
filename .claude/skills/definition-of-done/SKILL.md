---
name: definition-of-done
description: Verify work is truly complete before declaring done. Use when user asks "is it done?", "is it complete?", "finished?", or when about to say "implementation complete". Checks all 7 mandatory checkboxes.
---

# Definition of Done - MANDATORY CHECKLIST

## STOP! Before saying "done", EVERY item must be ✅

### The 7 Mandatory Checkboxes

| # | Checkbox | Question |
|---|----------|----------|
| 1 | Unit Tests | Do unit tests exist AND pass? |
| 2 | Integration Tests | Does it work WITH other components? |
| 3 | E2E Tests | Does it work in COMPLETE user flow? |
| 4 | Output Verification | Do E2E tests verify ALL outputs? |
| 5 | Fixture Updates | Are test fixtures updated? |
| 6 | Data Flow | Does data reach ALL components? |
| 7 | Output Artifacts | Do ALL generated files contain the data? |

## Fill This Table for EVERY Feature

```
FEATURE: [name]

| # | Status | Verification |
|---|--------|--------------|
| 1 | ✅/❌  | [unit test files] |
| 2 | ✅/❌  | [integration test files] |
| 3 | ✅/❌  | [E2E test files] |
| 4 | ✅/❌  | [outputs verified] |
| 5 | ✅/❌  | [fixture files updated] |
| 6 | ✅/❌  | [downstream components] |
| 7 | ✅/❌  | [output files checked] |

VERDICT: [X]/7 complete
```

### 8. PLATINUM RULE: Spec Maintenance ⭐⭐⭐
- Feature spec MUST be saved as a file (`specs/<name>_spec.md`)
- ALL main specs referencing the changed area MUST be updated
- A feature is NOT DONE until all specs are consistent

## Rules

- **< 7 checkboxes + spec maintenance = NOT DONE**
- Count ✅ marks honestly
- If ANY is ❌, work continues
- Don't say "done" until 7/7 + specs updated

## CRITICAL Rules - ALWAYS APPLY

### 1. REMOVE DEAD CODE
- Search for unused functions before declaring done
- Delete functions that are defined but never called
- Don't leave "backup" functions lying around
- If a function is replaced, DELETE the old one

### 2. TESTS MUST TEST THE ENTIRE PATH
- Unit tests are NOT enough
- Tests MUST verify the full call chain works
- If function A calls B calls C, test that A→B→C works
- Don't just test functions in isolation
- Integration tests verify components work TOGETHER
- If testing fails to catch a bug, ADD a test for that path

### 3. ALL VERIFICATION MUST BE AUTOMATED ⭐⭐⭐
- **NEVER rely on manual verification**
- "Need to run X to verify" = NOT DONE
- "Need to check output manually" = NOT DONE
- Every verification MUST have an automated test
- If output file needs checking, write a test that reads and verifies it
- If E2E flow needs testing, write an E2E test
- Manual verification is ZERO confidence - automate it!

## Common Failures

| Symptom | Missing Checkbox |
|---------|------------------|
| "Works locally but not in tests" | #2, #3 |
| "Data not appearing in output" | #6, #7 |
| "Test passes but feature broken" | #3, #4 |
| "Ground truth mismatch" | #5 |

## When to Use

- At START of implementation (plan what's needed)
- BEFORE saying "implementation complete"
- BEFORE saying "tests pass"
- When user asks "is it done?"
