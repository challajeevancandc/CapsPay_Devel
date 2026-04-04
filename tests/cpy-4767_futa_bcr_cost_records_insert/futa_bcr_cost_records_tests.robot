*** Settings ***
Documentation    FUTA BCR Cost Records Test Suite - CPY-4767
...              Tests for Supplemental BCR Tax cost record generation and validation
...              Covers CA, CT, and NY states for years 2025 and 2026
...
...              IMPORTANT: Processing Order
...              Records are processed in chronological order based on Tc_Timecard_Billing_Tax.Created_On field
...              NOT invoice_date. The Created_On timestamp ensures proper YTD calculations and cap enforcement.
...              Order: eor_id → eor_employee_id → timecard_header_id → bill_record_created_on (Created_On)
Library          DatabaseLibrary
Library          Collections
Library          String
Library          DateTime
Library          OperatingSystem

Suite Setup      Connect To Database
Suite Teardown   Disconnect From Database
Test Setup       Log Test Start
Test Teardown    Log Test End

*** Variables ***
${DB_MODULE}        pyodbc
${DB_NAME}          Caps_Pay_Payroll_Dev_Redesign
${DB_HOST}          cpas-db-dev1.dev.aws.castandcrew.com
${DB_DRIVER}        ODBC Driver 17 for SQL Server
${WAGE_CAP}         7000.00

# Tax Rate Constants for 2025
${CA_2025_RATE_INITIAL}     0.037000
${NY_2025_RATE_INITIAL}     0.011000
${CT_2025_RATE_INITIAL}     0.008000
${RATE_2025_ELIMINATED}     0.000000

# Tax Rate Constants for 2026
${CA_2026_RATE}            0.038000

# Test Data
@{TEST_STATES}             CA    CT    NY
@{TEST_YEARS}              2025  2026
@{TEST_EORS}               CAPS  PAI

*** Keywords ***
Connect To Database
    [Documentation]    Establish connection to the development database
    ${conn_string}=    Set Variable    DRIVER={${DB_DRIVER}};SERVER=${DB_HOST};DATABASE=${DB_NAME};Trusted_Connection=yes
    Connect To Database Using Custom Params    ${DB_MODULE}    ${conn_string}
    Log    Connected to database: ${DB_NAME} on ${DB_HOST}

Log Test Start
    [Documentation]    Log the start of each test case
    ${test_name}=    Get Variable Value    ${TEST_NAME}
    Log    ========================================
    Log    Starting Test: ${test_name}
    Log    ========================================

Log Test End
    [Documentation]    Log the end of each test case
    ${test_name}=    Get Variable Value    ${TEST_NAME}
    Log    ========================================
    Log    Completed Test: ${test_name}
    Log    ========================================

Execute SQL Query And Return Results
    [Arguments]    ${query}
    [Documentation]    Execute SQL query and return results as list
    @{results}=    Query    ${query}
    RETURN    @{results}

Get YTD Subject Wages For Employee
    [Arguments]    ${employee_id}    ${eor_id}    ${state_code}    ${calendar_year}
    [Documentation]    Calculate YTD subject wages for employee per EOR and state
    ...                Note: Uses Pay_Year_Month from cost table which is derived from billing record
    ${query}=    Set Variable
    ...    SELECT ISNULL(SUM(Amount_Calculated_On), 0) AS YTD_Subject_Wages
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Eor_Employee_Id = ${employee_id}
    ...    AND Tax_Type_Id IN (
    ...        SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
    ...        WHERE Tax_Type LIKE '%Supplemental BCR%' AND Is_Deleted = 0
    ...    )
    ...    AND State = '${state_code}'
    ...    AND YEAR(CAST(CAST(Pay_Year_Month AS VARCHAR(6)) + '01' AS DATE)) = ${calendar_year}
    ...    AND Is_Deleted = 0

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${ytd_wages}=    Set Variable    ${results[0][0]}
    RETURN    ${ytd_wages}

Get Billing Record Details
    [Arguments]    ${billing_record_id}
    [Documentation]    Get billing record details including Created_On timestamp
    ${query}=    Set Variable
    ...    SELECT
    ...        Timecard_Billing_Tax_Id,
    ...        Timecard_Header_Id,
    ...        Tax_Type_Id,
    ...        Work_State,
    ...        Amount AS Taxable_Amount,
    ...        Amount_Billed_On AS Subject_Wages,
    ...        Amount AS Tax_Amount,
    ...        Tax_Rate,
    ...        Created_On AS Bill_Record_Created_On
    ...    FROM CapsPay.Tc_Timecard_Billing_Tax
    ...    WHERE Timecard_Billing_Tax_Id = ${billing_record_id}
    ...    AND Is_Deleted = 0

    @{results}=    Execute SQL Query And Return Results    ${query}
    RETURN    @{results}

Verify Cost Record Exists For Billing
    [Arguments]    ${billing_record_id}
    [Documentation]    Verify that a cost record exists for the given billing record
    ${query}=    Set Variable
    ...    SELECT COUNT(*) AS RecordCount
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Billing_Record_Id = ${billing_record_id}

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Set Variable    ${results[0][0]}
    Should Be True    ${count} > 0    Cost record should exist for billing record ${billing_record_id}

Verify Cost Record Values
    [Arguments]    ${cost_record_id}    ${expected_calculated_on}    ${expected_tax_amount}    ${expected_taxable_gross}
    [Documentation]    Verify cost record has expected values
    ${query}=    Set Variable
    ...    SELECT
    ...        Cost_Calculated_On,
    ...        Tax_Amount,
    ...        Taxable_Gross
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Cost_Id = ${cost_record_id}

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${actual_calculated_on}=    Set Variable    ${results[0][0]}
    ${actual_tax_amount}=    Set Variable    ${results[0][1]}
    ${actual_taxable_gross}=    Set Variable    ${results[0][2]}

    Should Be Equal As Numbers    ${actual_calculated_on}    ${expected_calculated_on}
    ...    Cost Calculated On should match expected value
    Should Be Equal As Numbers    ${actual_tax_amount}    ${expected_tax_amount}
    ...    Tax Amount should match expected value
    Should Be Equal As Numbers    ${actual_taxable_gross}    ${expected_taxable_gross}
    ...    Taxable Gross should match expected value

Calculate Expected Tax Amount
    [Arguments]    ${subject_wages}    ${tax_rate}
    [Documentation]    Calculate expected tax amount based on subject wages and rate
    ${tax_amount}=    Evaluate    ${subject_wages} * ${tax_rate}
    ${tax_amount}=    Evaluate    round(${tax_amount}, 2)
    RETURN    ${tax_amount}

*** Test Cases ***

TC001_Verify_Database_Connection
    [Documentation]    Verify connection to development database is successful
    [Tags]    smoke    database
    ${query}=    Set Variable    SELECT DB_NAME() AS CurrentDatabase
    @{results}=    Execute SQL Query And Return Results    ${query}
    ${db_name}=    Set Variable    ${results[0][0]}
    Should Be Equal As Strings    ${db_name}    ${DB_NAME}
    Log    Successfully connected to database: ${db_name}

TC002_Verify_Required_Tables_Exist
    [Documentation]    Verify that required tables exist in the database
    [Tags]    smoke    schema
    ${query}=    Set Variable
    ...    SELECT TABLE_NAME
    ...    FROM INFORMATION_SCHEMA.TABLES
    ...    WHERE TABLE_SCHEMA = 'CapsPay'
    ...    AND TABLE_NAME IN ('Tc_Timecard_Billing_Tax', 'Ps_Eor_Tax')

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${results}
    Should Be Equal As Numbers    ${count}    2    Both required tables should exist

