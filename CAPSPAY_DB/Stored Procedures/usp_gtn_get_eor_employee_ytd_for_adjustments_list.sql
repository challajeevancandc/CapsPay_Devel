DROP PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_ytd_for_adjustments_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_ytd_for_adjustments_list] @P_Eor_Id           TINYINT,
                                                                               @P_Invoice_Group_Id BIGINT,
                                                                               @P_Eor_Employee_Id  INT,
                                                                               @P_Pay_Date         DATE
AS
  BEGIN
      DECLARE @V_Client_Id INT
      DECLARE @V_Client_Billing_Pool_Id SMALLINT

      BEGIN Try
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          -- 
          -- >>> All EOR Taxes except FUTA related <<<
          -- 
          SELECT     @V_Client_Id = ig.client_id,
                     @V_Client_Billing_Pool_Id = cl.client_billing_pool_id
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id

          SELECT          eor_tax.Tax_Type_Id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          eor_tax.is_employee_tax AS isEmployeeTax,
                          eor_tax.country,
                          eor_tax.state,
                          eor_tax.geocode,
                          SUM(eor_tax.amount) AS amount,
                          SUM(eor_tax.Amount_Calculated_On) AS calculatedOn,
                          SUM(eor_tax.Taxable_Amount) AS taxable
          FROM            Capspay.Ps_Eor_Tax eor_tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND ps.pay_date <= @P_Pay_Date
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND ig.is_finalized = 1
                                                         AND ig.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          WHERE           eor_tax.is_deleted = 0
                          AND tax_type.tax_type != '00-000-0000-ER_FUTA-000'
                          AND tax_type.tax_type != '00-000-0000-ER_FUTA-SUP'
          GROUP           BY
            eor_tax.tax_type_id,
            tax_type.[description],
            tax_type.tax_type,
            eor_tax.is_employee_tax,
            eor_tax.country,
            eor_tax.[state],
            eor_tax.geocode
          UNION ALL
          -- 
          -- >>> All FUTA related taxes from Billing <<<
          -- 
          SELECT          tcb_tax.tax_type_id AS idTaxType,
                          tax_type.tax_type AS taxType,
                          0 AS isEmployeeTax,
                          tcb_tax.country,
                          iif(tax_type.is_fed = 1, '', iif(tcb_tax.work_state > '', tcb_tax.work_state, tcb_tax.[state])) AS [state],
                          '00-000-0000' AS geocode,
                          ROUND(SUM(iif(tax_type.tax_type = '00-000-0000-ER_FUTA-000'
                                         OR isnull(futa_credit_red.rate, 0.00) = 0.00, tcb_tax.amount, tcb_tax.Amount_Billed_On * futa_credit_red.rate)), 2) AS amount,
                          SUM(tcb_tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tcb_tax.taxable_amount, tcb_tax.amount_billed_on)) AS taxable
          FROM            Capspay.Tc_Timecard_Billing_Tax tcb_tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcb_tax.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND ps.pay_date <= @P_Pay_Date
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND ig.is_finalized = 1
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Billing_Pool billing_pool ON cl.client_billing_pool_id = billing_pool.client_billing_pool_id
                                                                         AND billing_pool.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client cl2 ON billing_pool.client_billing_pool_id = cl2.client_billing_pool_id
                                                   AND ig.client_id = cl2.client_id
                                                   AND cl.client_id != cl2.client_id
                                                   AND cl2.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tcb_tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Futa_Credit_Reduction futa_credit_red ON futa_credit_red.[state] = tcb_tax.[state]
                                                                              AND futa_credit_red.[year] = YEAR(ig.pay_date)
                                                                              AND futa_credit_red.is_deleted = 0
          WHERE           tcb_tax.is_deleted = 0
                          AND ((tax_type.tax_type = '00-000-0000-ER_FUTA-000')
                                OR (tax_type.tax_type = '00-000-0000-ER_FUTA-SUP'))
                          AND ((@V_Client_Billing_Pool_Id IS NULL
                                AND cl.Client_Id = @V_Client_Id)
                                OR (@V_Client_Billing_Pool_Id = billing_pool.Client_Billing_Pool_Id))
          GROUP           BY
            tcb_tax.tax_type_id,
            iif(tax_type.is_fed = 1, '', iif(tcb_tax.work_state > '', tcb_tax.work_state, tcb_tax.[state])),
            tax_type.tax_type,
            tcb_tax.country
          ORDER           BY
            idtaxtype,
            country,
            state,
            geocode,
            isemployeetax DESC
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
