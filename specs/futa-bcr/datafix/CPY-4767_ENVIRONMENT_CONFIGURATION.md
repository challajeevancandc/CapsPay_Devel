# CPY-4767 Environment Configuration

**Ticket:** CPY-4767 - FUTA BCR Cost Records Insert  
**Date:** April 5, 2026  
**Purpose:** Multi-environment deployment configuration

---

## Database Environments

### DEV Environment 🔧
- **Server:** `cpas-db-dev1.dev.aws.castandcrew.com`
- **Database:** `Caps_Pay_Payroll_Dev_Redesign`
- **Purpose:** Development and initial testing
- **Access:** Development team
- **Data:** Development/test data
- **Use For:**
  - Initial stored procedure deployment
  - First-pass manual testing
  - Preview mode validation
  - Execute mode with test data

### TEST Environment 🧪
- **Server:** `cpas-db-qa1.dev.aws.castandcrew.com`
- **Database:** `Caps_Pay_Payroll_Test`
- **Purpose:** QA testing and validation
- **Access:** QA team, Development team
- **Data:** Test/UAT data (copy of production-like data)
- **Use For:**
  - QA validation
  - Regression testing
  - User acceptance testing
  - Performance testing
  - Integration testing

### STAGE Environment 🔍
- **Server:** `cpas-db-stg1.dev.aws.castandcrew.com`
- **Database:** `Caps_Pay_Payroll_Stage`
- **Purpose:** Pre-production validation
- **Access:** Limited (QA lead, Dev lead)
- **Data:** Production clone or near-production data
- **Use For:**
  - Final validation before production
  - Production-like environment testing
  - Deployment rehearsal
  - Risk mitigation

### UAT Environment 🔍
**Option 1 (Cloud):**
- **Server:** `capspay-db-uat1.prod.aws.castandcrew.com`
- **Database:** `Caps_Pay_Payroll_UAT`

**Option 2 (On-Prem):**
- **Server:** `10.161.4.161`
- **Database:** `Caps_Pay_Payroll_W2`

**Purpose:** User acceptance testing and pre-production validation  
**Access:** Limited (QA lead, Dev lead, Business users)  
**Data:** Production clone or near-production data  
**Use For:**
- Final validation before production
- User acceptance testing
- Production-like environment testing
- Deployment rehearsal
- Risk mitigation

### PRODUCTION Environment 🚀
- **Server:** [To Be Configured]
- **Database:** [To Be Configured]
- **Purpose:** Live system
- **Access:** Production DBA only
- **Data:** Live production data
- **Use For:**
  - Actual data fix execution
  - Production deployment
  - Business operations

---

## How to Switch Environments

### Robot Framework Tests

#### Method 1: Edit Variable in Test File
**File:** `futa_bcr_cost_records_tests.robot`

```robotframework
*** Variables ***
# Change 'DEV' to 'TEST' to switch environments
${ENVIRONMENT}      DEV     # Change this to: TEST, STAGE, or PROD
```

#### Method 2: Command Line Override
```powershell
# Run tests in TEST environment
robot --variable ENVIRONMENT:TEST futa_bcr_cost_records_tests.robot

# Run tests in DEV environment
robot --variable ENVIRONMENT:DEV futa_bcr_cost_records_tests.robot
```

---

### Manual SQL Test Script

**File:** `CPY-4767_Manual_Test_Script.sql`

Edit the `USE` statement at the top:

```sql
-- DEV Environment
USE Caps_Pay_Payroll_Dev_Redesign;

-- TEST Environment
-- USE Caps_Pay_Payroll_Test;

-- STAGE Environment
-- USE [Stage_Database_Name];

-- PRODUCTION Environment
-- USE [Production_Database_Name];
```

**Instructions:**
1. Comment out current environment
2. Uncomment desired environment
3. Execute script

---

### Stored Procedure Deployment

Deploy to each environment sequentially:

#### Deploy to DEV
```sql
-- Connect to: cpas-db-dev1.dev.aws.castandcrew.com
USE Caps_Pay_Payroll_Dev_Redesign;
GO

-- Deploy stored procedure
-- [Paste CREATE PROCEDURE script]
GO
```

#### Deploy to TEST
```sql
-- Connect to: cpas-db-qa1.dev.aws.castandcrew.com
USE Caps_Pay_Payroll_Test;
GO

-- Deploy stored procedure
-- [Paste CREATE PROCEDURE script]
GO
```

#### Deploy to STAGE
```sql
-- Connect to: [STAGE server]
USE [Stage_Database_Name];
GO

-- Deploy stored procedure
-- [Paste CREATE PROCEDURE script]
GO
```

