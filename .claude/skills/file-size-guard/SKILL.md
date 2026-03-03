---
name: file-size-guard
description: Enforce file size limits when creating or editing files. Use when writing code, creating files, or when files approach 300 lines. Maximum 300 lines per file.
---

# File Size Guard - 300 Line Limit

## The Rule

**Maximum: 300 lines / 10KB per file**

Tolerance: 300-400 lines if splitting causes excessive refactoring.

## Applies To

| File Type | Max Lines |
|-----------|-----------|
| Python (.py) | 300 |
| Tests | 300 |
| Markdown (.md) | 300 |
| Config/fixtures | 300 |

## Before Creating/Modifying Files

1. Estimate final size
2. If > 300 lines, split BEFORE writing
3. Each file = SINGLE RESPONSIBILITY

## Naming for Split Files — MEANINGFUL NAMES ONLY

**NEVER use generic names like `_part1`, `_part2`, `_part3`!**

Every split file MUST have a name describing its content/responsibility.

```
module.py           → module_core.py, module_runner.py, module_utils.py
comparator.py       → comparator_core.py, comparator_invoice_ops.py, comparator_processing.py
reporter.py         → reporter_kafka_rows.py, reporter_formatting.py, reporter_generator.py
test_feature.py     → test_feature_layout.py, test_feature_output.py
test_error_trends.py → test_error_trends_categories.py, test_error_trends_pareto.py
```

## Check Command

```bash
find . -name "*.py" -o -name "*.md" | xargs wc -l | sort -rn | head -20
```

## If File is Oversized

1. **STOP** - Don't continue adding
2. **Report** - Tell user file is oversized
3. **Propose split** - Suggest how to divide
4. **Get approval** - Wait for user OK
5. **Refactor** - Split the file

## Split Strategies

### For Python
- Extract classes to separate files
- Move utilities to `_utils.py`
- Separate tests by functionality

### For Markdown
- Split by section
- Use numbered parts: `01_intro.md`, `02_details.md`
- Create index file linking parts

## Warning Signs

| Lines | Status |
|-------|--------|
| < 200 | ✅ Safe |
| 200-300 | ⚠️ Watch |
| 300-400 | 🟡 Tolerance zone |
| > 400 | ❌ Must split |
