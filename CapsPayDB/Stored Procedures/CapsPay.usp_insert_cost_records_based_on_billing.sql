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

    -- Declare variables for return values
    DECLARE @RowsInserted INT = 0;
    DECLARE @RowsPreview INT = 0;
    DECLARE @RowsDeleted INT = 0;
    DECLARE @ErrorMessage NVARCHAR(4000);
    DECLARE @ErrorSeverity INT;
    DECLARE @ErrorState INT;

    BEGIN TRY
        -- Only begin transaction if executing insert
        IF @P_Execute_Insert = 1
            BEGIN TRANSACTION;

        -- STEP 0: Soft delete existing cost records for this tax type (Execute mode only)
        -- This ensures clean insert data into cost table for this tax type
        IF @P_Execute_Insert = 1
            BEGIN
                PRINT '========================================';
                PRINT 'STEP 0: Soft deleting existing cost records';
                PRINT '========================================';
                drop table if exists #taxids;
                Select pet.ps_eor_tax_id
                into #taxids
                FROM CapsPay.Ps_Eor_Tax pet
                    INNER JOIN CapsPay.Tc_Timecard_Header tch
                        ON tch.Timecard_Header_Id = pet.Timecard_Header_Id
                           AND tch.Is_Deleted = 0
                    INNER JOIN CapsPay.Ps_Pay_Sheet ps
                        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                           AND ps.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice_Group ig
                        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                           AND ig.Is_Deleted = 0
                WHERE pet.Tax_Type_Id = @P_Tax_Type_Id
                  AND ig.Eor_Id = @P_Eor_Id
                  AND YEAR(ps.Pay_Year_Month / 100) = @P_Pay_Year
                  AND pet.Is_Deleted = 0;

                UPDATE pet
                SET pet.Is_Deleted = 1,
                    pet.Updated_On = GETDATE(),
                    pet.Updated_By = @P_Updated_By,
                    pet.Update_Count = pet.Update_Count + 1
                FROM #taxids tid
                INNER JOIN CapsPay.Ps_Eor_Tax pet on pet.ps_eor_tax_id = tid.ps_eor_tax_id

                SET @RowsDeleted = @@ROWCOUNT;

                PRINT 'Soft deleted ' + CAST(@RowsDeleted AS VARCHAR(10)) + ' existing cost records.';
                PRINT '';
            END


    DROP TABLE IF EXISTS #tch_keys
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
          AND ig.Is_Sent_To_Accounting = 1
          AND ps.Pay_Year = @P_Pay_Year;

        -- Create temp table for BaseData
        DROP TABLE IF EXISTS #BaseData;
        CREATE TABLE #BaseData
        (
            Eor_Id TINYINT,
            Timecard_Header_Id BIGINT,
            Tax_Type_Id INT,
            Is_Employer BIT,
            Country VARCHAR(50),
            Work_State VARCHAR(50),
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

        -- Populate temp table with chronological ordering per specification
        -- Order by: eor_id, eor_employee_id, timecard_header_id, bill_record_created_on
        INSERT INTO #BaseData
        SELECT tch.Eor_Id,
               tch.Timecard_Header_Id,
               tax.Tax_Type_Id,
               pt.Is_Employer,
               pt.Country,
               tax.Work_State,
               tax.Amount AS Bill_Amount,
               tax.Amount_Billed_On,
               tax.Taxable_Amount,
               tax.Tax_Rate,
               pt.Tax_Type,
               tch.Pay_Year_Month,
               tax.Created_On AS Bill_Record_Created_On,
               tch.Eor_Employee_Id,
               tch.Client_Id,
               tch.Timecard_Header_Void_Id,
               CONCAT(tax_states.State_Num, '-000-0000') AS Geocode,
               ROW_NUMBER() OVER (
                   PARTITION BY tch.Eor_Id, tch.Eor_Employee_Id, tax.Tax_Type_Id
                   ORDER BY tch.Eor_Id, tch.Eor_Employee_Id, tch.Timecard_Header_Id, tax.Created_On
                   ) AS Row_Sequence
        FROM #tch_keys tch
                 INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tax
                            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                AND tax.Is_Deleted = 0
                 INNER JOIN CapsPay.Pr_Tax_Type pt
                            ON tax.Tax_Type_Id = pt.Tax_Type_Id
                                AND pt.Is_Deleted = 0
                 LEFT JOIN CapsPay.Pr_Tax_States tax_states
                           ON tax_states.State_Code = tax.Work_State
        WHERE tax.Tax_Type_Id = @P_Tax_Type_Id
          AND ISNULL(tax.Amount, 0.00) != 0;

          -- Exclude records that already have cost records
          -- Note: In Execute mode, existing records are soft deleted in Step 0
          -- This check is mainly for Preview mode safety
          DELETE b from #baseData b
          where  EXISTS (
            SELECT 1
            FROM CapsPay.Ps_Eor_Tax existing_cost
            WHERE existing_cost.Timecard_Header_Id = b.Timecard_Header_Id
              AND existing_cost.Tax_Type_Id = b.Tax_Type_Id
              AND existing_cost.Is_Deleted = 0
        );

        -- Create index on temp table for performance
        CREATE NONCLUSTERED INDEX IX_BaseData_Sequence
            ON #BaseData (Eor_Id, Eor_Employee_Id, Tax_Type_Id, Row_Sequence);

        -- Execute based on mode: Preview (0) or Insert (1)
        IF @P_Execute_Insert = 0
            BEGIN
                -- PREVIEW MODE: Return data without inserting
                PRINT '========================================';
                PRINT 'PREVIEW MODE - No data will be inserted';
                PRINT '========================================';

                -- Recursive CTE to calculate running totals and apply wage cap
                ;WITH RecursiveCapped
                         AS (
                        -- Anchor: First record for each employee/tax combination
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
                                           WHEN Amount_Billed_On > 0 AND Amount_Billed_On < @P_Wage_Limit THEN
                                               Bill_Amount
                                           WHEN Amount_Billed_On >= @P_Wage_Limit THEN
                                               @P_Wage_Limit * (Tax_Rate / 100.00)
                                           ELSE 0
                                           END AS DECIMAL(18, 2)
                               ) AS Cost_Amount
                        FROM #BaseData
                        WHERE Row_Sequence = 1

                        UNION ALL

                        -- Recursive: Process subsequent records in chronological order
                        SELECT b.*,
                               CAST(
                                       CASE
                                           WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN 0
                                           WHEN b.Amount_Billed_On > 0 THEN
                                               CASE
                                                   WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                                       @P_Wage_Limit - r.Running_Total_Capped
                                                   ELSE b.Amount_Billed_On
                                                   END
                                           ELSE 0
                                           END AS DECIMAL(18, 2)
                               ) AS Cost_Amount_Calculated_On,
                               CAST(
                                       CASE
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
                                           WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN 0
                                           WHEN r.Running_Total_Capped < @P_Wage_Limit AND b.Amount_Billed_On > 0 THEN
                                               CASE
                                                   WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                                       (@P_Wage_Limit - r.Running_Total_Capped) * (b.Tax_Rate / 100.00)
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
                    Work_State AS State,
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
                    -- Additional preview columns
                    Eor_Id,
                    Eor_Employee_Id,
                    Client_Id,
                    Bill_Record_Created_On,
                    Row_Sequence,
                    Running_Total_Capped,
                    Cumulative_Amount_Billed_On
                FROM RecursiveCapped
                ORDER BY Eor_Id, Eor_Employee_Id, Tax_Type_Id, Row_Sequence
                OPTION (MAXRECURSION 10000);

                SET @RowsPreview = @@ROWCOUNT;

                -- Cleanup temp table
                DROP TABLE IF EXISTS #BaseData;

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
                PRINT 'STEP 1: Inserting cost records';
                PRINT '========================================';

                -- Recursive CTE to calculate running totals and apply wage cap
                ;WITH RecursiveCapped
                         AS (
                        -- Anchor: First record for each employee/tax combination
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
                                           WHEN Amount_Billed_On > 0 AND Amount_Billed_On < @P_Wage_Limit THEN
                                               Bill_Amount
                                           WHEN Amount_Billed_On >= @P_Wage_Limit THEN
                                               @P_Wage_Limit * (Tax_Rate / 100.00)
                                           ELSE 0
                                           END AS DECIMAL(18, 2)
                               ) AS Cost_Amount
                        FROM #BaseData
                        WHERE Row_Sequence = 1

                        UNION ALL

                        -- Recursive: Process subsequent records in chronological order
                        SELECT b.*,
                               CAST(
                                       CASE
                                           WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN 0
                                           WHEN b.Amount_Billed_On > 0 THEN
                                               CASE
                                                   WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                                       @P_Wage_Limit - r.Running_Total_Capped
                                                   ELSE b.Amount_Billed_On
                                                   END
                                           ELSE 0
                                           END AS DECIMAL(18, 2)
                               ) AS Cost_Amount_Calculated_On,
                               CAST(
                                       CASE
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
                                           WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN 0
                                           WHEN r.Running_Total_Capped < @P_Wage_Limit AND b.Amount_Billed_On > 0 THEN
                                               CASE
                                                   WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                                       (@P_Wage_Limit - r.Running_Total_Capped) * (b.Tax_Rate / 100.00)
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
                    NULL AS State_W4_Effective_Date,
                    CASE
                        WHEN Is_Employer = 1 THEN 0
                        ELSE 1
                        END AS Is_Employee_Tax,
                    0 AS Is_Supplemental_Pay,
                    0 AS Is_Pending,
                    Country,
                    Work_State AS State,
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
                    0 AS Is_Tax_Relief
                FROM RecursiveCapped
                OPTION (MAXRECURSION 10000);

                SET @RowsInserted = @@ROWCOUNT;

                -- Cleanup temp table
                DROP TABLE IF EXISTS #BaseData;

                COMMIT TRANSACTION;

                -- Return success message
                PRINT '';
                PRINT '========================================';
                PRINT 'EXECUTION SUMMARY:';
                PRINT '========================================';
                PRINT 'Soft deleted: ' + CAST(@RowsDeleted AS VARCHAR(10)) + ' existing cost records';
                PRINT 'Inserted: ' + CAST(@RowsInserted AS VARCHAR(10)) + ' new cost records';
                PRINT '========================================';
                RETURN 0;
            END

    END TRY
    BEGIN CATCH
        -- Rollback transaction on error
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Cleanup temp table
        DROP TABLE IF EXISTS #BaseData;

        -- Capture error details
        SELECT @ErrorMessage = ERROR_MESSAGE(),
               @ErrorSeverity = ERROR_SEVERITY(),
               @ErrorState = ERROR_STATE();

        -- Log error
        PRINT 'Error in usp_insert_cost_records_based_on_billing:';
        PRINT 'Error Message: ' + @ErrorMessage;
        PRINT 'Error Severity: ' + CAST(@ErrorSeverity AS VARCHAR(10));
        PRINT 'Error State: ' + CAST(@ErrorState AS VARCHAR(10));

        -- Re-throw error
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        RETURN -1;

    END CATCH;

END;