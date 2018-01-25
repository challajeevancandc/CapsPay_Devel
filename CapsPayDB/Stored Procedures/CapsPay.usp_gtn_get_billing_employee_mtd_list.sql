SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_employee_mtd_list] @P_Eor_Id           TINYINT,
                                                                   @P_Invoice_Group_Id BIGINT,
                                                                   @P_Eor_Employee_Id  INT,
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
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SET @V_Client_Billing_Pool_Id = (SELECT     cl.client_billing_pool_id
                                           FROM       Capspay.Pr_Invoice_Group ig
                                           INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                                                              AND ig.invoice_group_id = @P_Invoice_Group_Id);

          SELECT          tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          tax.country,
                          tax.[state],
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_billed_on) AS calculatedOn,
                          SUM(isnull(tax.taxable_amount, tax.amount_billed_on)) AS taxable
          FROM            Capspay.Tc_Timecard_Billing_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tax.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND YEAR(ps.pay_date) = YEAR(@P_Pay_Date)
                                                     AND MONTH(ps.pay_date) = MONTH(@P_Pay_Date)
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
            [state];
      END Try

      BEGIN Catch
          THROW;
      END Catch;
  END;





GO
