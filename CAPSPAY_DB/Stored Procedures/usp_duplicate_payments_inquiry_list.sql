SET Ansi_nulls ON

Go

SET Quoted_identifier ON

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
               pay_type_code          VARCHAR(50),
               work_start_date        DATE,
               occ_code               VARCHAR(100),
               tk1_val                VARCHAR(20),
               client_prod_job_num_id INT,
               lines                  VARCHAR(10)
            )

          INSERT INTO #dpk_pmt_keys
          SELECT *
          FROM   (SELECT     DISTINCT
                             Tcg.timecard_gross_id,
                             Tch.timecard_header_id,
                             Tcd.timecard_day_id,
                             Tch.eor_employee_id,
                             Proj.project_id,
                             Proj.client_id,
                             Tcg.pay_type_id,
                             CASE
                               WHEN Tcg.pay_type_code = 'STRAIGHT-TIME' THEN
                                 'REG'
                               WHEN tcg.pay_type_code = 'TIME-AND-ONE-HALF' THEN
                                 'REG'
                               WHEN Tcg.pay_type_code = 'OVERTIME' THEN
                                 'OREG'
                               ELSE
                                 Tcg.pay_type_code
                             END AS Pay_type_code,
                             isnull(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                             Sched_occ.occ_code,
                             Tcg.tk1_val,
                             COALESCE(Tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                             'gross' AS Lines
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                            AND Tcd.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                              AND Tcd.timecard_day_id = Tcg.timecard_day_id
                                                              AND Tcg.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                    AND Pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                        AND Proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                     AND Cl.is_deleted = 0
                  INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tcd.occupation_id, Tch.occupation_id)
                                                          AND Occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                         AND Sched_occ.is_deleted = 0
                  WHERE      Tch.is_deleted = 0
                             AND Pb.batch_type != 'Adjustment'
                             AND pb.batch_type != 'Reissue-Checks'
                             AND Cl.client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (isnull(Tcg.work_start_date, Tcd.g_date) BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (Proj.project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR Pb.batch_id = @P_Batch_Id)
                  UNION ALL
                  --HRC expenses and fringe lines for which timecard_day_id is null tcg
                  SELECT     DISTINCT
                             Tcg.timecard_gross_id,
                             Tch.timecard_header_id,
                             NULL AS Timecard_day_id,
                             Tch.eor_employee_id,
                             Proj.project_id,
                             Proj.client_id,
                             Tcg.pay_type_id,
                             CASE
                               WHEN Tcg.pay_type_code = 'STRAIGHT-TIME' THEN
                                 'REG'
                               WHEN tcg.pay_type_code = 'TIME-AND-ONE-HALF' THEN
                                 'REG'
                               WHEN Tcg.pay_type_code = 'OVERTIME' THEN
                                 'OREG'
                               ELSE
                                 Tcg.pay_type_code
                             END AS Pay_type_code,
                             Tcg.work_start_date AS Work_start_date,
                             Sched_occ.occ_code,
                             Tcg.tk1_val,
                             isnull(Tcg.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                             'gross' AS Lines
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                              AND Tcg.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                    AND Pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                        AND Proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                     AND Cl.is_deleted = 0
                  INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tch.occupation_id)
                                                          AND Occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                         AND Sched_occ.is_deleted = 0
                  WHERE      Tch.is_deleted = 0
                             AND Tcg.timecard_day_id IS NULL
                             AND Pb.batch_type != 'Adjustment'
                             AND pb.batch_type != 'Reissue-Checks'
                             AND Cl.client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (Tcg.work_start_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (Proj.project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR Pb.batch_id = @P_Batch_Id)
                  UNION ALL
                  SELECT     DISTINCT
                             Tce.timecard_expense_id,
                             Tch.timecard_header_id,
                             NULL,
                             Tch.eor_employee_id,
                             Proj.project_id,
                             Proj.client_id,
                             Tce.pay_type_id,
                             exp_def.expense_code,
                             Tce.expense_date,
                             Sched_occ.occ_code,
                             Tce.tk1_val,
                             isnull(Tce.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                             'expense' AS Lines
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Expense tce ON Tch.timecard_header_id = Tce.timecard_header_id
                                                       AND Tce.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                    AND Pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                        AND Proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                     AND Cl.is_deleted = 0
                  INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                          AND Occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                         AND Sched_occ.is_deleted = 0
                  INNER JOIN Capspay.As_Expense_Definition exp_def (Nolock) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                               AND exp_def.is_deleted = 0
                  WHERE      Tch.is_deleted = 0
                             AND Pb.batch_type != 'Adjustment'
                             AND pb.batch_type != 'Reissue-Checks'
                             AND isnull(Tch.timecard_type_id, 0) != 5
                             AND Cl.client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (Tce.expense_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (Proj.project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR Pb.batch_id = @P_Batch_Id)
                  UNION ALL
                  SELECT     DISTINCT
                             Tco.timecard_other_pay_id,
                             Tch.timecard_header_id,
                             NULL,
                             Tch.eor_employee_id,
                             Proj.project_id,
                             Proj.client_id,
                             Tco.pay_type_id,
                             other_pay_def.other_pay_code,
                             Tco.other_pay_date,
                             Sched_occ.occ_code,
                             Tco.tk1_val,
                             Tch.client_prod_job_num_id,
                             'otherpay' AS Lines
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Other_Pay tco ON Tch.timecard_header_id = Tco.timecard_header_id
                                                         AND Tco.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                    AND Pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                        AND Proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                     AND Cl.is_deleted = 0
                  INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                          AND Occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                         AND Sched_occ.is_deleted = 0
                  INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def (Nolock) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                       AND other_pay_def.is_deleted = 0
                  WHERE      Tch.is_deleted = 0
                             AND Pb.batch_type != 'Adjustment'
                             AND pb.batch_type != 'Reissue-Checks'
                             AND isnull(Tch.timecard_type_id, 0) != 5
                             AND Cl.client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (Tco.other_pay_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (Proj.project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR Pb.batch_id = @P_Batch_Id)) AS A;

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
               clientprojectjobnumber VARCHAR(50),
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
               clientprojectjobnumber VARCHAR(50),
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
          SELECT          DISTINCT
                          Emp_m.last_name AS Lastname,
                          Emp_m.first_name AS Firstname,
                          Emp_m.ssn AS Ssn,
                          Proj.proj_name AS Projectname,
                          Pb.batch_id AS Batchid,
                          isnull(Tcg.work_start_date, Tcd.g_date) AS Workstartdate,
                          concat(Sched_occ.occ_code, '-', Sched_occ.[description]) AS Performancetype,
                          Tcg.pay_type AS Paymenttype,
                          Tcg.tk1_val AS Costcode,
                          Cpjn.prod_job_num AS Clientprojectjobnumber,
                          Tcg.g_hours AS Payunits,
                          isnull(Tcg.pay_rate, Tcd.pay_rate) AS Payrate,
                          Tcg.g_gross AS Payamount,
                          Tcg.timecard_header_id AS Timecardheaderid,
                          iif(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS Isadjustment,
                          Pb.batch_status AS Batchstatus,
                          Tcg.timecard_gross_id,
                          NULL AS Totalcount,
                          '01-details' AS Detailtype
          FROM            #dpk_pmt_keys dpk
          INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Dpk.client_id
                                                  AND Cl.client_id = @P_Client_Id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Proj.client_id = Cl.client_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Pb.project_id = Proj.project_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                  AND Emp_m.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcd.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                           AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                           AND Tcg.is_deleted = 0
          INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tcd.occupation_id, Tch.occupation_id)
                                                       AND Occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                        AND Tcha.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Usr.security_user_id = Tcg.updated_by
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(Tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id, Tch.client_prod_job_num_id)
                                                                 AND Cpjn.is_deleted = 0
          WHERE           Tch.is_deleted = 0
                          AND Pb.batch_type != 'Adjustment'
                          AND pb.batch_type != 'Reissue-Checks'
                          AND isnull(Tcg.work_start_date, Tcd.g_date) = Dpk.work_start_date
                          AND Emp.eor_employee_id = Dpk.eor_employee_id
                          AND Dpk.lines = 'gross'
                          AND (@P_Show_All_Projects = 1
                                OR Proj.project_id = Dpk.project_id)
                          AND Tcg.timecard_gross_id != Dpk.timecard_gross_id
                          AND (@P_Is_Check_Payment_Type = 0
                                OR (isnull(Tcg.pay_type_id, '') = isnull(Dpk.pay_type_id, '')
                                    AND isnull(CASE
                                                 WHEN tcg.pay_type_code = 'STRAIGHT-TIME' THEN
                                                   'REG'
                                                 WHEN tcg.pay_type_code = 'TIME-AND-ONE-HALF' THEN
                                                   'REG'
                                                 WHEN Tcg.pay_type_code = 'OVERTIME' THEN
                                                   'OREG'
                                                 ELSE
                                                   tcg.pay_type_code
                                               END, '') = isnull(Dpk.pay_type_code, '')))
                          AND (@P_Is_Check_Costcode = 0
                                OR (COALESCE(Tcg.tk1_val, '') = COALESCE(Dpk.tk1_val, '')))
                          AND (@P_Is_Check_Cpjn = 0
                                OR (COALESCE(Tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id, Tch.client_prod_job_num_id, '') = COALESCE(Dpk.client_prod_job_num_id, '')))
                          AND (@P_Work_Start_Date_From IS NULL
                                OR isnull(Tcg.work_start_date, Tcd.g_date) BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                          AND (@P_Is_Check_Performance_Type = 0
                                OR isnull(Sched_occ.occ_code, '') = isnull(Dpk.occ_code, ''));

          --HRC expenses and fringe lines for which timecard_day_id is null tcg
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
          SELECT          DISTINCT
                          Emp_m.last_name AS Lastname,
                          Emp_m.first_name AS Firstname,
                          Emp_m.ssn AS Ssn,
                          Proj.proj_name AS Projectname,
                          Pb.batch_id AS Batchid,
                          Tcg.work_start_date AS Workstartdate,
                          concat(Sched_occ.occ_code, '-', Sched_occ.[description]) AS Performancetype,
                          Tcg.pay_type AS Paymenttype,
                          Tcg.tk1_val AS Costcode,
                          Cpjn.prod_job_num AS Clientprojectjobnumber,
                          Tcg.g_hours AS Payunits,
                          Tcg.pay_rate AS Payrate,
                          Tcg.g_gross AS Payamount,
                          Tcg.timecard_header_id AS Timecardheaderid,
                          iif(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS Isadjustment,
                          Pb.batch_status AS Batchstatus,
                          Tcg.timecard_gross_id,
                          NULL AS Totalcount,
                          '01-details' AS Detailtype
          FROM            #dpk_pmt_keys Dpk
          INNER JOIN      Capspay.Cl_Client Cl ON Cl.client_id = Dpk.client_id
                                                  AND Cl.client_id = @P_Client_Id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project Proj ON Proj.client_id = Cl.client_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch Pb ON Pb.project_id = Proj.project_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header Tch ON Tch.batch_id = Pb.batch_id
                                                            AND Tch.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee Emp ON Emp.eor_employee_id = Tch.eor_employee_id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master Emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                  AND Emp_m.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross Tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                           AND Tcg.is_deleted = 0
          INNER JOIN      Capspay.Em_Occupation Occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tch.occupation_id)
                                                       AND Occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                        AND Tcha.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User Usr ON Usr.security_user_id = Tcg.updated_by
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Cpjn ON Cpjn.client_prod_job_num_id = isnull(Tcg.client_prod_job_num_id, Tch.client_prod_job_num_id)
                                                                 AND Cpjn.is_deleted = 0
          WHERE           Tch.is_deleted = 0
                          AND Tcg.timecard_day_id IS NULL
                          AND Dpk.timecard_day_id IS NULL
                          AND Pb.batch_type != 'Adjustment'
                          AND pb.batch_type != 'Reissue-Checks'
                          AND Tcg.work_start_date = Dpk.work_start_date
                          AND Emp.eor_employee_id = Dpk.eor_employee_id
                          AND Dpk.lines = 'gross'
                          AND (@P_Show_All_Projects = 1
                                OR Proj.project_id = Dpk.project_id)
                          AND Tcg.timecard_gross_id != Dpk.timecard_gross_id
                          AND (@P_Is_Check_Payment_Type = 0
                                --OR isnull(Tcg.pay_type_id, '') = isnull(Dpk.pay_type_id, ''))
                                OR (isnull(Tcg.pay_type_id, '') = isnull(Dpk.pay_type_id, '')
                                    AND isnull(CASE
                                                 WHEN tcg.pay_type_code = 'STRAIGHT-TIME' THEN
                                                   'REG'
                                                 WHEN tcg.pay_type_code = 'TIME-AND-ONE-HALF' THEN
                                                   'REG'
                                                 WHEN Tcg.pay_type_code = 'OVERTIME' THEN
                                                   'OREG'
                                                 ELSE
                                                   tcg.pay_type_code
                                               END, '') = isnull(Dpk.pay_type_code, '')))
                          AND (@P_Is_Check_Costcode = 0
                                OR (COALESCE(Tcg.tk1_val, '') = COALESCE(Dpk.tk1_val, '')))
                          AND (@P_Is_Check_Cpjn = 0
                                OR (COALESCE(Tcg.client_prod_job_num_id, Tch.client_prod_job_num_id, '') = COALESCE(Dpk.client_prod_job_num_id, '')))
                          AND (@P_Work_Start_Date_From IS NULL
                                OR Tcg.work_start_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                          AND (@P_Is_Check_Performance_Type = 0
                                OR isnull(Sched_occ.occ_code, '') = isnull(Dpk.occ_code, ''));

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
          SELECT          DISTINCT
                          Emp_m.last_name AS Lastname,
                          Emp_m.first_name AS Firstname,
                          Emp_m.ssn AS Ssn,
                          Proj.proj_name AS Projectname,
                          Pb.batch_id AS Batchid,
                          Tce.expense_date AS Workstartdate,
                          concat(Sched_occ.occ_code, '-', Sched_occ.[description]) AS Performancetype,
                          Exp_def.am_pay_code AS Paymenttype,
                          Tce.tk1_val AS Costcode,
                          Cpjn.prod_job_num AS Clientprojectjobnumber,
                          Tce.expense_quantity AS Payunits,
                          Tce.expense_rate AS Payrate,
                          Tce.expense_amount AS Payamount,
                          Tce.timecard_header_id AS Timecardheaderid,
                          iif(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS Isadjustment,
                          Pb.batch_status AS Batchstatus,
                          Tce.timecard_expense_id,
                          NULL AS Totalcount,
                          '01-details' AS Detailtype
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                  AND Emp_m.is_deleted = 0
          INNER JOIN      Capspay.Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                    AND Tce.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj. client_id
          INNER JOIN      #dpk_pmt_keys dpk ON Cl.client_id = Dpk.client_id
          INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                       AND Occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          LEFT JOIN       Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                        AND Tcha.is_deleted = 0
          LEFT JOIN       Capspay.Sys_Security_User usr ON Usr.security_user_id = Tce.updated_by
          INNER JOIN      Capspay.As_Expense_Definition exp_def ON Exp_def.expense_definition_id = Tce.expense_definition_id
                                                                   AND Exp_def.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = isnull(Tce.client_prod_job_num_id, Tch.client_prod_job_num_id)
                                                                 AND Cpjn.is_deleted = 0
          WHERE           Tch.is_deleted = 0
                          AND Pb.batch_type != 'Adjustment'
                          AND pb.batch_type != 'Reissue-Checks'
                          AND isnull(Tch.timecard_type_id, 0) != 5
                          AND Tce.expense_date = Dpk.work_start_date
                          AND Emp.eor_employee_id = Dpk.eor_employee_id
                          AND Dpk.lines = 'expense'
                          AND (@P_Show_All_Projects = 1
                                OR isnull(Proj.project_id, '') = isnull(Dpk.project_id, ''))
                          AND Tce.timecard_expense_id != Dpk.timecard_gross_id
                          AND (@P_Is_Check_Payment_Type = 0
                                -- OR isnull(Tce.pay_type_id, '') = isnull(Dpk.pay_type_id, '')
                                OR (isnull(Tce.pay_type_id, '') = isnull(Dpk.pay_type_id, '')
                                    AND isnull(exp_def.expense_code, '') = isnull(Dpk.pay_type_code, '')))
                          AND (@P_Is_Check_Costcode = 0
                                OR (COALESCE(Tce.tk1_val, '') = COALESCE(Dpk.tk1_val, '')))
                          AND (@P_Is_Check_Cpjn = 0
                                OR (isnull(Tce.client_prod_job_num_id, '') = COALESCE(Dpk.client_prod_job_num_id, '')))
                          AND (@P_Work_Start_Date_From IS NULL
                                OR Tce.expense_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                          AND (@P_Is_Check_Performance_Type = 0
                                OR isnull(Sched_occ.occ_code, '') = isnull(Dpk.occ_code, ''));

          --Other Pay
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
          SELECT          DISTINCT
                          Emp_m.last_name AS Lastname,
                          Emp_m.first_name AS Firstname,
                          Emp_m.ssn AS Ssn,
                          Proj.proj_name AS Projectname,
                          Pb.batch_id AS Batchid,
                          Tco.other_pay_date AS Workstartdate,
                          concat(Sched_occ.occ_code, '-', Sched_occ.[description]) AS Performancetype,
                          Exp_def.am_pay_code AS Paymenttype,
                          Tco.tk1_val AS Costcode,
                          Cpjn.prod_job_num AS Clientprojectjobnumber,
                          Tco.other_pay_quantity AS Payunits,
                          Tco.other_pay_rate AS Payrate,
                          Tco.other_pay_total_gross AS Payamount,
                          Tch.timecard_header_id AS Timecardheaderid,
                          iif(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS Isadjustment,
                          Pb.batch_status AS Batchstatus,
                          Tco.timecard_other_pay_id,
                          NULL AS Totalcount,
                          '01-details' AS Detailtype
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id
                                                         AND Emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                  AND Emp_m.is_deleted = 0
          INNER JOIN      Capspay.Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                      AND Tco.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj. client_id
                                                  AND Cl.is_deleted = 0
          INNER JOIN      #dpk_pmt_keys dpk ON Cl.client_id = Dpk.client_id
          INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                       AND Occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                      AND Sched_occ.is_deleted = 0
          LEFT JOIN       Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                        AND Tcha.is_deleted = 0
          LEFT JOIN       Capspay.Sys_Security_User usr ON Usr.security_user_id = Tco.updated_by
          INNER JOIN      Capspay.As_Other_Pay_Definition exp_def ON Exp_def.other_pay_definition_id = Tco.other_pay_definition_id
                                                                     AND Exp_def.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = Tch.client_prod_job_num_id
                                                                 AND Cpjn.is_deleted = 0
          WHERE           Tch.is_deleted = 0
                          AND Pb.batch_type != 'Adjustment'
                          AND pb.batch_type != 'Reissue-Checks'
                          AND isnull(Tch.timecard_type_id, 0) != 5
                          AND Tco.other_pay_date = Dpk.work_start_date
                          AND Emp.eor_employee_id = Dpk.eor_employee_id
                          AND Dpk.lines = 'otherpay'
                          AND (@P_Show_All_Projects = 1
                                OR isnull(Proj.project_id, '') = isnull(Dpk.project_id, ''))
                          AND Tco.timecard_other_pay_id != Dpk.timecard_gross_id
                          AND (@P_Is_Check_Payment_Type = 0
                                --OR isnull(Tco.pay_type_id, '') = isnull(Dpk.pay_type_id, '')
                                OR (isnull(Tco.pay_type_id, '') = isnull(Dpk.pay_type_id, '')
                                    AND isnull(exp_def.other_pay_code, '') = isnull(Dpk.pay_type_code, '')))
                          AND (@P_Is_Check_Costcode = 0
                                OR (COALESCE(Tco.tk1_val, '') = COALESCE(Dpk.tk1_val, '')))
                          AND (@P_Is_Check_Cpjn = 0
                                OR (isnull(Tch.client_prod_job_num_id, '') = COALESCE(Dpk.client_prod_job_num_id, '')))
                          AND (@P_Work_Start_Date_From IS NULL
                                OR Tco.other_pay_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                          AND (@P_Is_Check_Performance_Type = 0
                                OR isnull(Sched_occ.occ_code, '') = isnull(Dpk.occ_code, ''));

          --Results Insert
          SET @Sql = 'INSERT INTO #tmp_results SELECT * FROM #tmp_pre_results WHERE 1 = 1'
                     + isnull(@P_Filter, ' and 2=2 ') + 'ORDER BY '
                     + isnull(@P_Order_By, ' 1 ') + ' OFFSET '
                     + CONVERT(VARCHAR, @P_Offset)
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
