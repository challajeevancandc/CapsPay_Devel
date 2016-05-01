DROP PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_current_period_list];
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_current_period_list]
    @P_Eor_Id TINYINT,
    @P_Invoice_Group_Id BIGINT,
    @P_Batch_Id BIGINT,
    @P_Eor_Employee_Id INT,
    @p_Pay_Date DATE,
    @P_Pay_Frequency VARCHAR(2),
    @P_Pay_Period VARCHAR(3)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @V_Client_Billing_Pool_Id SMALLINT;
        DECLARE @V_Pay_Date DATE;

        BEGIN TRY
            IF @P_Eor_Id IS NULL
                OR ( @P_Invoice_Group_Id IS NULL
                     AND @P_Batch_Id IS NULL
                   )
                OR @P_Eor_Employee_Id IS NULL
                OR @p_Pay_Date IS NULL
                OR @P_Pay_Frequency IS NULL
                OR @P_Pay_Period IS NULL
                RETURN;

            SET @V_Client_Billing_Pool_Id = ( SELECT    cl.Client_Billing_Pool_Id
                                              FROM      CapsPay.Pr_Invoice_Group ig
                                                        INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
                                                              AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                                            );

          -- Check for actual pay date for w2 adjustment 
            SELECT  @V_Pay_Date = COALESCE(MAX(sheet1.pay_date), @p_Pay_Date)
            FROM    CapsPay.Ps_Pay_Sheet sheet1
                    INNER JOIN CapsPay.Tc_Timecard_Header tch1 ON tch1.Pay_Sheet_Id = sheet1.Pay_Sheet_Id
                                                              AND tch1.Is_deleted = 0
                    INNER JOIN ( SELECT MAX(tch.Timecard_Header_Adjusted_From_Id) AS Timecard_Header_Adjusted_From_Id
                                 FROM   CapsPay.Tc_Timecard_Header tch
                                        INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                              AND sheet.Is_deleted = 0
                                 WHERE  tch.Is_deleted = 0
                                        AND sheet.Invoice_Group_Id = @P_Invoice_Group_Id
                               ) cur ON cur.Timecard_Header_Adjusted_From_Id = tch1.Timecard_Header_Id
            WHERE   sheet1.Is_deleted = 0;

          -- If null and not w2 adjustment, use current pay date
            IF @V_Pay_Date IS NULL
                OR YEAR(@V_Pay_Date) = YEAR(GETDATE())
                SET @V_Pay_Date = @p_Pay_Date;

            SELECT  tax.Tax_Type_Id AS taxTypeId,
                    tax_type.tax_type AS taxType,
                    tax.country,
                    tax.[state],
                    SUM(tax.amount) AS amount,
                    SUM(tax.Amount_Billed_On) AS calculatedOn,
                    SUM(COALESCE(tax.Taxable_Amount, tax.Amount_Billed_On)) AS taxable
            FROM    CapsPay.Tc_Timecard_Billing_Tax tax
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND ( ( @P_Pay_Frequency = 'W'
                                                              AND work_period_w = @P_Pay_Period
                                                              )
                                                              OR ( @P_Pay_Frequency = 'D'
                                                              AND work_period_d = @P_Pay_Period
                                                              )
                                                              OR ( @P_Pay_Frequency = 'BW'
                                                              AND work_period_bw = @P_Pay_Period
                                                              )
                                                              OR ( @P_Pay_Frequency = 'SM'
                                                              AND work_period_sm = @P_Pay_Period
                                                              )
                                                              OR ( @P_Pay_Frequency = 'M'
                                                              AND work_period_m = @P_Pay_Period
                                                              )
                                                              OR ( @P_Pay_Frequency = 'Q'
                                                              AND work_period_q = @P_Pay_Period
                                                              )
                                                              OR ( @P_Pay_Frequency = 'SA'
                                                              AND work_period_sa = @P_Pay_Period
                                                              )
                                                              OR ( @P_Pay_Frequency = 'A' )
                                                              )
                                                              AND tch.Is_deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Adjustment_Id = tch.Timecard_Header_Id
                                                              AND tcha.Is_Deleted = 0
                    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                          AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                                                          AND ps.Pay_Year = YEAR(@V_Pay_Date)
                                                          AND ps.pay_date <= @V_Pay_Date
                                                          AND ps.Is_deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice_Group ig ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                                              AND ig.Eor_Id = @P_Eor_Id
                                                              AND ( ig.is_finalized = 1
                                                              OR ( ig.Invoice_Group_Id = @P_Invoice_Group_Id
                                                              AND tcha.is_negative_adjustment = 1
                                                              )
                                                              )
                                                              AND ig.Is_deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl ON ig.Client_Id = cl.Client_Id
                                                       AND cl.Is_deleted = 0
                    LEFT OUTER JOIN CapsPay.Cl_Client_Billing_Pool billing_pool ON cl.Client_Billing_Pool_Id = billing_pool.Client_Billing_Pool_Id
                                                              AND billing_pool.Is_deleted = 0
                    LEFT OUTER JOIN CapsPay.Cl_Client cl2 ON billing_pool.Client_Billing_Pool_Id = cl2.Client_Billing_Pool_Id
                                                             AND ig.Client_Id = cl2.Client_Id
                                                             AND cl.Client_Id != cl2.Client_Id
                                                             AND cl2.Is_deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Tax_Type tax_type ON tax.Tax_Type_Id = tax_type.Tax_Type_Id
                                                              AND tax_type.Is_deleted = 0
            WHERE   tax.Is_deleted = 0
                    AND ( @V_Client_Billing_Pool_Id IS NULL
                          OR @V_Client_Billing_Pool_Id = billing_pool.Client_Billing_Pool_Id
                        )
            GROUP BY cl.Client_Id,
                    tax.Tax_Type_Id,
                    tax_type.[description],
                    tax_type.[tax_type],
                    tax.country,
                    tax.[state]
            ORDER BY cl.Client_Id,
                    tax.Tax_Type_Id,
                    tax_type.[description],
                    country,
                    [state];
        END TRY

        BEGIN CATCH
            THROW;
        END CATCH;
    END;

GO 
