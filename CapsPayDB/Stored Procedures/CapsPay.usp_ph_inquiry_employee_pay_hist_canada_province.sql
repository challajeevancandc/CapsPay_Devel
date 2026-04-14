-- CPY-3934: Stored Procedure for Canadian Provincial Taxes in Payroll History
-- This procedure retrieves Canadian Provincial taxes (similar to U.S. State taxes)

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_canada_province]
    @P_Eor_Employee_Id INT,
    @P_Pay_Sheet_Id    BIGINT,
    @P_All_Chk_Dates   BIT,
    @P_CheckNumber     INT,
    @P_Chk_Date_From   DATE,
    @P_Chk_Date_To     DATE,
    @P_Tax_Year        INT,
    @P_Quarter         INT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
      DECLARE @V_Pay_Year_Month_To INT
      DECLARE @V_Pay_Year_Month_From INT

      BEGIN TRY
          IF @P_Quarter = 5
            BEGIN
                SET @V_Pay_Year_Month_To = (@P_Tax_Year * 100) + 12
                SET @V_Pay_Year_Month_From = (@P_Tax_Year * 100) + 01
            END
          ELSE
            BEGIN
                SET @V_Pay_Year_Month_To = (@P_Tax_Year * 100) + (3 * @P_Quarter)
                SET @V_Pay_Year_Month_From = @V_Pay_Year_Month_To - 2
            END

          -- Add a totals row
          SELECT
                 'Totals' AS province,
                 '' AS taxType,
                 'Total for all provinces' AS provinceDescription,
                 SUM(CASE
                       WHEN tax_type.is_employer = 0
                            AND tax_type.country = 'CA'
                            AND tax_type.tax_type LIKE '%-PIT-%' THEN
                         eor_tax.amount_calculated_on
                       ELSE
                         0
                     END) AS provinceTaxableGross,
                 SUM(CASE
                       WHEN tax_type.is_employer = 0
                            AND tax_type.country = 'CA'
                            AND tax_type.tax_type LIKE '%-PIT-%' THEN
                         eor_tax.amount
                       ELSE
                         0
                     END) AS provinceWH,
                 SUM(CASE
                       WHEN tax_type.is_employer = 0
                            AND tax_type.country = 'CA'
                            AND tax_type.tax_type LIKE '%-PIT-%' THEN
                         eor_tax.amount
                       ELSE
                         0
                     END) AS provinceTaxTotal
          FROM   Capspay.Ps_Eor_Tax eor_tax
          INNER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                     AND tax_type.country = 'CA'
                                                     AND tax_type.tax_type LIKE '%-PIT-%'
                                                     AND tax_type.is_deleted = 0
                                                     AND (1900 > @P_Tax_Year
                                                           OR @P_Tax_Year IS NULL
                                                           OR (eor_tax.pay_year_month BETWEEN @V_Pay_Year_Month_From AND @V_Pay_Year_Month_To))
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND (@P_Eor_Employee_Id IS NULL
                                                      OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                AND ps.is_deleted = 0
                                                AND (@P_Pay_Sheet_Id IS NULL
                                                      OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          WHERE  eor_tax.is_deleted = 0
                 AND (@P_All_Chk_Dates = 1
                       OR (ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                 AND (@P_CheckNumber IS NULL
                       OR ps.check_number = @P_CheckNumber)
          HAVING SUM(eor_tax.amount) != 0

           UNION ALL

          SELECT
                 tax_type.[state] AS province,
                 tax_type.tax_type AS taxType,
                 tax_type.[description] AS provinceDescription,
                 SUM(CASE
                       WHEN tax_type.is_employer = 0
                            AND tax_type.country = 'CA'
                            AND tax_type.tax_type LIKE '%-PIT-%' THEN
                         eor_tax.amount_calculated_on
                       ELSE
                         0
                     END) AS provinceTaxableGross,
                 SUM(CASE
                       WHEN tax_type.is_employer = 0
                            AND tax_type.country = 'CA'
                            AND tax_type.tax_type LIKE '%-PIT-%' THEN
                         eor_tax.amount
                       ELSE
                         0
                     END) AS provinceWH,
                 SUM(CASE
                       WHEN tax_type.is_employer = 0
                            AND tax_type.country = 'CA'
                            AND tax_type.tax_type LIKE '%-PIT-%' THEN
                         eor_tax.amount
                       ELSE
                         0
                     END) AS provinceTaxTotal
          FROM   Capspay.Ps_Eor_Tax eor_tax
          INNER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                     AND tax_type.country = 'CA'
                                                     AND tax_type.tax_type LIKE '%-PIT-%'
                                                     AND tax_type.is_deleted = 0
                                                     AND (1900 > @P_Tax_Year
                                                           OR @P_Tax_Year IS NULL
                                                           OR (eor_tax.pay_year_month BETWEEN @V_Pay_Year_Month_From AND @V_Pay_Year_Month_To))
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND (@P_Eor_Employee_Id IS NULL
                                                      OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                AND ps.is_deleted = 0
                                                AND (@P_Pay_Sheet_Id IS NULL
                                                      OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          WHERE  eor_tax.is_deleted = 0
                 AND (@P_All_Chk_Dates = 1
                       OR (ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                 AND (@P_CheckNumber IS NULL
                       OR ps.check_number = @P_CheckNumber)
          GROUP BY tax_type.[state], tax_type.tax_type, tax_type.[description]
          HAVING SUM(eor_tax.amount) != 0  -- Only return provinces with actual tax amounts

      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO