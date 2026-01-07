SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_ytd_list] @P_Eor_Id           TINYINT,
                                                                   @P_Invoice_Group_Id BIGINT,
                                                                   @P_Pay_Date         DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Client_Id INT;
      DECLARE @V_Client_Billing_Pool_Id SMALLINT;
	  DECLARE @V_Pay_DATE DATE

      BEGIN TRY
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT     @V_Client_Id = ig.client_id,
                     @V_Client_Billing_Pool_Id = cl.client_billing_pool_id
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id;
		
          -- Check for actual pay date for w2 adjustment 
          SELECT     @V_Pay_DATE = COALESCE(MAX(sheet1.pay_date), @P_Pay_Date)
          FROM       Capspay.Ps_Pay_Sheet sheet1
          INNER JOIN Capspay.Tc_Timecard_Header tch1 ON tch1.pay_sheet_id = sheet1.pay_sheet_id
                                                        AND tch1.is_deleted = 0
          INNER JOIN (SELECT     MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                      FROM       Capspay.Tc_Timecard_Header tch
                      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                               AND sheet.is_deleted = 0
                      WHERE      sheet.invoice_group_id = @P_Invoice_Group_Id
                                 AND tch.is_deleted = 0) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
          WHERE      sheet1.is_deleted = 0;

	
          -- If null and not w2 adjustment, use current pay date
          IF @V_Pay_DATE IS NULL OR YEAR(@V_Pay_DATE) = YEAR(GETDATE())
            SET @V_Pay_DATE = @P_Pay_Date;

		  ;with empList
		  AS
		  (Select DISTINCT eor_employee_id
		   From CapsPay.Ps_Pay_Sheet ps
		   Where ps.Invoice_Group_Id=@P_Invoice_Group_Id
		   AND ps.is_deleted=0)

          SELECT         empList.Eor_Employee_Id as eorEmployeeId, 
						 tax.tax_type_id AS taxTypeId,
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
          FROM            empList
		  INNER JOIN CapsPay.Ps_Pay_Sheet ps on empList.Eor_Employee_Id=ps.Eor_Employee_Id and ps.is_deleted=0
                                                     AND ps.pay_year = YEAR(@V_Pay_DATE)                                                     
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Billing_Tax tax on tax.timecard_header_id = tch.timecard_header_id and tax.Is_Deleted=0                                                     
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND CAST(ig.Finalized_Date AS DATE) <= @V_Pay_DATE
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND (ig.is_finalized = 1
                                                               OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                   AND tcha.is_negative_adjustment = 1))
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Billing_Pool billing_pool ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                         AND billing_pool.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client cl2 ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                   AND ig.client_id = cl2.client_id
                                                   AND cl.client_id != cl2.client_id
                                                   AND cl2.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          WHERE           tax.is_deleted = 0 AND tax.tax_type_id IS NOT NULL
                          --AND tax.line_type = 'T'
                          AND ((@V_Client_Billing_Pool_Id IS NULL
                                AND cl.client_id = @V_Client_Id)
                                OR (cl.is_wage_base_per_client = 1
                                    AND cl.client_id = @V_Client_Id)
                                OR (@V_Client_Billing_Pool_Id = billing_pool.client_billing_pool_id
                                    AND cl.is_wage_base_per_client = 0))
          GROUP           BY
            empList.Eor_Employee_Id,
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
            empList.Eor_Employee_Id,
			tax.tax_type_id,
            tax_type.[description],
            country,
            [state];
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END;







GO


