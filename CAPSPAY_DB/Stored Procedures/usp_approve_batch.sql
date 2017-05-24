SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_approve_batch] (@P_Batch_Id BIGINT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @V_Cpjn_Id INT
      DECLARE @V_Eor_Id INT
      DECLARE @V_Error_Msg TABLE
        (
           id            INT IDENTITY,
           error_message VARCHAR(MAX)
        )
      DECLARE @V_tcga_count INTEGER
      DECLARE @V_tc_count INTEGER

      -- Automatic match of timecards if possible
      IF OBJECT_ID('tempdb..#zz_tch_employees') IS NOT NULL
        DROP TABLE #zz_tch_employees;

      IF OBJECT_ID('tempdb..#zz_tch') IS NOT NULL
        DROP TABLE #zz_tch;

      IF OBJECT_ID('tempdb..#zz_eor_employees') IS NOT NULL
        DROP TABLE #zz_eor_employees;

      IF OBJECT_ID('tempdb..#tmp_employee_id') IS NOT NULL
        DROP TABLE #tmp_employee_id

      IF OBJECT_ID('tempdb..#tmp_tcg') IS NOT NULL
        DROP TABLE #tmp_tcg

      IF OBJECT_ID('tempdb..#tmp_tcga') IS NOT NULL
        DROP TABLE #tmp_tcga

      IF OBJECT_ID('tempdb..#tmp_tc') IS NOT NULL
        DROP TABLE #tmp_tc

      -- Ticket# 1373  Updating tcg with batch's CPJN# if tcg has no CPJN#
      UPDATE tcg
      SET    Client_Prod_Job_Num_Id = pb.client_prod_job_num_id
      FROM   CapsPay.Tc_Timecard_Gross tcg
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tch.is_deleted = 0
             INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
      WHERE  tch.batch_id = @P_Batch_Id
             AND tcg.client_prod_job_num_id IS NULL
             AND pb.client_prod_job_num_id IS NOT NULL;

      SELECT     @V_Eor_Id = cl.eor_id
      FROM       CapsPay.Cl_Client cl WITH (NOLOCK)
      INNER JOIN CapsPay.Cl_Project cp WITH (NOLOCK) ON cp.client_id = cl.client_id
      INNER JOIN CapsPay.Pa_Batch pb WITH (NOLOCK) ON pb.project_id = cp.project_id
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
      FROM       CapsPay.Tc_Timecard_Header tch
      INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
      INNER JOIN CapsPay.Em_Employee em ON em.employee_id = epe.employee_id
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
      FROM       CapsPay.Eo_Eor_Employee eo
      INNER JOIN CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = eo.eor_employee_master_id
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

      UPDATE CapsPay.Tc_Timecard_Header
      SET    eor_employee_id = t2.eor_employee_id
      FROM   CapsPay.Tc_Timecard_Header tch
             INNER JOIN #zz_tch t1 ON t1.timecard_header_id = tch.timecard_header_id
             INNER JOIN #zz_eor_employees t2 ON t2.first_name = t1.first_name
                                                AND t1.last_name = t2.last_name
                                                AND t1.ssn = t2.ssn
      WHERE  tch.is_deleted = 0;

      UPDATE CapsPay.Em_Employee
      SET    eor_employee_id = t2.eor_employee_id
      FROM   CapsPay.Em_Employee em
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
             SELECT     tch.timecard_header_id,
                        COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                        occ.occupation_id,
                        sched_occ.schedule_occupation_id,
                        sched_occ.occ_code,
                        ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                        tcg.pay_type,
                        tcg.pay_type_id,
                        tch.eor_employee_id
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                       AND tcd.is_deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.timecard_day_id = tcd.timecard_day_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                     AND occ.is_deleted = 0
             INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                    AND sched_occ.is_deleted = 0
             WHERE      tch.is_deleted = 0
                        AND tch.batch_id = @P_Batch_Id
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT     tch.timecard_header_id,
                        COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                        occ.occupation_id,
                        sched_occ.schedule_occupation_id,
                        sched_occ.occ_code,
                        tcg.work_start_date AS Work_Start_Date,
                        tcg.pay_type,
                        tcg.pay_type_id,
                        tch.eor_employee_id
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                     AND occ.is_deleted = 0
             INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                    AND sched_occ.is_deleted = 0
             WHERE      tch.is_deleted = 0
                        AND tcg.timecard_day_id IS NULL
                        AND tch.batch_id = @P_Batch_Id
             --Expenses
             UNION ALL
             SELECT     tch.timecard_header_id,
                        COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                        occ.occupation_id,
                        sched_occ.schedule_occupation_id,
                        sched_occ.occ_code,
                        tce.expense_date AS Work_Start_Date,
                        exp_def.am_pay_code AS Pay_type,
                        tce.pay_type_id,
                        tch.eor_employee_id
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                  AND tce.is_deleted = 0
             INNER JOIN Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                 AND exp_def.is_deleted = 0
             INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
             INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                    AND sched_occ.is_deleted = 0
             WHERE      tch.is_deleted = 0
                        AND ISNULL(tch.timecard_type_id, 0) != 5
                        AND tch.batch_id = @P_Batch_Id
              --Other Pay
              UNION ALL
              SELECT     tch.timecard_header_id,
                         tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                         occ.occupation_id,
                         sched_occ.schedule_occupation_id,
                         sched_occ.occ_code,
                         tco.other_pay_date AS Work_Start_Date,
                         other_pay_def.am_pay_code AS Pay_type,
                         tco.pay_type_id,
                         tch.eor_employee_id
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                     AND tco.is_deleted = 0
              INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                          AND other_pay_def.is_deleted = 0
              INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              WHERE      tch.is_deleted = 0
                         AND ISNULL(tch.timecard_type_id, 0) != 5
                         AND tch.batch_id = @P_Batch_Id) AS a

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             error_msg
      FROM   (SELECT 'Cannot approve batch - there are cards with errors' AS Error_msg
              FROM   Capspay.Tc_Timecard_Header
              WHERE  batch_id = @P_Batch_Id
                     AND is_deleted = 0
                     AND is_calc_error = 1) AS a

      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'Cannot approve batch - there are cards with zero gross'
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND COALESCE(tch.total_gross, 0) = 0;

      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             'Cannot approve batch - there are cards with null Eor Employee. Please Match and try again'
      FROM   Capspay.Tc_Timecard_Header
      WHERE  batch_id = @P_Batch_Id
             AND (eor_employee_id IS NULL
                   OR eor_employee_id = 0)
             AND is_deleted = 0;

      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      -- Ticket #1481
      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             error_msg
      FROM   (SELECT 'Cannot approve - Batch has invalid timecards/gross amount' AS Error_msg
              FROM   (SELECT     COUNT(tch.timecard_header_id) AS tcCount --, SUM(tch.Total_Gross) tgross
                      FROM       Capspay.Tc_Timecard_Header tch
                      INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
                      WHERE      tch.batch_id = @P_Batch_Id
                                 AND tch.is_deleted = 0
                                 AND pb.batch_type = 'Reissue-Checks') a
              WHERE  -- tgross <> 0 OR 
               (tccount IS NOT NULL
                AND a.tccount % 2 > 0)) AS b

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
                 + ' - employee''s NRA status has been expired.' AS Compute_Msg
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
                       OR (emp.nra_expiry_date < tcg.work_start_date))

      -- Check for bad status
      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      'SSN # ' + emp_m.ssn
                      + ' - employee is deleted or does not have a valid status' AS Compute_Msg
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
      WHERE           tch.is_deleted = 0
                      AND tch.batch_id = @P_Batch_Id
                      AND ((emp.is_deleted = 1)
                            OR (emp.status NOT IN('A', 'T'))
                            OR (COALESCE(corp.is_deleted, 0) = 1)
                            OR (COALESCE(corp.is_active, 1) != 1))

      -- Check for timecards with bad work periods(or no work periods)
      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             ' Timecard # '
             + CONVERT(VARCHAR, tch.timecard_header_id)
             + ' needs to be computed (do a batch compute)' AS Compute_Msg
      FROM   Capspay.Tc_Timecard_Header tch
      WHERE  tch.is_deleted = 0
             AND tch.batch_id = @P_Batch_Id
             AND tch.timecard_header_adjusted_from_id IS NULL
             AND LEN(COALESCE(tch.work_period_w, '')) < 6
             AND ISNULL(tch.timecard_type_id, 0) != 5

      -- Check for deleted occupations
      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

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
                                  + ' has been deleted or is not active') AS Compute_Msg
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON tcg.schedule_occupation_id = so.schedule_occupation_id
      LEFT OUTER JOIN Capspay.Hg_Schedule sched ON so.schedule_id = sched.schedule_id
      LEFT OUTER JOIN Capspay.Em_Occupation eo ON tcg.occupation_id = eo.occupation_id
      WHERE           ((COALESCE(so.is_deleted, 0) != 0)
                        OR (COALESCE(so.is_active, 0) != 1)
                        OR (COALESCE(eo.is_deleted, 0) != 0))

      -- Check for bad Corporation Info
      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      'SSN # ' + emp_m.ssn
                      + ' does not have valid Corporation info' AS Compute_Msg
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                     AND emp.employee_type_id = 2
                                                     AND emp.status IN('A', 'T')
                                                     AND emp.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      WHERE           corp.corp_name IS NULL

      -- Check for unmapped pay-types 
      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT          DISTINCT
                      CONCAT('Timecard header # ', CONVERT(VARCHAR, tcg.timecard_header_id), ' has a row of pay with an unmapped pay-type on ', tcg.work_start_date) AS Compute_Msg
      FROM            #tmp_gross_lines tcg
      INNER JOIN      CapsPay.Tc_Timecard_Gross tcg1 ON tcg1.timecard_header_id = tcg.timecard_header_id
                                                        AND tcg1.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      WHERE           tcg1.g_gross > 0
                      AND (COALESCE(tcg.pay_type, '') = ''
                            OR COALESCE(pt.pay_type_id, 0) = 0
                            OR COALESCE(pt.pay_type, '') = '---')

      -- Check for Employees with more than 1 Deduction with the Net Zero option
      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 'Timecard header # '
                 + CONVERT(VARCHAR, tch.timecard_header_id)
                 + ' has more than 1 Deduction with the Net Zero option, please remove all but 1' AS Compute_Msg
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
        COUNT(DISTINCT tc_ded.timecard_deduction_id) > 1

      -- Check Occupations and Corporations
      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT     DISTINCT
                 CONCAT('SSN # ', emp_m.ssn, ' being paid as a Corp with an incompatible occupation ', occ.occ_code) AS Compute_Msg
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
                                                         AND emp_m.is_deleted = 0

      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      INSERT INTO @V_Error_Msg
      SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has inactive contracts') AS error_message
      FROM   (SELECT STUFF((SELECT     DISTINCT
                                       CONCAT(',', tcg.timecard_header_id)
                            FROM       CapsPay.Tc_Timecard_Header tch
                            INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                            INNER JOIN CapsPay.Hg_Contract con ON con.contract_id = tcg.contract_id
                                                                  AND con.is_deleted = 0
                            WHERE      tch.batch_id = @P_Batch_Id
                                       AND con.is_active = 0
                                       AND tch.is_deleted = 0
                            ORDER      BY
                             CONCAT(',', tcg.timecard_header_id)
                            FOR XML PATH('')), 1, 1, '') AS tcs) AS a
      WHERE  a.tcs IS NOT NULL;

      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      -- Foreigner with no SUI state specified
      SELECT     DISTINCT
                 empm.ssn
      INTO       #tmp_employee_id
      FROM       CapsPay.Tc_Timecard_Header tch
      INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_id = tch.eor_employee_id
                                                             AND emp_addr.is_deleted = 0
                                                             AND emp_addr.is_latest = 1
                                                             AND ISNULL(emp_addr.country, '') != 'US'
      INNER JOIN CapsPay.Eo_Eor_Employee_W4_Fed emp_fed ON emp_fed.eor_employee_id = tch.eor_employee_id
                                                           AND emp_fed.is_deleted = 0
                                                           AND emp_fed.is_latest = 1
      INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = emp_addr.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.eor_employee_master_id = emp.eor_employee_master_id
                                                        AND empm.is_deleted = 0
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND ISNULL(emp_fed.sui_state, '') = ''
                 AND emp.eor_id = 3

      INSERT INTO @V_Error_Msg
      SELECT DISTINCT
             CONCAT('Cannot approve batch - SSN# ', (SELECT STUFF((SELECT DISTINCT
                                                                          CONCAT(', ', ssn)
                                                                   FROM   #tmp_employee_id
                                                                   ORDER  BY
                                                                    CONCAT(', ', ssn)
                                                                   FOR XML PATH ('')), 1, 1, '') AS ssn), ' has foreign address and SUI state is not specified.') AS error_message
      FROM   #tmp_employee_id emp;

      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;

      -- #3104 To compare TCG and TCGA gross amounts
      SELECT grossamount,
             expamount,
             timecard_gross_id,
             timecard_expense_id,
             timecard_header_id
      INTO   #tmp_tcg
      FROM   (SELECT     SUM(tcga.split_gross) AS grossAmount,
                         NULL AS expAmount,
                         tcg.timecard_gross_id,
                         NULL AS timecard_expense_id,
                         tcg.timecard_header_id
              FROM       CapsPay.Tc_Timecard_Gross_Alloc tcga
              INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_gross_id = tcga.timecard_gross_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0
              WHERE      tch.batch_id = @P_Batch_Id
                         AND tcga.is_deleted = 0
              GROUP      BY
                tcg.timecard_gross_id,
                tcg.timecard_header_id
              UNION ALL
              SELECT     NULL AS grossAmount,
                         SUM(exp_alloc.split_expense) AS expAmount,
                         NULL AS timecard_gross_id,
                         tce.timecard_expense_id,
                         tce.timecard_header_id
              FROM       CapsPay.Tc_Timecard_Expense_Alloc exp_alloc
              JOIN       CapsPay.Tc_Expense tce ON tce.timecard_expense_id = exp_alloc.timecard_expense_id
                                                   AND tce.is_deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
              WHERE      exp_alloc.is_deleted = 0
                         AND tch.batch_id = @P_Batch_Id
              GROUP      BY
                tce.timecard_expense_id,
                tce.timecard_header_id) a

      SET @V_tcga_count = @@ROWCOUNT

      IF ISNULL(@V_tcga_count, 0) > 0
        BEGIN
            SELECT splitamount,
                   b.expsplitamount,
                   b.timecard_gross_id,
                   b.timecard_expense_id,
                   b.timecard_header_id
            INTO   #tmp_tcga
            FROM   (SELECT     DISTINCT
                               SUM(DISTINCT tcg.g_gross) AS splitAmount,
                               tcga.timecard_gross_id,
                               NULL AS expSplitAmount,
                               NULL AS timecard_expense_id,
                               tcg.timecard_header_id
                    FROM       CapsPay.Tc_Timecard_Gross tcg
                    INNER JOIN CapsPay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                       AND tcga.is_deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                                 AND tch.is_deleted = 0
                    WHERE      tch.batch_id = @P_Batch_Id
                               AND tcg.is_deleted = 0
                    GROUP      BY
                      tcga.timecard_gross_id,
                      tcg.timecard_header_id
                    UNION ALL
                    SELECT     DISTINCT
                               NULL AS splitAmount,
                               NULL AS timecard_gross_id,
                               SUM(DISTINCT tce.expense_amount) AS expSplitAmount,
                               exp_alloc.timecard_expense_id,
                               tce.timecard_header_id
                    FROM       CapsPay.Tc_Expense tce
                    INNER JOIN CapsPay.Tc_Timecard_Expense_Alloc exp_alloc ON exp_alloc.timecard_expense_id = tce.timecard_expense_id
                                                                              AND exp_alloc.is_deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                                 AND tch.is_deleted = 0
                    WHERE      tch.batch_id = @P_Batch_Id
                               AND tce.is_deleted = 0
                    GROUP      BY
                      exp_alloc.timecard_expense_id,
                      tce.timecard_header_id) AS b

            SELECT DISTINCT
                   c.timecard_header_id
            INTO   #tmp_tc
            FROM   (SELECT     DISTINCT
                               tcg.timecard_header_id
                    FROM       #tmp_tcg tcg
                    INNER JOIN #tmp_tcga tcga ON tcga.timecard_header_id = tcg.timecard_header_id
                                                 AND tcga.timecard_expense_id = tcg.timecard_expense_id
                    WHERE      (tcg.expamount IS NOT NULL
                                AND tcg.expamount != tcga.expsplitamount)
                    UNION ALL
                    SELECT     DISTINCT
                               tcg.timecard_header_id
                    FROM       #tmp_tcg tcg
                    INNER JOIN #tmp_tcga tcga ON tcga.timecard_header_id = tcg.timecard_header_id
                                                 AND tcga.timecard_gross_id = tcg.timecard_gross_id
                    WHERE      (tcg.grossamount IS NOT NULL
                                AND tcg.grossamount != tcga.splitamount)) AS c

            SET @V_tc_count = @@ROWCOUNT

            IF @V_tc_count > 0
              INSERT INTO @V_Error_Msg
              SELECT CONCAT('Cannot approve batch. Timecard(s) - ', a.tcs, ' has mismatch with gross and allocation amounts.') AS error_message
              FROM   (SELECT STUFF((SELECT DISTINCT
                                           CONCAT(',', tc.timecard_header_id)
                                    FROM   #tmp_tc tc
                                    ORDER  BY
                                     CONCAT(',', tc.timecard_header_id)
                                    FOR XML PATH('')), 1, 1, '') AS tcs) AS a
        END

      IF EXISTS(SELECT 1
                FROM   @V_Error_Msg)
        BEGIN
            SELECT error_message
            FROM   @V_Error_Msg

            RETURN;
        END;
  END 
