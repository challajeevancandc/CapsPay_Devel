SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_iq_employee_pay_hist_fed_tax] @p_Eor_Employee_Id INT,
                                                              @p_Pay_Sheet_Id    BIGINT,
                                                              @p_All_chk_Dates   BIT,
                                                              @p_chk_Date_From   DATE,
                                                              @p_chk_Date_To     DATE,
                                                              @p_Tax_Year        INT,
                                                              @p_Quarter         INT
AS
    SPROC:

  BEGIN
      DECLARE @v_Pay_Year_Month_To INT
      DECLARE @v_Pay_Year_Month_From INT

      BEGIN TRY
          IF @p_Quarter = 'YTD'
            BEGIN
                SET @v_Pay_Year_Month_To = (@p_Tax_Year * 100) + 12
                SET @v_Pay_Year_Month_From = (@p_Tax_Year * 100) + 01
            END
          ELSE
            BEGIN
                SET @v_Pay_Year_Month_To = (@p_Tax_Year * 100) + (3 * @p_Quarter)
                SET @v_Pay_Year_Month_From = (@v_Pay_Year_Month_To - 2)
            END

          -- 
          SELECT     SUM(CASE
                           WHEN tt.tax_type LIKE '%-MEDI-%' THEN
                             eor_tax.amount_calculated_on
                           ELSE
                             0
                         END) AS mediGross,
                     SUM(CASE
                           WHEN tt.tax_type LIKE '%-MEDI%' THEN
                             eor_tax.amount
                           ELSE
                             0
                         END) AS mediWh,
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
                         SUM(CASE
                               WHEN tt.tax_type LIKE '%-FICA-%' THEN
                                 eor_tax.amount_calculated_on
                               ELSE
                                 0
                             END)
                     END AS ficaGross,
                     SUM(CASE
                           WHEN tt.tax_type LIKE '%-FICA-%' THEN
                             eor_tax.amount
                           ELSE
                             0
                         END) AS ficaWh,
                     SUM(CASE
                           WHEN tt.tax_type LIKE '%-FIT-%' THEN
                             eor_tax.amount_calculated_on
                           ELSE
                             0
                         END) AS fedGross,
                     SUM(CASE
                           WHEN tt.tax_type LIKE '%-FIT-%' THEN
                             eor_tax.amount
                           ELSE
                             0
                         END) AS fedWh
          FROM       CapsPay.ps_eor_tax eor_tax
          INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.eor_employee_id = @p_Eor_Employee_Id
                                                AND eor_tax.is_deleted = 0
                                                AND ps.is_deleted = 0
                                                AND (@p_Pay_Sheet_Id IS NULL
                                                      OR ps.pay_sheet_id = @p_Pay_Sheet_Id)
                                                AND (1900 > @p_Tax_Year
                                                      OR (eor_tax.pay_year_month BETWEEN @v_Pay_Year_Month_From AND @v_Pay_Year_Month_To))
          INNER JOIN CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          INNER JOIN CapsPay.pr_tax_type tt ON tt.tax_type_id = eor_tax.tax_type_id
                                               AND tt.is_deleted = 0
          WHERE      eor_tax.is_employee_tax = 1
                     AND (@p_All_chk_Dates = 1
                           OR (COALESCE(ps.pay_date, '') >= COALESCE(@p_chk_Date_From, ps.pay_date, '')
                               AND (COALESCE(ps.pay_date, '') <= COALESCE(@p_chk_Date_To, ps.pay_date, ''))))
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
