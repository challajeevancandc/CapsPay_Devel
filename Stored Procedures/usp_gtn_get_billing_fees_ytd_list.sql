DROP PROCEDURE [CapsPay].[usp_gtn_get_billing_fees_ytd_list]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
/*
    EXEC CapsPay.usp_gtn_get_billing_fees_ytd_list 
    1, --@P_Eor_Id           TINYINT,
    15326, --@P_Invoice_Group_Id BIGINT,
    667701, --@P_Eor_Employee_Id  INT,
    '2014-01-22'--@P_Pay_Date DATE
*/

CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_fees_ytd_list] @P_Eor_Id           TINYINT,
                                                               @P_Invoice_Group_Id BIGINT,
                                                               @P_Eor_Employee_Id  INT,
                                                               @P_Pay_Date         DATE
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Client_Billing_Pool_Id INT
      DECLARE @Pay_Date DATE

      BEGIN TRY
          --SET @V_Client_Billing_Pool_Id = 0
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SET @V_Client_Billing_Pool_Id = (SELECT     cl.client_billing_pool_id
                                           FROM       Capspay.Pr_Invoice_Group ig WITH (Nolock)
                                           INNER JOIN Capspay.Cl_Client cl WITH (Nolock) ON cl.client_id = ig.client_id
                                                                                            AND ig.invoice_group_id = @P_Invoice_Group_Id)

          -- Check for actual pay date for w2 adjustment 
          SELECT     @Pay_Date = COALESCE(MAX(sheet1.pay_date), @P_Pay_Date)
          FROM       Capspay.Ps_Pay_Sheet sheet1
          INNER JOIN Capspay.Tc_Timecard_Header tch1 ON tch1.pay_sheet_id = sheet1.pay_sheet_id
          --INNER JOIN pc_pay_card pc1 ON tch1.idtimecard_header = pc1.idTimecard_header
          INNER JOIN (SELECT     MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                      FROM       Capspay.Tc_Timecard_Header tch
                      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                               AND sheet.is_deleted = 0
                      WHERE      sheet.invoice_group_id = @P_Invoice_Group_Id
                                 AND tch.is_deleted = 0) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
          WHERE      tch1.is_deleted = 0
                     AND sheet1.is_deleted = 0;

          -- If null and not w2 adjustment, use current pay date
          IF @Pay_Date IS NULL
              OR YEAR(@Pay_Date) = YEAR(GETDATE())
            BEGIN
                SET @Pay_Date = @P_Pay_Date;
            END

          SELECT          fees.fee_type_id AS feeTypeId,
                          fees.country AS country,
                          fees.[state] AS state,
                          SUM(fees.amount) AS amount,
                          SUM(fees.amount_billed_on) AS amountBilledOn -- calculatedOn
          FROM            Capspay.Ps_Pay_Sheet ps WITH (NOLOCK)
          INNER JOIN      Capspay.Pr_Invoice_Group ig WITH (NOLOCK) ON ps.invoice_group_id = ig.invoice_group_id
                                                                       AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                                       AND ps.pay_year = YEAR(@Pay_Date)
                                                                       AND ps.pay_date <= @Pay_Date
                                                                       AND ps.is_deleted = 0
                                                                       AND ig.is_deleted = 0
                                                                       AND ig.eor_id = @P_Eor_Id
                                                                       AND (ig.is_finalized = 1
                                                                             OR ig.invoice_group_id = @P_Invoice_Group_Id)
          INNER JOIN      Capspay.Tc_Timecard_Header tch WITH (NOLOCK) ON tch.pay_sheet_id = ps.Pay_Sheet_Id
                                                                          AND tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Billing_Fee fees WITH (NOLOCK) ON tch.timecard_header_id = fees.timecard_header_id
                                                                                AND fees.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl WITH (NOLOCK) ON ig.client_id = cl.client_id
                                                                AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Billing_Pool billing_pool WITH (NOLOCK) ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                                       AND billing_pool.is_deleted = 0
          WHERE           (@V_Client_Billing_Pool_Id IS NULL
                            OR @V_Client_Billing_Pool_Id = billing_pool.client_billing_pool_id)
          GROUP           BY
            fees.fee_type_id,
            fees.country,
            fees.[state]
          ORDER           BY
            fees.fee_type_id,
            country,
            fees.[state]
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END





GO


