---
name: audit
description: Audit test results against business rules and source code. Use when user says "audit", pastes test results, or asks to review test failures. MUST be evidence-based — NO GUESSING.
---

# Audit Skill — Evidence-Based Test Result Analysis

## PURPOSE

Analyze test results against BUSINESS RULES and SOURCE CODE to produce
a findings report based ONLY on confirmed root causes. NEVER guess.

## WHEN TO USE

- User says "audit" or "audit skill"
- User pastes test results (pass/fail output)
- User asks to review or explain test failures
- User asks "what's still broken?" or "what changed?"

## PLATINUM RULE: EVIDENCE FIRST, REPORT SECOND ⭐⭐⭐

**ALL evidence (test results, code) MUST be THOROUGHLY ANALYZED FIRST
against BUSINESS RULES. Reports MUST be generated based on FOUND ROOT
CAUSES — NEVER on guesses, assumptions, or stale information!**

## MANDATORY 7-STEP PROCESS

### Step 1: COLLECT EVIDENCE
- Read ALL test output — every failure, every error message
- Note actual vs expected values for each failure
- Note which tests PASSED (fixes may have landed)

### Step 2: READ THE SOURCE CODE
- GREP/READ the actual scripts and source files
- Check EVERY open finding's pattern in current code
- Do NOT rely on memory or previous sessions — READ THE CODE NOW

### Step 3: ANALYZE AGAINST BUSINESS RULES
- Compare evidence against regulatory requirements (CRA, IRS, etc.)
- Compare against specs and business logic documentation
- BUSINESS LOGIC is the SOURCE OF TRUTH — not reports, not scripts

### Step 4: IDENTIFY ROOT CAUSES WITH CODE EVIDENCE
- Trace each failure to its EXACT root cause in the code
- Cite specific code lines, SQL clauses, or logic errors
- Every root cause must have: file, line/section, what's wrong

### Step 5: CHECK FOR FIXED FINDINGS
- If a finding's root cause is NO LONGER in the code → FIXED
- If code was changed since last audit → RE-VERIFY from scratch
- Previous findings may be STALE — never copy blindly

### Step 6: UPDATE THE REPORT IMMEDIATELY
- Mark fixed findings as FIXED with evidence
- Update the failure map (test → finding)
- Update pass/fail counts
- Do NOT defer updates — do it NOW

### Step 7: EXPLAIN REMAINING FAILURES
- Only cite UNFIXED findings for remaining failures
- Each explanation must reference the root cause from Step 4
- Map every failing test to exactly one finding

## ABSOLUTE RULES

### NEVER DO:
- NEVER guess at root causes — FIND THEM in the code
- NEVER write findings based on assumptions or pattern-matching
- NEVER copy previous findings without re-verifying current code
- NEVER skip reading source files — "I think it's still broken" = UNACCEPTABLE
- NEVER report a finding without citing specific code evidence
- NEVER say "no change" without verifying the source files first
- NEVER leave a finding marked "Open" when the code shows it's fixed
- NEVER acknowledge a fix in conversation without updating the report
- NEVER rely on the user to tell you something is fixed — VERIFY YOURSELF

### ALWAYS DO:
- EVERY finding must have: (1) business rule violated, (2) code evidence, (3) root cause
- If code was changed, RE-VERIFY from scratch
- Proactively check source files on EVERY test result review
- When in doubt, READ MORE CODE — never guess less
- Update report artifacts IMMEDIATELY — not "later"
- Business logic (CRA rules, specs) is the source of truth
- Tests validate business logic. Reports document gaps. Both must stay accurate.

## OUTPUT FORMAT

```
AUDIT RESULTS — [date]
Test run: X passed, Y failed

FIXED SINCE LAST AUDIT:
- [Finding]: [evidence from code that it's fixed]

OPEN FINDINGS:
| # | Finding | Severity | Tests | Root Cause (with code evidence) |
|---|---------|----------|-------|---------------------------------|
| 1 | ...     | ...      | ...   | file:line — [specific issue]    |

FAILURE MAP:
| Failed Test | Finding | Root Cause |
|-------------|---------|------------|
| test_xxx    | F-N     | [specific] |

NEXT STEPS:
- [actionable recommendations per finding]
```

## COMMON MISTAKES TO AVOID

| Mistake | Correct Action |
|---------|----------------|
| "Same as last time" | RE-READ the code, verify each finding |
| "I think it's still broken" | GREP the pattern, SHOW the evidence |
| Reporting fix in chat only | UPDATE THE REPORT FILE immediately |
| Guessing from test name | READ the test, READ the source, TRACE the path |
| Stale finding carried over | VERIFY every open finding against current code |