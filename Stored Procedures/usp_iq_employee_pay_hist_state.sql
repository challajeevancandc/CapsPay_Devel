DROP PROCEDURE [CapsPay].[usp_iq_employee_pay_hist_state]
GO

CREATE PROCEDURE [CapsPay].[usp_iq_employee_pay_hist_state] @p_Eor_Employee_Id INT,
                                                            @p_Pay_Sheet_Id    BIGINT,
                                                            @p_All_chk_Dates   BIT,
                                                            @p_chk_Date_From   VARCHAR(12),
                                                            @p_chk_Date_To     VARCHAR(12),
                                                            @p_Tax_Year        INT,
                                                            @p_Quarter         VARCHAR(5)
AS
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
                SET @v_Pay_Year_Month_From = @v_Pay_Year_Month_To - 2
            END

          SELECT     SUM(CASE
                           WHEN tax_type.is_employer = 1
                                AND eor_tax.amount != 0
                                AND tax_type.tax_type LIKE '%-ER_SUTA-%' THEN
                             eor_tax.amount_calculated_on
                           ELSE
                             0
                         END) AS sutaGross,
                     SUM(CASE
                           WHEN tax_type.is_employer = 1
                                AND tax_type.tax_type LIKE '%-ER_SUTA%' THEN
                             eor_tax.amount
                           ELSE
                             0
                         END) AS sutaWh,
                     SUM(CASE
                           WHEN tax_type.is_employer = 0
                                AND tax_type.tax_type LIKE '%-SIT-%' THEN
                             eor_tax.amount_calculated_on
                           ELSE
                             0
                         END) AS stateGross,
                     SUM(CASE
                           WHEN tax_type.is_employer = 0
                                AND tax_type.tax_type LIKE '%-SIT-%' THEN
                             eor_tax.amount
                           ELSE
                             0
                         END) AS stateWh,
                     SUM(CASE
                           WHEN tax_type.is_employer = 0
                                AND tax_type.tax_type LIKE '%-SDI-%' THEN
                             eor_tax.amount_calculated_on
                           ELSE
                             0
                         END) AS stateSDIGross,
                     SUM(CASE
                           WHEN tax_type.is_employer = 0
                                AND tax_type.tax_type LIKE '%-SDI-%' THEN
                             eor_tax.amount
                           ELSE
                             0
                         END) AS stateSDIWh,
                     SUM(CASE
                           WHEN tax_type.is_employer = 0
                                AND tax_type.tax_type NOT LIKE '%-SIT-%'
                                AND tax_type.tax_type NOT LIKE '%-SDI-%' THEN
                             eor_tax.amount_calculated_on
                           ELSE
                             0
                         END) AS stateOtherGross,
                     SUM(CASE
                           WHEN tax_type.is_employer = 0
                                AND tax_type.tax_type NOT LIKE '%-SIT-%'
                                AND tax_type.tax_type NOT LIKE '%-SDI-%' THEN
                             eor_tax.amount
                           ELSE
                             0
                         END) AS stateOtherWh,
                     tax_type.state AS state,
                     MAX(tax_type.tax_type) AS taxType,
                     MAX(tax_type.description) AS stateDescription
          FROM       CapsPay.ps_eor_tax eor_tax
          INNER JOIN CapsPay.pr_tax_type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                     AND tax_type.is_state = 1
                                                     AND tax_type.is_deleted = 0
                                                     AND (1900 > @p_Tax_Year
                                                           OR (eor_tax.pay_year_month BETWEEN @v_Pay_Year_Month_From AND @v_Pay_Year_Month_To))
          INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = eor_tax.pay_sheet_id
                                                AND ps.eor_employee_id = @p_Eor_Employee_Id
                                                AND ps.is_deleted = 0
                                                AND (@p_Pay_Sheet_Id IS NULL
                                                      OR ps.pay_sheet_id = @p_Pay_Sheet_Id)
          INNER JOIN CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          WHERE      eor_tax.is_deleted = 0
                     AND (@p_All_chk_Dates = 1
                           OR (COALESCE(ps.pay_date, '') >= COALESCE(@p_chk_Date_From, ps.pay_date, '')
                               AND (COALESCE(ps.pay_date, '') <= COALESCE(@p_chk_Date_To, ps.pay_date, ''))))
          GROUP      BY
            tax_type.[state]
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO