DROP PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_ytd_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_ytd_list] @P_Eor_Id           TINYINT,
                                                                   @P_Invoice_Group_Id BIGINT,
                                                                   @P_Batch_Id         BIGINT,
                                                                   @P_Eor_Employee_Id  INT,
                                                                   @P_Pay_Date         DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Client_Id INT;
      DECLARE @V_Client_Billing_Pool_Id SMALLINT;

      BEGIN Try
          IF @P_Eor_Id IS NULL
              OR (@P_Invoice_Group_Id IS NULL
                  AND @P_Batch_Id IS NULL)
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT     @V_Client_Id = ig.client_id,
                     @V_Client_Billing_Pool_Id = cl.client_billing_pool_id
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id

          -- Check for actual pay date for w2 adjustment 
          SELECT     @P_Pay_Date = COALESCE(MAX(sheet1.pay_date), @P_Pay_Date)
          FROM       Capspay.Ps_Pay_Sheet sheet1
          INNER JOIN Capspay.Tc_Timecard_Header tch1 ON tch1.pay_sheet_id = sheet1.pay_sheet_id
                                                        AND tch1.is_deleted = 0
          INNER JOIN(SELECT     MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                     FROM       Capspay.Tc_Timecard_Header tch
                     INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                              AND sheet.is_deleted = 0
                     WHERE      sheet.invoice_group_id = @P_Invoice_Group_Id
                                AND tch.is_deleted = 0) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
          WHERE      sheet1.is_deleted = 0

          -- If null and not w2 adjustment, use current pay date
          IF @P_Pay_Date IS NULL
              OR YEAR(@P_Pay_Date) = YEAR(GETDATE())
            SET @P_Pay_Date = @P_Pay_Date

          SELECT          tax.tax_type_id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          tax.country,
                          CASE
                            WHEN tax_type.is_fed = 1 THEN
                              ''
                            WHEN tax.work_state > '' THEN
                              tax.work_state
                            ELSE
                              tax.state
                          END AS state,
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            Capspay.Tc_Timecard_Billing_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch  ON tax.timecard_header_id = tch.timecard_header_id
                                                                          AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps  ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                   AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                                   AND ps.pay_year = YEAR(@P_Pay_Date)
                                                                   AND ps.pay_date <= @P_Pay_Date
                                                                   AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig  ON ps.invoice_group_id = ig.invoice_group_id
                                                                       AND ig.eor_id = @P_Eor_Id
                                                                       AND (ig.is_finalized = 1
                                                                             OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                                 AND tcha.is_negative_adjustment = 1))
                                                                       AND ig.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl  ON ig.client_id = cl.client_id
                                                                AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Billing_Pool billing_pool  ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                                       AND billing_pool.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client cl2  ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                                 AND ig.client_id = cl2.client_id
                                                                 AND cl.client_id != cl2.client_id
                                                                 AND cl2.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type  ON tax.tax_type_id = tax_type.tax_type_id
                                                                        AND tax_type.is_deleted = 0
          WHERE           tax.is_deleted = 0
                          --AND tax.line_type = 'T'
                          AND ((@V_Client_Billing_Pool_Id IS NULL
                                AND cl.client_id = @V_Client_Id)
                                OR (cl.is_wage_base_per_client = 1
                                    AND cl.client_id = @V_Client_Id)
                                OR (@V_Client_Billing_Pool_Id = billing_pool.client_billing_pool_id
                                    AND cl.is_wage_base_per_client = 0))
          GROUP           BY
            tax.tax_type_id,
            tax_type.[description],
            CASE
              WHEN tax_type.is_fed = 1 THEN
                ''
              WHEN tax.work_state > '' THEN
                tax.work_state
              ELSE
                tax.[state]
            END,
            tax_type.tax_type,
            tax.country
          ORDER           BY
            tax.tax_type_id,
            tax_type.[description],
            country,
            [state]
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
