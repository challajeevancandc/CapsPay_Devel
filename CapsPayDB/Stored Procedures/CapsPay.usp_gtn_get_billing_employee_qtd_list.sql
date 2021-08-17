SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_qtd_list] @P_Eor_Id           TINYINT,
                                                                   @P_Invoice_Group_Id BIGINT,
                                                                   @P_Pay_Date         DATE
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @V_Client_Billing_Pool_Id SMALLINT
      DECLARE @V_Client_Id INT

      BEGIN Try
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SET @V_Client_Billing_Pool_Id = (SELECT     cl.client_billing_pool_id
                                           FROM       Capspay.Pr_Invoice_Group ig
                                           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                                                              AND ig.invoice_group_id = @P_Invoice_Group_Id)
		  ;with empList
		  AS
		  (Select eor_employee_id
		   From CapsPay.Ps_Pay_Sheet ps
		   Where ps.Invoice_Group_Id=@P_Invoice_Group_Id
		   AND ps.is_deleted=0)

          SELECT          empList.Eor_Employee_Id as eorEmployeeId,
						  tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          tax.country AS country,
                          tax.[state] AS state,
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(COALESCE(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            empList
		  INNER JOIN CapsPay.Ps_Pay_Sheet ps on ps.Eor_Employee_Id=empList.Eor_Employee_Id
													AND ps.is_deleted = 0		
													AND ps.pay_date <= @P_Pay_Date
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND ((SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 5, 6) BETWEEN '01' AND '03'
                                                           AND DATEPART(Quarter, @P_Pay_Date) = 1)
                                                           OR (SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 5, 6) BETWEEN '04' AND '06'
                                                               AND DATEPART(Quarter, @P_Pay_Date) = 2)
                                                           OR (SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 5, 6) BETWEEN '07' AND '09'
                                                               AND DATEPART(Quarter, @P_Pay_Date) = 3)
                                                           OR (SUBSTRING(CAST(ps.pay_year_month AS VARCHAR), 5, 6) BETWEEN '10' AND '12'
                                                               AND DATEPART(Quarter, @P_Pay_Date) = 4))
                                                            AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Billing_Tax tax ON tax.timecard_header_id = tch.timecard_header_id and tax.Is_Deleted=0
		  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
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
            empList.Eor_Employee_Id,
			tax.tax_type_id,
            tax_type.[description],
            tax_type.tax_type,
            tax.country,
            tax.[state]
          ORDER           BY
		    empList.Eor_Employee_Id,
            tax.tax_type_id,
            tax_type.[description],
            country,
            [state]
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
