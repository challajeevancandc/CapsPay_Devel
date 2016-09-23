CREATE PROCEDURE Capspay.usp_approve_batch (@P_Batch_Id  BIGINT,
                                            @P_User_Id   INT,
                                            @P_Error_Msg VARCHAR(4000) Output)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @V_Cpjn_Id INT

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
                        isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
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
                        AND isnull(tch.timecard_type_id, 0) != 5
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
                         AND isnull(tch.timecard_type_id, 0) != 5
                         AND tch.batch_id = @P_Batch_Id) AS a

      SELECT DISTINCT
             @P_Error_Msg = error_msg
      FROM   (SELECT 'Cannot approve batch - there are cards with errors' AS Error_msg
              FROM   Capspay.Tc_Timecard_Header
              WHERE  batch_id = @P_Batch_Id
                     AND is_deleted = 0
                     AND is_calc_error = 1
              UNION ALL
              SELECT 'Cannot approve batch - there are cards with errors' AS Error_msg
              FROM   Capspay.Tc_Timecard_Msgs
              WHERE  batch_id = @P_Batch_Id
                     AND is_deleted = 0
				 AND Severity='E') AS a

      IF @P_Error_Msg IS NOT NULL
        RETURN;

      SELECT     DISTINCT
                 @P_Error_Msg = 'Cannot approve batch - there are cards with zero gross'
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      WHERE      tch.batch_id = @P_Batch_Id
                 AND tch.is_deleted = 0
                 AND COALESCE(tch.timecard_type_id, '') != 5
                 AND COALESCE(tch.total_gross, 0) = 0;

      IF @P_Error_Msg IS NOT NULL
        RETURN;

      SELECT DISTINCT
             @P_Error_Msg = 'Cannot approve batch - there are cards with null Eor Employee. Please Match and try again'
      FROM   Capspay.Tc_Timecard_Header
      WHERE  batch_id = @P_Batch_Id
             AND (eor_employee_id IS NULL
                   OR eor_employee_id = 0)
             AND is_deleted = 0;

      IF @P_Error_Msg IS NOT NULL
        RETURN;

      SELECT @V_Cpjn_Id = MAX(client_prod_job_num_id)
      FROM   #tmp_gross_lines
      WHERE  client_prod_job_num_id IS NOT NULL

      SELECT DISTINCT
             @P_Error_Msg = 'Cannot approve batch - there are cards with no CPJN #.'
      FROM   #tmp_gross_lines
      WHERE  client_prod_job_num_id IS NULL
             AND @V_Cpjn_Id IS NOT NULL

      IF @P_Error_Msg IS NOT NULL
        RETURN;

      INSERT INTO Capspay.Tc_Timecard_Msgs
                  (batch_id,
                   timecard_header_id,
                   ssn,
                   created_on,
                   process_type,
                   severity,
                   compute_msg,
                   is_deleted,
                   updated_by)
      SELECT     DISTINCT
                 tch.batch_id,
                 tch.timecard_header_id,
                 emp_m.ssn,
                 GETDATE() AS Created_On,
                 'GTN' AS Process_Type,
                 'E' AS Severity,
                 ' employee''s NRA status has been expired.' AS Compute_Msg,
                 0 AS Is_Deleted,
                 @P_User_Id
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
      INSERT INTO Capspay.Tc_Timecard_Msgs
                  (batch_id,
                   timecard_header_id,
                   ssn,
                   created_on,
                   process_type,
                   severity,
                   compute_msg,
                   is_deleted,
                   updated_by)
      SELECT          DISTINCT
                      tch.batch_id,
                      tch.timecard_header_id,
                      emp_m.ssn AS SSN,
                      GETDATE() AS Created_On,
                      'GTN' AS Process_Type,
                      'E' AS Severity,
                      ' is deleted or does not have a valid status' AS Compute_Msg,
                      0 AS Is_Deleted,
                      @P_User_Id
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

      -- Check for pay_cards with bad work periods
      INSERT INTO Capspay.Tc_Timecard_Msgs
                  (batch_id,
                   timecard_header_id,
                   ssn,
                   created_on,
                   process_type,
                   severity,
                   compute_msg,
                   is_deleted,
                   updated_by)
      SELECT DISTINCT
             @P_Batch_Id AS Batch_Id,
             tch.timecard_header_id,
             NULL AS SSN,
             GETDATE() AS Created_On,
             'GTN' AS Process_Type,
             'E' AS Severity,
             ' - the timecard needs to be computed (do a batch compute)' AS Compute_Msg,
             0 AS Is_Deleted,
             @P_User_Id
      FROM   Capspay.Tc_Timecard_Header tch
      WHERE  tch.is_deleted = 0
             AND tch.batch_id = @P_Batch_Id
             AND tch.timecard_header_adjusted_from_id IS NULL
             AND LEN(COALESCE(tch.work_period_w, '')) < 6
             AND isnull(tch.timecard_type_id, 0) != 5

      -- Check for deleted occupations
      INSERT INTO Capspay.Tc_Timecard_Msgs
                  (batch_id,
                   timecard_header_id,
                   ssn,
                   created_on,
                   process_type,
                   severity,
                   compute_msg,
                   is_deleted,
                   updated_by)
      SELECT          DISTINCT
                      @P_Batch_Id AS Batch_Id,
                      tcg.timecard_header_id,
                      NULL AS SSN,
                      GETDATE() AS Created_On,
                      'GTN' AS Process_Type,
                      'E' AS Severity,
                      concat(CASE
                               WHEN COALESCE(eo.is_deleted, 0) != 0 THEN
                                 ' - the employee-occ: '
                               ELSE
                                 concat(' - the schedule-occ ', COALESCE(sched.schedule_code, ''), ' ')
                             END, tcg.occ_code
                                  + ' has been deleted or is not active') AS Compute_Msg,
                      0 AS Is_Deleted,
                      @P_User_Id
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation so ON tcg.schedule_occupation_id = so.schedule_occupation_id
      LEFT OUTER JOIN Capspay.Hg_Schedule sched ON so.schedule_id = sched.schedule_id
      LEFT OUTER JOIN Capspay.Em_Occupation eo ON tcg.occupation_id = eo.occupation_id
      WHERE           ((COALESCE(so.is_deleted, 0) != 0)
                        OR (COALESCE(so.is_active, 0) != 1)
                        OR (COALESCE(eo.is_deleted, 0) != 0))

      -- Check for bad Corporation Info
      INSERT INTO Capspay.Tc_Timecard_Msgs
                  (batch_id,
                   timecard_header_id,
                   ssn,
                   created_on,
                   process_type,
                   severity,
                   compute_msg,
                   is_deleted,
                   updated_by)
      SELECT          DISTINCT
                      @P_Batch_Id AS Batch_Id,
                      tcg.timecard_header_id,
                      NULL AS SSN,
                      GETDATE() AS Created_On,
                      'GTN' AS Process_Type,
                      'E' AS Severity,
                      ' does not have valid Corporation info' AS Compute_Msg,
                      0 AS Is_Deleted,
                      @P_User_Id
      FROM            #tmp_gross_lines tcg
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                     AND emp.employee_type_id = 2
                                                     AND emp.status IN('A', 'T')
                                                     AND emp.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp corp ON emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
      WHERE           corp.corp_name IS NULL

      -- Check for unmapped pay-types 
      INSERT INTO Capspay.Tc_Timecard_Msgs
                  (batch_id,
                   timecard_header_id,
                   ssn,
                   created_on,
                   process_type,
                   severity,
                   compute_msg,
                   is_deleted,
                   updated_by)
      SELECT          DISTINCT
                      @P_Batch_Id AS Batch_Id,
                      tcg.timecard_header_id,
                      NULL AS SSN,
                      GETDATE() AS Created_On,
                      'GTN' AS Process_Type,
                      'E' AS Severity,
                      concat(' has a row of pay with an unmapped pay-type on ', tcg.work_start_date) AS Compute_Msg,
                      0 AS Is_Deleted,
                      @P_User_Id
      FROM            #tmp_gross_lines tcg
      LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      WHERE           (COALESCE(tcg.pay_type, '') = ''
                        OR COALESCE(pt.pay_type_id, 0) = 0
                        OR COALESCE(pt.pay_type, '') = '---')

      -- Check for Employees with more than 1 Deduction with the Net Zero option
      INSERT INTO Capspay.Tc_Timecard_Msgs
                  (batch_id,
                   timecard_header_id,
                   ssn,
                   created_on,
                   process_type,
                   severity,
                   compute_msg,
                   is_deleted,
                   updated_by)
      SELECT     DISTINCT
                 @P_Batch_Id AS Batch_Id,
                 tch.timecard_header_id,
                 NULL AS SSN,
                 GETDATE() AS Created_On,
                 'GTN' AS Process_Type,
                 'E' AS Severity,
                 ' has more than 1 Deduction with the Net Zero option, please remove all but 1' AS Compute_Msg,
                 0 AS Is_Deleted,
                 @P_User_Id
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
      INSERT INTO Capspay.Tc_Timecard_Msgs
                  (batch_id,
                   timecard_header_id,
                   ssn,
                   created_on,
                   process_type,
                   severity,
                   compute_msg,
                   is_deleted,
                   updated_by)
      SELECT     DISTINCT
                 @P_Batch_Id AS Batch_Id,
                 tcg.timecard_header_id,
                 NULL AS SSN,
                 GETDATE() AS Created_On,
                 'GTN' AS Process_Type,
                 'E' AS Severity,
                 concat(' being paid as a Corp with an incompatible occupation ', occ.occ_code) AS Compute_Msg,
                 0 AS Is_Deleted,
                 @P_User_Id
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                       AND occ.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                   AND etype.employee_type = 'CORP'
                                                   AND occ.is_allowed_for_corp = 0
                                                   AND etype.is_deleted = 0
  END 
