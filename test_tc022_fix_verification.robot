*** Settings ***
Documentation    Quick verification that TC022 fix works
Library          String

*** Test Cases ***
Test_Catenate_Without_Separator
    [Documentation]    Verify that Catenate without SEPARATOR works correctly
    ${query}=    Catenate
    ...    SELECT TOP 50
    ...    ps.Eor_Employee_Id,
    ...    ig.Eor_Id,
    ...    cost.State
    ...    FROM Table
    ...    WHERE condition = 1

    Log To Console    \nQuery created successfully:
    Log To Console    ${query}

    # Verify query is a string and contains expected content
    Should Contain    ${query}    SELECT TOP 50
    Should Contain    ${query}    ps.Eor_Employee_Id
    Should Contain    ${query}    FROM Table

    Log To Console    ✅ Catenate without SEPARATOR works correctly

Test_Record_Access_Pattern
    [Documentation]    Verify that record index access pattern works

    # Simulate a database result row (tuple/list with 8 elements)
    @{mock_record}=    Create List    123    1    CA    100.00    90.00    3.70    0.037    ${None}

    # Extract variables using the same pattern as TC022
    ${employee_id}=    Set Variable    ${mock_record[0]}
    ${eor_id}=    Set Variable    ${mock_record[1]}
    ${state}=    Set Variable    ${mock_record[2]}
    ${amount_calc}=    Set Variable    ${mock_record[3]}
    ${taxable_amt}=    Set Variable    ${mock_record[4]}
    ${tax_amt}=    Set Variable    ${mock_record[5]}
    ${tax_rate}=    Set Variable    ${mock_record[6]}
    ${void_id}=    Set Variable    ${mock_record[7]}

    # Verify extraction worked
    Should Be Equal As Strings    ${employee_id}    123
    Should Be Equal As Strings    ${eor_id}    1
    Should Be Equal As Strings    ${state}    CA

    Log To Console    \n✅ Record index access pattern works correctly
    Log To Console    Employee: ${employee_id}, EOR: ${eor_id}, State: ${state}

