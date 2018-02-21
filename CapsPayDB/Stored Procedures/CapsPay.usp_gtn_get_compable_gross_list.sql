SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_compable_gross_list] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines

          CREATE TABLE #tmp_gross_lines
            (
               id                     INT IDENTITY PRIMARY KEY,
               timecard_header_id     BIGINT,
               project_location_id    INT,
               work_state             VARCHAR(20),
               work_start_date        DATE,
               geocode                VARCHAR(40),
               pay_type               VARCHAR(20),
               pay_rate               DECIMAL(20, 6),
               multiplier             INT,
               schedule_occupation_id INT,
               client_prod_job_num_id INT,
               actual_work_hours      DECIMAL(9, 2),
               pay_units              DECIMAL(9, 2),
               pay_amount             DECIMAL(20, 6),
               hourly_pay_rate        DECIMAL(20, 6),
               scale                  DECIMAL(16, 4),
               is_expense             BIT,
               tk1_val                VARCHAR(20),
               tk2_val                VARCHAR(20),
               tk3_val                VARCHAR(20),
               tk4_val                VARCHAR(20),
               tk5_val                VARCHAR(20),
               tk6_val                VARCHAR(20),
               tk7_val                VARCHAR(20),
               tk8_val                VARCHAR(20),
               tk9_val                VARCHAR(20),
               tk10_val               VARCHAR(20),
               location_id            INT,
               project_employee_id    INT
            )

          INSERT INTO #tmp_gross_lines
          SELECT timecard_header_id,
                 project_location_id,
                 work_state,
                 work_start_date,
                 geocode,
                 pay_type,
                 pay_rate,
                 multiplier,
                 schedule_occupation_id,
                 client_prod_job_num_id,
                 actual_work_hours,
                 pay_units,
                 pay_amount,
                 hourly_pay_rate,
                 scale,
                 is_expense,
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
                 location_id,
                 project_employee_id
          FROM   (--Gross
                 SELECT          tch.timecard_header_id,
                                 loc.location_id,
                                 proj_loc.project_location_id,
                                 COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                 sched_occ.schedule_occupation_id,
                                 COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS Pay_rate,
                                 COALESCE(tcg.hourly_pay_rate, tcd.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_pay_rate,
                                 ISNULL(tcg.work_start_date, tcd.g_date) AS Work_start_date,
                                 tcg.work_state,
                                 ISNULL(tcga.tk1_val, tcg.tk1_val) AS tk1_val,
                                 ISNULL(tcga.tk2_val, tcg.tk2_val) AS tk2_val,
                                 ISNULL(tcga.tk3_val, tcg.tk3_val) AS tk3_val,
                                 ISNULL(tcga.tk4_val, tcg.tk4_val) AS tk4_val,
                                 ISNULL(tcga.tk5_val, tcg.tk5_val) AS tk5_val,
                                 ISNULL(tcga.tk6_val, tcg.tk6_val) AS tk6_val,
                                 ISNULL(tcga.tk7_val, tcg.tk7_val) AS tk7_val,
                                 ISNULL(tcga.tk8_val, tcg.tk8_val) AS tk8_val,
                                 ISNULL(tcga.tk9_val, tcg.tk9_val) AS tk9_val,
                                 ISNULL(tcga.tk10_val, tcg.tk10_val) AS tk10_val,
                                 tcg.pay_type_code AS Pay_type_code,
                                 tcg.pay_type,
                                 ISNULL(tcga.Split_Units, tcg.g_mult) AS Multiplier,
                                 ISNULL(tcga.split_hours, tcg.g_hours) AS Pay_units,
                                 ISNULL(tcga.split_gross, tcg.g_gross) AS Pay_amount,
                                 tcg.actual_work_hours,
                                 tcg.scale,
                                 tcg.is_expense,
                                 tcg.geocode,
                                 COALESCE(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                AND tcd.is_deleted = 0
                 INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                  AND tcg.is_deleted = 0
                 LEFT JOIN       CapsPay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                         AND tcga.is_deleted = 0
                 INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                            AND proj.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                         AND cl.is_deleted = 0
                 LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
                 LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_deleted = 0
                 LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                AND emp.is_deleted = 0
                                                                AND emp.eor_id = cl.eor_id
                 LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                         AND emp_m.is_deleted = 0
                 INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                              AND occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                             AND sched_occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                              AND sched.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id)
                                                                         AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                            AND loc.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                             AND cont.is_deleted = 0
                 INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                              AND un.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.is_deleted = 0
                 WHERE           tch.is_deleted = 0
                                 AND tcg.is_compable = 1
                                 AND ig.invoice_group_id = @P_Invoice_Group_Id
                 UNION ALL
                 --Hour card expenses with no timecard day
                 SELECT          tch.timecard_header_id,
                                 loc.location_id,
                                 proj_loc.project_location_id,
                                 COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                 sched_occ.schedule_occupation_id,
                                 COALESCE(tcg.pay_rate, tch.pay_rate) AS Pay_rate,
                                 COALESCE(tcg.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_pay_rate,
                                 tcg.work_start_date AS Work_start_date,
                                 tcg.work_state,
                                 ISNULL(tcga.tk1_val, tcg.tk1_val) AS tk1_val,
                                 ISNULL(tcga.tk2_val, tcg.tk2_val) AS tk2_val,
                                 ISNULL(tcga.tk3_val, tcg.tk3_val) AS tk3_val,
                                 ISNULL(tcga.tk4_val, tcg.tk4_val) AS tk4_val,
                                 ISNULL(tcga.tk5_val, tcg.tk5_val) AS tk5_val,
                                 ISNULL(tcga.tk6_val, tcg.tk6_val) AS tk6_val,
                                 ISNULL(tcga.tk7_val, tcg.tk7_val) AS tk7_val,
                                 ISNULL(tcga.tk8_val, tcg.tk8_val) AS tk8_val,
                                 ISNULL(tcga.tk9_val, tcg.tk9_val) AS tk9_val,
                                 ISNULL(tcga.tk10_val, tcg.tk10_val) AS tk10_val,
                                 tcg.pay_type_code AS Pay_type_code,
                                 tcg.pay_type,
                                 ISNULL(tcga.Split_Units, tcg.g_mult) AS Multiplier,
                                 ISNULL(tcga.split_hours, tcg.g_hours) AS Pay_units,
                                 ISNULL(tcga.split_gross, tcg.g_gross) AS Pay_amount,
                                 tcg.actual_work_hours,
                                 tcg.scale,
                                 tcg.is_expense,
                                 tcg.geocode,
                                 COALESCE(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                 LEFT JOIN       CapsPay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                         AND tcga.is_deleted = 0
                 INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                            AND proj.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                         AND cl.is_deleted = 0
                 LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
                 LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_deleted = 0
                 LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                AND emp.is_deleted = 0
                                                                AND emp.eor_id = cl.eor_id
                 LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                         AND emp_m.is_deleted = 0
                 INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                              AND occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                             AND sched_occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                              AND sched.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                                                                         AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                            AND loc.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                             AND cont.is_deleted = 0
                 INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                              AND un.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.is_deleted = 0
                 WHERE           tch.is_deleted = 0
                                 AND tcg.is_compable = 1
                                 AND ig.invoice_group_id = @P_Invoice_Group_Id
                                 AND tcg.timecard_day_id IS NULL
                 --Expenses
                 UNION ALL
                 SELECT          tch.timecard_header_id,
                                 loc.location_id,
                                 proj_loc.project_location_id,
                                 COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                 sched_occ.schedule_occupation_id,
                                 tce.expense_rate AS Pay_rate,
                                 tch.hourly_pay_rate AS Hourly_pay_rate,
                                 tce.expense_date AS Work_start_date,
                                 loc.loc_state AS Work_state,
                                 ISNULL(tcea.tk1_val, tce.tk1_val) AS tk1_val,
                                 ISNULL(tcea.tk2_val, tce.tk2_val) AS tk2_val,
                                 ISNULL(tcea.tk3_val, tce.tk3_val) AS tk3_val,
                                 ISNULL(tcea.tk4_val, tce.tk4_val) AS tk4_val,
                                 ISNULL(tcea.tk5_val, tce.tk5_val) AS tk5_val,
                                 ISNULL(tcea.tk6_val, tce.tk6_val) AS tk6_val,
                                 ISNULL(tcea.tk7_val, tce.tk7_val) AS tk7_val,
                                 ISNULL(tcea.tk8_val, tce.tk8_val) AS tk8_val,
                                 ISNULL(tcea.tk9_val, tce.tk9_val) AS tk9_val,
                                 ISNULL(tcea.tk10_val, tce.tk10_val) AS tk10_val,
                                 exp_def.expense_code AS Pay_type_code,
                                 exp_def.am_pay_code AS Pay_type,
                                 ISNULL(tcea.Split_Units, 100) AS Multiplier,
                                 tce.expense_quantity AS Pay_units,
                                 ISNULL(tcea.Split_Expense, tce.expense_amount) AS Pay_amount,
                                 0 AS Actual_work_hours,
                                 scale AS Scale,
                                 tce.is_expense AS Is_expense,
                                 loc.geocode,
                                 tch.project_employee_id
                 FROM            Capspay.Tc_Timecard_Header tch
                 INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                           AND tce.is_deleted = 0
                 LEFT JOIN       CapsPay.Tc_Timecard_Expense_Alloc tcea ON tcea.timecard_expense_id = tce.timecard_expense_id
                                                                           AND tcea.is_deleted = 0
                 INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                            AND proj.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                         AND cl.is_deleted = 0
                 LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
                 LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                AND ig.is_deleted = 0
                 LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                AND emp.is_deleted = 0
                                                                AND emp.eor_id = cl.eor_id
                 LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                         AND emp_m.is_deleted = 0
                 INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                 INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                             AND sched_occ.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                              AND sched.is_deleted = 0
                 INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                         AND proj_loc.is_deleted = 0
                 INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                            AND loc.is_deleted = 0
                 INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                             AND cont.is_deleted = 0
                 INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                              AND un.is_deleted = 0
                 INNER JOIN      Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                          AND exp_def.is_deleted = 0
                 LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.is_deleted = 0
                 WHERE           tch.is_deleted = 0
                                 AND tce.is_compable = 1
                                 AND ig.invoice_group_id = @P_Invoice_Group_Id
                                 AND ISNULL(tch.timecard_type_id, 0) != 5
                  --Other Pay
                  UNION ALL
                  SELECT          tch.timecard_header_id,
                                  loc.location_id,
                                  proj_loc.project_location_id,
                                  tch.client_prod_job_num_id AS Client_prod_job_num_id,
                                  sched_occ.schedule_occupation_id,
                                  tco.other_pay_rate AS Pay_rate,
                                  tch.hourly_pay_rate AS Hourly_pay_rate,
                                  tco.other_pay_date AS Work_start_date,
                                  loc.loc_state AS Work_state,
                                  tco.tk1_val,
                                  tco.tk2_val,
                                  tco.tk3_val,
                                  tco.tk4_val,
                                  tco.tk5_val,
                                  tco.tk6_val,
                                  tco.tk7_val,
                                  tco.tk8_val,
                                  tco.tk9_val,
                                  tco.tk10_val,
                                  other_pay_def.other_pay_code AS Pay_type_code,
                                  other_pay_def.am_pay_code AS Pay_type,
                                  100 AS Multiplier,
                                  tco.other_pay_quantity AS Pay_units,
                                  tco.other_pay_total_gross AS Pay_amount,
                                  0 AS Actual_work_hours,
                                  scale AS Scale,
                                  is_expense AS Is_expense,
                                  loc.geocode,
                                  tch.project_employee_id
                  FROM            Capspay.Tc_Timecard_Header Tch
                  INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                              AND tco.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                         AND pb.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                             AND proj.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                          AND cl.is_deleted = 0
                  LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                            AND inv.is_deleted = 0
                  LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                 AND ig.is_deleted = 0
                  LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                 AND emp.is_deleted = 0
                                                                 AND emp.eor_id = cl.eor_id
                  LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master Emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                          AND emp_m.is_deleted = 0
                  INNER JOIN      Capspay.Em_Occupation Occ ON occ.occupation_id = tch.occupation_id
                  INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                              AND sched_occ.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Schedule Sched ON sched.schedule_id = sched_occ.schedule_id
                                                               AND sched.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                          AND proj_loc.is_deleted = 0
                  INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                             AND loc.is_deleted = 0
                  INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                              AND cont.is_deleted = 0
                  INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                               AND un.is_deleted = 0
                  INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                   AND other_pay_def.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND ps.is_deleted = 0
                  WHERE           tch.is_deleted = 0
                                  AND tco.is_compable = 1
                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND ISNULL(tch.timecard_type_id, 0) != 5) AS a

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)
            INCLUDE(Work_state, Work_start_date, Geocode, Pay_type, Pay_rate, Multiplier, Schedule_occupation_id, Client_prod_job_num_id, Actual_work_hours, Pay_units, Pay_amount, Hourly_pay_rate,
          Scale
          ,
          Is_expense, Tk1_val, Tk2_val, Tk3_val, Tk4_val, Tk5_val, Tk6_val, Tk7_val, Tk8_val, Tk9_val, Tk10_val, Location_id)

          CREATE INDEX Ix_#tmp_gross_lines_schedule_occupation_id
            ON #tmp_gross_lines(schedule_occupation_id)

          CREATE INDEX Ix_#tmp_gross_lines_project_location_id
            ON #tmp_gross_lines(project_location_id)

          CREATE INDEX Ix_#tmp_gross_lines_work_state
            ON #tmp_gross_lines(work_state)

          CREATE INDEX Ix_#tmp_gross_lines_geocode
            ON #tmp_gross_lines(geocode)

          IF OBJECT_ID('tempdb..#tmp_compable_gross_list') IS NOT NULL
            DROP TABLE #tmp_compable_gross_list

          SELECT          ig.client_id AS clientId,
                          emp.pay_frequency AS payFrequency,
                          wcstate.[state] AS statewc,
                          wcstate.wc_state_id,
                          wcstate.wc_group_id AS wcGroupId,
                          wcstate.rate AS rate,
                          emp.eor_employee_id AS eorEmployeeId,
                          emp_m.ssn AS ssn,
                          emp_type.employee_type AS employeeType,
                          ps.pay_sheet_id AS paySheetId,
                          -- ivs.invoice_sheet_id AS invoiceSheetId,
                          pb.batch_id AS batchId,
                          tch.start_of_week AS startOfWeek,
                          tcg.work_start_date AS workStartDate,
                          -- Ticket 1216 Need to break for multiple Work Weeks
                          YEAR(tcg.work_start_date) * 100 + DATEPART(WEEK, tcg.work_start_date) AS workWeek,
                          tch.timecard_header_id AS timecardHeaderId,
                          YEAR(tch.start_of_week) AS workYear,
                          CASE
                            WHEN COALESCE(MAX(tcg.geocode), '') > ' ' THEN
                              MAX(tcg.geocode)
                            ELSE
                              '99-999-999999'
                          END AS workGeocode,
                          MAX(st.[state_code]) AS state,
                          tcg.pay_type AS payCode,
                          tcg.pay_rate AS payRate,
                          tcg.multiplier AS multiplier,
                          --tcg.schedule_occcupation_id
                          tcg.schedule_occupation_id AS scheduleOccupationId,
                          COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0) AS clientProductionJobNumberId,
                          tcg.tk1_val AS tk1Value,
                          tcg.tk2_val AS tk2Value,
                          tcg.tk3_val AS tk3Value,
                          tcg.tk4_val AS tk4Value,
                          tcg.tk5_val AS tk5Value,
                          tcg.tk6_val AS tk6Value,
                          tcg.tk7_val AS tk7Value,
                          tcg.tk8_val AS tk8Value,
                          tcg.tk9_val AS tk9Value,
                          tcg.tk10_val AS tk10Value,
                          MAX(wcstate.wc_code_id) AS wcCodeId,
                          wcstate.is_based_on_hours AS isBasedOnHours,
                          MAX(IIF(wcg.is_ot_premium = 1, 1, 0)) AS isExcludeOtPremium,
                          MAX(IIF(wcg.is_exclude_corp = 1, 1, 0)) AS isExcludeCorpGroup,
                          wcstate.is_exclude_corp AS isExcludeCorp,
                          0 AS isEmployeeWorkersCompensation,
                          wcstate.rate AS wcRate,
                          wcstate.limit AS wcLimit,
                          SUM(CASE
                                WHEN tcg.actual_work_hours > 0 THEN
                                  tcg.actual_work_hours
                                ELSE
                                  tcg.pay_units
                              END) AS sumCompableHours,
                          SUM(CASE
                                WHEN wcg.is_ot_premium = 0 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.is_expense = 1 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.actual_work_hours = 0
                                     AND tcg.pay_units = 0 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.pay_type = '940'
                                      OR tcg.pay_type = '47' THEN
                                  (tcg.pay_amount)
                                WHEN tcg.pay_type = '950' THEN
                                  (tcg.pay_amount * 0.666667)
                                WHEN tcg.pay_rate = tcg.hourly_pay_rate
                                     AND tch.rate_units = 'D'
                                     AND ISNULL(tch.timecard_type_id, 0) != 5
                                     AND tcg.scale = 1 THEN
                                  (tcg.pay_amount)
                                WHEN tch.rate_units = 'W'
                                     AND tcg.actual_work_hours = 1
                                     AND ISNULL(tch.timecard_type_id, 0) != 5 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.actual_work_hours > 0 THEN
                                  ROUND((tcg.actual_work_hours * tcg.hourly_pay_rate), 2)
                                WHEN tcg.scale = 1 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.scale > 1 THEN
                                  (tcg.pay_amount / tcg.scale)
                                ELSE
                                  (tcg.pay_units * tcg.hourly_pay_rate)
                              END) AS sumCompableAmount
          INTO            #tmp_compable_gross_list
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND ig.is_sent_to_accounting = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                 AND pb.is_deleted = 0
          --INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
          --                                                AND ivs.eor_employee_id = ps.eor_employee_id
          --                                                AND ivs.is_deleted = 0											   
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND pb.batch_id = tch.batch_id
          INNER JOIN      #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
          -- AND tcg.Project_Employee_Id = ivs.Project_Employee_Id
          INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                                                                  AND proj_loc.is_deleted = 0
          INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                     AND loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND ig.eor_id = emp.eor_id
                                                         AND emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Address perm_addr ON ps.eor_employee_id = perm_addr.eor_employee_id
                                                                       AND perm_addr.is_deleted = 0
                                                                       AND perm_addr.eor_employee_address_id = ps.eor_employee_address_res_id
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON ps.eor_employee_id = w4fed.eor_employee_id
                                                                  AND w4fed.is_deleted = 0
                                                                  AND w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          /*below join to check whether work state exists in tax_state, if not exist, should check with resident state*/
          LEFT JOIN       Capspay.Pr_Tax_States st1 ON st1.state_code = tcg.work_state
                                                       AND st1.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_States st ON st.[state_code] = CASE
                                                                          WHEN tcg.work_state = 'WA' THEN
                                                                            'WA' -- Can't opt out or in of WA
                                                                          WHEN cl.is_force_wc_on_res = 1
                                                                               AND COALESCE(w4fed.is_specify_sui_state, 0) = 1
                                                                               AND w4fed.sui_state != 'WA' THEN
                                                                            w4fed.sui_state
                                                                          WHEN cl.is_force_wc_on_res = 1
                                                                               AND perm_addr.country = 'US'
                                                                               AND perm_addr.[state] != 'WA' THEN
                                                                            perm_addr.[state]
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND COALESCE(w4fed.is_specify_sui_state, 0) = 1
                                                                               AND w4fed.sui_state != 'WA' THEN
                                                                            w4fed.sui_state
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND perm_addr.country = 'US'
                                                                               AND perm_addr.[state] != 'WA' THEN
                                                                            perm_addr.[state]
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND perm_addr.country != 'US' THEN
                                                                            'XX'
                                                                          /*if work state doesn't exist in tax states, check with resident state*/
                                                                          WHEN st1.state_code IS NULL THEN
                                                                            perm_addr.state
                                                                          ELSE
                                                                            tcg.work_state
                                                                        END
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                      AND sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                            AND sched_occ.wcomp_type_code = wcdef.work_comp_type
                                                            AND wcdef.is_deleted = 0
          INNER JOIN      Capspay.Ax_Work_Comp_Mapping wcmap ON wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                                AND st.[state_code] = wcmap.[state]
                                                                AND wcmap.is_deleted = 0
          INNER JOIN      Capspay.Cf_Wc_Group wcg ON wcg.wc_group_id = COALESCE(proj.wc_group_id, cl.wc_group_id)
                                                     AND (emp_type.employee_type_id != 2
                                                           OR wcg.is_exclude_corp = 0)
                                                     AND wcg.is_active = 1
                                                     AND wcg.is_deleted = 0
          INNER JOIN      Capspay.Cf_Wc_State wcstate ON wcg.wc_group_id = wcstate.wc_group_id
                                                         AND st.[state_code] = wcstate.[state]
                                                         AND wcstate.is_deleted = 0
                                                         AND COALESCE(wcstate.is_employee_workers_comp, 0) = 0
          WHERE           ig.is_sent_to_accounting = 0
                          AND ig.is_deleted = 0
                          AND COALESCE(tcha.is_negative_adjustment, 0) = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND wcstate.wc_state_id = (SELECT     TOP(1) wcstate2.wc_state_id
                                                     FROM       Capspay.Cf_Wc_State wcstate2
                                                     INNER JOIN Capspay.Cf_Wc_Code wccode ON wccode.wc_code_id = wcstate2.wc_code_id
                                                                                             AND wccode.is_deleted = 0
                                                     INNER JOIN Capspay.Ax_Work_Comp_Mapping wcmap2 ON wcstate2.[state] = wcmap2.[state]
                                                                                                       AND wcmap2.am_wcomp_code = CONCAT(wccode.wc_code, ISNULL(wcstate2.sub_wc_code, ''))
                                                                                                       AND wcmap2.is_deleted = 0
                                                     INNER JOIN Capspay.Ax_Work_Comp_Def wcdef2 ON wcdef2.ax_work_comp_def_id = wcmap2.ax_work_comp_def_id
                                                                                                   AND wcdef2.is_deleted = 0
                                                     WHERE      COALESCE(wcstate2.is_employee_workers_comp, 0) = 0
                                                                AND wcstate2.wc_group_id = wcstate.wc_group_id
                                                                AND wcstate2.[state] = wcstate.[state]
                                                                AND wcstate2.[state] = st.[state_code]
                                                                AND wcstate2.is_deleted = 0
                                                                AND CONVERT(DATE, COALESCE(wcstate2.effective_date, '2099-12-31')) <= CONVERT(DATE, COALESCE(ig.pay_date, GETDATE()))
                                                                AND wcdef2.contract_type_id = proj.contract_type_id
                                                                AND wcdef2.work_comp_type = sched_occ.wcomp_type_code
                                                     ORDER      BY
                                                      COALESCE(wcstate2.effective_date, '2099-12-31') DESC,
                                                      wcstate2.updated_on DESC)
          GROUP           BY
            ig.client_id,
            emp.eor_employee_id,
            wcstate.wc_state_id,
            emp_m.ssn,
            emp.pay_frequency,
            emp_type.employee_type,
            ps.pay_sheet_id,
            -- ivs.invoice_sheet_id,
            -- Ticket 1216 Need to break for multiple Work Weeks
            YEAR(tcg.work_start_date) * 100 + DATEPART(WEEK, tcg.work_start_date),
            -- Ticket 1772 Need to reset running total for cutoffs on change of State
            wcstate.[state],
            pb.batch_id,
            tch.start_of_week,
            tcg.work_start_date,
            tch.timecard_header_id,
            tcg.pay_type,
            tcg.pay_rate,
            tcg.multiplier,
            tcg.schedule_occupation_id,
            COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0),
            tcg.tk1_val,
            tcg.tk2_val,
            tcg.tk3_val,
            tcg.tk4_val,
            tcg.tk5_val,
            tcg.tk6_val,
            tcg.tk7_val,
            tcg.tk8_val,
            tcg.tk9_val,
            tcg.tk10_val,
            wcstate.wc_group_id,
            wcstate.is_based_on_hours,
            wcstate.is_exclude_corp,
            wcstate.rate,
            wcstate.limit

          INSERT INTO #tmp_compable_gross_list
          SELECT          ig.client_id AS clientId,
                          emp.pay_frequency AS payFrequency,
                          wcstate.state AS statewc,
                          wcstate.wc_state_id,
                          wcstate.wc_group_id AS wcGroupId,
                          wcstate.rate AS rate,
                          emp.eor_employee_id AS eorEmployeeId,
                          emp_m.ssn AS ssn,
                          emp_type.employee_type AS employeeType,
                          ps.pay_sheet_id AS paySheetId,
                          -- ivs.invoice_sheet_id AS invoiceSheetId,
                          tch.batch_id AS batchId,
                          tch.start_of_week AS startOfWeek,
                          MIN(tcg.work_start_date) AS workStartDate,
                          -- Ticket 1216 Need to break for multiple Work Weeks
                          YEAR(tcg.work_start_date) * 100 + DATEPART(WEEK, tcg.work_start_date) AS workWeek,
                          tch.timecard_header_id AS timecardHeaderId,
                          YEAR(tch.start_of_week) AS workYear,
                          CASE
                            WHEN COALESCE(MAX(tcg.geocode), '') > ' ' THEN
                              MAX(tcg.geocode)
                            ELSE
                              '99-999-999999'
                          END AS workGeocode,
                          MAX(st.state_code) AS state,
                          MAX(tcg.pay_type) AS payCode,
                          MAX(tcg.pay_rate) AS payRate,
                          MAX(tcg.multiplier) AS multiplier,
                          tcg.schedule_occupation_id AS scheduleOccupationId,
                          COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0) AS clientProductionJobNumberId,
                          tcg.tk1_val AS tk1Value,
                          tcg.tk2_val AS tk2Value,
                          tcg.tk3_val AS tk3Value,
                          tcg.tk4_val AS tk4Value,
                          tcg.tk5_val AS tk5Value,
                          tcg.tk6_val AS tk6Value,
                          tcg.tk7_val AS tk7Value,
                          tcg.tk8_val AS tk8Value,
                          tcg.tk9_val AS tk9Value,
                          tcg.tk10_val AS tk10Value,
                          MAX(wcstate.wc_code_id) AS wcCodeId,
                          wcstate.is_based_on_hours AS isBasedOnHours,
                          MAX(IIF(wcg.is_ot_premium = 1, 1, 0)) AS isExcludeOtPremium,
                          MAX(IIF(wcg.is_exclude_corp = 1, 1, 0)) AS isExcludeCorpGroup,
                          wcstate.is_exclude_corp AS isExcludeCorp,
                          1 AS isEmployeeWorkersCompensation,
                          wcstate.rate AS wcRate,
                          wcstate.limit AS wcLimit,
                          SUM(CASE
                                WHEN tcg.actual_work_hours > 0 THEN
                                  tcg.actual_work_hours
                                ELSE
                                  tcg.pay_units
                              END) AS sumCompableHours,
                          SUM(CASE
                                WHEN wcg.is_ot_premium = 0 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.is_expense = 1 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.actual_work_hours = 0
                                     AND tcg.pay_units = 0 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.pay_type = '940'
                                      OR tcg.pay_type = '47' THEN
                                  (tcg.pay_amount)
                                WHEN tcg.pay_type = '950' THEN
                                  (tcg.pay_amount * 0.666667)
                                WHEN tcg.pay_rate = tcg.hourly_pay_rate
                                     AND tch.rate_units = 'D'
                                     AND ISNULL(tch.timecard_type_id, 0) != 5
                                     AND tcg.scale = 1 THEN
                                  (tcg.pay_amount)
                                WHEN tch.rate_units = 'W'
                                     AND tcg.actual_work_hours = 1
                                     AND ISNULL(tch.timecard_type_id, 0) != 5 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.actual_work_hours > 0 THEN
                                  ROUND((tcg.actual_work_hours * tcg.hourly_pay_rate), 2)
                                WHEN tcg.scale = 1 THEN
                                  (tcg.pay_amount)
                                WHEN tcg.scale > 1 THEN
                                  (tcg.pay_amount / tcg.scale)
                                ELSE
                                  (tcg.pay_units * tcg.hourly_pay_rate)
                              END) AS sumCompableAmount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND ig.is_sent_to_accounting = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                 AND pb.is_deleted = 0
          --INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
          --                                                AND ivs.eor_employee_id = ps.eor_employee_id
          --                                                AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND pb.batch_id = tch.batch_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
          --	AND tcg.Project_Employee_Id = ivs.Project_Employee_Id
          INNER JOIN      Capspay.Su_Location loc ON tcg.location_id = loc.location_id
                                                     AND loc.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project_Location proj_loc ON tcg.project_location_id = proj_loc.project_location_id
                                                                  AND proj_loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND ig.eor_id = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Address perm_addr ON ps.eor_employee_id = perm_addr.eor_employee_id
                                                                       AND perm_addr.is_deleted = 0
                                                                       AND perm_addr.eor_employee_address_id = ps.eor_employee_address_res_id
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON ps.eor_employee_id = w4fed.eor_employee_id
                                                                  AND w4fed.is_deleted = 0
                                                                  AND w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          /*below join to check whether work state exists in tax_state, if not exist, should check with resident state*/
          LEFT JOIN       Capspay.Pr_Tax_States st1 ON st1.state_code = tcg.work_state
                                                       AND st1.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_States st ON st.state_code = CASE
                                                                        WHEN tcg.work_state = 'WA' THEN
                                                                          'WA' -- Can't opt out or in of WA
                                                                        WHEN cl.is_force_wc_on_res = 1
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 1
                                                                             AND w4fed.sui_state != 'WA' THEN
                                                                          w4fed.sui_state
                                                                        WHEN cl.is_force_wc_on_res = 1
                                                                             AND perm_addr.country = 'US'
                                                                             AND perm_addr.state != 'WA' THEN
                                                                          perm_addr.state
                                                                        WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 1
                                                                             AND w4fed.sui_state != 'WA' THEN
                                                                          w4fed.sui_state
                                                                        WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                             AND perm_addr.country = 'US'
                                                                             AND perm_addr.state != 'WA' THEN
                                                                          perm_addr.state
                                                                        WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                             AND perm_addr.country != 'US' THEN
                                                                          'XX'
                                                                        /*if work state doesn't exist in tax states, check with resident state*/
                                                                        WHEN st1.state_code IS NULL THEN
                                                                          perm_addr.state
                                                                        ELSE
                                                                          tcg.work_state
                                                                      END
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                      AND sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                            AND sched_occ.wcomp_type_code = wcdef.work_comp_type
                                                            AND wcdef.is_deleted = 0
          INNER JOIN      Capspay.Ax_Work_Comp_Mapping wcmap ON wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                                AND st.state_code = wcmap.state
                                                                AND wcmap.is_deleted = 0
          INNER JOIN      Capspay.Cf_Wc_Group wcg ON wcg.wc_group_id = COALESCE(proj.wc_group_id, cl.wc_group_id)
                                                     AND (emp_type.employee_type != 'CORP'
                                                           OR wcg.is_exclude_corp = 0)
                                                     AND wcg.is_active = 1
                                                     AND wcg.is_deleted = 0
          INNER JOIN      Capspay.Cf_Wc_State wcstate ON wcg.wc_group_id = wcstate.wc_group_id
                                                         AND st.state_code = wcstate.state
                                                         AND wcstate.is_deleted = 0
                                                         AND COALESCE(wcstate.is_employee_workers_comp, 0) = 1
          WHERE           ig.is_sent_to_accounting = 0
                          AND ig.is_deleted = 0
                          AND COALESCE(tcha.is_negative_adjustment, 0) = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND wcstate.wc_state_id = (SELECT     TOP(1) wcstate2.wc_state_id
                                                     FROM       Capspay.Cf_Wc_State wcstate2
                                                     INNER JOIN Capspay.Cf_Wc_Code wccode ON wccode.wc_code_id = wcstate2.wc_code_id
                                                                                             AND wccode.is_deleted = 0
                                                     INNER JOIN Capspay.Ax_Work_Comp_Mapping wcmap2 ON wcstate2.state = wcmap2.state
                                                                                                       AND wcmap2.am_wcomp_code = CONCAT(wccode.wc_code, ISNULL(wcstate2.sub_wc_code, ''))
                                                                                                       AND wcmap2.is_deleted = 0
                                                     INNER JOIN Capspay.Ax_Work_Comp_Def wcdef2 ON wcdef2.ax_work_comp_def_id = wcmap2.ax_work_comp_def_id
                                                                                                   AND wcdef2.is_deleted = 0
                                                     WHERE      COALESCE(wcstate2.is_employee_workers_comp, 0) = 1
                                                                AND wcstate2.wc_group_id = wcstate.wc_group_id
                                                                AND wcstate2.state = wcstate.state
                                                                AND wcstate2.state = st.state_code
                                                                AND wcstate2.is_deleted = 0
                                                                AND CONVERT(DATE, COALESCE(wcstate2.effective_date, '2099-12-31')) <= CONVERT(DATE, COALESCE(ig.pay_date, GETDATE()))
                                                                AND wcdef2.contract_type_id = proj.contract_type_id
                                                                AND wcdef2.work_comp_type = sched_occ.wcomp_type_code
                                                     ORDER      BY
                                                      COALESCE(wcstate2.effective_date, '2099-12-31') DESC,
                                                      wcstate2.updated_on DESC)
          GROUP           BY
            ig.client_id,
            emp.eor_employee_id,
            wcstate.wc_state_id,
            emp_m.ssn,
            emp.pay_frequency,
            emp_type.employee_type,
            ps.pay_sheet_id,
            -- ivs.invoice_sheet_id,
            -- Ticket 1216 Need to break for multiple Work Weeks
            YEAR(tcg.work_start_date) * 100 + DATEPART(WEEK, tcg.work_start_date),
            -- Ticket 1772 Need to reset running total for cutoffs on change of State
            wcstate.state,
            tch.batch_id,
            tch.start_of_week,
            --tcg.work_start_date,
            tch.timecard_header_id,
            --tcg.pay_type,
            --tcg.pay_rate,
            --tcg.multiplier,
            tcg.schedule_occupation_id,
            COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0),
            tcg.tk1_val,
            tcg.tk2_val,
            tcg.tk3_val,
            tcg.tk4_val,
            tcg.tk5_val,
            tcg.tk6_val,
            tcg.tk7_val,
            tcg.tk8_val,
            tcg.tk9_val,
            tcg.tk10_val,
            wcstate.wc_group_id,
            wcstate.is_based_on_hours,
            wcstate.is_exclude_corp,
            wcstate.rate,
            wcstate.limit

          SELECT eoremployeeid,
                 ssn,
                 employeetype,
                 paysheetid,
                 batchid,
                 startofweek,
                 workstartdate,
                 workweek,
                 timecardheaderid,
                 workyear,
                 workgeocode,
                 state,
                 paycode,
                 payrate,
                 multiplier,
                 scheduleoccupationid,
                 clientproductionjobnumberid,
                 tk1value,
                 tk2value,
                 tk3value,
                 tk4value,
                 tk5value,
                 tk6value,
                 tk7value,
                 tk8value,
                 tk9value,
                 tk10value,
                 wccodeid,
                 wc_state_id AS wcStateId,
                 isbasedonhours,
                 isexcludeotpremium,
                 isexcludecorpgroup,
                 isexcludecorp,
                 isemployeeworkerscompensation,
                 wcrate,
                 wclimit,
                 sumcompablehours,
                 sumcompableamount
          FROM   #tmp_compable_gross_list
          ORDER  BY
            isemployeeworkerscompensation,
            clientid,
            eoremployeeid,
            ssn,
            payfrequency,
            employeetype,
            paysheetid,
            -- Ticket 1216 Need to break for multiple Work Weeks
            workweek,
            -- Ticket 1772 Need to reset running total for cutoffs on change of State
            statewc,
            batchid,
            startofweek,
            workstartdate,
            timecardheaderid,
            paycode,
            payrate,
            multiplier,
            scheduleoccupationid,
            clientproductionjobnumberid,
            tk1value,
            tk2value,
            tk3value,
            tk4value,
            tk5value,
            tk6value,
            tk7value,
            tk8value,
            tk9value,
            tk10value,
            wcgroupid,
            isbasedonhours,
            isexcludecorp,
            rate,
            wclimit

          IF OBJECT_ID('tempdb..#tmp_compable_gross_list') IS NOT NULL
            DROP TABLE #tmp_compable_gross_list
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO
