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

          SELECT SUM(taxablehours) AS taxableHours,
                 SUM(nontaxablehours) AS nonTaxableHours,
                 SUM(taxablewages) AS taxableWages,
                 SUM(nontaxablewages) AS nonTaxableWages,
                 SUM(taxablewages) + SUM(nontaxablewages) AS Totalwages
          FROM   (
                 --Gross
                 SELECT     CASE
                              WHEN tcg.is_taxable = 1 THEN
                                Tcg.g_hours
                              ELSE
                                0
                            END AS taxableHours,
                            CASE
                              WHEN tcg.is_taxable = 0 THEN
                                Tcg.g_hours
                              ELSE
                                0
                            END AS nonTaxableHours,
                            CASE
                              WHEN tcg.is_taxable = 1 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS taxableWages,
                            CASE
                              WHEN tcg.is_taxable = 0 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END AS nonTaxableWages,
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
                              WHEN tce.is_taxable = 1 THEN
                                Tce.expense_quantity
                              ELSE
                                0
                            END AS taxableHours,
                            CASE
                              WHEN tce.is_taxable = 0 THEN
                                Tce.expense_quantity
                              ELSE
                                0
                            END AS nonTaxableHours,
                            CASE
                              WHEN tce.is_taxable = 1 THEN
                                Tce.expense_amount
                              ELSE
                                0
                            END AS taxableWages,
                            CASE
                              WHEN tce.is_taxable = 0 THEN
                                Tce.expense_amount
                              ELSE
                                0
                            END AS nonTaxableWages,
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
                               WHEN tco.is_taxable = 1 THEN
                                 Tco.other_pay_quantity
                               ELSE
                                 0
                             END AS taxableHours,
                             CASE
                               WHEN tco.is_taxable = 0 THEN
                                 Tco.other_pay_quantity
                               ELSE
                                 0
                             END AS nonTaxableHours,
                             CASE
                               WHEN tco.is_taxable = 1 THEN
                                 Tco.other_pay_total_gross
                               ELSE
                                 0
                             END AS taxableWages,
                             CASE
                               WHEN tco.is_taxable = 0 THEN
                                 tco.other_pay_total_gross
                               ELSE
                                 0
                             END AS nonTaxableWages,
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
