# FUTA BCR Test Suite - Quick Reference

## Quick Start

### 1. Verify Setup
```powershell
cd D:\newcaps\tests
.\verify_setup.ps1
```

### 2. Install Dependencies (if needed)
```powershell
pip install -r requirements.txt
```

### 3. Run All Tests
```powershell
robot futa_bcr_cost_records_tests.robot
```

## Common Test Commands

### By Test Category

```powershell
# Smoke tests (quick validation)
robot --include smoke futa_bcr_cost_records_tests.robot

# Configuration tests
robot --include configuration futa_bcr_cost_records_tests.robot

# Functional tests
robot --include functional futa_bcr_cost_records_tests.robot

# Validation tests
robot --include validation futa_bcr_cost_records_tests.robot

# Critical tests only
robot --include critical futa_bcr_cost_records_tests.robot
```

### By Scenario

```powershell
# Scenario 1: YTD < $7000
robot --include scenario1 futa_bcr_cost_records_tests.robot

# Scenario 2: YTD = $7000 (capped)
robot --include scenario2 futa_bcr_cost_records_tests.robot

# Scenario 3: Caps on current timecard
robot --include scenario3 futa_bcr_cost_records_tests.robot
```

### By State

```powershell
# California tests
robot --include CA futa_bcr_cost_records_tests.robot

# New York tests
robot --include NY futa_bcr_cost_records_tests.robot

# Connecticut tests
robot --include CT futa_bcr_cost_records_tests.robot
```

### By Year

```powershell
# 2025 tests
robot --include 2025 futa_bcr_cost_records_tests.robot

# 2026 tests
robot --include 2026 futa_bcr_cost_records_tests.robot
```

### By EOR

```powershell
# CAPS EOR tests
robot --include CAPS futa_bcr_cost_records_tests.robot

# PAI EOR tests
robot --include PAI futa_bcr_cost_records_tests.robot
```

### Combined Tags

```powershell
# CA and 2025 tests
robot --include CA AND 2025 futa_bcr_cost_records_tests.robot

# Functional or validation tests
robot --include functional OR validation futa_bcr_cost_records_tests.robot

# CAPS EOR functional tests
robot --include CAPS AND functional futa_bcr_cost_records_tests.robot
```

### Specific Test Cases

```powershell
# Run single test
robot --test "TC001_Verify_Database_Connection" futa_bcr_cost_records_tests.robot

# Run multiple specific tests
robot --test "TC001*" --test "TC002*" futa_bcr_cost_records_tests.robot

# Run all example scenarios
robot --include example1 OR example2 OR example3 futa_bcr_cost_records_tests.robot
```

## Output Options

### Custom Output Directory
```powershell
robot --outputdir results futa_bcr_cost_records_tests.robot
```

### Detailed Logging
```powershell
robot --loglevel DEBUG futa_bcr_cost_records_tests.robot
```

### Generate Custom Report Names
```powershell
robot --output my_output.xml --log my_log.html --report my_report.html futa_bcr_cost_records_tests.robot
```

### Timestamped Reports
```powershell
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
robot --outputdir "results_$timestamp" futa_bcr_cost_records_tests.robot
```

## Viewing Results

```powershell
# Open report in browser
Start-Process .\report.html

# Open detailed log
Start-Process .\log.html

# Open output XML (for CI/CD)
Start-Process .\output.xml
```

## Troubleshooting

### Check Database Connection
```powershell
# Using sqlcmd
sqlcmd -S cpas-db-dev1.dev.aws.castandcrew.com -d Caps_Pay_Payroll_Dev_Redesign -E -Q "SELECT @@VERSION"

# Using pyodbc
python -c "import pyodbc; conn = pyodbc.connect('DRIVER={ODBC Driver 17 for SQL Server};SERVER=cpas-db-dev1.dev.aws.castandcrew.com;DATABASE=Caps_Pay_Payroll_Dev_Redesign;Trusted_Connection=yes'); print('Connected successfully')"
```

