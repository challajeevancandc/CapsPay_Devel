SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[Usp_gtn_employee_totals_for_period] @P_Invoice_Group_Id   BIGINT,
                                                               @P_Timecard_Header_Id BIGINT,
                                                               @P_Eor_Employee_Id    INT,
                                                               @P_Union_Contract_Id  SMALLINT,
                                                               @P_Employee_Type_Id   SMALLINT,
                                                               @P_Union_Local_Id     INT,
                                                               @P_Work_Period        INT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Timecard_Header_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
            RETURN;

          SELECT *
          INTO   #tmp_gross_lines
          FROM   (SELECT tch.Timecard_Header_Id,
                         tcg.Work_Start_Date,
                         tcg.Work_End_Date,
                         tcg.Location_Id,
                         tcg.Geocode,
                         tcg.Actual_Work_Hours,
                         tcg.G_Hours AS pay_units,
                         tcg.G_Gross AS pay_amount,
                         tcg.Is_Taxable,
                         tcg.is_pensionable AS is_fringeable,
                         tcg.hourly_scale_rate,
                         tcg.benefit_hourly_scale_rate,
                         tcg.scale,
                         tcg.is_vacationable AS is_vacation,
                         tcg.is_holidayable AS is_holiday,
                         tcg.Is_Feesable AS is_feesable,
                         tcg.Schedule_Occupation_Id,
                         tcg.Project_Location_Id,
                         tcg.Project_Employee_Id,
                         tcg.is_supplemental_pay,
                         tcg.Contract_Id,
                         tcg.Union_Local_Id,
                         tcg.g_mult AS multiplier,
                         tcg.Timecard_Day_Id,
						 tcg.Pay_Type_Id
                  FROM   Capspay.Tc_Timecard_Header tch
                         INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.is_deleted = 0
                                                                     AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
                         INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                           AND pb.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                              AND inv.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                   AND ig.is_deleted = 0
                  WHERE  tch.is_deleted = 0
                         AND ig.invoice_group_id = @P_Invoice_Group_Id
                  --Expenses
                  UNION ALL
                  SELECT tch.Timecard_Header_Id,
                         tce.expense_date AS Work_start_Date,
                         tce.expense_date AS Work_End_Date,
                         tce.Location_Id,
                         cpl.Geocode,
                         0 AS actual_work_hours,
                         tce.Expense_Quantity AS pay_units,
                         tce.Expense_Amount AS pay_amount,
                         tce.Is_Taxable,
                         tce.Is_Fringeable AS is_fringeable,
                         0 AS hourly_scale_rate,
                         0 AS benefit_hourly_scale_rate,
                         tce.scale,
                         tce.is_vacation AS is_vacation,
                         tce.Is_Holiday AS is_holiday,
                         tce.Is_Feesable AS is_feesable,
                         tce.Schedule_Occupation_Id,
                         tce.Project_Location_Id,
                         tch.Project_Employee_Id,
                         tce.is_supplemental_pay,
                         tch.Contract_Id,
                         tch.Union_Local_Id,
                         100 AS multiplier,
                         NULL AS Timecard_Day_Id,
						 tce.Pay_Type_Id
                  FROM   Capspay.Tc_Timecard_Header tch
                         INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                              AND tce.is_deleted = 0
                                                              AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
                         INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                           AND pb.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                              AND inv.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                   AND ig.is_deleted = 0
                         INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = tce.Project_Location_Id
                                                                       AND cpl.Is_Deleted = 0
                  WHERE  tch.is_deleted = 0
                         AND ig.invoice_group_id = @P_Invoice_Group_Id
                         AND tch.timecard_type_id != 5
                  --Other Pay
                  UNION ALL
                  SELECT tch.Timecard_Header_Id,
                         tco.Other_Pay_Date AS work_start_date,
                         tco.Other_Pay_Date AS Work_End_Date,
                         tch.Location_Id,
                         cpl.Geocode,
                         0 AS Actual_Work_Hours,
                         tco.other_pay_quantity AS pay_units,
                         tco.other_pay_total_gross AS pay_amount,
                         tco.Is_Taxable,
                         tco.Is_Fringeable AS is_fringeable,
                         tco.Is_Feesable AS is_feesable,
                         0 AS hourly_scale_rate,
                         0 AS benefit_hourly_scale_rate,
                         tco.scale,
                         tco.Is_Vacation AS is_vacation,
                         tco.Is_Holiday AS is_holiday,
                         tco.Schedule_Occupation_Id,
                         tch.Project_Location_Id,
                         tch.Project_Employee_Id,
                         tco.is_supplemental_pay,
                         tch.Contract_Id,
                         tch.Union_Local_Id,
                         100 AS multiplier,
                         NULL AS Timecard_Day_Id,
						 tco.Pay_Type_Id
                  FROM   Capspay.Tc_Timecard_Header tch
                         INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                AND tco.is_deleted = 0
                                                                AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
                         INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                           AND pb.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                              AND inv.is_deleted = 0
                         INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                   AND ig.is_deleted = 0
                         INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = tch.Project_Location_Id
                                                                       AND cpl.Is_Deleted = 0
                  WHERE  tch.is_deleted = 0
                         AND ig.invoice_group_id = @P_Invoice_Group_Id
                         AND tch.timecard_type_id != 5) a

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Taxable Gross' AS wageType,
                 Sum(Tcg.pay_amount) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                 --                                       AND Pb.is_deleted = 0
                 --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                 --                                               AND Tcd.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    --AND tcd.timecard_day_id = tcg.timecard_day_id
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, tch.union_local_id) = @P_Union_Local_Id ) )
                                                    AND Tcg.is_taxable = 1
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 AND Emp_type.is_deleted = 0
				 INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id and proj.is_deleted = 0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Gross' AS wageType,
                 Sum(Tcg.pay_amount) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                         AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                         AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Pb.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 AND Emp_type.is_deleted = 0
				INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id and proj.is_deleted = 0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Gross 1X' AS wageType,
                 SUM(IIF(ptype.Pay_Type = '10', tcg.pay_amount, 0.00)) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Pb.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
				 INNER JOIN CapsPay.Pr_Pay_Type ptype ON ptype.Pay_Type_Id =  tcg.Pay_Type_Id AND ptype.Is_Deleted = 0
                 INNER JOIN Capspay.Ax_Union_Local un ON Isnull(Tcg.union_local_id, Tch.union_local_id) = Un.union_local_id
                                                         AND ( @P_Union_Local_Id IS NULL
                                                                OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 AND Emp_type.is_deleted = 0
				INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id and proj.is_deleted = 0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Hours' AS wageType,
                 Sum(actual_work_hours) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = Pb.batch_id
                                                   AND Pb.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 AND Emp_type.is_deleted = 0

				 INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id and proj.is_deleted = 0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Hours 1X' AS wageType,
                 Sum(actual_work_hours) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Pb.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                                                    AND Tcg.scale = 1.00
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 --  AND emp_type.employee_type = @Employee_Type  
                                                                 AND Emp_type.is_deleted = 0
				 INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted=0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Pensionable Gross' AS wageType,
                 Sum(CASE
                       WHEN Tcg.is_fringeable = 1 THEN Tcg.pay_amount
                       ELSE 0
                     END) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Tch.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract Un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee Emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type Emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 --  AND emp_type.employee_type = @Employee_Type  
                                                                 AND Emp_type.is_deleted = 0
				 INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted=0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Scale Gross' AS wageType,
                 --  SUM(tcg.hourly_scale_rate * tcg.pay_units * tcg.scale) AS payAmount
                 CASE
                   WHEN COALESCE(Sum(Tcg.hourly_scale_rate), 0.00) > 0 THEN Sum(CONVERT(DECIMAL(18, 2), Round(COALESCE(Tcg.hourly_scale_rate, 0.00) * Tcg.pay_units * Tcg.scale, 2)))
                   ELSE Sum(CONVERT(DECIMAL(18, 2), Round(COALESCE(Tcg.benefit_hourly_scale_rate, 0.00) * Tcg.pay_units * Tcg.scale, 2)))
                 END AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Pb.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tch.timecard_header_id
                                                    AND Tcg.is_feesable = 1
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 AND Emp_type.is_deleted = 0
		         INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted=0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( Tcg.is_vacation != 1
                       AND Tcg.is_holiday != 1 )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Vac' AS wageType,
                 Sum(Tcg.pay_amount) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Pb.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                                                    AND ( Tcg.is_vacation = 1 )
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 AND Emp_type.is_deleted = 0
			     INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted=0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Hol' AS wageType,
                 Sum(Tcg.pay_amount) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Tch.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                                                    AND ( Tcg.is_holiday = 1 )
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 AND Emp_type.is_deleted = 0
				 INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted=0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          UNION ALL
          SELECT Tcg.timecard_header_id AS timecardHeaderId,
                 CASE
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                   WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                   ELSE work_period_w
                 END AS workPeriod,
                 'Days' AS wageType,
                 Count(DISTINCT Tcg.timecard_day_id) AS payAmount
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                       AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                       AND Ps.is_deleted = 0
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                              AND Tch.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                               AND Isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                               AND Tcha.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                   AND Pb.is_deleted = 0
                 INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                    AND ( @P_Union_Local_Id IS NULL
                                                           OR ( COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id ) )
                 LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                      AND Isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                      AND @P_Union_Contract_Id IS NOT NULL
                                                                      AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                      AND Un_cont.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                           AND Ig.eor_id = Emp.eor_id
                                                           AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                           AND Emp.is_deleted = 0
                 INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                 --  AND emp_type.employee_type = @Employee_Type  
                                                                 AND Emp_type.is_deleted = 0
				 INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted=0
          WHERE  Ig.is_deleted = 0
                 AND Ig.invoice_group_id = @P_Invoice_Group_Id
                 AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                 AND ( @P_Union_Contract_Id IS NULL
                        OR @P_Union_Contract_Id = Un_cont.union_contract_id )
                 AND ( ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                         AND work_period_d = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                             AND work_period_w = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                             AND work_period_bw = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                             AND work_period_sm = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                             AND work_period_m = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                             AND work_period_q = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                             AND work_period_sa = @P_Work_Period )
                        OR ( COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                             AND work_period_a = @P_Work_Period )
                        OR ( work_period_w = @P_Work_Period ) )
          GROUP  BY CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN work_period_a
                      ELSE work_period_w
                    END,
                    Tcg.timecard_header_id
          ORDER  BY workperiod,
                    wagetype
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO 
