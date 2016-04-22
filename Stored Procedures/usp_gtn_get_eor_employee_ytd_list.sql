DROP PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_ytd_list]
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_ytd_list] @P_Eor_Id          TINYINT,
                                                          @P_Invoice_Group_Id BIGINT,
                                                          @P_Eor_Employee_Id  INT,
                                                          @P_Pay_Date       DATE
AS

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Client_Id INT
      DECLARE @V_Client_BillIng_Pool_Id SMALLINT
      DECLARE @V_Client_Type VARCHAR(20);
      DECLARE @V_Pay_Date DATE

      BEGIN Try
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

              SELECT     @V_Client_Id = ig.Client_Id,
                         @V_Client_BillIng_Pool_Id = cl.Client_Billing_Pool_Id
              FROM       CapsPay.Pr_Invoice_Group ig
              INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
                                         AND ig.Invoice_Group_Id = @P_Invoice_Group_Id

          -- Check for actual pay date for w2 adjustment 
          SELECT     @V_Pay_Date = COALESCE(MAX(sheet1.pay_date), @P_Pay_Date)
          FROM       CapsPay.Ps_Pay_Sheet sheet1
          INNER JOIN CapsPay.Tc_Timecard_Header tch1 ON tch1.Pay_Sheet_Id = sheet1.Pay_Sheet_Id AND tch1.Is_deleted = 0
          INNER JOIN(SELECT     MAX(tch.Timecard_Header_Adjusted_From_Id) AS Timecard_Header_Adjusted_From_Id
                     FROM       CapsPay.Tc_Timecard_Header tch 
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                      AND sheet.Is_deleted = 0
                     WHERE      sheet.Invoice_Group_Id = @P_Invoice_Group_Id) cur ON cur.Timecard_Header_Adjusted_From_Id = tch1.Timecard_Header_Id
          WHERE      sheet1.Is_deleted = 0

          -- If null and not w2 adjustment, use current pay date
          IF @V_Pay_Date IS NULL
              OR YEAR(@V_Pay_Date) = YEAR(GETDATE())
            SET @V_Pay_Date = @P_Pay_Date;

          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

              SELECT     @V_Client_Id = ig.Client_Id,
                         @V_Client_BillIng_Pool_Id = cl.Client_Billing_Pool_Id,
                         @V_Client_Type = cl_type.client_type
              FROM       CapsPay.Pr_Invoice_Group ig
              INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
                                         AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
		    LEFT OUTER JOIN CapsPay.Cl_Client_Type cl_type ON cl_type.Client_Type_Id = cl.Client_Type_Id AND cl_type.Is_Deleted=0;

          SELECT          tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          tax.is_employee_tax AS isEmployeeTax,
                          tax.is_supplemental_pay AS isSupplemental,
                          tax.country AS country,
                          tax.[state] AS state,
                          tax.geocode AS geocode,
                          SUM(tax.amount) AS amount,
                          SUM(tax.Amount_Calculated_On) AS calculatedOn,
                          SUM(tax.Taxable_Amount) AS taxable
          FROM            CapsPay.Ps_Eor_Tax tax
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted=0
          INNER JOIN      CapsPay.Ps_Pay_Sheet ps  ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                           AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                                                           AND ps.Pay_Year = YEAR(@P_Pay_Date)
                                                           AND ps.pay_date <= @P_Pay_Date
                                                           AND ps.Is_deleted = 0
          INNER JOIN      CapsPay.Pr_Invoice_Group ig  ON ps.invoice_group_id = ig.invoice_group_id
                                                                AND ig.eor_id = @P_Eor_Id
                                                                AND (ig.is_finalized = 1
                                                                      OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                          AND tax.Taxable_Amount < 0.00))
                                                                AND ig.Is_deleted = 0
          INNER JOIN      CapsPay.Cl_Client cl  ON ig.client_id = cl.client_id
                                                        AND cl.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Cl_Client_Billing_Pool billing_pool  ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                       AND billing_pool.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Cl_Client cl2  ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                         AND ig.client_id = cl2.client_id
                                                         AND cl.client_id != cl2.client_id
                                                         AND cl2.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Pr_Tax_Type tax_type  ON tax.Tax_Type_Id = tax_type.Tax_Type_Id
                                                          AND tax_type.Is_deleted = 0
          WHERE           tax.Is_deleted = 0
                          AND tax_type.tax_type != '00-000-0000-ER_FUTA-000'
                          AND tax_type.tax_type != '00-000-0000-ER_FUTA-SUP'
                          AND tax_type.tax_type != '00-000-0000-ER_FICA-000'
          GROUP           BY
            tax.tax_type_id,
            tax_type.tax_type,
            tax.is_employee_tax,
            tax.is_supplemental_pay,
            tax.country,
            tax.[State],
            tax.geocode
          UNION ALL
          SELECT          tax.tax_type_id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          0 AS isEmployeeTax,
                          0 AS isSupplemental,
                          tax.country,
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
                          ROUND(SUM(CASE
                            WHEN tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                  OR COALESCE(futacr.rate, 0.00) = 0.00 THEN
                              tax.amount
                            ELSE
                              tax.Amount_Billed_On * futacr.rate
                          END),2) AS amount,
                          SUM(tax.Amount_Billed_On) AS calculatedOn,
                          SUM(COALESCE(tax.Taxable_Amount, tax.Amount_Billed_On)) AS taxable
          FROM            CapsPay.Tc_Timecard_Billing_Tax tax 
          INNER JOIN      CapsPay.Tc_Timecard_Header tch  ----Ticket --2997 - Updated Joins
          ON tax.timecard_header_id = tch.timecard_header_id
             AND tch.Is_deleted = 0
	     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Adjustment_Id=tch.Timecard_Header_Id AND tcha.Is_Deleted=0
          INNER JOIN      CapsPay.Ps_Pay_Sheet ps  ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                           AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                           AND ps.Pay_Year = YEAR(@P_Pay_Date)
                                                           AND ps.pay_date <= @P_Pay_Date
                                                           AND ps.Is_deleted = 0
          INNER JOIN      CapsPay.Pr_Invoice_Group ig  ON ps.invoice_group_id = ig.invoice_group_id
                                                                AND ig.eor_id = @P_Eor_Id
                                                                AND (ig.is_finalized = 1
                                                                      OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                          AND tcha.is_negative_adjustment = 1))
                                                                AND ig.Is_deleted = 0
          INNER JOIN      CapsPay.Cl_Client cl  ON ig.client_id = cl.client_id
                                                        AND cl.Is_deleted = 0
		LEFT OUTER JOIN CapsPay.Cl_Client_Type cl_type ON cl_type.Client_Type_Id = cl.Client_Type_Id AND cl_type.Is_Deleted=0
                                                        AND 1 = CASE
                                                                  WHEN (@V_Client_Type = 'COMMERCIAL'
                                                                         OR @V_Client_Type = 'FEATURE'
                                                                         OR @V_Client_Type = 'EXTRAS')
                                                                       AND cl_type.client_type IN ('COMMERCIAL', 'FEATURE', 'EXTRAS') THEN
                                                                    1
                                                                  ELSE
                                                                    0
                                                                END
          LEFT OUTER JOIN CapsPay.Cl_Client_Billing_Pool billing_pool  ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                       AND billing_pool.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Cl_Client cl2  ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                         AND ig.client_id = cl2.client_id
                                                         AND cl.client_id != cl2.client_id
                                                         AND cl2.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Pr_Tax_Type tax_type  ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Pr_Futa_Credit_Reduction futacr  ON futacr.[State] = tax.[State]
                                                                           AND futacr.[year] = YEAR(ig.pay_date)
                                                                           AND futacr.Is_deleted = 0
          WHERE           tax.Is_deleted = 0
                          AND tax_type.is_fed = 1
                          AND (tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                OR tax_type.tax_type = '00-000-0000-ER_FICA-000')
          GROUP           BY
				      tax.tax_type_id,
                          tax_type.tax_type,
                          tax.country,
                          CASE
                            WHEN tax_type.is_fed = 1 THEN
                              ''
                            WHEN tax.work_state > '' THEN
                              tax.work_state
                            ELSE
                              tax.[state]
                          END
          UNION ALL
          SELECT          tax.tax_type_id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          0 AS isEmployeeTax,
                          0 AS isSupplemental,
                          tax.country,
                          CASE
                            WHEN tax_type.is_fed = 1 THEN
                              ''
                            WHEN tax.work_state > '' THEN
                              tax.work_state
                            ELSE
                              tax.[state]
                          END AS [state],
                          '00-000-0000' AS geocode,
                          ROUND(SUM(CASE
                            WHEN tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                  OR COALESCE(futacr.rate, 0.00) = 0.00 THEN
                              tax.amount
                            ELSE
                              tax.amount_billed_on * futacr.rate
                          END), 2) AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            CapsPay.Tc_Timecard_Billing_Tax tax 
          INNER JOIN      CapsPay.Tc_Timecard_Header tch  ----Ticket --2997 - Updated Joins
          ON tax.timecard_header_id = tch.timecard_header_id
             AND tch.Is_deleted = 0
	     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Adjustment_Id=tch.Timecard_Header_Id AND tcha.Is_Deleted=0
          INNER JOIN      CapsPay.Ps_Pay_Sheet ps  ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                           AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                           AND ps.Pay_Year = YEAR(@P_Pay_Date)
                                                           AND ps.pay_date <= @P_Pay_Date
                                                           AND ps.Is_deleted = 0
          INNER JOIN      CapsPay.Pr_Invoice_Group ig  ON ps.invoice_group_id = ig.invoice_group_id
                                                                AND ig.eor_id = @P_Eor_Id
                                                                AND (ig.is_finalized = 1
                                                                      OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                          AND tcha.is_negative_adjustment = 1))
                                                                AND ig.Is_deleted = 0
          INNER JOIN      CapsPay.Cl_Client cl  ON ig.client_id = cl.client_id
                                                        AND cl.Is_deleted = 0
	     LEFT OUTER JOIN CapsPay.Cl_Client_Type cl_type ON cl_type.Client_Type_Id = cl.Client_Type_Id AND cl_type.Is_Deleted=0
                                                        AND 1 = CASE
                                                                  WHEN (@V_Client_Type != 'COMMERCIAL'
                                                                         OR @V_Client_Type != 'FEATURE'
                                                                         OR @V_Client_Type != 'EXTRAS')
                                                                       AND cl_type.client_type NOT IN ('COMMERCIAL', 'FEATURE', 'EXTRAS') THEN
                                                                    1
                                                                  ELSE
                                                                    0
                                                                END
          LEFT OUTER JOIN CapsPay.Cl_Client_Billing_Pool billing_pool  ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                       AND billing_pool.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Cl_Client cl2  ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                         AND ig.client_id = cl2.client_id
                                                         AND cl.client_id != cl2.client_id
                                                         AND cl2.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Pr_Tax_Type tax_type  ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Pr_Futa_Credit_Reduction futacr  ON futacr.[state] = tax.[state]
                                                                           AND futacr.[year] = YEAR(ig.pay_date)
                                                                           AND futacr.Is_deleted = 0
          WHERE           tax.Is_deleted = 0
                          AND tax_type.is_fed = 1
                          AND (tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                OR tax_type.tax_type = '00-000-0000-ER_FICA-000')
                          AND ((COALESCE(@V_Client_BillIng_Pool_Id, 0) = 0
                                AND cl.client_id = @V_Client_Id)
                                OR (@V_Client_BillIng_Pool_Id = billing_pool.client_billing_pool_id))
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
            tax.country
          UNION ALL
          SELECT          tax.tax_type_id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          0 AS isEmployeeTax,
                          0 AS isSupplemental,
                          tax.country,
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
                          CASE
                            WHEN tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                  OR COALESCE(MAX(futacr.rate), 0.00) = 0.00 THEN
                              SUM(tax.amount)
                            ELSE
                              SUM(CONVERT(INT, ROUND(tax.amount_billed_on * futacr.rate, 2)))
                          END AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            CapsPay.Tc_Timecard_Billing_Tax tax 
          INNER JOIN      CapsPay.tc_TimeCard_Header tch  ----Ticket --2997 - Updated Joins
          ON tax.timecard_header_id = tch.timecard_header_id
             AND tch.Is_deleted = 0
	     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Adjustment_Id=tch.Timecard_Header_Id AND tcha.Is_Deleted=0
          INNER JOIN      CapsPay.ps_Pay_Sheet ps  ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                           AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                           AND SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 1, 4) = YEAR(@P_Pay_Date)
                                                           AND ps.pay_date <= @P_Pay_Date
                                                           AND ps.Is_deleted = 0
          INNER JOIN      CapsPay.Pr_Invoice_Group ig  ON ps.invoice_group_id = ig.invoice_group_id
                                                                AND ig.eor_id = @P_Eor_Id
                                                                AND (ig.is_finalized = 1
                                                                      OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                                                          AND tcha.is_negative_adjustment = 1))
                                                                AND ig.Is_deleted = 0
          INNER JOIN      CapsPay.Cl_Client cl  ON ig.client_id = cl.client_id
                                                        AND cl.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Cl_Client_Billing_Pool billing_pool  ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                       AND billing_pool.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Cl_Client cl2  ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                         AND ig.client_id = cl2.client_id
                                                         AND cl.client_id != cl2.client_id
                                                         AND cl2.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Pr_Tax_Type tax_type  ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.Is_deleted = 0
          LEFT OUTER JOIN CapsPay.Pr_Futa_Credit_Reduction futacr  ON futacr.state = tax.state
                                                                           AND futacr.year = YEAR(ig.pay_date)
                                                                           AND futacr.Is_deleted = 0
          WHERE           tax.Is_deleted = 0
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
            tax.country
          ORDER           BY
            taxTypeId,
            country,
            state,
            geocode,
            isemployeetax DESC,
            issupplemental
      END Try

      BEGIN CATCH
      THROW;
      END Catch
  END 
