# FUTA Credit Reduction BCR Billing Rates Summary

**Report Date:** April 16, 2026  
**Data Source:** `CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing`  
**Related Ticket:** CPY-4767

---

## Executive Summary

As of April 16, 2026, only **California (CA)** has an active FUTA Credit Reduction rate for 2026 at **3.8%** (effective January 1, 2026).

New York (NY) and Connecticut (CT) do not have configured rates for 2026 yet.

---

## Current Active Rates (2026)

| State | Year | Rate | Effective Date | Last Updated | Updated By | Update Count |
|-------|------|------|----------------|--------------|------------|--------------|
| CA    | 2026 | **3.8%** (0.038) | 2026-01-01 | 2026-03-31 11:50:00 | User 58409 | 6 |

**Note:** The CA rate has been updated 6 times since creation, with the last update on March 31, 2026.

---

## Historical Rates (2025)

### Initial Rates (Effective 2025-05-28)

All three states had active rates starting May 28, 2025:

| State | Year | Rate | Effective Date | BCR Billing ID | Created By |
|-------|------|------|----------------|----------------|------------|
| CA    | 2025 | **3.7%** (0.037) | 2025-05-28 | 114 | User 31 |
| NY    | 2025 | **1.1%** (0.011) | 2025-05-28 | 115 | User 31 |
| CT    | 2025 | **0.8%** (0.008) | 2025-05-28 | 116 | User 31 |

### Rate Reductions (Effective 2025-12-16)

All three state rates were reduced to zero on December 16, 2025:

| State | Year | Rate | Effective Date | BCR Billing ID | Created By | Notes |
|-------|------|------|----------------|----------------|------------|-------|
| CA    | 2025 | **0.0%** (0.000) | 2025-12-16 | 117 | User 31 | Eliminated |
| NY    | 2025 | **0.0%** (0.000) | 2025-12-16 | 119 | User 31 | Eliminated |
| CT    | 2025 | **0.0%** (0.000) | 2025-12-16 | 118 | User 31 | Eliminated |

---

## Rate Comparison: 2025 vs 2026

| State | 2025 Initial Rate | 2025 Final Rate | 2026 Current Rate | Change |
|-------|------------------|-----------------|-------------------|--------|
| CA    | 3.7% | 0.0% | **3.8%** | ⬆️ +0.1% from 2025 initial |
| NY    | 1.1% | 0.0% | **Not configured** | ❌ No 2026 rate |
| CT    | 0.8% | 0.0% | **Not configured** | ❌ No 2026 rate |

---

## Key Observations

1. **California only:** CA is the only state with an active 2026 rate
2. **Rate increase:** CA rate increased from 3.7% (2025) to 3.8% (2026)
3. **Missing 2026 rates:** NY and CT do not have 2026 rates configured
4. **2025 rates zeroed out:** All 2025 rates were eliminated on December 16, 2025
5. **Multiple updates:** CA 2026 rate has been modified 6 times (see detailed history in FUTA_BCR_CA_2026_HISTORY.md)

---

## Record ID Reference

| BCR Billing ID | State | Year | Status | Notes |
|----------------|-------|------|--------|-------|
| 114 | CA | 2025 | Historical | Initial rate (3.7%) |
| 115 | NY | 2025 | Historical | Initial rate (1.1%) |
| 116 | CT | 2025 | Historical | Initial rate (0.8%) |
| 117 | CA | 2025 | Historical | Zeroed out rate |
| 118 | CT | 2025 | Historical | Zeroed out rate |
| 119 | NY | 2025 | Historical | Zeroed out rate |
| **120** | **CA** | **2026** | **ACTIVE** | **Current rate (3.8%)** |

---

## Recommendations

⚠️ **Action Required:**
- **NY and CT 2026 rates:** Determine if these states need 2026 rates configured, or if they have been permanently removed from credit reduction states
- **Rate change documentation:** Document the business justification for the 6 updates to CA 2026 rate (especially the changes on March 31, 2026)
- **Rate validation:** Confirm that 3.8% is the correct final rate for CA 2026

📊 **For Analysis:**
- The CA rate has been updated 6 times (Update_Count: 6), suggesting possible uncertainty during initial configuration
- Multiple rapid changes occurred on March 31, 2026 (see detailed history)

---

## Related Documents

- **Complete Change History:** See `FUTA_BCR_CA_2026_HISTORY.md` for detailed temporal history of Record #120
- **Specification:** See `CPY-4767_futa-bcr_cost_records_insert_spec.md` for full technical specifications
- **Database Table:** `CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing`

---

*Report Generated: April 16, 2026*  
*Document Version: 1.0*

