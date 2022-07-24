SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_sick_time_process_data_repair_holly] @P_Invoice_Group_Ids VARCHAR(MAX),
                                                               @P_Rerun_Start_Date  VARCHAR(100),
                                                               @P_Rerun_End_Date    VARCHAR(100),
                                                               @P_Is_Delete_Data    BIT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      --Audit
      INSERT INTO CapsPay.Sick_Time_Audit
                  (invoice_groups,
                   rerun_start_date,
                   rerun_end_date,
                   run_on,
				   run_by)
      VALUES      ( @P_Invoice_Group_Ids,-- Invoice_Groups - nvarchar(max)
                    @P_Rerun_Start_Date,-- Rerun_Start_Date - nvarchar(100)
                    @P_Rerun_End_Date,-- Rerun_End_Date - nvarchar(100)
                    GETDATE(), -- Run_On - datetime
					'2' --1 for regular, 2 for hollywood, 3 for general
      );


      IF OBJECT_ID('tempdb..#emp') IS NOT NULL
        DROP TABLE #emp;

      CREATE TABLE #emp
        (
           eor_employee_id BIGINT,
           client_id       INT,
           rule_id         INT,
		   Client_Sick_Time_Pool_Id INT
        );

      IF OBJECT_ID('tempdb..#tmp_impacted_employee_list') IS NOT NULL
        BEGIN
            INSERT INTO #emp
            SELECT DISTINCT
                   eor_employee_id,
                   client_id,
                   rule_id,
				   Client_Sick_Time_Pool_Id
            FROM   #tmp_impacted_employee_list;

            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair
            WHERE  (client_id IN (SELECT DISTINCT
                                        client_id
                                 FROM   #emp) OR client_id IS NULL)
                   AND eor_employee_id IN (SELECT DISTINCT
                                                  eor_employee_id
                                           FROM   #emp)
                   AND @P_Is_Delete_Data = 1
                   AND (rule_id IN (SELECT DISTINCT
                                          rule_id
                                   FROM   #emp) or rule_id is null)
				  AND (client_id is not null or eor_employee_id is not null or rule_id is not null)

            DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair
            WHERE  (client_id IN (SELECT DISTINCT
                                        client_id
                                 FROM   #emp) or client_id is null)
                   AND (eor_employee_id IN (SELECT DISTINCT
                                                  eor_employee_id
                                           FROM   #emp) or eor_employee_id is null)
                   AND @P_Is_Delete_Data = 1
                   AND (rule_id IN (SELECT DISTINCT
                                          rule_id
                                   FROM   #emp) or rule_id is null)
				   AND (client_id is not null or eor_employee_id is not null or rule_id is not null)
            DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair
            WHERE  (client_id IN (SELECT DISTINCT
                                        client_id
                                 FROM   #emp) or client_id is null)
                   AND (eor_employee_id IN (SELECT DISTINCT
                                                  eor_employee_id
                                           FROM   #emp) or eor_employee_id is null)
                   AND @P_Is_Delete_Data = 1
                   AND (rule_id IN (SELECT DISTINCT
                                          rule_id
                                   FROM   #emp) or rule_id is null)
				   AND (client_id is not null or eor_employee_id is not null or rule_id is not null)

            DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair
            WHERE  (Client_Sick_Time_Pool_Id IN (SELECT DISTINCT
                                        Client_Sick_Time_Pool_Id
                                 FROM   #emp) or Client_Sick_Time_Pool_Id is null)
                   AND (eor_employee_id IN (SELECT DISTINCT
                                                  eor_employee_id
                                           FROM   #emp) or eor_employee_id is null)
                   AND @P_Is_Delete_Data = 1
                   AND (rule_id IN (SELECT DISTINCT
                                          rule_id
                                   FROM   #emp) or rule_id is null)
				   AND (Client_Sick_Time_Pool_Id is not null or eor_employee_id is not null or rule_id is not null)

            DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair
            WHERE  (Client_Sick_Time_Pool_Id IN (SELECT DISTINCT
                                        Client_Sick_Time_Pool_Id
                                 FROM   #emp) or Client_Sick_Time_Pool_Id is null)
                   AND (eor_employee_id IN (SELECT DISTINCT
                                                  eor_employee_id
                                           FROM   #emp) or eor_employee_id is null)
                   AND @P_Is_Delete_Data = 1
                   AND (rule_id IN (SELECT DISTINCT
                                          rule_id
                                   FROM   #emp) or rule_id is null)
				   AND (Client_Sick_Time_Pool_Id is not null or eor_employee_id is not null or rule_id is not null)

;with sickflagupdatetchlist
AS
(Select tch.timecard_header_id
FROM   #emp emp
			JOIN CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = emp.eor_employee_id
						AND ps.is_deleted = 0
			JOIN CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
			and tch.is_deleted=0                                                   
                   JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
                   JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
				   JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.State=tcg.Work_State
				   AND (emp.client_id = proj.Client_Id)
				   AND (emp.rule_id = sr.Rule_Id or emp.rule_id is null)
            WHERE  tch.is_sick_time_processed = 1
                   AND @P_Is_Delete_Data = 1
UNION ALL
Select tch.timecard_header_id
FROM   #emp emp
			JOIN CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = emp.eor_employee_id
						AND ps.is_deleted = 0
			JOIN CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
			and tch.is_deleted=0                                                   
                   JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                   AND proj.is_deleted = 0
                   JOIN capspay.cl_client cl ON cl.client_id=proj.Client_Id AND cl.Is_Deleted=0				   
				   JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
				   JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.State=tcg.Work_State
				   AND (emp.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id)
				   AND (emp.rule_id = sr.Rule_Id or emp.rule_id is null)
            WHERE  tch.is_sick_time_processed = 1
                   AND @P_Is_Delete_Data = 1
),
distinctsickflagupdatetchlist
AS
(SELECT DISTINCT * FROM sickflagupdatetchlist)

            UPDATE tch
            SET    tch.Is_Sick_Time_Processed = 0
            FROM   distinctsickflagupdatetchlist emp
			JOIN CapsPay.Tc_Timecard_Header tch ON emp.timecard_header_id = tch.timecard_header_id
			and tch.is_deleted=0                                                   
            WHERE  tch.is_sick_time_processed = 1
                   AND @P_Is_Delete_Data = 1
        END;
      ELSE
        BEGIN
            SELECT '#tmp_impacted_employee_list does not exist'

            RETURN;
        END;
				      BEGIN TRY
          IF OBJECT_ID('tempdb..#tmp_emp_weekly_work_details') IS NOT NULL
            DROP TABLE #tmp_emp_weekly_work_details;

          IF OBJECT_ID('tempdb..#tmp_tch_id') IS NOT NULL
            DROP TABLE #tmp_tch_id;

          IF OBJECT_ID('tempdb..#tmp_paysheet') IS NOT NULL
            DROP TABLE #tmp_paysheet;

          IF OBJECT_ID('tempdb..#tmpyear') IS NOT NULL
            DROP TABLE #tmpyear;

          IF OBJECT_ID('tempdb..#tmp_int_data') IS NOT NULL
            DROP TABLE #tmp_int_data;

          IF OBJECT_ID('tempdb..#tmp_sick_data') IS NOT NULL
            DROP TABLE #tmp_sick_data;

          IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
            DROP TABLE #tmp_invg_id;

          IF OBJECT_ID('tempdb..#tmp_processed_data') IS NOT NULL
            DROP TABLE #tmp_processed_data;

          IF OBJECT_ID('tempdb..#tmp_history_data') IS NOT NULL
            DROP TABLE #tmp_history_data;

          IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
            DROP TABLE #tmp_old_data;

          IF OBJECT_ID('tempdb..#tmp_weekly_final_data') IS NOT NULL
            DROP TABLE #tmp_weekly_final_data;

          IF OBJECT_ID('tempdb..#tmp_main_sick_accrual_rule') IS NOT NULL
            DROP TABLE #tmp_main_sick_accrual_rule

          IF OBJECT_ID('tempdb..#tmp_client_sick_accrual_rule') IS NOT NULL
            DROP TABLE #tmp_client_sick_accrual_rule

          IF OBJECT_ID('tempdb..#tmp_client_employee_sick_accrual_rule') IS NOT NULL
            DROP TABLE #tmp_client_employee_sick_accrual_rule

          IF OBJECT_ID('tempdb..#tmp_sick_accrual_rule') IS NOT NULL
            DROP TABLE #tmp_sick_accrual_rule

          IF isnull(@P_Invoice_Group_Ids, '0') = '0'
              OR @P_Invoice_Group_Ids = ''
            SET @P_Invoice_Group_Ids = NULL;

          DECLARE @Sql NVARCHAR(MAX);
          DECLARE @P_Start_Date DATETIME;
          DECLARE @P_End_Date DATETIME;
          DECLARE @P_Last_Run_Date DATETIME;
          DECLARE @V_Prev_Data BIT;
          DECLARE @V_Cur_Data BIT;

          SET @P_Last_Run_Date = (SELECT MAX(last_run_date)
                                  FROM   CapsPay.Sick_Time_Accrual_Processed_Data_Repair
                                  WHERE  is_deleted = 0);

          IF @P_Rerun_Start_Date IS NOT NULL
             AND @P_Rerun_Start_Date != '0'
             AND @P_Rerun_Start_Date != ''
            SET @P_Start_Date = CONVERT(DATE, @P_Rerun_Start_Date);

          IF @P_Rerun_End_Date IS NOT NULL
             AND @P_Rerun_End_Date != '0'
             AND @P_Rerun_End_Date != ''
            SET @P_End_Date = CONVERT(DATE, @P_Rerun_End_Date);

      /*below if condition is for rerunning invoice groups and date range, required*/
          --IF (@P_Invoice_Group_Ids IS NULL
          --    AND @P_Start_Date IS NOT NULL
          --    AND @P_End_Date IS NULL)
          --    OR (format(@P_End_Date, 'yyyy-MM-dd') < format(@P_Last_Run_Date, 'yyyy-MM-dd'))
          --  RETURN
          CREATE TABLE #tmp_invg_id
            (
               invoice_group_id BIGINT
            );

          SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                     + REPLACE( @P_Invoice_Group_Ids, ',', ' UNION ALL Select ' );

          EXEC sys.sp_executesql
            @Sql;

          CREATE TABLE #tmp_tch_id
            (
               timecard_header_id     BIGINT,
               invoice_group_id       BIGINT,
               is_sick_time_processed BIT
            );

          CREATE INDEX IX_#tmp_tch_id
            ON #tmp_tch_id(timecard_header_id, invoice_group_id)
            INCLUDE(is_sick_time_processed)

          DECLARE @V_Day_Number INT = 0;

          SET @V_Day_Number = DATEPART(DAYOFYEAR, GETDATE());

          CREATE TABLE #tmp_paysheet
            (
               pay_sheet_id             BIGINT,
               eor_employee_id          BIGINT,
               pay_date                 DATE,
               invoice_group_id         BIGINT,
               client_id                BIGINT,
               eor_id                   TINYINT,
               is_sick_time_processed   BIT,
               client_sick_time_pool_id BIGINT
            );
			
          INSERT INTO #tmp_paysheet
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     ps.pay_date,
                     ps.invoice_group_id,
                     invg.client_id,
                     invg.eor_id,
                     0 AS is_sick_time_processed,
                     cl.client_sick_time_pool_id
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
		  INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
		  INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
		  INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
          INNER JOIN #emp emp ON emp.eor_employee_id = ps.Eor_Employee_Id AND emp.client_id = cl.Client_Id
		  WHERE      (@P_Invoice_Group_Ids IS NULL                      AND ((@P_Start_Date IS NULL
                            AND (ps.pay_date BETWEEN DATEADD(DAY, -7, CONVERT(DATE, GETDATE())) AND CONVERT(DATE, GETDATE())))
                            OR (@P_Start_Date IS NOT NULL
                                AND (ps.pay_date BETWEEN CONVERT(DATE, @P_Start_Date) AND CONVERT(DATE, @P_End_Date)))))
                     AND ps.is_deleted = 0
                     AND invg.is_sent_to_accounting = 1
          UNION ALL
          SELECT          DISTINCT
                          ps.pay_sheet_id,
                          ps.eor_employee_id,
                          ps.pay_date,
                          ps.invoice_group_id,
                          invg.client_id,
                          invg.eor_id,
                          0 AS is_sick_time_processed,
                          cl.client_sick_time_pool_id
          FROM       CapsPay.Ps_Pay_Sheet ps
          INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                      AND invg.is_deleted = 0
          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
		  INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
		  INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
		  INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
          WHERE           ps.invoice_group_id IN (SELECT *
                                                  FROM   #tmp_invg_id)
                          AND ps.is_deleted = 0
                          AND invg.is_sent_to_accounting = 1
						  
          -- Sick Accrual
          SELECT *
          INTO   #tmp_main_sick_accrual_rule
          FROM   CapsPay.Sick_Time_Accrual_Rule scrle
          WHERE  is_deleted = 0
		  AND scrle.Rule_Name IN ('CA West Hollywood Compensated Sick','CA West Hollywood Compensated PTO','CA West Hollywood Uncompensated Leave','CA SICK TIME')
                 AND is_active = 1

          -- Client Sick Accrual
          SELECT     cl_rle.sick_time_rule_id,
                     cl_rle.client_id,
                     cl_rle.effective_date,
                     cl_rle.employee_min_work_hours,
                     cl_rle.employee_min_work_days,
                     cl_rle.employee_min_weekly_work_hours,
                     cl_rle.min_employees_count,
                     cl_rle.max_employee_count,
                     cl_rle.accrual_min_hours,
                     cl_rle.accrual_rate,
                     cl_rle.max_accrual_per_year,
                     cl_rle.is_balance_carry_over,
                     cl_rle.is_payout,
                     cl_rle.is_carry_on_rehire,
                     cl_rle.rehired_days,
                     cl_rle.wait_period_days,
                     cl_rle.is_show_on_check_stub,
                     cl_rle.balance_carry_over_cap,
                     cl_rle.available_balance_cap,
                     cl_rle.front_load_all_employees,
                     cl_rle.is_force_eligibility,
                     cl_rle.client_sick_time_accrual_rule_id
          INTO       #tmp_client_sick_accrual_rule
          FROM       #tmp_paysheet ps
          INNER JOIN CapsPay.Client_Sick_Time_Accrual_Rule cl_rle ON cl_rle.client_id = ps.client_id
                                                                     AND cl_rle.is_deleted = 0
                                                                     AND cl_rle.is_active = 1

          -- Client Employee Sick Accrual
          SELECT     ce_rle.sick_time_rule_id,
                     ce_rle.client_id,
                     ce_rle.eor_employee_id,
                     ce_rle.max_accrual_per_year,
                     ce_rle.is_apply_sick_time,
                     ce_rle.available_balance_cap,
                     ce_rle.front_load_hours,
                     ce_rle.is_force_eligibility,
                     ce_rle.client_employee_sick_time_accrual_id
          INTO       #tmp_client_employee_sick_accrual_rule
          FROM       #tmp_paysheet ps
          INNER JOIN CapsPay.Client_Employee_Sick_Time_Accrual ce_rle ON ce_rle.client_id = ps.client_id
                                                                         AND ce_rle.eor_employee_id = ps.eor_employee_id
                                                                         AND ce_rle.is_deleted = 0
                                                                         AND ce_rle.is_apply_sick_time = 1

          SELECT *
          INTO   #tmp_sick_accrual_rule
          FROM   (SELECT rule_id,
                         state,
                         city,
                         effective_date,
                         employee_min_work_hours,
                         employee_min_work_days,
                         employee_min_weekly_work_hours,
                         min_employees_count,
                         max_employee_count,
                         accrual_min_hours,
                         accrual_rate,
                         max_accrual_per_year,
                         is_balance_carry_over,
                         is_payout,
                         is_carry_on_rehire,
                         rehired_days,
                         wait_period_days,
                         is_show_on_check_stub,
                         balance_carry_over_cap,
                         available_balance_cap,
                         0 AS front_load_hours,
                         is_active,
                         is_deleted,
                         NULL AS clientid,
                         NULL AS eoremployeeid,
                         0 AS isforceeligibility,
                         NULL AS client_sick_time_rule_id,
                         NULL AS Client_Employee_Sick_Time_Accrual_Id,
                         NULL AS Pool_Sick_Time_Accrual_Rule_Id,
                         NULL AS Client_Sick_Time_Pool_Id,
                         'Standard' AS Record_type
                  FROM   #tmp_main_sick_accrual_rule
                  UNION ALL
                  SELECT csr.sick_time_rule_id AS Rule_Id,
                         sr.state AS state,
                         sr.city AS city,
                         csr.effective_date,
                         csr.employee_min_work_hours,
                         csr.employee_min_work_days,
                         csr.employee_min_weekly_work_hours,
                         csr.min_employees_count,
                         csr.max_employee_count,
                         csr.accrual_min_hours,
                         csr.accrual_rate,
                         csr.max_accrual_per_year,
                         csr.is_balance_carry_over,
                         csr.is_payout,
                         csr.is_carry_on_rehire,
                         csr.rehired_days,
                         csr.wait_period_days,
                         csr.is_show_on_check_stub,
                         csr.balance_carry_over_cap,
                         csr.available_balance_cap,
                         csr.front_load_all_employees AS front_load_hours,
                         1 AS is_active,
                         0 AS is_deleted,
                         csr.client_id AS clientid,
                         NULL AS eoremployeeid,
                         csr.is_force_eligibility AS isforceeligibility,
                         csr.client_sick_time_accrual_rule_id AS client_sick_time_rule_id,
                         NULL AS Client_Employee_Sick_Time_Accrual_Id,
                         NULL AS Pool_Sick_Time_Accrual_Rule_Id,
                         NULL AS Client_Sick_Time_Pool_Id,
                         'Client' AS Record_type
                  FROM   #tmp_client_sick_accrual_rule csr
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = csr.sick_time_rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1
				  WHERE sr.Rule_Name IN ('CA West Hollywood Compensated Sick','CA West Hollywood Compensated PTO','CA West Hollywood Uncompensated Leave','CA SICK TIME')
                  UNION ALL
                  SELECT    rule_id,
                            state,
                            city,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.effective_date, srle.effective_date) AS Effective_Date,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.employee_min_work_hours, srle.employee_min_work_hours) AS employee_min_work_hours,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.employee_min_work_days, srle.employee_min_work_days) AS employee_min_work_days,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.employee_min_weekly_work_hours, srle.employee_min_weekly_work_hours) AS employee_min_weekly_work_hours,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.min_employees_count, srle.min_employees_count) AS min_employees_count,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.max_employee_count, srle.max_employee_count) AS max_employee_count,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.accrual_min_hours, srle.accrual_min_hours) AS accrual_min_hours,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.accrual_rate, srle.accrual_rate) AS accrual_rate,
                            cerle.max_accrual_per_year,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.is_balance_carry_over, srle.is_balance_carry_over) AS is_balance_carry_over,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.is_payout, srle.is_payout) AS is_payout,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.is_carry_on_rehire, srle.is_carry_on_rehire) AS is_carry_on_rehire,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.rehired_days, srle.rehired_days) AS rehired_days,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.wait_period_days, srle.wait_period_days) AS wait_period_days,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.is_show_on_check_stub, srle.is_show_on_check_stub) AS is_show_on_check_stub,
                            iif(csrle.client_sick_time_accrual_rule_id IS NOT NULL, csrle.balance_carry_over_cap, srle.balance_carry_over_cap) AS balance_carry_over_cap,
                            cerle.available_balance_cap,
                            cerle.front_load_hours,
                            cerle.is_apply_sick_time AS Is_Active,
                            srle.is_deleted,
                            cerle.client_id,
                            cerle.eor_employee_id,
                            cerle.is_force_eligibility,
                            NULL AS Client_Sick_Time_Accrual_Rule_Id,
                            cerle.client_employee_sick_time_accrual_id,
                            NULL AS Pool_Sick_Time_Accrual_Rule_Id,
                            NULL AS Client_Sick_Time_Pool_Id,
                            'Client_Employee' AS Record_type
                  FROM      #tmp_client_employee_sick_accrual_rule cerle
                  JOIN      #tmp_main_sick_accrual_rule srle ON srle.rule_id = cerle.sick_time_rule_id
                  LEFT JOIN #tmp_client_sick_accrual_rule csrle ON cerle.sick_time_rule_id = csrle.sick_time_rule_id
				  AND csrle.Client_Id = cerle.Client_Id
                  UNION ALL
                  SELECT poolsick.sick_time_rule_id,
                         sr.state,
                         sr.city,
                         poolsick.effective_date,
                         poolsick.employee_min_work_hours,
                         poolsick.employee_min_work_days,
                         poolsick.employee_min_weekly_work_hours AS employee_min_weekly_work_hours,
                         poolsick.min_employees_count,
                         poolsick.max_employee_count,
                         poolsick.accrual_min_hours,
                         poolsick.accrual_rate,
                         poolsick.max_accrual_per_year,
                         poolsick.is_balance_carry_over,
                         poolsick.is_payout,
                         poolsick.is_carry_on_rehire,
                         poolsick.rehired_days,
                         poolsick.wait_period_days,
                         poolsick.is_show_on_check_stub,
                         poolsick.balance_carry_over_cap,
                         poolsick.available_balance_cap,
                         poolsick.front_load_all_employees AS front_load_hours,
                         poolsick.is_active,
                         poolsick.is_deleted,
                         cl.client_id,
                         NULL AS eoremployeeid,
                         poolsick.is_force_eligibility,
                         NULL AS client_sick_time_rule_id,
                         NULL AS client_employee_sick_time_accrual_id,
                         poolsick.pool_sick_time_accrual_rule_id AS Pool_Sick_Time_Accrual_Rule_Id,
                         poolsick.client_sick_time_pool_id AS Client_Sick_Time_Pool_Id,
                         'Client_Sick_Pool'
                  FROM   CAPSPAY.Pool_Sick_Time_Accrual_Rule poolsick
                  JOIN   CapsPay.Cl_Client_Sick_Time_Pool clsickpool ON clsickpool.client_sick_time_pool_id = poolsick.client_sick_time_pool_id
                                                                        AND clsickpool.is_active = 1
                                                                        AND clsickpool.is_deleted = 0
                  JOIN   CapsPay.Cl_Client cl ON cl.client_sick_time_pool_id = poolsick.client_sick_time_pool_id
                                                 AND cl.is_deleted = 0
                                                 AND cl.is_active = 1
                  JOIN   CapsPay.Sick_Time_Accrual_Rule sr ON sr.rule_id = poolsick.sick_time_rule_id
                                                              AND sr.is_deleted = 0
                                                              AND sr.is_active = 1
                  WHERE  poolsick.is_deleted = 0
                         AND poolsick.is_active = 1
						 AND sr.Rule_Name IN ('CA West Hollywood Compensated Sick','CA West Hollywood Compensated PTO','CA West Hollywood Uncompensated Leave','CA SICK TIME')) AS a

          CREATE INDEX IX_#tmp_sick_accrual_rule_work_state
            ON #tmp_sick_accrual_rule(state)
            INCLUDE(City)

          --IF OBJECT_ID('tempdb..#tmp_client_cap') IS NOT NULL
          --  DROP TABLE #tmp_client_cap

          --SELECT client_id,
          --       am_customer_num,
          --       25 AS Accrual_Min_Hours,
          --       80 AS Max_Accrual_Per_Year,
          --       80 AS Balance_Carry_Over_Cap,
          --       1 AS Rule_Id,
          --       'CA' AS Work_State,
          --       '' AS City
          --INTO   #tmp_client_cap
          --FROM   CapsPay.Cl_Client
          --WHERE  am_customer_num = 'warn23'
          --       AND 1 = 2

			DROP TABLE IF EXISTS #Sick_Time_City_Zip_Code_Mapping
			CREATE TABLE #Sick_Time_City_Zip_Code_Mapping
			(State VARCHAR(2),	
			 City VARCHAR(20),
			 zip_from	VARCHAR(10),
			 zip_to	VARCHAR(10),
			 effective_date	DATE,
			 is_deleted	BIT,
			 sick_rule_id INT)

			 INSERT INTO #Sick_Time_City_Zip_Code_Mapping
			 (
			     State,
			     City,
			     zip_from,
			     zip_to,
			     effective_date,
			     is_deleted,
			     sick_rule_id
			 )
			 SELECT   'CA', -- State - varchar(2)
			     'West Hollywood', -- City - varchar(10)
			     '90038', -- zip_from - varchar(10)
			     '90038', -- zip_to - varchar(10)
			     '07/01/2022', -- effective_date - date
			     0, -- is_deleted - bit
			     Rule_Id  -- sick_rule_id - int
			     FROM #tmp_main_sick_accrual_rule

			 INSERT INTO #Sick_Time_City_Zip_Code_Mapping
			 (
			     State,
			     City,
			     zip_from,
			     zip_to,
			     effective_date,
			     is_deleted,
			     sick_rule_id
			 )
			 SELECT   'CA', -- State - varchar(2)
			     'West Hollywood', -- City - varchar(10)
			     '90046', -- zip_from - varchar(10)
			     '90046', -- zip_to - varchar(10)
			     '07/01/2022', -- effective_date - date
			     0, -- is_deleted - bit
			     Rule_Id  -- sick_rule_id - int
			     FROM #tmp_main_sick_accrual_rule

			 INSERT INTO #Sick_Time_City_Zip_Code_Mapping
			 (
			     State,
			     City,
			     zip_from,
			     zip_to,
			     effective_date,
			     is_deleted,
			     sick_rule_id
			 )
			 SELECT   'CA', -- State - varchar(2)
			     'West Hollywood', -- City - varchar(10)
			     '90048', -- zip_from - varchar(10)
			     '90048', -- zip_to - varchar(10)
			     '07/01/2022', -- effective_date - date
			     0, -- is_deleted - bit
			     Rule_Id  -- sick_rule_id - int
			     FROM #tmp_main_sick_accrual_rule

			 INSERT INTO #Sick_Time_City_Zip_Code_Mapping
			 (
			     State,
			     City,
			     zip_from,
			     zip_to,
			     effective_date,
			     is_deleted,
			     sick_rule_id
			 )
			 SELECT   'CA', -- State - varchar(2)
			     'West Hollywood', -- City - varchar(10)
			     '90069', -- zip_from - varchar(10)
			     '90069', -- zip_to - varchar(10)
			     '07/01/2022', -- effective_date - date
			     0, -- is_deleted - bit
			     Rule_Id  -- sick_rule_id - int
			     FROM #tmp_main_sick_accrual_rule

          -----------------------------------------------------------------------------------------------------
          UPDATE tcg
          SET    tcg.Sick_Time_Hours = tcg.g_hours
          FROM   #tmp_paysheet ps
                 JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                        AND tch.is_deleted = 0
                 JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
                 JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
          WHERE  tcg.sick_time_hours = 0
                 AND ISNULL(tcg.g_hours, 0) != 0
                 AND (pt.is_sicktime_accrual = 1
                       OR tcg.is_pay_type_sick_time_accrual = 1
                       OR pt.pay_type IN ('SICK', '91', '432', '328', '004'))

          IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
            DROP TABLE #tmp;

          SELECT     tch.timecard_header_id,
                     tcg.timecard_gross_id,
                     tcg.g_hours,
                     tcg.pay_type_id,
                     tcg.sick_time_hours,
                     CASE
                       WHEN ((sched_occ.description LIKE '%exempt%'
                              AND sched_occ.description NOT LIKE '%non-exempt%')
                              OR cl.eor_id = 3) THEN
                         1
                       ELSE
                         0
                     END IsExempt,
                     tcg.work_start_date,
                     tcg.work_end_date,
                     tch.eor_employee_id,
                     cl.eor_id,
                     0 AS IsCalculated,
                     0 AS SickTimeHours,
                     pt.is_sicktime_accrual,
                     isnull(tcha.is_negative_adjustment, 0) AS is_negative_adjustment,
                     tch.timecard_header_adjusted_from_id
          INTO       #tmp
          FROM       CapsPay.Pa_Batch pb
          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
          INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                    AND tcd.is_deleted = 0
          INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                      AND tcg.is_deleted = 0
                                                      AND tcg.timecard_day_id = tcd.timecard_day_id
													  AND tcg.Work_State='CA'
          INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                               AND pt.is_deleted = 0
          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
          LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          WHERE      (pt.is_sicktime_accrual = 1
                       OR pt.pay_type IN ('SICK', '91', '432', '328', '004','680','681','682'))
                     AND pb.is_deleted = 0
                     AND tch.is_sick_time_processed = 0

          /*below condition only when there are exempt batches in the filtered data*/
          IF EXISTS(SELECT 1
                    FROM   #tmp
                    WHERE  isexempt = 1)
            BEGIN
                SELECT *
                INTO   #tmp_emp_greater_1_pay
                FROM   (SELECT eor_employee_id,
                               work_start_date
                        FROM   #tmp
                        WHERE  (isexempt = 1
                                 OR eor_id = 3)
                               AND is_negative_adjustment = 0
                               AND EXISTS(SELECT 1
                                          FROM   CapsPay.Tc_Timecard_Header tch
                                          WHERE  tch.timecard_header_id = #tmp.timecard_header_adjusted_from_id
                                                 AND tch.is_deleted = 0
                                                 AND tch.is_sick_time_processed = 1)
                        GROUP  BY
                          eor_employee_id,
                          work_start_date
                        HAVING
                          SUM(g_hours) > 1
                        UNION
                        SELECT eor_employee_id,
                               work_start_date
                        FROM   #tmp
                        WHERE  (isexempt = 1
                                 OR eor_id = 3)
                        GROUP  BY
                          eor_employee_id,
                          work_start_date
                        HAVING
                          SUM(g_hours) > 1) AS a

                UPDATE #tmp
                SET    sick_time_hours = g_hours,
                       iscalculated = 1
                WHERE  isexempt = 0 --AND is_negative_adjustment=0
                       AND eor_id != 3;

                UPDATE #tmp
                SET    sick_time_hours = g_hours,
                       iscalculated = 1
                FROM   #tmp
                       JOIN #tmp_emp_greater_1_pay ON #tmp_Emp_Greater_1_Pay.eor_employee_id = #tmp.eor_employee_id
                                                      AND #tmp_Emp_Greater_1_Pay.work_start_date = #tmp.work_start_date
                WHERE  (isexempt = 1
                         OR eor_id = 3) --AND is_negative_adjustment=0
                       AND iscalculated = 0;

                UPDATE #tmp
                SET    sick_time_hours = g_hours * 8 * iif(work_start_date != work_end_date, DATEDIFF(DAY, work_start_date, work_end_date)
                                                                                             + 1, 1),
                       iscalculated = 1
                FROM   #tmp
                WHERE  (isexempt = 1
                         OR eor_id = 3)
                       AND iscalculated = 0 --AND is_negative_adjustment=0
                       AND g_hours <= 1;

                UPDATE Neg
                SET    neg.sick_time_hours = -1 * tcgo.sick_time_hours
                FROM   #tmp neg
                       JOIN CapsPay.Tc_Timecard_Header tcho ON neg.timecard_header_adjusted_from_id = tcho.timecard_header_id
                       JOIN CapsPay.Tc_Timecard_Gross tcgo ON tcgo.timecard_header_id = tcho.timecard_header_id
                                                              AND tcgo.is_deleted = 0
                                                              AND tcgo.work_start_date = neg.work_start_date
                                                              AND tcgo.work_end_date = neg.work_end_date
                                                              AND -1 * tcgo.g_hours = neg.g_hours
                                                              AND tcgo.pay_type_id = neg.pay_type_id
                WHERE  Neg.is_negative_adjustment = 1
                       AND -1 * tcgo.sick_time_hours != Neg.sick_time_hours;

                UPDATE tcg
                SET    tcg.Sick_Time_Hours = #tmp.sick_time_hours
                FROM   CapsPay.Tc_Timecard_Gross tcg
                       JOIN #tmp ON #tmp.timecard_gross_id = tcg.timecard_gross_id
                WHERE  tcg.sick_time_hours != #tmp.sick_time_hours;

                -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
                SELECT *
                INTO   #tmp_emp_greater_1_pay_3
                FROM   (SELECT eor_employee_id,
                               work_end_date
                        FROM   #tmp
                        WHERE  (isexempt = 1
                                 OR eor_id = 3)
                               AND is_negative_adjustment = 0
                               AND EXISTS(SELECT 1
                                          FROM   CapsPay.Tc_Timecard_Header tch
                                          WHERE  tch.timecard_header_id = #tmp.timecard_header_adjusted_from_id
                                                 AND tch.is_deleted = 0
                                                 AND tch.is_sick_time_processed = 1)
                        GROUP  BY
                          eor_employee_id,
                          work_end_date
                        HAVING
                          SUM(g_hours) > 1
                        UNION
                        SELECT eor_employee_id,
                               work_end_date
                        FROM   #tmp
                        WHERE  (isexempt = 1
                                 OR eor_id = 3)
                        GROUP  BY
                          eor_employee_id,
                          work_end_date
                        HAVING
                          SUM(g_hours) > 1) AS a

                UPDATE #tmp
                SET    sick_time_hours = g_hours,
                       iscalculated = 1
                WHERE  isexempt = 0 --AND is_negative_adjustment=0
                       AND eor_id != 3;

                UPDATE #tmp
                SET    sick_time_hours = g_hours,
                       iscalculated = 2
                FROM   #tmp
                       JOIN #tmp_emp_greater_1_pay_3 ON #tmp_Emp_Greater_1_Pay_3.eor_employee_id = #tmp.eor_employee_id
                                                        AND #tmp_Emp_Greater_1_Pay_3.work_end_date = #tmp.work_end_date
                WHERE  (isexempt = 1
                         OR eor_id = 3) --AND is_negative_adjustment=0
                       AND iscalculated = 1;

                UPDATE tcg
                SET    tcg.Sick_Time_Hours = #tmp.sick_time_hours
                FROM   CapsPay.Tc_Timecard_Gross tcg
                       JOIN #tmp ON #tmp.timecard_gross_id = tcg.timecard_gross_id
                WHERE  tcg.sick_time_hours != #tmp.sick_time_hours
                       AND IsCalculated = 2;

                -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
                IF OBJECT_ID('tempdb..#tmp_emp_greater_1_pay2') IS NOT NULL
                  DROP TABLE #tmp_emp_greater_1_pay2

                SELECT eor_employee_id,
                       work_start_date,
                       timecard_gross_id
                INTO   #tmp_emp_greater_1_pay2
                FROM   #tmp
                WHERE  g_hours > 1
                       AND (isexempt = 1
                             OR eor_id = 3)

                UPDATE T
                SET    t.iscalculated = 0
                FROM   #tmp t
                       JOIN #tmp_emp_greater_1_pay2 gp ON gp.timecard_gross_id = t.timecard_gross_id

                UPDATE #tmp
                SET    sick_time_hours = g_hours,
                       iscalculated = 1
                WHERE  isexempt = 0
                       AND eor_id != 3
                       AND iscalculated = 0;

                UPDATE #tmp
                SET    sick_time_hours = g_hours,
                       iscalculated = 1
                FROM   #tmp
                       JOIN #tmp_emp_greater_1_pay2 ON #tmp_Emp_Greater_1_Pay2.timecard_gross_id = #tmp.timecard_gross_id
                WHERE  (isexempt = 1
                         OR eor_id = 3)
                       AND iscalculated = 0;

                UPDATE #tmp
                SET    sick_time_hours = g_hours * 8 * iif(work_start_date != work_end_date, DATEDIFF(DAY, work_start_date, work_end_date)
                                                                                             + 1, 1),
                       iscalculated = 1
                FROM   #tmp
                WHERE  (isexempt = 1
                         OR eor_id = 3)
                       AND iscalculated = 0
                       AND g_hours <= 1;

                UPDATE Neg
                SET    neg.sick_time_hours = -1 * tcgo.sick_time_hours
                FROM   #tmp neg
                       JOIN CapsPay.Tc_Timecard_Header tcho ON neg.timecard_header_adjusted_from_id = tcho.timecard_header_id
                       JOIN CapsPay.Tc_Timecard_Gross tcgo ON tcgo.timecard_header_id = tcho.timecard_header_id
                                                              AND tcgo.is_deleted = 0
                                                              AND tcgo.work_start_date = neg.work_start_date
                                                              AND tcgo.work_end_date = neg.work_end_date
                                                              AND -1 * tcgo.g_hours = neg.g_hours
                                                              AND tcgo.pay_type_id = neg.pay_type_id
                WHERE  Neg.is_negative_adjustment = 1
                       AND -1 * tcgo.sick_time_hours != Neg.sick_time_hours;

                UPDATE tcg
                SET    tcg.Sick_Time_Hours = #tmp.sick_time_hours
                FROM   CapsPay.Tc_Timecard_Gross tcg
                       JOIN #tmp ON #tmp.timecard_gross_id = tcg.timecard_gross_id
                WHERE  tcg.sick_time_hours != #tmp.sick_time_hours;
            -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
            END

          -----------------------------------------------------------------------------------------------------
          SELECT sph.client_id,
                 sph.eor_employee_id,
                 sph.rule_id,
                 MAX(sph.last_worked_date) AS Last_Worked_Date
          INTO   #tmp_hist
          FROM   CapsPay.Sick_Time_Accrual_Processed_Data_Repair sph
          WHERE  sph.is_deleted = 0
          GROUP  BY
            sph.client_id,
            sph.eor_employee_id,
            sph.rule_id;

          CREATE NONCLUSTERED INDEX _IX_#tmp_hist_client_id_eor_employee_id_rule_id
            ON [dbo].[#tmp_hist] ([client_id], [eor_employee_id], [rule_id])
            INCLUDE ([Last_Worked_Date])

          SELECT sph.client_sick_time_pool_id,
                 sph.eor_employee_id,
                 sph.rule_id,
                 MAX(sph.last_worked_date) AS Last_Worked_Date
          INTO   #tmp_hist_pool
          FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair sph
          WHERE  sph.is_deleted = 0
          GROUP  BY
            sph.client_sick_time_pool_id,
            sph.eor_employee_id,
            sph.rule_id;

          CREATE INDEX IX_#tmp_hist_pool_client_eor_employee_id_rule_id_last_worked_date
            ON #tmp_hist_pool(client_sick_time_pool_id, eor_employee_id, rule_id)
            INCLUDE(Last_Worked_Date)

          SELECT     ig.client_id,
                     cl.client_sick_time_pool_id,
                     ps.eor_employee_id,
                     sickRule.rule_id,
                     MIN(tcg.work_start_date) AS first_start_date
          INTO       #cur
          FROM       CapsPay.Ps_Pay_Sheet ps
          JOIN       #tmp_paysheet sheet ON ps.pay_sheet_id = sheet.pay_sheet_id
          JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_deleted = 0
          JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                      AND tcg.is_deleted = 0 AND tcg.Work_State='CA'
          LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN CapsPay.Cl_Project cpl ON cpl.project_id = pb.project_id
                                               AND cpl.is_deleted = 0
          INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                        AND epe.is_deleted = 0
          INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_id = epe.project_id
                                                                        AND loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                        AND loc.is_deleted = 0
          LEFT JOIN  #Sick_Time_City_Zip_Code_Mapping map WITH ( NOLOCK ) ON map.state = loc.state
                                                                                    AND loc.zip BETWEEN map.zip_from AND map.zip_to
                                                                                    AND (tcg.work_start_date >= map.effective_date)
																					AND map.is_deleted = 0
          LEFT JOIN  #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                        AND sickRule.is_deleted = 0
                                                        AND sickrule.is_active = 1
                                                        AND (isnull(sickRule.city, '') = isnull(map.city, '')
                                                              OR isnull(sickRule.city, '') = '')
														AND sickRule.record_type='Standard'
          INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = ig.client_id
                                             AND cl.is_deleted = 0
          WHERE      ps.is_deleted = 0
                     AND ig.is_sent_to_accounting = 1
                     AND isnull(tcha.is_negative_adjustment, 0) = 0
          GROUP      BY
            ig.client_id,
            cl.client_sick_time_pool_id,
            ps.eor_employee_id,
            sickRule.rule_id

          SELECT isnull(cur.client_id, hist.client_id) AS Client_Id,
                 cur.client_sick_time_pool_id,
                 isnull(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                 isnull(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                 hist.last_worked_date,
                 cur.rule_id,
                 DATEDIFF(DAY, hist.last_worked_date, isnull(cur.first_start_date, CONVERT(DATE, GETDATE()))) AS dg,
                 CONVERT(BIT, 0) AS is_new
          INTO   #tmp_for_rehiregapcheck
          FROM   #tmp_hist AS hist
          JOIN   #cur cur ON cur.client_id = hist.client_id
                             AND cur.eor_employee_id = hist.eor_employee_id
                             AND cur.rule_id = hist.rule_id;

		  CREATE INDEX IX_#tmp_for_rehiregapcheck ON #tmp_for_rehiregapcheck(client_id,Client_Sick_Time_Pool_Id,Eor_Employee_Id,Rule_Id) INCLUDE(first_start_date,Last_Worked_Date,dg,is_new);

          SELECT isnull(cur.client_sick_time_pool_id, hist.client_sick_time_pool_id) AS client_sick_time_pool_id,
                 isnull(cur.eor_employee_id, hist.eor_employee_id) AS Eor_Employee_Id,
                 isnull(cur.first_start_date, CONVERT(DATE, GETDATE())) AS first_start_date,
                 hist.last_worked_date,
                 cur.rule_id,
                 DATEDIFF(DAY, hist.last_worked_date, isnull(cur.first_start_date, CONVERT(DATE, GETDATE()))) AS dg,
                 CONVERT(BIT, 0) AS is_new
          INTO   #tmp_for_rehiregapcheck_pool
          FROM   #tmp_hist_pool AS hist
          JOIN   #cur cur ON cur.client_sick_time_pool_id = hist.client_sick_time_pool_id
                             AND cur.eor_employee_id = hist.eor_employee_id
                             AND cur.rule_id = hist.rule_id;
		  
		  CREATE INDEX IX_#tmp_for_rehiregapcheck_pool ON #tmp_for_rehiregapcheck_pool(Client_Sick_Time_Pool_Id,Eor_Employee_Id,Rule_Id) INCLUDE(first_start_date,Last_Worked_Date,dg,is_new);
          
		  IF OBJECT_ID('tempdb..#pre_employee_work_days2') IS NOT NULL
            DROP TABLE #pre_employee_work_days2

          SELECT     DISTINCT
                     cl.client_id AS client_id,
                     cl.client_sick_time_pool_id,
                     sheet.eor_employee_id AS eor_employee_id,
                     sheet.pay_sheet_id,
                     sheet.pay_date,
                     tch.batch_id,
                     tch.timecard_header_id,
                     tcg.timecard_gross_id,
                     tcg.work_state,
                     tcg.work_start_date AS Work_Start_Date,
                     tcg.work_end_date AS Work_End_Date,
                     tcg.sick_time_hours,
                     isnull(tcha.is_negative_adjustment, 0) AS is_negative_line,
                     tch.is_sick_time_processed,
                     tch.timecard_header_adjusted_from_id,
                     NULL AS Timecard_Header_Adjusted_To_Id,
                     loc.state,
                     loc.zip
          INTO       #pre_details
          FROM       CapsPay.Ps_Pay_Sheet sheet WITH ( NOLOCK )
          INNER JOIN #tmp_paysheet ps ON ps.eor_employee_id = sheet.eor_employee_id
          INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.pay_sheet_id = sheet.pay_sheet_id
          --AND tch.Is_Sick_Time_Processed = 0
          LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          --AND tcha.Is_Negative_Adjustment = 1
          INNER JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id AND tcg.Work_State='CA'
          INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                               AND pt.is_deleted = 0
          INNER JOIN CapsPay.Cl_Project_Location loc WITH ( NOLOCK ) ON loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                        AND loc.is_deleted = 0
          INNER JOIN CapsPay.Sick_Time_Accrual_Rule zip ON zip.state = loc.state AND zip.Is_Deleted=0
                                                                    --AND (loc.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                    --      OR isnull(zip.city, '') = '')
		  AND zip.Rule_Name IN ('CA West Hollywood Compensated Sick','CA West Hollywood Compensated PTO','CA West Hollywood Uncompensated Leave')
		  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                               AND inv.is_deleted = 0
          INNER JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.invoice_group_id = inv.invoice_group_id
                                                                    AND ig.is_deleted = 0
          WHERE      sheet.is_deleted = 0
                     AND ig.is_deleted = 0
                     AND tch.is_deleted = 0
                     AND tcg.is_deleted = 0
                     AND ig.is_sent_to_accounting = 1
                     AND sheet.pay_date >= '2014-01-01'
                     AND tcg.work_start_date >= '2014-01-01'
					 AND (@P_End_Date IS NULL OR sheet.Pay_Date<=@P_End_Date)
          SELECT DISTINCT
                 *
          INTO   #pre_employee_work_days2
          FROM   (SELECT     DISTINCT pd.client_id,
                             pd.client_sick_time_pool_id,
                             pd.eor_employee_id,
                             pd.pay_sheet_id,
                             pd.pay_date,
                             pd.batch_id,
                             pd.timecard_header_id,
                             pd.timecard_gross_id,
                             pd.work_state,
                             pd.work_start_date,
                             pd.work_end_date,
                             pd.sick_time_hours,
                             pd.is_negative_line,
                             isnull(zip.city, '')AS city,
                             pd.is_sick_time_processed,
                             pd.timecard_header_adjusted_from_id,
                             pd.timecard_header_adjusted_to_id
                  FROM       #pre_details pd
                  INNER JOIN #Sick_Time_City_Zip_Code_Mapping zip ON zip.state = pd.state
                                                                            AND (pd.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                                  OR isnull(zip.city, '') = '')
																				  AND zip.is_deleted=0
                  UNION ALL
                  SELECT     DISTINCT pd.client_id AS client_id,
                             pd.client_sick_time_pool_id,
                             pd.eor_employee_id,
                             pd.pay_sheet_id,
                             pd.pay_date,
                             pd.batch_id,
                             pd.timecard_header_id,
                             pd.timecard_gross_id,
                             pd.work_state,
                             pd.work_start_date,
                             pd.work_end_date,
                             pd.sick_time_hours,
                             pd.is_negative_line,
                             isnull(zip.city, '')AS city,
                             pd.is_sick_time_processed,
                             pd.timecard_header_adjusted_from_id,
                             pd.timecard_header_adjusted_to_id
                  FROM       #pre_details pd
                  INNER JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.state = pd.work_state
                                                                  AND sr.is_deleted = 0
                  LEFT JOIN  #Sick_Time_City_Zip_Code_Mapping zip ON zip.state = sr.state
                                                                            AND (pd.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                                  OR isnull(zip.city, '') = '')
																				  AND zip.is_deleted=0
			      WHERE zip.State IS NULL
				  AND sr.Rule_Name IN ('CA West Hollywood Compensated Sick','CA West Hollywood Compensated PTO','CA West Hollywood Uncompensated Leave')) AS a

          SELECT sw.client_id,
                 sw.eor_employee_id,
                 sw.work_state,
                 sw.city,
                 sw.rule_id,
                 sw.worked_hours
          INTO   #tmp_existing_hours
          FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair sw
          JOIN   #tmp_paysheet ps ON ps.client_id = sw.client_id
                                     AND ps.eor_employee_id = sw.eor_employee_id

          SELECT sw.client_sick_time_pool_id,
                 sw.eor_employee_id,
                 sw.work_state,
                 sw.city,
                 sw.rule_id,
                 SUM(sw.worked_hours) AS Worked_Hours
          INTO   #tmp_existing_hours_pool
          FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair sw
          JOIN   (SELECT DISTINCT
                         client_sick_time_pool_id,
                         eor_employee_id
                  FROM   #tmp_paysheet) ps ON ps.client_sick_time_pool_id = sw.client_sick_time_pool_id
                                              AND ps.eor_employee_id = sw.eor_employee_id
          GROUP  BY
            sw.client_sick_time_pool_id,
            sw.eor_employee_id,
            sw.work_state,
            sw.city,
            sw.rule_id

          IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
            DROP TABLE #employee_work_days;

          SELECT a.client_id,
                 a.client_sick_time_pool_id,
                 a.eor_employee_id,
                 a.pay_sheet_id,
                 a.pay_date,
                 a.batch_id,
                 a.timecard_header_id,
                 a.work_state,
                 CONVERT(DATE, NULL) AS Prev_Work_End_Date,
                 a.work_start_date,
                 CASE WHEN YEAR(Work_Start_Date) <> YEAR(Work_End_Date) AND Work_Start_Date <= DATEADD(YEAR,-1,Work_End_Date)
					          THEN DATEADD(YEAR,-1,Work_End_Date) 
					        ELSE Work_Start_Date
					      END AS work_end_date,
                 SUM(a.sick_time_hours) AS Sick_Time_Hours,
                 SUM(CASE
                       WHEN a.is_sick_time_processed = 0 THEN
                         CASE
                           WHEN a.is_negative_line = 1 THEN
                             (DATEDIFF(DAY, a.work_start_date, a.work_end_date)
                              + 1) * -1
                           ELSE
                             DATEDIFF(DAY, a.work_start_date, a.work_end_date)
                             + 1
                         END
                       ELSE
                         0
                     END) AS numberOfWorkDays,
                 SUM(CASE
                       WHEN a.is_negative_line = 1 THEN
                         (DATEDIFF(DAY, a.work_start_date, a.work_end_date)
                          + 1) * -1
                       ELSE
                         DATEDIFF(DAY, a.work_start_date, a.work_end_date)
                         + 1
                     END) AS totalNumberOfWorkDays,
                 a.city,
                 a.timecard_header_adjusted_from_id,
                 a.is_negative_line,
                 a.timecard_header_adjusted_to_id,
                 sr.Rule_Id AS Rule_Id,
                 NULL AS Pool_Sick_Time_Accrual_Rule_Id,
                 NULL AS client_employee_sick_time_accrual_id,
                 NULL AS client_sick_time_rule_id,
                 CONVERT(INT, NULL) AS is_carry_on_rehire,
                 CONVERT(INT, NULL) AS rehired_days,
                 0 AS is_current_hours
          INTO   #employee_work_days
          FROM   (SELECT    DISTINCT
                            pd.client_id,
                            pd.client_sick_time_pool_id,
                            pd.eor_employee_id,
                            pd.pay_sheet_id,
                            pd.pay_date,
                            pd.batch_id,
                            pd.timecard_header_id,
                            pd.timecard_gross_id,
                            pd.work_state,
                            pd.work_start_date,
                            pd.work_end_date,
                            pd.sick_time_hours,
                            pd.is_negative_line,
                            isnull(zip.city, '') AS city,
                            pd.is_sick_time_processed,
                            pd.timecard_header_adjusted_from_id,
                            NULL AS Timecard_Header_Adjusted_To_Id							
                  FROM      #pre_details pd
                  LEFT JOIN #Sick_Time_City_Zip_Code_Mapping zip ON zip.state = pd.state
                                                                           AND (pd.zip BETWEEN zip.zip_from AND zip.zip_to
                                                                                 OR isnull(zip.city, '') = '')
																				 AND zip.is_deleted=0
                  WHERE     NOT EXISTS (SELECT 1
                                        FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair sw
                                        WHERE  sw.eor_employee_id = pd.eor_employee_id
                                               AND pd.client_id = sw.client_id
                                               AND sw.work_state = pd.work_state
                                               AND sw.city = isnull(zip.city, ''))
                  UNION ALL
                  SELECT DISTINCT
                         empd2.client_id AS client_id,
                         empd2.client_sick_time_pool_id,
                         empd2.eor_employee_id AS eor_employee_id,
                         empd2.pay_sheet_id,
                         empd2.pay_date,
                         empd2.batch_id,
                         empd2.timecard_header_id,
                         empd2.timecard_gross_id,
                         empd2.work_state,
                         empd2.work_start_date,
                         empd2.work_end_date,
                         empd2.sick_time_hours,
                         empd2.is_negative_line,
                         empd2.city,
                         empd2.is_sick_time_processed,
                         empd2.timecard_header_adjusted_from_id,
                         NULL AS Timecard_Header_Adjusted_To_Id
                  FROM   #pre_employee_work_days2 empd2
                  JOIN   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair sp ON sp.eor_employee_id = empd2.eor_employee_id
                                                                          AND empd2.client_id = sp.client_id
                                                                          AND sp.work_state = empd2.work_state
                                                                          AND sp.city = empd2.city) AS a
		  JOIN #tmp_sick_accrual_rule sr ON sr.State=a.work_state AND sr.City = a.city
          GROUP  BY
            a.client_id,
            a.client_sick_time_pool_id,
            eor_employee_id,
            a.pay_sheet_id,
            a.pay_date,
            a.batch_id,
            a.timecard_header_id,
            a.work_start_date,
            a.work_end_date,
            a.work_state,
            a.city,
            a.timecard_header_adjusted_from_id,
            a.is_negative_line,
            a.timecard_header_adjusted_to_id;

			/*below update statement is to handle incorrect work end date entries in the system. these data issues causing inaccuracy for PYC*/
			UPDATE empd SET work_end_date =DATEADD(YEAR,-(YEAR(work_end_date)-YEAR(work_start_date)),work_end_date)
			FROM #employee_work_days empd
			WHERE YEAR(work_start_date)<YEAR(work_end_date);

          CREATE INDEX IX_#employee_work_days_work_state
            ON #employee_work_days(work_state)
            INCLUDE(city)

          UPDATE Empd
          SET    empd.is_current_hours = 1
          FROM   #employee_work_days empd
                 JOIN #tmp_paysheet ps ON ps.eor_employee_id = empd.eor_employee_id
                                          AND ps.pay_sheet_id = empd.pay_sheet_id

          UPDATE Empd
          SET    empd.timecard_header_adjusted_to_id = tchto.timecard_header_id
          FROM   #employee_work_days empd
                 JOIN CapsPay.Tc_Timecard_Header tch ON empd.timecard_header_id = tch.timecard_header_id
                                                        AND tch.is_deleted = 0
                 JOIN CapsPay.Tc_Timecard_Header tchto ON tchto.timecard_header_adjusted_from_id = tch.timecard_header_id
                                                          AND tchto.is_deleted = 0
                 JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tchto.pay_sheet_id
                                                 AND ps.is_deleted = 0
                 JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ig.is_deleted = 0
          WHERE  ig.is_sent_to_accounting = 1

          UPDATE Ed
          SET    ed.prev_work_end_date = a.pwe
          FROM   #employee_work_days ed
                 JOIN (SELECT *,
                              lag(work_end_date)
                                OVER (
                                  PARTITION BY iif(client_sick_time_pool_id IS NOT NULL, client_sick_time_pool_id, client_id), eor_employee_id, work_state, city
                                  ORDER BY work_end_date ) AS pwe
                       FROM   #employee_work_days
                       WHERE  is_negative_line = 0
                              AND timecard_header_adjusted_to_id IS NULL) AS a ON a.timecard_header_id = ed.timecard_header_id
                                                                                  AND a.work_start_date = ed.work_start_date
                                                                                  AND a.work_end_date = ed.work_end_date
                                                                                  AND a.work_state = ed.work_state
                                                                                  AND a.city = ed.city;

          SELECT     tcg.client_sick_time_pool_id,
                     tcg.client_id,
                     tcg.eor_employee_id,
                     tcg.work_state,
                     tcg.work_start_date,
                     tcg.work_end_date,
                     tcg.city,
                     MAX(COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)) AS effective_date
          INTO       #tmp_sick_rule_effective_date_emp_days
          FROM       #employee_work_days tcg
			INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
															AND sickRule.is_deleted = 0
															AND sickrule.is_active = 1
															AND sickRule.city = COALESCE(tcg.city, '')
															AND sickRule.Record_type='standard'
			LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
																AND sickpool.city = COALESCE(tcg.city, '')
																AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																AND sickpool.Record_type='Client_Sick_Pool'
																AND sickpool.effective_date<=tcg.Work_Start_Date)
			LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
																AND clientemployee.city = COALESCE(tcg.city, '')
																AND tcg.eor_employee_id=clientemployee.eoremployeeid
																AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																AND clientemployee.Record_type='Client_Employee')
			LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
																AND client.city = COALESCE(tcg.city, '')
																AND client.client_sick_time_rule_id IS NOT NULL
																AND client.Record_type='Client'
																AND client.effective_date<=tcg.Work_Start_Date)
          GROUP      BY
            tcg.client_sick_time_pool_id,
            tcg.client_id,
            tcg.eor_employee_id,
            tcg.work_state,
            tcg.city,
            tcg.work_start_date,
            tcg.work_end_date

          UPDATE Tcg
          SET    tcg.rule_id = sickrule.rule_id,
                 tcg.client_sick_time_rule_id = COALESCE(tcg.client_sick_time_rule_id,client.client_sick_time_rule_id),
                 tcg.client_employee_sick_time_accrual_id = COALESCE(tcg.client_employee_sick_time_accrual_id,clientemployee.client_employee_sick_time_accrual_id),
                 tcg.pool_sick_time_accrual_rule_id = COALESCE(tcg.pool_sick_time_accrual_rule_id,sickpool.pool_sick_time_accrual_rule_id),
                 tcg.rehired_days = COALESCE(tcg.rehired_days,sickpool.Rehired_Days,clientemployee.Rehired_Days,client.Rehired_Days,sickrule.rehired_days),
                 tcg.is_carry_on_rehire = COALESCE(tcg.is_carry_on_rehire,sickpool.Is_Carry_On_Rehire,clientemployee.Is_Carry_On_Rehire,client.Is_Carry_On_Rehire,sickrule.is_carry_on_rehire)
          FROM   #employee_work_days tcg
                 INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                               AND sickRule.is_deleted = 0
                                                               AND sickrule.is_active = 1
															   AND tcg.Rule_Id=sickRule.Rule_Id
                                                               AND sickRule.city = COALESCE(tcg.city, '')
                                                               AND isnull(tcg.city, '') != ''
															   AND sickRule.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
																	 AND sickpool.city = COALESCE(tcg.city, '')
                                                                     AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																	 AND sickpool.Record_type='Client_Sick_Pool'
																	 AND sickpool.effective_date<=tcg.Work_Start_Date)
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
																	 AND clientemployee.city = COALESCE(tcg.city, '')
				                                                     AND tcg.eor_employee_id=clientemployee.eoremployeeid
                                                                     AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
																	 AND client.city = COALESCE(tcg.city, '')
                                                                     AND client.client_sick_time_rule_id IS NOT NULL
																	 AND client.Record_type='Client'
																	 AND client.effective_date<=tcg.Work_Start_Date)
                 INNER JOIN #tmp_sick_rule_effective_date_emp_days sreff ON sreff.client_id = tcg.client_id
                                                                            AND sreff.eor_employee_id = tcg.eor_employee_id
                                                                            AND sreff.work_state = tcg.work_state
                                                                            AND sreff.city = tcg.city
                                                                            AND sreff.effective_date = COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)
                                                                            AND sreff.work_start_date = tcg.work_start_date
                                                                            AND sreff.work_end_date = tcg.work_end_date
          UPDATE Tcg
          SET    tcg.rule_id = sickrule.rule_id,
                 tcg.client_sick_time_rule_id = COALESCE(tcg.client_sick_time_rule_id,client.client_sick_time_rule_id),
                 tcg.client_employee_sick_time_accrual_id = COALESCE(tcg.client_employee_sick_time_accrual_id,clientemployee.client_employee_sick_time_accrual_id),
                 tcg.pool_sick_time_accrual_rule_id = COALESCE(tcg.pool_sick_time_accrual_rule_id,sickpool.pool_sick_time_accrual_rule_id),
                 tcg.rehired_days = COALESCE(tcg.rehired_days,sickpool.Rehired_Days,clientemployee.Rehired_Days,client.Rehired_Days,sickrule.rehired_days),
                 tcg.is_carry_on_rehire = COALESCE(tcg.is_carry_on_rehire,sickpool.Is_Carry_On_Rehire,clientemployee.Is_Carry_On_Rehire,client.Is_Carry_On_Rehire,sickrule.is_carry_on_rehire)
          FROM   #employee_work_days tcg
                 INNER JOIN #tmp_sick_accrual_rule sickRule ON sickRule.state = tcg.work_state
                                                               AND sickRule.is_deleted = 0
                                                               AND sickrule.is_active = 1
															   AND tcg.Rule_Id=sickRule.Rule_Id
                                                               AND sickRule.city = COALESCE(tcg.city, '')
                                                               AND isnull(tcg.city, '') = ''
															   AND sickRule.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (tcg.client_sick_time_pool_id = sickpool.client_sick_time_pool_id AND sickpool.State=tcg.work_state
																	 AND sickpool.city = COALESCE(tcg.city, '')
                                                                     AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																	 AND sickpool.Record_type='Client_Sick_Pool'
																	 AND sickpool.effective_date<=tcg.Work_Start_Date)
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (tcg.client_id = clientemployee.clientid AND clientemployee.State=tcg.work_state
																	 AND clientemployee.city = COALESCE(tcg.city, '')
				                                                     AND tcg.eor_employee_id=clientemployee.eoremployeeid
                                                                     AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (tcg.client_id = client.clientid AND client.State=tcg.work_state
																	 AND client.city = COALESCE(tcg.city, '')
                                                                     AND client.client_sick_time_rule_id IS NOT NULL
																	 AND client.Record_type='Client'
																	 AND client.effective_date<=tcg.Work_Start_Date)
                 INNER JOIN #tmp_sick_rule_effective_date_emp_days sreff ON sreff.client_id = tcg.client_id
                                                                            AND sreff.eor_employee_id = tcg.eor_employee_id
                                                                            AND sreff.work_state = tcg.work_state
                                                                            AND sreff.city = tcg.city
                                                                            AND sreff.effective_date = COALESCE(sickpool.effective_date,client.effective_date,sickrule.effective_date)
                                                                            AND sreff.work_start_date = tcg.work_start_date
                                                                            AND sreff.work_end_date = tcg.work_end_date

          SELECT DISTINCT
                 oewd.*,
                 (CASE
                    WHEN oewd.is_carry_on_rehire = 1
                         AND DATEDIFF(DAY, oewd.prev_work_end_date, oewd.work_start_date) > oewd.rehired_days THEN
                      1
                    ELSE
                      0
                  END) AS is_rehire,
                 0 AS is_deleted
          INTO   #employee_work_dys_fnl
          FROM   #employee_work_days oewd
          WHERE  oewd.is_negative_line = 0
                 AND NOT EXISTS(SELECT     1
                                FROM       #employee_work_days ewd
                                INNER JOIN #employee_work_days newd ON ewd.timecard_header_adjusted_from_id = newd.timecard_header_id
                                                                       AND ewd.is_negative_line = 1
                                WHERE      oewd.timecard_header_id = newd.timecard_header_id)

          SELECT row_number()
                   OVER(
                     PARTITION BY iif(oewd.client_sick_time_pool_id IS NOT NULL, oewd.client_sick_time_pool_id, oewd.client_id), oewd.eor_employee_id, oewd.work_state, oewd.city
                     ORDER BY oewd.work_end_date) AS rownum,
                 oewd.*,
				 convert(date,null) as next_work_start_date
          INTO   #employee_work_days_final
          FROM   #employee_work_dys_fnl oewd
		  ;with nextworkstartdate
		  AS(Select *,
				 LEAD(work_start_date)Over(Order by work_start_date) as next_work_start_date1
		  From #employee_work_days_final)
		  update empd set next_work_start_date=nxt.next_work_start_date1
		  From #employee_work_days_final empd
		  join nextworkstartdate nxt on nxt.rownum=empd.rownum;
          UPDATE Ed
          SET    ed.is_deleted = 1
          FROM   #employee_work_days_final ed
                 INNER JOIN (SELECT client_id,
                                    client_sick_time_pool_id,
                                    eor_employee_id,
                                    work_state,
                                    city,
                                    MAX(prev_work_end_date) AS Prev_Work_End_Date
                             FROM   #employee_work_days_final
                             WHERE  #employee_Work_Days_Final.is_rehire = 1
                             GROUP  BY
                              client_id,
                              client_sick_time_pool_id,
                              eor_employee_id,
                              work_state,
                              city) od ON iif(od.client_sick_time_pool_id IS NOT NULL, od.client_sick_time_pool_id, od.client_id) =
                                          iif(ed.client_sick_time_pool_id IS NOT NULL, ed.client_sick_time_pool_id, ed.client_id)
                                          AND od.eor_employee_id = ed.eor_employee_id
                                          AND od.work_state = ed.work_state
                                          AND ed.city = od.city
                                          AND ed.work_start_date <= od.prev_work_end_date
          WHERE  Ed.client_sick_time_pool_id IS NULL

          UPDATE Ed
          SET    ed.is_deleted = 1
          FROM   #employee_work_days_final ed
                 INNER JOIN (SELECT client_sick_time_pool_id,
                                    eor_employee_id,
                                    work_state,
                                    city,
                                    MAX(prev_work_end_date) AS Prev_Work_End_Date
                             FROM   #employee_work_days_final
                             WHERE  #employee_Work_Days_Final.is_rehire = 1
                             GROUP  BY
                              client_sick_time_pool_id,
                              eor_employee_id,
                              work_state,
                              city) od ON od.client_sick_time_pool_id = ed.client_sick_time_pool_id
                                          AND od.eor_employee_id = ed.eor_employee_id
                                          AND od.work_state = ed.work_state
                                          AND ed.city = od.city
                                          AND ed.work_start_date <= od.prev_work_end_date
          WHERE  Ed.client_sick_time_pool_id IS NOT NULL

          SELECT oewd.client_id,
                 oewd.client_sick_time_pool_id,
                 oewd.eor_employee_id,
                 oewd.work_state,
                 oewd.city,
                 oewd.rule_id,
                 MIN(oewd.work_start_date) AS Work_Start_Date,
                 MAX(oewd.work_end_date) AS Work_End_Date
          INTO   #first_work_date_empwd
          FROM   #employee_work_days_final oewd
          WHERE  oewd.is_negative_line = 0
                 AND NOT EXISTS(SELECT     1
                                FROM       #employee_work_days_final ewd
                                INNER JOIN #employee_work_days_final newd ON ewd.timecard_header_adjusted_from_id = newd.timecard_header_id
                                                                             AND ewd.is_negative_line = 1
                                WHERE      oewd.timecard_header_id = newd.timecard_header_id)
                 AND oewd.is_deleted = 0
          GROUP  BY
            oewd.client_id,
            oewd.client_sick_time_pool_id,
            oewd.eor_employee_id,
            oewd.work_state,
            oewd.city,
            oewd.rule_id

          SELECT client_sick_time_pool_id,
                 eor_employee_id,
                 work_state,
                 city,
                 MIN(work_start_date) AS Work_Start_Date,
                 MAX(work_end_date) AS Work_End_Date
          INTO   #first_work_date_empwd_pool
          FROM   #first_work_date_empwd
          GROUP  BY
            client_sick_time_pool_id,
            eor_employee_id,
            work_state,
            city

		SELECT DISTINCT 
				 client_sick_time_pool_id,
				 client_id,
                 eor_employee_id,
                 work_state,
                 city,
                 rule_id,
				 work_start_date,
				 work_end_date,
				 is_current_hours,
				 is_negative_line,
				 0 AS numberOfWorkDays,
				 0 AS totalNumberOfWorkDays
				 INTO #employee_work_days_final_distinct
          FROM   #employee_work_days_final
		  WHERE is_deleted=0

          SELECT client_id,
                 eor_employee_id,
                 work_state,
                 city,
                 rule_id,
                 SUM(CASE
                       WHEN is_current_hours = 0 THEN
                         CASE
                           WHEN is_negative_line = 1 THEN
                             (DATEDIFF(DAY, work_start_date, work_end_date)
                              + 1) * -1
                           ELSE
                             DATEDIFF(DAY, work_start_date, work_end_date)
                             + 1
                         END
                       ELSE
                         0
                     END) AS numberOfWorkDays,
                 SUM(CASE
                       WHEN is_negative_line = 1 THEN
                         (DATEDIFF(DAY, work_start_date, work_end_date)
                          + 1) * -1
                       ELSE
                         DATEDIFF(DAY, work_start_date, work_end_date)
                         + 1
                     END) AS totalNumberOfWorkDays
          INTO   #work_days
          FROM   #employee_work_days_final_distinct
          GROUP  BY
            client_id,
            eor_employee_id,
            work_state,
            city,
            rule_id

          SELECT client_sick_time_pool_id,
                 eor_employee_id,
                 work_state,
                 city,
                 rule_id,
                 SUM(CASE
                       WHEN is_current_hours = 0 THEN
                         CASE
                           WHEN is_negative_line = 1 THEN
                             (DATEDIFF(DAY, work_start_date, work_end_date)
                              + 1) * -1
                           ELSE
                             DATEDIFF(DAY, work_start_date, work_end_date)
                             + 1
                         END
                       ELSE
                         0
                     END) AS numberOfWorkDays,
                 SUM(CASE
                       WHEN is_negative_line = 1 THEN
                         (DATEDIFF(DAY, work_start_date, work_end_date)
                          + 1) * -1
                       ELSE
                         DATEDIFF(DAY, work_start_date, work_end_date)
                         + 1
                     END) AS totalNumberOfWorkDays
          INTO   #pool_work_days
          FROM   #employee_work_days_final_distinct
          GROUP  BY
            client_sick_time_pool_id,
            eor_employee_id,
            work_state,
            city,
            rule_id

          CREATE NONCLUSTERED INDEX IX_#employee_work_days_Timecard_Header_Id_Work_Start_Date_Work_End_Date
            ON [dbo].[#employee_work_days] ([timecard_header_id], [work_start_date], [work_end_date])

          DECLARE @yeprocess BIT = 0;

          SET @yeprocess=(SELECT * FROM #yeprocess)

          /*enable above condition for the variable @yeprocess for automated runs in production. And remove default value of the varialble*/
          IF @yeprocess = 1
            BEGIN
                UPDATE CapsPay.Sick_Time_Accrual_Processed_Data_Repair
                SET    last_run_date = GETDATE(),
                       prev_year_sick_time_available = iif(COALESCE(sickpool.is_balance_carry_over,client.is_balance_carry_over,t2.is_balance_carry_over) = 1
                                                           AND isnull(warncap.balance_carry_over_cap, COALESCE(sickpool.is_balance_carry_over,client.is_balance_carry_over,t2.is_balance_carry_over)) > 0
                                                           AND ((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     isnull(pt.dg, COALESCE(sickpool.rehired_days,client.rehired_days,t2.rehired_days) + 1)
                                                                 END <= COALESCE(sickpool.rehired_days,client.rehired_days,t2.rehired_days))
                                                                 OR COALESCE(sickpool.is_carry_on_rehire,client.is_carry_on_rehire,t2.is_carry_on_rehire) = 0), (CASE
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >=
                                                                                                        isnull(warncap.max_accrual_per_year, COALESCE(sickpool.max_accrual_per_year,clientemployee.max_accrual_per_year,client.max_accrual_per_year,t2.max_accrual_per_year))
                                                                                                        AND isnull(warncap.max_accrual_per_year, COALESCE(sickpool.max_accrual_per_year,clientemployee.max_accrual_per_year,client.max_accrual_per_year,t2.max_accrual_per_year)) > 0 THEN
                                                                                                     iif(isnull(warncap.max_accrual_per_year, COALESCE(sickpool.max_accrual_per_year,clientemployee.max_accrual_per_year,client.max_accrual_per_year,t2.max_accrual_per_year)) >=
                                                                                                         isnull(warncap.balance_carry_over_cap, COALESCE(sickpool.balance_carry_over_cap,client.balance_carry_over_cap,t2.balance_carry_over_cap)),
                                                                                                                      isnull(warncap.balance_carry_over_cap, COALESCE(sickpool.balance_carry_over_cap,client.balance_carry_over_cap,t2.balance_carry_over_cap)),
                                                                                                     isnull(warncap.max_accrual_per_year, COALESCE(sickpool.max_accrual_per_year,clientemployee.max_accrual_per_year,client.max_accrual_per_year,t2.max_accrual_per_year)))
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >=
                                                                                                        isnull(warncap.balance_carry_over_cap, COALESCE(sickpool.balance_carry_over_cap,client.balance_carry_over_cap,t2.balance_carry_over_cap)) THEN
                                                                                                     isnull(warncap.balance_carry_over_cap, COALESCE(sickpool.balance_carry_over_cap,client.balance_carry_over_cap,t2.balance_carry_over_cap))
                                                                                                   ELSE
                                                                                                     (t1.total_sick_time_availble
                                                                                                      + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                                                 END), 0),
                       total_worked_hours = 0,
                       total_sick_time_availble = 0,
                       total_sick_time_taken = 0,
                       partial_hours = 0,
                       is_eligible = iif(((CASE
                                             WHEN pt.dg IS NULL
                                                  AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                               DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                             ELSE
                                               isnull(pt.dg, COALESCE(sickpool.rehired_days,client.rehired_days,t2.rehired_days) + 1)
                                           END > COALESCE(sickpool.rehired_days,client.rehired_days,t2.rehired_days))
                                          AND COALESCE(sickpool.is_carry_on_rehire,client.is_carry_on_rehire,t2.is_carry_on_rehire) = 1), 0, is_eligible),
                       num_worked_days = iif(((CASE
                                                 WHEN pt.dg IS NULL
                                                      AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                   DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                 ELSE
                                                   isnull(pt.dg, COALESCE(sickpool.rehired_days,client.rehired_days,t2.rehired_days) + 1)
                                               END > COALESCE(sickpool.rehired_days,client.rehired_days,t2.rehired_days))
                                              AND COALESCE(sickpool.is_carry_on_rehire,client.is_carry_on_rehire,t2.is_carry_on_rehire) = 1), 0, num_worked_days)
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data_Repair t1
                       INNER JOIN #tmp_sick_accrual_rule t2 ON t1.rule_id = t2.rule_id
                                                               AND t2.is_deleted = 0
                                                               AND t2.is_active = 1
															   AND t2.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (t1.Client_Id = sickpool.clientid AND sickpool.State=t1.work_state
																	 AND sickpool.city = COALESCE(t1.city, '')
                                                                     AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																	 AND sickpool.Record_type='Client_Sick_Pool')
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (t1.client_id = clientemployee.clientid AND clientemployee.State=t1.work_state
																	 AND clientemployee.city = COALESCE(t1.city, '')
				                                                     AND t1.eor_employee_id=clientemployee.eoremployeeid
                                                                     AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (t1.client_id = client.clientid AND client.State=t1.work_state
																	 AND client.city = COALESCE(t1.city, '')
                                                                     AND client.client_sick_time_rule_id IS NOT NULL
																	 AND client.Record_type='Client')
                       LEFT JOIN #tmp_client_cap warncap ON warncap.client_id = t1.client_id
                                                            AND warncap.rule_id = t1.rule_id
                       LEFT JOIN #tmp_for_rehiregapcheck AS pt ON pt.eor_employee_id = t1.eor_employee_id
                                                                  AND pt.client_id = t1.client_id
                                                                  AND pt.rule_id = t1.rule_id
                       LEFT JOIN #tmp_hist hist ON hist.client_id = t1.client_id
                                                   AND hist.eor_employee_id = t1.eor_employee_id
                                                   AND hist.rule_id = t1.rule_id
                                                   AND t2.is_deleted = 0
                                                   AND t1.is_deleted = 0;

                UPDATE sickproc
                SET    sickproc.Is_Eligible = 0
                FROM   CapsPay.Sick_Time_Accrual_Processed_Data_Repair AS sickproc
                       JOIN (SELECT DISTINCT
                                    sp.client_id,
                                    sp.eor_employee_id,
                                    sp.rule_id
                             FROM   CapsPay.Sick_Time_Accrual_Processed_Data_Repair sp
                             JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
                                                                 AND sr.is_deleted = 0
                                                                 AND sr.is_active = 1
																 AND sr.record_type='Standard'
				 LEFT JOIN #tmp_sick_accrual_rule sickpool ON  (sp.Client_Id = sickpool.clientid AND sickpool.State=sp.work_state
																	 AND sickpool.city = COALESCE(sp.city, '')
                                                                     AND sickpool.pool_sick_time_accrual_rule_id IS NOT NULL
																	 AND sickpool.Record_type='Client_Sick_Pool')
				 LEFT JOIN #tmp_sick_accrual_rule clientemployee ON  (sp.client_id = clientemployee.clientid AND clientemployee.State=sp.work_state
																	 AND clientemployee.city = COALESCE(sp.city, '')
				                                                     AND sp.eor_employee_id=clientemployee.eoremployeeid
                                                                     AND clientemployee.Client_Employee_Sick_Time_Accrual_Id IS NOT NULL
																	 AND clientemployee.Record_type='Client_Employee')
				 LEFT JOIN #tmp_sick_accrual_rule client ON  (sp.client_id = client.clientid AND client.State=sp.work_state
																	 AND client.city = COALESCE(sp.city, '')
                                                                     AND client.client_sick_time_rule_id IS NOT NULL
																	 AND client.Record_type='Client')
                             WHERE  NOT EXISTS (SELECT 1
                                                FROM   #tmp_for_rehiregapcheck ps
                                                WHERE  sp.eor_employee_id = ps.eor_employee_id
                                                       AND ps.rule_id = sp.rule_id)
                                    AND DATEDIFF(DAY, sp.last_worked_date, isnull(iif(YEAR(@P_End_Date) = YEAR(GETDATE()), GETDATE(), @P_End_Date), CONVERT(DATE, GETDATE()))) > COALESCE(sickpool.rehired_days,client.rehired_days,sr.rehired_days)
                                    AND COALESCE(sickpool.is_carry_on_rehire,client.is_carry_on_rehire,sr.is_carry_on_rehire) = 1) AS a ON a.client_id = sickproc.client_id
                                                                           AND a.eor_employee_id = sickproc.eor_employee_id
                                                                           AND a.rule_id = sickproc.rule_id
                WHERE  sickproc.is_eligible = 1;

                ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
                ---------------------------------------------------------------Pool Sick Time Start-------------------------------------------------------------------------------------------------------------------------------
                ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
                UPDATE t1
                SET    last_run_date = GETDATE(),
                       prev_year_sick_time_available = iif(t2.is_balance_carry_over = 1
                                                           AND t2.balance_carry_over_cap > 0
                                                           AND ((CASE
                                                                   WHEN pt.dg IS NULL
                                                                        AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                                     DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                                   ELSE
                                                                     isnull(pt.dg, t2.rehired_days + 1)
                                                                 END <= t2.rehired_days)
                                                                 OR t2.is_carry_on_rehire = 0), (CASE
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year
                                                                                                        AND t2.max_accrual_per_year > 0 THEN
                                                                                                     iif(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap,
                                                                                                     t2.max_accrual_per_year)
                                                                                                   WHEN (t1.total_sick_time_availble
                                                                                                         + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.balance_carry_over_cap
                                                                                                 THEN
                                                                                                     t2.balance_carry_over_cap
                                                                                                   ELSE
                                                                                                     (t1.total_sick_time_availble
                                                                                                      + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                                                 END), 0),
                       total_worked_hours = 0,
                       total_sick_time_availble = 0,
                       total_sick_time_taken = 0,
                       partial_hours = 0,
                       is_eligible = iif(((CASE
                                             WHEN pt.dg IS NULL
                                                  AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                               DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                             ELSE
                                               isnull(pt.dg, t2.rehired_days + 1)
                                           END > t2.rehired_days)
                                          AND t2.is_carry_on_rehire = 1), 0, is_eligible),
                       num_worked_days = iif(((CASE
                                                 WHEN pt.dg IS NULL
                                                      AND YEAR(hist.last_worked_date) = YEAR(GETDATE()) - 1 THEN
                                                   DATEDIFF(DAY, hist.last_worked_date, CONVERT(DATE, GETDATE()))
                                                 ELSE
                                                   isnull(pt.dg, t2.rehired_days + 1)
                                               END > t2.rehired_days)
                                              AND t2.is_carry_on_rehire = 1), 0, num_worked_days)
                FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair t1
                       INNER JOIN #tmp_sick_accrual_rule t2 ON t1.rule_id = t2.rule_id
                                                               AND t2.is_deleted = 0
                                                               AND t2.is_active = 1
                                                               AND ((t2.pool_sick_time_accrual_rule_id IS NOT NULL
                                                                     AND t2.client_sick_time_pool_id = t1.client_sick_time_pool_id)
                                                                     OR (t2.eoremployeeid IS NULL
                                                                         AND t2.clientid IS NULL))-- Standard sick rule
                       LEFT JOIN #tmp_for_rehiregapcheck_pool AS pt ON pt.eor_employee_id = t1.eor_employee_id
                                                                       AND pt.client_sick_time_pool_id = t1.client_sick_time_pool_id
                                                                       AND pt.rule_id = t1.rule_id
                       LEFT JOIN #tmp_hist_pool hist ON hist.client_sick_time_pool_id = t1.client_sick_time_pool_id
                                                        AND hist.eor_employee_id = t1.eor_employee_id
                                                        AND hist.rule_id = t1.rule_id
                                                        AND t2.is_deleted = 0
                                                        AND t1.is_deleted = 0;

                UPDATE sickproc
                SET    sickproc.Is_Eligible = 0
                FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair AS sickproc
                       JOIN (SELECT DISTINCT
                                    sp.client_sick_time_pool_id,
                                    sp.eor_employee_id,
                                    sp.rule_id
                             FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair sp
                             JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = sp.rule_id
                                                                 AND sr.is_deleted = 0
                                                                 AND sr.is_active = 1
                                                                 AND ((sr.pool_sick_time_accrual_rule_id IS NOT NULL
                                                                       AND sp.client_sick_time_pool_id = sr.client_sick_time_pool_id)
                                                                       OR (sr.eoremployeeid IS NULL
                                                                           AND sr.clientid IS NULL))-- Standard sick rule
                             WHERE  NOT EXISTS (SELECT 1
                                                FROM   #tmp_for_rehiregapcheck_pool ps
                                                WHERE  sp.eor_employee_id = ps.eor_employee_id
                                                       AND ps.rule_id = sp.rule_id)
                                    AND DATEDIFF(DAY, sp.last_worked_date, isnull(iif(YEAR(@P_End_Date) = YEAR(GETDATE()), GETDATE(), @P_End_Date), CONVERT(DATE, GETDATE()))) > sr.rehired_days
                                    AND sr.is_carry_on_rehire = 1) AS a ON a.client_sick_time_pool_id = sickproc.client_sick_time_pool_id
                                                                           AND a.eor_employee_id = sickproc.eor_employee_id
                                                                           AND a.rule_id = sickproc.rule_id
                WHERE  sickproc.is_eligible = 1;
            ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
            ---------------------------------------------------------------Pool Sick Time End---------------------------------------------------------------------------------------------------------------------------------
            ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
            END;

          INSERT INTO #tmp_tch_id
          SELECT DISTINCT
                 tch.timecard_header_id,
                 ps.invoice_group_id,
                 tch.is_sick_time_processed
          FROM   CapsPay.Tc_Timecard_Header tch
          JOIN   #tmp_paysheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                     AND ps.eor_employee_id = tch.eor_employee_id
          WHERE  tch.is_deleted = 0;

          SELECT     DISTINCT
                     empd.client_id,
                     empd.eor_employee_id,
                     empd.rule_id,
                     1 AS is_only_void
          INTO       #onliy_void_list
          FROM       #employee_work_days empd
          INNER JOIN #tmp_tch_id tch ON empd.timecard_header_id = tch.timecard_header_id
          WHERE      NOT EXISTS(SELECT     1
                                FROM       #employee_work_days iempd
                                INNER JOIN #tmp_tch_id itch ON iempd.timecard_header_id = itch.timecard_header_id
                                WHERE      empd.eor_employee_id = iempd.eor_employee_id
                                           AND empd.rule_id = iempd.rule_id
                                           AND empd.client_id = iempd.client_id
                                           AND iempd.is_negative_line = 0);

          SET @V_Prev_Data = CASE
                               WHEN EXISTS (SELECT 1
                                            FROM   #employee_work_days empd
                                            JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = empd.rule_id
                                            WHERE  empd.is_current_hours = 1
                                                   AND YEAR(work_start_date) < YEAR(isnull(@P_Start_Date, empd.pay_date))) THEN
                                 1
                               ELSE
                                 0
                             END;
          SET @V_Cur_Data = CASE
                              WHEN EXISTS (SELECT 1
                                           FROM   #employee_work_days empd
                                           JOIN   #tmp_sick_accrual_rule sr ON sr.rule_id = empd.rule_id
                                           WHERE  YEAR(empd.work_start_date) = YEAR(isnull(@P_Start_Date, empd.pay_date))
                                                  AND YEAR(isnull(@P_Start_Date, empd.pay_date)) >= 2014) THEN
                                1
                              ELSE
                                0
                            END;

          SELECT MIN(empd.work_start_date) AS minworkeddate,
                 MAX(empd.work_end_date) AS maxworkeddate
          INTO   #tmp_igpaydates
          FROM   #tmp_tch_id tc
          JOIN   #employee_work_days empd ON tc.timecard_header_id = empd.timecard_header_id
          WHERE  empd.work_start_date >= '01/01/2014'
		  AND YEAR(empd.work_end_date)<=YEAR(@P_End_Date)
		  AND empd.Pay_Date>=@P_Rerun_Start_Date AND empd.Pay_Date<=@P_Rerun_End_Date
                 AND EXISTS(SELECT 1                            FROM   #tmp_sick_accrual_rule sr
                            WHERE  sr.state = empd.work_state)

          DECLARE @minworkeddate DATE;
          DECLARE @maxworkeddate DATE;

          SELECT @minworkeddate = minworkeddate,
                 @maxworkeddate = maxworkeddate
          FROM   #tmp_igpaydates;

		  PRINT @minworkeddate
		  PRINT @maxworkeddate
          DECLARE @i INT = 1;
          DECLARE @prevyearscount INT=DATEDIFF(YEAR, @minworkeddate, @maxworkeddate)
          DECLARE @p INT=1;

          CREATE TABLE #tmpyear
            (
               curyear   INT,
               preyear   INT,
               iteration INT,
               prev_data BIT,
			   cst int
            );

          IF (@V_Prev_Data = 1
              AND @prevyearscount > 1)
            BEGIN
                WHILE(@p < @prevyearscount + 1)
                  BEGIN
                      INSERT #tmpyear
                      SELECT YEAR(DATEADD(YEAR, 1, @minworkeddate)),
                             YEAR(@minworkeddate),
                             1,
                             1,420;

                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing__data_repair_holly];

                      EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair_holly];

                      TRUNCATE TABLE #tmpyear;

                      SET @p=@p + 1;
                      SET @minworkeddate=DATEADD(YEAR, 1, @minworkeddate);
                  END

                TRUNCATE TABLE #tmpyear;

				IF(YEAR(@maxworkeddate)<=YEAR(@P_Rerun_End_Date))
				BEGIN
					INSERT #tmpyear
					SELECT YEAR(isnull(@P_Start_Date, @maxworkeddate)),
						   YEAR(isnull(@P_Start_Date, @minworkeddate)) - 1,
						   2,
						   1,421; --sending iteration as 2 by default as the data is of current year
					-- Load weekly data
					EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing__data_repair_holly];

					EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair_holly];
				END;				
            END
          ELSE IF (@V_Prev_Data = 1)
            BEGIN
                WHILE (@i <= CASE
                               WHEN @V_Prev_Data = 1
                                    AND @V_Cur_Data = 1 THEN
                                 2
                               ELSE
                                 1
                             END)
                  BEGIN
                      INSERT #tmpyear
                      SELECT YEAR(@maxworkeddate),
                             YEAR(@minworkeddate),
                             @i,
                             1,422;

                      -- Load weekly data
                      EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing__data_repair_holly];

                      EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair_holly];

                      TRUNCATE TABLE #tmpyear;
					  
                      SET @i = @i + 1;
                  END;
            END;
          ELSE
            BEGIN
                INSERT #tmpyear
                SELECT YEAR(@maxworkeddate),
                       YEAR(@minworkeddate),
                       2,
                       0,423; --sending iteration as 2 by default as the data is of current year
                -- Load weekly data
                EXECUTE [CapsPay].[usp_get_sick_time_data_for_weekly_processing__data_repair_holly];

                EXECUTE [CapsPay].[usp_sick_time_calculations_data_repair_holly];
            END;

          -- Make Weekly data as processed
          UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair
          SET    is_processed = 1
          WHERE  is_processed = 0
                 AND is_deleted = 0;

          -- Make TC as processed
          UPDATE tch
          SET    tch.Is_Sick_Time_Processed = 1
          FROM   CapsPay.Tc_Timecard_Header tch
                 JOIN #tmp_tch_id ptc ON ptc.timecard_header_id = tch.timecard_header_id
          WHERE  tch.is_deleted = 0;

          IF OBJECT_ID('tempdb..#tmp_Sick_Time_Accrual_Caps_Weekly_Data_Repair') IS NOT NULL
            DROP TABLE #tmp_Sick_Time_Accrual_Caps_Weekly_Data_Repair

          IF OBJECT_ID('tempdb..#employee_work_days') IS NOT NULL
            DROP TABLE #employee_work_days

          IF OBJECT_ID('tempdb..#first_work_date_empwd') IS NOT NULL
            DROP TABLE #first_work_date_empwd
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END; 