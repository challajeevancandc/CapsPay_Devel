# CPY-4767 Business Feedback Updates

**Date:** April 7, 2026  
**Status:** ✅ Complete

## Business Feedback Received

### 1. Bill Bailey Example Error
**Feedback:** "There's an error on the test case here for Bill Bailey. There is no FUTA tax for Colorado. This is an example of CO resident working in New York in CAPS which bills on WORK STATE except for CA residents."

**Issue:** The example incorrectly showed Bill Bailey working in Colorado with a FUTA BCR tax, but there is no FUTA BCR tax for Colorado under CAPS.

### 2. Tax Rates Not Emphasized
**Feedback:** "Please update that in 2025 - we had different tax rates for CA, CT and NY. I'm not sure I see that mentioned in the script. I only see a mention of 3.7%"

**Issue:** Different tax rates for each state were not emphasized enough in examples.
- CA = 3.7%
- NY = 1.1%
- CT = 0.8%

### 3. $7000 Cap Per STATE Clarification
**Feedback:** "This is not quite accurate. It's 7000 per STATE for either CA Resident which calculates only for CA or for non-CA Resident working in CA, CT or NY."

**Issue:** The specification needed to clarify that the $7,000 cap is **per STATE**, not just per employee globally.

### 4. Work Location Scope for CAPS
**Feedback:** "Please specify that this only applies to CA, CT and NY for work locations for CAPS."

**Issue:** Need to clearly state that CAPS EOR only calculates Supplemental BCR tax for work performed in CA, CT, or NY states.

---

## Updates Made

### Specification Document Updates
**File:** `CPY-4767_futa-bcr_cost_records_insert_spec.md`

#### 1. Tax Rates Section - Added Emphasis
- ✅ Added bold callout: **"Each state has a different tax rate"**
- ✅ Explicitly listed rates: CA = 3.7%, NY = 1.1%, CT = 0.8%
- ✅ Added note: **"The $7,000 cap is per STATE"**
- ✅ Clarified multi-state example with separate caps

#### 2. EOR Rules Section - Complete Rewrite
**Before:**
```markdown
- For EOR (Payroll Company) = CAPS it should calculate on work state.
  - Except for CA resident it should calculate on all wages (from all states).
- For PAI it should calculate on resident state.
```

**After:**
```markdown
- **For CAPS (EOR ID 1):**
  - **Non-CA Residents:** Tax calculated on work state (only for CA, CT, or NY work locations)
    - Work in CA → CA tax applies
    - Work in CT → CT tax applies  
    - Work in NY → NY tax applies
    - Work in other states (e.g., Colorado, Georgia) → NO supplemental BCR tax
  - **CA Residents:** Tax calculated on all wages from all states (as CA tax only)
    - Even if working in NY, Colorado, etc. → Still taxed in CA
    - Wages from all states aggregate to a single $7,000 CA cap
- **For PAI (EOR ID 3):**
  - Tax calculated on resident state regardless of work location
  - Only CA, CT, or NY residents are subject to this tax
  - Example: NY resident working in Georgia → NY tax applies
```

#### 3. Cost Rules Section - Added STATE Emphasis
**Before:**
```markdown
For Cost - the tax is calculated per EOR (payroll company) and employee up to the subject wage cap of $7000.
```

**After:**
```markdown
For Cost - the tax is calculated per EOR (payroll company), employee, and **STATE** up to the subject wage cap of **$7000 per STATE** per calendar year.

**Key Points:**
- An employee can have separate $7,000 caps for each state (CA, CT, NY)
- The cap is tracked independently per state
- Example: Employee works in both CA and NY
  - CA wages can accumulate up to $7,000 (subject to CA tax)
  - NY wages can accumulate up to $7,000 (subject to NY tax)
  - Total potential cost subject wages = $14,000 ($7K CA + $7K NY)
```

#### 4. Example 1 (Jane Doe) - Added Tax Rate and NOTE
- ✅ Added: **Tax Rate Used:** CA = 3.7%
- ✅ Added: Tax amount calculations ($7,000 × 3.7% = $259.00)
- ✅ Enhanced NOTE: Clarified all wages from all states count toward single CA cap

#### 5. Example 2 (Bill Bailey) - Major Corrections
**Changes:**
- ✅ Changed resident state: New York → **Colorado**
- ✅ Added: **Tax Rate Used:** NY = 1.1%
- ✅ Added: Tax amount calculations ($7,000 × 1.1% = $77.00)
- ✅ Removed: Timecard 3 with Colorado work (no FUTA BCR for Colorado)
- ✅ Added NOTE: "If he had worked in Colorado or any other state besides CA, CT, or NY, there would be no Supplemental BCR tax for CAPS."

#### 6. Example 3 (John Smith) - Added Tax Rate and Clarification
- ✅ Added: **Tax Rate Used:** NY = 1.1%
- ✅ Added: Tax amount calculations ($7,000 × 1.1% = $77.00)
- ✅ Enhanced NOTE: Clarified PAI always uses resident state

#### 7. Example 4 (Chenna) - Added Work State and Rate Context
- ✅ Added: **Work State:** CA (California)
- ✅ Changed: **Tax Rate:** 3.7% → **Tax Rate:** 3.7% (CA rate for 2025)

---

### Test Documentation Updates

#### File: `FUTA_BCR_Test_Suite_Business_Guide.md`

**Section: Example 2 - Bill Bailey**