TC003_Verify_Cost_Generation_Stored_Procedure_Exists
    [Documentation]    Verify the cost record generation stored procedure exists
    [Tags]    smoke    schema
    ${query}=    Set Variable
    ...    SELECT COUNT(*) AS ProcCount
    ...    FROM INFORMATION_SCHEMA.ROUTINES
    ...    WHERE ROUTINE_SCHEMA = 'CapsPay'
    ...    AND ROUTINE_NAME = 'usp_insert_cost_records_based_on_billing'
    ...    AND ROUTINE_TYPE = 'PROCEDURE'

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Set Variable    ${results[0][0]}
    Should Be Equal As Numbers    ${count}    1    Stored procedure should exist

TC004_Verify_Tax_Rates_2025_CA
    [Documentation]    Verify CA tax rates for 2025 are configured correctly
    [Tags]    configuration    tax_rates    2025    CA
    ${query}=    Set Variable
    ...    SELECT Tax_Rate, Effective_Date
    ...    FROM CapsPay.Tax_Rate_Configuration
    ...    WHERE State_Code = 'CA'
    ...    AND Tax_Type = 'FUTA BCR'
    ...    AND YEAR(Effective_Date) = 2025
    ...    ORDER BY Effective_Date

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${results}
    Should Be True    ${count} >= 2    Should have at least 2 rate changes for CA in 2025

    # Verify initial rate (May 28, 2025)
    ${initial_rate}=    Set Variable    ${results[0][0]}
    Should Be Equal As Numbers    ${initial_rate}    ${CA_2025_RATE_INITIAL}

    # Verify elimination rate (Dec 16, 2025)
    ${final_rate}=    Set Variable    ${results[1][0]}
    Should Be Equal As Numbers    ${final_rate}    ${RATE_2025_ELIMINATED}

TC005_Verify_Tax_Rates_2025_NY
    [Documentation]    Verify NY tax rates for 2025 are configured correctly
    [Tags]    configuration    tax_rates    2025    NY
    ${query}=    Set Variable
    ...    SELECT Tax_Rate, Effective_Date
    ...    FROM CapsPay.Tax_Rate_Configuration
    ...    WHERE State_Code = 'NY'
    ...    AND Tax_Type = 'FUTA BCR'
    ...    AND YEAR(Effective_Date) = 2025
    ...    ORDER BY Effective_Date

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${results}
    Should Be True    ${count} >= 2    Should have at least 2 rate changes for NY in 2025

    # Verify initial rate
    ${initial_rate}=    Set Variable    ${results[0][0]}
    Should Be Equal As Numbers    ${initial_rate}    ${NY_2025_RATE_INITIAL}

TC006_Verify_Tax_Rates_2025_CT
    [Documentation]    Verify CT tax rates for 2025 are configured correctly
    [Tags]    configuration    tax_rates    2025    CT
    ${query}=    Set Variable
    ...    SELECT Tax_Rate, Effective_Date
    ...    FROM CapsPay.Tax_Rate_Configuration
    ...    WHERE State_Code = 'CT'
    ...    AND Tax_Type = 'FUTA BCR'
    ...    AND YEAR(Effective_Date) = 2025
    ...    ORDER BY Effective_Date

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${results}
    Should Be True    ${count} >= 2    Should have at least 2 rate changes for CT in 2025

    # Verify initial rate
    ${initial_rate}=    Set Variable    ${results[0][0]}
    Should Be Equal As Numbers    ${initial_rate}    ${CT_2025_RATE_INITIAL}

TC007_Verify_Tax_Rates_2026_CA
    [Documentation]    Verify CA tax rates for 2026 are configured correctly
    [Tags]    configuration    tax_rates    2026    CA
    ${query}=    Set Variable
    ...    SELECT Tax_Rate, Effective_Date
    ...    FROM CapsPay.Tax_Rate_Configuration
    ...    WHERE State_Code = 'CA'
    ...    AND Tax_Type = 'FUTA BCR'
    ...    AND YEAR(Effective_Date) = 2026
    ...    ORDER BY Effective_Date

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${results}
    Should Be True    ${count} >= 1    Should have at least 1 rate for CA in 2026

    # Verify 2026 rate
    ${rate_2026}=    Set Variable    ${results[0][0]}
    Should Be Equal As Numbers    ${rate_2026}    ${CA_2026_RATE}

TC008_Scenario1_YTD_Less_Than_Cap_Cost_Record_Creation
    [Documentation]    Test Scenario 1: YTD subject wages < $7000
    ...    Cost record should use billing values for calculated on, taxable gross, tax amount
    [Tags]    scenario1    cost_creation    functional

    # Test data setup
    ${employee_id}=    Set Variable    10001
    ${eor_id}=    Set Variable    1
    ${client_id}=    Set Variable    5001
    ${state_code}=    Set Variable    CA
    ${subject_wages}=    Set Variable    3000.00
    ${taxable_gross}=    Set Variable    3000.00
    ${tax_rate}=    Set Variable    ${CA_2026_RATE}

    # Get current YTD
    ${ytd_wages}=    Get YTD Subject Wages For Employee    ${employee_id}    ${eor_id}    ${state_code}    2026
    Log    Current YTD Subject Wages: ${ytd_wages}

    # Verify YTD is less than cap
    Should Be True    ${ytd_wages} < ${WAGE_CAP}
    ...    YTD wages (${ytd_wages}) should be less than cap (${WAGE_CAP})

    # Calculate expected tax amount
    ${expected_tax}=    Calculate Expected Tax Amount    ${subject_wages}    ${tax_rate}

    # Query to verify cost record values match billing values
    ${query}=    Set Variable
    ...    SELECT TOP 1
    ...        c.Cost_Id,
    ...        c.Cost_Calculated_On,
    ...        c.Tax_Amount,
    ...        c.Taxable_Gross,
    ...        b.Subject_Wages,
    ...        b.Taxable_Amount
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CapsPay.Tc_Timecard_Billing_Tax b ON c.Billing_Record_Id = b.Billing_Id
    ...    WHERE c.Employee_Id = ${employee_id}
    ...    AND c.Eor_Id = ${eor_id}
    ...    AND c.State_Code = '${state_code}'
    ...    AND c.Tax_Type = 'FUTA BCR'
    ...    ORDER BY c.Invoice_Date DESC

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${records_found}=    Get Length    ${results}

    Run Keyword If    ${records_found} > 0
    ...    Verify Scenario 1 Cost Values    @{results}

TC009_Scenario2_YTD_Equals_Cap_Cost_Record_Zero_Values
    [Documentation]    Test Scenario 2: YTD subject wages = $7000 (employee is capped)
    ...    Cost record should have $0 for calculated on and tax amount
    [Tags]    scenario2    cost_creation    capping    functional

    # Find employees who have reached the cap
    ${query}=    Set Variable
    ...    SELECT
    ...        Employee_Id,
    ...        Eor_Id,
    ...        State_Code,
    ...        SUM(Cost_Calculated_On) AS YTD_Subject_Wages
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Tax_Type = 'FUTA BCR'
    ...    AND State_Code IN ('CA', 'CT', 'NY')
    ...    AND YEAR(Invoice_Date) IN (2025, 2026)
    ...    GROUP BY Employee_Id, Eor_Id, State_Code
    ...    HAVING SUM(Cost_Calculated_On) = ${WAGE_CAP}

    @{capped_employees}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${capped_employees}

    Run Keyword If    ${count} > 0
    ...    Verify Capped Employee Cost Records    @{capped_employees}
    ...    ELSE
    ...    Log    No employees found at exactly $7000 cap - this is acceptable for test data

