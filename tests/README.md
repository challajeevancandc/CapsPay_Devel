# FUTA BCR Cost Records - Robot Framework Test Suite

## Overview
This test suite validates the FUTA BCR (Supplemental BCR) Tax cost record generation and validation for CPY-4767 specifications.

## Test Coverage

### Test Categories

#### Smoke Tests (TC001-TC003)
- Database connectivity verification
- Required tables existence check
- Stored procedure existence validation

#### Configuration Tests (TC004-TC007)
- Tax rate verification for 2025 (CA, CT, NY)
- Tax rate verification for 2026 (CA)
- Rate change validation (initial rates and elimination)

#### Functional Tests (TC008-TC023)
- **Scenario 1**: YTD wages < $7000 - Cost record creation with billing values
- **Scenario 2**: YTD wages = $7000 - Cost record with zero values (capped)
- **Scenario 3**: YTD caps on current timecard - Adjusted subject wages
- **EOR Rules**: CAPS (work state) vs PAI (resident state) calculations
- **Multi-client scenarios**: Billing vs Cost cap enforcement
- **Tax pool behavior**: Shared billing caps across clients

#### Validation Tests (TC011-TC012, TC020-TC025)
- No employee exceeds $7000 cap validation
- Cost-Billing record alignment
- Post-cap zero values verification
- Taxable gross continuation after cap
- Tax rate application by date
- Data integrity checks
- Orphaned records detection

#### Example Scenarios (TC017-TC019)
- **Example 1 (Jane Doe)**: CA resident, CAPS EOR, multiple clients
- **Example 2 (Bill Bailey)**: Non-CA resident, CAPS EOR, NY work
- **Example 3 (John Smith)**: NY resident, PAI EOR, various states

## Prerequisites

### Software Requirements
1. Python 3.8 or higher
2. Robot Framework 6.1.1
3. Robot Framework Database Library 1.2.4
4. pyodbc 5.0.1
5. ODBC Driver 17 for SQL Server

### Database Access
- **Server**: cpas-db-dev1.dev.aws.castandcrew.com
- **Database**: Caps_Pay_Payroll_Dev_Redesign
- **Authentication**: Windows Authentication (Trusted Connection)

### Required Database Objects
- Table: `CapsPay.Tc_Timecard_Billing_Tax` (Billing records)
- Table: `CapsPay.Ps_Eor_Tax` (Cost records)
- Stored Procedure: `CapsPay.usp_get_cost_records_based_on_billing`

## Installation

### 1. Install Python Dependencies
```powershell
cd D:\newcaps\tests
pip install -r requirements.txt
```

### 2. Verify ODBC Driver
```powershell
# List installed ODBC drivers
Get-OdbcDriver
```

If "ODBC Driver 17 for SQL Server" is not installed, download and install from:
https://docs.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server

## Running Tests

### Run All Tests
```powershell
cd D:\newcaps\tests
robot futa_bcr_cost_records_tests.robot
```

### Run Specific Test Categories

#### Smoke Tests Only
```powershell
robot --include smoke futa_bcr_cost_records_tests.robot
```

#### Configuration Tests Only
```powershell
robot --include configuration futa_bcr_cost_records_tests.robot
```

#### Functional Tests Only
```powershell
robot --include functional futa_bcr_cost_records_tests.robot
```

#### Validation Tests Only
```powershell
robot --include validation futa_bcr_cost_records_tests.robot
```

#### Critical Tests Only
```powershell
robot --include critical futa_bcr_cost_records_tests.robot
```

#### Specific Scenarios
```powershell
# Scenario 1 tests
robot --include scenario1 futa_bcr_cost_records_tests.robot

# Scenario 2 tests
robot --include scenario2 futa_bcr_cost_records_tests.robot

# Scenario 3 tests
robot --include scenario3 futa_bcr_cost_records_tests.robot
```

#### Specific States
```powershell
# CA tests
robot --include CA futa_bcr_cost_records_tests.robot

# NY tests
robot --include NY futa_bcr_cost_records_tests.robot

# CT tests
robot --include CT futa_bcr_cost_records_tests.robot
```

#### Specific Years
```powershell
# 2025 tests
robot --include 2025 futa_bcr_cost_records_tests.robot

# 2026 tests
robot --include 2026 futa_bcr_cost_records_tests.robot
```

#### EOR-Specific Tests
```powershell
# CAPS EOR tests
robot --include CAPS futa_bcr_cost_records_tests.robot

# PAI EOR tests
robot --include PAI futa_bcr_cost_records_tests.robot
```

#### Example Scenarios
```powershell
# Run all example tests
robot --include example1 OR example2 OR example3 futa_bcr_cost_records_tests.robot
```

### Run Specific Test Case
```powershell
robot --test "TC001_Verify_Database_Connection" futa_bcr_cost_records_tests.robot
```

### Generate Detailed Reports
```powershell
robot --outputdir results --loglevel DEBUG futa_bcr_cost_records_tests.robot
```

## Test Output

After running tests, Robot Framework generates three files:
- **output.xml**: Detailed test execution results in XML format
- **log.html**: Detailed execution log with all test steps
- **report.html**: High-level test report with statistics

