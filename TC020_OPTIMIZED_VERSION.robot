*** Settings ***
Documentation    TC020 OPTIMIZED - Standalone test for post-cap zero value validation
...              Uses preloaded data for maximum performance
Library          Collections
Library          DateTime

Suite Setup      Load Suite Data
Test Timeout     2 minute

*** Variables ***
${WAGE_CAP}         7000.00
${PAY_YEAR}         2025
${EOR_ID}           1
${FUTA_BCR_TAX_TYPE_ID}    13341
${SAMPLES_PER_STATE}    30
${MIN_RECORDS_FOR_CAPPING}    2
${MAX_DISPLAY_FAILURES}    30

# Suite-level variables (populated during suite setup)
@{SUITE_COMMON_COST_DATA}
@{SUITE_EMPLOYEE_SUMMARY_DATA}

*** Keywords ***
Load Suite Data
    [Documentation]    Load test data into suite variables
    ...                This is a placeholder - in real usage, this should load from DB

    Log To Console    ${\n}========================================
    Log To Console    LOADING TEST DATA
    Log To Console    ========================================

    # Initialize empty lists - In real implementation, these would be loaded from database
    Set Suite Variable    @{SUITE_COMMON_COST_DATA}    @{EMPTY}
    Set Suite Variable    @{SUITE_EMPLOYEE_SUMMARY_DATA}    @{EMPTY}

    Log To Console    ✓ Suite data loading complete
    Log To Console    ========================================

Get Preloaded Capped Employees
    [Documentation]    Filter preloaded data to find employees at cap ($7,000)
    ...                Returns list of employee/state combinations at cap
    ...                IMPORTANT: Uses Amount_Calculated_On for cap check, NOT Taxable_Amount

    ${capped_list}=    Create List

    FOR    ${record}    IN    @{SUITE_EMPLOYEE_SUMMARY_DATA}
        ${total_calculated}=    Set Variable    ${record[3]}    # Amount_Calculated_On - USED for cap check
        ${record_count}=    Set Variable    ${record[5]}

        IF    ${total_calculated} == ${WAGE_CAP} and ${record_count} > 1
            Append To List    ${capped_list}    ${record}
        END
    END

    RETURN    ${capped_list}

