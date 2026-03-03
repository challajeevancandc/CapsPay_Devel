---
name: investigate-issue
description: Investigate test failures, LLM issues, crashes, or bugs using facts from logs and saved prompts/responses. Use when tests fail, LLM behaves unexpectedly, timeouts occur, or user reports a bug. NO GUESSING - only facts from evidence.
---

# Issue Investigation Protocol

Use this skill when investigating test failures, crashes, timeouts, or unexpected LLM behavior.

## CRITICAL: No Guessing - EVIDENCE FIRST

### ❌ FORBIDDEN Responses (Path of Least Resistance GARBAGE)
- "LLM is non-deterministic"
- "We're out of tokens"
- "Prompt is too big"
- "Let's lower the threshold"
- "Let's try random prompt changes"
- **"Max iterations reached"** - unless PROVED with logs
- **"Recursion limit too low"** - unless PROVED with step count
- **"Network timeout"** - unless actual timeout in error trace
- **"Let's increase the limit"** - treating symptoms, not causes
- **"Let's retry more times"** - same garbage
- **"Timing issue"** - timing is NEVER the cause, it's a CODE BUG
- **"Kafka retention expired"** - we query by invoice ID, not time. VERIFY in Lenses!
- **"Data is stale/expired"** - lazy excuse. Query the actual source to verify!

### ✅ REQUIRED Before ANY Fix Proposal
1. Find the **ACTUAL error trace** - not assumptions
2. Identify the **EXACT line/message** that fails
3. Show the **ACTUAL data** that caused the failure
4. Explain **WHY** that data is wrong
5. Trace back to the **ROOT CAUSE** - not the symptom

### The Test
Before proposing a fix, ask yourself:
- "Do I have **PROOF** this is the cause?"
- "Can I show the **EXACT log/trace** that proves it?"
- "Am I treating the **ROOT CAUSE** or just a symptom?"

If you can't answer YES to all three → **KEEP INVESTIGATING**

## Step 1: Gather Facts

Check these sources for REAL data:

```bash
# Find LLM/debug logs
find . -name "*prompt*" -o -name "*response*" -o -name "*.log" | head -20

# Recent log files
ls -lt llm_prompts/ llm_responses/ logs/ 2>/dev/null | head -10
```

Read the relevant files to see what actually happened.

## Step 2: Red Flags Checklist

Look for these patterns in logs:

| Pattern | Meaning |
|---------|---------|
| "cannot locate" / "not found" | Missing data or misconfigured paths |
| Empty search results `{}` or `[]` | Index/cache not built or not passed |
| Same operation repeated 3+ times | LLM or code looping |
| Token/size count growing each iteration | Payload accumulation bug |
| `TimeoutError` or `ConnectionError` | Network/API config issue |
| Truncated output | Response size limits hit |

## Step 3: Verify Infrastructure

Before blaming LLM or prompt:

1. **Data initialized?** Check that required data structures are built
2. **Data passed correctly?** Check function parameters and state flow
3. **API config correct?** Check timeouts, retries, authentication
4. **Instructions clear?** Check prompts for ambiguity

## Step 4: Create Test First

Before implementing fix, create a test:

```python
def test_issue_description(self):
    """Reproduce: [exact issue]

    Evidence: [file/line from logs]
    Root cause: [what you found]
    """
    # Setup triggering the issue
    # Assert expected behavior
```

## Step 5: Implement Fix

Fix the ROOT CAUSE from Step 2, not symptoms.

## Step 6: Verify (User Runs Externally)

After investigation is complete, provide the command for user to run:

```bash
# Run specific test file
pytest tests/path/to/test_file.py -v --tb=short

# Run specific test class
pytest tests/path/to/test_file.py::TestClassName -v --tb=short

# Run specific test method
pytest tests/path/to/test_file.py::TestClassName::test_method -v

# Run full test suite
pytest tests/ -v --tb=short
```

**DO NOT run the test suite automatically** - always show the command and let user run externally.

When providing the command, replace placeholders with actual paths relevant to the issue being investigated.

## Evidence Locations

| Type | Location |
|------|----------|
| LLM prompts | `llm_prompts/` or similar |
| LLM responses | `llm_responses/` or similar |
| Test fixtures | `tests/fixtures/` |
| Ground truth | `**/ground_truth.py` or `**/*expected*` |
| Logs | `logs/`, `*.log`, or console output |
| State dumps | Check test output directories |
