SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_mtd_local_tax_limit_list] @P_Eor_Employee_Id  INT,
                                                                               @P_Invoice_Group_Id BIGINT,
                                                                               @P_Pay_Date         DATE,
                                                                               @P_Eor_Id           TINYINT
AS
  BEGIN
      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      SELECT *
      INTO   #tmp_gross_lines
      FROM   Capspay.Vw_Gross_Lines
      WHERE  invoice_group_id = @P_Invoice_Group_Id
             AND is_deleted = 0

      CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
        ON #tmp_gross_lines(pay_sheet_id, location_id)

      SELECT          tax_type.tax_type AS localTaxCode,
                      tax_type.[description] AS localTaxDesc,
                      tax_limits.tax_limit_amount taxLimit,
                      city_tax_type.tax_type AS cityTaxCode,
                      city_tax_type.[description] AS cityTaxDesc,
                      tax_limits.city_tax_rates AS cityTaxAmount,
                      SUM(tcg.pay_amount) AS mtdWages
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tcg.pay_sheet_id = ps.pay_sheet_id
                                                 AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                 AND YEAR(ps.pay_date) = YEAR(@P_Pay_Date)
                                                 AND MONTH(ps.pay_date) = MONTH(@P_Pay_Date)
                                                 AND ps.pay_date <= @P_Pay_Date
                                                 AND ps.is_deleted = 0
      INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ig.eor_id = @P_Eor_Id
                                                     AND ig.is_deleted = 0
      INNER JOIN      Capspay.Pr_Tax_Limits tax_limits ON tcg.location_id = tax_limits.location_id
                                                          AND tax_limits.is_deleted = 0
                                                          AND tax_limits.tax_limit_frequency = 'Monthly'
      INNER JOIN      Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = tax_limits.tax_type_id
                                                      AND tax_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Tax_Type city_tax_type ON city_tax_type.tax_type_id = tax_limits.city_tax_type_id
      WHERE           tcg.is_deleted = 0
                      AND (ig.is_finalized = 1
                            OR ig.invoice_group_id = @P_Invoice_Group_Id)
      GROUP           BY
        tax_type.tax_type,
        tax_type.description,
        tax_limits.tax_limit_amount,
        city_tax_type.tax_type,
        city_tax_type.[description],
        tax_limits.city_tax_rates
  END

Go 