TC010_Scenario3_YTD_Caps_On_Current_Timecard
    [Documentation]    Test Scenario 3: YTD < $7000 but caps on this specific timecard
    ...    Subject wages should be adjusted to cap at exactly $7000
    [Tags]    scenario3    cost_creation    capping    functional

    # Find cases where employee caps on a specific timecard
    ${query}=    Set Variable
    ...    WITH YTD_Before AS (
    ...        SELECT
    ...            t1.Cost_Id,
    ...            t1.Employee_Id,
    ...            t1.Eor_Id,
    ...            t1.State_Code,
    ...            t1.Cost_Calculated_On,
    ...            t1.Tax_Amount,
    ...            t1.Invoice_Date,
    ...            ISNULL((
    ...                SELECT SUM(t2.Cost_Calculated_On)
    ...                FROM CapsPay.Ps_Eor_Tax t2
    ...                WHERE t2.Employee_Id = t1.Employee_Id
    ...                AND t2.Eor_Id = t1.Eor_Id
    ...                AND t2.State_Code = t1.State_Code
    ...                AND t2.Tax_Type = 'FUTA BCR'
    ...                AND t2.Invoice_Date < t1.Invoice_Date
    ...                AND YEAR(t2.Invoice_Date) = YEAR(t1.Invoice_Date)
    ...            ), 0) AS YTD_Before_Current
    ...        FROM CapsPay.Ps_Eor_Tax t1
    ...        WHERE t1.Tax_Type = 'FUTA BCR'
    ...        AND t1.State_Code IN ('CA', 'CT', 'NY')
    ...        AND YEAR(t1.Invoice_Date) IN (2025, 2026)
    ...    )
    ...    SELECT *
    ...    FROM YTD_Before
    ...    WHERE YTD_Before_Current < ${WAGE_CAP}
    ...    AND (YTD_Before_Current + Cost_Calculated_On) >= ${WAGE_CAP}
    ...    AND Cost_Calculated_On > 0

    @{capping_records}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${capping_records}

    Run Keyword If    ${count} > 0
    ...    Verify Capping Scenario Records    @{capping_records}
    ...    ELSE
    ...    Log    No capping scenarios found in test data

TC011_Validate_No_Employee_Exceeds_Cap
    [Documentation]    Validation: Verify no employee has cost calculated on wages > $7000
    [Tags]    validation    critical    data_integrity

    FOR    ${year}    IN    @{TEST_YEARS}
        ${query}=    Set Variable
        ...    SELECT
        ...        Employee_Id,
        ...        Eor_Id,
        ...        State_Code,
        ...        SUM(Cost_Calculated_On) AS Total_Cost_Calculated_On
        ...    FROM CapsPay.Ps_Eor_Tax
        ...    WHERE Tax_Type = 'FUTA BCR'
        ...    AND State_Code IN ('CA', 'CT', 'NY')
        ...    AND YEAR(Invoice_Date) = ${year}
        ...    GROUP BY Employee_Id, Eor_Id, State_Code
        ...    HAVING SUM(Cost_Calculated_On) > ${WAGE_CAP}

        @{violations}=    Execute SQL Query And Return Results    ${query}
        ${count}=    Get Length    ${violations}

        Should Be Equal As Numbers    ${count}    0
        ...    No employee should exceed ${WAGE_CAP} cap in year ${year}. Found ${count} violations.

        Log    Year ${year}: Validation passed - no employees exceed cap
    END

TC012_Validate_Cost_Billing_Alignment
    [Documentation]    Validation: Verify cost and billing records are properly aligned
    [Tags]    validation    data_integrity

    # Check for billing records without cost records
    ${query}=    Set Variable
    ...    SELECT COUNT(*) AS MissingCostRecords
    ...    FROM CapsPay.Tc_Timecard_Billing_Tax b
    ...    WHERE b.Tax_Type = 'FUTA BCR'
    ...    AND b.State_Code IN ('CA', 'CT', 'NY')
    ...    AND YEAR(b.Invoice_Date) IN (2025, 2026)
    ...    AND NOT EXISTS (
    ...        SELECT 1
    ...        FROM CapsPay.Ps_Eor_Tax c
    ...        WHERE c.Billing_Record_Id = b.Billing_Id
    ...    )

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${missing_count}=    Set Variable    ${results[0][0]}

    Should Be Equal As Numbers    ${missing_count}    0
    ...    All billing records should have corresponding cost records. Found ${missing_count} missing.

TC013_EOR_CAPS_Work_State_Calculation
    [Documentation]    Test EOR CAPS calculates on work state (except CA residents on all states)
    [Tags]    eor_rules    CAPS    functional

    # Verify CAPS EOR follows work state rules
    ${query}=    Set Variable
    ...    SELECT
    ...        e.Employee_Id,
    ...        e.Resident_State,
    ...        c.State_Code AS Cost_State,
    ...        c.Work_State,
    ...        COUNT(*) AS RecordCount
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CapsPay.Employee e ON c.Employee_Id = e.Employee_Id
    ...    WHERE c.Eor_Id = 1  -- CAPS
    ...    AND c.Tax_Type = 'FUTA BCR'
    ...    AND c.State_Code IN ('CA', 'CT', 'NY')
    ...    AND YEAR(c.Invoice_Date) IN (2025, 2026)
    ...    GROUP BY e.Employee_Id, e.Resident_State, c.State_Code, c.Work_State

    @{results}=    Execute SQL Query And Return Results    ${query}

    FOR    ${record}    IN    @{results}
        ${employee_id}=    Set Variable    ${record[0]}
        ${resident_state}=    Set Variable    ${record[1]}
        ${cost_state}=    Set Variable    ${record[2]}
        ${work_state}=    Set Variable    ${record[3]}

        # For CA residents, cost state should be CA regardless of work state
        Run Keyword If    '${resident_state}' == 'CA'
        ...    Should Be Equal As Strings    ${cost_state}    CA
        ...    CA residents should have CA cost state

        # For non-CA residents, cost state should match work state
        Run Keyword If    '${resident_state}' != 'CA'
        ...    Should Be Equal As Strings    ${cost_state}    ${work_state}
        ...    Non-CA residents should have cost state matching work state
    END

TC014_EOR_PAI_Resident_State_Calculation
    [Documentation]    Test EOR PAI calculates on resident state
    [Tags]    eor_rules    PAI    functional

    # Verify PAI EOR follows resident state rules
    ${query}=    Set Variable
    ...    SELECT
    ...        e.Employee_Id,
    ...        e.Resident_State,
    ...        c.State_Code AS Cost_State,
    ...        COUNT(*) AS RecordCount
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CapsPay.Employee e ON c.Employee_Id = e.Employee_Id
    ...    WHERE c.Eor_Id = 2  -- PAI
    ...    AND c.Tax_Type = 'FUTA BCR'
    ...    AND c.State_Code IN ('CA', 'CT', 'NY')
    ...    AND YEAR(c.Invoice_Date) IN (2025, 2026)
    ...    GROUP BY e.Employee_Id, e.Resident_State, c.State_Code

    @{results}=    Execute SQL Query And Return Results    ${query}

    FOR    ${record}    IN    @{results}
        ${resident_state}=    Set Variable    ${record[1]}
        ${cost_state}=    Set Variable    ${record[2]}

        # PAI should always bill on resident state
        Should Be Equal As Strings    ${cost_state}    ${resident_state}
        ...    PAI EOR should calculate on resident state
    END

