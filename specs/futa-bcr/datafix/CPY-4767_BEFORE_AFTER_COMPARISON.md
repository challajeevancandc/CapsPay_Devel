# Business Feedback - Before & After Comparison

**Date:** April 7, 2026  
**Purpose:** Visual comparison of key changes

---

## 1. Bill Bailey Example

### ❌ BEFORE (INCORRECT)

```
Employee: Bill Bailey
Resident State: New York
EOR: CAPS

Timecard 1: Works $7,000 in NY
→ Cost: $7,000 in NY

Timecard 2: Works $7,000 in NY
→ Cost: $0 in NY (capped)

Timecard 3: Works $7,000 in Colorado
→ Cost: $7,000 in CO (new state, new cap) ❌ WRONG!
```

**Problem:** Colorado does NOT have FUTA BCR tax!

---

### ✅ AFTER (CORRECT)

```
Employee: Bill Bailey
Resident State: Colorado (non-CA resident)
EOR: CAPS

Timecard 1: Works $7,000 in NY
→ Cost: $7,000 in NY
→ Tax: $7,000 × 1.1% = $77.00

Timecard 2: Works $7,000 in NY
→ Cost: $0 in NY (capped)
→ Tax: $0

NOTE: If Bill worked in Colorado (or any state besides CA, CT, NY),
      NO Supplemental BCR cost record would be created.
```

**Fixed:** Colorado resident working in NY, with correct tax rate and no CO work scenario

---

## 2. Tax Rates Emphasis

### ❌ BEFORE (INSUFFICIENT)

```
"Tax rates are applied to the subject wages up to the $7,000 cap per calendar year"

Example 4 uses 3.7% but doesn't specify which state
```

**Problem:** Not clear that each state has different rates

---

### ✅ AFTER (CLEAR)

```
2025 Tax Rates:
- CA: 3.7%
- NY: 1.1%
- CT: 0.8%

All examples now show:
- Jane Doe (CA): $7,000 × 3.7% = $259.00
- Bill Bailey (NY): $7,000 × 1.1% = $77.00
- John Smith (NY): $7,000 × 1.1% = $77.00
- Chenna (CA): Tax Rate: 3.7% (CA rate for 2025)
```

**Fixed:** Every example clearly shows applicable tax rate with calculation

---

## 3. $7,000 Cap Scope

### ❌ BEFORE (AMBIGUOUS)

```
Cost Rules:
"For Cost - the tax is calculated per EOR (payroll company) and employee 
up to the subject wage cap of $7000."

Billing Limit:
- Scope: Per Client + Per Employee
- Limit: $7,000

Cost Limit:
- Scope: Per Employee + Per EOR
- Limit: $7,000
```

**Problem:** Not clear if an employee working in multiple states gets one $7,000 cap or multiple

---

### ✅ AFTER (EXPLICIT)

```
Cost Rules:
"For Cost - the tax is calculated per EOR (payroll company), employee, 
and STATE up to the subject wage cap of $7000 per STATE per calendar year."

Key Points:
- An employee can have separate $7,000 caps for each state (CA, CT, NY)
- The cap is tracked independently per state
- Example: Employee works in both CA and NY
  - CA wages can accumulate up to $7,000 (subject to CA tax)
  - NY wages can accumulate up to $7,000 (subject to NY tax)
  - Total potential cost subject wages = $14,000 ($7K CA + $7K NY)

Tax Rates Section:
"The $7,000 cap is per STATE - an employee working in multiple states 
(CA, CT, NY) would have separate $7,000 caps for each state"
```

**Fixed:** Explicitly states "per STATE" with clear multi-state example

---

## 4. CAPS Work State Scope

### ❌ BEFORE (INCOMPLETE)

```
EOR Rules:
"For EOR (Payroll Company) = CAPS it should calculate on work state.
  - Except for CA resident it should calculate on all wages (from all states)."

Example 2: Bill Bailey works in Colorado → Gets taxed ❌
```

**Problem:** Not clear that only CA, CT, NY work states trigger tax for CAPS

---

### ✅ AFTER (EXPLICIT)

```
EOR Rules - For CAPS (EOR ID 1):

Non-CA Residents:
- Tax calculated on work state (only for CA, CT, or NY work locations)
  ✅ Work in CA → CA tax applies
  ✅ Work in CT → CT tax applies  
  ✅ Work in NY → NY tax applies
  ❌ Work in other states (e.g., Colorado, Georgia) → NO supplemental BCR tax

CA Residents:
- Tax calculated on all wages from all states (as CA tax only)
  - Even if working in NY, Colorado, etc. → Still taxed in CA
  - Wages from all states aggregate to a single $7,000 CA cap

Example 2: Bill Bailey (CO resident) works in NY → NY tax applies
           If he worked in CO → NO tax (CO not in CA/CT/NY list)
```