#### Deploy to PRODUCTION
```sql
-- Connect to: [PRODUCTION server]
USE [Production_Database_Name];
GO

-- Deploy stored procedure
-- [Paste CREATE PROCEDURE script]
GO
```

---

## Environment-Specific Execution

### DEV Environment Testing
```sql
-- Connect to DEV
-- Server: cpas-db-dev1.dev.aws.castandcrew.com
-- Database: Caps_Pay_Payroll_Dev_Redesign

-- Preview mode (safe) - Default states (CA, CT, NY)
EXEC CapsPay.usp_insert_cost_records_based_on_billing 
    @P_Eor_Id=1, @P_Tax_Type_Id=13341, @P_Pay_Year=2025, 
    @P_Wage_Limit=7000.00, @P_Updated_By=10347, @P_Execute_Insert=0,
    @P_State_Codes='CA,CT,NY';

-- Preview mode - Single state (CA only)
EXEC CapsPay.usp_insert_cost_records_based_on_billing 
    @P_Eor_Id=1, @P_Tax_Type_Id=13341, @P_Pay_Year=2025, 
    @P_Wage_Limit=7000.00, @P_Updated_By=10347, @P_Execute_Insert=0,
    @P_State_Codes='CA';

-- Execute mode (after review) - All three states
EXEC CapsPay.usp_insert_cost_records_based_on_billing 
    @P_Eor_Id=1, @P_Tax_Type_Id=13341, @P_Pay_Year=2025, 
    @P_Wage_Limit=7000.00, @P_Updated_By=10347, @P_Execute_Insert=1,
    @P_State_Codes='CA,CT,NY';
```

### TEST Environment Testing
```sql
-- Connect to TEST
-- Server: cpas-db-qa1.dev.aws.castandcrew.com
-- Database: Caps_Pay_Payroll_Test

-- Preview mode (safe)
EXEC CapsPay.usp_insert_cost_records_based_on_billing 
    @P_Eor_Id=1, @P_Tax_Type_Id=13341, @P_Pay_Year=2025, 
    @P_Wage_Limit=7000.00, @P_Updated_By=10347, @P_Execute_Insert=0,
    @P_State_Codes='CA,CT,NY';

-- Execute mode (after review)
EXEC CapsPay.usp_insert_cost_records_based_on_billing 
    @P_Eor_Id=1, @P_Tax_Type_Id=13341, @P_Pay_Year=2025, 
    @P_Wage_Limit=7000.00, @P_Updated_By=10347, @P_Execute_Insert=1,
    @P_State_Codes='CA,CT,NY';
```

---

## Connection Strings

### SQL Server Management Studio (SSMS)

#### DEV Connection
```
Server: cpas-db-dev1.dev.aws.castandcrew.com
Authentication: Windows Authentication (Trusted Connection)
Database: Caps_Pay_Payroll_Dev_Redesign
```

#### TEST Connection
```
Server: cpas-db-qa1.dev.aws.castandcrew.com
Authentication: Windows Authentication (Trusted Connection)
Database: Caps_Pay_Payroll_Test
```

### ODBC Connection String Format

#### DEV
```
DRIVER={ODBC Driver 17 for SQL Server};
SERVER=cpas-db-dev1.dev.aws.castandcrew.com;
DATABASE=Caps_Pay_Payroll_Dev_Redesign;
Trusted_Connection=yes
```

#### TEST
```
DRIVER={ODBC Driver 17 for SQL Server};
SERVER=cpas-db-qa1.dev.aws.castandcrew.com;
DATABASE=Caps_Pay_Payroll_Test;
Trusted_Connection=yes
```

---

## Environment Promotion Path

### Standard Deployment Flow

```
1. DEV 🔧
   ↓ (Initial testing complete)
   
2. TEST 🧪
   ↓ (QA validation complete)
   
3. STAGE 🔍
   ↓ (Pre-prod validation complete)
   
4. PRODUCTION 🚀
   (Live deployment)
```

### Promotion Criteria

#### DEV → TEST
- ✅ Manual test script passes all sections
- ✅ Preview mode returns expected results
- ✅ Execute mode inserts correct records
- ✅ Validation queries pass
- ✅ No syntax or runtime errors

#### TEST → STAGE
- ✅ All TEST environment tests pass
- ✅ QA sign-off received
- ✅ Performance acceptable
- ✅ Data integrity validated
- ✅ No regression issues

#### STAGE → PRODUCTION
- ✅ All STAGE tests pass
- ✅ Business approval received
- ✅ Change management approved
- ✅ Backup plan documented
- ✅ Rollback procedure tested

---

## Environment-Specific Parameters

