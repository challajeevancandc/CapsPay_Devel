DROP PROCEDURE [CapsPay].[usp_htg_tc_employee_fringe_to_tc_gross_insert]

Go

CREATE PROCEDURE [CapsPay].[usp_htg_tc_employee_fringe_to_tc_gross_insert] @P_Batch_Id           BIGINT,
                                                                   @P_Timecard_Header_Id BIGINT,
                                                                   @P_User_Id            INT
AS
  BEGIN
      BEGIN Try
          IF @P_Batch_Id IS NULL
              OR @P_User_Id IS NULL
            RETURN;

          IF OBJECT_ID('tempdpb..#tmp_batch_pcg_deletes') IS NOT NULL
            DROP TABLE #tmp_batch_pcg_deletes;

          SELECT          tcg.Timecard_Gross_Id,
                          Tch.timecard_header_id,
                          Tcg.pay_type_code
          INTO            #tmp_batch_pcg_deletes
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                           AND SUBSTRING(Tcg.pay_type_code, 1, 3) = 'FR-'
                                                           AND Tcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND Tcha.is_deleted = 0
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
          WHERE           Tch.batch_id = @P_Batch_Id
                          AND (@P_Timecard_Header_Id IS NULL
                                OR Tch.timecard_header_id = @P_Timecard_Header_Id)
                          AND (@P_Timecard_Header_Id IS NOT NULL
                                OR Tch.timecard_type_id != 5) --'HRC'

          UPDATE Capspay.Tc_Timecard_Gross
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Gross tcg
                 INNER JOIN #tmp_batch_pcg_deletes zz ON tcg.Timecard_gross_id = Zz.timecard_gross_id
          WHERE  tcg.Is_deleted = 0

          IF OBJECT_ID('tempdpb..#tmp_batch_pcg_inserts') IS NOT NULL
            DROP TABLE #tmp_batch_pcg_inserts;

          WITH Tc_gross(timecard_day_id, pay_type_code, g_mult, timecard_gross_id, g_hours, g_calc_pay_rate, g_gross, actual_work)
               AS (SELECT          DISTINCT
                                   Tcg.timecard_day_id,
                                   Tcg.pay_type_code,
                                   Tcg.g_mult,
                                   Tcg.timecard_gross_id AS Timecard_gross_id,
                                   Tcg.g_hours AS G_hours,
                                   Tcg.g_calc_pay_rate AS G_calc_pay_rate,
                                   Tcg.g_gross AS G_gross,
                                   0 AS Actual_work
                   FROM            Capspay.Tc_Timecard_Header Tch
                   INNER JOIN      Capspay.Tc_Timecard_Day Tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                                  AND Tcd.is_deleted = 0
                   INNER JOIN      Capspay.Tc_Timecard_Gross Tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                                    AND Tcd.timecard_day_id = Tcg.timecard_day_id
                                                                    AND SUBSTRING(Tcg.pay_type_code, 1, 3) = 'FR-'
                                                                    AND Tcg.is_deleted = 0
                   LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                                 AND isnull(Tcha.is_negative_adjustment, 0) = 0
                   WHERE           Tch.is_deleted = 0
                                   AND Tch.batch_id = @P_Batch_Id
                                   AND (@P_Timecard_Header_Id IS NULL
                                         OR Tch.timecard_header_id = @P_Timecard_Header_Id)),
               Tcg_tot(timecard_header_id, timecard_day_id, tot_taxable, work_start_date, work_end_date, scheduleoccupation_id)
               AS (SELECT     tch.timecard_header_id,
                              Tcg.timecard_day_id AS Timecard_day_id,
                              SUM(tcg.g_gross) AS Tot_taxable,
                              Tcg.work_start_date,
                              Tcg.work_end_date AS Work_end_date,
                              Tcg.schedule_occupation_id AS Scheduleoccupation_id
                   FROM       Capspay.Tc_Timecard_Header tch
                   INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                               AND Tcg.is_deleted = 0
                   WHERE      Tch.batch_id = @P_Batch_Id
                              AND (@P_Timecard_Header_Id IS NULL
                                    OR @P_Timecard_Header_Id = Tch.timecard_header_id)
                              AND LEFT(COALESCE(Tcg.pay_type_code, ''), 3) != 'FR-'
                              AND Tcg.is_deleted = 0
                              AND Tcg.is_pensionable = 1
                   GROUP      BY
                    tch.timecard_header_id,
                    Tcg.timecard_day_id,
                    Tcg.work_start_date,
                    Tcg.work_end_date,
                    Tcg.schedule_occupation_id),
               Tcg_rate(batch_id, timecard_header_id, timecard_day_id, contract_id, occupation_id, work_start_date, work_end_date, schedule_occupation_id, union_id, union_local_id, tk1_val, tk2_val,
               tk3_val
               ,
               tk4_val, tk5_val, tk6_val, tk7_val, tk8_val, tk9_val, tk10_val, client_prod_job_num_id, pay_amount, tot_taxable, hourly_pay_rate, [percent], pension_hours, client_id, rownum)
               AS (SELECT     Pb.batch_id,
                              Tch.timecard_header_id,
                              Tcd.timecard_day_id,
                              ISNULL(Tcg.contract_id,tch.contract_id) AS Contract_id,
                              Tcd.occupation_id AS Occupation_id,
                              MIN(isnull(Tcg.work_start_date, Tcd.g_date)) AS Work_start_date,
                              MAX(isnull(Tcg.work_end_date, Tcd.g_date)) AS Work_end_date,
                              Tcg.schedule_occupation_id,
                              Tcg.union_id AS Union_id,
                              ISNULL(Tcg.union_local_id,tch.union_local_id) AS Union_local_id,
                              Tcg.tk1_val,
                              Tcg.tk2_val,
                              Tcg.tk3_val,
                              Tcg.tk4_val,
                              Tcg.tk5_val,
                              Tcg.tk6_val,
                              Tcg.tk7_val,
                              Tcg.tk8_val,
                              Tcg.tk9_val,
                              Tcg.tk10_val,
                              COALESCE(Tcg.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0) AS Client_prod_job_num_id,
                              SUM(Tcg.g_gross) AS Pay_amount,
                              SUM(Tot.tot_taxable) AS Tot_taxable,
                              Tcg.hourly_pay_rate AS Hourly_pay_rate,
                              ROUND(SUM(Tcg.g_gross) / SUM(Tot.tot_taxable), 8) AS [percent],
                              ROUND(SUM(Tcg.g_pension_hours) * SUM(Tcg.g_gross) / SUM(Tot.tot_taxable), 2) AS Pension_hours,
                              Proj.client_id AS Client_id,
                              row_number()
                                OVER (
                                  ORDER BY Pb.batch_id, Tch.timecard_header_id) AS Rownum
                   FROM       Tcg_tot tot
                   INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tot.timecard_header_id
                                                                AND Tch.is_deleted = 0
                   INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tot.timecard_day_id
                                                             AND Tcd.is_deleted = 0
                                                             AND Tch.timecard_header_id = Tcd.timecard_header_id
                   INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tot.timecard_header_id = Tcg.timecard_header_id
                                                               AND Tot.timecard_day_id = Tcg.timecard_day_id
                                                               AND Tcg.is_deleted = 0
                   INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                   INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                   WHERE      Tcg.is_pensionable = 1
                              AND LEFT(COALESCE(Tcg.pay_type_code, ''), 3) != 'FR-'
                              AND Tcg.is_deleted = 0
                   GROUP      BY
                    Pb.batch_id,
                              Tch.timecard_header_id,
                              Tcd.timecard_day_id,
                              ISNULL(Tcg.contract_id,tch.contract_id),
                              Tcd.occupation_id,
                              Tcg.schedule_occupation_id,
                              Tcg.union_id,
                              ISNULL(Tcg.union_local_id,tch.union_local_id),
                              Tcg.tk1_val,
                              Tcg.tk2_val,
                              Tcg.tk3_val,
                              Tcg.tk4_val,
                              Tcg.tk5_val,
                              Tcg.tk6_val,
                              Tcg.tk7_val,
                              Tcg.tk8_val,
                              Tcg.tk9_val,
                              Tcg.tk10_val,
                              COALESCE(Tcg.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0),
                              Tcg.hourly_pay_rate,
                              Proj.client_id),
               Tch_g_work_dates(minmaxidtimecardheader, mindate, maxdate)
               AS (SELECT     Tch.timecard_header_id AS Minmaxidtimecardheader,
                              MIN(Tcd.g_date) AS Mindate,
                              MAX(Tcd.g_date) AS Maxdate
                   FROM       Capspay.Tc_Timecard_Header tch
                   INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                             AND Tcd.is_deleted = 0
                   INNER JOIN Capspay.Tc_Timecard_Type tc_type ON Tch.timecard_type_id = Tc_type.timecard_type_id
                                                                  AND Tc_type.is_deleted = 0
                   WHERE      Tch.batch_id = @P_Batch_Id
                              AND Tch.is_deleted = 0
                              AND Tc_type.timecard_type = '7DSAG'
                              AND Tch.rate_units = 'W'
                              AND (@P_Timecard_Header_Id IS NULL
                                    OR Tch.timecard_header_id = @P_Timecard_Header_Id)
                   GROUP      BY
                    Tch.timecard_header_id,
                    Tch.start_of_week)
          SELECT          --pb.Batch_id,
                          Tch.timecard_header_id,
                          Tcd.timecard_day_id,
                          Tcg.timecard_gross_id,
                          NULL AS Timecard_expense_id,
                          NULL AS Timecard_other_pay_id,
                          --Proj.client_id,
                          --Proj.project_id,
                          --Cl_emp.eor_employee_id,
                          Tch.project_employee_id,
                          Rate.contract_id,
                          Rate.union_id,
                          Rate.union_local_id,
                          Tch.hire_location_id,
                          Tch.voucher_number,
                          Tcd.location_id,
                          Tcd.project_location_id,
                          COALESCE(Rate.occupation_id, Occ.occupation_id) AS Occupation_id,
                          COALESCE(Rate.schedule_occupation_id, Sched_occ.schedule_occupation_id, Tcd.schedule_occupation_id, Occ.schedule_occupation_id) AS Scheduleoccupation_id,
                          Tcd.work_status,
                          Tcd.g_work_zone,
                          Tcd.g_is_on_prod,
                          Sched_occ.occ_code,
                          Sched_occ.[description] AS X_occ_description,
                          Rate.pay_amount AS Pay_rate,
                          Rate.hourly_pay_rate,
                          Tcd.hourly_ot_rate,
                          Tcd.g_guarantee_hours,
                          CASE
                            WHEN Tc_type.timecard_type = '7DSAG'
                                 AND Tch.rate_units = 'W'
                                 AND Tcg.pay_type_code IN('WEEK', 'PWEEK', 'WOT') THEN
                              COALESCE(Minmax.mindate, Tcd.g_date)
                            ELSE
                              Rate.work_start_date --tcd.g_date 
                          END AS X_work_start_date,
                          CASE
                            WHEN Tc_type.timecard_type = '7DSAG'
                                 AND Tch.rate_units = 'W'
                                 AND Tcg.pay_type_code IN('WEEK', 'PWEEK', 'WOT') THEN
                              COALESCE(Minmax.maxdate, Tcd.g_date)
                            ELSE
                              Rate.work_end_date --tcd.g_date 
                          END AS X_work_end_date,
                          Tcd.g_grid_index AS Ggridindex,
                          COALESCE(Occ.rate_units, Occ.rate_units) AS Rate_units,
                          Tcd.g_work_day_num,
                          Loc.loc_state AS Work_state,
                          Rate.client_prod_job_num_id,
                          CASE
                            WHEN Cl_type.client_type = 'COMMERCIAL' THEN
                              CASE
                                WHEN COALESCE(Rate.tk1_val, '') > '' THEN
                                  COALESCE((CASE
                                              WHEN (LEN(RTRIM(LTRIM(Rate.tk1_val))) < 3
                                                    AND LEN(RTRIM(LTRIM(Rate.tk1_val))) > 0) THEN
                                                RIGHT(concat('0', Rate.tk1_val), 3)
                                              ELSE
                                                Rate.tk1_val
                                            END), '')
                                ELSE
                                  CASE
                                    WHEN COALESCE(Tcd.tk1_val, '') > '' THEN
                                      COALESCE((CASE
                                                  WHEN (LEN(RTRIM(LTRIM(Tcd.tk1_val))) < 3
                                                        AND LEN(RTRIM(LTRIM(Tcd.tk1_val))) > 0) THEN
                                                    RIGHT(concat('0', Tcd.tk1_val), 3)
                                                  ELSE
                                                    Tcd.tk1_val
                                                END), '')
                                    ELSE
                                      COALESCE((CASE
                                                  WHEN (LEN(RTRIM(LTRIM(tch_tk.tk1_val))) < 3
                                                        AND LEN(RTRIM(LTRIM(tch_tk.tk1_val))) > 0) THEN
                                                    RIGHT(concat('0', tch_tk.tk1_val), 3)
                                                  ELSE
                                                    tch_tk.tk1_val
                                                END), '')
                                  END
                              END
                            ELSE
                              CASE
                                WHEN COALESCE(Rate.tk1_val, '') > '' THEN
                                  COALESCE(Rate.tk1_val, '')
                                ELSE
                                  CASE
                                    WHEN COALESCE(Tcd.tk1_val, '') > '' THEN
                                      COALESCE(Tcd.tk1_val, '')
                                    ELSE
                                      COALESCE(tch_tk.tk1_val, '')
                                  END
                              END
                          END AS Tk1_val,
                          CASE
                            WHEN COALESCE(Rate.tk2_val, '') > '' THEN
                              COALESCE(Rate.tk2_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk2_val, '') > '' THEN
                                  COALESCE(Tcd.tk2_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk2_val, '')
                              END
                          END AS Tk2_val,
                          CASE
                            WHEN COALESCE(Rate.tk3_val, '') > '' THEN
                              COALESCE(Rate.tk3_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk3_val, '') > '' THEN
                                  COALESCE(Tcd.tk3_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk3_val, '')
                              END
                          END AS Tk3_val,
                          CASE
                            WHEN COALESCE(Rate.tk4_val, '') > '' THEN
                              COALESCE(Rate.tk4_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk4_val, '') > '' THEN
                                  COALESCE(Tcd.tk4_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk4_val, '')
                              END
                          END AS Tk4_val,
                          CASE
                            WHEN COALESCE(Rate.tk5_val, '') > '' THEN
                              COALESCE(Rate.tk5_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk5_val, '') > '' THEN
                                  COALESCE(Tcd.tk5_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk5_val, '')
                              END
                          END AS Tk5_val,
                          CASE
                            WHEN COALESCE(Rate.tk6_val, '') > '' THEN
                              COALESCE(Rate.tk6_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk6_val, '') > '' THEN
                                  COALESCE(Tcd.tk6_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk6_val, '')
                              END
                          END AS Tk6_val,
                          CASE
                            WHEN COALESCE(Rate.tk7_val, '') > '' THEN
                              COALESCE(Rate.tk7_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk7_val, '') > '' THEN
                                  COALESCE(Tcd.tk7_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk7_val, '')
                              END
                          END AS Tk7_val,
                          CASE
                            WHEN COALESCE(Rate.tk8_val, '') > '' THEN
                              COALESCE(Rate.tk8_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk8_val, '') > '' THEN
                                  COALESCE(Tcd.tk8_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk8_val, '')
                              END
                          END AS Tk8_val,
                          CASE
                            WHEN COALESCE(Rate.tk9_val, '') > '' THEN
                              COALESCE(Rate.tk9_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk9_val, '') > '' THEN
                                  COALESCE(Tcd.tk9_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk9_val, '')
                              END
                          END AS Tk9_val,
                          CASE
                            WHEN COALESCE(Rate.tk10_val, '') > '' THEN
                              COALESCE(Rate.tk10_val, '')
                            ELSE
                              CASE
                                WHEN COALESCE(Tcd.tk10_val, '') > '' THEN
                                  COALESCE(Tcd.tk10_val, '')
                                ELSE
                                  COALESCE(tch_tk.tk10_val, '')
                              END
                          END AS Tk10_val,
                          Tcg.pay_type_code,
                          CASE
                            WHEN Pt_mapping.pay_type_code IS NULL THEN
                              '---'
                            ELSE
                              Pt_mapping.pay_type_code
                          END AS Am_pay_code,
                          ROUND(CASE
                                  WHEN Tcg.g_hours != 0
                                       AND Tcg.pay_type_code NOT LIKE 'FR-%' THEN
                                    Tcg.g_calc_pay_rate
                                  ELSE
                                    COALESCE(Tcg.g_gross, 0.00)
                                END * Rate.[percent], 2) AS X_calc_pay_rate,
                          Tcg.g_mult,
                          SUM(CASE
                                WHEN Tcg.g_hours != 0
                                     AND Tcg.pay_type_code NOT LIKE 'FR-%' THEN
                                  Tcg.g_hours
                                WHEN COALESCE(Tcg.timecard_gross_id, 0) = 0 THEN
                                  0
                                ELSE
                                  1
                              END) AS Pay_units,
                          ROUND(SUM(isnull(Tcg.g_gross, 0) * Rate.[percent]), 2) AS G_gross,
                          SUM(CASE
                                WHEN Tcg.actual_work = 1 THEN
                                  isnull(Tcg.g_hours, 0)
                                ELSE
                                  0
                              END) AS Actual_work_hours,
                          1.00 AS Pension_hours,
                          COALESCE(Pt_mapping.sort_order, 10) AS Sortorder,
                          Pt.pay_type_id,
                          CASE
                            WHEN Tcg.g_mult BETWEEN 100 AND 8000 THEN
                              ROUND(Tcg.g_mult / 100, 4)
                            ELSE
                              Pt.scale
                          END AS Scale,
                          CASE
                            WHEN Tcd.g_work_zone = 'Distant' THEN
                              CASE
                                WHEN COALESCE(Scale_rate.distant_hourly_scale_rate, 0) > 0 THEN
                                  Scale_rate.distant_hourly_scale_rate
                                WHEN Cl_type.client_type = 'COMMERCIAL' THEN
                                  COALESCE(Scale_rate.hourly_scale_rate, 0)
                                ELSE
                                  0.00
                              END
                            ELSE
                              COALESCE(Scale_rate.hourly_scale_rate, 0)
                          END AS Hourly_scale_rate,
                          CASE
                            WHEN COALESCE(Scale_rate.benefit_hourly_scale_rate, 0) > 0 THEN
                              COALESCE(Scale_rate.benefit_hourly_scale_rate, 0)
                            ELSE
                              CASE
                                WHEN Tcd.g_work_zone = 'Distant' THEN
                                  CASE
                                    WHEN COALESCE(Scale_rate.distant_hourly_scale_rate, 0) > 0 THEN
                                      Scale_rate.distant_hourly_scale_rate
                                    WHEN Cl_type.client_type = 'COMMERCIAL' THEN
                                      COALESCE(Scale_rate.hourly_scale_rate, 0)
                                    ELSE
                                      0.00
                                  END
                                ELSE
                                  COALESCE(Scale_rate.hourly_scale_rate, 0)
                              END
                          END AS Benefit_hourly_scale_rate,
                          0 AS Is_exp_sep_check,
                          COALESCE(Proj_loc.geocode, Loc.geocode) AS Geocode,
                          0 AS Is_deleted,
                          0 AS Update_count,
                          GETDATE() AS Created_On,
                          GETDATE() AS Updated_On,
                          @P_User_Id AS updated_by
          INTO            #tmp_batch_pcg_inserts
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = pb.Batch_id
                                                AND pb.Is_deleted = 0
                                                AND Tch.batch_id = @P_Batch_Id
                                                AND (@P_Timecard_Header_Id IS NULL
                                                      OR Tch.timecard_header_id = @P_Timecard_Header_Id)
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                                                                        AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                        AND (@P_Timecard_Header_Id IS NULL
                                                                              OR Tch.timecard_type_id != 5)
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = ISNULL(tcd.Occupation_Id,Tch.occupation_id) AND occ.Is_Deleted=0
          INNER JOIN      Tc_gross tcg ON Tcd.timecard_day_id = Tcg.timecard_day_id
          INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = pb.Project_id
                                                     AND Proj.is_deleted = 0
          LEFT JOIN       Capspay.Su_Tracking_Key_Set tks ON Proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                             AND Tks.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                  AND Proj_emp.is_deleted = 0
          --INNER JOIN      Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
          --                                              AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule sched ON Proj_emp.schedule_id = Sched.schedule_id
                                                       AND 0 = Sched.is_deleted
          LEFT JOIN       Capspay.Su_Location loc ON Tcd.location_id = Loc.location_id
                                                     AND 0 = Loc.is_deleted
          LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON Tcd.location_id = Proj_loc.location_id
                                                                  AND Proj.project_id = Proj_loc.project_id
                                                                  AND 0 = Proj_loc.is_deleted
                                                                  AND (COALESCE(Tcd.project_location_id, Tch.project_location_id,'')='' OR Proj_loc.project_location_id = COALESCE(Tcd.project_location_id, Tch.project_location_id))
          INNER JOIN      Tcg_rate rate ON Tcd.timecard_header_id = Rate.timecard_header_id
                                           AND Tcd.timecard_day_id = Rate.timecard_day_id
          LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = COALESCE(Rate.schedule_occupation_id, Tcd.schedule_occupation_id,
                                                                                                         Occ.schedule_occupation_id)
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Sched.union_contract_id = Un_cont.union_contract_id
                                                               AND 0 = Un_cont.is_deleted
          INNER JOIN      Capspay.Hg_Contract cont ON Cont.contract_id = Un_cont.contract_id
                                                      AND 0 = Cont.is_deleted
	     INNER JOIN CapsPay.Ax_Union_Local un ON un.Union_Local_Id = un_cont.Union_Local_Id AND un.Is_Deleted=0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                         AND Emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
          LEFT OUTER JOIN Capspay.Su_Paytype_Mapping pt_mapping ON Pt_mapping.gross_mapping_id = (SELECT TOP 1 gross_mapping_id
                                                                                                  FROM   Capspay.Su_Paytype_Mapping gm
                                                                                                  WHERE  Gm.g_mult = Tcg.g_mult
                                                                                                         AND Gm.is_deleted = 0
                                                                                                         AND (Gm.htg_pay_code = '*'
                                                                                                               OR Gm.htg_pay_code = Tcg.pay_type_code)
                                                                                                         AND (Gm.day_number IS NULL
                                                                                                               OR (Gm.day_number = '5'
                                                                                                                   AND Tcd.g_work_day_num < 6)
                                                                                                               OR (Gm.day_number = '6'
                                                                                                                   AND Tcd.g_work_day_num = 6)
                                                                                                               OR (Gm.day_number = '7'
                                                                                                                   AND Tcd.g_work_day_num = 7))
                                                                                                         AND (Gm.work_status_desc IS NULL
                                                                                                               OR Gm.work_status_desc = Tcd.work_status)
                                                                                                         AND (Gm.contract_id IS NULL
                                                                                                               OR Gm.contract_id = Cont.contract_id)
                                                                                                         AND (Gm.union_contract_id IS NULL
                                                                                                               OR Gm.union_contract_id = Un_cont.union_contract_id)
                                                                                                         AND (Gm.schedule_id IS NULL
                                                                                                               OR Gm.schedule_id = Sched.schedule_id)
                                                                                                         AND (Gm.schedule_occupation_id IS NULL
                                                                                                               OR Gm.schedule_occupation_id = Sched_occ.schedule_occupation_id)
                                                                                                         AND (Gm.incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                               OR Gm.incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                               OR (Gm.incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                                   AND Cl.incl_gold_hrs_in_weekly_gty = 1)
                                                                                                               OR (Gm.incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                                   AND Cl.incl_gold_hrs_in_weekly_gty = 0))
                                                                                                  ORDER  BY
                                                                                                   CASE
                                                                                                     WHEN Gm.htg_pay_code != '*' THEN
                                                                                                       not_null_count + 2000000
                                                                                                     ELSE
                                                                                                       not_null_count
                                                                                                   END DESC,
                                                                                                   sort_order DESC)
          LEFT OUTER JOIN Tch_g_work_dates minmax ON Minmax.minmaxidtimecardheader = Tch.timecard_header_id
                                                     AND (Tcd.g_date = Minmax.mindate
                                                           OR Tcd.g_date = Minmax.maxdate)
          LEFT JOIN       Capspay.Pr_Pay_Type pt ON Pt.pay_type = iif(Pt_mapping.pay_type_code IS NULL, '---', Pt_mapping.pay_type_code)
                                                    AND Pt.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Scale_Rate scale_rate ON Scale_rate.is_deleted = 0
                                                              AND Scale_rate.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                              AND (Scale_rate.scale_rate_id = (SELECT          TOP 1 scale_rate_id
                                                                                               FROM            Capspay.Hg_Scale_Rate dr
                                                                                               LEFT OUTER JOIN Capspay.Hg_Contract_Type icont_type ON Dr.contract_type_id =
                                                                                                                                                      Icont_type.contract_type_id
                                                                                               WHERE           Dr.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                                                                               AND (Dr.contract_type_id = Proj.contract_type_id
                                                                                                                     OR COALESCE(Dr.contract_type_id, '') = '')
                                                                                                               AND Tcd.g_date >= Dr.effective_date
                                                                                               ORDER           BY
                                                                                                Icont_type.contract_type DESC,
                                                                                                Dr.effective_date DESC))
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON Tc_type.timecard_type_id = Tch.timecard_type_id
                                                              AND Tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON Cl_type.client_type_id = Cl.client_type_id
                                                            AND Cl_type.is_deleted = 0
	     LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.Timecard_Header_Id=tch.Timecard_Header_Id AND tch_tk.Is_Deleted=0
          WHERE           Tch.batch_id = @P_Batch_Id
                          AND Tch.is_deleted = 0
                          AND (@P_Timecard_Header_Id IS NULL
                                OR Tch.timecard_header_id = @P_Timecard_Header_Id)
          GROUP           BY
            --pb.Batch_id,
            Tch.timecard_header_id,
            Tcd.timecard_day_id,
            Tcg.timecard_gross_id,
            --Proj.client_id,
            --Proj.project_id,
            --Cl_emp.eor_employee_id,
            Tch.project_employee_id,
            Rate.contract_id,
            Rate.union_id,
            Rate.union_local_id,
            Tch.hire_location_id,
            Tch.voucher_number,
            Tcd.location_id,
            Tcd.project_location_id,
            COALESCE(Rate.occupation_id, Occ.occupation_id),
            COALESCE(Rate.schedule_occupation_id, Sched_occ.schedule_occupation_id, Tcd.schedule_occupation_id, Occ.schedule_occupation_id),
            Tcd.work_status,
            Tcd.g_work_zone,
            Tcd.G_Is_On_Prod,
            Sched_occ.occ_code,
            Sched_occ.[description],
            Rate.pay_amount,
            Rate.hourly_pay_rate,
            Tcd.hourly_ot_rate,
            Tcd.g_guarantee_hours,
            CASE
              WHEN Tc_type.timecard_type = '7DSAG'
                   AND Tch.rate_units = 'W'
                   AND Tcg.pay_type_code IN('WEEK', 'PWEEK', 'WOT') THEN
                COALESCE(Minmax.mindate, Tcd.g_date)
              ELSE
                Rate.work_start_date --tcd.g_date 
            END,
            CASE
              WHEN Tc_type.timecard_type = '7DSAG'
                   AND Tch.rate_units = 'W'
                   AND Tcg.pay_type_code IN('WEEK', 'PWEEK', 'WOT') THEN
                COALESCE(Minmax.maxdate, Tcd.g_date)
              ELSE
                Rate.work_end_date --tcd.g_date 
            END,
            Tcd.g_grid_index,
            COALESCE(Occ.rate_units, Occ.rate_units),
            Tcd.g_work_day_num,
            Loc.loc_state,
            Rate.client_prod_job_num_id,
            CASE
              WHEN Cl_type.client_type = 'COMMERCIAL' THEN
                CASE
                  WHEN COALESCE(Rate.tk1_val, '') > '' THEN
                    COALESCE((CASE
                                WHEN (LEN(RTRIM(LTRIM(Rate.tk1_val))) < 3
                                      AND LEN(RTRIM(LTRIM(Rate.tk1_val))) > 0) THEN
                                  RIGHT(concat('0', Rate.tk1_val), 3)
                                ELSE
                                  Rate.tk1_val
                              END), '')
                  ELSE
                    CASE
                      WHEN COALESCE(Tcd.tk1_val, '') > '' THEN
                        COALESCE((CASE
                                    WHEN (LEN(RTRIM(LTRIM(Tcd.tk1_val))) < 3
                                          AND LEN(RTRIM(LTRIM(Tcd.tk1_val))) > 0) THEN
                                      RIGHT(concat('0', Tcd.tk1_val), 3)
                                    ELSE
                                      Tcd.tk1_val
                                  END), '')
                      ELSE
                        COALESCE((CASE
                                    WHEN (LEN(RTRIM(LTRIM(tch_tk.tk1_val))) < 3
                                          AND LEN(RTRIM(LTRIM(tch_tk.tk1_val))) > 0) THEN
                                      RIGHT(concat('0', tch_tk.tk1_val), 3)
                                    ELSE
                                      tch_tk.tk1_val
                                  END), '')
                    END
                END
              ELSE
                CASE
                  WHEN COALESCE(Rate.tk1_val, '') > '' THEN
                    COALESCE(Rate.tk1_val, '')
                  ELSE
                    CASE
                      WHEN COALESCE(Tcd.tk1_val, '') > '' THEN
                        COALESCE(Tcd.tk1_val, '')
                      ELSE
                        COALESCE(tch_tk.tk1_val, '')
                    END
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk2_val, '') > '' THEN
                COALESCE(Rate.tk2_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk2_val, '') > '' THEN
                    COALESCE(Tcd.tk2_val, '')
                  ELSE
                    COALESCE(tch_tk.tk2_val, '')
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk3_val, '') > '' THEN
                COALESCE(Rate.tk3_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk3_val, '') > '' THEN
                    COALESCE(Tcd.tk3_val, '')
                  ELSE
                    COALESCE(tch_tk.tk3_val, '')
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk4_val, '') > '' THEN
                COALESCE(Rate.tk4_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk4_val, '') > '' THEN
                    COALESCE(Tcd.tk4_val, '')
                  ELSE
                    COALESCE(tch_tk.tk4_val, '')
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk5_val, '') > '' THEN
                COALESCE(Rate.tk5_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk5_val, '') > '' THEN
                    COALESCE(Tcd.tk5_val, '')
                  ELSE
                    COALESCE(tch_tk.tk5_val, '')
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk6_val, '') > '' THEN
                COALESCE(Rate.tk6_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk6_val, '') > '' THEN
                    COALESCE(Tcd.tk6_val, '')
                  ELSE
                    COALESCE(tch_tk.tk6_val, '')
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk7_val, '') > '' THEN
                COALESCE(Rate.tk7_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk7_val, '') > '' THEN
                    COALESCE(Tcd.tk7_val, '')
                  ELSE
                    COALESCE(tch_tk.tk7_val, '')
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk8_val, '') > '' THEN
                COALESCE(Rate.tk8_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk8_val, '') > '' THEN
                    COALESCE(Tcd.tk8_val, '')
                  ELSE
                    COALESCE(tch_tk.tk8_val, '')
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk9_val, '') > '' THEN
                COALESCE(Rate.tk9_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk9_val, '') > '' THEN
                    COALESCE(Tcd.tk9_val, '')
                  ELSE
                    COALESCE(tch_tk.tk9_val, '')
                END
            END,
            CASE
              WHEN COALESCE(Rate.tk10_val, '') > '' THEN
                COALESCE(Rate.tk10_val, '')
              ELSE
                CASE
                  WHEN COALESCE(Tcd.tk10_val, '') > '' THEN
                    COALESCE(Tcd.tk10_val, '')
                  ELSE
                    COALESCE(tch_tk.tk10_val, '')
                END
            END,
            Tcg.pay_type_code,
            CASE
              WHEN Pt_mapping.pay_type_code IS NULL THEN
                '---'
              ELSE
                Pt_mapping.pay_type_code
            END,
            ROUND(CASE
                    WHEN Tcg.g_hours != 0
                         AND Tcg.pay_type_code NOT LIKE 'FR-%' THEN
                      Tcg.g_calc_pay_rate
                    ELSE
                      COALESCE(Tcg.g_gross, 0.00)
                  END * Rate.[percent], 2),
            Tcg.g_mult,
            COALESCE(Pt_mapping.sort_order, 10),
            Pt.pay_type_id,
            CASE
              WHEN Tcg.g_mult BETWEEN 100 AND 8000 THEN
                ROUND(Tcg.g_mult / 100, 4)
              ELSE
                Pt.scale
            END,
            CASE
              WHEN Tcd.g_work_zone = 'Distant' THEN
                CASE
                  WHEN COALESCE(Scale_rate.distant_hourly_scale_rate, 0) > 0 THEN
                    Scale_rate.distant_hourly_scale_rate
                  WHEN Cl_type.client_type = 'COMMERCIAL' THEN
                    COALESCE(Scale_rate.hourly_scale_rate, 0)
                  ELSE
                    0.00
                END
              ELSE
                COALESCE(Scale_rate.hourly_scale_rate, 0)
            END,
            CASE
              WHEN COALESCE(Scale_rate.benefit_hourly_scale_rate, 0) > 0 THEN
                COALESCE(Scale_rate.benefit_hourly_scale_rate, 0)
              ELSE
                CASE
                  WHEN Tcd.g_work_zone = 'Distant' THEN
                    CASE
                      WHEN COALESCE(Scale_rate.distant_hourly_scale_rate, 0) > 0 THEN
                        Scale_rate.distant_hourly_scale_rate
                      WHEN Cl_type.client_type = 'COMMERCIAL' THEN
                        COALESCE(Scale_rate.hourly_scale_rate, 0)
                      ELSE
                        0.00
                    END
                  ELSE
                    COALESCE(Scale_rate.hourly_scale_rate, 0)
                END
            END,
            COALESCE(Proj_loc.geocode, Loc.geocode)

          --
          -- Now remap the tracking keys according to the client fringe mapping rules
          --
          IF OBJECT_ID('tempdpb..#tmp_timecard_gross_remap') IS NOT NULL
            DROP TABLE #tmp_timecard_gross_remap

          SELECT     Tcg.timecard_gross_id,
                     COALESCE(Tcg.tk1_val, '') AS Tk1_val_orig,
                     CASE
                       WHEN COALESCE(Tcg.tk1_val, '') = '' THEN
                         COALESCE(Tcg.tk1_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk1_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk1_val, ''), Frm.tk1_val)
                       ELSE
                         COALESCE(Tcg.tk1_val, '')
                     END AS Tk1_val,
                     CASE
                       WHEN COALESCE(Tcg.tk2_val, '') = '' THEN
                         COALESCE(Tcg.tk2_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk2_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk2_val, ''), Frm.tk2_val)
                       ELSE
                         COALESCE(Tcg.tk2_val, '')
                     END AS Tk2_val,
                     CASE
                       WHEN COALESCE(Tcg.tk3_val, '') = '' THEN
                         COALESCE(Tcg.tk3_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk3_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk3_val, ''), Frm.tk3_val)
                       ELSE
                         COALESCE(Tcg.tk3_val, '')
                     END AS Tk3_val,
                     CASE
                       WHEN COALESCE(Tcg.tk4_val, '') = '' THEN
                         COALESCE(Tcg.tk4_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk4_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk4_val, ''), Frm.tk4_val)
                       ELSE
                         COALESCE(Tcg.tk4_val, '')
                     END AS Tk4_val,
                     CASE
                       WHEN COALESCE(Tcg.tk5_val, '') = '' THEN
                         COALESCE(Tcg.tk5_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk5_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk5_val, ''), Frm.tk5_val)
                       ELSE
                         COALESCE(Tcg.tk5_val, '')
                     END AS Tk5_val,
                     CASE
                       WHEN COALESCE(Tcg.tk6_val, '') = '' THEN
                         COALESCE(Tcg.tk6_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk6_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk6_val, ''), Frm.tk6_val)
                       ELSE
                         COALESCE(Tcg.tk6_val, '')
                     END AS Tk6_val,
                     CASE
                       WHEN COALESCE(Tcg.tk7_val, '') = '' THEN
                         COALESCE(Tcg.tk7_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk7_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk7_val, ''), Frm.tk7_val)
                       ELSE
                         COALESCE(Tcg.tk7_val, '')
                     END AS Tk7_val,
                     CASE
                       WHEN COALESCE(Tcg.tk8_val, '') = '' THEN
                         COALESCE(Tcg.tk8_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk8_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk8_val, ''), Frm.tk8_val)
                       ELSE
                         COALESCE(Tcg.tk8_val, '')
                     END AS Tk8_val,
                     CASE
                       WHEN COALESCE(Tcg.tk9_val, '') = '' THEN
                         COALESCE(Tcg.tk9_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk9_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk9_val, ''), Frm.tk9_val)
                       ELSE
                         COALESCE(Tcg.tk9_val, '')
                     END AS Tk9_val,
                     CASE
                       WHEN COALESCE(Tcg.tk10_val, '') = '' THEN
                         COALESCE(Tcg.tk10_val, '')
                       WHEN Frm.map_type = 'Set' THEN
                         Frm.tk10_val
                       WHEN Frm.map_type = 'Mask' THEN
                         Capspay.fn_mask_tk(COALESCE(Tcg.tk10_val, ''), Frm.tk10_val)
                       ELSE
                         COALESCE(Tcg.tk10_val, '')
                     END AS Tk10_val
          INTO       #tmp_timecard_gross_remap
          FROM       #tmp_batch_pcg_inserts tcg
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                       AND Tcg.is_deleted = 0
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                            AND Pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                AND Proj.is_deleted = 0
          INNER JOIN Capspay.Tc_Fringe tcf ON Tcf.timecard_day_id = Tcg.timecard_day_id
                                              AND Tcf.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Line frl ON Frl.fr_fringe_line_id = Tcf.fr_fringe_line_id
                                                   AND Frl.is_pay_to_employee = 1
                                                   AND Frl.pay_type_code = Tcg.pay_type_code
                                                   AND Frl.is_deleted = 0
          INNER JOIN Capspay.Fr_Fringe_Mapping frm ON Frm.fr_fringe_type_id = Frl.fr_fringe_type_id
                                                      AND Frm.fr_fringe_rule_id = Frl.fr_fringe_rule_id
                                                      AND Frm.client_id = Proj.client_id
                                                      AND Frm.is_deleted = 0
          WHERE      (Frm.day_keys = 'all'
                       OR (Tcg.tk1_val BETWEEN Frm.tk1_from AND Frm.tk1_to
                           AND (Frm.tk2_to <= ''
                                 OR Tcg.tk2_val BETWEEN Frm.tk2_from AND Frm.tk2_to)
                           AND (Frm.tk3_to <= ''
                                 OR Tcg.tk3_val BETWEEN Frm.tk3_from AND Frm.tk3_to)
                           AND (Frm.tk4_to <= ''
                                 OR Tcg.tk4_val BETWEEN Frm.tk4_from AND Frm.tk4_to)
                           AND (Frm.tk5_to <= ''
                                 OR Tcg.tk5_val BETWEEN Frm.tk5_from AND Frm.tk5_to)
                           AND (COALESCE(Frm.tk6_to, '') <= ''
                                 OR COALESCE(Tcg.tk6_val, '') BETWEEN COALESCE(Frm.tk6_from, '') AND COALESCE(Frm.tk6_to, ''))
                           AND (COALESCE(Frm.tk7_to, '') <= ''
                                 OR COALESCE(Tcg.tk7_val, '') BETWEEN COALESCE(Frm.tk7_from, '') AND COALESCE(Frm.tk7_to, ''))
                           AND (COALESCE(Frm.tk8_to, '') <= ''
                                 OR COALESCE(Tcg.tk8_val, '') BETWEEN COALESCE(Frm.tk8_from, '') AND COALESCE(Frm.tk8_to, ''))
                           AND (COALESCE(Frm.tk9_to, '') <= ''
                                 OR COALESCE(Tcg.tk9_val, '') BETWEEN COALESCE(Frm.tk9_from, '') AND COALESCE(Frm.tk9_to, ''))
                           AND (COALESCE(Frm.tk10_to, '') <= ''
                                 OR COALESCE(Tcg.tk10_val, '') BETWEEN COALESCE(Frm.tk10_from, '') AND COALESCE(Frm.tk10_to, ''))))

          UPDATE #tmp_batch_pcg_inserts
          SET    tk1_val = Zz.tk1_val,
                 tk2_val = Zz.tk2_val,
                 tk3_val = Zz.tk3_val,
                 tk4_val = Zz.tk4_val,
                 tk5_val = Zz.tk5_val,
                 tk6_val = Zz.tk6_val,
                 tk7_val = Zz.tk7_val,
                 tk8_val = Zz.tk8_val,
                 tk9_val = Zz.tk9_val,
                 tk10_val = Zz.tk10_val
          FROM   #tmp_batch_pcg_inserts tcg
                 INNER JOIN #tmp_timecard_gross_remap zz ON Tcg.timecard_gross_id = Zz.timecard_gross_id
                                                            AND Tcg.tk1_val = Zz.tk1_val_orig

          IF OBJECT_ID('tempdpb..#tmp_timecard_gross_remap') IS NOT NULL
            DROP TABLE #tmp_timecard_gross_remap

          INSERT INTO Capspay.Tc_Timecard_Gross
                      (timecard_header_id,
                       timecard_day_id,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       tk6_val,
                       tk7_val,
                       tk8_val,
                       tk9_val,
                       tk10_val,
                       pay_type_code,
                       pay_type,
                       g_mp1units,
                       g_mp2units,
                       g_is_force,
                       g_calc_pay_rate,
                       g_mult,
                       g_hours,
                       g_gross,
                       is_actual_work,
                       is_pensionable,
                       is_compable,
                       is_billable,
                       is_holidayable,
                       is_vacationable,
                       is_taxable,
                       g_pension_hours,
                       is_from_calc,
                       schedule_occupation_id,
                       tc_fringe_payout_id,
                       tc_timecard_day_hnw_payout_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       hourly_scale_rate,
                       benefit_hourly_scale_rate,
                       pay_type_id,
                       scale,
                       job_gl,
                       proj_gl,
                       work_div,
                       work_dept,
                       is_hide_rate,
                       is_override_sick_time_hours,
                       sick_time_hours,
                       is_override_pay_amount,
                       work_state,
                       actual_work_hours,
                       sort_order,
                       is_multiple,
                       is_usage,
                       exp_mask,
                       exp_mask_corp,
                       is_commissionable,
                       is_expense,
                       is_feesable,
                       is_misc,
                       is_other_pay,
                       is_supplemental_pay,
                       rev_mask,
                       rev_mask_corp,
                       client_prod_job_num_id,
                       voucher_number,
                       work_zone,
                       work_status,
                       work_day_num,
                       is_on_prod,
                       work_start_date,
                       work_end_date,
                       pay_rate,
                       hourly_pay_rate,
                       hourly_ot_rate,
				   Geocode,
				   Project_Employee_Id,
				   Contract_Id,
				   Union_Local_Id,
				   Union_Id,
				   Project_Location_Id)
          SELECT    timecard_header_id,
                    timecard_day_id,
                    tk1_val,
                    tk2_val,
                    tk3_val,
                    tk4_val,
                    tk5_val,
                    tk6_val,
                    tk7_val,
                    tk8_val,
                    tk9_val,
                    tk10_val,
                    pay_type_code,
                    T2.pay_type,
                    0 AS g_mp1units,
                    0 AS g_mp2units,
                    0 AS g_is_force,
                    x_calc_pay_rate AS g_calc_pay_rate,
                    g_mult,
                    t1.Pay_units,
                    g_gross,
                    t1.Actual_work_hours,
                    t1.Pension_hours,
                    T2.is_compable,
                    0 AS is_billable,
                    t2.Is_Holiday,
                    t2.Is_Vacation,
                    T2.is_taxable,
                    t1.Pension_hours,
                    0 AS is_from_calc,
                    t1.Scheduleoccupation_id,
                    NULL AS tc_fringe_payout_id,
                    NULL AS tc_timecard_day_hnw_payout_id,
                    t1.is_deleted,
                    t1.Update_count,
                    t1.updated_on,
                    t1.updated_by,
                    NULL AS temp_id,
                    hourly_scale_rate,
                    benefit_hourly_scale_rate,
                    T2.pay_type_id,
                    t1.Scale,
                    NULL AS job_gl,
                    NULL AS proj_gl,
                    NULL AS work_div,
                    NULL AS work_dept,
                    0 AS is_hide_rate,
                    0 AS is_override_sick_time_hours,
                    0 AS sick_time_hours,
                    0 AS is_override_pay_amount,
                    work_state,
                    actual_work_hours,
                    sort_order,
                    is_multiple,
                    is_usage,
                    T2.exp_mask,
                    exp_mask_corp,
                    is_commissionable,
                    is_expense,
                    is_feesable,
                    is_misc,
                    is_other_pay,
                    is_supplemental_pay,
                    T2.rev_mask,
                    NULL AS rev_mask_corp,
                    t1.client_prod_job_num_id AS client_prod_job_num_id,
                    t1.Voucher_Number AS voucher_number,
                    t1.G_Work_Zone AS work_zone,
                    t1.Work_Status AS work_status,
                    t1.G_Work_Day_Num AS work_day_num,
                    t1.G_Is_On_Prod AS is_on_prod,
                    t1.X_work_start_date,
                    t1.X_work_end_date,
                    t1.Pay_rate,
                    t1.hourly_pay_rate,
                    t1.Hourly_Ot_Rate,
				t1.Geocode,
				t1.Project_Employee_Id,
				t1.contract_id,
				t1.union_local_id,
				t1.union_id,
				t1.Project_Location_Id
          FROM      #tmp_batch_pcg_inserts t1
          LEFT JOIN Capspay.Pr_Pay_Type t2 ON T1.pay_type_id = T2.pay_type_id
                                              AND T2.is_deleted = 0
      END Try

      BEGIN Catch
          THROW;
      END Catch

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdpb..#tmp_batch_pcg_deletes') IS NOT NULL
        DROP TABLE #tmp_batch_pcg_deletes

      IF OBJECT_ID('tempdpb..#tmp_batch_pcg_inserts') IS NOT NULL
        DROP TABLE #tmp_batch_pcg_inserts

      IF OBJECT_ID('tempdpb..#tmp_timecard_gross_remap') IS NOT NULL
        DROP TABLE #tmp_timecard_gross_remap
  ----------------------------------------------------------------------------------------------------
  END

Go 