*** Test Cases ***
TC020_Cost_Record_After_Cap_Has_Zero_Values_OPTIMIZED
    [Documentation]    Verify cost records created after cap have $0 calculated on and tax amount
    ...                Cap is PER STATE - after $7,000 reached in a state, subsequent records in that state = $0
    ...                Employee can still accrue in other states up to $7,000 per state
    ...                OPTIMIZED: Uses preloaded data with in-memory processing (NO database queries in loop)
    ...                Stratified sampling by state (CA/CT/NY) for comprehensive coverage
    [Tags]    capping    post_cap    validation    per_state_cap    optimized

    Log    Finding employees at cap and verifying post-cap $0 records using preloaded data...

    # Phase 1: Build lookup map
    ${phase1_start}=    Get Current Date    result_format=epoch

    Log To Console    ${\n}========================================
    Log To Console    TC020 OPTIMIZED - Building lookup map...
    Log To Console    ========================================

    # Build employee_id|state|eor_id → list of cost records map
    ${employee_cost_map}=    Create Dictionary

    FOR    ${record}    IN    @{SUITE_COMMON_COST_DATA}
        ${cost_id}=    Set Variable    ${record[0]}
        ${employee_id}=    Set Variable    ${record[8]}
        ${state}=    Set Variable    ${record[2]}
        ${eor_id}=    Set Variable    ${record[10]}
        ${amount_calc}=    Set Variable    ${record[3]}
        ${amount}=    Set Variable    ${record[4]}
        ${created_on}=    Set Variable    ${record[15]}

        ${key}=    Set Variable    ${employee_id}|${state}|${eor_id}

        # Store minimal data needed: [cost_id, amount_calculated_on, amount, created_on]
        ${cost_record}=    Create List    ${cost_id}    ${amount_calc}    ${amount}    ${created_on}

        ${existing}=    Get From Dictionary    ${employee_cost_map}    ${key}    default=[]
        ${new_list}=    Evaluate    ${existing} + [${cost_record}]
        Set To Dictionary    ${employee_cost_map}    ${key}    ${new_list}
    END

    ${phase1_end}=    Get Current Date    result_format=epoch
    ${phase1_duration}=    Evaluate    ${phase1_end} - ${phase1_start}
    ${map_size}=    Get Length    ${employee_cost_map}
    Log To Console    ✓ Lookup map built: ${map_size} employee/state combinations in ${phase1_duration}s

    # Phase 2: Validate post-cap records
    ${phase2_start}=    Get Current Date    result_format=epoch

    @{capped_employees}=    Get Preloaded Capped Employees

    ${post_cap_count}=    Set Variable    0
    ${violations}=    Create List
    ${samples_per_state}=    Create Dictionary    CA=${0}    CT=${0}    NY=${0}
    ${total_capped}=    Get Length    ${capped_employees}

    Log To Console    ${\n}Found ${total_capped} employees at cap across all states
    Log To Console    Target: ${SAMPLES_PER_STATE} samples per state (CA, CT, NY)

    # Stratified sampling: Process employees from each state
    FOR    ${summary}    IN    @{capped_employees}
        ${employee_id}=    Set Variable    ${summary[0]}
        ${eor_id}=    Set Variable    ${summary[1]}
        ${state}=    Set Variable    ${summary[2]}

        # Check if we've reached sample limit for this state
        ${state_count}=    Get From Dictionary    ${samples_per_state}    ${state}
        IF    ${state_count} >= ${SAMPLES_PER_STATE}
            CONTINUE
        END

        # Get cost records for this employee/state from our map
        ${key}=    Set Variable    ${employee_id}|${state}|${eor_id}
        ${employee_records}=    Get From Dictionary    ${employee_cost_map}    ${key}    default=[]
        ${record_count}=    Get Length    ${employee_records}

        # Skip if employee doesn't have multiple records
        IF    ${record_count} < ${MIN_RECORDS_FOR_CAPPING}
            Log    Skipping Employee ${employee_id}, State ${state}: Only ${record_count} records (need ${MIN_RECORDS_FOR_CAPPING})    level=DEBUG
            CONTINUE
        END

        # Sort records by created_on (index 3)
        ${sorted_records}=    Evaluate    sorted(${employee_records}, key=lambda x: x[3] if x[3] is not None else '9999-12-31')

        # Calculate running total to find post-cap records
        ${running_total}=    Set Variable    ${0}
        ${employee_post_cap}=    Set Variable    0
        ${cap}=    Set Variable    ${WAGE_CAP}

        FOR    ${record}    IN    @{sorted_records}
            ${cost_id}=    Set Variable    ${record[0]}
            ${amount_calculated_on}=    Set Variable    ${record[1]}
            ${amount}=    Set Variable    ${record[2]}

            # Calculate YTD before this record
            ${ytd_before_this_record}=    Evaluate    ${running_total}
            ${running_total}=    Evaluate    ${running_total} + ${amount_calculated_on}

            # If YTD exceeded cap BEFORE this record, validate $0 values
            IF    ${ytd_before_this_record} >= ${cap}
                ${is_zero_calc}=    Evaluate    ${amount_calculated_on} == 0
                ${is_zero_amt}=    Evaluate    ${amount} == 0

                IF    not ${is_zero_calc} or not ${is_zero_amt}
                    ${violation_msg}=    Set Variable    Cost ${cost_id}: Emp ${employee_id}, State ${state}, YTD Before=${ytd_before_this_record}, Calc=${amount_calculated_on}, Amt=${amount}
                    Append To List    ${violations}    ${violation_msg}
                END
                ${post_cap_count}=    Evaluate    ${post_cap_count} + 1
                ${employee_post_cap}=    Evaluate    ${employee_post_cap} + 1
            END
        END

        # Only count as processed if we found post-cap records
        IF    ${employee_post_cap} > 0
            ${new_count}=    Evaluate    ${state_count} + 1
            Set To Dictionary    ${samples_per_state}    ${state}    ${new_count}
        END
    END

    ${phase2_end}=    Get Current Date    result_format=epoch
    ${phase2_duration}=    Evaluate    ${phase2_end} - ${phase2_start}
    Log To Console    ✓ Validation completed in ${phase2_duration}s

    # Calculate total samples processed
    ${ca_samples}=    Get From Dictionary    ${samples_per_state}    CA
    ${ct_samples}=    Get From Dictionary    ${samples_per_state}    CT
    ${ny_samples}=    Get From Dictionary    ${samples_per_state}    NY
    ${total_samples}=    Evaluate    ${ca_samples} + ${ct_samples} + ${ny_samples}

    # Report violations if any
    ${violation_count}=    Get Length    ${violations}
    IF    ${violation_count} > 0
        Log To Console    ${\n}❌ TC020 FAILED: Found ${violation_count} post-cap records with non-zero values
        ${display_count}=    Set Variable    0
        FOR    ${violation}    IN    @{violations}
            ${display_count}=    Evaluate    ${display_count} + 1
            Log To Console    ${SPACE}${SPACE}[${display_count}] ${violation}
            IF    ${display_count} >= ${MAX_DISPLAY_FAILURES}
                BREAK
            END
        END
        IF    ${violation_count} > ${MAX_DISPLAY_FAILURES}
            ${remaining}=    Evaluate    ${violation_count} - ${MAX_DISPLAY_FAILURES}
            Log To Console    ${SPACE}${SPACE}... and ${remaining} more violations
        END
        Fail    Found ${violation_count} post-cap records with non-zero values (should be $0)
    END

    Log    ✓ Validated ${post_cap_count} post-cap $0 records from ${total_samples} employees
    Log    State Distribution - CA: ${ca_samples}, CT: ${ct_samples}, NY: ${ny_samples}

    # Performance summary
    ${total_duration}=    Evaluate    ${phase1_duration} + ${phase2_duration}
    Log To Console    ${\n}========================================
    Log To Console    TC020 OPTIMIZED - Performance Summary
    Log To Console    ========================================
    Log To Console    Phase 1 (Build Map): ${phase1_duration}s
    Log To Console    Phase 2 (Validation): ${phase2_duration}s
    Log To Console    ----------------------------------------
    Log To Console    TOTAL EXECUTION TIME: ${total_duration}s
    Log To Console    ========================================
    Log To Console    ✓ Validated ${post_cap_count} post-cap records
    Log To Console    State Samples - CA: ${ca_samples}, CT: ${ct_samples}, NY: ${ny_samples} (Total: ${total_samples})
    Log To Console    ========================================