### Same Across All Environments ✅
```sql
@P_Eor_Id = 1 or 3               -- CAPS or PAI (same in all environments)
@P_Tax_Type_Id = 13341           -- Supplemental BCR (same in all environments)
@P_Pay_Year = 2025 or 2026       -- Calendar year (same in all environments)
@P_Wage_Limit = 7000.00          -- FUTA cap (same in all environments)
@P_Updated_By = 10347            -- User ID (same in all environments)
@P_Execute_Insert = 0 or 1       -- Preview/Execute (same in all environments)
```

**Note:** Parameters do NOT change between environments. Only server/database changes.

---

## Verification Queries by Environment

### Verify Current Environment
```sql
SELECT 
    DB_NAME() AS Current_Database,
    @@SERVERNAME AS Current_Server,
    CASE 
        WHEN DB_NAME() = 'Caps_Pay_Payroll_Dev_Redesign' THEN 'DEV'
        WHEN DB_NAME() = 'Caps_Pay_Payroll_Test' THEN 'TEST'
        ELSE 'UNKNOWN'
    END AS Environment,
    GETDATE() AS Current_DateTime;
```

### Verify Stored Procedure Exists
```sql
SELECT 
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ProcedureName,
    create_date AS Created,
    modify_date AS LastModified,
    DB_NAME() AS Database
FROM sys.procedures
WHERE name = 'usp_insert_cost_records_based_on_billing'
  AND SCHEMA_NAME(schema_id) = 'CapsPay';
```

---

## Environment-Specific Test Data

### DEV Environment
- May have limited test data
- Safe for experimentation
- Can be reset if needed

### TEST Environment
- Production-like dataset
- More comprehensive data
- Better for full validation
- Should match production structure

### STAGE Environment
- Production clone (often)
- Full dataset
- Final validation environment

### PRODUCTION Environment
- Live data
- Execute only after all validations
- Follow change management process

---

## Deployment Tracking

### Deployment Log Template

```sql
-- CPY-4767 Deployment Log
-- Environment: [DEV/TEST/STAGE/PROD]
-- Date: [Date]
-- Deployed By: [Name]

-- 1. Stored Procedure Deployed: [Yes/No]
-- 2. Compilation Successful: [Yes/No]
-- 3. Preview Mode Tested: [Yes/No]
-- 4. Execute Mode Tested: [Yes/No]
-- 5. Validation Passed: [Yes/No]
-- 6. Records Inserted: [Count]
-- 7. Issues Found: [None/Description]
-- 8. Sign-off: [Name/Date]
```

---

## Environment Connectivity Test

### Quick Connection Test Script
```sql
-- Save as: test_environment_connection.sql

SELECT 
    'Connection successful!' AS Status,
    DB_NAME() AS Database,
    @@SERVERNAME AS Server,
    SUSER_SNAME() AS ConnectedUser,
    GETDATE() AS ConnectionTime;

-- Verify CapsPay schema exists
SELECT COUNT(*) AS CapsPay_Tables
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'CapsPay';

-- Verify stored procedure exists
SELECT 
    CASE 
        WHEN OBJECT_ID('CapsPay.usp_insert_cost_records_based_on_billing', 'P') IS NOT NULL 
        THEN '✅ Stored procedure exists'
        ELSE '❌ Stored procedure not found - needs deployment'
    END AS SP_Status;
```

---

## ✅ MULTI-ENVIRONMENT SUPPORT ADDED

### Summary
- ✅ DEV environment configured
- ✅ TEST environment configured
- ✅ STAGE environment placeholder added
- ✅ PRODUCTION environment placeholder added
- ✅ Easy switching mechanism documented
- ✅ Connection strings provided
- ✅ Deployment path documented

### Files Updated: 7
1. ✅ `futa_bcr_cost_records_tests.robot` - Added environment variables
2. ✅ `CPY-4767_Manual_Test_Script.sql` - Added environment selection
3. ✅ `README.md` - Added environment configuration section
4. ✅ `TEST_EXECUTION_GUIDE.md` - Added environment details
5. ✅ `CPY-4767_PARAMETER_STANDARDS.md` - Added environment table
6. ✅ `CPY-4767_PROJECT_STRUCTURE.md` - Added environment quick nav
7. ✅ `CPY-4767_ENVIRONMENT_CONFIGURATION.md` - New comprehensive doc ⭐

---

**Status:** ✅ Multi-environment support complete  
**Environments:** DEV + TEST configured, STAGE + PROD ready for config  
**Ready For:** Deployment to both DEV and TEST environments

---

**Date:** April 5, 2026  
**Ticket:** CPY-4767  
**User ID:** 10347

