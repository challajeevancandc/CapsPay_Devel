# FUTA BCR Rate Documentation - Index

**Last Updated:** April 16, 2026  
**Project:** CPY-4767 - FUTA BCR Cost Records Data Fix  
**Status:** ✅ Complete Documentation Suite

---

## 📚 Documentation Suite Overview

This directory contains comprehensive documentation for the FUTA Credit Reduction BCR (Business Credit Reduction) rates and the CPY-4767 cost records data fix project.

### Quick Links

| Document | Purpose | Audience |
|----------|---------|----------|
| [🎯 Complete Update Summary](COMPLETE_UPDATE_SUMMARY.md) | **Overview of all updates** (April 16, 2026) | All Users |
| [📋 Rate Summary](FUTA_BCR_RATES_SUMMARY.md) | Current rates across all states (2025-2026) | Business Users, Analysts |
| [📊 CA 2026 History](FUTA_BCR_CA_2026_HISTORY.md) | Complete temporal history of Record #120 | Analysts, Auditors |
| [💾 Raw Data](FUTA_BCR_RATES_RAW_DATA.md) | JSON exports and field definitions | Developers, Data Engineers |
| [📖 Technical Spec](CPY-4767_futa-bcr_cost_records_insert_spec.md) | Complete technical specification (v2.5) | Developers, QA |

---

## 🎯 Quick Start

### For Business Users
**Want to know current tax rates?**
→ Start with [FUTA_BCR_RATES_SUMMARY.md](FUTA_BCR_RATES_SUMMARY.md)

**Current rates as of April 16, 2026:**
- **California (CA):** 3.8% (effective January 1, 2026)
- **New York (NY):** No 2026 rate configured
- **Connecticut (CT):** No 2026 rate configured

### For Analysts
**Need to understand rate change history?**
→ See [FUTA_BCR_CA_2026_HISTORY.md](FUTA_BCR_CA_2026_HISTORY.md)

**Key finding:** CA 2026 rate has 7 versions with 6 updates, including 5 rapid changes on March 31, 2026.

### For Developers
**Implementing the data fix?**
→ Read [CPY-4767_futa-bcr_cost_records_insert_spec.md](CPY-4767_futa-bcr_cost_records_insert_spec.md)

**Key technical details:**
- Stored procedure: `usp_insert_cost_records_based_on_billing`
- State-specific caps: $7,000 per state per employee per year
- 58 test cases (TC001-TC058)

### For Data Engineers
**Need raw data export?**
→ Check [FUTA_BCR_RATES_RAW_DATA.md](FUTA_BCR_RATES_RAW_DATA.md)

**Includes:** JSON exports, field definitions, SQL queries

---

## 📋 Document Descriptions

### 1. FUTA_BCR_RATES_SUMMARY.md
**Purpose:** Executive summary of current FUTA BCR rates  
**Contents:**
- Current active rates (2026)
- Historical rates (2025)
- Rate comparisons
- Key observations and recommendations

**Use when:**
- Need quick reference to current rates
- Preparing business presentations
- Answering rate questions from stakeholders

---

