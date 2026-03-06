# SPEC-16: RL-1 Continuous Slip Numbering Across Both EORs

**Status:** IMPLEMENTED ✅ (2026-03-05 — all tests passing)
**Date:** 2026-03-05
**Affects:** `Scripts/Year_End_Scripts/2025/Claude/CPY-4476 Canada RL-1 Script.sql`
**Depends on:** SPEC-15 (Modulus 7 check digit — IMPLEMENTED)

---

## Problem

Both EOR runs (CAPS=1, PAI=3) use the same hardcoded seed `32495001`. The second EOR's slip numbers duplicate the first's. Also, field 69 (`tax_slip_number_mag`) was blank — must equal field 77 (`tax_slip_number_ppr`).

## Fix

### Change 1: Add `@P_Starting_Slip_Number` parameter

```sql
@P_Starting_Slip_Number BIGINT = 32495001
```

### Change 2: Replace IDENTITY with plain column + computed `slipNumber`

```sql
[row_Num] BIGINT,
[slipNumber] AS (row_Num * 10 + (row_Num % 7)),
```

### Change 3: Auto-offset for EOR 3

When `@P_Eor_Id = 3`, the script counts EOR 1's distinct RL-1 employees
and offsets the starting slip number so EOR 3 continues the sequence:

```sql
IF @P_Eor_Id = 3
BEGIN
    DECLARE @eor1_count INT;
    SELECT @eor1_count = COUNT(DISTINCT ps.Eor_Employee_Id)
    FROM ... -- same paysheet/invoice/timecard/gross joins as main query
    WHERE ... AND ig.Eor_Id = 1 AND tcg.Work_State = 'QC' ...;
    SET @P_Starting_Slip_Number = @P_Starting_Slip_Number + @eor1_count;
END
```

### Change 4: CTE assigns sequential row numbers from parameter

```sql
;WITH numbered AS (
    SELECT row_Num, ROW_NUMBER() OVER (ORDER BY Eor_Employee_Id) AS rn
    FROM #taxes_RL_1
)
UPDATE numbered SET row_Num = @P_Starting_Slip_Number + rn - 1;
```

### Change 5: Output next starting number (new result set)

```sql
SELECT MAX(row_Num) + 1 AS next_starting_slip_number FROM #taxes_RL_1;
```

### Change 6: Field 69 (`tax_slip_number_mag`) populated

Was `SPACE(9)`, now `t.slipNumber` — matches field 77.

## Usage

- EOR 1 call: default `@P_Starting_Slip_Number = 32495001`, outputs next number
- EOR 3 call: script auto-detects EOR 1's count, offsets starting number, continues sequence
- No manual parameter passing required between runs

## Tests

- `test_rl1_slip_number.py` (9/9 passing) — check digit, sequencing, mag=ppr
- `test_rl1_slip_continuity.py` (6/6 passing) — both EORs run with default params, no manual override; verifies cross-EOR continuity, no duplicates, correct check digits
