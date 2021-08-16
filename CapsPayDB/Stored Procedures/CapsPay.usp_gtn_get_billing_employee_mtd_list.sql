SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_mtd_list] @P_Eor_Id           TINYINT,
                                                                   @P_Invoice_Group_Id BIGINT,
                                                                   @P_Pay_Date         DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Client_Billing_Pool_Id BIGINT;
      DECLARE @V_Client_Id BIGINT;

      BEGIN Try
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SET @V_Client_Billing_Pool_Id = (SELECT     cl.client_billing_pool_id
                                           FROM       Capspay.Pr_Invoice_Group ig
                                           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                                                              AND ig.invoice_group_id = @P_Invoice_Group_Id);

          ;WITH empList
		  AS
		  (Select distinct ps.Eor_Employee_Id
		   From CapsPay.Ps_Pay_Sheet ps
		   Where ps.Invoice_Group_Id=@P_Invoice_Group_Id
		   AND ps.Is_Deleted=0)

		  SELECT          empList.Eor_Employee_Id as eorEmployeeId,
						  tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          tax.country,
                          tax.[state],
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(isnull(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            empList
		  INNER JOIN CapsPay.Ps_Pay_Sheet ps on empList.eor_employee_id=ps.Eor_Employee_Id and ps.Is_Deleted=0
                                                     AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
                                                     AND YEAR(ps.pay_date) = YEAR(@P_Pay_Date)
                                                     AND MONTH(ps.pay_date) = MONTH(@P_Pay_Date)
                                                     AND ps.pay_date <= @P_Pay_Date
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                            AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Billing_Tax tax on tax.timecard_header_id = tch.timecard_header_id and tax.Is_Deleted=0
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
            [state];
      END Try

      BEGIN Catch
          THROW;
      END Catch;
  END;

GO
