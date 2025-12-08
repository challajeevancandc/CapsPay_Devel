SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO


CREATE PROCEDURE [CapsPay].[usp_gtn_employee_totals_for_period_by_union_ded_eff_date]
    @P_Invoice_Group_Id BIGINT,
    @P_Timecard_Header_Id BIGINT,
    @P_Eor_Employee_Id INT,
    @P_Union_Contract_Id SMALLINT,
    @P_Employee_Type_Id SMALLINT,
    @P_Union_Local_Id INT,
    @P_Work_Period INT,
    @P_Effective_Date DATE,
    @P_Deduction_Type_Id INT
AS
SPROC:

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY
        IF @P_Invoice_Group_Id IS NULL
           OR @P_Timecard_Header_Id IS NULL
           OR @P_Eor_Employee_Id IS NULL
            RETURN;
        DROP TABLE IF EXISTS #tmp_gross_lines_one;
        SELECT *
        INTO #tmp_gross_lines_one
        FROM
        (
            SELECT DISTINCT
                   IIF(cont_ded.Is_Calc_On_Presumed_Sal = 1 AND scale_rate.Is_Presumed_Salary = 1,
                    NULL,
                    tcg.Timecard_Gross_Id) AS Timecard_Gross_Id,
                   NULL AS Timecard_Expense_Id,
                   NULL AS Timecard_Other_Pay_Id,
                   tch.Timecard_Header_Id,
                   tcd.Timecard_Day_Id,
                   cont.Contract_Id,
                   un.Union_Local_Id,
                   ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date,
                   tcg.G_Gross AS pay_amount,
                   tcg.G_Mult AS multiplier,
                   tcg.Actual_Work_Hours,
                   tcg.Scale,
                   tcg.Is_Taxable,
                   tcg.Is_Pensionable AS is_fringeable,
                   tcg.Is_Vacationable AS is_vacation,
                   tcg.Is_Holidayable AS is_holiday,
                   tcg.Is_Feesable,
                   tcg.G_Hours AS pay_units,
                   tcg.Hourly_Scale_Rate,
                   tcg.Benefit_Hourly_Scale_Rate,
                   tcg.Pay_Type_Id,
                   tcg.Pay_Type_Code AS Pay_Type_Code,
                   tcg.Is_Deleted,
                   scale_rate.Is_Presumed_Salary,
                   scale_rate.Presumed_Salary,
                   IIF(
                       ISNULL(cont_ded.Is_Calc_On_Presumed_Sal, 0) = 1
                       AND ISNULL(scale_rate.Is_Presumed_Salary, 0) = 1,
                       (ROW_NUMBER() OVER (PARTITION BY tcg.Work_Start_Date
                                           ORDER BY tcg.Is_Pensionable DESC,
                                                    tcg.Work_Start_Date
                                          )
                       ),
                       0) AS Work_Start_Date_Partition
            FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
                INNER JOIN CapsPay.Tc_Timecard_Day tcd (NOLOCK)
                    ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg (NOLOCK)
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                       AND tcg.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Contract cont (NOLOCK)
                    ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
                       AND cont.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un (NOLOCK)
                    ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                       AND un.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Scale_Rate scale_rate
                    ON tcg.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                       AND scale_rate.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND
                       (
                           @P_Union_Contract_Id IS NULL
                           OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       )
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract_Deduction cont_ded
                    ON cont_ded.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND cont_ded.Is_Deleted = 0
            WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND tch.Is_Deleted = 0
                  AND cont_ded.Deduction_Type_Id = @P_Deduction_Type_Id
                  AND scale_rate.Scale_Rate_Id =
                  (
                      SELECT TOP (1)
                             t2.Scale_Rate_Id
                      FROM CapsPay.Hg_Scale_Rate t2
                      WHERE t2.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                            AND t2.Is_Deleted = 0
                            AND t2.Effective_Date <= ISNULL(tcg.Work_Start_Date, tcd.G_Date)
                      ORDER BY t2.Effective_Date DESC,
                               t2.Updated_On DESC,
                               t2.Scale_Rate_Id DESC
                  )
            UNION ALL
            SELECT DISTINCT
                   IIF(cont_ded.Is_Calc_On_Presumed_Sal = 1 AND scale_rate.Is_Presumed_Salary = 1,
                    NULL,
                    tcg.Timecard_Gross_Id) AS Timecard_Gross_Id,
                   NULL,
                   NULL,
                   tch.Timecard_Header_Id,
                   NULL AS timecard_day_id,
                   cont.Contract_Id,
                   un.Union_Local_Id,
                   tcg.Work_Start_Date AS Work_Start_Date,
                   tcg.G_Gross AS pay_amount,
                   tcg.G_Mult AS multiplier,
                   tcg.Actual_Work_Hours,
                   tcg.Scale,
                   tcg.Is_Taxable,
                   tcg.Is_Pensionable AS is_fringeable,
                   tcg.Is_Vacationable AS is_vacation,
                   tcg.Is_Holidayable AS is_holiday,
                   tcg.Is_Feesable,
                   tcg.G_Hours AS pay_units,
                   tcg.Hourly_Scale_Rate,
                   tcg.Benefit_Hourly_Scale_Rate,
                   tcg.Pay_Type_Id,
                   tcg.Pay_Type_Code AS Pay_Type_Code,
                   tcg.Is_Deleted,
                   scale_rate.Is_Presumed_Salary,
                   scale_rate.Presumed_Salary,
                   IIF(
                       ISNULL(cont_ded.Is_Calc_On_Presumed_Sal, 0) = 1
                       AND ISNULL(scale_rate.Is_Presumed_Salary, 0) = 1,
                       (ROW_NUMBER() OVER (PARTITION BY tcg.Work_Start_Date
                                           ORDER BY tcg.Is_Pensionable DESC,
                                                    tcg.Work_Start_Date
                                          )
                       ),
                       0) AS Work_Start_Date_Partition
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.Tc_Timecard_Day tcd (NOLOCK)
                    ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Contract cont (NOLOCK)
                    ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
                       AND cont.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un (NOLOCK)
                    ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                       AND un.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Scale_Rate scale_rate
                    ON tcg.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                       AND scale_rate.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND
                       (
                           @P_Union_Contract_Id IS NULL
                           OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       )
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract_Deduction cont_ded
                    ON cont_ded.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND cont_ded.Is_Deleted = 0
            WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND tch.Is_Deleted = 0
                  AND cont_ded.Deduction_Type_Id = @P_Deduction_Type_Id
                  AND tcg.Timecard_Day_Id IS NULL
                  AND scale_rate.Scale_Rate_Id =
                  (
                      SELECT TOP (1)
                             t2.Scale_Rate_Id
                      FROM CapsPay.Hg_Scale_Rate t2
                      WHERE t2.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                            AND t2.Is_Deleted = 0
                            AND t2.Effective_Date <= ISNULL(tcg.Work_Start_Date, tcd.G_Date)
                      ORDER BY t2.Effective_Date DESC,
                               t2.Updated_On DESC,
                               t2.Scale_Rate_Id DESC
                  )
            UNION ALL
            SELECT DISTINCT
                   NULL,
                   IIF(cont_ded.Is_Calc_On_Presumed_Sal = 1 AND scale_rate.Is_Presumed_Salary = 1,
                    NULL,
                    tce.Timecard_Expense_Id) AS Timecard_Expense_Id,
                   NULL,
                   tch.Timecard_Header_Id,
                   NULL AS timecard_day_id,
                   cont.Contract_Id,
                   un.Union_Local_Id,
                   tce.Expense_Date AS Work_Start_Date,
                   tce.Expense_Amount AS pay_amount,
                   100 AS multiplier,
                   0 AS actual_work_hours,
                   tce.Scale AS scale,
                   tce.Is_Taxable,
                   tce.Is_Fringeable AS is_fringeable,
                   tce.Is_Vacation AS is_vacation,
                   tce.Is_Holiday AS is_holiday,
                   tce.Is_Feesable AS is_feesable,
                   tce.Expense_Quantity AS pay_units,
                   0 AS hourly_scale_rate,
                   0 AS benefit_hourly_scale_rate,
                   tce.Pay_Type_Id,
                   exp_def.Expense_Code AS Pay_Type_Code,
                   tce.Is_Deleted,
                   scale_rate.Is_Presumed_Salary,
                   scale_rate.Presumed_Salary,
                   IIF(
                       ISNULL(cont_ded.Is_Calc_On_Presumed_Sal, 0) = 1
                       AND ISNULL(scale_rate.Is_Presumed_Salary, 0) = 1,
                       (ROW_NUMBER() OVER (PARTITION BY tcg.Work_Start_Date
                                           ORDER BY tce.Is_Fringeable DESC,
                                                    tcg.Work_Start_Date
                                          )
                       ),
                       0) AS Work_Start_Date_Partition
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.Tc_Timecard_Day tcd (NOLOCK)
                    ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Expense tce
                    ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tce.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Contract cont (NOLOCK)
                    ON cont.Contract_Id = tch.Contract_Id
                       AND cont.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un (NOLOCK)
                    ON un.Union_Local_Id = tch.Union_Local_Id
                       AND un.Is_Deleted = 0
                INNER JOIN CapsPay.As_Expense_Definition exp_def (NOLOCK)
                    ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                       AND exp_def.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Scale_Rate scale_rate
                    ON tce.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                       AND scale_rate.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND
                       (
                           @P_Union_Contract_Id IS NULL
                           OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       )
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract_Deduction cont_ded
                    ON cont_ded.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND cont_ded.Is_Deleted = 0
            WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND tch.Is_Deleted = 0
                  AND cont_ded.Deduction_Type_Id = @P_Deduction_Type_Id
                  AND scale_rate.Scale_Rate_Id =
                  (
                      SELECT TOP (1)
                             t2.Scale_Rate_Id
                      FROM CapsPay.Hg_Scale_Rate t2
                      WHERE t2.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                            AND t2.Is_Deleted = 0
                            AND t2.Effective_Date <= ISNULL(tce.Expense_Date, tcd.G_Date)
                      ORDER BY t2.Effective_Date DESC,
                               t2.Updated_On DESC,
                               t2.Scale_Rate_Id DESC
                  )
            UNION ALL
            SELECT DISTINCT
                   NULL,
                   NULL,
                   IIF(cont_ded.Is_Calc_On_Presumed_Sal = 1 AND scale_rate.Is_Presumed_Salary = 1,
                    NULL,
                    tco.Timecard_Other_Pay_Id) AS Timecard_Other_Pay_Id,
                   tch.Timecard_Header_Id,
                   NULL AS timecard_day_id,
                   cont.Contract_Id,
                   un.Union_Local_Id,
                   tco.Other_Pay_Date AS Work_Start_Date,
                   tco.Other_Pay_Total_Gross AS pay_amount,
                   100 AS multiplier,
                   0 AS actual_work_hours,
                   tco.Scale AS scale,
                   tco.Is_Taxable AS is_taxable,
                   tco.Is_Fringeable AS is_fringeable,
                   tco.Is_Vacation AS is_vacation,
                   tco.Is_Holiday AS is_holiday,
                   tco.Is_Feesable AS is_feesable,
                   tco.Other_Pay_Quantity AS pay_units,
                   0 AS hourly_scale_rate,
                   0 AS benefit_hourly_scale_rate,
                   tco.Pay_Type_Id,
                   other_pay_def.Other_Pay_Code AS Pay_Type_Code,
                   tco.Is_Deleted,
                   scale_rate.Is_Presumed_Salary,
                   scale_rate.Presumed_Salary,
                   IIF(
                       ISNULL(cont_ded.Is_Calc_On_Presumed_Sal, 0) = 1
                       AND ISNULL(scale_rate.Is_Presumed_Salary, 0) = 1,
                       (ROW_NUMBER() OVER (PARTITION BY tcg.Work_Start_Date
                                           ORDER BY tco.Is_Fringeable DESC,
                                                    tcg.Work_Start_Date
                                          )
                       ),
                       0) AS Work_Start_Date_Partition
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.Tc_Timecard_Day tcd (NOLOCK)
                    ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                    ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tco.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Contract cont (NOLOCK)
                    ON cont.Contract_Id = tch.Contract_Id
                       AND cont.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un (NOLOCK)
                    ON un.Union_Local_Id = tch.Union_Local_Id
                       AND un.Is_Deleted = 0
                INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def (NOLOCK)
                    ON other_pay_def.Other_Pay_Definition_Id = tco.Other_Pay_Definition_Id
                       AND other_pay_def.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Scale_Rate scale_rate
                    ON tco.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                       AND scale_rate.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND
                       (
                           @P_Union_Contract_Id IS NULL
                           OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       )
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract_Deduction cont_ded
                    ON cont_ded.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND cont_ded.Is_Deleted = 0
            WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND tch.Is_Deleted = 0
                  AND cont_ded.Deduction_Type_Id = @P_Deduction_Type_Id
                  AND scale_rate.Scale_Rate_Id =
                  (
                      SELECT TOP (1)
                             t2.Scale_Rate_Id
                      FROM CapsPay.Hg_Scale_Rate t2
                      WHERE t2.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                            AND t2.Is_Deleted = 0
                            AND t2.Effective_Date <= ISNULL(tco.Other_Pay_Date, tcd.G_Date)
                      ORDER BY t2.Effective_Date DESC,
                               t2.Updated_On DESC,
                               t2.Scale_Rate_Id DESC
                  )
        ) AS tcg;

        DROP TABLE IF EXISTS #tmp_gross_lines;
        SELECT *
        INTO #tmp_gross_lines
        FROM
        (
            SELECT *
            FROM #tmp_gross_lines_one
            WHERE Work_Start_Date_Partition = 1
            UNION ALL
            SELECT *
            FROM #tmp_gross_lines_one
            WHERE Work_Start_Date_Partition = 0
        ) AS presumedsalarypartation;


        CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines (Timecard_Header_Id);


        DROP TABLE IF EXISTS #tmp_gtn_employee_totals_for_period;

        SELECT *
        INTO #tmp_gtn_employee_totals_for_period
        FROM
        (
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Taxable Gross' AS wageType,
                   SUM(tcg.pay_amount) AS payAmount,
                   CASE
                       WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                            AND tcg.Is_Presumed_Salary = 1 THEN
                           tcg.Presumed_Salary
                       ELSE
                           0
                   END presumedSalary
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                --                                       AND Pb.is_deleted = 0
                --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                --                                               AND Tcd.is_deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       --AND tcd.timecard_day_id = tcg.timecard_day_id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND tcg.Is_Taxable = 1
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date,
                     CASE
                         WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                              AND tcg.Is_Presumed_Salary = 1 THEN
                             tcg.Presumed_Salary
                         ELSE
                             0
                     END
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Gross' AS wageType,
                   SUM(tcg.pay_amount) AS payAmount,
                   CASE
                       WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                            AND tcg.Is_Presumed_Salary = 1 THEN
                           tcg.Presumed_Salary
                       ELSE
                           0
                   END presumedSalary
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date,
                     CASE
                         WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                              AND tcg.Is_Presumed_Salary = 1 THEN
                             tcg.Presumed_Salary
                         ELSE
                             0
                     END
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Gross 1X' AS wageType,
                            SUM(CASE
                             WHEN ptype.Description = 'STRAIGHT-TIME'
		                           AND ptype.is_fringeable = 1
		                           AND tcg.scale = 1.00
	                           THEN tcg.pay_amount						  
		                      ELSE 0.00 END) AS payAmount,
                   CASE
                       WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                            AND tcg.Is_Presumed_Salary = 1
                            AND ptype.Pay_Type = '10' THEN
                           tcg.Presumed_Salary
                       ELSE
                           0
                   END
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                INNER JOIN CapsPay.Pr_Pay_Type ptype
                    ON ptype.Pay_Type_Id = tcg.Pay_Type_Id
                       AND ptype.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un
                    ON ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un.Union_Local_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date,
                     CASE
                         WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                              AND tcg.Is_Presumed_Salary = 1
                              AND ptype.Pay_Type = '10' THEN
                             tcg.Presumed_Salary
                         ELSE
                             0
                     END
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Hours' AS wageType,
                   SUM(Actual_Work_Hours) AS payAmount,
                   0 AS presumedSalary
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND tcg.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Pay_Type ppt
                    ON tcg.Pay_Type_Id = ppt.Pay_Type_Id
                       AND ppt.Is_Deleted = 0
                       AND ppt.Is_Fringeable = 1
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Hours 1X' AS wageType,
                   SUM(Actual_Work_Hours) AS payAmount,
                   0 AS presumedSalary
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND tcg.Scale = 1.00
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       --  AND emp_type.employee_type = @Employee_Type  
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        Emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        Emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        Emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        Emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        Emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        Emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        Emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        Emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Pensionable Gross' AS wageType,
                   SUM(IIF(tcg.is_fringeable=1,tcg.pay_amount,0)) AS payAmount,
                   CASE
                       WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                            AND tcg.Is_Presumed_Salary = 1
                            AND tcg.is_fringeable = 1 THEN
                           tcg.Presumed_Salary
                       ELSE
                           0
                   END AS presumedSalary
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract Un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = Un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = Un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = Un_cont.Union_Contract_Id
                       AND Un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee Emp
                    ON tch.Eor_Employee_Id = Emp.Eor_Employee_Id
                       AND ig.Eor_Id = Emp.Eor_Id
                       AND Emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND Emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type Emp_type
                    ON Emp.Employee_Type_Id = Emp_type.Employee_Type_Id
                       --  AND emp_type.employee_type = @Employee_Type  
                       AND Emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = Un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = Un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      Emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      Emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      Emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      Emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      Emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      Emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      Emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      Emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          Emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          Emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          Emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          Emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          Emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          Emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          Emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          Emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date,
                     CASE
                         WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                              AND tcg.Is_Presumed_Salary = 1
                              AND tcg.is_fringeable = 1 THEN
                             tcg.Presumed_Salary
                         ELSE
                             0
                     END
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Scale Gross' AS wageType,
                   --  SUM(tcg.hourly_scale_rate * tcg.pay_units * tcg.scale) AS payAmount
                   SUM(   CASE
                              WHEN COALESCE((tcg.Hourly_Scale_Rate), 0.00) > 0 THEN
                                  CONVERT(
                                             INT,
                                             ROUND(COALESCE(tcg.Hourly_Scale_Rate, 0.00) * tcg.pay_units * tcg.Scale, 2)
                                         )
                              ELSE
                                  CONVERT(
                                             INT,
                                             ROUND(
                                                      COALESCE(tcg.Benefit_Hourly_Scale_Rate, 0.00) * tcg.pay_units
                                                      * tcg.Scale,
                                                      2
                                                  )
                                         )
                          END
                      ) AS payAmount,
                   CASE
                       WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                            AND tcg.Is_Presumed_Salary = 1 THEN
                           tcg.Presumed_Salary
                       ELSE
                           0
                   END
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Feesable = 1
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = Un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      tcg.is_vacation != 1
                      AND tcg.is_holiday != 1
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date,
                     CASE
                         WHEN tcg.Pay_Type_Code NOT LIKE 'FR%'
                              AND tcg.Is_Presumed_Salary = 1 THEN
                             tcg.Presumed_Salary
                         ELSE
                             0
                     END
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Vac' AS wageType,
                   SUM(tcg.pay_amount) AS payAmount,
                   0 AS presumedSalary
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND (tcg.is_vacation = 1)
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Hol' AS wageType,
                   SUM(tcg.pay_amount) AS payAmount,
                   0 AS presumedSalary
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND (tcg.is_holiday = 1)
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date
            UNION ALL
            SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
                   tcg.Work_Start_Date,
                   CASE
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'D' THEN
                           Work_Period_D
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'W' THEN
                           Work_Period_W
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'BW' THEN
                           Work_Period_Bw
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SM' THEN
                           Work_Period_Sm
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'M' THEN
                           Work_Period_M
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'Q' THEN
                           Work_Period_Q
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'SA' THEN
                           Work_Period_Sa
                       WHEN COALESCE(
                                        IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                        IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                        emp.Pay_Frequency
                                    ) = 'A' THEN
                           Work_Period_A
                       ELSE
                           Work_Period_W
                   END AS workPeriod,
                   'Days' AS wageType,
                   COUNT(DISTINCT tcg.Timecard_Day_Id) AS payAmount,
                   0 AS presumedSalary
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND ps.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                       AND tcha.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN #tmp_gross_lines tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND
                       (
                           @P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
                       )
                       AND tcg.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
                       AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
                       AND @P_Union_Contract_Id IS NOT NULL
                       AND @P_Union_Contract_Id = un_cont.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp
                    ON tch.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND ig.Eor_Id = emp.Eor_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type emp_type
                    ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                       --  AND emp_type.employee_type = @Employee_Type  
                       AND emp_type.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND 0 = proj.Is_Deleted
            --INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND
                  (
                      @P_Union_Contract_Id IS NULL
                      OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
                  )
                  AND
                  (
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'D'
                          AND Work_Period_D = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'W'
                          AND Work_Period_W = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'BW'
                          AND Work_Period_Bw = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SM'
                          AND Work_Period_Sm = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'M'
                          AND Work_Period_M = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'Q'
                          AND Work_Period_Q = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'SA'
                          AND Work_Period_Sa = @P_Work_Period
                      )
                      OR
                      (
                          COALESCE(
                                      IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                      IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                      emp.Pay_Frequency
                                  ) = 'A'
                          AND Work_Period_A = @P_Work_Period
                      )
                      OR (Work_Period_W = @P_Work_Period)
                  )
            GROUP BY CASE
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'D' THEN
                             Work_Period_D
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'W' THEN
                             Work_Period_W
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'BW' THEN
                             Work_Period_Bw
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SM' THEN
                             Work_Period_Sm
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'M' THEN
                             Work_Period_M
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'Q' THEN
                             Work_Period_Q
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'SA' THEN
                             Work_Period_Sa
                         WHEN COALESCE(
                                          IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                          IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                          emp.Pay_Frequency
                                      ) = 'A' THEN
                             Work_Period_A
                         ELSE
                             Work_Period_W
                     END,
                     tcg.Timecard_Header_Id,
                     tcg.Work_Start_Date
        ) AS a;

        DROP TABLE IF EXISTS #tmp_union_cont_ded;
        SELECT DISTINCT
               tcg.Contract_Id,
               cont_ded.Deduction_Type_Id,
               cont_ded.Effective_Date,
               cont_ded.Is_Calc_On_Presumed_Sal AS IsCalculatedOnPresumedSalary,
               REPLACE(
                          LEAD(cont_ded.Effective_Date, 1, DATEADD(DAY, 1, tcg.Work_Start_Date)) OVER (PARTITION BY cont_ded.Deduction_Type_Id
                                                                                                       ORDER BY cont_ded.Effective_Date,
                                                                                                                tcg.Work_Start_Date
                                                                                                      ),
                          'Jan  1 1900 12:00AM',
                          DATEADD(DAY, 1, tcg.Work_Start_Date)
                      ) AS next_Effective_Date --,tcg.Work_Start_Date
        INTO #tmp_union_cont_ded
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Union_Contract un_cont
                ON un_cont.Contract_Id = tcg.Contract_Id
                   AND un_cont.Union_Local_Id = tcg.Union_Local_Id
                   AND un_cont.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Union_Contract_Deduction cont_ded
                ON cont_ded.Union_Contract_Id = un_cont.Union_Contract_Id
                   AND cont_ded.Is_Deleted = 0
        WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tch.Is_Deleted = 0
              AND cont_ded.Deduction_Type_Id = @P_Deduction_Type_Id
              AND
              (
                  ISNULL(@P_Union_Contract_Id, 0) = 0
                  OR @P_Union_Contract_Id = un_cont.Union_Contract_Id
              )
              AND
              (
                  @P_Union_Local_Id IS NULL
                  OR (COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id) = @P_Union_Local_Id)
              )
              AND tch.Eor_Employee_Id = @P_Eor_Employee_Id
              AND cont_ded.Effective_Date <= tcg.Work_Start_Date
              AND cont_ded.Is_Active = 1;

        SELECT ded.Contract_Id,
               ded.Deduction_Type_Id,
               tcg.timecardHeaderId,
               tcg.workPeriod,
               tcg.wageType,
               ded.Effective_Date AS effectiveDate,
               SUM(IIF(ded.IsCalculatedOnPresumedSalary=1,tcg.presumedSalary, tcg.payamount)) AS payAmount,
               ded.IsCalculatedOnPresumedSalary
        FROM #tmp_union_cont_ded ded
            INNER JOIN #tmp_gtn_employee_totals_for_period tcg
                ON tcg.Work_Start_Date < ded.next_Effective_Date
                   AND ded.Effective_Date <= tcg.Work_Start_Date
                   AND ISNULL(ded.Effective_Date, '2001-01-01') = @P_Effective_Date
        GROUP BY ded.Contract_Id,
                 ded.Deduction_Type_Id,
                 tcg.timecardHeaderId,
                 tcg.workPeriod,
                 tcg.wageType,
                 ded.Effective_Date,
                 ded.IsCalculatedOnPresumedSalary
        ORDER BY workPeriod,
                 wageType;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO


