# SPEC-16: RL-1 Continuous Slip Numbering Across Both EORs

**Status:** APPROVED
**Date:** 2026-03-05
**Affects:** `Scripts/Year_End_Scripts/2025/Claude/CPY-4476 Canada RL-1 Script.sql`
**Depends on:** SPEC-15 (Modulus 7 check digit — IMPLEMENTED)

---

## Problem

Both EOR runs (CAPS=1, PAI=3) use the same hardcoded seed `32495001`. The second EOR's slip numbers duplicate the first's.

## Fix

Add a `@P_Starting_Slip_Number` parameter. Replace IDENTITY with manual row numbering using that parameter. Output the next available number at the end so the EOR 3 call can continue the sequence.

### Change 1: Add parameter (line 5 area)

```sql
@P_Starting_Slip_Number BIGINT = 32495001
```

### Change 2: Replace IDENTITY with plain column (line 330)

Current:
```sql
[row_Num] BIGINT IDENTITY (32495001, 1),
```

Corrected:
```sql
[row_Num] BIGINT,
```

### Change 3: Assign row numbers after INSERT (after line 354)

```sql
;WITH numbered AS (
    SELECT row_Num, ROW_NUMBER() OVER (ORDER BY Eor_Employee_Id) AS rn
    FROM #taxes_RL_1
)
UPDATE numbered SET row_Num = @P_Starting_Slip_Number + rn - 1;
```

### Change 4: Output next starting number (end of script, before cleanup)

```sql
SELECT MAX(row_Num) + 1 AS next_starting_slip_number FROM #taxes_RL_1;
```

### No other changes

- SPEC-15 formula unchanged: `row_Num * 10 + (row_Num % 7)`
- All `@P_Eor_Id` logic unchanged
- Script stays single-EOR per execution

## Usage

- EOR 1 call: uses default `@P_Starting_Slip_Number = 32495001`, outputs next number
- EOR 3 call: receives next number as `@P_Starting_Slip_Number`, continues sequence