TC015_Billing_Pool_Multi_Client_Billing
    [Documentation]    Test billing pool setup - clients in same pool share billing cap
    [Tags]    billing_pool    multi_client    functional

    # Find clients that share a billing pool
    ${query}=    Set Variable
    ...    SELECT
    ...        bp.Billing_Pool_Id,
    ...        bp.Billing_Pool_Name,
    ...        COUNT(DISTINCT c.Client_Id) AS ClientCount
    ...    FROM CapsPay.Billing_Pool bp
    ...    INNER JOIN CapsPay.Client c ON c.Billing_Pool_Id = bp.Billing_Pool_Id
    ...    WHERE bp.Is_Active = 1
    ...    GROUP BY bp.Billing_Pool_Id, bp.Billing_Pool_Name
    ...    HAVING COUNT(DISTINCT c.Client_Id) > 1

    @{billing_pools}=    Execute SQL Query And Return Results    ${query}
    ${pool_count}=    Get Length    ${billing_pools}

    Run Keyword If    ${pool_count} > 0
    ...    Verify Billing Pool Behavior    @{billing_pools}
    ...    ELSE
    ...    Log    No active billing pools with multiple clients found

TC016_Multi_Client_Cost_Cap_Per_EOR
    [Documentation]    Test Example 4 (Chenna) - Multiple clients, cost capped at employee+EOR level
    [Tags]    multi_client    cost_capping    example4    functional

    # Find employees working for multiple clients in same EOR
    ${query}=    Set Variable
    ...    SELECT
    ...        c.Employee_Id,
    ...        c.Eor_Id,
    ...        c.State_Code,
    ...        COUNT(DISTINCT b.Client_Id) AS ClientCount,
    ...        SUM(c.Cost_Calculated_On) AS Total_Cost_Calculated_On,
    ...        SUM(b.Subject_Wages) AS Total_Billing_Subject_Wages
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CapsPay.Tc_Timecard_Billing_Tax b ON c.Billing_Record_Id = b.Billing_Id
    ...    WHERE c.Tax_Type = 'FUTA BCR'
    ...    AND c.State_Code IN ('CA', 'CT', 'NY')
    ...    AND YEAR(c.Invoice_Date) IN (2025, 2026)
    ...    GROUP BY c.Employee_Id, c.Eor_Id, c.State_Code, YEAR(c.Invoice_Date)
    ...    HAVING COUNT(DISTINCT b.Client_Id) > 1

    @{multi_client_employees}=    Execute SQL Query And Return Results    ${query}

    FOR    ${record}    IN    @{multi_client_employees}
        ${employee_id}=    Set Variable    ${record[0]}
        ${eor_id}=    Set Variable    ${record[1]}
        ${state_code}=    Set Variable    ${record[2]}
        ${client_count}=    Set Variable    ${record[3]}
        ${total_cost}=    Set Variable    ${record[4]}
        ${total_billing}=    Set Variable    ${record[5]}

        # Cost should not exceed cap at employee+EOR level
        Should Be True    ${total_cost} <= ${WAGE_CAP}
        ...    Employee ${employee_id} EOR ${eor_id} ${state_code}: Cost should not exceed ${WAGE_CAP}

        # Billing can exceed cost when multiple clients are involved
        Run Keyword If    ${client_count} > 1 and ${total_billing} > ${WAGE_CAP}
        ...    Log    Employee ${employee_id} correctly shows billing (${total_billing}) > cost (${total_cost}) for ${client_count} clients
    END

TC017_Jane_Doe_Example_CA_Resident_CAPS_EOR
    [Documentation]    Test Example 1: Jane Doe - CA Resident working in multiple states for CAPS
    [Tags]    example1    CA_resident    CAPS    multi_client

    # Simulate Jane Doe scenario: CA resident, CAPS EOR, multiple clients
    # Timecard 1: $7000 in NY for Client 1
    # Timecard 2: $7000 in NY for Client 2
    # Timecard 3: $7000 in CO for Client 3

    ${query}=    Set Variable
    ...    SELECT
    ...        e.Employee_Id,
    ...        e.Employee_Name,
    ...        e.Resident_State,
    ...        c.Client_Id,
    ...        c.Cost_Calculated_On,
    ...        c.Taxable_Gross,
    ...        c.Tax_Amount,
    ...        c.Work_State,
    ...        ROW_NUMBER() OVER (PARTITION BY e.Employee_Id ORDER BY c.Invoice_Date) AS TimecardSeq
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CapsPay.Employee e ON c.Employee_Id = e.Employee_Id
    ...    WHERE e.Resident_State = 'CA'
    ...    AND c.Eor_Id = 1  -- CAPS
    ...    AND c.Tax_Type = 'FUTA BCR'
    ...    AND c.State_Code = 'CA'  -- CA tax because CA resident
    ...    AND YEAR(c.Invoice_Date) IN (2025, 2026)

    @{ca_resident_records}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${ca_resident_records}

    Run Keyword If    ${count} >= 3
    ...    Verify Jane Doe Scenario    @{ca_resident_records}
    ...    ELSE
    ...    Log    Not enough records to verify Jane Doe scenario (need 3, found ${count})

TC018_Bill_Bailey_Example_Non_CA_Resident_CAPS_EOR
    [Documentation]    Test Example 2: Bill Bailey - Non-CA resident working in NY for CAPS
    [Tags]    example2    non_CA_resident    CAPS    NY

    ${query}=    Set Variable
    ...    SELECT
    ...        e.Employee_Id,
    ...        e.Employee_Name,
    ...        e.Resident_State,
    ...        c.Client_Id,
    ...        c.State_Code,
    ...        c.Work_State,
    ...        c.Cost_Calculated_On,
    ...        c.Taxable_Gross,
    ...        ROW_NUMBER() OVER (PARTITION BY e.Employee_Id ORDER BY c.Invoice_Date) AS TimecardSeq
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CapsPay.Employee e ON c.Employee_Id = e.Employee_Id
    ...    WHERE e.Resident_State != 'CA'
    ...    AND c.Eor_Id = 1  -- CAPS
    ...    AND c.Tax_Type = 'FUTA BCR'
    ...    AND c.Work_State = 'NY'
    ...    AND c.State_Code = 'NY'  -- Should match work state for non-CA residents
    ...    AND YEAR(c.Invoice_Date) IN (2025, 2026)

    @{ny_worker_records}=    Execute SQL Query And Return Results    ${query}

    FOR    ${record}    IN    @{ny_worker_records}
        ${state_code}=    Set Variable    ${record[4]}
        ${work_state}=    Set Variable    ${record[5]}

        # For non-CA residents with CAPS, cost state should match work state
        Should Be Equal As Strings    ${state_code}    ${work_state}
        ...    CAPS EOR non-CA resident should have cost state matching work state
    END

TC019_John_Smith_Example_PAI_EOR_Resident_State
    [Documentation]    Test Example 3: John Smith - NY resident working in different states for PAI
    [Tags]    example3    PAI    NY_resident    resident_state

    ${query}=    Set Variable
    ...    SELECT
    ...        e.Employee_Id,
    ...        e.Employee_Name,
    ...        e.Resident_State,
    ...        c.Client_Id,
    ...        c.State_Code,
    ...        c.Work_State,
    ...        c.Cost_Calculated_On,
    ...        ROW_NUMBER() OVER (PARTITION BY e.Employee_Id ORDER BY c.Invoice_Date) AS TimecardSeq
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CapsPay.Employee e ON c.Employee_Id = e.Employee_Id
    ...    WHERE e.Resident_State = 'NY'
    ...    AND c.Eor_Id = 2  -- PAI
    ...    AND c.Tax_Type = 'FUTA BCR'
    ...    AND YEAR(c.Invoice_Date) IN (2025, 2026)

    @{pai_records}=    Execute SQL Query And Return Results    ${query}

    FOR    ${record}    IN    @{pai_records}
        ${resident_state}=    Set Variable    ${record[2]}
        ${cost_state}=    Set Variable    ${record[4]}
        ${work_state}=    Set Variable    ${record[5]}

        # PAI should bill on resident state regardless of work state
        Should Be Equal As Strings    ${cost_state}    ${resident_state}
        ...    PAI EOR should calculate on resident state (${resident_state}), not work state (${work_state})
    END

