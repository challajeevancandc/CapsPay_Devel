DROP PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_hour_wage]

Go

SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_hour_wage] @P_Eor_Employee_Id INT Output,
                                                                        @P_Pay_Sheet_Id    BIGINT Output,
                                                                        @P_Chk_Num         INT,
                                                                        @P_All_Chk_Dates   BIT,
                                                                        @P_Chk_Date_From   DATE,
                                                                        @P_Chk_Date_To     DATE,
                                                                        @P_Tax_Year        INT,
                                                                        @P_Quarter         INT-- 1 Q1, -- 2 Q2, -- 3 Q3, --4 Q4, --5 YTD
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Pay_Period_Q INT

      SET @V_Pay_Period_Q=concat(@P_Tax_Year, format(@P_Quarter, '00'))

      BEGIN Try
          IF @P_Chk_Num IS NOT NULL
            BEGIN
                SET @P_Pay_Sheet_Id = (SELECT          COALESCE(ppr.pay_sheet_id, ps.pay_sheet_id) AS idpay_sheet
                                       FROM            Capspay.Ps_Pay_Sheet ps
                                       INNER JOIN      Capspay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
                                                                                AND ps.is_deleted = 0
                                                                                AND pp.is_deleted = 0
                                       INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                       LEFT OUTER JOIN Capspay.Ps_Payment ppr ON pp.ps_payment_reissue_from_id = ppr.ps_payment_id
                                                                                 AND ppr.is_deleted = 0
                                       WHERE           pp.check_number = @P_Chk_Num)
            END

          IF (@P_Eor_Employee_Id IS NULL
              AND @P_Pay_Sheet_Id IS NOT NULL)
            BEGIN
                SET @P_Eor_Employee_Id = (SELECT DISTINCT
                                                 ps.eor_employee_id
                                          FROM   Capspay.Ps_Pay_Sheet ps
                                          WHERE  ps.pay_sheet_id = @P_Pay_Sheet_Id)
            END

          SELECT *,
                 isnull(regularhours, 0)
                 + isnull(overtimehours, 0)
                 + isnull(holidayhours, 0)
                 + isnull(vacationhours, 0)
                 + isnull(personalhours, 0)
                 + isnull(sickhours, 0) AS totalhours,
                  isnull(regularwages, 0)
                 + isnull(overtimewages, 0)
                 + isnull(holidaywages, 0)
                 + isnull(vacationwages, 0)
                 + isnull(personalwages, 0)
                 + isnull(sickwages, 0)
                 + isnull(othertaxablewages, 0)
                 + isnull(othernontaxablewages, 0)
                 + isnull(tips, 0) + isnull(prepaid, 0) AS totalwages
          FROM   (SELECT     SUM((CASE
                                    WHEN pay_type_code = 'REG' THEN
                                      tcg.g_hours
                                    ELSE
                                      0
                                  END)) AS regularHours,
                             SUM((CASE
                                    WHEN pay_type_code = 'OREG' THEN
                                      tcg.g_hours
                                    ELSE
                                      0
                                  END)) AS overtimeHours,
                             SUM((CASE
                                    WHEN tcg.is_holidayable = 1 THEN
                                      tcg.g_hours
                                    ELSE
                                      0
                                  END)) AS holidayHours,
                             SUM((CASE
                                    WHEN is_vacationable = 1 THEN
                                      tcg.g_hours
                                    ELSE
                                      0
                                  END)) AS vacationHours,
                             '0.00' AS personalHours,
                             '0.00' AS sickHours,
                             SUM((CASE
                                    WHEN pay_type_code = 'REG' THEN
                                      tcg.g_gross
                                    ELSE
                                      0
                                  END)) AS regularWages,
                             SUM((CASE
                                    WHEN pay_type_code = 'OREG' THEN
                                      tcg.g_gross
                                    ELSE
                                      0
                                  END)) AS overtimeWages,
                             SUM((CASE
                                    WHEN tcg.is_holidayable = 1 THEN
                                      tcg.g_gross
                                    ELSE
                                      0
                                  END)) AS holidayWages,
                             SUM((CASE
                                    WHEN tcg.is_vacationable = 1 THEN
                                      tcg.g_gross
                                    ELSE
                                      0
                                  END)) AS vacationWages,
                             '0.00' AS personalWages,
                             '0.00' AS sickWages,
                             SUM((CASE
                                    WHEN is_taxable = 1
                                         AND pay_type_code NOT IN('REG', 'OREG') THEN
                                      tcg.g_gross
                                    ELSE
                                      0
                                  END)) AS otherTaxableWages,
                             SUM((CASE
                                    WHEN is_taxable = 0
                                         AND pay_type_code NOT IN('REG', 'OREG') THEN
                                      tcg.g_gross
                                    ELSE
                                      0
                                  END)) AS otherNonTaxableWages,
                             '0.00' AS tips,
                             '0.00' AS prepaid,
                             COALESCE(ps.ssn, '') AS payeeSSN,
                             concat(COALESCE(ps.last_name, ''), ', ', COALESCE(ps.first_name, '')) AS payeeName,
                             CASE
                               WHEN COALESCE(ps.eor_loan_out_corp_id, 0) > 0 THEN
                                 ps.payee
                             END AS payeeCorp,
                             ps.eor_employee_id AS eorEmployeeId,
                             @P_Pay_Sheet_Id paySheetId
                  FROM       Capspay.Tc_Timecard_Gross tcg
                  INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tcg.timecard_header_id
                                                            AND tcd.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                     AND proj_emp.is_deleted = 0
                  INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                           AND cl_emp.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                        AND ps.is_deleted = 0
                                                        AND cl_emp.eor_employee_id = @P_Eor_Employee_Id
                                                        AND (@P_Pay_Sheet_Id IS NULL
                                                              OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                            AND ig.is_checks_printed = 1
                  WHERE      cl_emp.eor_employee_id = @P_Eor_Employee_Id
                             AND tcg.is_deleted = 0
                             AND (@P_All_Chk_Dates = 1
                                   OR (@P_Chk_Date_From IS NULL
                                        OR ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                             AND (1900 > @P_Tax_Year
                                   OR (COALESCE(ps.pay_year, 2011) = @P_Tax_Year
                                       AND (@P_Quarter = 5
                                             OR ps.pay_period_q = @V_Pay_Period_Q)))
                  GROUP      BY
                   COALESCE(ps.ssn, ''),
                   concat(COALESCE(ps.last_name, ''), ', ', COALESCE(ps.first_name, '')),
                   CASE
                     WHEN COALESCE(ps.eor_loan_out_corp_id, 0) > 0 THEN
                       ps.payee
                   END,
                   ps.eor_employee_id) AS a
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
