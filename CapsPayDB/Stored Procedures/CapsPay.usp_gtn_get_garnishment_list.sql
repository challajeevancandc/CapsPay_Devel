SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_garnishment_list]
    @P_Invoice_Group_Id BIGINT,
    @P_Pay_Date DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @V_Error INT;
    DECLARE @V_Error_Msg NVARCHAR(4000);

    BEGIN TRY
        IF @P_Invoice_Group_Id IS NULL
           OR @P_Pay_Date IS NULL
            RETURN;

        IF OBJECT_ID('tempdb..#temp_garn') IS NOT NULL
            DROP TABLE #temp_garn;

        IF OBJECT_ID('tempdb..#zz_final_garn') IS NOT NULL
            DROP TABLE #zz_final_garn;

        IF OBJECT_ID('tempdb..#zz_final_garn_dist') IS NOT NULL
            DROP TABLE #zz_final_garn_dist;

        IF OBJECT_ID('tempdb..#zz_final_garn_dist_garnishment') IS NOT NULL
            DROP TABLE #zz_final_garn_dist_garnishment;

        IF OBJECT_ID('tempdb..#tmp_ny_wages') IS NOT NULL
            DROP TABLE #tmp_ny_wages;

        SELECT *
        INTO #tmp_ny_wages
        FROM
        (
            SELECT ps.eor_employee_id AS eor_employee_id,
                   SUM(tcg.g_gross) AS gross
            FROM CapsPay.Tc_Timecard_Gross tcg
                JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.timecard_header_id = tcg.timecard_header_id
                       AND tch.is_deleted = 0
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.pay_sheet_id = tch.pay_sheet_id
                       AND ps.is_deleted = 0
            WHERE ps.invoice_group_id = @P_Invoice_Group_Id
                  AND tcg.is_deleted = 0
                  AND tcg.work_state = 'NY'
            GROUP BY ps.eor_employee_id
            UNION ALL
            SELECT ps.eor_employee_id AS eor_employee_id,
                   SUM(tce.expense_amount) AS gross
            FROM CapsPay.Tc_Expense tce
                JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.timecard_header_id = tce.timecard_header_id
                       AND tch.is_deleted = 0
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.pay_sheet_id = tch.pay_sheet_id
                       AND ps.is_deleted = 0
            WHERE ps.invoice_group_id = @P_Invoice_Group_Id
                  AND tce.is_deleted = 0
                  AND tce.expense_location = 'NY'
            GROUP BY ps.eor_employee_id
            UNION ALL
            SELECT ps.eor_employee_id AS eor_employee_id,
                   SUM(tco.other_pay_total_gross) AS gross
            FROM CapsPay.Tc_Other_Pay tco
                JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.timecard_header_id = tco.timecard_header_id
                       AND tch.is_deleted = 0
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.pay_sheet_id = tch.pay_sheet_id
                       AND ps.is_deleted = 0
            WHERE ps.invoice_group_id = @P_Invoice_Group_Id
                  AND tco.is_deleted = 0
                  AND tco.work_state = 'NY'
            GROUP BY ps.eor_employee_id
        ) AS a;

        SELECT DISTINCT
               emp.eor_employee_id AS eorEmployeeId,
               emp_m.ssn AS ssn,
               COALESCE(
                           IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                           IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                           emp.pay_frequency
                       ) AS payFrequency,
               emp_type.employee_type AS employeeType,
               emp_type.is_symmetry_nra AS isSymmetryNra,
               ps.pay_sheet_id AS paySheetId,
               -- pb.batch_id AS batchId,
               -- tch.start_of_week AS startOfWeek,
               -- tch.timecard_header_id AS timecardHeaderId,
               CASE
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'D' THEN
                       work_period_d
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'W' THEN
                       work_period_w
                   WHEN emp.pay_frequency = 'BW' THEN
                       CONCAT(
                                 YEAR(tch.start_of_week),
                                 (FLOOR(DATEPART(WEEK, tch.start_of_week) / 2) + DATEPART(WEEK, tch.start_of_week) % 2)
                             ) -- work_period_bw
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'SM' THEN
                       work_period_sm
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'M' THEN
                       work_period_m
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'Q' THEN
                       work_period_q
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'SA' THEN
                       work_period_sa
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'A' THEN
                       work_period_a
                   ELSE
                       work_period_w
               END AS workPeriod,
               --MONTH(tch.start_of_week) AS workMonth,
               DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
               CASE
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'D' THEN
                       ps.pay_period_d
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'W' THEN
                       ps.pay_period_w
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'BW' THEN
                       ps.pay_period_bw
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'SM' THEN
                       ps.pay_period_sm
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'M' THEN
                       ps.pay_period_m
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'Q' THEN
                       ps.pay_period_q
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'SA' THEN
                       ps.pay_period_sa
                   WHEN COALESCE(
                                    IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                    IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                    emp.pay_frequency
                                ) = 'A' THEN
                       1
                   ELSE
                       work_period_w
               END AS payPeriod,
               MONTH(ps.pay_date) AS payMonth,
               DATEPART(QUARTER, ps.pay_date) AS payQuarter,
               emp_garn.eor_employee_garnishment_id AS eorEmployeeGarnishmentId,
               emp_garn.priority AS priority,
               garn_type.garnishment_type AS garnishmentType,
               garn_type.garnishment_type_id AS garnishmentTypeId,
               CASE
                   WHEN garn_type.garnishment_type IN ( 'SUPPORT','CHILD_SUPPORT', 'SPOUSE_SUPPORT' ) THEN
                       CONCAT(COALESCE(emp_garn.case_identifier, ''), ' ', COALESCE(emp_garn.order_identifier, ''))
                   ELSE
                       COALESCE(emp_garn.identifier, '')
               END AS garnIdentifier,
               CASE
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'W' THEN
                       COALESCE(emp_garn.Pay_Period_Weekly_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'BW' THEN
                       COALESCE(emp_garn.Pay_Period_Bi_Weekly_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'SM' THEN
                       COALESCE(emp_garn.Pay_Period_Semi_Monthly_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'M' THEN
                       COALESCE(emp_garn.Pay_Period_Monthly_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'A' THEN
                       COALESCE(emp_garn.Pay_Period_Annual_Amount, 0)
                   ELSE
                       COALESCE(emp_garn.Pay_Period_Amt, 0)
               END AS payPeriodAmount,

               --COALESCE(emp_garn.pay_period_amt, 0) AS payPeriodAmount,
               COALESCE(emp_garn.amt_due, 0) AS amountDue,
               CASE
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'W' THEN
                       COALESCE(emp_garn.Pay_Period_Weekly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'BW' THEN
                       COALESCE(emp_garn.Pay_Period_Bi_Weekly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'SM' THEN
                       COALESCE(emp_garn.Pay_Period_Semi_Monthly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'M' THEN
                       COALESCE(emp_garn.Pay_Period_Monthly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'A' THEN
                       COALESCE(emp_garn.Pay_Period_Annual_Exempt_Amount, 0)
                   ELSE
                       COALESCE(emp_garn.Pay_Period_Exempt_Amt, 0)
               END AS payPeriodExemptAmount,

               --COALESCE(emp_garn.pay_period_exempt_amt, 0) AS payPeriodExemptAmount,
               COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) AS payCycle,
               emp_garn.received_668d AS received668D,
               COALESCE(emp_garn.final_amt, 0) AS finalAmount,
               COALESCE(emp_garn.state, '') AS state,
               COALESCE(emp_garn.ccpa_max, 0) AS ccpaMax,
               COALESCE(emp_garn.exempt_pct, 0) AS exemptPct,
               COALESCE(emp_garn.initial_amt, 0) AS initialAmount,
               COALESCE(emp_garn.multiple_orders, '') AS multipleOrders,
               COALESCE(emp_garn.lump_sum_pmt, 0) AS lumpSumAmount,
               COALESCE(emp_garn.exclude_s125, 0) AS isExcludeS125,
               COALESCE(emp_garn.is_exclude_401k, 0) AS isExclude401K,
               COALESCE(emp_garn.max_period_pct, 0) AS maxPeriodPct,
               COALESCE(emp_garn.max_order_pct, 0) AS maxOrderPct,
               CASE
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'W' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Weekly, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'BW' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Bi_Weekly, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'SM' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Semi_Monthly, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'M' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Monthly, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'A' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Annual, 0)
                   ELSE
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Weekly, 0)
               END AS minWageMultiplier,
               --COALESCE(emp_garn.min_wage_multiplier, 0) AS minWageMultiplier,
               COALESCE(emp_garn.credit_amt, 0) AS creditAmount,
               COALESCE(credit_garn_type.garnishment_type, '') AS creditGarnishmentType,
               CASE
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) > ' ' THEN
                       CASE
                           WHEN garn_type.garnishment_type_id IN ( 3, 4, 7, 8, 9, 10 ) THEN
                               COALESCE(min_wage.min_wage, 0.00) * min_wage_multiplier
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'W' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 30
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'BW'
                                OR COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'SM' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 60
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'M' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 120
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'Q' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 360
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'SA' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 720
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'A' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 1440
                           ELSE
                               COALESCE(min_wage.min_wage, 0.00) * min_wage_multiplier
                       END
                   ELSE
                       CASE
                           WHEN garn_type.garnishment_type_id IN ( 3, 4, 7, 8, 9, 10 ) THEN
                               COALESCE(min_wage.min_wage, 0.00) * min_wage_multiplier
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'W' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 30
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'BW'
                                OR emp.pay_frequency = 'SM' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 60
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'M' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 120
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'Q' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 360
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'SA' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 720
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'A' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 1440
                           ELSE
                               COALESCE(min_wage.min_wage, 0.00) * min_wage_multiplier
                       END
               END AS fedMinWage,
               CASE
                   WHEN tcd.is_zero_net = 1
                        AND garn_type.garnishment_type_id IN ( 3, 4, 7, 8, 9, 10 ) THEN
                       tcd.amount
                   ELSE
                       ps.net_amount
               END AS netAmount
        INTO #temp_garn
        FROM Capspay.Pr_Invoice_Group ig
            INNER JOIN Capspay.Ps_Pay_Sheet ps
                ON ig.invoice_group_id = ps.invoice_group_id
                   AND ps.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice inv
                ON ig.invoice_group_id = inv.invoice_group_id
                   AND inv.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch pb
                ON inv.invoice_id = pb.invoice_id
                   AND pb.is_deleted = 0
            INNER JOIN CapsPay.Cl_Project cp
                ON cp.project_id = pb.project_id
                   AND cp.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch
                ON ps.pay_sheet_id = tch.pay_sheet_id
                   AND tch.is_deleted = 0
                   AND tch.batch_id = pb.batch_id
                   AND ps.eor_employee_id = tch.eor_employee_id
            LEFT JOIN Capspay.Tc_Timecard_Deduction tcd
                ON tcd.timecard_header_id = tch.timecard_header_id
                   AND tcd.is_deleted = 0
            LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.timecard_header_id = tch.timecard_header_id
                   AND tcha.is_deleted = 0
                   AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                   AND
                   (
                       ISNULL(tch.timecard_header_adjusted_from_id, 0) = 0
                       OR tcha.is_adjust_eor = 1
                   )
                   AND tch.is_deleted = 0
            INNER JOIN Capspay.Em_Project_Employee proj_emp
                ON tch.project_employee_id = proj_emp.project_employee_id
                   AND proj_emp.is_deleted = 0
            INNER JOIN Capspay.Em_Employee cl_emp
                ON proj_emp.employee_id = cl_emp.employee_id
                   AND cl_emp.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee emp
                ON ps.eor_employee_id = emp.eor_employee_id
                   AND ig.eor_id = emp.eor_id
                   AND emp.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m
                ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                   AND emp_m.is_deleted = 0
            INNER JOIN Capspay.Aa_Employee_Type emp_type
                ON emp.employee_type_id = emp_type.employee_type_id
                   AND emp_type.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Garnishment emp_garn
                ON emp.eor_employee_id = emp_garn.eor_employee_id
                   --AND COALESCE(
                   --                IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                   --                IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                   --                emp.pay_frequency,''
                   --            ) = ISNULL(emp_garn.pay_cycle,'')
                   AND COALESCE(emp_garn.expiry_date, '2099-12-31') > @P_Pay_Date
            LEFT JOIN Capspay.Pr_Garnishment_Type garn_type
                ON garn_type.garnishment_type_id = emp_garn.garnishment_type_id
                   AND garn_type.is_deleted = 0
            LEFT JOIN Capspay.Pr_Garnishment_Type credit_garn_type
                ON credit_garn_type.garnishment_type_id = emp_garn.credit_garnishment_type_id
                   AND credit_garn_type.is_deleted = 0
                   AND
                   (
                       garn_type.garnishment_type NOT IN ( 'STATE', 'VEHICLE', 'SHERRIFF', 'DEBT' )
                       OR emp_garn.amt_due > 0.00
                   ) -- Ticket --2368 - Exclude State Levies with Zero Amount Due - PS 1/22/2014
                   AND emp_garn.is_active = 1
                   AND COALESCE(expiry_date, '2099-12-31') > @P_Pay_Date
                   AND emp_garn.is_deleted = 0
            LEFT OUTER JOIN Capspay.Hg_State_Min_Wage min_wage
                ON min_wage.state_code = 'FED'
                   AND min_wage.is_deleted = 0
        WHERE ig.invoice_group_id = @P_Invoice_Group_Id
              AND ISNULL(tcha.is_negative_adjustment, 0) = 0
              AND ISNULL(garn_type.garnishment_type, '') != 'IRS_LEVY'
              AND ISNULL(garn_type.garnishment_type, '') NOT IN ( 'SUPPORT','CHILD_SUPPORT', 'SPOUSE_SUPPORT' )
              AND ig.is_deleted = 0
              AND emp_garn.eor_employee_garnishment_id =
              (
                  SELECT TOP (1)
                         emp_Garn2.eor_employee_garnishment_id
                  FROM Capspay.Eo_Eor_Employee_Garnishment emp_Garn2
                      LEFT JOIN Capspay.Pr_Garnishment_Type garn_type2
                          ON garn_type2.garnishment_type_id = emp_Garn2.garnishment_type_id
                             AND garn_type.is_deleted = 0
                  WHERE emp_Garn2.eor_employee_garnishment_id = emp_garn.eor_employee_garnishment_id
                        AND garn_type2.garnishment_type = garn_type.garnishment_type
                        AND emp_Garn2.priority = emp_garn.priority
                        AND emp_Garn2.is_deleted = 0
                        AND emp_Garn2.is_active = 1
                        AND emp_Garn2.effective_date <= @P_Pay_Date
                  ORDER BY emp_Garn2.effective_date DESC
              )
              AND min_wage.effective_date =
              (
                  SELECT MAX(minWage2.effective_date)
                  FROM Capspay.Hg_State_Min_Wage minWage2
                  WHERE minWage2.state_code = 'FED'
                        AND minWage2.is_deleted = 0
                        AND minWage2.effective_date <= @P_Pay_Date
              )
        ORDER BY emp.eor_employee_id,
                 emp_type.employee_type,
                 payFrequency,
                 workPeriod,
                 emp_garn.priority,
                 emp_garn.eor_employee_garnishment_id,
                 ps.pay_sheet_id;

        --For Garnishment Type IRS Levy and Support, should show one record per employee irrespective of pay period
        SELECT DISTINCT
               emp.eor_employee_id AS eorEmployeeId,
               emp_m.ssn AS ssn,
               COALESCE(
                           IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                           IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                           emp.pay_frequency
                       ) AS payFrequency,
               emp_type.employee_type AS employeeType,
               emp_type.is_symmetry_nra AS isSymmetryNra,
               ps.pay_sheet_id AS paySheetId,
               -- pb.batch_id AS batchId,
               -- CONVERT(DATE, NULL) AS startOfWeek,
               -- NULL AS timecardHeaderId,
               NULL AS workPeriod,
               -- NULL AS workMonth,
               NULL AS workQuarter,
               NULL AS payPeriod,
               MONTH(ps.pay_date) AS payMonth,
               DATEPART(QUARTER, ps.pay_date) AS payQuarter,
               emp_garn.eor_employee_garnishment_id AS eorEmployeeGarnishmentId,
               emp_garn.priority AS priority,
               garn_type.garnishment_type AS garnishmentType,
               garn_type.garnishment_type_id AS garnishmentTypeId,
               CASE
                   WHEN garn_type.garnishment_type  IN ('SUPPORT', 'CHILD_SUPPORT') THEN
                       CONCAT(COALESCE(emp_garn.case_identifier, ''), ' ', COALESCE(emp_garn.order_identifier, ''))
                   ELSE
                       COALESCE(emp_garn.identifier, '')
               END AS garnIdentifier,
               CASE
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'W' THEN
                       COALESCE(emp_garn.Pay_Period_Weekly_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'BW' THEN
                       COALESCE(emp_garn.Pay_Period_Bi_Weekly_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'SM' THEN
                       COALESCE(emp_garn.Pay_Period_Semi_Monthly_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'M' THEN
                       COALESCE(emp_garn.Pay_Period_Monthly_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'A' THEN
                       COALESCE(emp_garn.Pay_Period_Annual_Amount, 0)
                   ELSE
                       COALESCE(emp_garn.Pay_Period_Amt, 0)
               END AS payPeriodAmount,
               --COALESCE(emp_garn.pay_period_amt, 0) AS payPeriodAmount,
               COALESCE(emp_garn.amt_due, 0) AS amountDue,
               CASE
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'W' THEN
                       COALESCE(emp_garn.Pay_Period_Weekly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'BW' THEN
                       COALESCE(emp_garn.Pay_Period_Bi_Weekly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'SM' THEN
                       COALESCE(emp_garn.Pay_Period_Semi_Monthly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'M' THEN
                       COALESCE(emp_garn.Pay_Period_Monthly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'A' THEN
                       COALESCE(emp_garn.Pay_Period_Annual_Exempt_Amount, 0)
                   ELSE
                       COALESCE(emp_garn.Pay_Period_Exempt_Amt, 0)
               END AS payPeriodExemptAmount,
               --COALESCE(emp_garn.pay_period_exempt_amt, 0) AS payPeriodExemptAmount,
               COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) AS payCycle,
               emp_garn.received_668d AS received668D,
               COALESCE(emp_garn.final_amt, 0) AS finalAmount,
               COALESCE(emp_garn.state, '') AS state,
               COALESCE(emp_garn.ccpa_max, 0) AS ccpaMax,
               COALESCE(emp_garn.exempt_pct, 0) AS exemptPct,
               COALESCE(emp_garn.initial_amt, 0) AS initialAmount,
               COALESCE(emp_garn.multiple_orders, '') AS multipleOrders,
               COALESCE(emp_garn.lump_sum_pmt, 0) AS lumpSumAmount,
               COALESCE(emp_garn.exclude_s125, 0) AS isExcludeS125,
               COALESCE(emp_garn.is_exclude_401k, 0) AS isExclude401K,
               COALESCE(emp_garn.max_period_pct, 0) AS maxPeriodPct,
               COALESCE(emp_garn.max_order_pct, 0) AS maxOrderPct,
               CASE
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'W' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Weekly, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'BW' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Bi_Weekly, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'SM' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Semi_Monthly, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'M' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Monthly, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'A' THEN
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Annual, 0)
                   ELSE
                       COALESCE(emp_garn.Minimum_Wage_Multiplier_Weekly, 0)
               END AS minWageMultiplier,
               --COALESCE(emp_garn.min_wage_multiplier, 0) AS minWageMultiplier,
               COALESCE(emp_garn.credit_amt, 0) AS creditAmount,
               COALESCE(credit_garn_type.garnishment_type, '') AS creditGarnishmentType,
               CASE
                   WHEN COALESCE(COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ), '') > ' ' THEN
                       CASE
                           WHEN garn_type.garnishment_type_id IN ( 3, 4, 7, 8, 9, 10 ) THEN
                               COALESCE(min_wage.min_wage, 0.00) * min_wage_multiplier
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'W' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 30
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'BW'
                                OR COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'SM' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 60
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'M' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 120
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'Q' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 360
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'SA' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 720
                           WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                   emp.pay_frequency
                               ) = 'A' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 1440
                           ELSE
                               COALESCE(min_wage.min_wage, 0.00) * min_wage_multiplier
                       END
                   ELSE
                       CASE
                           WHEN garn_type.garnishment_type_id IN ( 3, 4, 7, 8, 9, 10 ) THEN
                               COALESCE(min_wage.min_wage, 0.00) * min_wage_multiplier
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'W' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 30
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'BW'
                                OR COALESCE(
                                               IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                               IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                               emp.pay_frequency
                                           ) = 'SM' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 60
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'M' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 120
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'Q' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 360
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'SA' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 720
                           WHEN COALESCE(
                                            IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                            IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                                            emp.pay_frequency
                                        ) = 'A' THEN
                               COALESCE(min_wage.min_wage, 0.00) * 1440
                           ELSE
                               COALESCE(min_wage.min_wage, 0.00) * min_wage_multiplier
                       END
               END AS fedMinWage,
               ps.net_amount AS netAmount
        INTO #temp_garn_irs_support
        FROM Capspay.Pr_Invoice_Group ig
            INNER JOIN Capspay.Ps_Pay_Sheet ps
                ON ig.invoice_group_id = ps.invoice_group_id
                   AND ps.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice inv
                ON ig.invoice_group_id = inv.invoice_group_id
                   AND inv.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch
                ON ps.pay_sheet_id = tch.pay_sheet_id
                   AND tch.is_deleted = 0
                   AND ps.eor_employee_id = tch.eor_employee_id
            LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.timecard_header_id = tch.timecard_header_id
                   AND tcha.is_deleted = 0
                   AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                   AND
                   (
                       ISNULL(tch.timecard_header_adjusted_from_id, 0) = 0
                       OR tcha.is_adjust_eor = 1
                   )
                   AND tch.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch pb
                ON tch.batch_id = pb.batch_id
                   AND inv.invoice_id = pb.invoice_id
                   AND pb.is_deleted = 0
            INNER JOIN CapsPay.Cl_Project cp
                ON cp.project_id = pb.project_id
                   AND cp.is_deleted = 0
            INNER JOIN Capspay.Em_Project_Employee proj_emp
                ON tch.project_employee_id = proj_emp.project_employee_id
                   AND proj_emp.is_deleted = 0
            INNER JOIN Capspay.Em_Employee cl_emp
                ON proj_emp.employee_id = cl_emp.employee_id
                   AND cl_emp.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee emp
                ON ps.eor_employee_id = emp.eor_employee_id
                   AND ig.eor_id = emp.eor_id
                   AND emp.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m
                ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                   AND emp_m.is_deleted = 0
            INNER JOIN Capspay.Aa_Employee_Type emp_type
                ON emp.employee_type_id = emp_type.employee_type_id
                   AND emp_type.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Garnishment emp_garn
                ON emp.eor_employee_id = emp_garn.eor_employee_id
                   --AND COALESCE(
                   --                IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                   --                IIF(tch.timecard_type_id = 5, NULL, cp.pay_frequency),
                   --                emp.pay_frequency
                   --            ) = emp_garn.pay_cycle
                   AND COALESCE(emp_garn.expiry_date, '2099-12-31') > @P_Pay_Date
            LEFT JOIN Capspay.Pr_Garnishment_Type garn_type
                ON garn_type.garnishment_type_id = emp_garn.garnishment_type_id
                   AND garn_type.is_deleted = 0
            LEFT JOIN Capspay.Pr_Garnishment_Type credit_garn_type
                ON credit_garn_type.garnishment_type_id = emp_garn.credit_garnishment_type_id
                   AND credit_garn_type.is_deleted = 0
                   AND
                   (
                       garn_type.garnishment_type NOT IN ( 'STATE', 'VEHICLE', 'SHERRIFF', 'DEBT' )
                       OR emp_garn.amt_due > 0.00
                   ) -- Ticket --2368 - Exclude State Levies with Zero Amount Due - PS 1/22/2014
                   AND emp_garn.is_active = 1
                   AND COALESCE(expiry_date, '2099-12-31') > @P_Pay_Date
                   AND emp_garn.is_deleted = 0
            LEFT OUTER JOIN Capspay.Hg_State_Min_Wage min_wage
                ON min_wage.state_code = 'FED'
                   AND min_wage.is_deleted = 0
        WHERE ig.invoice_group_id = @P_Invoice_Group_Id
              AND ISNULL(tcha.is_negative_adjustment, 0) = 0
              AND ISNULL(garn_type.garnishment_type, '') IN ( 'IRS_LEVY', 'SUPPORT','CHILD_SUPPORT', 'SPOUSE_SUPPORT' )
              AND ig.is_deleted = 0
              AND emp_garn.eor_employee_garnishment_id =
              (
                  SELECT TOP (1)
                         emp_Garn2.eor_employee_garnishment_id
                  FROM Capspay.Eo_Eor_Employee_Garnishment emp_Garn2
                      LEFT JOIN Capspay.Pr_Garnishment_Type garn_type2
                          ON garn_type2.garnishment_type_id = emp_Garn2.garnishment_type_id
                             AND garn_type.is_deleted = 0
                  WHERE emp_Garn2.eor_employee_garnishment_id = emp_garn.eor_employee_garnishment_id
                        AND garn_type2.garnishment_type = garn_type.garnishment_type
                        AND emp_Garn2.priority = emp_garn.priority
                        AND emp_Garn2.is_deleted = 0
                        AND emp_Garn2.is_active = 1
                        AND emp_Garn2.effective_date <= @P_Pay_Date
                  ORDER BY emp_Garn2.effective_date DESC
              )
              AND min_wage.effective_date =
              (
                  SELECT MAX(minWage2.effective_date)
                  FROM Capspay.Hg_State_Min_Wage minWage2
                  WHERE minWage2.state_code = 'FED'
                        AND minWage2.is_deleted = 0
                        AND minWage2.effective_date <= @P_Pay_Date
              )
        ORDER BY emp.eor_employee_id,
                 emp_type.employee_type,
                 payFrequency,
                 workPeriod,
                 emp_garn.priority,
                 emp_garn.eor_employee_garnishment_id,
                 ps.pay_sheet_id;

        SELECT *
        INTO #zz_final_garn
        FROM #temp_garn
        UNION ALL
        SELECT *
        FROM #temp_garn_irs_support;

        SELECT DISTINCT
               t1.eoremployeeid,
               t1.garnishmenttypeid
        INTO #zz_final_garn_dist
        FROM #zz_final_garn t1;

        SELECT DISTINCT
               t1.eoremployeeid,
               t1.eoremployeegarnishmentid
        INTO #zz_final_garn_dist_garnishment
        FROM #zz_final_garn t1;

        SELECT *
        FROM
        (
            SELECT garn.workQuarter AS workQuarter,
                   garn.workPeriod AS workPeriod,
                   garn.state AS state,
                   garn.ssn AS ssn,
                   garn.received668d AS received668D,
                   garn.priority AS priority,
                   garn.paysheetid AS paySheetId,
                   garn.payQuarter AS payQuarter,
                   garn.payPeriodExemptAmount AS payPeriodExemptAmount,
                   garn.payPeriodAmount AS payPeriodAmount,
                   garn.payPeriod AS payPeriod,
                   garn.payMonth AS payMonth,
                   garn.payFrequency AS payFrequency,
                   garn.payCycle AS payCycle,
                   garn.netAmount AS netAmount,
                   garn.multipleOrders AS multipleOrders,
                   garn.minWageMultiplier AS minWageMultiplier,
                   garn.maxPeriodPct AS maxPeriodPct,
                   garn.maxOrderPct AS maxOrderPct,
                   garn.lumpSumAmount AS lumpSumAmount,
                   garn.issymmetrynra AS isSymmetryNra,
                   garn.isExcludeS125 AS isExcludeS125,
                   garn.isExclude401K AS isExclude401K,
                   garn.initialAmount AS initialAmount,
                   garn.garnishmenttypeid AS garnishmentTypeId,
                   garn.garnishmenttype AS garnishmentType,
                   garn.garnIdentifier AS garnIdentifier,
                   garn.finalAmount AS finalAmount,
                   garn.fedMinWage AS fedMinWage,
                   garn.exemptPct AS exemptPct,
                   garn.eoremployeeid AS eorEmployeeId,
                   garn.eoremployeegarnishmentid AS eorEmployeeGarnishmentId,
                   garn.employeetype AS employeeType,
                   garn.creditGarnishmentType AS creditGarnishmentType,
                   garn.creditAmount AS creditAmount,
                   garn.ccpaMax AS ccpaMax,
                   garn.amountDue AS amountDue,
                   COALESCE(ytd.ytdGarnishmentAmount, 0) AS ytdGarnishmentAmount,
                   (grs.totalGross - COALESCE(tax.totalTax, 0) - COALESCE(canadaTax, 0)) AS disposibleIncome,
                   COALESCE(periodCalcAmt.calculatedGarnishmentPeriodAmount, 0) AS calculatedGarnishmentPeriodAmount,
                   ISNULL(emp_garn_credit.amount, 0) AS garnishmentCreditAmount,
                   emp_garn_max.maximumGarnishmentPercent
            FROM #zz_final_garn garn
                INNER JOIN
                (
                    SELECT sheet.eor_employee_id,
                           SUM(tcg.g_gross) AS totalGross
                    FROM Capspay.Tc_Timecard_Gross tcg
                        INNER JOIN Capspay.Tc_Timecard_Header tch
                            ON tch.timecard_header_id = tcg.timecard_header_id
                        LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha
                            ON tcha.timecard_header_id = tch.timecard_header_id
                               AND tcha.is_deleted = 0
                        INNER JOIN Capspay.Ps_Pay_Sheet sheet
                            ON sheet.pay_sheet_id = tch.pay_sheet_id
                    WHERE tcg.is_deleted = 0
                          AND tch.is_deleted = 0
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                          AND sheet.is_deleted = 0
                          AND sheet.invoice_group_id = @P_Invoice_Group_Id
                          AND tcg.is_taxable = 1
                    GROUP BY sheet.eor_employee_id
                ) grs
                    ON grs.eor_employee_id = garn.eoremployeeid
                LEFT JOIN
                (
                    SELECT sheet.eor_employee_id,
                           SUM(tax.amount) AS totalTax
                    FROM Capspay.Ps_Eor_Tax tax
                        INNER JOIN Capspay.Tc_Timecard_Header tch
                            ON tch.timecard_header_id = tax.timecard_header_id
                        LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha
                            ON tcha.timecard_header_id = tch.timecard_header_id
                               AND tcha.is_deleted = 0
                        INNER JOIN Capspay.Ps_Pay_Sheet sheet
                            ON sheet.pay_sheet_id = tch.pay_sheet_id
                    WHERE tax.is_deleted = 0
                          AND tch.is_deleted = 0
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                          AND sheet.is_deleted = 0
                          AND sheet.invoice_group_id = @P_Invoice_Group_Id
                          AND tax.is_employee_tax = 1
                    GROUP BY sheet.eor_employee_id
                ) tax
                    ON tax.eor_employee_id = garn.eoremployeeid
                LEFT JOIN
                (
                    SELECT sheet.eor_employee_id,
                           SUM(tcd.amount) AS canadaTax
                    FROM Capspay.Tc_Timecard_Deduction tcd
                        INNER JOIN Capspay.Tc_Timecard_Header tch
                            ON tch.timecard_header_id = tcd.timecard_header_id
                        LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha
                            ON tcha.timecard_header_id = tch.timecard_header_id
                               AND tcha.is_deleted = 0
                        INNER JOIN Capspay.Ps_Pay_Sheet sheet
                            ON sheet.pay_sheet_id = tch.pay_sheet_id
                        INNER JOIN Capspay.Pr_Deduction_Type pd
                            ON pd.deduction_type_id = tcd.deduction_type_id
                               AND pd.is_deleted = 0
                    WHERE tcd.is_deleted = 0
                          AND tch.is_deleted = 0
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                          AND sheet.is_deleted = 0
                          AND sheet.invoice_group_id = @P_Invoice_Group_Id
                          AND pd.deduction_class_id = 13
                    GROUP BY sheet.eor_employee_id
                ) can_tax
                    ON can_tax.eor_employee_id = garn.eoremployeeid
                LEFT JOIN
                (
                    SELECT sheet.eor_employee_id,
                           t1.eoremployeegarnishmentid,
                           SUM(pd.amount) AS ytdGarnishmentAmount
                    FROM Capspay.Ps_Deduction pd
                        INNER JOIN Capspay.Ps_Pay_Sheet sheet
                            ON sheet.pay_sheet_id = pd.pay_sheet_id
                        INNER JOIN Capspay.Pr_Invoice_Group ig
                            ON ig.invoice_group_id = sheet.invoice_group_id
                        INNER JOIN #zz_final_garn_dist_garnishment t1
                            ON t1.eoremployeeid = sheet.eor_employee_id
                               AND t1.eoremployeegarnishmentid = pd.eor_employee_garnishment_id
                    WHERE pd.is_deleted = 0
                          AND sheet.is_deleted = 0
                          AND ig.is_deleted = 0
                          AND ig.is_checks_printed = 1
                    GROUP BY sheet.eor_employee_id,
                             t1.eoremployeegarnishmentid
                ) ytd
                    ON ytd.eor_employee_id = garn.eoremployeeid
                       AND ytd.eoremployeegarnishmentid = garn.eoremployeegarnishmentid
                LEFT JOIN
                (
                    SELECT sheet.eor_employee_id,
                           t1.eoremployeegarnishmentid,
                           t1.workPeriod,
                           SUM(pd.amount) AS calculatedGarnishmentPeriodAmount
                    FROM Capspay.Ps_Deduction pd
                        INNER JOIN Capspay.Ps_Pay_Sheet sheet
                            ON sheet.pay_sheet_id = pd.pay_sheet_id
                        INNER JOIN Capspay.Pr_Invoice_Group ig
                            ON ig.invoice_group_id = sheet.invoice_group_id
                        INNER JOIN Capspay.Eo_Eor_Employee eo
                            ON eo.eor_employee_id = sheet.eor_employee_id
                        INNER JOIN #temp_garn t1
                            ON t1.eoremployeeid = sheet.eor_employee_id
                               AND t1.eoremployeegarnishmentid = pd.eor_employee_garnishment_id
                    WHERE sheet.is_deleted = 0
                          AND pd.is_deleted = 0
                          AND eo.is_deleted = 0
                          AND ig.is_deleted = 0
                          AND sheet.invoice_group_id != @P_Invoice_Group_Id
                          AND ig.is_checks_printed = 1
                          AND t1.workPeriod = pd.work_period
                    GROUP BY sheet.eor_employee_id,
                             t1.eoremployeegarnishmentid,
                             t1.workPeriod
                ) periodCalcAmt
                    ON periodCalcAmt.eor_employee_id = garn.eoremployeeid
                       AND periodCalcAmt.eoremployeegarnishmentid = garn.eoremployeegarnishmentid
                       AND periodCalcAmt.workPeriod = garn.workPeriod
                LEFT JOIN
                (
                    SELECT t1.eoremployeeid,
                           t1.garnishmenttypeid,
                           SUM(garn_cred.amount) AS amount
                    FROM Capspay.Eo_Eor_Employee_Garnishment_Credit garn_cred
                        INNER JOIN #zz_final_garn_dist t1
                            ON t1.eoremployeeid = garn_cred.eor_employee_id
                               AND t1.garnishmenttypeid = garn_cred.garnishment_type_id
                    WHERE garn_cred.is_deleted = 0
                    GROUP BY t1.eoremployeeid,
                             t1.garnishmenttypeid
                ) emp_garn_credit
                    ON garn.eoremployeeid = emp_garn_credit.eoremployeeid
                       AND garn.garnishmenttypeid = emp_garn_credit.garnishmenttypeid
                INNER JOIN
                (
                    SELECT t1.eoremployeeid,
                           t1.garnishmenttypeid,
                           MAX(t1.ccpaMax) AS maximumGarnishmentPercent
                    FROM #zz_final_garn t1
                    GROUP BY t1.eoremployeeid,
                             t1.garnishmenttypeid
                ) emp_garn_max
                    ON emp_garn_max.eoremployeeid = garn.eoremployeeid
                       AND emp_garn_max.garnishmenttypeid = garn.garnishmenttypeid
            WHERE garn.state != 'NYM'
            UNION ALL
            SELECT garn.workQuarter AS workQuarter,
                   garn.workPeriod AS workPeriod,
                   garn.state AS state,
                   garn.ssn AS ssn,
                   garn.received668d AS received668D,
                   garn.priority AS priority,
                   garn.paysheetid AS paySheetId,
                   garn.payQuarter AS payQuarter,
                   garn.payPeriodExemptAmount AS payPeriodExemptAmount,
                   garn.payPeriodAmount AS payPeriodAmount,
                   garn.payPeriod AS payPeriod,
                   garn.payMonth AS payMonth,
                   garn.payFrequency AS payFrequency,
                   garn.payCycle AS payCycle,
                   garn.netAmount AS netAmount,
                   garn.multipleOrders AS multipleOrders,
                   garn.minWageMultiplier AS minWageMultiplier,
                   garn.maxPeriodPct AS maxPeriodPct,
                   garn.maxOrderPct AS maxOrderPct,
                   garn.lumpSumAmount AS lumpSumAmount,
                   garn.issymmetrynra AS isSymmetryNra,
                   garn.isExcludeS125 AS isExcludeS125,
                   garn.isExclude401K AS isExclude401K,
                   garn.initialAmount AS initialAmount,
                   garn.garnishmenttypeid AS garnishmentTypeId,
                   garn.garnishmenttype AS garnishmentType,
                   garn.garnIdentifier AS garnIdentifier,
                   garn.finalAmount AS finalAmount,
                   garn.fedMinWage AS fedMinWage,
                   garn.exemptPct AS exemptPct,
                   garn.eoremployeeid AS eorEmployeeId,
                   garn.eoremployeegarnishmentid AS eorEmployeeGarnishmentId,
                   garn.employeetype AS employeeType,
                   garn.creditGarnishmentType AS creditGarnishmentType,
                   garn.creditAmount AS creditAmount,
                   garn.ccpaMax AS ccpaMax,
                   garn.amountDue AS amountDue,
                   COALESCE(ytd.ytdGarnishmentAmount, 0) AS ytdGarnishmentAmount,
                   nym.gross AS disposibleIncome,
                   COALESCE(periodCalcAmt.calculatedGarnishmentPeriodAmount, 0) AS calculatedGarnishmentPeriodAmount,
                   ISNULL(emp_garn_credit.amount, 0) AS garnishmentCreditAmount,
                   emp_garn_max.maximumGarnishmentPercent
            FROM #zz_final_garn garn
                INNER JOIN #tmp_ny_wages nym
                    ON garn.eoremployeeid = nym.eor_employee_id
                LEFT JOIN
                (
                    SELECT sheet.eor_employee_id,
                           t1.eoremployeegarnishmentid,
                           t1.workPeriod,
                           SUM(pd.amount) AS calculatedGarnishmentPeriodAmount
                    FROM Capspay.Ps_Deduction pd
                        INNER JOIN Capspay.Ps_Pay_Sheet sheet
                            ON sheet.pay_sheet_id = pd.pay_sheet_id
                        INNER JOIN Capspay.Pr_Invoice_Group ig
                            ON ig.invoice_group_id = sheet.invoice_group_id
                        INNER JOIN Capspay.Eo_Eor_Employee eo
                            ON eo.eor_employee_id = sheet.eor_employee_id
                        INNER JOIN #temp_garn t1
                            ON t1.eoremployeeid = sheet.eor_employee_id
                               AND t1.eoremployeegarnishmentid = pd.eor_employee_garnishment_id
                    WHERE sheet.is_deleted = 0
                          AND pd.is_deleted = 0
                          AND eo.is_deleted = 0
                          AND ig.is_deleted = 0
                          AND sheet.invoice_group_id != @P_Invoice_Group_Id
                          AND ig.is_checks_printed = 1
                          AND t1.workPeriod = pd.work_period
                    GROUP BY sheet.eor_employee_id,
                             t1.eoremployeegarnishmentid,
                             t1.workPeriod
                ) periodCalcAmt
                    ON periodCalcAmt.eor_employee_id = garn.eoremployeeid
                       AND periodCalcAmt.eoremployeegarnishmentid = garn.eoremployeegarnishmentid
                       AND periodCalcAmt.workPeriod = garn.workPeriod
                LEFT JOIN
                (
                    SELECT t1.eoremployeeid,
                           t1.garnishmenttypeid,
                           SUM(garn_cred.amount) AS amount
                    FROM Capspay.Eo_Eor_Employee_Garnishment_Credit garn_cred
                        INNER JOIN #zz_final_garn_dist t1
                            ON t1.eoremployeeid = garn_cred.eor_employee_id
                               AND t1.garnishmenttypeid = garn_cred.garnishment_type_id
                    WHERE garn_cred.is_deleted = 0
                    GROUP BY t1.eoremployeeid,
                             t1.garnishmenttypeid
                ) emp_garn_credit
                    ON garn.eoremployeeid = emp_garn_credit.eoremployeeid
                       AND garn.garnishmenttypeid = emp_garn_credit.garnishmenttypeid
                LEFT JOIN
                (
                    SELECT sheet.eor_employee_id,
                           t1.eoremployeegarnishmentid,
                           SUM(pd.amount) AS ytdGarnishmentAmount
                    FROM Capspay.Ps_Deduction pd
                        INNER JOIN Capspay.Ps_Pay_Sheet sheet
                            ON sheet.pay_sheet_id = pd.pay_sheet_id
                        INNER JOIN Capspay.Pr_Invoice_Group ig
                            ON ig.invoice_group_id = sheet.invoice_group_id
                        INNER JOIN #zz_final_garn_dist_garnishment t1
                            ON t1.eoremployeeid = sheet.eor_employee_id
                               AND t1.eoremployeegarnishmentid = pd.eor_employee_garnishment_id
                    WHERE pd.is_deleted = 0
                          AND sheet.is_deleted = 0
                          AND ig.is_deleted = 0
                          AND ig.is_checks_printed = 1
                    GROUP BY sheet.eor_employee_id,
                             t1.eoremployeegarnishmentid
                ) ytd
                    ON ytd.eor_employee_id = garn.eoremployeeid
                       AND ytd.eoremployeegarnishmentid = garn.eoremployeegarnishmentid
                INNER JOIN
                (
                    SELECT t1.eoremployeeid,
                           t1.garnishmenttypeid,
                           MAX(t1.ccpaMax) AS maximumGarnishmentPercent
                    FROM #zz_final_garn t1
                    GROUP BY t1.eoremployeeid,
                             t1.garnishmenttypeid
                ) emp_garn_max
                    ON emp_garn_max.eoremployeeid = garn.eoremployeeid
                       AND emp_garn_max.garnishmenttypeid = garn.garnishmenttypeid
            WHERE garn.state = 'NYM'
        ) AS a
        ORDER BY eoremployeeid,
                 priority;
    END TRY
    BEGIN CATCH
        SET @V_Error = ERROR_NUMBER();
        SET @V_Error_Msg = ERROR_MESSAGE();

        RAISERROR('Error Code: %d. %s', 16, 1, @V_Error, @V_Error_Msg);
    END CATCH;
END;

GO