**Fixed:** Explicitly lists CA/CT/NY as only applicable work states for CAPS non-CA residents

---

## Summary Table

| Issue | Before | After | Status |
|-------|--------|-------|--------|
| **Bill Bailey Example** | NY resident, works in CO with tax | CO resident, only NY work shown | ✅ Fixed |
| **Tax Rates** | Only 3.7% mentioned | All rates shown in every example | ✅ Fixed |
| **$7,000 Cap** | "per employee" implied | "per STATE per employee" explicit | ✅ Fixed |
| **Work State Scope** | "work state" generic | "CA, CT, NY only" explicit | ✅ Fixed |

---

## Visual Rule Comparison

### CAPS Employer - Non-CA Residents

```
BEFORE (Unclear):
Work State → Tax in that state

Example: Work in any state = tax in that state


AFTER (Clear):
          ┌─────────────────────────────┐
          │   Work State Decision       │
          └─────────────┬───────────────┘
                        │
          ┌─────────────┴───────────────┐
          │                             │
    ┌─────▼─────┐               ┌──────▼──────┐
    │  CA/CT/NY │               │ Other State │
    └─────┬─────┘               └──────┬──────┘
          │                             │
    ┌─────▼─────┐               ┌──────▼──────┐
    │   TAXED   │               │   NO TAX    │
    │   ✅      │               │    ❌       │
    └───────────┘               └─────────────┘
```

### CAPS Employer - CA Residents

```
BEFORE (Correct but not emphasized):
All states → CA tax

AFTER (Emphasized):
          ┌─────────────────────────────┐
          │   Work in ANY State         │
          │  (CA, NY, CO, TX, etc.)     │
          └─────────────┬───────────────┘
                        │
                  ┌─────▼─────┐
                  │ ALL → CA  │
                  │  TAX ✅   │
                  │ Single    │
                  │ $7K Cap   │
                  └───────────┘
```

---

## Tax Rate Reference

### 2025 Rates (May 28 - Dec 15, 2025)

```
┌──────────────────────────────────────┐
│  State   │   Rate   │   On $7,000   │
├──────────┼──────────┼───────────────┤
│   CA     │  3.7%    │   $259.00     │
│   NY     │  1.1%    │    $77.00     │
│   CT     │  0.8%    │    $56.00     │
└──────────────────────────────────────┘
```

### 2026 Rates

```
┌──────────────────────────────────────┐
│  State   │   Rate   │   On $7,000   │
├──────────┼──────────┼───────────────┤
│   CA     │  3.8%    │   $266.00     │
│   NY     │   TBD    │     TBD       │
│   CT     │   TBD    │     TBD       │
└──────────────────────────────────────┘
```

---

## Multi-State Cap Example

### BEFORE (Not Shown)

No example showing an employee working in multiple applicable states.

---

### AFTER (Explicit Example)

```
Employee: Alex
EOR: CAPS
Resident: Colorado (non-CA resident)

Scenario 1: Works only in NY
├─ NY wages: $10,000
├─ NY cap: $7,000
└─ Cost subject wages: $7,000 ✅

Scenario 2: Works in multiple states
├─ NY wages: $10,000 → NY cap: $7,000 ✅
├─ CA wages: $8,000  → CA cap: $7,000 ✅
├─ CT wages: $5,000  → CT cap: $5,000 ✅
└─ Total cost subject wages: $19,000 ($7K+$7K+$5K)

Scenario 3: Works in non-applicable state
├─ NY wages: $10,000 → NY cap: $7,000 ✅
├─ CO wages: $8,000  → NO TAX (CO not in list) ❌
└─ Total cost subject wages: $7,000 (NY only)
```

---

## Checklist for Reviewers

When reviewing documentation, verify:

- [ ] Bill Bailey is Colorado resident (not NY)
- [ ] No examples show Colorado work being taxed
- [ ] Every example shows specific tax rate percentage
- [ ] Every example shows tax calculation (amount × rate)
- [ ] $7,000 cap always described as "per STATE"
- [ ] CAPS non-CA resident rule specifies "CA, CT, NY only"
- [ ] Multi-state cap tracking is explained
- [ ] All tax rates match the official 2025 tax table

---

**Created:** April 7, 2026  
**Purpose:** Quick visual reference for business feedback changes  
**Status:** ✅ All changes documented

---

