SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_caps_tc_batch] (@P_Batch_Id           BIGINT = NULL,
                                               @P_Timecard_Header_Id BIGINT = NULL,
                                               @P_Only_Flagged       BIT = 0,
                                               @P_Only_Having_Notes  BIT = 0)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      SELECT     tch.timecard_header_id AS idtimecard_header,
                 cl.Client_name,
                 cl.Am_customer_num,
                 concat(proj.Proj_name, (CASE
                                        WHEN isnull(proj.Job_number, '') = '' THEN
                                          ''
                                        ELSE
                                          ' / '
                                      END), proj.Job_number) AS Proj_Name,
                 proj.Description,
                 proj.Am_job_num,
                 pb.Batch_id AS idbatch,
                 pb.Batch_type,
                 pb.Batch_description,
                 pb.Batch_status,
                 pb.Pay_date,
                 pb.Work_start_date,
                 pb.Am_transaction_num,
                 concat((isnull(concat(cl_emp.last_name, ', '), '')), isnull(cl_emp.first_name, '')) AS EmployeeName,
                 concat('xxx-xx-', SUBSTRING(cl_emp.ssn, 6, 4)) AS SSN,
                 cl_emp.is_corp_ind,
                 proj_emp.wcomp_type_code AS wcomp_type_code,
                 dept.department_name AS am_dept,
                 un.union_id AS union_id,
                 COALESCE(hire_loc.hire_location_code, '') AS uj_code,
                 COALESCE(hire_loc.hire_location_name, '') AS uj_name,
                 loc.loc_code,
                 CASE
                   WHEN loc_cnt.num_locs > 1 THEN
                     'Multiple'
                   ELSE
                     concat(loc.loc_name, '-', proj_loc.zip)
                 END AS loc_name,
                 loc.loc_state,
                 COALESCE(tch.pay_rate, occ.pay_rate) AS pay_rate,
                 COALESCE(tch.rate_units, occ.rate_units) AS rate_units,
                 occ.hourly_pay_rate,
                 occ.hourly_ot_rate,
                 COALESCE(tch.guarantee_hours, occ.guarantee_hours) AS guarantee_hours,
                 COALESCE(tch.guarantee_days, occ.guarantee_days) AS guarantee_days,
                 tch.start_of_week AS startOFWeek,
                 cont.[contract_name],
                 sched_occ.occ_code,
                 sched_occ.[description] AS occ_description,
                 tch.pay_rate,
                 tch.rate_units,
                 tch.hourly_pay_rate,
                 tch.hourly_ot_rate,
                 tch.total_gross,
                 car_code,
                 isnull(car_amount, 0) AS CAR_Amount,
                 kit1_code,
                 isnull(kit1_amount, 0) AS KIT1_Amount,
                 kit2_code,
                 isnull(kit2_amount, 0) AS KIT2_Amount,
                 kit3_code,
                 isnull(kit3_amount, 0) AS KIT3_Amount,
                 pd_code,
                 isnull(pd_amount, 0) AS PD_Amount,
                 mil_code,
                 isnull(mil_amount, 0) AS MIL_Amount,
                 ot_code,
                 isnull(ot_amount, 0) AS OT_Amount,
                 COALESCE(txt.comment, '') AS notesText,
                 --    COALESCE(fringe_VAC_timecard_header_id,'') AS fringe_VAC_timecard_header_id,
                 COALESCE(fringe_pay_type_code_vac, '') AS fringe_pay_type_code_VAC,
                 COALESCE(fringe_costcode_vac, '') AS fringe_costcode_VAC,
                 COALESCE(fringe_gross_vac, 0.00) AS fringe_gross_VAC,
                 --    COALESCE(fringe_HOL_timecard_header_id,'') AS fringe_HOL_timecard_header_id,
                 COALESCE(fringe_pay_type_code_hol, '') AS fringe_pay_type_code_HOL,
                 COALESCE(fringe_costcode_hol, '') AS fringe_costcode_HOL,
                 COALESCE(fringe_gross_hol, 0.00) AS fringe_gross_HOL,
                 COALESCE(fringe_pay_type_code_oth, '') AS fringe_pay_type_code_OTH,
                 COALESCE(fringe_costcode_oth, '') AS fringe_costcode_OTH,
                 COALESCE(fringe_gross_oth, 0.00) AS fringe_gross_OTH,
                 COALESCE(fringe_pay_type_code_pf, '') AS fringe_pay_type_code_PF,
                 COALESCE(fringe_costcode_pf, '') AS fringe_costcode_PF,
                 COALESCE(fringe_gross_pf, 0.00) AS fringe_gross_PF,
                 COALESCE(fringe_gross_er, 0.00) AS fringe_gross_ER,
                 concat('Ref: Batch(', RTRIM(LTRIM(CAST(pb.Batch_id AS CHAR))), '),TC(', RTRIM(LTRIM(CAST(tch.timecard_header_id AS CHAR))), ')') AS ID_Ref,
                 isnull(eor.logo_path, '') AS logo_path,
                 eor.corp_name AS eor_name,
                 eor.fed_id,
                 LA.process_center_name AS LA_Process_Center_Name,
                 LA.addr_line_1 AS LA_Addr_Line_1,
                 LA.addr_line_2 AS LA_Addr_Line_2,
                 LA.addr_city AS LA_Addr_City,
                 LA.addr_state AS LA_Addr_State,
                 LA.addr_zip AS LA_Addr_Zip,
                 LA.phone AS LA_phone,
                 CH.process_center_name AS CH_Process_Center_Name,
                 CH.addr_line_1 AS CH_Addr_Line_1,
                 CH.addr_line_2 AS CH_Addr_Line_2,
                 CH.addr_city AS CH_Addr_City,
                 CH.addr_state AS CH_Addr_State,
                 CH.addr_zip AS CH_Addr_Zip,
                 CH.phone AS CH_phone,
                 NY.process_center_name AS NY_Process_Center_Name,
                 NY.addr_line_1 AS NY_Addr_Line_1,
                 NY.addr_line_2 AS NY_Addr_Line_2,
                 NY.addr_city AS NY_Addr_City,
                 NY.addr_state AS NY_Addr_State,
                 NY.addr_zip AS NY_Addr_Zip,
                 NY.phone AS NY_phone,
                 iif(expense.Exp_timecard_header_id IS NOT NULL, 1, 0) AS Has_Expense
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                        AND 0 = pb.is_deleted
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND 0 = proj.is_deleted
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.Client_id
                                         AND 0 = cl.Is_deleted
      INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                         AND 0 = proj_emp.is_deleted
      INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                               AND 0 = cl_emp.is_deleted
      INNER JOIN Capspay.Em_Occupation occ ON tch.occupation_id = occ.occupation_id
                                              AND 0 = occ.is_deleted
      INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON occ.Schedule_Occupation_Id=sched_occ.Schedule_Occupation_Id AND sched_occ.Is_Deleted=0
      LEFT JOIN  Capspay.Su_Hire_Location hire_loc ON proj_emp.hire_location_id = hire_loc.hire_location_id
                                                      AND 0 = hire_loc.is_deleted
      INNER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                         AND proj_loc.is_deleted = 0
      INNER JOIN Capspay.Su_Location loc ON tch.location_id = loc.location_id
                                            AND 0 = loc.is_deleted
      INNER JOIN Capspay.Hg_Schedule sched ON proj_emp.schedule_id = sched.schedule_id
                                              AND 0 = sched.is_deleted
      INNER JOIN Capspay.Hg_Union_Contract un_cont ON sched.union_contract_id = un_cont.union_contract_id
                                                      AND 0 = un_cont.is_deleted
      INNER JOIN CapsPay.Hg_Contract cont ON cont.Contract_Id = un_cont.Contract_Id AND cont.Is_Deleted=0
      INNER JOIN Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                              AND 0 = un.is_deleted
      LEFT OUTER JOIN CapsPay.Cl_Department dept ON dept.Department_Id = proj_emp.Department_Id AND dept.Is_Deleted=0
      LEFT JOIN  (SELECT st.parent_key AS timecard_header_id,
                         COUNT(*) AS notes,
                         st.comment AS comment
                  FROM   Su_Text st
                  WHERE  st.is_deleted = 0
                         AND (parent_table = 'TCH')
                         AND LEN(RTRIM(LTRIM(st.comment))) > 0
                  GROUP  BY
                   st.parent_key,
                   st.comment) txt ON txt.timecard_header_id = tch.timecard_header_id
      LEFT JOIN  (SELECT timecard_header_id AS exp_timecard_header_id,
                         car_code AS CAR_Code,
                         SUM(isnull(car_amount, 0)) AS CAR_Amount,
                         kit1_code AS KIT1_Code,
                         SUM(isnull(kit1_amount, 0)) AS KIT1_Amount,
                         kit2_code AS KIT2_Code,
                         SUM(isnull(kit2_amount, 0)) AS KIT2_Amount,
                         kit3_code AS KIT3_Code,
                         SUM(isnull(kit3_amount, 0)) AS KIT3_Amount,
                         pd_code AS PD_Code,
                         SUM(isnull(pd_amount, 0)) AS PD_Amount,
                         mil_code AS MIL_Code,
                         SUM(isnull(mil_amount, 0)) AS MIL_Amount,
                         ot_code AS OT_Code,
                         SUM(isnull(ot_amount, 0)) AS OT_Amount
                  FROM   (SELECT timecard_header_id,
                                 CASE
                                   WHEN (expense_code = 'CAR') THEN
                                     aicp_code
                                 END AS CAR_Code,
                                 CASE
                                   WHEN (expense_code = 'CAR') THEN
                                     SUM(isnull(expense_amount, 0))
                                 END AS CAR_Amount,
                                 CASE
                                   WHEN (expense_code = 'KIT'
                                          OR expense_code = 'KITN')
                                        AND rownumber = 1 THEN
                                     aicp_code
                                 END AS KIT1_Code,
                                 CASE
                                   WHEN (expense_code = 'KIT'
                                          OR expense_code = 'KITN')
                                        AND rownumber = 1 THEN
                                     SUM(isnull(expense_amount, 0))
                                 END AS KIT1_Amount,
                                 CASE
                                   WHEN (expense_code = 'KIT'
                                          OR expense_code = 'KITN')
                                        AND rownumber = 2 THEN
                                     aicp_code
                                 END AS KIT2_Code,
                                 CASE
                                   WHEN (expense_code = 'KIT'
                                          OR expense_code = 'KITN')
                                        AND rownumber = 2 THEN
                                     SUM(isnull(expense_amount, 0))
                                 END AS KIT2_Amount,
                                 CASE
                                   WHEN (expense_code = 'KIT'
                                          OR expense_code = 'KITN')
                                        AND rownumber = 3 THEN
                                     aicp_code
                                 END AS KIT3_Code,
                                 CASE
                                   WHEN (expense_code = 'KIT'
                                          OR expense_code = 'KITN')
                                        AND rownumber = 3 THEN
                                     SUM(isnull(expense_amount, 0))
                                 END AS KIT3_Amount,
                                 CASE
                                   WHEN (expense_code = 'PD'
                                          OR expense_code = 'PDN') THEN
                                     aicp_code
                                 END AS PD_Code,
                                 CASE
                                   WHEN (expense_code = 'PD'
                                          OR expense_code = 'PDN') THEN
                                     SUM(isnull(expense_amount, 0))
                                 END AS PD_Amount,
                                 CASE
                                   WHEN (expense_code = 'MIL'
                                          OR expense_code = 'MILN') THEN
                                     aicp_code
                                 END AS MIL_Code,
                                 CASE
                                   WHEN (expense_code = 'MIL'
                                          OR expense_code = 'MILN') THEN
                                     SUM(isnull(expense_amount, 0))
                                 END AS MIL_Amount,
                                 CASE
                                   WHEN NOT (expense_code IN ('CAR', 'KIT', 'KITN', 'PD',
                                                              'PDN', 'MIL', 'MILN')) THEN
                                     aicp_code
                                 END AS OT_Code,
                                 CASE
                                   WHEN NOT (expense_code IN ('CAR', 'KIT', 'KITN', 'PD',
                                                              'PDN', 'MIL', 'MILN')) THEN
                                     SUM(isnull(expense_amount, 0))
                                 END AS OT_Amount
                          FROM   (SELECT     iif(NOT(expense_code = 'KIT'
                                                      OR expense_code = 'KITN'), 1, row_number()
                                                                                      OVER (
                                                                                        Partition BY tch.timecard_header_id
                                                                                        ORDER BY expense_code)) AS RowNumber,
                                             tch.timecard_header_id,
                                             exp_def.expense_code,
                                             COALESCE(tce.tk1_val, '') AS AICP_Code,
                                             SUM(isnull(tce.expense_amount, 0)) AS Expense_Amount,
                                             NULL AS prev_value
                                  FROM       Capspay.Tc_Timecard_Header tch
                                  INNER JOIN Capspay.Tc_Expense tce ON tch.timecard_header_id = tce.timecard_header_id
                                                                       AND 0 = tce.is_deleted
                                  INNER JOIN Capspay.As_Expense_Definition exp_def ON tce.expense_definition_id = exp_def.expense_definition_id
                                                                                      AND 0 = exp_def.is_deleted
                                  WHERE      tch.is_deleted = 0
                                             AND tch.batch_id = @P_Batch_Id
                                  GROUP      BY
                                   tch.timecard_header_id,
                                   exp_def.expense_code,
                                   COALESCE(tce.tk1_val, '')) exp_agg
                          GROUP  BY
                           timecard_header_id,
                           rownumber,
                           aicp_code,
                           expense_code) exp_rollup
                  GROUP  BY
                   timecard_header_id,
                   car_code,
                   kit1_code,
                   kit2_code,
                   kit3_code,
                   pd_code,
                   mil_code,
                   ot_code) expense ON tch.timecard_header_id = expense.Exp_timecard_header_id
      LEFT JOIN  (SELECT     tch.timecard_header_id AS loc_cnttimecard_header_id,
                             COUNT(DISTINCT tcd.location_id) AS num_locs
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                            AND 0 = tcd.is_deleted
                  WHERE      (@P_Batch_Id IS NULL
                               OR tch.batch_id = @P_Batch_Id)
                             AND (@P_Timecard_Header_Id IS NULL
                                   OR tch.timecard_header_id = @P_Timecard_Header_Id)
                             AND tch.is_deleted = 0
                  GROUP      BY
                   tch.timecard_header_id) loc_cnt ON tch.timecard_header_id = loc_cnt.loc_cnttimecard_header_id
      LEFT JOIN  (SELECT     tch.timecard_header_id AS fringe_VAC_timecard_header_id,
                             tcg.pay_type_code AS fringe_pay_type_code_VAC,
                             concat(COALESCE(tcg.tk1_val, ''), CASE
                                                                 WHEN (COALESCE(tcg.tk2_val, '') = '') THEN
                                                                   ''
                                                                 ELSE
                                                                   concat('.', COALESCE(tcg.tk2_val, ''))
                                                               END, CASE
                                                                      WHEN (COALESCE(tcg.tk3_val, '') = '') THEN
                                                                        ''
                                                                      ELSE
                                                                        concat('.', COALESCE(tcg.tk3_val, ''))
                                                                    END, CASE
                                                                           WHEN (COALESCE(tcg.tk4_val, '') = '') THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('.', COALESCE(tcg.tk4_val, ''))
                                                                         END, CASE
                                                                                WHEN (COALESCE(tcg.tk5_val, '') = '') THEN
                                                                                  ''
                                                                                ELSE
                                                                                  concat('.', COALESCE(tcg.tk5_val, ''))
                                                                              END) AS fringe_costcode_VAC,
                             SUM(tcg.G_gross) AS fringe_gross_VAC
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                              AND 0 = tcg.is_deleted
                  INNER JOIN Capspay.Tc_Fringe tcf ON tcg.timecard_day_id = tcf.timecard_day_id
                                                      AND tcf.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Line frl ON tcf.fr_fringe_line_id = frl.fr_fringe_line_id
                                                           AND frl.pay_type_code = tcg.Pay_type_code
                                                           AND frl.is_pay_to_employee = 1
                                                           AND frl.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Type frt ON frl.fr_fringe_type_id = frt.fr_fringe_type_id
                                                           AND frt.is_vacation = 1
                                                           AND frt.is_deleted = 0
                  WHERE      (@P_Batch_Id IS NULL
                               OR tch.batch_id = @P_Batch_Id)
                             AND (@P_Timecard_Header_Id IS NULL
                                   OR tch.timecard_header_id = @P_Timecard_Header_Id)
                             AND tch.is_deleted = 0
                  GROUP      BY
                   tch.timecard_header_id,
                   tcg.pay_type_code,
                   concat(COALESCE(tcg.tk1_val, ''), CASE
                                                       WHEN (COALESCE(tcg.tk2_val, '') = '') THEN
                                                         ''
                                                       ELSE
                                                         concat('.', COALESCE(tcg.tk2_val, ''))
                                                     END, CASE
                                                            WHEN (COALESCE(tcg.tk3_val, '') = '') THEN
                                                              ''
                                                            ELSE
                                                              concat('.', COALESCE(tcg.tk3_val, ''))
                                                          END, CASE
                                                                 WHEN (COALESCE(tcg.tk4_val, '') = '') THEN
                                                                   ''
                                                                 ELSE
                                                                   concat('.', COALESCE(tcg.tk4_val, ''))
                                                               END, CASE
                                                                      WHEN (COALESCE(tcg.tk5_val, '') = '') THEN
                                                                        ''
                                                                      ELSE
                                                                        concat('.', COALESCE(tcg.tk5_val, ''))
                                                                    END)) fringe_VAC ON tch.timecard_header_id = fringe_VAC.fringe_vac_timecard_header_id
      LEFT JOIN  (SELECT     tch.timecard_header_id AS fringe_HOL_timecard_header_id,
                             tcg.pay_type_code AS fringe_pay_type_code_HOL,
                             concat(COALESCE(tcg.tk1_val, ''), CASE
                                                                 WHEN (COALESCE(tcg.tk2_val, '') = '') THEN
                                                                   ''
                                                                 ELSE
                                                                   concat('.', COALESCE(tcg.tk2_val, ''))
                                                               END, CASE
                                                                      WHEN (COALESCE(tcg.tk3_val, '') = '') THEN
                                                                        ''
                                                                      ELSE
                                                                        concat('.', COALESCE(tcg.tk3_val, ''))
                                                                    END, CASE
                                                                           WHEN (COALESCE(tcg.tk4_val, '') = '') THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('.', COALESCE(tcg.tk4_val, ''))
                                                                         END, CASE
                                                                                WHEN (COALESCE(tcg.tk5_val, '') = '') THEN
                                                                                  ''
                                                                                ELSE
                                                                                  concat('.', COALESCE(tcg.tk5_val, ''))
                                                                              END) AS fringe_costcode_HOL,
                             SUM(tcg.g_gross) AS fringe_gross_HOL
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                              AND 0 = tcg.is_deleted
                  INNER JOIN Capspay.Tc_Fringe tcf ON tcg.Timecard_day_id = tcf.timecard_day_id
                                                      AND tcf.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Line frl ON tcf.fr_fringe_line_id = frl.fr_fringe_line_id
                                                           AND frl.pay_type_code = tcg.Pay_type_code
                                                           AND frl.is_pay_to_employee = 1
                                                           AND frl.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Type frt ON frl.fr_fringe_type_id = frt.fr_fringe_type_id
                                                           AND frt.is_holiday = 1
                                                           AND frt.is_deleted = 0
                  WHERE      (@P_Batch_Id IS NULL
                               OR tch.batch_id = @P_Batch_Id)
                             AND (@P_Timecard_Header_Id IS NULL
                                   OR tch.timecard_header_id = @P_Timecard_Header_Id)
                             AND tch.is_deleted = 0
                  GROUP      BY
                   tch.timecard_header_id,
                   tcg.pay_type_code,
                   concat(COALESCE(tcg.tk1_val, ''), CASE
                                                       WHEN (COALESCE(tcg.tk2_val, '') = '') THEN
                                                         ''
                                                       ELSE
                                                         concat('.', COALESCE(tcg.tk2_val, ''))
                                                     END, CASE
                                                            WHEN (COALESCE(tcg.tk3_val, '') = '') THEN
                                                              ''
                                                            ELSE
                                                              concat('.', COALESCE(tcg.tk3_val, ''))
                                                          END, CASE
                                                                 WHEN (COALESCE(tcg.tk4_val, '') = '') THEN
                                                                   ''
                                                                 ELSE
                                                                   concat('.', COALESCE(tcg.tk4_val, ''))
                                                               END, CASE
                                                                      WHEN (COALESCE(tcg.tk5_val, '') = '') THEN
                                                                        ''
                                                                      ELSE
                                                                        concat('.', COALESCE(tcg.tk5_val, ''))
                                                                    END)) fringe_HOL ON tch.timecard_header_id = fringe_HOL.fringe_hol_timecard_header_id
      LEFT JOIN  (SELECT     tcg.timecard_header_id AS fringe_OTH_timecard_header_id,
                             tcg.pay_type_code AS fringe_pay_type_code_OTH,
                             concat(COALESCE(tcg.tk1_val, ''), CASE
                                                                 WHEN (COALESCE(tcg.tk2_val, '') = '') THEN
                                                                   ''
                                                                 ELSE
                                                                   concat('.', COALESCE(tcg.tk2_val, ''))
                                                               END, CASE
                                                                      WHEN (COALESCE(tcg.tk3_val, '') = '') THEN
                                                                        ''
                                                                      ELSE
                                                                        concat('.', COALESCE(tcg.tk3_val, ''))
                                                                    END, CASE
                                                                           WHEN (COALESCE(tcg.tk4_val, '') = '') THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('.', COALESCE(tcg.tk4_val, ''))
                                                                         END, CASE
                                                                                WHEN (COALESCE(tcg.tk5_val, '') = '') THEN
                                                                                  ''
                                                                                ELSE
                                                                                  concat('.', COALESCE(tcg.tk5_val, ''))
                                                                              END) AS fringe_costcode_OTH,
                             SUM(tcg.g_gross) AS fringe_gross_OTH
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                              AND 0 = tcg.is_deleted
                  INNER JOIN Capspay.Tc_Fringe tcf ON tcg.timecard_day_id = tcf.timecard_day_id
                                                      AND tcf.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Line frl ON tcf.fr_fringe_line_id = frl.fr_fringe_line_id
                                                           AND frl.pay_type_code = tcg.Pay_type_code
                                                           AND frl.is_pay_to_employee = 1
                                                           AND frl.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Type frt ON frl.fr_fringe_type_id = frt.fr_fringe_type_id
                                                           AND frt.is_vacation != 1
                                                           AND frt.is_holiday != 1
                                                           AND frt.is_deleted = 0
                  WHERE      (@P_Batch_Id IS NULL
                               OR tch.batch_id = @P_Batch_Id)
                             AND (@P_Timecard_Header_Id IS NULL
                                   OR tch.timecard_header_id = @P_Timecard_Header_Id)
                             AND tch.is_deleted = 0
                  GROUP      BY
                   tcg.timecard_header_id,
                   tcg.pay_type_code,
                   concat(COALESCE(tcg.tk1_val, ''), CASE
                                                       WHEN (COALESCE(tcg.tk2_val, '') = '') THEN
                                                         ''
                                                       ELSE
                                                         concat('.', COALESCE(tcg.tk2_val, ''))
                                                     END, CASE
                                                            WHEN (COALESCE(tcg.tk3_val, '') = '') THEN
                                                              ''
                                                            ELSE
                                                              concat('.', COALESCE(tcg.tk3_val, ''))
                                                          END, CASE
                                                                 WHEN (COALESCE(tcg.tk4_val, '') = '') THEN
                                                                   ''
                                                                 ELSE
                                                                   concat('.', COALESCE(tcg.tk4_val, ''))
                                                               END, CASE
                                                                      WHEN (COALESCE(tcg.tk5_val, '') = '') THEN
                                                                        ''
                                                                      ELSE
                                                                        concat('.', COALESCE(tcg.tk5_val, ''))
                                                                    END)) fringe_OTH ON tch.timecard_header_id = fringe_OTH.fringe_oth_timecard_header_id
      LEFT JOIN  (SELECT     tch.timecard_header_id AS fringe_ER_timecard_header_id,
                             SUM(tcf.fringe_amount) AS fringe_gross_ER
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                              AND 0 = tcg.Is_deleted
                  INNER JOIN Capspay.Tc_Fringe tcf ON tcg.Timecard_day_id = tcf.timecard_day_id
                                                      AND tcf.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Line frl ON tcf.fr_fringe_line_id = frl.fr_fringe_line_id
                                                           AND frl.is_pay_to_employee = 0
                                                           AND frl.is_deleted = 0
                  WHERE      (@P_Batch_Id IS NULL
                               OR tch.batch_id = @P_Batch_Id)
                             AND (@P_Timecard_Header_Id IS NULL
                                   OR tch.timecard_header_id = @P_Timecard_Header_Id)
                             AND tch.is_deleted = 0
                  GROUP      BY
                   tch.timecard_header_id) fringe_ER ON tch.timecard_header_id = fringe_ER.fringe_er_timecard_header_id
      LEFT JOIN  (SELECT     tch.timecard_header_id AS fringe_PF_timecard_header_id,
                             tcg.pay_type_code AS fringe_pay_type_code_PF,
                             concat(COALESCE(tcg.tk1_val, ''), CASE
                                                                 WHEN (COALESCE(tcg.tk2_val, '') = '') THEN
                                                                   ''
                                                                 ELSE
                                                                   concat('.', COALESCE(tcg.tk2_val, ''))
                                                               END, CASE
                                                                      WHEN (COALESCE(tcg.tk3_val, '') = '') THEN
                                                                        ''
                                                                      ELSE
                                                                        concat('.', COALESCE(tcg.tk3_val, ''))
                                                                    END, CASE
                                                                           WHEN (COALESCE(tcg.tk4_val, '') = '') THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('.', COALESCE(tcg.tk4_val, ''))
                                                                         END, CASE
                                                                                WHEN (COALESCE(tcg.tk5_val, '') = '') THEN
                                                                                  ''
                                                                                ELSE
                                                                                  concat('.', COALESCE(tcg.tk5_val, ''))
                                                                              END) AS fringe_costcode_PF,
                             SUM(tcg.G_gross) AS fringe_gross_PF
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                              AND 0 = tcg.is_deleted
                  WHERE      (@P_Batch_Id IS NULL
                               OR tch.batch_id = @P_Batch_Id)
                             AND (@P_Timecard_Header_Id IS NULL
                                   OR tch.timecard_header_id = @P_Timecard_Header_Id)
                             AND tch.is_deleted = 0
                             AND pay_type_code = 'PF'
                  GROUP      BY
                   tch.timecard_header_id,
                   tcg.pay_type_code,
                   concat(COALESCE(tcg.tk1_val, ''), CASE
                                                       WHEN (COALESCE(tcg.tk2_val, '') = '') THEN
                                                         ''
                                                       ELSE
                                                         concat('.', COALESCE(tcg.tk2_val, ''))
                                                     END, CASE
                                                            WHEN (COALESCE(tcg.tk3_val, '') = '') THEN
                                                              ''
                                                            ELSE
                                                              concat('.', COALESCE(tcg.tk3_val, ''))
                                                          END, CASE
                                                                 WHEN (COALESCE(tcg.tk4_val, '') = '') THEN
                                                                   ''
                                                                 ELSE
                                                                   concat('.', COALESCE(tcg.tk4_val, ''))
                                                               END, CASE
                                                                      WHEN (COALESCE(tcg.tk5_val, '') = '') THEN
                                                                        ''
                                                                      ELSE
                                                                        concat('.', COALESCE(tcg.tk5_val, ''))
                                                                    END)) fringe_PF ON tch.timecard_header_id = fringe_PF.fringe_pf_timecard_header_id
      INNER JOIN Capspay.Aa_Eor eor ON cl.Eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Office LA ON LA.office_abrev = 'LA'
                                         AND LA.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Office CH ON CH.office_abrev = 'CH'
                                         AND CH.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Office NY ON NY.office_abrev = 'NY'
                                         AND NY.is_deleted = 0
      WHERE      (@P_Batch_Id IS NULL
                   OR tch.batch_id = @P_Batch_Id)
                 AND (@P_Timecard_Header_Id IS NULL
                       OR tch.timecard_header_id = @P_Timecard_Header_Id)
                 AND tch.is_deleted = 0
                 AND ((CASE
                         WHEN isnull(@P_Only_Flagged, 0) = 0 THEN
                           1
                         WHEN tch.is_flagged = @P_Only_Flagged THEN
                           1
                         ELSE
                           0
                       END) = 1)
                 AND ((CASE
                         WHEN isnull(@P_Only_Having_Notes, 0) = 0 THEN
                           1
                         WHEN txt.notes = @P_Only_Having_Notes THEN
                           1
                         ELSE
                           0
                       END) = 1)
      ORDER      BY
        employeename,
        tch.start_of_week,
        tch.timecard_header_id;
  END 
GO
