DROP PROCEDURE [CapsPay].[usp_duplicate_payments_inquiry_list]

Go

CREATE PROCEDURE [CapsPay].[usp_duplicate_payments_inquiry_list] (@P_Client_Id                 INT,
                                                                  @P_Project_Id                INT,
                                                                  @P_Batch_Id                  BIGINT,
                                                                  @P_Is_Check_Payment_Type     INT,
                                                                  @P_Show_All_Batches          BIT,
                                                                  @P_Is_Check_Performance_Type BIT,
                                                                  @P_Is_Check_Costcode         BIT,
                                                                  @P_Is_Check_Cpjn             BIT,
                                                                  @P_Show_All_Projects         BIT,
                                                                  @P_Work_Start_Date_From      DATE,
                                                                  @P_Work_Start_Date_To        DATE,
                                                                  @P_Filter                    VARCHAR(250),
                                                                  @P_Order_By                  VARCHAR(100),
                                                                  @P_Offset                    SMALLINT,
                                                                  @P_Pagelimit                 SMALLINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF OBJECT_ID('tempdb..#dpk_pmt_keys') IS NOT NULL
        DROP TABLE #dpk_pmt_keys

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      BEGIN Try
          DECLARE @Sql NVARCHAR(4000);

          CREATE TABLE #dpk_pmt_keys
            (
               id                     INT IDENTITY PRIMARY KEY,
               timecard_gross_id      BIGINT,
               timecard_header_id     BIGINT,
               timecard_day_id        BIGINT,
               eor_employee_id        INT,
               project_id             INT,
               client_id              INT,
               pay_type_id            SMALLINT,
               pay_type               VARCHAR(50),
               work_start_date        DATE,
               occ_code               VARCHAR(100),
               tk1_val                VARCHAR(20),
               client_prod_job_num_id INT,
               lines                  VARCHAR(10)
            )

          INSERT INTO #dpk_pmt_keys
          SELECT *
          FROM   (SELECT     DISTINCT
                             tcg.timecard_gross_id,
                             tch.timecard_header_id,
                             tcd.timecard_day_id,
                             emp.eor_employee_id,
                             proj.project_id,
                             proj.client_id,
                             tcg.pay_type_id,
                             tcg.pay_type,
                             ISNULL(tcg.work_start_date,tcd.g_date) AS work_start_date,
                             sched_occ.occ_code,
                             tcg.tk1_val,
                             tcd.client_prod_job_num_id,
                             'gross' AS lines
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                              AND tcd.timecard_day_id = tcg.timecard_day_id
                                                              AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                     AND proj_emp.is_deleted = 0
                  INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                           AND cl_emp.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ISNULL(tch.eor_employee_id,cl_emp.Eor_Employee_Id)
                                                            AND emp.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                     AND emp_m.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                        AND proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                     AND cl.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                         AND sched_occ.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND pb.batch_type != 'Adjustment'
                             AND cl.client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (ISNULL(tcg.work_start_date,tcd.g_date) BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (proj.project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR pb.batch_id = @P_Batch_Id)
                  UNION ALL
                  SELECT     DISTINCT
                             tce.timecard_expense_id,
                             tch.timecard_header_id,
                             NULL,
                             emp.eor_employee_id,
                             proj.project_id,
                             proj.client_id,
                             exp_def.expense_definition_id,
                             exp_def.am_pay_code,
                             tce.expense_date,
                             sched_occ.occ_code,
                             tce.tk1_val,
                             tce.client_prod_job_num_id,
                             'expense' AS lines
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Expense tce ON tch.timecard_header_id = tce.timecard_header_id
                                                       AND tce.is_deleted = 0
                  INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                     AND proj_emp.is_deleted = 0
                  INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                           AND cl_emp.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ISNULL(tch.eor_employee_id,cl_emp.Eor_Employee_Id)
                                                            AND emp.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                     AND emp_m.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                        AND proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                     AND cl.is_deleted = 0
			   INNER JOIN CapsPay.em_occupation occ ON occ.occupation_id=tch.occupation_id
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                         AND sched_occ.is_deleted = 0
                  INNER JOIN Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                      AND exp_def.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND pb.batch_type != 'Adjustment'
                             AND ISNULL(tch.timecard_type_id,0) != 5
                             AND cl.client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (tce.expense_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (proj.project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR pb.batch_id = @P_Batch_Id)) AS a;

          CREATE INDEX Ix_#dpk_pmt_keys
            ON #dpk_pmt_keys(client_id, work_start_date, eor_employee_id, project_id, pay_type_id, client_prod_job_num_id, tk1_val, occ_code, timecard_gross_id)
            Include(Timecard_header_id, Timecard_day_id)

          CREATE TABLE #tmp_pre_results
            (
               lastname               VARCHAR(50),
               firstname              VARCHAR(50),
               ssn                    VARCHAR(10),
               projectname            VARCHAR(45),
               batchid                BIGINT,
               workstartdate          DATE,
               performancetype        VARCHAR(500),
               paymenttype            VARCHAR(20),
               costcode               VARCHAR(20),
               clientprojectjobnumber INT,
               payunits               DECIMAL(9, 2),
               payrate                DECIMAL(16, 6),
               payamount              DECIMAL(20, 6),
               timecardheaderid       BIGINT,
               isadjustment           BIT,
               batchstatus            VARCHAR(100),
               timecard_gross_id      BIGINT,
               totalcount             BIGINT,
               detailtype             VARCHAR(10)
            )

          CREATE TABLE #tmp_results
            (
               id                     INT IDENTITY,
               lastname               VARCHAR(50),
               firstname              VARCHAR(50),
               ssn                    VARCHAR(10),
               projectname            VARCHAR(45),
               batchid                BIGINT,
               workstartdate          DATE,
               performancetype        VARCHAR(500),
               paymenttype            VARCHAR(20),
               costcode               VARCHAR(20),
               clientprojectjobnumber INT,
               payunits               DECIMAL(9, 2),
               payrate                DECIMAL(16, 6),
               payamount              DECIMAL(20, 6),
               timecardheaderid       BIGINT,
               isadjustment           BIT,
               batchstatus            VARCHAR(100),
               timecard_gross_id      BIGINT,
               totalcount             BIGINT,
               detailtype             VARCHAR(10)
            )

          INSERT INTO #tmp_pre_results
                      (lastname,
                       firstname,
                       ssn,
                       projectname,
                       batchid,
                       workstartdate,
                       performancetype,
                       paymenttype,
                       costcode,
                       clientprojectjobnumber,
                       payunits,
                       payrate,
                       payamount,
                       timecardheaderid,
                       isadjustment,
                       batchstatus,
                       timecard_gross_id,
                       totalcount,
                       detailtype)
          SELECT     DISTINCT
                     emp_m.last_name AS lastName,
                     emp_m.first_name AS firstName,
                     emp_m.ssn AS ssn,
                     proj.proj_name AS projectName,
                     pb.batch_id AS batchId,
                     ISNULL(tcg.work_start_date,tcd.g_date) AS workStartDate,
                     concat(sched_occ.occ_code, '-', sched_occ.[description]) AS performanceType,
                     tcg.pay_type AS paymentType,
                     tcg.tk1_val AS costCode,
                     isnull(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id) AS clientProjectJobNumber,
                     tcg.g_hours AS payUnits,
                     ISNULL(tcg.Pay_Rate,tcd.Pay_Rate) AS payRate,
                     tcg.g_gross AS payAmount,
                     tcg.timecard_header_id AS timecardHeaderId,
                     iif(tcha.timecard_header_adjustment_id IS NOT NULL, 1, 0) AS isAdjustment,
                     pb.batch_status AS batchStatus,
                     tcg.timecard_gross_id,
                     NULL AS totalCount,
                     '01-details' AS detailType
          FROM       #dpk_pmt_keys dpk
		
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = dpk.client_id
                                          AND cl.client_id = @P_Client_Id
          INNER JOIN Capspay.Cl_Project proj ON proj.client_id = cl.client_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.project_id = proj.project_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                    AND tcd.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                      AND tcg.timecard_day_id = tcd.timecard_day_id
                                                      AND tcg.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ISNULL(tch.eor_employee_id,cl_emp.Eor_Employee_Id)
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                 AND sched_occ.is_deleted = 0
          LEFT OUTER JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          LEFT OUTER JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = tcg.updated_by
          WHERE      tch.is_deleted = 0
                     AND pb.batch_type != 'Adjustment'
                     AND ISNULL(tcg.work_start_date,tcd.g_date) = dpk.work_start_date
                     AND emp.eor_employee_id = dpk.eor_employee_id
                     AND dpk.lines = 'gross'
                     AND (@P_Show_All_Projects = 1
                           OR proj.project_id = dpk.project_id)
                     AND tcg.timecard_gross_id != dpk.timecard_gross_id
                     AND (@P_Is_Check_Payment_Type = 0
                           OR isnull(tcg.pay_type_id, '') = isnull(dpk.pay_type_id, '')
                         --OR a.paymenttype = dpk.pay_type
                         )
                     AND (@P_Is_Check_Costcode = 0
                           OR (COALESCE(tcg.tk1_val, '') = COALESCE(dpk.tk1_val, '')))
                     AND (@P_Is_Check_Cpjn = 0
                           OR (COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, '') = COALESCE(dpk.client_prod_job_num_id, '')))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR ISNULL(tcg.work_start_date,tcd.g_date) BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                     AND (@P_Is_Check_Performance_Type = 0
                           OR isnull(sched_occ.occ_code, '') = isnull(dpk.occ_code, ''));

          INSERT INTO #tmp_pre_results
                      (lastname,
                       firstname,
                       ssn,
                       projectname,
                       batchid,
                       workstartdate,
                       performancetype,
                       paymenttype,
                       costcode,
                       clientprojectjobnumber,
                       payunits,
                       payrate,
                       payamount,
                       timecardheaderid,
                       isadjustment,
                       batchstatus,
                       timecard_gross_id,
                       totalcount,
                       detailtype)
          SELECT     DISTINCT
                     emp_m.last_name AS lastName,
                     emp_m.first_name AS firstName,
                     emp_m.ssn AS ssn,
                     proj.proj_name AS projectName,
                     pb.batch_id AS batchId,
                     tce.expense_date AS workStartDate,
                     concat(sched_occ.occ_code, '-', sched_occ.[description]) AS performanceType,
                     exp_def.am_pay_code AS paymentType,
                     tce.tk1_val AS costCode,
                     tce.client_prod_job_num_id AS clientProjectJobNumber,
                     tce.expense_quantity AS payUnits,
                     tce.expense_rate AS payRate,
                     tce.expense_amount AS payAmount,
                     tce.timecard_header_id AS timecardHeaderId,
                     iif(tcha.timecard_header_adjustment_id IS NOT NULL, 1, 0) AS isAdjustment,
                     pb.batch_status AS batchStatus,
                     tce.timecard_expense_id,
                     NULL AS totalCount,
                     '01-details' AS detailType
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                               AND tce.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ISNULL(tch.eor_employee_id,cl_emp.Eor_Employee_Id)
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj. client_id
          INNER JOIN #dpk_pmt_keys dpk ON cl.client_id = dpk.client_id
		INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id=tch.Occupation_Id AND occ.Is_Deleted=0
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                 AND sched_occ.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = tce.updated_by
          INNER JOIN Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                              AND exp_def.is_deleted = 0
          WHERE      tch.is_deleted = 0
                     AND pb.batch_type != 'Adjustment'
                     AND ISNULL(tch.timecard_type_id,0) != 5
                     AND tce.expense_date = dpk.work_start_date
                     AND emp.eor_employee_id = dpk.eor_employee_id
                     AND dpk.lines = 'expense'
                     AND (@P_Show_All_Projects = 1
                           OR isnull(proj.project_id, '') = isnull(dpk.project_id, ''))
                     AND tce.timecard_expense_id != dpk.timecard_gross_id
                     AND (@P_Is_Check_Payment_Type = 0
                           OR isnull(exp_def.expense_definition_id, '') = isnull(dpk.pay_type_id, '')
                         --OR a.paymenttype = dpk.pay_type
                         )
                     AND (@P_Is_Check_Costcode = 0
                           OR (COALESCE(tce.tk1_val, '') = COALESCE(dpk.tk1_val, '')))
                     AND (@P_Is_Check_Cpjn = 0
                           OR (isnull(tce.client_prod_job_num_id, '') = COALESCE(dpk.client_prod_job_num_id, '')))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR tce.expense_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                     AND (@P_Is_Check_Performance_Type = 0
                           OR isnull(sched_occ.occ_code, '') = isnull(dpk.occ_code, ''));

          --SELECT TOP 0 *
          --INTO   #tmp_results
          --FROM   #tmp_pre_results;
          --ALTER TABLE #tmp_results
          --  ADD id INT IDENTITY;
          --Results Insert
          SET @Sql = 'INSERT INTO #tmp_results SELECT * FROM #tmp_pre_results WHERE 1 = 1'
                     + ISNULL(@P_Filter,' and 2=2 ') + 'ORDER BY ' + ISNULL(@P_Order_By,' 1 ')
                     + ' OFFSET ' + CONVERT(VARCHAR, @P_Offset)
                     + ' ROWS FETCH NEXT '
                     + CONVERT(VARCHAR, @P_Pagelimit)
                     + ' ROWS ONLY'

          EXECUTE sp_executesql
            @Sql;

          --Total Records Insert
          SET @Sql =
          'INSERT INTO #tmp_results SELECT '''' AS lastName, '''' AS firstName, '''' AS ssn, NULL AS projectName, 
	   NULL AS batchId, NULL AS workStartDate, '''' AS performanceType, NULL AS paymentType, NULL AS costCode, NULL AS clientProjectJobNumber, NULL AS payUnits, NULL AS payRate, 
	   NULL AS payAmount, NULL AS timecardHeaderId, 0 AS isAdjustment, NULL AS batchStatus, null, COUNT(*) AS totalCount, ''02-Totals'' AS detailType FROM #tmp_pre_results WHERE 1 = 1'
          + @P_Filter;

          --PRINT @Sql
          EXECUTE sp_executesql
            @Sql;

          SELECT *
          FROM   #tmp_results
          ORDER  BY
            id
      END Try

      BEGIN Catch
          THROW;
      END Catch

      IF OBJECT_ID('tempdb..#dpk_pmt_keys') IS NOT NULL
        DROP TABLE #dpk_pmt_keys

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results
  END

Go 
