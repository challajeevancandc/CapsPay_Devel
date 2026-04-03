CREATE PROCEDURE CapsPay.usp_get_cost_records_based_on_billing
    @P_Tax_Type_Id INT,
    @P_Pay_Year INT,
    @P_Wage_Limit DECIMAL(18, 2),
    @P_Updated_By INT
AS
BEGIN

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    -- Create temp table for BaseData
    DROP TABLE IF EXISTS #BaseData;
    CREATE TABLE #BaseData
    (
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
        eor_employee_id INT,
        client_id INT,
        Timecard_Header_Void_Id BIGINT,
        Geocode VARCHAR(50),
        rn BIGINT
    );

    -- Populate temp table
    INSERT INTO #BaseData
    SELECT tch.Timecard_Header_Id,
           tax.Tax_Type_Id,
           pt.Is_Employer,
           pt.Country,
           tax.Work_State,
           tax.Amount AS Bill_Amount,
           tax.Amount_Billed_On,
           tax.Taxable_Amount,
           tax.Tax_Rate,
           pt.Tax_Type,
           ps.Pay_Year_Month,
           tax.Created_On AS Bill_Record_Created_On,
           ps.Eor_Employee_Id,
           ig.Client_Id,
           tch.Timecard_Header_Adjusted_From_Id AS Timecard_Header_Void_Id,
           CONCAT(tax_states.State_Num, '-000-0000') AS Geocode,
           ROW_NUMBER() OVER (PARTITION BY ps.Eor_Employee_Id ORDER BY tax.Created_On) AS rn
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Billing_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Type pt
            ON tax.Tax_Type_Id = pt.Tax_Type_Id
               AND pt.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Tax_States tax_states
            ON tax_states.State_Code = tax.Work_State
    WHERE ps.Is_Deleted = 0
          AND tax.Tax_Type_Id = @P_Tax_Type_Id
          AND ig.Is_Sent_To_Accounting = 1
          AND ps.Pay_Year = @P_Pay_Year
          AND ISNULL(tax.Amount, 0.00) != 0;

    -- Recursive CTE using temp table
    WITH RecursiveCapped
    AS (SELECT *,
               CAST(CASE
                        WHEN Amount_Billed_On > 0 THEN
                            CASE
                                WHEN Amount_Billed_On > @P_Wage_Limit THEN
                                    @P_Wage_Limit
                                ELSE
                                    Amount_Billed_On
                            END
                        ELSE
                            0
                    END AS DECIMAL(18, 2)) AS Cost_Amount_Calculated_On,
               CAST(CASE
                        WHEN Amount_Billed_On > 0 THEN
                            CASE
                                WHEN Amount_Billed_On > @P_Wage_Limit THEN
                                    @P_Wage_Limit
                                ELSE
                                    Amount_Billed_On
                            END
                        ELSE
                            0
                    END AS DECIMAL(18, 2)) AS Running_Total_Capped,
               CAST(Amount_Billed_On AS DECIMAL(18, 2)) AS Cumulative_Amount_Billed_On,
               CAST(CASE
                        WHEN (CASE
                                  WHEN Amount_Billed_On > 0 THEN
                                      CASE
                                          WHEN Amount_Billed_On > @P_Wage_Limit THEN
                                              @P_Wage_Limit
                                          ELSE
                                              Amount_Billed_On
                                      END
                                  ELSE
                                      0
                              END
                             ) < @P_Wage_Limit THEN
                            Bill_Amount
                        ELSE
               (CASE
                    WHEN Amount_Billed_On > 0 THEN
                        CASE
                            WHEN Amount_Billed_On > @P_Wage_Limit THEN
                                @P_Wage_Limit
                            ELSE
                                Amount_Billed_On
                        END
                    ELSE
                        0
                END
               ) * (Tax_Rate / 100.00)
                    END AS DECIMAL(18, 2)) AS Cost_Amount
        FROM #BaseData
        WHERE rn = 1
        UNION ALL
        SELECT b.*,
               CAST(CASE
                        WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN
                            0
                        ELSE
                            CASE
                                WHEN b.Amount_Billed_On > 0 THEN
                                    CASE
                                        WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                            @P_Wage_Limit - r.Running_Total_Capped
                                        ELSE
                                            b.Amount_Billed_On
                                    END
                                ELSE
                                    0
                            END
                    END AS DECIMAL(18, 2)) AS Cost_Amount_Calculated_On,
               CAST(CASE
                        WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN
                            @P_Wage_Limit
                        ELSE
                            CASE
                                WHEN b.Amount_Billed_On > 0 THEN
                                    CASE
                                        WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                            @P_Wage_Limit
                                        ELSE
                                            r.Running_Total_Capped + b.Amount_Billed_On
                                    END
                                ELSE
                                    r.Running_Total_Capped
                            END
                    END AS DECIMAL(18, 2)) AS Running_Total_Capped,
               CAST(r.Cumulative_Amount_Billed_On + b.Amount_Billed_On AS DECIMAL(18, 2)) AS Cumulative_Amount_Billed_On,
               CAST(CASE
                        WHEN r.Running_Total_Capped < @P_Wage_Limit THEN
                            b.Bill_Amount
                        ELSE
               (CAST(CASE
                         WHEN r.Running_Total_Capped >= @P_Wage_Limit THEN
                             0
                         ELSE
                             CASE
                                 WHEN b.Amount_Billed_On > 0 THEN
                                     CASE
                                         WHEN r.Running_Total_Capped + b.Amount_Billed_On > @P_Wage_Limit THEN
                                             @P_Wage_Limit - r.Running_Total_Capped
                                         ELSE
                                             b.Amount_Billed_On
                                     END
                                 ELSE
                                     0
                             END
                     END AS DECIMAL(18, 2)) * (b.Tax_Rate / 100.00)
               )
                    END AS DECIMAL(18, 2)) AS Cost_Amount
        FROM #BaseData b
            JOIN RecursiveCapped r
                ON b.eor_employee_id = r.eor_employee_id
                   AND b.rn = r.rn + 1)
    SELECT Timecard_Header_Id,
           Tax_Type_Id,
           NULL AS State_W4_Effective_Date,
           CASE
               WHEN Is_Employer = 1 THEN
                   0
               ELSE
                   1
           END AS Is_Employee_Tax,
           0 AS Is_Supplemental_Pay,
           0 AS Is_Pending,
           Country,
           Work_State,
           Cost_Amount,
           Cost_Amount_Calculated_On,
           Taxable_Amount,
           Tax_Rate,
           Geocode,
           RecursiveCapped.Pay_Year_Month,
           NULL AS Orig_Pay_Year_Month,
           Tax_Type,
           0 AS Is_Deleted,
           0 AS Update_Count,
           GETDATE() AS Created_On,
           NULL AS Updated_On,
           NULL AS Updated_By,
           Timecard_Header_Void_Id,
           0 AS Is_Courtesy_Tax,
           0 AS Is_Tax_Relief,
           Bill_Amount,
           Amount_Billed_On,
           Running_Total_Capped,
           Cumulative_Amount_Billed_On,
           Bill_Record_Created_On,
           eor_employee_id,
           client_id
    FROM RecursiveCapped
    OPTION (MAXRECURSION 10000);

    -- Cleanup
    DROP TABLE #BaseData;

END;