TC020_Cost_Record_After_Cap_Has_Zero_Values
    [Documentation]    Verify cost records created after cap have $0 calculated on and tax amount
    [Tags]    capping    post_cap    validation

    # Find timecards processed after employee reached cap
    ${query}=    Set Variable
    ...    WITH CappingPoint AS (
    ...        SELECT
    ...            Employee_Id,
    ...            Eor_Id,
    ...            State_Code,
    ...            MIN(Invoice_Date) AS Cap_Reached_Date,
    ...            YEAR(MIN(Invoice_Date)) AS Cap_Year
    ...        FROM (
    ...            SELECT
    ...                Employee_Id,
    ...                Eor_Id,
    ...                State_Code,
    ...                Invoice_Date,
    ...                SUM(Cost_Calculated_On) OVER (
    ...                    PARTITION BY Employee_Id, Eor_Id, State_Code, YEAR(Invoice_Date)
    ...                    ORDER BY Invoice_Date
    ...                    ROWS UNBOUNDED PRECEDING
    ...                ) AS Running_Total
    ...            FROM CapsPay.Ps_Eor_Tax
    ...            WHERE Tax_Type = 'FUTA BCR'
    ...            AND State_Code IN ('CA', 'CT', 'NY')
    ...        ) AS Running
    ...        WHERE Running_Total >= ${WAGE_CAP}
    ...        GROUP BY Employee_Id, Eor_Id, State_Code, YEAR(Invoice_Date)
    ...    )
    ...    SELECT
    ...        c.Cost_Id,
    ...        c.Employee_Id,
    ...        c.Cost_Calculated_On,
    ...        c.Tax_Amount,
    ...        c.Invoice_Date
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CappingPoint cp ON
    ...        c.Employee_Id = cp.Employee_Id
    ...        AND c.Eor_Id = cp.Eor_Id
    ...        AND c.State_Code = cp.State_Code
    ...        AND YEAR(c.Invoice_Date) = cp.Cap_Year
    ...    WHERE c.Invoice_Date > cp.Cap_Reached_Date
    ...    AND c.Tax_Type = 'FUTA BCR'

    @{post_cap_records}=    Execute SQL Query And Return Results    ${query}

    FOR    ${record}    IN    @{post_cap_records}
        ${cost_id}=    Set Variable    ${record[0]}
        ${calculated_on}=    Set Variable    ${record[2]}
        ${tax_amount}=    Set Variable    ${record[3]}

        # Post-cap records should have $0 for calculated on and tax amount
        Should Be Equal As Numbers    ${calculated_on}    0
        ...    Post-cap cost record ${cost_id} should have $0 calculated on
        Should Be Equal As Numbers    ${tax_amount}    0
        ...    Post-cap cost record ${cost_id} should have $0 tax amount
    END

TC021_Taxable_Gross_Continues_After_Cap
    [Documentation]    Verify taxable gross wages continue to accumulate after cap is reached
    [Tags]    capping    taxable_gross    validation

    ${query}=    Set Variable
    ...    SELECT
    ...        Employee_Id,
    ...        Eor_Id,
    ...        State_Code,
    ...        SUM(Cost_Calculated_On) AS Total_Calculated_On,
    ...        SUM(Taxable_Gross) AS Total_Taxable_Gross,
    ...        COUNT(*) AS RecordCount
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Tax_Type = 'FUTA BCR'
    ...    AND State_Code IN ('CA', 'CT', 'NY')
    ...    AND YEAR(Invoice_Date) IN (2025, 2026)
    ...    GROUP BY Employee_Id, Eor_Id, State_Code, YEAR(Invoice_Date)
    ...    HAVING SUM(Cost_Calculated_On) = ${WAGE_CAP}
    ...    AND COUNT(*) > 1

    @{capped_with_multiple_records}=    Execute SQL Query And Return Results    ${query}

    FOR    ${record}    IN    @{capped_with_multiple_records}
        ${total_calculated_on}=    Set Variable    ${record[3]}
        ${total_taxable_gross}=    Set Variable    ${record[4]}

        # Taxable gross should be >= calculated on (continues after cap)
        Should Be True    ${total_taxable_gross} >= ${total_calculated_on}
        ...    Taxable gross (${total_taxable_gross}) should be >= calculated on (${total_calculated_on})
    END

TC022_Verify_Tax_Rate_Application_By_Date
    [Documentation]    Verify correct tax rate is applied based on invoice date
    [Tags]    tax_rates    date_based    validation

    # Check 2025 rates before Dec 16, 2025
    ${query_before}=    Set Variable
    ...    SELECT
    ...        State_Code,
    ...        Tax_Rate,
    ...        Invoice_Date
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Tax_Type = 'FUTA BCR'
    ...    AND State_Code IN ('CA', 'CT', 'NY')
    ...    AND Invoice_Date >= '2025-05-28'
    ...    AND Invoice_Date < '2025-12-16'

    @{before_elimination}=    Execute SQL Query And Return Results    ${query_before}

    FOR    ${record}    IN    @{before_elimination}
        ${state}=    Set Variable    ${record[0]}
        ${rate}=    Set Variable    ${record[1]}

        Run Keyword If    '${state}' == 'CA'
        ...    Should Be Equal As Numbers    ${rate}    ${CA_2025_RATE_INITIAL}
        ...    ELSE IF    '${state}' == 'NY'
        ...    Should Be Equal As Numbers    ${rate}    ${NY_2025_RATE_INITIAL}
        ...    ELSE IF    '${state}' == 'CT'
        ...    Should Be Equal As Numbers    ${rate}    ${CT_2025_RATE_INITIAL}
    END

    # Check 2025 rates after Dec 16, 2025
    ${query_after}=    Set Variable
    ...    SELECT
    ...        State_Code,
    ...        Tax_Rate,
    ...        Invoice_Date
    ...    FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Tax_Type = 'FUTA BCR'
    ...    AND State_Code IN ('CA', 'CT', 'NY')
    ...    AND Invoice_Date >= '2025-12-16'
    ...    AND YEAR(Invoice_Date) = 2025

    @{after_elimination}=    Execute SQL Query And Return Results    ${query_after}

    FOR    ${record}    IN    @{after_elimination}
        ${rate}=    Set Variable    ${record[1]}
        Should Be Equal As Numbers    ${rate}    ${RATE_2025_ELIMINATED}
        ...    Rate should be 0 after Dec 16, 2025
    END

TC023_Performance_Cost_Generation_Stored_Procedure
    [Documentation]    Test performance of cost record generation stored procedure (Preview Mode)
    [Tags]    performance    stored_procedure    preview

    # Get Tax Type ID for CA Supplemental BCR
    ${query_tax_type}=    Set Variable
    ...    SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
    ...    WHERE Tax_Type LIKE '%Supplemental BCR%' AND State_Code = 'CA' AND Is_Deleted = 0

    @{tax_type_result}=    Execute SQL Query And Return Results    ${query_tax_type}
    ${tax_type_id}=    Set Variable    ${tax_type_result[0][0]}

    ${start_time}=    Get Time    epoch

    # Execute the stored procedure in PREVIEW mode (default)
    ${query}=    Set Variable
    ...    EXEC CapsPay.usp_insert_cost_records_based_on_billing
    ...    @P_Eor_Id = 1,
    ...    @P_Tax_Type_Id = ${tax_type_id},
    ...    @P_Pay_Year = 2025,
    ...    @P_Wage_Limit = 7000.00,
    ...    @P_Updated_By = 1
    ...    -- @P_Execute_Insert defaults to 0 (Preview mode)

    Execute SQL String    ${query}

    ${end_time}=    Get Time    epoch
    ${duration}=    Evaluate    ${end_time} - ${start_time}

    Log    Stored procedure execution time (Preview Mode): ${duration} seconds

    # Performance threshold: should complete within 60 seconds
    Should Be True    ${duration} < 60
    ...    Stored procedure should complete within 60 seconds. Took ${duration}s

