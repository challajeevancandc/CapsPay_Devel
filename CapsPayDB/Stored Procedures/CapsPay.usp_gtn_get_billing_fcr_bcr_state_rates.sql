SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_fcr_bcr_state_rates]
    @P_Invoice_Group_Id BIGINT,
    @P_Pay_Date         DATE
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY
            IF @P_Invoice_Group_Id IS NULL
               OR @P_Pay_Date IS NULL
                RETURN;

            DECLARE @Pay_Date DATE;

            -- Check for actual pay date for w2 adjustment 
            SELECT
                    @Pay_Date = COALESCE(MAX(sheet1.pay_date), @P_Pay_Date)
            FROM
                    Capspay.Ps_Pay_Sheet       sheet1
                INNER JOIN
                    Capspay.Tc_Timecard_Header tch1
                        ON tch1.pay_sheet_id = sheet1.pay_sheet_id
                INNER JOIN
                    (
                        SELECT
                                MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                        FROM
                                Capspay.Tc_Timecard_Header tch
                            INNER JOIN
                                Capspay.Ps_Pay_Sheet       sheet
                                    ON sheet.pay_sheet_id = tch.pay_sheet_id
                                       AND sheet.is_deleted = 0
                        WHERE
                                sheet.invoice_group_id = @P_Invoice_Group_Id
                    )                          cur
                        ON cur.Timecard_Header_Adjusted_From_Id = tch1.timecard_header_id
            WHERE
                    tch1.is_deleted = 0
                    AND sheet1.is_deleted = 0;

            -- If null and not w2 adjustment, use current pay date
            IF @Pay_Date IS NULL
               OR YEAR(@Pay_Date) = YEAR(GETDATE())
                SET @Pay_Date = @P_Pay_Date;

            SELECT
                    state_num AS [state],
                    rate      AS rateFcrBCR
            FROM
                    Capspay.Pr_Futa_Credit_Reduction_BCR_Billing futa_bcr_bill
                INNER JOIN
                    Capspay.Pr_Tax_States                        tax_states
                        ON futa_bcr_bill.[state] = tax_states.state_code
                           AND tax_states.is_deleted = 0
            WHERE
                    [year] = YEAR(@Pay_Date)
                    AND rate >= 0.00
                    AND CAST(effective_date AS DATE) <= @Pay_Date
                    AND futa_bcr_bill.is_deleted = 0
            ORDER BY
                    tax_states.state_num,
                    futa_bcr_bill.effective_date DESC;
        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;
    END;
GO