### 2. FUTA_BCR_CA_2026_HISTORY.md
**Purpose:** Complete temporal history of California 2026 rate (Record #120)  
**Contents:**
- All 7 versions with detailed timestamps
- User activity tracking (User 31, 55229, 58409)
- Analysis of March 31, 2026 corrections
- Questions and recommendations

**Use when:**
- Investigating rate change reasons
- Auditing data modifications
- Understanding approval workflow issues
- Documenting compliance requirements

---

### 3. FUTA_BCR_RATES_RAW_DATA.md
**Purpose:** Raw data exports in JSON format with technical details  
**Contents:**
- Current rates JSON export (all records)
- Complete temporal history JSON (Record #120)
- Field definitions and data types
- Rate conversion reference table
- SQL queries used for exports

**Use when:**
- Need machine-readable data format
- Importing data into other systems
- Building automated reports
- Developing integrations

---

### 4. CPY-4767_futa-bcr_cost_records_insert_spec.md
**Purpose:** Complete technical specification for cost records data fix  
**Contents:**
- Business requirements and logic
- Database schema and relationships
- Stored procedure implementation
- Tax calculation examples
- Complete test case catalog (TC001-TC058)
- Performance requirements
- Edge case handling

**Use when:**
- Implementing the stored procedure
- Writing test cases
- Troubleshooting data issues
- Understanding business rules (EOR, state-specific caps)

**Version:** 2.5 (updated April 16, 2026 with current rate data)

---

## 🗂️ Data Source Information

### Database
- **Server:** Production SQL Server
- **Database:** `CapsPay`
- **Table:** `Pr_Futa_Credit_Reduction_BCR_Billing`
- **Table Type:** Temporal (system-versioned for history tracking)

### Data Export Date
**April 16, 2026** - All documents reflect data as of this date

### Temporal Tracking
The `Pr_Futa_Credit_Reduction_BCR_Billing` table uses SQL Server temporal tables:
- `Valid_From`: Start of temporal validity period
- `Valid_To`: End of temporal validity period (9999-12-31 = current)
- History automatically tracked by SQL Server

---

## 📊 Key Facts & Figures

### Rate Records
- **Total records:** 7 (IDs 114-120)
- **2025 records:** 6 (CA, NY, CT - initial rates and zero rates)
- **2026 records:** 1 (CA only)
- **Active records:** All 7 (Is_Deleted = false)

### States Covered
- **California (CA)** - State_Num: 06
- **New York (NY)** - State_Num: 36
- **Connecticut (CT)** - State_Num: 09

### User Activity
- **User 31:** Created all 2025 rates and initial CA 2026 rate
- **User 55229:** Made first CA 2026 rate increase (March 23, 2026)
- **User 58409:** Made 5 corrections to CA 2026 rate (March 31, 2026)

### Update Activity
- **Record #120 (CA 2026):** 6 updates (most active)
- **All other records:** 0 updates (unchanged since creation)

---

## 🔍 Important Findings

### ⚠️ Missing 2026 Rates
**Issue:** Only California has a 2026 rate configured  
**Impact:** NY and CT have no rates for 2026 year  
**Action Required:** Determine if these states need 2026 rates or have been removed

### 📅 Rate Change Timeline
**CA 2025:**
- May 28, 2025: 3.7% rate started
- December 16, 2025: Rate eliminated (0%)

**CA 2026:**
- January 18, 2026: 3.7% rate created
- March 23, 2026: Increased to 3.8%
- March 31, 2026: Multiple corrections (5 updates in 15 minutes)
- **Current:** 3.8% effective January 1, 2026

### 🎯 Business Rules Reminder
- **Wage cap:** $7,000 per state per employee per calendar year
- **State-specific caps:** Employee can have up to $21,000 total if working in all 3 states
- **CAPS EOR:** Work state taxation (except CA residents → always CA)
- **PAI EOR:** Resident state taxation

---

## 🔧 Related Resources

### Database Queries
```sql
-- Current rates
SELECT * FROM CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing
WHERE Is_Deleted = 0
ORDER BY Year DESC, State;

-- CA 2026 history
SELECT * FROM CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing
FOR SYSTEM_TIME ALL
WHERE Futa_Credit_Reduction_BCR_Billing_Id = 120
ORDER BY Valid_From;
```

### Stored Procedure
```sql
-- Preview mode (no changes)
EXEC CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id = 1,
    @P_Tax_Type_Id = 13341,
    @P_Pay_Year = 2026,
    @P_Wage_Limit = 7000.00,
    @P_Updated_By = 10347,
    @P_Execute_Insert = 0,
    @P_State_Codes = 'CA,CT,NY';
```

### Test Execution
```bash
# Run all tests for 2026
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 \
  futa_bcr_cost_records_tests_performance_by_year.robot

# Run critical tests only
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 \
  --include critical \
  futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## 📝 Document Maintenance

### Update Schedule
- **Rate changes:** Update immediately when rates are modified
- **Technical spec:** Update with each implementation change
- **Test cases:** Update when new tests are added

### Version Control
All documents include:
- Version number
- Last updated date
- Change history (where applicable)

### Ownership
- **Business Owner:** Payroll Tax Team
- **Technical Owner:** Development Team
- **Maintained By:** Data Analysis Team

---

## 📞 Contact Information

### For Questions About:
- **Rate data and history:** Data Analysis Team
- **Technical implementation:** Development Team
- **Business rules:** Payroll Tax Team
- **Test execution:** QA Team

---

## 🔄 Change Log

| Date | Document(s) Updated | Change Summary |
|------|-------------------|----------------|
| April 16, 2026 | All documents | Initial documentation suite created with current rate data |
| April 13, 2026 | Technical spec (v2.4) | Test case renumbering (TC001-TC058) |
| April 13, 2026 | Technical spec (v2.3) | State-specific cap implementation guidance |
| April 7, 2026 | Technical spec (v2.1) | Business feedback updates |

---

*Index Version: 1.0*  
*Last Updated: April 16, 2026*  
*Documentation Suite Status: ✅ Complete*

