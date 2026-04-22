CREATE PROCEDURE CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id TINYINT,
    @P_Tax_Type_Id INT,
    @P_Pay_Year INT,
    @P_Wage_Limit DECIMAL(18, 2),
    @P_Updated_By INT,
    @P_Execute_Insert BIT = 0,  -- 0 = Preview mode (SELECT only), 1 = Execute mode (INSERT)
    @P_State_Codes VARCHAR(100) = 'CA,CT,NY'  -- Comma-separated list of state codes to process
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Constants
    DECLARE @PERCENTAGE_DIVISOR DECIMAL(5, 2) = 100.00;
    DECLARE @DEFAULT_GEOCODE_SUFFIX VARCHAR(10) = '-000-0000';
    DECLARE @StartTime DATETIME = GETDATE();

    -- Declare variables for return values
    DECLARE @RowsInserted INT = 0;
    DECLARE @RowsPreview INT = 0;
    DECLARE @RowsDeleted INT = 0;
    DECLARE @ErrorMessage NVARCHAR(4000);
    DECLARE @ErrorSeverity INT;
    DECLARE @ErrorState INT;

    -- =============================================
    -- STEP 0: INPUT PARAMETER VALIDATION
    -- =============================================
    IF @P_Eor_Id IS NULL
        BEGIN
            RAISERROR('Parameter @P_Eor_Id cannot be NULL', 16, 1);
            RETURN -1;
        END

    IF @P_Tax_Type_Id IS NULL
        BEGIN
            RAISERROR('Parameter @P_Tax_Type_Id cannot be NULL', 16, 1);
            RETURN -1;
        END

    IF @P_Pay_Year IS NULL
        BEGIN
            RAISERROR('Parameter @P_Pay_Year cannot be NULL', 16, 1);
            RETURN -1;
        END

    IF @P_Wage_Limit IS NULL
        BEGIN
            RAISERROR('Parameter @P_Wage_Limit cannot be NULL', 16, 1);
            RETURN -1;
        END

    IF @P_Updated_By IS NULL
        BEGIN
            RAISERROR('Parameter @P_Updated_By cannot be NULL', 16, 1);
            RETURN -1;
        END

    IF @P_Wage_Limit < 0
        BEGIN
            RAISERROR('Wage limit cannot be negative', 16, 1);
            RETURN -1;
        END

    IF @P_Pay_Year < 2000 OR @P_Pay_Year > 2100
        BEGIN
            RAISERROR('Invalid pay year. Must be between 2000 and 2100', 16, 1);
            RETURN -1;
        END

    IF @P_Execute_Insert NOT IN (0, 1)
        BEGIN
            RAISERROR('Invalid execution mode. Must be 0 (Preview) or 1 (Execute)', 16, 1);
            RETURN -1;
        END

    IF @P_State_Codes IS NULL OR LTRIM(RTRIM(@P_State_Codes)) = ''
        BEGIN
            RAISERROR('Parameter @P_State_Codes cannot be NULL or empty', 16, 1);
            RETURN -1;
        END

    BEGIN TRY
        -- Only begin transaction if executing insert
        IF @P_Execute_Insert = 1
            BEGIN TRANSACTION;

        -- =============================================
        -- STEP 1: Soft delete existing cost records
        -- =============================================
        IF @P_Execute_Insert = 1
            BEGIN
                PRINT '========================================';
                PRINT 'STEP 1: Soft deleting existing cost records';
                PRINT '========================================';

                DROP TABLE IF EXISTS #taxids;

                SELECT pet.ps_eor_tax_id
                INTO #taxids
                FROM CapsPay.Ps_Pay_Sheet ps
                         INNER JOIN CapsPay.Pr_Invoice_Group ig
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                        AND ig.Eor_Id = @P_Eor_Id
                                        AND ig.Is_Deleted = 0
                         INNER JOIN CapsPay.Tc_Timecard_Header tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                        AND tch.Is_Deleted = 0
                         INNER JOIN CapsPay.Ps_Eor_Tax pet
                                    ON pet.Timecard_Header_Id = tch.Timecard_Header_Id
                                        AND pet.Tax_Type_Id = @P_Tax_Type_Id
                                        AND pet.Is_Deleted = 0
                WHERE ps.Is_Deleted = 0
                  AND ig.Eor_Id = @P_Eor_Id
                  AND YEAR(ig.Pay_Date) = @P_Pay_Year;

                CREATE CLUSTERED INDEX IX_taxids_ps_eor_tax_id ON #taxids (ps_eor_tax_id);

                UPDATE pet
                SET pet.Is_Deleted = 1,
                    pet.Updated_On = GETDATE(),
                    pet.Updated_By = @P_Updated_By,
                    pet.Update_Count = pet.Update_Count + 1
                FROM #taxids tid
                         INNER JOIN CapsPay.Ps_Eor_Tax pet ON pet.ps_eor_tax_id = tid.ps_eor_tax_id;

                SET @RowsDeleted = @@ROWCOUNT;

                PRINT 'Soft deleted ' + CAST(@RowsDeleted AS VARCHAR(10)) + ' existing cost records.';
                PRINT '';
            END

        -- =============================================
        -- STEP 2: Build timecard header keys
        -- =============================================
        -- FIX #2: Join employee address table to get resident state for PAI fallback
        DROP TABLE IF EXISTS #tch_keys;

        SELECT ig.Eor_Id,
               tch.Timecard_Header_Id,
               ps.Pay_Year_Month,
               ps.Eor_Employee_Id,
               ig.Client_Id,ig.pay_date,
               tch.Timecard_Header_Adjusted_From_Id AS Timecard_Header_Void_Id,
               ea.State AS Employee_Resident_State
        INTO #tch_keys
        FROM CapsPay.Ps_Pay_Sheet ps
                 INNER JOIN CapsPay.Pr_Invoice_Group ig
                            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                AND ig.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Timecard_Header tch
                            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                AND tch.Is_Deleted = 0
                 LEFT JOIN CapsPay.Eo_Eor_Employee_Address ea
                           ON ea.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
                               AND ea.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor_Id
          AND YEAR(ig.Pay_Date) = @P_Pay_Year;

        CREATE CLUSTERED INDEX IX_tch_keys_Timecard_Header_Id ON #tch_keys (Timecard_Header_Id);
        CREATE NONCLUSTERED INDEX IX_tch_keys_Employee_Tax ON #tch_keys (Eor_Id, Eor_Employee_Id);

        -- =============================================
        -- STEP 3: Build base data from billing tax records
        -- =============================================
        DROP TABLE IF EXISTS #BaseData;
        CREATE TABLE #BaseData
        (
            Eor_Id TINYINT,
            Timecard_Header_Id BIGINT,
            Tax_Type_Id INT,
            Is_Employer BIT,
            Country VARCHAR(50),
            tax_state VARCHAR(50),
            Bill_Amount DECIMAL(18, 2),
            Amount_Billed_On DECIMAL(18, 2),
            Taxable_Amount DECIMAL(18, 2),
            Tax_Rate DECIMAL(18, 6),
            Tax_Type VARCHAR(100),
            Pay_Year_Month INT,
            Bill_Record_Created_On DATETIME,
            Eor_Employee_Id INT,
            Client_Id INT,
            Timecard_Header_Void_Id BIGINT,
            Geocode VARCHAR(50),
            Row_Sequence BIGINT
        );

        -- Extract state from tax description (last 2 characters) and join with pr_tax_states
        -- Filter only specified states (e.g., CA, CT, NY)
        INSERT INTO #BaseData (Eor_Id, Timecard_Header_Id, Tax_Type_Id, Is_Employer, Country, tax_state, Bill_Amount, Amount_Billed_On, Taxable_Amount, Tax_Rate, Tax_Type, Pay_Year_Month, Bill_Record_Created_On, Eor_Employee_Id, Client_Id, Timecard_Header_Void_Id, Geocode, Row_Sequence)
        SELECT tch.Eor_Id,
               tch.Timecard_Header_Id,
               tax.Tax_Type_Id,
               pt.Is_Employer,
               pt.Country,
               tax_states.State_Code AS tax_state,  -- Single state column from pr_tax_states
               ISNULL(tax.Amount, 0.00) AS Bill_Amount,
               ISNULL(tax.Amount_Billed_On, 0.00) AS Amount_Billed_On,
               ISNULL(tax.Taxable_Amount, 0.00) AS Taxable_Amount,
               ISNULL(tax.Tax_Rate, 0.00) AS Tax_Rate,
               pt.Tax_Type,
               tch.Pay_Year_Month,
               tax.Created_On AS Bill_Record_Created_On,
               tch.Eor_Employee_Id,
               tch.Client_Id,
               tch.Timecard_Header_Void_Id,
               CONCAT(ISNULL(tax_states.State_Num, '00'), @DEFAULT_GEOCODE_SUFFIX) AS Geocode,
               -- Order by EOR → Employee → State → Invoice Date → Billing Tax ID
               -- Partition by state for per-state wage caps ($7K per state)
               ROW_NUMBER() OVER (
                   PARTITION BY tch.Eor_Id, tch.Eor_Employee_Id, tax.Tax_Type_Id, tax_states.State_Code
                   ORDER BY tch.pay_date, tax.Timecard_Billing_Tax_Id
                   ) AS Row_Sequence
        FROM #tch_keys tch
                 INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tax
                            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                AND tax.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Tax_Type pt
                            ON tax.Tax_Type_Id = pt.Tax_Type_Id
                                AND pt.Is_Deleted = 0
                 -- Extract state_num from last 2 characters of tax description
                 INNER JOIN CapsPay.Pr_Tax_States tax_states
                           ON tax_states.State_Num = RIGHT(tax.Description, 2)
                              AND tax_states.State_Code IN (SELECT TRIM(value) FROM STRING_SPLIT(@P_State_Codes, ','))
        WHERE tax.Tax_Type_Id = @P_Tax_Type_Id;

        CREATE NONCLUSTERED INDEX IX_BaseData_Sequence
            ON #BaseData (Eor_Id, Eor_Employee_Id, Tax_Type_Id, Row_Sequence);

        -- =============================================
        -- STEP 4: Calculate cost amounts with wage cap (WINDOW FUNCTION APPROACH)
        -- =============================================
        -- This replaces the recursive CTE with a simpler, faster window function approach
        -- Much easier to debug and understand!
        PRINT '========================================';
        PRINT 'STEP 4: Calculating cost amounts with wage cap (WINDOW FUNCTION)';
        PRINT '========================================';

        DROP TABLE IF EXISTS #RunningTotals;

        -- Calculate running totals using window functions
        -- Partition by state to maintain per-state $7K wage caps
        SELECT
            Eor_Id,
            Timecard_Header_Id,
            Tax_Type_Id,
            Is_Employer,
            Country,
            tax_state,
            Bill_Amount,
            Amount_Billed_On,
            Taxable_Amount,
            Tax_Rate,
            Tax_Type,
            Pay_Year_Month,
            Bill_Record_Created_On,
            Eor_Employee_Id,
            Client_Id,
            Timecard_Header_Void_Id,
            Geocode,
            Row_Sequence,
            -- Calculate running total BEFORE current record (excludes current row)
            -- Partition by state for per-state wage caps
            ISNULL(
                    SUM(Amount_Billed_On) OVER (
                        PARTITION BY Eor_Id, Eor_Employee_Id, Tax_Type_Id, tax_state
                        ORDER BY Row_Sequence
                        ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
                        ),
                    0
            ) AS Running_Total_Before_Current,
            -- Calculate cumulative total INCLUDING current record
            -- This continues to accumulate even above the wage cap to handle reversals properly
            SUM(Amount_Billed_On) OVER (
                PARTITION BY Eor_Id, Eor_Employee_Id, Tax_Type_Id, tax_state
                ORDER BY Row_Sequence
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                ) AS Cumulative_Amount_Billed_On
        INTO #RunningTotals
        FROM #BaseData;

        drop table if exists #FinalResults;
        -- Now calculate the capped amounts based on running totals
        -- CPY-4767: Handle reversals properly - always process negative amounts
        SELECT
            Timecard_Header_Id,
            Tax_Type_Id,
            NULL AS State_W4_Effective_Date,
            CASE WHEN Is_Employer = 1 THEN 0 ELSE 1 END AS Is_Employee_Tax,
            0 as Is_Supplemental_Pay,
            0 AS Is_Pending,
            Country,
            tax_state AS State,  -- Use tax_state from pr_tax_states (extracted from description)
            -- Calculate Cost_Amount_Calculated_On (amount to apply tax rate to)
            CASE
                -- Always process reversals (negative amounts) in full
                WHEN Amount_Billed_On < 0 THEN Amount_Billed_On
                -- For positive amounts, check if running total before current is already at or over cap
                WHEN Running_Total_Before_Current >= @P_Wage_Limit THEN 0
                -- If this positive amount would push us over the cap, only use the portion up to the cap
                WHEN Running_Total_Before_Current + Amount_Billed_On > @P_Wage_Limit
                    THEN @P_Wage_Limit - Running_Total_Before_Current
                -- Otherwise use full positive amount
                ELSE Amount_Billed_On
                END AS Cost_Amount_Calculated_On,
            -- Calculate the actual Cost_Amount (tax to charge)
            ROUND(CASE
                      -- Always process reversals (negative amounts) in full
                      WHEN Bill_Amount < 0 THEN Bill_Amount
                      -- For positive amounts, check if running total before current is already at or over cap
                      WHEN Running_Total_Before_Current >= @P_Wage_Limit THEN 0
                      -- If this positive amount would push us over the cap, calculate tax on partial amount
                      WHEN Running_Total_Before_Current + Amount_Billed_On > @P_Wage_Limit
                          THEN (@P_Wage_Limit - Running_Total_Before_Current) * (Tax_Rate / @PERCENTAGE_DIVISOR)
                      -- Otherwise use the full bill amount
                      ELSE Bill_Amount
                      END, 2) AS Amount,
            Taxable_Amount,
            Tax_Rate,
            Geocode,
            Pay_Year_Month,
            NULL AS Orig_Pay_Year_Month,
            Tax_Type,
            0 AS Is_Deleted,
            0 AS Update_Count,
            GETDATE() AS Created_On,
            GETDATE() AS Updated_On,
            @P_Updated_By AS Updated_By,
            Timecard_Header_Void_Id,
            0 AS Is_Courtesy_Tax,
            0 AS Is_Tax_Relief,
            -- Debug columns
            Eor_Id,
            Eor_Employee_Id,
            Client_Id,
            Bill_Record_Created_On,
            Row_Sequence,
            -- Running total capped at wage limit (for positive amounts only)
            CASE
                WHEN Cumulative_Amount_Billed_On > @P_Wage_Limit THEN @P_Wage_Limit
                ELSE Cumulative_Amount_Billed_On
                END AS Running_Total_Capped,
            Cumulative_Amount_Billed_On,
            Running_Total_Before_Current,
            Amount_Billed_On AS Current_Amount_Billed_On
        INTO #FinalResults
        FROM #RunningTotals
        ORDER BY Row_Sequence;

        SET @RowsPreview = @@ROWCOUNT;

        PRINT 'Calculated ' + CAST(@RowsPreview AS VARCHAR(10)) + ' cost records.';
        PRINT '';

        -- =============================================
        -- STEP 5: Execute based on mode - Preview or Insert
        -- =============================================
        IF @P_Execute_Insert = 0
            BEGIN
                -- PREVIEW MODE: Return data without inserting
                PRINT '========================================';
                PRINT 'PREVIEW MODE - No data will be inserted';
                PRINT '========================================';

                SELECT
                    Timecard_Header_Id,
                    Tax_Type_Id,
                    State_W4_Effective_Date,
                    Is_Employee_Tax,
                    Is_Supplemental_Pay,
                    Is_Pending,
                    Country,
                    State,
                    Amount,
                    Cost_Amount_Calculated_On AS Amount_Calculated_On,
                    Taxable_Amount,
                    Tax_Rate,
                    Geocode,
                    Pay_Year_Month,
                    Orig_Pay_Year_Month,
                    Tax_Type,
                    Is_Deleted,
                    Update_Count,
                    Created_On,
                    Updated_On,
                    Updated_By,
                    Timecard_Header_Void_Id,
                    Is_Courtesy_Tax,
                    Is_Tax_Relief,
                    -- Debug columns
                    Eor_Id,
                    Eor_Employee_Id,
                    Client_Id,
                    Bill_Record_Created_On,
                    Row_Sequence,
                    Running_Total_Capped,
                    Cumulative_Amount_Billed_On,
                    Running_Total_Before_Current,
                    Current_Amount_Billed_On
                FROM #FinalResults
                ORDER BY Eor_Id, Eor_Employee_Id, State, Tax_Type_Id, Row_Sequence;

                PRINT '';
                PRINT 'Preview complete: ' + CAST(@RowsPreview AS VARCHAR(10)) + ' cost records would be inserted.';
                PRINT 'To execute the insert, set @P_Execute_Insert = 1';

                RETURN 0;
            END
        ELSE
            BEGIN
                -- EXECUTE MODE: Insert cost records
                PRINT '========================================';
                PRINT 'STEP 5: Inserting cost records into Ps_Eor_Tax';
                PRINT '========================================';

                INSERT INTO CapsPay.Ps_Eor_Tax
                (
                    Timecard_Header_Id,
                    Tax_Type_Id,
                    State_W4_Effective_Date,
                    Is_Employee_Tax,
                    Is_Supplemental_Pay,
                    Is_Pending,
                    Country,
                    State,
                    Amount,
                    Amount_Calculated_On,
                    Taxable_Amount,
                    Tax_Rate,
                    Geocode,
                    Pay_Year_Month,
                    Orig_Pay_Year_Month,
                    Tax_Type,
                    Is_Deleted,
                    Update_Count,
                    Created_On,
                    Updated_On,
                    Updated_By,
                    Timecard_Header_Void_Id,
                    Is_Courtesy_Tax,
                    Is_Tax_Relief
                )
                SELECT
                    Timecard_Header_Id,
                    Tax_Type_Id,
                    State_W4_Effective_Date,
                    Is_Employee_Tax,
                    Is_Supplemental_Pay,
                    Is_Pending,
                    Country,
                    State,
                    Amount,
                    Cost_Amount_Calculated_On,
                    Taxable_Amount,
                    Tax_Rate,
                    Geocode,
                    Pay_Year_Month,
                    Orig_Pay_Year_Month,
                    Tax_Type,
                    Is_Deleted,
                    Update_Count,
                    Created_On,
                    Updated_On,
                    Updated_By,
                    Timecard_Header_Void_Id,
                    Is_Courtesy_Tax,
                    Is_Tax_Relief
                FROM #FinalResults
                ORDER BY Row_Sequence;

                SET @RowsInserted = @@ROWCOUNT;

                COMMIT TRANSACTION;

                PRINT '';
                PRINT '========================================';
                PRINT 'EXECUTION SUMMARY:';
                PRINT '========================================';
                PRINT 'Execution Time: ' + CAST(DATEDIFF(SECOND, @StartTime, GETDATE()) AS VARCHAR(10)) + ' seconds';
                PRINT 'Soft deleted: ' + CAST(@RowsDeleted AS VARCHAR(10)) + ' existing cost records';
                PRINT 'Inserted: ' + CAST(@RowsInserted AS VARCHAR(10)) + ' new cost records';
                PRINT '========================================';

                RETURN 0;
            END

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Cleanup temp tables
        DROP TABLE IF EXISTS #taxids;
        DROP TABLE IF EXISTS #tch_keys;
        DROP TABLE IF EXISTS #BaseData;
        DROP TABLE IF EXISTS #RunningTotals;
        DROP TABLE IF EXISTS #FinalResults;

        SELECT @ErrorMessage = ERROR_MESSAGE(),
               @ErrorSeverity = ERROR_SEVERITY(),
               @ErrorState = ERROR_STATE();

        PRINT '========================================';
        PRINT 'ERROR in usp_insert_cost_records_based_on_billing:';
        PRINT '========================================';
        PRINT 'Error Message: ' + @ErrorMessage;
        PRINT 'Error Severity: ' + CAST(@ErrorSeverity AS VARCHAR(10));
        PRINT 'Error State: ' + CAST(@ErrorState AS VARCHAR(10));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(10));
        PRINT '========================================';

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        RETURN -1;

    END CATCH;

END;