### List Available ODBC Drivers
```powershell
python -c "import pyodbc; print('\n'.join(pyodbc.drivers()))"
```

### Verify Robot Framework
```powershell
robot --version
python -c "import robot; print(robot.__version__)"
```

### Verify Database Library
```powershell
python -c "import DatabaseLibrary; print('Database Library installed successfully')"
```

## Test Case Reference

| Test ID | Description | Tags |
|---------|-------------|------|
| TC001 | Verify Database Connection | smoke, database |
| TC002 | Verify Required Tables Exist | smoke, schema |
| TC003 | Verify Stored Procedure Exists | smoke, schema |
| TC004 | Verify Tax Rates 2025 CA | configuration, tax_rates, 2025, CA |
| TC005 | Verify Tax Rates 2025 NY | configuration, tax_rates, 2025, NY |
| TC006 | Verify Tax Rates 2025 CT | configuration, tax_rates, 2025, CT |
| TC007 | Verify Tax Rates 2026 CA | configuration, tax_rates, 2026, CA |
| TC008 | Scenario 1: YTD < Cap | scenario1, cost_creation, functional |
| TC009 | Scenario 2: YTD = Cap | scenario2, cost_creation, capping, functional |
| TC010 | Scenario 3: Caps on Timecard | scenario3, cost_creation, capping, functional |
| TC011 | Validate No Employee Exceeds Cap | validation, critical, data_integrity |
| TC012 | Validate Cost-Billing Alignment | validation, data_integrity |
| TC013 | EOR CAPS Work State Calculation | eor_rules, CAPS, functional |
| TC014 | EOR PAI Resident State Calculation | eor_rules, PAI, functional |
| TC015 | Billing Pool Multi-Client | billing_pool, multi_client, functional |
| TC016 | Multi-Client Cost Cap Per EOR | multi_client, cost_capping, example4, functional |
| TC017 | Example 1: Jane Doe (CA Resident) | example1, CA_resident, CAPS, multi_client |
| TC018 | Example 2: Bill Bailey (Non-CA) | example2, non_CA_resident, CAPS, NY |
| TC019 | Example 3: John Smith (PAI) | example3, PAI, NY_resident, resident_state |
| TC020 | Post-Cap Zero Values | capping, post_cap, validation |
| TC021 | Taxable Gross Continues After Cap | capping, taxable_gross, validation |
| TC022 | Tax Rate Application By Date | tax_rates, date_based, validation |
| TC023 | Stored Procedure Performance | performance, stored_procedure |
| TC024 | Data Integrity: Orphaned Records | data_integrity, validation |
| TC025 | Billing vs Cost Tax Comparison | validation, billing_cost_comparison |

## Continuous Integration Example

### Azure DevOps Pipeline
```yaml
steps:
- script: |
    pip install -r requirements.txt
  displayName: 'Install Dependencies'

- script: |
    robot --outputdir $(Build.ArtifactStagingDirectory) --xunit xunit-results.xml futa_bcr_cost_records_tests.robot
  displayName: 'Run Robot Tests'

- task: PublishTestResults@2
  inputs:
    testResultsFiles: '**/xunit-results.xml'
    testRunTitle: 'FUTA BCR Tests'
```

### Jenkins Pipeline
```groovy
stage('Test') {
    steps {
        bat 'pip install -r requirements.txt'
        bat 'robot --outputdir test-results --xunit xunit-results.xml futa_bcr_cost_records_tests.robot'
        junit 'test-results/xunit-results.xml'
    }
}
```

## Additional Resources

- **Robot Framework Documentation**: https://robotframework.org/
- **Database Library**: https://github.com/franz-see/Robotframework-Database-Library
- **pyodbc Documentation**: https://github.com/mkleehammer/pyodbc/wiki
- **Specification Document**: ../specs/futa-bcr/CPY-4767_futa-bcr_cost_records_insert_spec.md

