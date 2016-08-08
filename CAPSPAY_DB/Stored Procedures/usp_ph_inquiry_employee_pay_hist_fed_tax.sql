SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_fed_tax] @P_Eor_Employee_Id INT,
                                                                      @P_Pay_Sheet_Id    BIGINT,
                                                                      @P_All_Chk_Dates   BIT,
                                                                      @P_Chk_Date_From   DATE,
                                                                      @P_Chk_Date_To     DATE,
                                                                      @P_Tax_Year        INT,
                                                                      @P_Quarter         INT-- 1 Q1, -- 2 Q2, -- 3 Q3, --4 Q4, --5 YTD
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @V_Pay_Year_Month_To INT
      DECLARE @V_Pay_Year_Month_From INT

      BEGIN Try
          IF @P_Quarter = 5
            BEGIN
                SET @V_Pay_Year_Month_To = (@P_Tax_Year * 100) + 12
                SET @V_Pay_Year_Month_From = (@P_Tax_Year * 100) + 01
            END
          ELSE
            BEGIN
                SET @V_Pay_Year_Month_To = (@P_Tax_Year * 100) + (3 * @P_Quarter)
                SET @V_Pay_Year_Month_From = (@V_Pay_Year_Month_To - 2)
            END

          SELECT *,
                 isnull(mediwhamount, 0)
                 + isnull(ficawhamount, 0)
                 + isnull(federalwhamount, 0) AS totalFederal
          FROM   (SELECT     isnull(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-FIT-%' THEN
                                            eor_tax.amount_calculated_on
                                          ELSE
                                            0
                                        END), 0) AS federalTaxableAmount,
                             isnull(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-FIT-%' THEN
                                            eor_tax.amount
                                          ELSE
                                            0
                                        END), 0) AS federalWHAmount,
                             CASE
                               WHEN(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-FICA-%' THEN
                                            eor_tax.amount_calculated_on
                                          ELSE
                                            0
                                        END)) > 116995
                                   AND (SUM(CASE
                                              WHEN tt.tax_type LIKE '%-FICA-%' THEN
                                                eor_tax.amount_calculated_on
                                              ELSE
                                                0
                                            END)) < 117005 THEN
                                 117000.00
                               ELSE
                                 isnull(SUM(CASE
                                              WHEN tt.tax_type LIKE '%-FICA-%' THEN
                                                eor_tax.amount_calculated_on
                                              ELSE
                                                0
                                            END), 0)
                             END AS ficaTaxableAmount,
                             isnull(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-FICA-%' THEN
                                            eor_tax.amount
                                          ELSE
                                            0
                                        END), 0) AS ficaWHAmount,
                             isnull(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-MEDI-%' AND ISNULL(tt.tax_type,'') NOT LIKE '%-MEDI2%' THEN
                                            eor_tax.amount_calculated_on
                                          ELSE
                                            0
                                        END), 0) AS mediTaxableAmount,
                             isnull(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-MEDI-%' AND ISNULL(tt.tax_type,'') NOT LIKE '%-MEDI2%' THEN
                                            eor_tax.amount
                                          ELSE
                                            0
                                        END), 0) AS mediWHAmount,
                             isnull(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-MEDI2%' THEN
                                            eor_tax.amount_calculated_on
                                          ELSE
                                            0
                                        END), 0) AS medi2TaxableAmount,
                             isnull(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-MEDI2%' THEN
                                            eor_tax.amount
                                          ELSE
                                            0
                                        END), 0) AS medi2WHAmount
                  FROM       Capspay.Ps_Eor_Tax eor_tax
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                        AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                        AND eor_tax.is_deleted = 0
                                                        AND ps.is_deleted = 0
                                                        AND (@P_Pay_Sheet_Id IS NULL
                                                              OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
                                                        AND (1900 > @P_Tax_Year
                                                              OR @P_Tax_Year IS NULL
                                                              OR (eor_tax.pay_year_month BETWEEN @V_Pay_Year_Month_From AND @V_Pay_Year_Month_To))
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                            AND ig.is_checks_printed = 1
                  INNER JOIN Capspay.Pr_Tax_Type tt ON tt.tax_type_id = eor_tax.tax_type_id
                                                       AND tt.is_deleted = 0
                  WHERE      eor_tax.is_employee_tax = 1
                             AND (@P_All_Chk_Dates = 1
                                   OR (ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))) AS a
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