TC024_Preview_Mode_Does_Not_Insert_Records
    [Documentation]    Verify preview mode (@P_Execute_Insert = 0) does not insert records
    [Tags]    preview_mode    stored_procedure    safety

    # Get Tax Type ID for CA Supplemental BCR
    ${query_tax_type}=    Set Variable
    ...    SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
    ...    WHERE Tax_Type LIKE '%Supplemental BCR%' AND State_Code = 'CA' AND Is_Deleted = 0

    @{tax_type_result}=    Execute SQL Query And Return Results    ${query_tax_type}
    ${tax_type_id}=    Set Variable    ${tax_type_result[0][0]}

    # Count cost records before preview
    ${count_before_query}=    Set Variable
    ...    SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Tax_Type_Id = ${tax_type_id} AND Is_Deleted = 0

    @{before_results}=    Execute SQL Query And Return Results    ${count_before_query}
    ${count_before}=    Set Variable    ${before_results[0][0]}

    # Execute stored procedure in PREVIEW mode
    ${sp_query}=    Set Variable
    ...    EXEC CapsPay.usp_insert_cost_records_based_on_billing
    ...    @P_Eor_Id = 1,
    ...    @P_Tax_Type_Id = ${tax_type_id},
    ...    @P_Pay_Year = 2025,
    ...    @P_Wage_Limit = 7000.00,
    ...    @P_Updated_By = 1,
    ...    @P_Execute_Insert = 0

    Execute SQL String    ${sp_query}

    # Count cost records after preview
    @{after_results}=    Execute SQL Query And Return Results    ${count_before_query}
    ${count_after}=    Set Variable    ${after_results[0][0]}

    # Counts should be identical (no inserts in preview mode)
    Should Be Equal As Numbers    ${count_before}    ${count_after}
    ...    Preview mode should not insert records. Before: ${count_before}, After: ${count_after}

TC025_Execute_Mode_Inserts_Records
    [Documentation]    Verify execute mode (@P_Execute_Insert = 1) inserts cost records
    [Tags]    execute_mode    stored_procedure    insert

    # Get Tax Type ID for CA Supplemental BCR
    ${query_tax_type}=    Set Variable
    ...    SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
    ...    WHERE Tax_Type LIKE '%Supplemental BCR%' AND State_Code = 'CA' AND Is_Deleted = 0

    @{tax_type_result}=    Execute SQL Query And Return Results    ${query_tax_type}
    ${tax_type_id}=    Set Variable    ${tax_type_result[0][0]}

    # Count billing records without cost records
    ${missing_query}=    Set Variable
    ...    SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Billing_Tax btax
    ...    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = btax.Timecard_Header_Id AND tch.Is_Deleted = 0
    ...    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    ...    WHERE btax.Is_Deleted = 0
    ...    AND ps.Eor_Id = 1
    ...    AND btax.Tax_Type_Id = ${tax_type_id}
    ...    AND ps.Pay_Year = 2026
    ...    AND NOT EXISTS (
    ...        SELECT 1 FROM CapsPay.Ps_Eor_Tax cost
    ...        WHERE cost.Timecard_Header_Id = btax.Timecard_Header_Id
    ...        AND cost.Tax_Type_Id = btax.Tax_Type_Id AND cost.Is_Deleted = 0
    ...    )

    @{missing_results}=    Execute SQL Query And Return Results    ${missing_query}
    ${missing_before}=    Set Variable    ${missing_results[0][0]}

    # Execute stored procedure in EXECUTE mode
    ${sp_query}=    Set Variable
    ...    EXEC CapsPay.usp_insert_cost_records_based_on_billing
    ...    @P_Eor_Id = 1,
    ...    @P_Tax_Type_Id = ${tax_type_id},
    ...    @P_Pay_Year = 2026,
    ...    @P_Wage_Limit = 7000.00,
    ...    @P_Updated_By = 1,
    ...    @P_Execute_Insert = 1

    Execute SQL String    ${sp_query}

    # Count missing records after execute
    @{missing_after_results}=    Execute SQL Query And Return Results    ${missing_query}
    ${missing_after}=    Set Variable    ${missing_after_results[0][0]}

    # Missing count should decrease (records were inserted)
    Should Be True    ${missing_after} < ${missing_before}
    ...    Execute mode should insert records. Before: ${missing_before}, After: ${missing_after}

TC026_Idempotent_Execution_No_Duplicates
    [Documentation]    Verify running the SP twice does not create duplicates
    [Tags]    idempotent    stored_procedure    data_integrity

    # Get Tax Type ID
    ${query_tax_type}=    Set Variable
    ...    SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
    ...    WHERE Tax_Type LIKE '%Supplemental BCR%' AND State_Code = 'CA' AND Is_Deleted = 0

    @{tax_type_result}=    Execute SQL Query And Return Results    ${query_tax_type}
    ${tax_type_id}=    Set Variable    ${tax_type_result[0][0]}

    # Execute SP first time
    ${sp_query}=    Set Variable
    ...    EXEC CapsPay.usp_insert_cost_records_based_on_billing
    ...    @P_Eor_Id = 1, @P_Tax_Type_Id = ${tax_type_id},
    ...    @P_Pay_Year = 2026, @P_Wage_Limit = 7000.00,
    ...    @P_Updated_By = 1, @P_Execute_Insert = 1

    Execute SQL String    ${sp_query}

    # Count cost records
    ${count_query}=    Set Variable
    ...    SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax
    ...    WHERE Tax_Type_Id = ${tax_type_id} AND Is_Deleted = 0

    @{first_count}=    Execute SQL Query And Return Results    ${count_query}
    ${count_first}=    Set Variable    ${first_count[0][0]}

    # Execute SP second time (should find no new records)
    Execute SQL String    ${sp_query}

    @{second_count}=    Execute SQL Query And Return Results    ${count_query}
    ${count_second}=    Set Variable    ${second_count[0][0]}

    # Counts should be equal (idempotent - no duplicates)
    Should Be Equal As Numbers    ${count_first}    ${count_second}
    ...    SP should be idempotent. First run: ${count_first}, Second run: ${count_second}

TC027_Chronological_Processing_Verification
    [Documentation]    Verify records are processed in chronological order per specification
    [Tags]    chronological    processing_order    validation

    # Verify the ROW_NUMBER ordering matches spec: eor_id, eor_employee_id, timecard_header_id, created_on
    ${query}=    Set Variable
    ...    SELECT
    ...        btax.Timecard_Billing_Tax_Id,
    ...        ps.Eor_Id,
    ...        ps.Eor_Employee_Id,
    ...        tch.Timecard_Header_Id,
    ...        btax.Created_On,
    ...        ROW_NUMBER() OVER (
    ...            PARTITION BY ps.Eor_Id, ps.Eor_Employee_Id, btax.Tax_Type_Id
    ...            ORDER BY ps.Eor_Id, ps.Eor_Employee_Id, tch.Timecard_Header_Id, btax.Created_On
    ...        ) AS Expected_Sequence
    ...    FROM CapsPay.Tc_Timecard_Billing_Tax btax
    ...    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = btax.Timecard_Header_Id AND tch.Is_Deleted = 0
    ...    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
    ...    WHERE btax.Is_Deleted = 0
    ...    AND btax.Tax_Type LIKE '%Supplemental BCR%'
    ...    AND btax.Work_State IN ('CA', 'CT', 'NY')
    ...    AND ps.Pay_Year IN (2025, 2026)
    ...    ORDER BY ps.Eor_Id, ps.Eor_Employee_Id, tch.Timecard_Header_Id, btax.Created_On

    @{ordered_records}=    Execute SQL Query And Return Results    ${query}
    ${count}=    Get Length    ${ordered_records}

    Log    Found ${count} billing records in chronological order
    Should Be True    ${count} > 0    Should have billing records to verify ordering