### Viewing Results
```powershell
# Open report in browser
Start-Process .\report.html

# Open detailed log
Start-Process .\log.html
```

## Test Data Requirements

### Minimum Test Data Needed

1. **Tax Rate Configuration**
   - CA, CT, NY rates for 2025 and 2026
   - Rate changes with effective dates

2. **Employee Records**
   - CA residents (for Jane Doe scenario)
   - Non-CA residents (for Bill Bailey scenario)
   - NY residents (for John Smith scenario)
   - Employees with resident_state populated

3. **EOR Configuration**
   - EOR ID 1 = CAPS
   - EOR ID 2 = PAI

4. **Billing Records**
   - FUTA BCR tax type billing records for CA, CT, NY
   - Records for years 2025 and 2026
   - Multiple clients per employee (for multi-client scenarios)

5. **Cost Records**
   - Corresponding cost records for billing records
   - Records demonstrating capping scenarios

6. **Billing Pool Configuration** (Optional)
   - Multiple clients sharing a billing pool
   - Active billing pools

## Key Test Validations

### 1. Wage Cap Enforcement ($7,000)
- **Billing Cap**: Per Client + Per Employee
- **Cost Cap**: Per Employee + Per EOR
- No employee should exceed cap in cost records

### 2. Tax Rates by Date
- **2025**: Initial rates (May 28) then eliminated (Dec 16)
- **2026**: New rates effective Jan 1

### 3. EOR Business Rules
- **CAPS**: Calculates on work state (except CA residents on all states)
- **PAI**: Calculates on resident state

### 4. Cost vs Billing Relationship
- Every billing record must have a corresponding cost record
- Cost tax ≤ Billing tax (due to different caps)
- Taxable gross continues after cap reached

### 5. Multi-Client Scenarios
- Billing can exceed cost when multiple clients involved
- Each client can bill up to $7,000 per employee
- Cost limited to $7,000 per employee per EOR

## Troubleshooting

### Connection Issues
```powershell
# Test database connection manually
sqlcmd -S cpas-db-dev1.dev.aws.castandcrew.com -d Caps_Pay_Payroll_Dev_Redesign -E -Q "SELECT @@VERSION"
```

### Import Errors
```powershell
# Verify Robot Framework installation
robot --version

# Verify Database Library
python -c "import DatabaseLibrary; print(DatabaseLibrary.VERSION)"

# Verify pyodbc
python -c "import pyodbc; print(pyodbc.version)"
```

### ODBC Driver Issues
```powershell
# List available drivers
python -c "import pyodbc; print(pyodbc.drivers())"
```

If "ODBC Driver 17 for SQL Server" is not listed, install it or update the `${DB_DRIVER}` variable in the test file to match an available driver (e.g., "SQL Server" or "ODBC Driver 18 for SQL Server").

## Customization

### Updating Database Connection

Edit the **Variables** section in `futa_bcr_cost_records_tests.robot`:

```robot
*** Variables ***
${DB_MODULE}        pyodbc
${DB_NAME}          Your_Database_Name
${DB_HOST}          your-server.domain.com
${DB_DRIVER}        ODBC Driver 17 for SQL Server
```

### Using SQL Authentication Instead of Windows Auth

Modify the `Connect To Database` keyword:

```robot
Connect To Database
    [Documentation]    Establish connection to the development database
    ${username}=    Set Variable    your_username
    ${password}=    Set Variable    your_password
    ${conn_string}=    Set Variable    DRIVER={${DB_DRIVER}};SERVER=${DB_HOST};DATABASE=${DB_NAME};UID=${username};PWD=${password}
    Connect To Database Using Custom Params    ${DB_MODULE}    ${conn_string}
```

### Adjusting Wage Cap
```robot
${WAGE_CAP}         7000.00
```

## Test Maintenance

### Adding New Test Cases
1. Add test case in the `*** Test Cases ***` section
2. Use appropriate tags for categorization
3. Follow naming convention: `TC###_Descriptive_Name`
4. Add documentation describing the test purpose

### Adding New Keywords
1. Add helper keywords in the `*** Keywords ***` or `*** Keywords - Helper Functions ***` section
2. Document parameters and return values
3. Use clear, descriptive names

## Performance Considerations

- **TC023** tests stored procedure performance (should complete < 60 seconds)
- Large dataset queries may need optimization
- Consider running performance tests separately from functional tests

## Continuous Integration

### Example Jenkins/Azure DevOps Command
```powershell
# Run tests and generate reports
robot --outputdir test-results --xunit xunit-results.xml --loglevel INFO futa_bcr_cost_records_tests.robot

# Exit code: 0 = all tests passed, non-zero = failures
```

## References

- **Specification**: [futa-bcr_cost_records_insert_cpy-4767.md](../specs/futa-bcr/futa-bcr_cost_records_insert_cpy-4767.md)
- **Robot Framework User Guide**: https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html
- **Database Library Documentation**: https://github.com/franz-see/Robotframework-Database-Library

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review test execution logs (log.html)
3. Verify database connectivity and permissions
4. Ensure all prerequisites are installed

## Version History

- **v1.0** - Initial test suite creation
  - 25 test cases covering all specification scenarios
  - Smoke, configuration, functional, and validation tests
  - Example scenario implementations

