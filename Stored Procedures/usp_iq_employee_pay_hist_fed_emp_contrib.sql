DROP PROCEDURE [CapsPay].[usp_iq_employee_pay_hist_fed_emp_contrib]

GO

CREATE PROCEDURE [CapsPay].[usp_iq_employee_pay_hist_fed_emp_contrib] @p_Eor_Employee_Id INT,
                                                                      @p_Pay_Sheet_Id    BIGINT,
                                                                      @p_All_chk_Dates   BIT,
                                                                      @p_chk_Date_From   DATE,
                                                                      @p_chk_Date_To     DATE,
                                                                      @p_Tax_Year        INT,
                                                                      @p_Quarter         INT
AS
    SPROC:

  BEGIN
      BEGIN TRY
          DECLARE @v_Pay_Year_Month_To INT
          DECLARE @v_Pay_Year_Month_From INT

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

          SELECT          SUM(CASE
                                WHEN tax_type.overhead_type = 'MED' THEN
                                  eor_tax.amount_calculated_on
                                ELSE
                                  0.00
                              END) AS mediGrossEc,
                          SUM(CASE
                                WHEN tax_type.overhead_type = 'MED' THEN
                                  eor_tax.amount
                                ELSE
                                  0.00
                              END) AS mediWhEc,
                          SUM(CASE
                                WHEN tax_type.overhead_type = 'FICA' THEN
                                  eor_tax.amount_calculated_on
                                ELSE
                                  0.00
                              END) AS ficaGrossEc,
                          SUM(CASE
                                WHEN tax_type.overhead_type = 'FICA' THEN
                                  eor_tax.amount
                                ELSE
                                  0.00
                              END) AS ficaWhEc,
                          --	  SUM(IF(tax_type.overhead_type = 'FUI',eor_tax.amount_calculated_on, 0)) as futaGrossEc, 
                          SUM(CASE
                                WHEN tax_type.tax_type LIKE '%FUTA-000' THEN
                                  eor_tax.amount_calculated_on
                                ELSE
                                  0.00
                              END) AS futaGrossEc,-- Only want FUTA not supplemental
                          SUM(CASE
                                WHEN tax_type.overhead_type = 'FUI' THEN
                                  eor_tax.amount
                                ELSE
                                  0.00
                              END) AS futaWhEc
          FROM            CapsPay.ps_eor_tax eor_tax
          LEFT OUTER JOIN CapsPay.pr_tax_type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_fed = 1
                                                          AND tax_type.is_employer = 1
                                                          AND tax_type.overhead_type IN('MED', 'FICA', 'FUI')
                                                          AND tax_type.is_deleted = 0
                                                          AND (1900 > @p_Tax_Year
                                                                OR (eor_tax.pay_year_month BETWEEN @v_Pay_Year_Month_From AND @v_Pay_Year_Month_To))
          INNER JOIN      CapsPay.tc_timecard_header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND ps.eor_employee_id = @p_Eor_Employee_Id
                                                     AND ps.is_deleted = 0
                                                     AND (@p_Pay_Sheet_Id IS NULL
                                                           OR ps.pay_sheet_id = @p_Pay_Sheet_Id)
          INNER JOIN      CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_checks_printed = 1
          WHERE           eor_tax.is_employee_tax = 0
                          AND eor_tax.is_deleted = 0
                          AND (@p_All_chk_Dates = 1
                                OR (@p_chk_Date_From IS NOT NULL
                                    AND ps.pay_date BETWEEN @p_chk_Date_From AND @p_chk_Date_To))
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO