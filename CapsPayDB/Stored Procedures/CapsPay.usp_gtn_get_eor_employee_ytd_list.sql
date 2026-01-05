SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_ytd_list] @P_Eor_Id           TINYINT,
                                                               @P_Invoice_Group_Id BIGINT,
                                                               @P_Eor_Employee_Id  INT,
                                                               @P_Pay_Date         DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Client_Id INT
      DECLARE @V_Client_Billing_Pool_Id SMALLINT
      DECLARE @V_Client_Type VARCHAR(20);
      DECLARE @V_Pay_Date DATE

      BEGIN Try
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT     @V_Client_Id = ig.client_id,
                     @V_Client_Billing_Pool_Id = cl.client_billing_pool_id
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id

          -- Check for actual pay date for w2 adjustment 
          SELECT     @V_Pay_Date = COALESCE(MAX(sheet1.pay_date), @P_Pay_Date)
          FROM       Capspay.Ps_Pay_Sheet sheet1
          INNER JOIN Capspay.Tc_Timecard_Header tch1 ON tch1.pay_sheet_id = sheet1.pay_sheet_id
                                                        AND tch1.is_deleted = 0
          INNER JOIN(SELECT     MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                     FROM       Capspay.Tc_Timecard_Header tch
                     INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                              AND sheet.is_deleted = 0
                     WHERE      sheet.invoice_group_id = @P_Invoice_Group_Id) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
          WHERE      sheet1.is_deleted = 0

          -- If null and not w2 adjustment, use current pay date
          IF @V_Pay_Date IS NULL
              OR YEAR(@V_Pay_Date) = YEAR(GETDATE())
            SET @V_Pay_Date = @P_Pay_Date;

          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT          @V_Client_Id = ig.client_id,
                          @V_Client_Billing_Pool_Id = cl.client_billing_pool_id,
                          @V_Client_Type = cl_type.client_type
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl_type.is_deleted = 0;


		;with eorEmployeesList
		AS
		(Select distinct ps.eor_employee_id
		 From CapsPay.ps_pay_sheet ps
	     Where ps.invoice_group_id=@P_Invoice_Group_Id)
          SELECT          tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          ISNULL(tax.is_employee_tax,0) AS isEmployeeTax,
                          ISNULL(tax.is_supplemental_pay,0) AS isSupplemental,
                          ISNULL(tax.country,'') AS country,
                          ISNULL(tax.[state],'') AS state,
                          tax.geocode AS geocode,
						  ps.eor_employee_id as eorEmployeeId,
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_calculated_on) AS calculatedOn,
                          SUM(tax.taxable_amount) AS taxable
          FROM            Capspay.Ps_Eor_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN eorEmployeesList emplist on emplist.Eor_Employee_Id=tch.Eor_Employee_Id
		  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
		  and ps.Eor_Employee_Id=emplist.Eor_Employee_Id
                                                     --AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
														                             AND CAST(ig.Finalized_Date AS DATE) <= @P_Pay_Date
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND (ig.is_finalized = 1
                                                               OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                   AND tax.taxable_amount < 0.00))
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
          WHERE           tax.is_deleted = 0
                          AND tax_type.tax_type != '00-000-0000-ER_FUTA-000'
                          AND tax_type.tax_type != '00-000-0000-ER_FUTA-SUP'
                          AND tax_type.tax_type != '00-000-0000-ER_FICA-000'
          GROUP           BY
            tax.tax_type_id,
            tax_type.tax_type,
            ISNULL(tax.is_employee_tax,0),
            ISNULL(tax.is_supplemental_pay,0),
            ISNULL(tax.country,''),
            ISNULL(tax.[state],''),
            tax.geocode,
			ps.eor_employee_id
          UNION ALL
          SELECT          tax.tax_type_id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          0 AS isEmployeeTax,
                          0 AS isSupplemental,
                          ISNULL(tax.country,'') AS country,
                          CASE
                            WHEN tax_type.is_fed = 1 THEN
                              ''
                            WHEN tax.work_state > '' THEN
                              tax.work_state
                            ELSE
                              tax.[state]
                          END AS [state],
                          --tax.state,
                          '00-000-0000' AS geocode,
						  ps.eor_employee_id,
                          ROUND(SUM(CASE
                                      WHEN tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                            OR COALESCE(futacr.rate, 0.00) = 0.00 THEN
                                        tax.amount
                                      ELSE
                                        tax.amount_billed_on * futacr.rate
                                    END), 2) AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            Capspay.Tc_Timecard_Billing_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ----Ticket --2997 - Updated Joins
          ON tax.timecard_header_id = tch.timecard_header_id
             AND tch.is_deleted = 0
			 INNER JOIN eorEmployeesList emplist on emplist.Eor_Employee_Id=tch.Eor_Employee_Id
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
													 and ps.Eor_Employee_Id=emplist.Eor_Employee_Id
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
														                             AND CAST(ig.Finalized_Date AS DATE) <= @P_Pay_Date
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND (ig.is_finalized = 1
                                                               OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                   AND tcha.is_negative_adjustment = 1))
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl_type.is_deleted = 0
                                                            AND 1 = CASE
                                                                      WHEN (@V_Client_Type = 'COMMERCIAL'
                                                                             OR @V_Client_Type = 'FEATURE'
                                                                             OR @V_Client_Type = 'EXTRAS')
                                                                           AND cl_type.client_type IN ('COMMERCIAL', 'FEATURE', 'EXTRAS') THEN
                                                                        1
                                                                      ELSE
                                                                        0
                                                                    END
          LEFT OUTER JOIN Capspay.Cl_Client_Billing_Pool billing_pool ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                         AND billing_pool.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client cl2 ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                   AND ig.client_id = cl2.client_id
                                                   AND cl.client_id != cl2.client_id
                                                   AND cl2.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Futa_Credit_Reduction futacr ON futacr.[state] = tax.[state]
                                                                     AND futacr.[year] = YEAR(ig.pay_date)
                                                                     AND futacr.is_deleted = 0
          WHERE           tax.is_deleted = 0
                          AND tax_type.is_fed = 1
                          AND (tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                OR tax_type.tax_type = '00-000-0000-ER_FICA-000')
          GROUP           BY
            tax.tax_type_id,
            tax_type.tax_type,
            ISNULL(tax.country,''),
            CASE
              WHEN tax_type.is_fed = 1 THEN
                ''
              WHEN tax.work_state > '' THEN
                tax.work_state
              ELSE
                tax.[state]
            END,
			ps.eor_employee_id
          UNION ALL
          SELECT          tax.tax_type_id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          0 AS isEmployeeTax,
                          0 AS isSupplemental,
                          ISNULL(tax.country,'') AS country,
                          CASE
                            WHEN tax_type.is_fed = 1 THEN
                              ''
                            WHEN tax.work_state > '' THEN
                              tax.work_state
                            ELSE
                              tax.[state]
                          END AS [state],
                          '00-000-0000' AS geocode,
						  ps.eor_employee_id,
                          ROUND(SUM(CASE
                                      WHEN tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                            OR COALESCE(futacr.rate, 0.00) = 0.00 THEN
                                        tax.amount
                                      ELSE
                                        tax.amount_billed_on * futacr.rate
                                    END), 2) AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            Capspay.Tc_Timecard_Billing_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ----Ticket --2997 - Updated Joins
          ON tax.timecard_header_id = tch.timecard_header_id
             AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN eorEmployeesList emplist on emplist.Eor_Employee_Id=tch.Eor_Employee_Id
		  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     --AND ps.eor_employee_id = @P_Eor_Employee_Id
													 and ps.Eor_Employee_Id=emplist.Eor_Employee_Id
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND CAST(ig.Finalized_Date AS DATE) <= @P_Pay_Date
														                             AND ig.eor_id = @P_Eor_Id
                                                         AND (ig.is_finalized = 1
                                                               OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                   AND tcha.is_negative_adjustment = 1))
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl_type.is_deleted = 0
                                                            AND 1 = CASE
                                                                      WHEN (@V_Client_Type != 'COMMERCIAL'
                                                                             OR @V_Client_Type != 'FEATURE'
                                                                             OR @V_Client_Type != 'EXTRAS')
                                                                           AND cl_type.client_type NOT IN ('COMMERCIAL', 'FEATURE', 'EXTRAS') THEN
                                                                        1
                                                                      ELSE
                                                                        0
                                                                    END
          LEFT OUTER JOIN Capspay.Cl_Client_Billing_Pool billing_pool ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                         AND billing_pool.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client cl2 ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                   AND ig.client_id = cl2.client_id
                                                   AND cl.client_id != cl2.client_id
                                                   AND cl2.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Futa_Credit_Reduction futacr ON futacr.[state] = tax.[state]
                                                                     AND futacr.[year] = YEAR(ig.pay_date)
                                                                     AND futacr.is_deleted = 0
          WHERE           tax.is_deleted = 0
                          AND tax_type.is_fed = 1
                          AND (tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                OR tax_type.tax_type = '00-000-0000-ER_FICA-000')
                          AND ((COALESCE(@V_Client_Billing_Pool_Id, 0) = 0
                                AND cl.client_id = @V_Client_Id)
                                OR (@V_Client_Billing_Pool_Id = billing_pool.client_billing_pool_id))
          GROUP           BY
            tax.tax_type_id,
            CASE
              WHEN tax_type.is_fed = 1 THEN
                ''
              WHEN tax.work_state > '' THEN
                tax.work_state
              ELSE
                tax.state
            END,
            tax_type.tax_type,
            ISNULL(tax.country,''),
			ps.eor_employee_id
          UNION ALL
          SELECT          tax.tax_type_id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          0 AS isEmployeeTax,
                          0 AS isSupplemental,
                          ISNULL(tax.country,'') AS country,
                          CASE
                            WHEN tax_type.is_fed = 1 THEN
                              ''
                            WHEN tax.work_state > '' THEN
                              tax.work_state
                            ELSE
                              tax.state
                          END AS state,
                          --tax.state,
                          '00-000-0000' AS geocode,
						  ps.eor_employee_id,
                          CASE
                            WHEN tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                  OR COALESCE(MAX(futacr.rate), 0.00) = 0.00 THEN
                              SUM(tax.amount)
                            ELSE
                              SUM(CONVERT(INT, ROUND(tax.amount_billed_on * futacr.rate, 2)))
                          END AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            Capspay.Tc_Timecard_Billing_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ----Ticket --2997 - Updated Joins
          ON tax.timecard_header_id = tch.timecard_header_id
             AND tch.is_deleted = 0
		  INNER JOIN eorEmployeesList emplist on tch.Eor_Employee_Id=emplist.Eor_Employee_Id
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
													 and ps.Eor_Employee_Id=emplist.Eor_Employee_Id
                                                     AND SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 1, 4) = YEAR(@P_Pay_Date)                                                     
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND CAST(ig.Finalized_Date AS DATE) <= @P_Pay_Date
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
          LEFT OUTER JOIN Capspay.Pr_Futa_Credit_Reduction futacr ON futacr.state = tax.state
                                                                     AND futacr.year = YEAR(ig.pay_date)
                                                                     AND futacr.is_deleted = 0
          WHERE           tax.is_deleted = 0
                          AND tax_type.is_fed = 1
                          AND tax_type.tax_type = '00-000-0000-ER_FUTA-SUP'
          GROUP           BY
            tax.tax_type_id,
            CASE
              WHEN tax_type.is_fed = 1 THEN
                ''
              WHEN tax.work_state > '' THEN
                tax.work_state
              ELSE
                tax.state
            END,
            tax_type.tax_type,
            ISNULL(tax.country,''),
			ps.eor_employee_id
          ORDER           BY
            taxtypeid,
            country,
            state,
            geocode,
            isemployeetax DESC,
            issupplemental
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