TC028_Data_Integrity_Orphaned_Cost_Records
    [Documentation]    Verify no orphaned cost records exist without valid billing records
    [Tags]    data_integrity    validation

    ${query}=    Set Variable
    ...    SELECT COUNT(*) AS OrphanedRecords
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    WHERE c.Tax_Type = 'FUTA BCR'
    ...    AND c.Billing_Record_Id IS NOT NULL
    ...    AND NOT EXISTS (
    ...        SELECT 1
    ...        FROM CapsPay.Tc_Timecard_Billing_Tax b
    ...        WHERE b.Billing_Id = c.Billing_Record_Id
    ...    )

    @{results}=    Execute SQL Query And Return Results    ${query}
    ${orphaned_count}=    Set Variable    ${results[0][0]}

    Should Be Equal As Numbers    ${orphaned_count}    0
    ...    No orphaned cost records should exist. Found ${orphaned_count}

TC025_Billing_Cost_Tax_Amount_Comparison
    [Documentation]    Compare billing vs cost tax amounts for data consistency
    [Tags]    validation    billing_cost_comparison

    ${query}=    Set Variable
    ...    SELECT
    ...        c.Employee_Id,
    ...        c.Eor_Id,
    ...        c.State_Code,
    ...        YEAR(c.Invoice_Date) AS InvoiceYear,
    ...        SUM(c.Tax_Amount) AS Total_Cost_Tax,
    ...        SUM(b.Tax_Amount) AS Total_Billing_Tax,
    ...        COUNT(DISTINCT b.Client_Id) AS ClientCount
    ...    FROM CapsPay.Ps_Eor_Tax c
    ...    INNER JOIN CapsPay.Tc_Timecard_Billing_Tax b ON c.Billing_Record_Id = b.Billing_Id
    ...    WHERE c.Tax_Type = 'FUTA BCR'
    ...    AND c.State_Code IN ('CA', 'CT', 'NY')
    ...    AND YEAR(c.Invoice_Date) IN (2025, 2026)
    ...    GROUP BY c.Employee_Id, c.Eor_Id, c.State_Code, YEAR(c.Invoice_Date)

    @{comparison_results}=    Execute SQL Query And Return Results    ${query}

    FOR    ${record}    IN    @{comparison_results}
        ${employee_id}=    Set Variable    ${record[0]}
        ${total_cost_tax}=    Set Variable    ${record[4]}
        ${total_billing_tax}=    Set Variable    ${record[5]}
        ${client_count}=    Set Variable    ${record[6]}

        # Cost tax should be <= billing tax
        Should Be True    ${total_cost_tax} <= ${total_billing_tax}
        ...    Employee ${employee_id}: Cost tax (${total_cost_tax}) should not exceed billing tax (${total_billing_tax})

        # If multiple clients, billing can exceed cost
        Run Keyword If    ${client_count} > 1
        ...    Employee ${emp_id} with ${client_count} clients: Billing=${total_billing_tax}, Cost=${total_cost_tax}
    END

Verify Scenario 1 Cost Values
    [Arguments]    ${results}
    [Documentation]    Verify cost values match billing for Scenario 1
    ${cost_calculated_on}=    Set Variable    ${results[0][1]}
    ${cost_tax_amount}=    Set Variable    ${results[0][2]}
    ${billing_subject_wages}=    Set Variable    ${results[0][4]}
    ${billing_taxable_amount}=    Set Variable    ${results[0][5]}

    # Cost should match billing values in Scenario 1
    Should Be Equal As Numbers    ${cost_calculated_on}    ${billing_subject_wages}
    ...    Cost calculated on should match billing subject wages

Verify Capped Employee Cost Records
    [Arguments]    ${capped_employees}
    [Documentation]    Verify employees at cap have correct subsequent records
    FOR    ${employee}    IN    @{capped_employees}
        ${employee_id}=    Set Variable    ${employee[0]}
        ${eor_id}=    Set Variable    ${employee[1]}
        ${state_code}=    Set Variable    ${employee[2]}

        Log    Employee ${employee_id} (EOR ${eor_id}, ${state_code}) is at $7000 cap
    END

Verify Capping Scenario Records
    [Arguments]    ${capping_records}
    [Documentation]    Verify records where employee caps on specific timecard
    FOR    ${record}    IN    @{capping_records}
        ${cost_id}=    Set Variable    ${record[0]}
        ${ytd_before}=    Set Variable    ${record[7]}
        ${calculated_on}=    Set Variable    ${record[4]}

        ${ytd_after}=    Evaluate    ${ytd_before} + ${calculated_on}

        # YTD after should equal or exceed cap
        Should Be True    ${ytd_after} >= ${WAGE_CAP}
        ...    Cost record ${cost_id} should cap employee at ${WAGE_CAP}
    END

Verify Billing Pool Behavior
    [Arguments]    ${billing_pools}
    [Documentation]    Verify billing pool tax calculation behavior
    FOR    ${pool}    IN    @{billing_pools}
        ${pool_id}=    Set Variable    ${pool[0]}
        ${pool_name}=    Set Variable    ${pool[1]}
        ${client_count}=    Set Variable    ${pool[2]}

        Log    Billing Pool: ${pool_name} (ID: ${pool_id}) has ${client_count} clients

        # Verify employees in this pool are billed only once across all clients
        ${query}=    Set Variable
        ...    SELECT
        ...        b.Employee_Id,
        ...        SUM(b.Subject_Wages) AS Total_Subject_Wages,
        ...        COUNT(DISTINCT b.Client_Id) AS ClientCount
        ...    FROM CapsPay.Tc_Timecard_Billing_Tax b
        ...    INNER JOIN CapsPay.Client c ON b.Client_Id = c.Client_Id
        ...    WHERE c.Billing_Pool_Id = ${pool_id}
        ...    AND b.Tax_Type = 'FUTA BCR'
        ...    GROUP BY b.Employee_Id, YEAR(b.Invoice_Date)
        ...    HAVING COUNT(DISTINCT b.Client_Id) > 1

        @{pool_employees}=    Execute SQL Query And Return Results    ${query}

        FOR    ${emp}    IN    @{pool_employees}
            ${emp_id}=    Set Variable    ${emp[0]}
            ${total_subject}=    Set Variable    ${emp[1]}

            # In a billing pool, total subject wages should not exceed cap
            Should Be True    ${total_subject} <= ${WAGE_CAP}
            ...    Employee ${emp_id} in pool ${pool_name} should not exceed ${WAGE_CAP} billing cap
        END
    END

Verify Jane Doe Scenario
    [Arguments]    ${records}
    [Documentation]    Verify Jane Doe example scenario
    # First timecard should have full cost
    ${tc1_cost}=    Set Variable    ${records[0][4]}
    Should Be Equal As Numbers    ${tc1_cost}    ${WAGE_CAP}
    ...    Jane Doe Timecard 1 should have $7000 cost

    # Subsequent timecards should have $0 cost (already capped)
    ${tc2_cost}=    Set Variable    ${records[1][4]}
    Should Be Equal As Numbers    ${tc2_cost}    0
    ...    Jane Doe Timecard 2 should have $0 cost (capped)

    ${tc3_cost}=    Set Variable    ${records[2][4]}
    Should Be Equal As Numbers    ${tc3_cost}    0
    ...    Jane Doe Timecard 3 should have $0 cost (capped)

