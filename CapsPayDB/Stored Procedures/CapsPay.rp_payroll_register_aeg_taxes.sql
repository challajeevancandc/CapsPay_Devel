SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_payroll_register_aeg_taxes] @P_Invoice_Group BIGINT,
                                                           @P_Ps_Payment    BIGINT,
                                                           @P_Employee      BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns Payroll Register (AEG) Subreport Data for Taxes
      -- Params:     
      --
      -- Test:        exec capspay.rp_payroll_register_aeg_taxes 10732, 333921, 1432576
      --
      -- History:     2/8/2012 - Jack Gaw
      --                  Created SP
      --				4/22/13 - Jack Gaw - Misc changes
      --
      -- --------------------------------------------------------------------------------
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tTaxes') IS NOT NULL
        DROP TABLE #ttaxes

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tresult
        (
           tax_type   VARCHAR(100),
           tax_amount DECIMAL(18, 2),
           sort_order SMALLINT,
		   is_tax_relief        BIT NULL
        )

      CREATE TABLE #ttaxes
        (
           idps_eor_tax    BIGINT,
           idpay_sheet     BIGINT,
           idps_payment    BIGINT,
           idinvoice_group BIGINT,
           ideor_employee  BIGINT,
           tax_type        VARCHAR(100),
           tax_amount      DECIMAL(18, 2),
           sort_order      SMALLINT,
		   is_tax_relief   BIT NULL
        )

      INSERT INTO #ttaxes
                  (idps_eor_tax,
                   idpay_sheet,
                   idps_payment,
                   idinvoice_group,
                   ideor_employee,
                   tax_type,
                   tax_amount,
                   sort_order,
				   is_tax_relief)
      SELECT     tax.ps_eor_tax_id,
                 pay_sheet.pay_sheet_id,
                 payment.ps_payment_id,
                 inv_grp.invoice_group_id,
                 pay_sheet.eor_employee_id,
                 tax_type.description AS tax_type,
                 tax.amount AS tax_amount,
                 tax_type.sort_order,
				 tax.Is_Tax_Relief
      FROM       Capspay.Ps_Eor_Tax tax
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                   AND tch.is_deleted = 0
                                                   AND tax.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet pay_sheet ON pay_sheet.Pay_Sheet_Id = tch.pay_sheet_id
                                                   AND pay_sheet.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON payment.pay_sheet_id = pay_sheet.pay_sheet_id
                                               AND payment.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv_grp.invoice_group_id = pay_sheet.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = pay_sheet.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = tax.tax_type_id
                                                 AND tax_type.is_deleted = 0
      WHERE      @P_Invoice_Group = inv_grp.invoice_group_id
                 AND (@P_Ps_Payment = payment.ps_payment_id
                       OR @P_Ps_Payment = 0
                       OR @P_Ps_Payment IS NULL)
                 AND (@P_Employee = emp.eor_employee_id
                       OR @P_Employee = 0
                       OR @P_Employee IS NULL)
                 --AND tax.is_employee_tax = 1

      INSERT INTO #tresult
                  (tax_type,
                   tax_amount,
                   sort_order,
				   is_tax_relief)
      SELECT tax_type,
             SUM(tax_amount) AS tax_amount,
             sort_order,
			 is_tax_relief
      FROM   #ttaxes
      GROUP  BY
        tax_type,
        sort_order,
		is_tax_relief
      HAVING
        SUM(tax_amount) <> 0

      INSERT INTO #tresult
                  (tax_type,
                   tax_amount)
      SELECT NULL,
             NULL
      WHERE  NOT EXISTS(SELECT 1
                        FROM   #ttaxes)

      SELECT *
      FROM   #tresult
      ORDER  BY
        sort_order,
        tax_type

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tTaxes') IS NOT NULL
        DROP TABLE #ttaxes
  ----------------------------------------------------------------------------------------------------
  END

GO
