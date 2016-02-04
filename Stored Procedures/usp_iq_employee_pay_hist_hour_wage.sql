CREATE PROCEDURE [CapsPay].[usp_iq_employee_pay_hist_hour_wage] @p_eor_employee_id INT OUTPUT,
                                                                @p_Pay_Sheet_Id    BIGINT OUTPUT,
                                                                @p_chk_num         INT,
                                                                @p_All_chk_Dates   BIT,
                                                                @p_chk_Date_From   DATE,
                                                                @p_chk_Date_To     DATE,
                                                                @p_Tax_Year        INT,
                                                                @p_Quarter         INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF (COALESCE(@p_chk_num, '') = '')
            SET @p_Pay_Sheet_Id = NULL

          IF COALESCE(@p_chk_num, '') > ''
            SET @p_Pay_Sheet_Id = (SELECT          COALESCE(MAX(ppr.pay_sheet_id), MAX(ps.pay_sheet_id)) AS idpay_sheet
                                   FROM            CapsPay.ps_pay_sheet ps
                                   INNER JOIN      CapsPay.ps_payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
                                                                            AND ps.is_deleted = 0
                                                                            AND pp.is_deleted = 0
                                   INNER JOIN      CapsPay.eo_eor_employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                   LEFT OUTER JOIN CapsPay.ps_payment ppr ON pp.ps_payment_reissue_from_id = ppr.ps_payment_id
                                                                             AND ppr.is_deleted = 0
                                   WHERE           pp.check_number = @p_chk_num
                                                   AND @p_chk_num > '')

          IF (@p_eor_employee_id IS NULL
              AND @p_Pay_Sheet_Id IS NOT NULL)
            SET @p_eor_employee_id = (SELECT DISTINCT
                                             ps.eor_employee_id
                                      FROM   CapsPay.ps_pay_sheet ps
                                      WHERE  ps.pay_sheet_id = @p_Pay_Sheet_Id)

          IF COALESCE(@p_chk_num, '') > ''
             AND @p_Pay_Sheet_Id IS NULL
            RETURN

          --  
          PRINT @p_eor_employee_id

          PRINT @p_chk_num

          PRINT @p_Pay_Sheet_Id

          SELECT     SUM((CASE
                            WHEN pay_type_code = 'REG' THEN
                              pay_units
                            ELSE
                              0
                          END)) AS regularHours,
                     SUM((CASE
                            WHEN pay_type_code = 'OREG' THEN
                              pay_units
                            ELSE
                              0
                          END)) AS overtimeHours,
                     SUM((CASE
                            WHEN is_holiday = 1 THEN
                              pay_units
                            ELSE
                              0
                          END)) AS holidayHours,
                     SUM((CASE
                            WHEN is_vacation = 1 THEN
                              pay_units
                            ELSE
                              0
                          END)) AS vacationHours,
                     '0.00' AS personalHours,
                     '0.00' AS sickHours,
                     dbo.swf_format(SUM((CASE
                                           WHEN pay_type_code = 'REG' THEN
                                             pay_amount
                                           ELSE
                                             0
                                         END)), 2) AS regularWages,
                     dbo.swf_format(SUM((CASE
                                           WHEN pay_type_code = 'OREG' THEN
                                             pay_amount
                                           ELSE
                                             0
                                         END)), 2) AS overtimeWages,
                     dbo.swf_format(SUM((CASE
                                           WHEN is_holiday = 1 THEN
                                             pay_amount
                                           ELSE
                                             0
                                         END)), 2) AS holidayWages,
                     dbo.swf_format(SUM((CASE
                                           WHEN is_vacation = 1 THEN
                                             pay_amount
                                           ELSE
                                             0
                                         END)), 2) AS vacationWages,
                     '0.00' AS personalWages,
                     '0.00' AS sickWages,
                     dbo.swf_format(SUM((CASE
                                           WHEN is_taxable = 1
                                                AND pay_type_code NOT IN('REG', 'OREG') THEN
                                             pay_amount
                                           ELSE
                                             0
                                         END)), 2) AS otherTaxable,
                     dbo.swf_format(SUM((CASE
                                           WHEN is_taxable = 0
                                                AND pay_type_code NOT IN('REG', 'OREG') THEN
                                             pay_amount
                                           ELSE
                                             0
                                         END)), 2) AS otherNontaxable,
                     '0.00' AS tips,
                     '0.00' AS prepaid,
                     COALESCE(MAX(ps.ssn), '') AS payeeSSN,
                     concat(COALESCE(MAX(ps.last_name), ''), ', ', COALESCE(MAX(ps.first_name), '')) AS payeeName,
                     CASE
                       WHEN COALESCE(MAX(ps.ideor_loan_out_corp), 0) > 0 THEN
                         MAX(ps.payee)
                     END AS payeeCorp,
                     MAX(ps.ideor_employee) AS ideorEmployee,
                     @p_Pay_Sheet_Id idPaySheet
          FROM       CapsPay.tc_timecard_gross tcg
          INNER JOIN CapsPay.tc_timecard_day tcd ON tcd.timecard_header_id = tcg.timecard_header_id
                                                    AND tcd.is_deleted = 0
          INNER JOIN CapsPay.tc_timecard_header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.em_project_employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN CapsPay.em_employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
                                                AND cl_emp.eor_employee_id = @p_eor_employee_id
                                                AND ps.pay_sheet_id = iif(@p_Pay_Sheet_Id > 0, @p_Pay_Sheet_Id, ps.pay_sheet_id)
          INNER JOIN CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          WHERE      cl_emp.eor_employee_id = @p_eor_employee_id
                     AND tcg.is_deleted = 0
                     AND (@p_All_chk_Dates = 1
                           OR (@p_chk_Date_From IS NULL
                                OR ps.pay_date BETWEEN @p_chk_Date_From AND @p_chk_Date_To))
                     AND (1900 > @p_Tax_Year
                           OR (COALESCE(ps.pay_year, 2011) = @p_Tax_Year
                               AND (@p_Quarter = 'YTD'
                                     OR CONVERT(VARCHAR, ps.pay_period_q) = concat(@p_Tax_Year, @p_Quarter))))
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 