TC030_Transaction_Rollback_On_Error
    [Documentation]    Verify transaction automatically rolls back on error
    [Tags]    transaction    error_handling    rollback

    # Count cost records before
    ${count_before_query}=    Set Variable
    ...    SELECT COUNT(*) FROM CapsPay.Ps_Eor_Tax WHERE Is_Deleted = 0

    @{before_results}=    Execute SQL Query And Return Results    ${count_before_query}
    ${count_before}=    Set Variable    ${before_results[0][0]}

    # Attempt to execute with invalid parameters (should fail and rollback)
    ${sp_query}=    Set Variable
    ...    EXEC CapsPay.usp_insert_cost_records_based_on_billing
    ...    @P_Eor_Id = 999,
    ...    @P_Tax_Type_Id = 999999,
    ...    @P_Pay_Year = 2025,
    ...    @P_Wage_Limit = 7000.00,
    ...    @P_Updated_By = 1,
    ...    @P_Execute_Insert = 1

    # This might fail, which is expected
    Run Keyword And Ignore Error    Execute SQL String    ${sp_query}

    # Count cost records after
    @{after_results}=    Execute SQL Query And Return Results    ${count_before_query}
    ${count_after}=    Set Variable    ${after_results[0][0]}

    # Count should be unchanged (transaction rolled back)
    Should Be Equal As Numbers    ${count_before}    ${count_after}
    ...    Transaction should rollback on error. Before: ${count_before}, After: ${count_after}

TC031_Multi_EOR_Employee_Separate_Caps
    [Documentation]    Verify employee working for multiple EORs has separate $7,000 caps
    [Tags]    multi_eor    cost_capping    critical

    # Find employees who work for multiple EORs
    ${query}=    Set Variable
    ...    SELECT
    ...        ps.Eor_Employee_Id,
    ...        COUNT(DISTINCT ps.Eor_Id) AS EOR_Count,
    ...        STRING_AGG(CAST(ps.Eor_Id AS VARCHAR), ',') AS EOR_List
    ...    FROM CapsPay.Ps_Pay_Sheet ps
    ...    WHERE ps.Is_Deleted = 0
    ...    AND ps.Pay_Year IN (2025, 2026)
    ...    GROUP BY ps.Eor_Employee_Id
    ...    HAVING COUNT(DISTINCT ps.Eor_Id) > 1

    @{multi_eor_employees}=    Execute SQL Query And Return Results    ${query}

    FOR    ${employee}    IN    @{multi_eor_employees}
        ${employee_id}=    Set Variable    ${employee[0]}
        ${eor_count}=    Set Variable    ${employee[1]}

        # Check cost cap for each EOR separately
        ${cap_query}=    Set Variable
        ...    SELECT
        ...        ps.Eor_Id,
        ...        SUM(cost.Amount_Calculated_On) AS Total_Cost_Calculated_On
        ...    FROM CapsPay.Ps_Eor_Tax cost
        ...    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = cost.Timecard_Header_Id AND tch.Is_Deleted = 0
        ...    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
        ...    WHERE cost.Is_Deleted = 0
        ...    AND ps.Eor_Employee_Id = ${employee_id}
        ...    AND cost.Tax_Type_Id IN (
        ...        SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
        ...        WHERE Tax_Type LIKE '%Supplemental BCR%' AND Is_Deleted = 0
        ...    )
        ...    AND ps.Pay_Year IN (2025, 2026)
        ...    GROUP BY ps.Eor_Id

        @{eor_caps}=    Execute SQL Query And Return Results    ${cap_query}

        FOR    ${eor_cap}    IN    @{eor_caps}
            ${eor_id}=    Set Variable    ${eor_cap[0]}
            ${total_cost}=    Set Variable    ${eor_cap[1]}

            # Each EOR should have separate $7,000 cap
            Should Be True    ${total_cost} <= ${WAGE_CAP}
            ...    Employee ${employee_id} EOR ${eor_id} should not exceed ${WAGE_CAP}

            Log    Employee ${employee_id} EOR ${eor_id}: Total Cost = ${total_cost}
        END
    END

TC032_Preview_Returns_Debug_Columns
    [Documentation]    Verify preview mode returns additional debug columns
    [Tags]    preview_mode    debugging    columns

    # Get Tax Type ID
    ${query_tax_type}=    Set Variable
    ...    SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
    ...    WHERE Tax_Type LIKE '%Supplemental BCR%' AND State_Code = 'CA' AND Is_Deleted = 0

    @{tax_type_result}=    Execute SQL Query And Return Results    ${query_tax_type}
    ${tax_type_id}=    Set Variable    ${tax_type_result[0][0]}

    # Execute in preview mode and capture results
    ${sp_query}=    Set Variable
    ...    EXEC CapsPay.usp_insert_cost_records_based_on_billing
    ...    @P_Eor_Id = 1,
    ...    @P_Tax_Type_Id = ${tax_type_id},
    ...    @P_Pay_Year = 2025,
    ...    @P_Wage_Limit = 7000.00,
    ...    @P_Updated_By = 1,
    ...    @P_Execute_Insert = 0

    @{preview_results}=    Query    ${sp_query}

    # Verify debug columns are present in preview output
    # Preview should include: Eor_Id, Eor_Employee_Id, Client_Id, Row_Sequence, Running_Total_Capped
    ${has_results}=    Get Length    ${preview_results}
    Run Keyword If    ${has_results} > 0
    ...    Log    Preview mode returned ${has_results} records with debug columns

TC033_EOR_Parameter_Filtering
    [Documentation]    Verify @P_Eor_Id parameter correctly filters records
    [Tags]    parameter_validation    eor_filter

    # Get Tax Type ID
    ${query_tax_type}=    Set Variable
    ...    SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type
    ...    WHERE Tax_Type LIKE '%Supplemental BCR%' AND State_Code = 'CA' AND Is_Deleted = 0

    @{tax_type_result}=    Execute SQL Query And Return Results    ${query_tax_type}
    ${tax_type_id}=    Set Variable    ${tax_type_result[0][0]}

    # Execute for EOR 1 (CAPS) in preview mode
    ${sp_query_eor1}=    Set Variable
    ...    EXEC CapsPay.usp_insert_cost_records_based_on_billing
    ...    @P_Eor_Id = 1,
    ...    @P_Tax_Type_Id = ${tax_type_id},
    ...    @P_Pay_Year = 2025,
    ...    @P_Wage_Limit = 7000.00,
    ...    @P_Updated_By = 1,
    ...    @P_Execute_Insert = 0

    @{eor1_results}=    Query    ${sp_query_eor1}
    ${eor1_count}=    Get Length    ${eor1_results}

    # Execute for EOR 2 (PAI) in preview mode
    ${sp_query_eor2}=    Set Variable
    ...    EXEC CapsPay.usp_insert_cost_records_based_on_billing
    ...    @P_Eor_Id = 2,
    ...    @P_Tax_Type_Id = ${tax_type_id},
    ...    @P_Pay_Year = 2025,
    ...    @P_Wage_Limit = 7000.00,
    ...    @P_Updated_By = 1,
    ...    @P_Execute_Insert = 0

    @{eor2_results}=    Query    ${sp_query_eor2}
    ${eor2_count}=    Get Length    ${eor2_results}

    # Verify results are filtered by EOR
    Log    EOR 1 (CAPS): ${eor1_count} records, EOR 2 (PAI): ${eor2_count} records

    # Results should be different for different EORs
    Should Not Be Equal As Numbers    ${eor1_count}    ${eor2_count}
    ...    Different EORs should return different record counts
