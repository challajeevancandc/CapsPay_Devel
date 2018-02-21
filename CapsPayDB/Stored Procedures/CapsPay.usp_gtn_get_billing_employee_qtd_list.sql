SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_qtd_list] @P_Eor_Id           TINYINT,
                                                                   @P_Invoice_Group_Id BIGINT,
                                                                   @P_Eor_Employee_Id  INT,
                                                                   @P_Pay_Date         DATE
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @V_Client_Billing_Pool_Id SMALLINT
      DECLARE @V_Client_Id INT

      BEGIN TRY
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SET @V_Client_Billing_Pool_Id = (SELECT     cl.client_billing_pool_id
                                           FROM       Capspay.Pr_Invoice_Group ig
                                           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                                                              AND ig.invoice_group_id = @P_Invoice_Group_Id)
         -- SET @V_Client_Id = (SELECT ig.client_id
             --                 FROM   Capspay.Pr_Invoice_Group ig
               --               WHERE  ig.invoice_group_id = @P_Invoice_Group_Id)

          SELECT          tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          tax.country AS country,
                          tax.[state] AS state,
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            Capspay.Tc_Timecard_Billing_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tax.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND ((SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 5, 6) BETWEEN '01' AND '03'
                                                           AND DATEPART(QUARTER, @P_Pay_Date) = 1)
                                                           OR (SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 5, 6) BETWEEN '04' AND '06'
                                                               AND DATEPART(QUARTER, @P_Pay_Date) = 2)
                                                           OR (SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 5, 6) BETWEEN '07' AND '09'
                                                               AND DATEPART(QUARTER, @P_Pay_Date) = 3)
                                                           OR (SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 5, 6) BETWEEN '10' AND '12'
                                                               AND DATEPART(QUARTER, @P_Pay_Date) = 4))
                                                     AND ps.pay_date <= @P_Pay_Date
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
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
          WHERE           tax.is_deleted = 0
                          AND ((COALESCE(@V_Client_Billing_Pool_Id, 0) = 0
                                AND cl.client_id = @V_Client_Id)
                                OR (cl.is_wage_base_per_client = 1
                                    AND cl.client_id = @V_Client_Id)
                                OR (@V_Client_Billing_Pool_Id = billing_pool.client_billing_pool_id
                                    AND cl.is_wage_base_per_client = 0))
          GROUP           BY
            tax.tax_type_id,
            tax_type.[description],
            tax_type.tax_type,
            tax.country,
            tax.[state]
          ORDER           BY
            tax.tax_type_id,
            tax_type.[description],
            country,
            [state]
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO
