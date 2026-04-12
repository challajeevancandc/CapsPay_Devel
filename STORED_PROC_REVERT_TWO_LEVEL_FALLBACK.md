# Stored Procedure Revert: Two-Level Fallback for PAI

## Overview
Reverted the stored procedure to use a two-level fallback for PAI resident_state (tax.state → Employee_Resident_State), removing the third fallback to tax.Work_State.

---

## Change Reverted

### What Was Removed
The third fallback `tax.Work_State` was removed from the COALESCE statement for PAI.

**Previous (3-level fallback)**:
```sql
COALESCE(tax.state, tch.Employee_Resident_State, tax.Work_State)
```

**Current (2-level fallback)**:
```sql
COALESCE(tax.state, tch.Employee_Resident_State)
```

---

## Current Logic (After Revert)

### CAPS (EOR_ID = 1)
```sql
WHEN tch.Eor_Id = 1 THEN tax.Work_State
```
- Uses work state directly
- No fallback needed

### PAI (EOR_ID = 3)
```sql
ELSE COALESCE(tax.state, tch.Employee_Resident_State)
```
- **Primary**: Uses billing tax `state` column
- **Fallback**: Uses employee resident state from address table
- **If both NULL**: Returns NULL (no third fallback)

---

## Impact of Revert

### Edge Case: Both tax.state and Employee_Resident_State are NULL
**Before Revert**: Would use tax.Work_State as final fallback  
**After Revert**: Will have NULL state value  

**Implication**: Records with NULL state will need to be handled or investigated separately.

---

## All Three Usages Reverted

✅ **1. resident_state Assignment** (Line 209)
```sql
COALESCE(tax.state, tch.Employee_Resident_State)
```

✅ **2. ROW_NUMBER() PARTITION BY** (Lines 229, 234)
```sql
COALESCE(tax.state, tch.Employee_Resident_State)
```

✅ **3. Geocode Lookup** (Line 249)
```sql
COALESCE(tax.state, tch.Employee_Resident_State)
```

All three usages are now consistent with the 2-level fallback approach.

---

## Files Modified

**File**: `D:\newcaps\CapsPayDB\Stored Procedures\CapsPay.usp_insert_cost_records_based_on_billing.sql`

**Changes**:
- Line 209: Reverted resident_state COALESCE to 2 levels
- Lines 229, 234: Already using 2-level fallback (unchanged)
- Line 249: Already using 2-level fallback (unchanged)

---

## Current State Resolution Flow

```
CAPS (EOR_ID = 1):
    → tax.Work_State (direct, no fallback)

PAI (EOR_ID = 3):
    → tax.state (primary)
    → If NULL: tch.Employee_Resident_State (fallback)
    → If both NULL: NULL (no further fallback)
```

---

## Validation

- [x] resident_state uses 2-level fallback
- [x] ROW_NUMBER() uses 2-level fallback
- [x] Geocode lookup uses 2-level fallback
- [x] All three usages consistent
- [x] CAPS uses tax.Work_State (correct)
- [x] No SQL syntax errors

---

## Status

✅ **Revert**: Complete  
✅ **Consistency**: All three usages match  
✅ **Logic**: 2-level fallback for PAI  
✅ **Validation**: No errors  

**Date**: April 12, 2026  
**Action**: Reverted to 2-level fallback ✅

