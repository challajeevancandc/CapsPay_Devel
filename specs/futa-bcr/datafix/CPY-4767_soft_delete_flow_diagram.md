# CPY-4767: Soft Delete Implementation Flow Diagram

## Execution Flow Comparison

### Preview Mode (`@P_Execute_Insert = 0`)

```
┌─────────────────────────────────────────────────────────────┐
│                    START PROCEDURE                          │
└───────────────────────────┬─────────────────────────────────┘
                            │
                            ▼
                    ┌───────────────┐
                    │  BEGIN TRY    │
                    └───────┬───────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │   Check @P_Execute_Insert = 1?        │
        │   (Begin Transaction)                 │
        └─────────────────┬─────────────────────┘
                          │
                          ├─── NO (Preview Mode)
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   SKIP STEP 0: Soft Delete             │
        │   (No database modifications)          │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Collect Base Data (#tch_keys)       │
        │   - Join Pay_Sheet → Invoice_Group    │
        │   - Join → Timecard_Header             │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Populate #BaseData with Billing      │
        │   - Join Billing Tax records           │
        │   - Apply chronological ordering       │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Exclude Existing Cost Records        │
        │   (Important in Preview mode)          │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Preview CTE: Calculate Capping       │
        │   - Running totals                     │
        │   - Apply $7,000 wage cap              │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   SELECT Results (No INSERT)           │
        │   - Returns preview data               │
        │   - Shows what would be inserted       │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   PRINT: "Preview complete: X records  │
        │   would be inserted"                   │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
                   ┌──────────┐
                   │  RETURN  │
                   └──────────┘
```

---

### Execute Mode (`@P_Execute_Insert = 1`)

```
┌─────────────────────────────────────────────────────────────┐
│                    START PROCEDURE                          │
└───────────────────────────┬─────────────────────────────────┘
                            │
                            ▼
                    ┌───────────────┐
                    │  BEGIN TRY    │
                    └───────┬───────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │   Check @P_Execute_Insert = 1?        │
        │   (Begin Transaction) ✓               │
        └─────────────────┬─────────────────────┘
                          │
                          ├─── YES (Execute Mode)
                          │
                          ▼
        ╔════════════════════════════════════════╗
        ║   STEP 0: SOFT DELETE                  ║
        ║   Existing Cost Records                ║
        ╚════════════════╤═══════════════════════╝
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   UPDATE Ps_Eor_Tax SET:               │
        │   - Is_Deleted = 1                     │
        │   - Updated_On = GETDATE()             │
        │   - Updated_By = @P_Updated_By         │
        │   - Update_Count = Update_Count + 1    │
        │                                        │
        │   WHERE:                               │
        │   - Tax_Type_Id = 13341                │
        │   - Eor_Id = @P_Eor_Id                 │
        │   - Pay_Year = @P_Pay_Year             │
        │   - Is_Deleted = 0                     │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   SET @RowsDeleted = @@ROWCOUNT        │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   PRINT: "Soft deleted X records"      │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ╔════════════════════════════════════════╗
        ║   STEP 1: INSERT NEW RECORDS           ║
        ╚════════════════╤═══════════════════════╝
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Collect Base Data (#tch_keys)       │
        │   - Join Pay_Sheet → Invoice_Group    │
        │   - Join → Timecard_Header             │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Populate #BaseData with Billing      │
        │   - Join Billing Tax records           │
        │   - Apply chronological ordering       │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Exclude Existing Cost Records        │
        │   (Redundant after soft delete,        │
        │    kept for safety)                    │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Recursive CTE: Calculate Capping     │
        │   - Running totals                     │
        │   - Apply $7,000 wage cap              │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   INSERT INTO Ps_Eor_Tax               │
        │   - New cost records                   │
        │   - Calculated amounts                 │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   SET @RowsInserted = @@ROWCOUNT       │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   COMMIT TRANSACTION                   │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   EXECUTION SUMMARY:                   │
        │   - Soft deleted: X records            │
        │   - Inserted: Y records                │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
                   ┌──────────┐
                   │  RETURN  │
                   └──────────┘
```

