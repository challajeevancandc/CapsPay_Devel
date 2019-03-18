SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[usp_approve_batch] (@P_Batch_Id BIGINT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @V_Cpjn_Id INT;
      DECLARE @V_Eor_Id INT;
      DECLARE @V_Error_Msg TABLE
        (
           id            INT IDENTITY,
           error_message VARCHAR(MAX),
           iswarning     BIT DEFAULT 0
        );

      -- Automatic match of timecards if possible
      IF OBJECT_ID('tempdb..#zz_tch_employees') IS NOT NULL
        DROP TABLE #zz_tch_employees;

      IF OBJECT_ID('tempdb..#zz_tch') IS NOT NULL
        DROP TABLE #zz_tch;

      IF OBJECT_ID('tempdb..#zz_eor_employees') IS NOT NULL
        DROP TABLE #zz_eor_employees;

      IF OBJECT_ID('tempdb..#tmp_employee_id') IS NOT NULL
        DROP TABLE #tmp_employee_id;

      IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
        DROP TABLE #tmp_sick_data;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_missing_fringes') IS NOT NULL
        DROP TABLE #tmp_missing_fringes

      -- To check Batch is in Open or not
      INSERT INTO @V_Error_Msg
      SELECT error_msg,
             0
      FROM   (SELECT 'isApproved - Batch is already Approved' AS Error_msg
              FROM   Capspay.Pa_Batch
              WHERE  batch_id = @P_Batch_Id
                     AND is_deleted = 0
                     AND batch_status NOT IN ('Open', 'Submitted', 'InReview')) AS a;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      -- Ticket# 1373  Updating tcg with batch's CPJN# if tcg has no CPJN#
      UPDATE tcg
      SET    Client_Prod_Job_Num_Id = pb.client_prod_job_num_id
      FROM   Capspay.Tc_Timecard_Gross tcg
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tch.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
      WHERE  tch.batch_id = @P_Batch_Id
             AND tcg.client_prod_job_num_id IS NULL
             AND pb.client_prod_job_num_id IS NOT NULL;

      -- To update pay type sick time accrual
      UPDATE tcg
      SET    tcg.Is_Pay_Type_Sick_Time_Accrual = pt.is_sicktime_accrual
      FROM   CapsPay.Tc_Timecard_Gross tcg
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tch.is_deleted = 0
             INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type = IIF(tcg.pay_type IS NULL
                                                                     OR tcg.pay_type = '', '---', tcg.pay_type)
                                                  AND pt.is_deleted = 0
             JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                         AND pb.is_deleted = 0
      WHERE  pb.batch_type IN ('Adjustment', 'Reissue-Checks', 'Accr-Payout')
             AND tcg.is_pay_type_sick_time_accrual = 0
             AND pb.batch_id = @P_Batch_Id
             AND tcg.is_deleted = 0;

      SELECT     @V_Eor_Id = cl.eor_id
      FROM       Capspay.Cl_Client cl WITH ( NOLOCK )
      INNER JOIN Capspay.Cl_Project cp WITH ( NOLOCK ) ON cp.client_id = cl.client_id
      INNER JOIN Capspay.Pa_Batch pb WITH ( NOLOCK ) ON pb.project_id = cp.project_id
      WHERE      cl.is_deleted = 0
                 AND cp.is_deleted = 0
                 AND pb.is_deleted = 0
                 AND pb.batch_id = @P_Batch_Id;

      SELECT     tch.timecard_header_id,
                 em.employee_id,
                 em.last_name,
                 em.first_name,
                 em.ssn
      INTO       #zz_tch
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
      INNER JOIN Capspay.Em_Employee em ON em.employee_id = epe.employee_id
      WHERE      tch.is_deleted = 0
                 AND epe.is_deleted = 0
                 AND em.is_deleted = 0
                 AND tch.batch_id = @P_Batch_Id
                 AND tch.eor_employee_id IS NULL;

      SELECT DISTINCT
             last_name,
             first_name,
             ssn
      INTO   #zz_tch_employees
      FROM   #zz_tch;

      SELECT     eo.eor_employee_master_id,
                 em.first_name,
                 em.last_name,
                 em.ssn,
                 MAX(eo.eor_employee_id) AS eor_employee_id
      INTO       #zz_eor_employees
      FROM       Capspay.Eo_Eor_Employee eo
      INNER JOIN Capspay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = eo.eor_employee_master_id
      INNER JOIN #zz_tch_employees t1 ON t1.first_name = em.first_name
                                         AND t1.last_name = em.last_name
                                         AND t1.ssn = em.ssn
      WHERE      eo.is_deleted = 0
                 AND em.is_deleted = 0
                 AND eo.eor_id = @V_Eor_Id
      GROUP      BY
        eo.eor_employee_master_id,
        em.first_name,
        em.last_name,
        em.ssn
      HAVING
        COUNT(eo.eor_employee_id) = 1;

      UPDATE Capspay.Tc_Timecard_Header
      SET    eor_employee_id = t2.eor_employee_id,
             updated_on = GETDATE()
      FROM   Capspay.Tc_Timecard_Header tch
             INNER JOIN #zz_tch t1 ON t1.timecard_header_id = tch.timecard_header_id
             INNER JOIN #zz_eor_employees t2 ON t2.first_name = t1.first_name
                                                AND t1.last_name = t2.last_name
                                                AND t1.ssn = t2.ssn
      WHERE  tch.is_deleted = 0;

      UPDATE Capspay.Em_Employee
      SET    eor_employee_id = t2.eor_employee_id,
             updated_on = GETDATE(),
             source = 'APPROVE_BATCH'
      FROM   Capspay.Em_Employee em
             INNER JOIN #zz_tch t1 ON em.employee_id = t1.employee_id
             INNER JOIN #zz_eor_employees t2 ON t2.first_name = t1.first_name
                                                AND t1.last_name = t2.last_name
                                                AND t1.ssn = t2.ssn
      WHERE  em.is_deleted = 0;

      -- 
      --Gross lines table for further process
      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT          tch.timecard_header_id,
                             COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                             occ.occupation_id,
                             sched_occ.schedule_occupation_id,
                             sched_occ.occ_code,
                             ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                             tcg.pay_type,
                             tcg.pay_type_id,
                             tch.eor_employee_id,
                             cont.contract_id,
                             un.union_local_id,
                             proj_loc.project_location_id,
                             ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                             tcg.work_state,
                             tcg.g_gross AS pay_amount,
                             tcg.is_pensionable AS is_fringeable,
                             pb.project_id,
                             tch.timecard_header_adjusted_from_id,
                             tcg.timecard_gross_id,
                             NULL AS timecard_expense_id,
                             NULL AS Timecard_Other_Pay_Id,
                             tcg.work_status,
                             tcg.work_zone,
                             tcg.is_on_prod,
                             tcg.work_day_num
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.timecard_day_id = tcd.timecard_day_id
                                                              AND tcg.is_deleted = 0
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = ISNULL(tcg.occupation_id, tch.occupation_id)
                                                          AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id)
                                                                     AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                        AND loc.is_deleted = 0
             INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                         AND cont.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                          AND un.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tch.batch_id = @P_Batch_Id
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT          tch.timecard_header_id,
                             COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                             occ.occupation_id,
                             sched_occ.schedule_occupation_id,
                             sched_occ.occ_code,
                             tcg.work_start_date AS Work_Start_Date,
                             tcg.pay_type,
                             tcg.pay_type_id,
                             tch.eor_employee_id,
                             cont.contract_id,
                             un.union_local_id,
                             proj_loc.project_location_id,
                             tcg.work_end_date AS Work_End_Date,
                             tcg.work_state,
                             tcg.g_gross AS pay_amount,
                             tcg.is_pensionable AS is_fringeable,
                             pb.project_id,
                             tch.timecard_header_adjusted_from_id,
                             tcg.timecard_gross_id,
                             NULL AS timecard_expense_id,
                             NULL AS Timecard_Other_Pay_Id,
                             tcg.work_status,
                             tcg.work_zone,
                             tcg.is_on_prod,
                             tcg.work_day_num
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = ISNULL(tcg.occupation_id, tch.occupation_id)
                                                          AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                                                                     AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                        AND loc.is_deleted = 0
             INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                         AND cont.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                          AND un.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tcg.timecard_day_id IS NULL
                             AND tch.batch_id = @P_Batch_Id
             --Expenses
             UNION ALL
             SELECT          tch.timecard_header_id,
                             COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                             occ.occupation_id,
                             sched_occ.schedule_occupation_id,
                             sched_occ.occ_code,
                             tce.expense_date AS Work_Start_Date,
                             exp_def.am_pay_code AS Pay_type,
                             tce.pay_type_id,
                             tch.eor_employee_id,
                             cont.contract_id,
                             un.union_local_id,
                             proj_loc.project_location_id,
                             tce.expense_date AS Work_End_Date,
                             loc.loc_state AS work_state,
                             tce.expense_amount AS pay_amount,
                             tce.is_fringeable AS is_fringeable,
                             pb.project_id,
                             tch.timecard_header_adjusted_from_id,
                             NULL AS Timecard_Gross_Id,
                             tce.timecard_expense_id,
                             NULL AS Timecard_Other_Pay_Id,
                             NULL AS work_status,
                             NULL AS work_zone,
                             NULL AS is_on_prod,
                             NULL AS work_day_num
             FROM            Capspay.Tc_Timecard_Header tch
             INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                       AND tce.is_deleted = 0
             INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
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
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                     AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND ISNULL(tch.timecard_type_id, 0) != 5
                             AND tch.batch_id = @P_Batch_Id
              --Other Pay
              UNION ALL
              SELECT          tch.timecard_header_id,
                              tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                              occ.occupation_id,
                              sched_occ.schedule_occupation_id,
                              sched_occ.occ_code,
                              tco.other_pay_date AS Work_Start_Date,
                              other_pay_def.am_pay_code AS Pay_type,
                              tco.pay_type_id,
                              tch.eor_employee_id,
                              cont.contract_id,
                              un.union_local_id,
                              proj_loc.project_location_id,
                              tco.other_pay_date AS Work_End_Date,
                              loc.loc_state AS work_state,
                              tco.other_pay_total_gross AS pay_amount,
                              tco.is_fringeable,
                              pb.project_id,
                              tch.timecard_header_adjusted_from_id,
                              NULL AS Timecard_Gross_Id,
                              NULL AS Timecard_Expense_Id,
                              tco.timecard_other_pay_id,
                              NULL AS work_status,
                              NULL AS work_zone,
                              NULL AS is_on_prod,
                              NULL AS work_day_num
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                          AND tco.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                          AND sched_occ.is_deleted = 0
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
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                      AND tch_tk.is_deleted = 0
              WHERE           tch.is_deleted = 0
                              AND ISNULL(tch.timecard_type_id, 0) != 5
                              AND tch.batch_id = @P_Batch_Id) AS a;

      WITH Fringe_rate_amt(timecard_header_id, fringe_rate, fringe_amount)
           AS (SELECT tcg.timecard_header_id,
                      tcf.fringe_rate,
                      SUM(tcf.fringe_amount) AS Fringe_Amount
               FROM   #tmp_gross_lines tcg
               JOIN   Capspay.Tc_Fringe tcf ON tcg.timecard_header_id = tcf.timecard_header_id
                                               AND tcf.is_deleted = 0
               GROUP  BY
                tcg.timecard_header_id,
                tcf.fringe_rate)
      SELECT          DISTINCT
                      tcg.timecard_header_id,
                      emp.eor_employee_id,
                      fra.union_contract_id,
                      fra.contract_id,
                      tf.timecard_header_id AS tf_timecard_header_id
      INTO            #tmp_missing_fringes
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Cl_Project proj ON tcg.project_id = proj.project_id
                                                 AND proj.is_deleted = 0
      LEFT OUTER JOIN Fringe_Rate_Amt tf ON tcg.timecard_header_id = tf.timecard_header_id
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                     AND emp.is_deleted = 0
      INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                            AND occ.is_deleted = 0
      LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcg.work_status = ws.work_status_desc
                                                   AND proj.contract_type_id = ws.contract_type_id
                                                   AND (tcg.union_local_id = ws.union_local_id
                                                         OR ws.union_local_id = 0)
                                                   AND ws.is_deleted = 0
      INNER JOIN      Capspay.Hg_Contract hc ON tcg.contract_id = hc.contract_id
                                                AND hc.is_deleted = 0
      INNER JOIN      Capspay.Ax_Union_Local ul ON tcg.union_local_id = ul.union_local_id
                                                   AND ul.is_non_union = 0
                                                   AND ul.is_deleted = 0
      INNER JOIN      Capspay.Hg_Union_Contract uc ON tcg.contract_id = uc.contract_id
                                                      AND ul.union_local_id = uc.union_local_id
                                                      AND uc.is_deleted = 0
      INNER JOIN      Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                               AND (fra.union_contract_id = uc.union_contract_id
                                                                     OR fra.union_contract_id IS NULL)
                                                               AND (fra.schedule_id = occ.schedule_id
                                                                     OR fra.schedule_id IS NULL)
                                                               AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                     OR fra.schedule_occupation_id IS NULL)
                                                               AND (fra.project_category_id = proj.project_category_id
                                                                     OR fra.project_category_id IS NULL)
                                                               AND (fra.project_special_rule_id = proj.project_special_rule_id
                                                                     OR fra.project_special_rule_id IS NULL)
                                                               AND (fra.budget_type_id = proj.budget_type_id
                                                                     OR fra.budget_type_id IS NULL)
                                                               AND fra.work_zone IN(tcg.work_zone, '')
                                                               AND fra.is_prod IN(tcg.is_on_prod, '')
                                                               AND COALESCE(fra.day_type, '') IN(COALESCE(ws.work_status, tcg.work_status), '')
                                                               AND COALESCE(fra.work_status_desc, '') IN(COALESCE(ws.work_status_desc, '*' + tcg.work_status), '')
                                                               AND fra.day_number IN(tcg.work_day_num, '')
                                                               AND fra.day_of_week IN(DATEPART(DAY, tcg.work_start_date), '')
                                                               AND fra.is_deleted = 0
      INNER JOIN      Capspay.Fr_Fringe_Rule frr ON fra.fr_fringe_rule_id = frr.fr_fringe_rule_id
                                                    AND frr.is_deleted = 0
      INNER JOIN      Capspay.Fr_Fringe_Line frl ON frr.fr_fringe_rule_id = frl.fr_fringe_rule_id
                                                    AND frl.is_deleted = 0
      INNER JOIN      CapsPay.Fr_Fringe_Line_Detail frd ON frd.fr_fringe_line_id = frl.fr_fringe_line_id
                                                           AND frd.amount > 0
                                                           AND frd.is_deleted = 0
                                                           AND frd.fr_fringe_line_detail_id = (SELECT TOP(1) uc.fr_fringe_line_detail_id
                                                                                               FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                                                               WHERE  uc.fr_fringe_line_id = frl.fr_fringe_line_id
                                                                                                      AND uc.is_deleted = 0
                                                                                                      AND uc.effective_date <= tcg.work_start_date
                                                                                                      AND tcg.work_end_date <= COALESCE(uc.expiry_date, '2099-12-31')
                                                                                               ORDER  BY
                                                                                                uc.effective_date DESC)
      LEFT JOIN       CapsPay.Tc_Fringe frnge ON frnge.fr_fringe_line_id = frl.fr_fringe_line_id
                                                 AND frnge.timecard_header_id = tcg.timecard_header_id
                                                 AND frnge.is_deleted = 0
      WHERE           tcg.is_fringeable = 1
                      AND tcg.timecard_header_adjusted_from_id IS NULL
                      AND fra.fr_fringe_rule_assignment_id IS NOT NULL
                      AND frr.fringe_code != 'NON - NO BENEFITS'
                      AND frr.fringe_code != 'NONE'
                      AND frnge.tc_fringe_id IS NULL

      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch - Timecard(s) ', a.timecards, ' has missing/zero Fringes') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT CONCAT(', ', frngs.timecard_header_id)
                            FROM   #tmp_missing_fringes frngs
                            WHERE  NOT EXISTS(SELECT 1
                                              FROM   CapsPay.Tc_Fringe tcf
                                              JOIN   #tmp_missing_fringes mcf ON mcf.timecard_header_id = tcf.timecard_header_id
                                              JOIN   CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcf.schedule_occupation_id
                                                                                                 AND sched_occ.is_deleted = 0
                                              JOIN   CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                                  AND sched.is_deleted = 0
                                              JOIN   CapsPay.Hg_Union_Contract uncont ON uncont.union_contract_id = sched.union_contract_id
                                                                                         AND uncont.is_deleted = 0
                                              JOIN   CapsPay.Hg_Contract cont ON cont.contract_id = uncont.contract_id
                                                                                 AND cont.contract_id = mcf.contract_id
                                                                                 AND cont.is_deleted = 0
                                              WHERE  mcf.union_contract_id IS NULL)
                                   AND frngs.tf_timecard_header_id IS NOT NULL
                            ORDER  BY
                             CONCAT(', ', frngs.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS timecards) AS a
      WHERE  a.timecards IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      -- #3435
      SELECT SUM(tcg.g_hours) AS sickhours,
             MAX(cc.client_id) AS clientId,
             tch.eor_employee_id,
             tcg.timecard_header_id,
             tcg.work_state
      INTO   #tmp_sick_data
      FROM   CapsPay.Tc_Timecard_Gross tcg
      JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                               AND tch.is_deleted = 0
      JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                    AND pb.is_deleted = 0
      JOIN   CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                      AND cp.is_deleted = 0
      JOIN   CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
                                     AND cc.is_deleted = 0
      JOIN   CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                       AND pt.is_deleted = 0
      WHERE  tch.batch_id = @P_Batch_Id
             AND pt.pay_type IN ('SICK', '91', '432', '328')
             AND tcg.is_deleted = 0
             AND cc.is_negative_sick_time_warning = 1
      GROUP  BY
        tcg.timecard_header_id,
        tch.eor_employee_id,
        tcg.work_state;

      INSERT INTO @V_Error_Msg
      SELECT CONCAT('isNegativeSickTime - Employee(s) - ', sick.ssn, ' has Negative Sick Time balance.') AS error_message,
             1
      FROM   (SELECT STUFF((SELECT    CONCAT(',', mstr.ssn)
                            FROM      #tmp_sick_data tmp
                            LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sickData ON sickData.eor_employee_id = tmp.eor_employee_id
                                                                                           AND sickData.work_state = tmp.work_state
                                                                                           AND clientid = sickData.client_id
                            JOIN      CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = tmp.eor_employee_id
                                                                     AND emp.is_deleted = 0
                            JOIN      CapsPay.Eo_Eor_Employee_Master mstr ON mstr.eor_employee_master_id = emp.eor_employee_master_id
                                                                             AND mstr.is_deleted = 0
                            WHERE     (ISNULL(sickData.total_sick_time_availble, 0)
                                       + ISNULL(sickData.prev_year_sick_time_available, 0)) - (ISNULL(sickData.total_sick_time_taken, 0)
                                                                                               + tmp.sickhours) < 0
                            ORDER     BY
                             CONCAT(',', mstr.ssn)
                            FOR XML PATH('')), 1, 1, '') AS ssn) AS sick
      WHERE  sick.ssn IS NOT NULL;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             error_msg,
             0
      FROM   (SELECT 'Cannot approve batch - there are cards with errors' AS Error_msg
              FROM   Capspay.Tc_Timecard_Header
              WHERE  batch_id = @P_Batch_Id
                     AND is_deleted = 0
                     AND is_calc_error = 1) AS a;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'Cannot approve batch - there are cards with zero gross',
                 0
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND COALESCE(tch.total_gross, 0) = 0;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             'Cannot approve batch - there are cards with null Eor Employee. Please Match and try again',
             0
      FROM   Capspay.Tc_Timecard_Header
      WHERE  batch_id = @P_Batch_Id
             AND (eor_employee_id IS NULL
                   OR eor_employee_id = 0)
             AND is_deleted = 0;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      -- Ticket #1481
      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             error_msg,
             0
      FROM   (SELECT 'Cannot approve - Batch has invalid timecards/gross amount' AS Error_msg
              FROM   (SELECT     COUNT(tch.timecard_header_id) AS tcCount --, SUM(tch.Total_Gross) tgross
                      FROM       Capspay.Tc_Timecard_Header tch
                      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                      WHERE      tch.batch_id = @P_Batch_Id
                                 AND tch.is_deleted = 0
                                 AND pb.batch_type = 'Reissue-Checks') a
              WHERE  -- tgross <> 0 OR 
               (tccount IS NOT NULL
                AND a.tccount % 2 > 0)) AS b;

      --SELECT @V_Cpjn_Id = MAX(client_prod_job_num_id)
      --FROM   #tmp_gross_lines
      --WHERE  isnull(client_prod_job_num_id, 0) != 0
      --INSERT INTO @V_Error_Msg
      --SELECT DISTINCT
      --       'Cannot approve batch - timecard header # '
      --       + CONVERT(VARCHAR, timecard_header_id)
      --       + ' has no CPJN #.'
      --FROM   #tmp_gross_lines
      --WHERE  isnull(client_prod_job_num_id, 0) = 0
      --       AND @V_Cpjn_Id IS NOT NULL
      --IF EXISTS(SELECT 1
      --          FROM   @V_Error_Msg)
      --  BEGIN
      --      SELECT error_message
      --      FROM   @V_Error_Msg
      --      RETURN;
      --  END;
      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'SSN # ' + emp_m.ssn
                 + ' - employee''s NRA status has been expired.' AS Compute_Msg,
                 0
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                      AND emp_type.is_deleted = 0
      INNER JOIN #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND emp_type.employee_type LIKE 'NRA%'
                 AND ((emp.nra_expiry_date IS NULL)
                       OR (emp.nra_expiry_date < tcg.work_start_date));

      -- Check for bad status
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      'SSN # ' + emp_m.ssn
                      + ' - employee is deleted or does not have a valid status' AS Compute_Msg,
                      0
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
      WHERE           tch.is_deleted = 0
                      AND tch.batch_id = @P_Batch_Id
                      AND ((emp.is_deleted = 1)
                            OR (emp.status NOT IN ('A', 'T'))
                            OR (COALESCE(corp.is_deleted, 0) = 1)
                            OR (COALESCE(corp.is_active, 1) != 1));

      -- Check for timecards with bad work periods(or no work periods)
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             ' Timecard # '
             + CONVERT(VARCHAR, tch.timecard_header_id)
             + ' needs to be computed (do a batch compute)' AS Compute_Msg,
             0
      FROM   Capspay.Tc_Timecard_Header tch
      WHERE  tch.is_deleted = 0
             AND tch.batch_id = @P_Batch_Id
             AND tch.timecard_header_adjusted_from_id IS NULL
             AND LEN(COALESCE(tch.work_period_w, '')) < 6
             AND ISNULL(tch.timecard_type_id, 0) != 5;

      -- Check for deleted occupations
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      CONCAT(CASE
                               WHEN COALESCE(eo.is_deleted, 0) != 0 THEN
                                 'Timecard Header # '
                                 + CONVERT(VARCHAR, tcg.timecard_header_id)
                                 + ' - the employee-occ: '
                               ELSE
                                 CONCAT('Timecard Header # ', CONVERT(VARCHAR, tcg.timecard_header_id), ' - the schedule-occ ', COALESCE(sched.schedule_code, ''), ' ')
                             END, tcg.occ_code
                                  + ' has been deleted or is not active') AS Compute_Msg,
                      0
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON tcg.schedule_occupation_id = so.schedule_occupation_id
      LEFT OUTER JOIN Capspay.Hg_Schedule sched ON so.schedule_id = sched.schedule_id
      LEFT OUTER JOIN Capspay.Em_Occupation eo ON tcg.occupation_id = eo.occupation_id
      WHERE           ((COALESCE(so.is_deleted, 0) != 0)
                        OR (COALESCE(so.is_active, 0) != 1)
                        OR (COALESCE(eo.is_deleted, 0) != 0));

      -- Check for bad Corporation Info
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      'SSN # ' + emp_m.ssn
                      + ' does not have valid Corporation info' AS Compute_Msg,
                      0
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                     AND emp.employee_type_id = 2
                                                     AND emp.status IN ('A', 'T')
                                                     AND emp.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      WHERE           corp.corp_name IS NULL;

      -- Check for unmapped pay-types 
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      CONCAT('Timecard header # ', CONVERT(VARCHAR, tcg.timecard_header_id), ' has a row of pay with an unmapped pay-type on ', tcg.work_start_date) AS Compute_Msg,
                      0
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Tc_Timecard_Gross tcg1 ON tcg1.timecard_header_id = tcg.timecard_header_id
                                                        AND tcg1.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      WHERE           tcg1.g_gross > 0
                      AND (COALESCE(tcg.pay_type, '') = ''
                            OR COALESCE(pt.pay_type_id, 0) = 0
                            OR COALESCE(pt.pay_type, '') = '---');

      -- Check for Employees with more than 1 Deduction with the Net Zero option
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'Timecard header # '
                 + CONVERT(VARCHAR, tch.timecard_header_id)
                 + ' has more than 1 Deduction with the Net Zero option, please remove all but 1' AS Compute_Msg,
                 0
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                         AND tc_ded.is_zero_net = 1
                                                         AND tc_ded.is_deleted = 0
      WHERE      tch.is_deleted = 0
                 AND tch.timecard_header_adjusted_from_id IS NULL
                 AND tch.batch_id = @P_Batch_Id
      GROUP      BY
        tc_ded.eor_employee_deduction_id,
        tch.eor_employee_id,
        tch.timecard_header_id
      HAVING
        COUNT(DISTINCT tc_ded.timecard_deduction_id) > 1;

      -- Check Occupations and Corporations
      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has invalid contracts.') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT DISTINCT
                                   CONCAT(',', tcg.timecard_header_id)
                            FROM   Capspay.Tc_Timecard_Gross tcg
                            JOIN   Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                                     AND tch.is_deleted = 0
                                                                     AND tch.timecard_type_id = 5
                            WHERE  tch.batch_id = @P_Batch_Id
                                   AND tcg.is_deleted = 0
                                   AND tcg.contract_id NOT IN (SELECT cp.contract_id
                                                               FROM   Capspay.Cl_Project_Contract cp WITH ( NOLOCK )
                                                               JOIN   Capspay.Cl_Project proj WITH ( NOLOCK ) ON proj.project_id = cp.project_id
                                                                                                                 AND proj.is_deleted = 0
                                                               JOIN   Capspay.Pa_Batch pb WITH ( NOLOCK ) ON pb.project_id = proj.project_id
                                                                                                             AND pb.is_deleted = 0
                                                               WHERE  pb.batch_id = @P_Batch_Id
                                                                      AND cp.is_deleted = 0
                                                               UNION ALL
                                                               SELECT clCon.contract_id
                                                               FROM   Capspay.Cl_Client_Contract clCon WITH ( NOLOCK )
                                                               JOIN   Capspay.Cl_Client cc WITH ( NOLOCK ) ON cc.client_id = clCon.client_id
                                                                                                              AND cc.is_deleted = 0
                                                               JOIN   Capspay.Cl_Project cp WITH ( NOLOCK ) ON cp.client_id = cc.client_id
                                                                                                               AND cp.is_deleted = 0
                                                               JOIN   Capspay.Pa_Batch pb WITH ( NOLOCK ) ON pb.project_id = cp.project_id
                                                                                                             AND pb.is_deleted = 0
                                                               WHERE  pb.batch_id = @P_Batch_Id
                                                                      AND clCon.is_deleted = 0)
                            ORDER  BY
                             CONCAT(',', tcg.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 CONCAT('SSN # ', emp_m.ssn, ' being paid as a Corp with an incompatible occupation ', occ.occ_code) AS Compute_Msg,
                 0
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                       AND occ.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                   AND etype.employee_type = 'CORP'
                                                   AND occ.is_allowed_for_corp = 0
                                                   AND etype.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has inactive contracts') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT     DISTINCT
                                       CONCAT(',', tcg.timecard_header_id)
                            FROM       Capspay.Tc_Timecard_Header tch
                            INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                            INNER JOIN Capspay.Hg_Contract con ON con.contract_id = tcg.contract_id
                                                                  AND con.is_deleted = 0
                            WHERE      tch.batch_id = @P_Batch_Id
                                       AND con.is_active = 0
                                       AND tch.is_deleted = 0
                            ORDER      BY
                             CONCAT(',', tcg.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      -- Foreigner with no SUI state specified
      SELECT     DISTINCT
                 empm.ssn
      INTO       #tmp_employee_id
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_id = tch.eor_employee_id
                                                             AND emp_addr.is_deleted = 0
                                                             AND emp_addr.is_latest = 1
                                                             AND ISNULL(emp_addr.country, '') != 'US'
      INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed emp_fed ON emp_fed.eor_employee_id = tch.eor_employee_id
                                                           AND emp_fed.is_deleted = 0
                                                           AND emp_fed.is_latest = 1
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = emp_addr.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master empm ON empm.eor_employee_master_id = emp.eor_employee_master_id
                                                        AND empm.is_deleted = 0
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND ISNULL(emp_fed.sui_state, '') = ''
                 AND emp.eor_id = 3;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             CONCAT('Cannot approve batch - SSN# ', (SELECT STUFF((SELECT DISTINCT
                                                                          CONCAT(', ', ssn)
                                                                   FROM   #tmp_employee_id
                                                                   ORDER  BY
                                                                    CONCAT(', ', ssn)
                                                                   FOR XML PATH('')), 1, 1, '') AS ssn), ' has foreign address and SUI state is not specified.') AS error_message,
             0
      FROM   #tmp_employee_id emp;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      -- Check for Pay Below Scale Rates 
      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has HOURLY NEGOTIATED RATE LESS THAN SCALE RATE') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT     DISTINCT
                                       CONCAT(',', tch.timecard_header_id)
                            FROM       Capspay.Tc_Timecard_Header tch
                            INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                            INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                        AND tcg.is_deleted = 0
                            INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                    AND occ.is_deleted = 0
                            INNER JOIN Capspay.Em_Project_Employee pe ON pe.project_employee_id = ISNULL(occ.project_employee_id, tcg.project_employee_id)
                                                                         AND pe.is_deleted = 0
                            INNER JOIN Capspay.Hg_Scale_Rate sc ON sc.schedule_occupation_id = ISNULL(occ.schedule_occupation_id, tcg.schedule_occupation_id)
                                                                   AND sc.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pe.project_id
                                                                  AND proj.is_deleted = 0
                            WHERE      tch.batch_id = @P_Batch_Id
                                       AND tch.timecard_type_id != 5
                                       AND sc.effective_date = (SELECT MAX(scalert.effective_date)
                                                                FROM   Capspay.Hg_Scale_Rate scalert
                                                                JOIN   Capspay.Em_Occupation occ1 ON occ1.schedule_occupation_id = scalert.schedule_occupation_id
                                                                                                     AND occ.occupation_id = occ1.occupation_id
                                                                                                     AND tcd.g_date >= scalert.effective_date)
                                       AND ((ISNULL(tcd.g_work_zone, '') != 'Distant'
                                             AND ISNULL(sc.hourly_scale_rate, 0) > (CASE
                                                                                      WHEN tch.timecard_type_id = 1 THEN
                                                                                        COALESCE(IIF(tcd.hourly_pay_rate = 0, NULL, tcd.hourly_pay_rate),
                                                                                        IIF(tcg.hourly_pay_rate = 0, tcg.g_calc_pay_rate, tcg.hourly_pay_rate),
                                                                                        IIF(
                                                                                        tch.hourly_pay_rate = 0, NULL, tch.hourly_pay_rate),
                                                                                        0
                                                                                        )
                                                                                      ELSE
                                                                                        COALESCE(IIF(tcd.hourly_pay_rate = 0, NULL, tcd.hourly_pay_rate),
                                                                                        IIF(tcg.hourly_pay_rate = 0, NULL, tcg.hourly_pay_rate),
                                                                                        IIF(tch.hourly_pay_rate = 0, NULL, tch.hourly_pay_rate), 0)
                                                                                    END))
                                             OR (ISNULL(tcd.g_work_zone, '') = 'Distant'
                                                 AND ISNULL(sc.distant_hourly_scale_rate, 0) > COALESCE(IIF(tcd.hourly_pay_rate = 0, NULL, tcd.hourly_pay_rate),
                                                                                               IIF(tcg.hourly_pay_rate = 0, tcg.hourly_scale_rate, tcg.hourly_pay_rate),
                                                                                               IIF(tch.hourly_pay_rate = 0, NULL, tch.hourly_pay_rate), 0)))
                                       AND (ISNULL(proj.is_allow_pay_below_scale, 0) = 0
                                             OR ISNULL(pe.is_allow_pay_below_scale, 0) = 0)
                                       AND ISNULL(tch.total_gross, 0) >= 0
                                       AND tcg.pay_type_code IN ('REG', 'OREG')
                            ORDER      BY
                             CONCAT(',', tch.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      -- Check for Pay Below Scale OT Rates 
      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has NEGOTIATED SCALE OT RATE LESS THAN SCALE OT RATE') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT     DISTINCT
                                       CONCAT(',', tch.timecard_header_id)
                            FROM       Capspay.Tc_Timecard_Header tch
                            INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                            INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                        AND tcg.is_deleted = 0
                            INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                    AND occ.is_deleted = 0
                            INNER JOIN Capspay.Em_Project_Employee pe ON pe.project_employee_id = ISNULL(occ.project_employee_id, tcg.project_employee_id)
                                                                         AND pe.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pe.project_id
                                                                  AND proj.is_deleted = 0
                            INNER JOIN Capspay.Hg_Scale_Rate sc ON sc.schedule_occupation_id = ISNULL(occ.schedule_occupation_id, tcg.schedule_occupation_id)
                                                                   AND sc.is_deleted = 0
                            INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = pe.schedule_id
                                                                    AND sched.is_deleted = 0
                            WHERE      tch.batch_id = @P_Batch_Id
                                       AND tch.timecard_type_id != 5
                                       AND sc.effective_date = (SELECT MAX(scalert.effective_date)
                                                                FROM   Capspay.Hg_Scale_Rate scalert
                                                                JOIN   Capspay.Em_Occupation occ1 ON occ1.schedule_occupation_id = scalert.schedule_occupation_id
                                                                                                     AND occ.occupation_id = occ1.occupation_id
                                                                                                     AND tcd.g_date >= scalert.effective_date)
                                       AND ((ISNULL(tcd.g_work_zone, '') != 'Distant'
                                             AND ISNULL(sc.hourly_scale_ot_rate, 0) > COALESCE(IIF(tcd.hourly_ot_rate = 0, NULL, tcd.hourly_ot_rate),
                                                                                      IIF(tcg.hourly_ot_rate = 0, NULL, tcg.hourly_ot_rate),
                                                                                      IIF(tch.hourly_ot_rate = 0, NULL, tch.hourly_ot_rate), 0))
                                             OR (ISNULL(tcd.g_work_zone, '') = 'Distant'
                                                 AND ISNULL(sc.distant_hourly_scale_ot_rate, 0) > COALESCE(tcd.hourly_ot_rate, tcg.hourly_ot_rate, tch.hourly_ot_rate, 0)))
                                       AND (ISNULL(proj.is_allow_pay_below_scale, 0) = 0
                                             OR ISNULL(pe.is_allow_pay_below_scale, 0) = 0)
                                       AND ISNULL(tch.total_gross, 0) >= 0
                                       AND tcg.pay_type_code IN ('REG', 'OREG')
                            ORDER      BY
                             CONCAT(',', tch.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has Auto scale rate less than Expense Rate') AS error_message,
             0
      FROM   (SELECT STUFF((SELECT    DISTINCT
                                      CONCAT(',', tch.timecard_header_id)
                            FROM      CapsPay.Tc_Timecard_Header tch
                            JOIN      CapsPay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                                AND tce.is_deleted = 0
                            JOIN      CapsPay.As_Expense_Definition def ON def.expense_definition_id = tce.expense_definition_id
                                                                           AND def.is_deleted = 0
                            LEFT JOIN CapsPay.As_Expense_Scale_Rate sclr ON sclr.contract_id = tch.contract_id
                                                                            AND sclr.expense_definition_id = tce.expense_definition_id
                                                                            AND sclr.is_deleted = 0
                            WHERE     tch.is_deleted = 0
                                      AND tch.batch_id = @P_Batch_Id
                                      AND tch.timecard_type_id = 1
                                      AND ISNULL(sclr.scale_rate, def.scale_rate) > tce.expense_amount
                                      AND tch.is_auto = 1
                                      AND def.expense_code = 'CAR'
                            ORDER     BY
                             CONCAT(',', tch.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT 'Cannot approve batch. Batch cannot be empty for Submitted Date and Time OR Arrival Date and Time fields' AS error_message,
             0
      FROM   CapsPay.Pa_Batch pa
      WHERE  pa.is_deleted = 0
             AND pa.batch_id = @P_Batch_Id
             AND (pa.submitted_date_time IS NULL
                  AND pa.arrival_date_time IS NULL);

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT 'Cannot approve batch. Batch cannot be empty for Payroll Source field' AS error_message,
             0
      FROM   CapsPay.Pa_Batch pa
      WHERE  pa.is_deleted = 0
             AND pa.batch_id = @P_Batch_Id
             AND (pa.payroll_soruce_id IS NULL);

      IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 0)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;

            RETURN;
        END;

	  IF EXISTS (SELECT 1
                 FROM   @V_Error_Msg
                 WHERE  iswarning = 1)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg;
        END;

      EXEC CapsPay.usp_update_sick_time_hours
        @P_Batch_Id;
  END;

GO 
