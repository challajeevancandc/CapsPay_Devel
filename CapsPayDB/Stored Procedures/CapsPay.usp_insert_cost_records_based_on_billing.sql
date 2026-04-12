CREATE PROCEDURE CapsPay.usp_insert_cost_records_based_on_billing
    @P_Eor_Id TINYINT,
    @P_Tax_Type_Id INT,
    @P_Pay_Year INT,
    @P_Wage_Limit DECIMAL(18, 2),
    @P_Updated_By INT,
    @P_Execute_Insert BIT = 0  -- 0 = Preview mode (SELECT only), 1 = Execute mode (INSERT)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Constants
    DECLARE @PERCENTAGE_DIVISOR DECIMAL(5, 2) = 100.00;
    DECLARE @DEFAULT_GEOCODE_SUFFIX VARCHAR(10) = '-000-0000';  -- Standard geocode format for state-level codes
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
    -- Validate required parameters are not NULL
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

    -- Validate parameter values are in valid ranges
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

    BEGIN TRY
        -- Only begin transaction if executing insert
        IF @P_Execute_Insert = 1
            BEGIN TRANSACTION;

        -- =============================================
        -- STEP 1: Soft delete existing cost records for this tax type (Execute mode only)
        -- =============================================
        -- Business Rule: This ensures clean insert data into cost table for this tax type
        -- We soft delete existing cost records that match the criteria before recalculating
        IF @P_Execute_Insert = 1
            BEGIN
                PRINT '========================================';
                PRINT 'STEP 1: Soft deleting existing cost records';
                PRINT '========================================';

                DROP TABLE IF EXISTS #taxids;

                -- Optimized join order: Start with filtered pay sheets to reduce dataset early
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
                  AND YEAR(ig.Pay_Date) = @P_Pay_Year;

                -- Create index for better performance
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
        -- Get all timecards that have been sent to accounting for the specified EOR and pay year
        DROP TABLE IF EXISTS #tch_keys;

        SELECT ig.Eor_Id,
               tch.Timecard_Header_Id,
               ps.Pay_Year_Month,
               ps.Eor_Employee_Id,
               ig.Client_Id,
               tch.Timecard_Header_Adjusted_From_Id AS Timecard_Header_Void_Id
        INTO #tch_keys
        FROM CapsPay.Ps_Pay_Sheet ps
                 INNER JOIN CapsPay.Pr_Invoice_Group ig
                            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                AND ig.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Timecard_Header tch
                            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                AND tch.Is_Deleted = 0
        WHERE ps.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor_Id
          --AND ig.Is_Sent_To_Accounting = 1
          AND YEAR(ig.Pay_Date) = @P_Pay_Year;

        -- Create indexes for better join performance
        CREATE CLUSTERED INDEX IX_tch_keys_Timecard_Header_Id ON #tch_keys (Timecard_Header_Id);
        CREATE NONCLUSTERED INDEX IX_tch_keys_Employee_Tax ON #tch_keys (Eor_Id, Eor_Employee_Id);

        -- =============================================
        -- STEP 3: Build base data from billing tax records
        -- =============================================
        -- Collect billing tax records with chronological ordering for wage cap calculation
        DROP TABLE IF EXISTS #BaseData;
        CREATE TABLE #BaseData
        (
            Eor_Id TINYINT,
            Timecard_Header_Id BIGINT,
            Tax_Type_Id INT,
            Is_Employer BIT,
            Country VARCHAR(50),
            Work_State VARCHAR(50),
            resident_state VARCHAR(50),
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

        -- Populate base data with chronological ordering per specification
        -- Business Rule: Records are processed in order by eor_id, eor_employee_id, STATE, timecard_header_id, bill_record_created_on
        -- This ordering is critical for accurate wage cap calculation across multiple timecards
        -- FIX #1: Added STATE dimension to PARTITION BY for per-state wage caps
        INSERT INTO #BaseData (Eor_Id, Timecard_Header_Id, Tax_Type_Id, Is_Employer, Country, Work_State, resident_state, Bill_Amount, Amount_Billed_On, Taxable_Amount, Tax_Rate, Tax_Type, Pay_Year_Month, Bill_Record_Created_On, Eor_Employee_Id, Client_Id, Timecard_Header_Void_Id, Geocode, Row_Sequence)
        SELECT tch.Eor_Id,
               tch.Timecard_Header_Id,
               tax.Tax_Type_Id,
               pt.Is_Employer,
               pt.Country,
               tax.Work_State,
               tax.state,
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
               -- FIX #1: Added STATE dimension to PARTITION BY for per-state wage caps ($7K per state)
               ROW_NUMBER() OVER (
                   PARTITION BY tch.Eor_Id, tch.Eor_Employee_Id, tax.Tax_Type_Id,
                   iif(tch.eor_id=1, tax.Work_State, tax.state)
                   ORDER BY tch.Eor_Id, tch.Eor_Employee_Id,
                       iif(tch.eor_id=1, tax.Work_State, tax.state),
                       tax.Created_On, tch.Timecard_Header_Id
                   ) AS Row_Sequence
        FROM #tch_keys tch
                 INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tax
                            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                AND tax.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Tax_Type pt
                            ON tax.Tax_Type_Id = pt.Tax_Type_Id
                                AND pt.Is_Deleted = 0
                 LEFT JOIN CapsPay.Pr_Tax_States tax_states
                           ON tax_states.State_Code = iif(tch.eor_id=1,tax.Work_State,tax.state)
        WHERE tax.Tax_Type_Id = @P_Tax_Type_Id;


        -- Create index for performance
        CREATE NONCLUSTERED INDEX IX_BaseData_Sequence
            ON #BaseData (Eor_Id, Eor_Employee_Id, Tax_Type_Id, Row_Sequence);

        -- =============================================
        -- STEP 4: Calculate cost amounts with wage cap (SINGLE CALCULATION)
        -- =============================================
        -- Business Rule: Apply wage cap cumulatively across timecards in chronological order PER STATE
        -- The recursive CTE maintains a running total and applies the wage cap limit PER STATE
        -- Once the cumulative amount reaches the wage cap IN A SPECIFIC STATE, no additional cost is calculated FOR THAT STATE
        PRINT '========================================';
        PRINT 'STEP 4: Calculating cost amounts with wage cap (per state)';
        PRINT '========================================';

        DROP TABLE IF EXISTS #FinalResults;

        ;WITH RecursiveCapped AS (
            -- Anchor: First record for each employee/tax/STATE combination
            -- Initialize running totals and calculate initial cost amount
            SELECT *,
                   CAST(
                           CASE
                               WHEN Amount_Billed_On > 0 THEN
                                   CASE
                                       WHEN Amount_Billed_On > @P_Wage_Limit THEN @P_Wage_Limit
                                       ELSE Amount_Billed_On
                                       END
                               ELSE 0
                               END AS DECIMAL(18, 2)
                   ) AS Cost_Amount_Calculated_On,
                   CAST(
                           CASE
                               WHEN Amount_Billed_On > 0 THEN
                                   CASE
                                       WHEN Amount_Billed_On > @P_Wage_Limit THEN @P_Wage_Limit
                                       ELSE Amount_Billed_On
                                       END
                               ELSE 0
                               END AS DECIMAL(18, 2)
                   ) AS Running_Total_Capped,
                   CAST(Amount_Billed_On AS DECIMAL(18, 2)) AS Cumulative_Amount_Billed_On,
                   CAST(
                           CASE
                               -- If first record already exceeds wage limit, apply tax on wage limit only
                               WHEN Amount_Billed_On > 0 AND Amount_Billed_On < @P_Wage_Limit THEN
                                   Bill_Amount
                               WHEN Amount_Billed_On >= @P_Wage_Limit THEN
                                   @P_Wage_Limit * (Tax_Rate / @PERCENTAGE_DIVISOR)
                               ELSE 0
                               END AS DECIMAL(18, 2)
                   ) AS Cost_Amount
            FROM #BaseData
            WHERE Row_Sequence = 1

            UNION ALL

            -- Recursive: Process subsequent records in chronological order PER STATE
            -- Apply wage cap based on running total from previous records IN THE SAME STATE
            SELECT b.*,
                   CAST(
                           CASE
                               -- If wage cap already reached IN THIS STATE, no additional amount to calculate on
                               WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN 0
                               WHEN b.Amount_Billed_On > 0 THEN
                                   CASE
                                       -- If adding this amount exceeds cap IN THIS STATE, only use the remaining amount to cap
                                       WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                           @P_Wage_Limit - r.Running_Total_Capped
                                       ELSE b.Amount_Billed_On
                                       END
                               ELSE 0
                               END AS DECIMAL(18, 2)
                   ) AS Cost_Amount_Calculated_On,
                   CAST(
                           CASE
                               -- Running total maxes out at wage cap PER STATE
                               WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN @P_Wage_Limit
                               WHEN b.Amount_Billed_On > 0 THEN
                                   CASE
                                       WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                           @P_Wage_Limit
                                       ELSE r.Running_Total_Capped + b.Amount_Billed_On
                                       END
                               ELSE r.Running_Total_Capped
                               END AS DECIMAL(18, 2)
                   ) AS Running_Total_Capped,
                   CAST(r.Cumulative_Amount_Billed_On + b.Amount_Billed_On AS DECIMAL(18, 2)) AS Cumulative_Amount_Billed_On,
                   CAST(
                           CASE
                               -- If wage cap already reached IN THIS STATE, cost amount is zero
                               WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN 0
                               WHEN r.Running_Total_Capped < @P_Wage_Limit AND b.Amount_Billed_On > 0 THEN
                                   CASE
                                       -- Calculate tax on partial amount if it would exceed cap IN THIS STATE
                                       WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                           (@P_Wage_Limit - r.Running_Total_Capped) * (b.Tax_Rate / @PERCENTAGE_DIVISOR)
                                       ELSE b.Bill_Amount
                                       END
                               ELSE 0
                               END AS DECIMAL(18, 2)
                   ) AS Cost_Amount
            FROM #BaseData b
                     INNER JOIN RecursiveCapped r
                                ON b.Eor_Id = r.Eor_Id
                                    AND b.Eor_Employee_Id = r.Eor_Employee_Id
                                    AND b.Tax_Type_Id = r.Tax_Type_Id
                                    AND b.Row_Sequence = r.Row_Sequence + 1
        )
         SELECT
             Timecard_Header_Id,
             Tax_Type_Id,
             NULL AS State_W4_Effective_Date,
             CASE
                 WHEN Is_Employer = 1 THEN 0
                 ELSE 1
                 END AS Is_Employee_Tax,
             0 AS Is_Supplemental_Pay,
             0 AS Is_Pending,
             Country,
             iif(Eor_Id=1,Work_State,isnull(resident_state,work_state)) AS State,
             Cost_Amount AS Amount,
             Cost_Amount_Calculated_On AS Amount_Calculated_On,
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
             -- Additional columns for preview/debugging
             Eor_Id,
             Eor_Employee_Id,
             Client_Id,
             Bill_Record_Created_On,
             Row_Sequence,
             Running_Total_Capped,
             Cumulative_Amount_Billed_On
         INTO #FinalResults
         FROM RecursiveCapped
         OPTION (MAXRECURSION 0);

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
                    Is_Tax_Relief,
                    -- Additional preview columns for analysis
                    Eor_Id,
                    Eor_Employee_Id,
                    Client_Id,
                    Bill_Record_Created_On,
                    Row_Sequence,
                    Running_Total_Capped,
                    Cumulative_Amount_Billed_On
                FROM #FinalResults
                ORDER BY Eor_Id, Eor_Employee_Id, State, Tax_Type_Id, Row_Sequence;  -- Added State to ORDER BY

                -- Return preview message
                PRINT '';
                PRINT 'Preview complete: ' + CAST(@RowsPreview AS VARCHAR(10)) + ' cost records would be inserted.';
                PRINT 'To execute the insert, set @P_Execute_Insert = 1';


                RETURN 0;
            END
        ELSE
            BEGIN
                -- EXECUTE MODE: Insert cost records into Ps_Eor_Tax table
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
                FROM #FinalResults;

                SET @RowsInserted = @@ROWCOUNT;

                COMMIT TRANSACTION;

                -- Return success message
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
        -- Rollback transaction on error only if one is active
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Cleanup all temp tables
        DROP TABLE IF EXISTS #taxids;
        DROP TABLE IF EXISTS #tch_keys;
        DROP TABLE IF EXISTS #BaseData;
        DROP TABLE IF EXISTS #FinalResults;

        -- Capture error details
        SELECT @ErrorMessage = ERROR_MESSAGE(),
               @ErrorSeverity = ERROR_SEVERITY(),
               @ErrorState = ERROR_STATE();

        -- Log error
        PRINT '========================================';
        PRINT 'ERROR in usp_insert_cost_records_based_on_billing:';
        PRINT '========================================';
        PRINT 'Error Message: ' + @ErrorMessage;
        PRINT 'Error Severity: ' + CAST(@ErrorSeverity AS VARCHAR(10));
        PRINT 'Error State: ' + CAST(@ErrorState AS VARCHAR(10));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(10));
        PRINT '========================================';


        -- Re-throw error
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        RETURN -1;

    END CATCH;

END;