---

## Error Handling Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    Any Error Occurs                         │
└───────────────────────────┬─────────────────────────────────┘
                            │
                            ▼
                    ┌───────────────┐
                    │  BEGIN CATCH  │
                    └───────┬───────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │   Check @@TRANCOUNT > 0?              │
        └─────────────────┬─────────────────────┘
                          │
                          ├─── YES
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   ROLLBACK TRANSACTION                 │
        │   (Undoes both soft delete and insert) │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Cleanup temp tables                  │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   Capture and PRINT error details      │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
        ┌────────────────────────────────────────┐
        │   RAISERROR (Re-throw)                 │
        └─────────────────┬──────────────────────┘
                          │
                          ▼
                   ┌──────────┐
                   │  RETURN  │
                   │  (-1)    │
                   └──────────┘
```

---

## Key Differences Between Modes

| Aspect | Preview Mode | Execute Mode |
|--------|-------------|--------------|
| **Transaction** | No transaction | BEGIN TRANSACTION |
| **Soft Delete** | ❌ Skipped | ✅ Executed |
| **Database Changes** | None | Soft delete + Insert |
| **Output** | SELECT with preview columns | INSERT into Ps_Eor_Tax |
| **Return Message** | "Preview complete: X records would be inserted" | "Soft deleted: X, Inserted: Y" |
| **Rollback on Error** | N/A (no transaction) | ✅ Yes |

---

## Transaction Boundaries

### Execute Mode Transaction Scope

```
BEGIN TRANSACTION
│
├─ STEP 0: Soft Delete Existing Records
│  └─ UPDATE Ps_Eor_Tax SET Is_Deleted = 1 WHERE...
│
├─ STEP 1: Insert New Records
│  ├─ Build #tch_keys temp table
│  ├─ Build #BaseData temp table
│  └─ INSERT INTO Ps_Eor_Tax SELECT FROM RecursiveCTE...
│
└─ COMMIT TRANSACTION
   (Or ROLLBACK on error)
```

**Important Notes:**
- Both soft delete and insert occur in the **same transaction**
- If either step fails, **both are rolled back**
- This ensures **atomic execution** (all or nothing)
- Database state is never left in an inconsistent state

---

## Soft Delete JOIN Path

Shows how the soft delete UPDATE statement navigates to find matching records:

```
Ps_Eor_Tax (pet)
    │
    │ [pet.Timecard_Header_Id]
    │
    ▼
Tc_Timecard_Header (tch)
    │
    │ [tch.Pay_Sheet_Id]
    │
    ▼
Ps_Pay_Sheet (ps)
    │
    │ [ps.Invoice_Group_Id]
    │
    ▼
Pr_Invoice_Group (ig)
    │
    │ [ig.Eor_Id = @P_Eor_Id]
    │
    └─ Provides: Eor_Id for filtering

WHERE Filters Applied:
├─ pet.Tax_Type_Id = @P_Tax_Type_Id (13341)
├─ ig.Eor_Id = @P_Eor_Id (1 or 3)
├─ YEAR(ps.Pay_Year_Month / 100) = @P_Pay_Year (2025 or 2026)
└─ pet.Is_Deleted = 0 (only active records)
```

---

## Typical Execution Output

### Preview Mode Output Example

```
========================================
PREVIEW MODE - No data will be inserted
========================================

(Results returned as SELECT with debug columns)

Preview complete: 150 cost records would be inserted.
To execute the insert, set @P_Execute_Insert = 1
```

### Execute Mode Output Example

```
========================================
STEP 0: Soft deleting existing cost records
========================================
Soft deleted 150 existing cost records.

========================================
STEP 1: Inserting cost records
========================================

========================================
EXECUTION SUMMARY:
========================================
Soft deleted: 150 existing cost records
Inserted: 150 new cost records
========================================
```

---

## Date: April 7, 2026
## Ticket: CPY-4767
## Component: FUTA BCR Cost Records - Soft Delete Implementation