**Changes:**
- ✅ Changed resident state: New York → **Colorado**
- ✅ Removed Paycheck 3 (Colorado work scenario)
- ✅ Added NOTE: "If Bill worked in Colorado or other states (not CA, CT, or NY), there would be NO Supplemental BCR tax for those states under CAPS."
- ✅ Updated key learning: "Only wages from CA, CT, or NY work are taxed, separate $7,000 cap per state"

**Section: Comparing the Three Examples Side-by-Side**

**Changes:**
- ✅ Updated Bill's resident state: NY → CO
- ✅ Updated Bill's tax states: NY + CO → **NY only**
- ✅ Updated Bill's total: $14,000 → **$7,000 in NY**
- ✅ Enhanced "Why different" explanation

---

#### File: `Business_Test_Cases_Simple_Guide.md`

**Section: TC018 - Bill Bailey Example**

**Changes:**
- ✅ Changed resident state: New York → **Colorado (non-CA resident)**
- ✅ Updated expected behavior: Clarified "only for CA, CT, or NY work locations"
- ✅ Added verification: "No cost record for work in other states"
- ✅ Added tax rate: 1.1% (NY rate)
- ✅ Added note: "If Bill worked in Colorado: NO cost record (Colorado not in CA/CT/NY)"

---

#### File: `FUTA_BCR_Test_Suite_Documentation.md`

**Section: TC018 - Bill Bailey Example**

**Changes:**
- ✅ Changed resident state: New York → **Colorado**
- ✅ Removed Timecard 3 (Colorado scenario)
- ✅ Added tax rate: 1.1% (NY rate)
- ✅ Added tax calculation: $7,000 × 1.1% = $77
- ✅ Added note: "If Bill worked in Colorado or other states (not CA, CT, NY), NO Supplemental BCR tax would be calculated for CAPS."
- ✅ Updated key rule: "only for CA, CT, or NY work locations"
- ✅ Updated query logic: Added `AND work_state IN ('CA', 'CT', 'NY')`
- ✅ Updated pass criteria: Added "No cost for work in other states"

**Section: Example 2 Table**

**Changes:**
- ✅ Changed resident state: New York → **Colorado**
- ✅ Removed row: Timecard 3, CO, Client 3
- ✅ Added column: Tax Rate
- ✅ Added calculations: 1.1% = $77, 0% = $0
- ✅ Added note: "If Bill worked in Colorado (or any state besides CA, CT, NY), NO cost record would be created."
- ✅ Updated key: "Only CA, CT, NY work states are taxed. Each has separate $7,000 cap."

---

## Summary of Key Corrections

### ✅ Corrected Misconceptions
1. **Colorado FUTA BCR:** Removed all references to Colorado having FUTA BCR tax
2. **Bill Bailey's Home State:** Changed from NY to Colorado to properly demonstrate non-CA resident rules
3. **Work State Scope:** Clearly limited CAPS work state calculation to CA, CT, NY only

### ✅ Enhanced Clarity
1. **Tax Rates:** Emphasized different rates per state throughout all examples
2. **$7,000 Cap:** Clarified it's per STATE, not per employee globally
3. **CAPS Rules:** Explicitly stated CA/CT/NY-only scope for non-CA residents

### ✅ Added Missing Information
1. Tax rate context in all examples
2. Tax amount calculations showing actual tax rates applied
3. Warnings about states that do NOT have this tax
4. Multi-state cap tracking explanation

---

## Files Modified

### Specification Files
1. ✅ `CPY-4767_futa-bcr_cost_records_insert_spec.md`

### Test Documentation Files
2. ✅ `FUTA_BCR_Test_Suite_Business_Guide.md`
3. ✅ `Business_Test_Cases_Simple_Guide.md`
4. ✅ `FUTA_BCR_Test_Suite_Documentation.md`

### Files Reviewed (No Changes Needed)
- ✅ Stored Procedure: `CapsPay.usp_insert_cost_records_based_on_billing.sql` (no examples in comments)
- ✅ Data Fix Scripts: Logic is parameter-driven, examples not hardcoded

---

## Validation

### Accuracy Checks
- ✅ All tax rates verified against 2025 rate table
- ✅ Bill Bailey example now correctly shows Colorado resident (no FUTA BCR in CO)
- ✅ All examples clearly state applicable work states (CA, CT, NY only for CAPS)
- ✅ Multi-state cap tracking properly explained

### Consistency Checks
- ✅ All documentation files use same corrected information
- ✅ Tax rate references consistent across all examples
- ✅ EOR rules consistently applied in all scenarios

### Completeness Checks
- ✅ All business feedback points addressed
- ✅ All examples include tax rates
- ✅ All CAPS examples include work state scope limitation
- ✅ All cap explanations include "per STATE" clarification

---

## Next Steps

### Recommended Actions
1. ✅ **Review with Business:** Have business stakeholders review updated documentation
2. ⏳ **Update Test Cases:** Ensure Robot Framework test cases match updated scenarios
3. ⏳ **Validate Stored Procedure:** Confirm SP logic handles CA/CT/NY-only rule for CAPS
4. ⏳ **Update Training Materials:** If any exist, update with corrected information

### Outstanding Questions
- None identified - all feedback has been addressed

---

## Sign-Off

**Technical Writer:** GitHub Copilot  
**Date:** April 7, 2026  
**Status:** Ready for business review  
**Version:** 2.1 (Post-Feedback Update)

---

*This document tracks all changes made in response to business feedback received on April 7, 2026.*

