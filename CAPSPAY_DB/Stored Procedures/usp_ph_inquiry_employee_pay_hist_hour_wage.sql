SET Quoted_identifier ON

Go

SET Ansi_nulls ON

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
                SET @P_Pay_Sheet_Id = (SELECT          DISTINCT
                                                       COALESCE(Ppr.pay_sheet_id, Ps.pay_sheet_id) AS Idpay_sheet
                                       FROM            Capspay.Ps_Pay_Sheet ps
                                       INNER JOIN      Capspay.Ps_Payment pp ON Ps.pay_sheet_id = Pp.pay_sheet_id
                                                                                AND Ps.is_deleted = 0
                                                                                AND Pp.is_deleted = 0
                                       INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                       LEFT OUTER JOIN Capspay.Ps_Payment ppr ON Pp.ps_payment_reissue_from_id = Ppr.ps_payment_id
                                                                                 AND Ppr.is_deleted = 0
                                       WHERE           Pp.check_number = @P_Chk_Num)
            END

          IF (@P_Eor_Employee_Id IS NULL
              AND @P_Pay_Sheet_Id IS NOT NULL)
            BEGIN
                SET @P_Eor_Employee_Id = (SELECT DISTINCT
                                                 Ps.eor_employee_id
                                          FROM   Capspay.Ps_Pay_Sheet ps
                                          WHERE  Ps.pay_sheet_id = @P_Pay_Sheet_Id)
            END

          SELECT SUM(regularhours) AS Regularhours,
                 SUM(overtimehours) AS Overtimehours,
                 SUM(holidayhours) AS Holidayhours,
                 SUM(vacationhours) AS Vacationhours,
                 SUM(personalhours) AS Personalhours,
                 SUM(sickhours) AS Sickhours,
                 SUM(regularwages) AS Regularwages,
                 SUM(overtimewages) AS Overtimewages,
                 SUM(holidaywages) AS Holidaywages,
                 SUM(vacationwages) AS Vacationwages,
                 SUM(personalwages) AS Personalwages,
                 SUM(sickwages) AS Sickwages,
                 SUM(othertaxablewages) AS Othertaxablewages,
                 SUM(othernontaxablewages) AS Othernontaxablewages,
                 SUM(tips) AS Tips,
                 SUM(prepaid) AS Prepaid,
                 payeessn,
                 payeename,
                 payeecorp,
                 eoremployeeid,
                 paysheetid,
                 SUM(isnull(regularhours, 0))
                 + SUM(isnull(overtimehours, 0))
                 + SUM(isnull(holidayhours, 0))
                 + SUM(isnull(vacationhours, 0))
                 + SUM(isnull(personalhours, 0))
                 + SUM(isnull(sickhours, 0)) AS Totalearninghours,
                 SUM(isnull(regularwages, 0))
                 + SUM(isnull(overtimewages, 0))
                 + SUM(isnull(holidaywages, 0))
                 + SUM(isnull(vacationwages, 0))
                 + SUM(isnull(personalwages, 0))
                 + SUM(isnull(sickwages, 0)) AS Totalearningwages,
                 SUM(isnull(regularwages, 0))
                 + SUM(isnull(overtimewages, 0))
                 + SUM(isnull(personalwages, 0))
                 + SUM(isnull(sickwages, 0))
                 + SUM(isnull(othertaxablewages, 0))
                 + SUM(isnull(othernontaxablewages, 0))
                 + SUM(isnull(tips, 0) + isnull(prepaid, 0)) AS Totalwages
          FROM   (
                 --Gross
                 SELECT     CASE
                              WHEN pay_type_code = 'REG' THEN
                                Tcg.g_hours
                              ELSE
                                0
                            END AS Regularhours,
                            CASE
                              WHEN pay_type_code = 'OREG' THEN
                                Tcg.g_hours
                              ELSE
                                0
                            END AS Overtimehours,
                            CASE
                              WHEN Tcg.is_holidayable = 1 THEN
                                Tcg.g_hours
                              ELSE
                                0
                            END AS Holidayhours,
                            CASE
                              WHEN is_vacationable = 1 THEN
                                Tcg.g_hours
                              ELSE
                                0
                            END AS Vacationhours,
                            0 AS Personalhours,
                            0 AS Sickhours,
                            CASE
                              WHEN pay_type_code = 'REG' THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS Regularwages,
                            CASE
                              WHEN pay_type_code = 'OREG' THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS Overtimewages,
                            CASE
                              WHEN Tcg.is_holidayable = 1 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS Holidaywages,
                            CASE
                              WHEN Tcg.is_vacationable = 1 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS Vacationwages,
                            0 AS Personalwages,
                            0 AS Sickwages,
                            CASE
                              WHEN is_taxable = 1
                                   AND pay_type_code NOT IN('REG', 'OREG') THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS Othertaxablewages,
                            CASE
                              WHEN is_taxable = 0
                                   AND pay_type_code NOT IN('REG', 'OREG') THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS Othernontaxablewages,
                            0 AS Tips,
                            0 AS Prepaid,
                            COALESCE(Ps.ssn, '') AS Payeessn,
                            concat(COALESCE(Ps.last_name, ''), ', ', COALESCE(Ps.first_name, '')) AS Payeename,
                            CASE
                              WHEN COALESCE(Ps.eor_loan_out_corp_id, 0) > 0 THEN
                                Ps.payee
                            END AS Payeecorp,
                            Ps.eor_employee_id AS Eoremployeeid,
                            @P_Pay_Sheet_Id Paysheetid
                 FROM       Capspay.Tc_Timecard_Gross tcg
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                              AND Tch.is_deleted = 0
                 INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                                    AND Proj_emp.is_deleted = 0
                 INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                          AND Cl_emp.is_deleted = 0
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                       AND Ps.is_deleted = 0
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND (@P_Pay_Sheet_Id IS NULL
                                                             OR Ps.pay_sheet_id = @P_Pay_Sheet_Id)
                 INNER JOIN Capspay.Pr_Invoice_Group ig ON Ps.invoice_group_id = Ig.invoice_group_id
                                                           AND Ig.is_checks_printed = 1
                 WHERE      Cl_emp.eor_employee_id = @P_Eor_Employee_Id
                            AND Tcg.is_deleted = 0
                            AND (@P_All_Chk_Dates = 1
                                  OR (@P_Chk_Date_From IS NULL
                                       OR Ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                            AND (1900 > @P_Tax_Year
                                  OR @P_Tax_Year IS NULL
                                  OR (COALESCE(Ps.pay_year, 2011) = @P_Tax_Year
                                      AND (@P_Quarter = 5
                                            OR Ps.pay_period_q = @V_Pay_Period_Q)))
                 UNION ALL
                 --Expenses
                 SELECT     CASE
                              WHEN Exp_def.expense_code = 'REG' THEN
                                Tce.expense_quantity
                              ELSE
                                0
                            END AS Regularhours,
                            0 AS Overtimehours,
                            0 AS Holidayhours,
                            0 AS Vacationhours,
                            0 AS Personalhours,
                            0 AS Sickhours,
                            CASE
                              WHEN Exp_def.expense_code = 'REG' THEN
                                Tce.expense_amount
                              ELSE
                                0
                            END AS Regularwages,
                            0 AS Overtimewages,
                            0 AS Holidaywages,
                            0 AS Vacationwages,
                            0 AS Personalwages,
                            0 AS Sickwages,
                            CASE
                              WHEN Exp_def.is_taxable = 1
                                   AND Exp_def.expense_code NOT IN('REG', 'OREG') THEN
                                Tce.expense_amount
                              ELSE
                                0
                            END AS Othertaxablewages,
                            CASE
                              WHEN Exp_def.is_taxable = 0
                                   AND Exp_def.expense_code NOT IN('REG', 'OREG') THEN
                                Tce.expense_amount
                              ELSE
                                0
                            END AS Othernontaxablewages,
                            0 AS Tips,
                            0 AS Prepaid,
                            COALESCE(Ps.ssn, '') AS Payeessn,
                            concat(COALESCE(Ps.last_name, ''), ', ', COALESCE(Ps.first_name, '')) AS Payeename,
                            CASE
                              WHEN COALESCE(Ps.eor_loan_out_corp_id, 0) > 0 THEN
                                Ps.payee
                            END AS Payeecorp,
                            Ps.eor_employee_id AS Eoremployeeid,
                            @P_Pay_Sheet_Id Paysheetid
                 FROM       Capspay.Tc_Expense Tce
                 INNER JOIN Capspay.Tc_Timecard_Header Tch ON Tch.timecard_header_id = Tce.timecard_header_id
                                                              AND Tch.is_deleted = 0
                                                              AND Tch.timecard_type_id != 5
                 INNER JOIN Capspay.Em_Project_Employee Proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                                    AND Proj_emp.is_deleted = 0
                 INNER JOIN Capspay.Em_Employee Cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                          AND Cl_emp.is_deleted = 0
                 INNER JOIN Capspay.Ps_Pay_Sheet Ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                       AND Ps.is_deleted = 0
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND (@P_Pay_Sheet_Id IS NULL
                                                             OR Ps.pay_sheet_id = @P_Pay_Sheet_Id)
                 INNER JOIN Capspay.Pr_Invoice_Group Ig ON Ps.invoice_group_id = Ig.invoice_group_id
                                                           AND Ig.is_checks_printed = 1
                 INNER JOIN Capspay.As_Expense_Definition Exp_def ON Exp_def.expense_definition_id = Tce.expense_definition_id
                                                                     AND Exp_def.is_deleted = 0
                 WHERE      Cl_emp.eor_employee_id = @P_Eor_Employee_Id
                            AND Tce.is_deleted = 0
                            AND (@P_All_Chk_Dates = 1
                                  OR (@P_Chk_Date_From IS NULL
                                       OR Ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                            AND (1900 > @P_Tax_Year
                                  OR @P_Tax_Year IS NULL
                                  OR (COALESCE(Ps.pay_year, 2011) = @P_Tax_Year
                                      AND (@P_Quarter = 5
                                            OR Ps.pay_period_q = @V_Pay_Period_Q)))
                  UNION ALL
                  --Other Pay
                  SELECT     CASE
                               WHEN Other_pay_def.other_pay_code = 'REG' THEN
                                 Tco.other_pay_quantity
                               ELSE
                                 0
                             END AS Regularhours,
                             0 AS Overtimehours,
                             0 AS Holidayhours,
                             0 AS Vacationhours,
                             0 AS Personalhours,
                             0 AS Sickhours,
                             CASE
                               WHEN Other_pay_def.other_pay_code = 'REG' THEN
                                 Tco.other_pay_total_gross
                               ELSE
                                 0
                             END AS Regularwages,
                             0 AS Overtimewages,
                             0 AS Holidaywages,
                             0 AS Vacationwages,
                             0 AS Personalwages,
                             0 AS Sickwages,
                             CASE
                               WHEN Other_pay_def.other_pay_code NOT IN('REG', 'OREG') THEN
                                 Tco.other_pay_total_gross
                               ELSE
                                 0
                             END AS Othertaxablewages,
                             0 AS Othernontaxablewages,
                             0 AS Tips,
                             0 AS Prepaid,
                             COALESCE(Ps.ssn, '') AS Payeessn,
                             concat(COALESCE(Ps.last_name, ''), ', ', COALESCE(Ps.first_name, '')) AS Payeename,
                             CASE
                               WHEN COALESCE(Ps.eor_loan_out_corp_id, 0) > 0 THEN
                                 Ps.payee
                             END AS Payeecorp,
                             Ps.eor_employee_id AS Eoremployeeid,
                             @P_Pay_Sheet_Id Paysheetid
                  FROM       Capspay.Tc_Other_Pay tco
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tco.timecard_header_id
                                                               AND Tch.is_deleted = 0
                                                               AND Tch.timecard_type_id != 5
                  INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                                     AND Proj_emp.is_deleted = 0
                  INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                           AND Cl_emp.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                        AND Ps.is_deleted = 0
                                                        AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                        AND (@P_Pay_Sheet_Id IS NULL
                                                              OR Ps.pay_sheet_id = @P_Pay_Sheet_Id)
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ps.invoice_group_id = Ig.invoice_group_id
                                                            AND Ig.is_checks_printed = 1
                  INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON Other_pay_def.other_pay_definition_id = Tco.other_pay_definition_id
                                                                              AND Other_pay_def.is_deleted = 0
                  WHERE      Cl_emp.eor_employee_id = @P_Eor_Employee_Id
                             AND Tco.is_deleted = 0
                             AND (@P_All_Chk_Dates = 1
                                   OR (@P_Chk_Date_From IS NULL
                                        OR Ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                             AND (1900 > @P_Tax_Year
                                   OR @P_Tax_Year IS NULL
                                   OR (COALESCE(Ps.pay_year, 2011) = @P_Tax_Year
                                       AND (@P_Quarter = 5
                                             OR Ps.pay_period_q = @V_Pay_Period_Q)))) AS A
          GROUP  BY
            payeessn,
            payeename,
            payeecorp,
            eoremployeeid,
            paysheetid
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
