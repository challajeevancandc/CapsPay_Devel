# SPEC-15: RL-1 Slip Number Check Digit (Modulus 7)

**Status:** IMPLEMENTED ✅ (2026-03-05 — all 7 tests passing)
**Date:** 2026-03-05
**Affects:** `Scripts/Year_End_Scripts/2025/Claude/CPY-4476 Canada RL-1 Script.sql`

---

## Problem

The RL-1 script generates slip numbers using `BIGINT IDENTITY(324950010, 1)`, which increments the full 9-digit number by 1. This violates Revenue Quebec specifications — the 9th digit must be a check digit calculated via the Modulus 7 method.

**Current (Incorrect):** `324950010, 324950011, 324950012, 324950013...`
**Required (Correct):** `324950010, 324950021, 324950032, 324950043...`

## Revenue Quebec Rule

- Slip numbers are 9 digits
- First 8 digits = sequential number
- 9th digit = check digit = `8_digit_number % 7` (Modulus 7 method)
- Check digit cycles 0–6, never exceeds 6

### Vendor-Confirmed Examples

| 8-digit Sequential | % 7 | Check Digit | Full 9-digit Slip Number |
|--------------------|-----|-------------|--------------------------|
| 32495001 | 0 | 0 | 324950010 |
| 32495002 | 1 | 1 | 324950021 |
| 32495003 | 2 | 2 | 324950032 |
| 32495004 | 3 | 3 | 324950043 |
| 32495005 | 4 | 4 | 324950054 |
| 32495006 | 5 | 5 | 324950065 |
| 32495007 | 6 | 6 | 324950076 |
| 32495008 | 0 | 0 | 324950080 |
| 32495009 | 1 | 1 | 324950091 |
| 32495010 | 2 | 2 | 324950102 |
| 32495011 | 3 | 3 | 324950113 |
| 32495012 | 4 | 4 | 324950124 |
| 32495013 | 5 | 5 | 324950135 |
| 32495014 | 6 | 6 | 324950146 |

### Formula

```
9_digit_slip_number = 8_digit_base * 10 + (8_digit_base % 7)
```

## Fix — 3 Changes in CPY-4476

### Change 1: IDENTITY seed (line 330)

Store 8-digit base number only.

- **Current:** `[row_Num] BIGINT IDENTITY (324950010, 1)`
- **Corrected:** `[row_Num] BIGINT IDENTITY (32495001, 1)`

### Change 2: taxSlipnumber SELECT (line 517)

Compute 9-digit slip number with check digit.

- **Current:** `t.row_Num AS taxSlipnumber`
- **Corrected:** `t.row_Num * 10 + (t.row_Num % 7) AS taxSlipnumber`

### Change 3: .dat output CONCAT (line 664)

Same computation in the fixed-width output.

- **Current:** `[row_Num],`
- **Corrected:** `t.row_Num * 10 + (t.row_Num % 7),`

### No Change: ORDER BY (line 691)

`ORDER BY t.row_Num` — ordering by 8-digit base is correct, no change needed.
