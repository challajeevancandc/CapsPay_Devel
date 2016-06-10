SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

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
               Id                     INT IDENTITY PRIMARY KEY,
               Timecard_gross_id      BIGINT,
               Timecard_header_id     BIGINT,
               Timecard_day_id        BIGINT,
               Eor_employee_id        INT,
               Project_id             INT,
               Client_id              INT,
               Pay_type_id            SMALLINT,
               Work_start_date        DATE,
               Occ_code               VARCHAR(100),
               Tk1_val                VARCHAR(20),
               Client_prod_job_num_id VARCHAR(50),
               Lines                  VARCHAR(10)
            )

          INSERT INTO #dpk_pmt_keys
          SELECT *
          FROM   (SELECT     DISTINCT
                             Tcg.Timecard_gross_id,
                             Tch.Timecard_header_id,
                             Tcd.Timecard_day_id,
                             Tch.Eor_employee_id,
                             Proj.Project_id,
                             Proj.Client_id,
                             Tcg.Pay_type_id,
                             isnull(Tcg.Work_start_date, Tcd.G_date) AS Work_start_date,
                             Sched_occ.Occ_code,
                             Tcg.Tk1_val,
                             COALESCE(Tcg.Client_prod_job_num_id, Tcd.Client_prod_job_num_id, Tch.Client_prod_job_num_id) AS Client_prod_job_num_id,
                             'gross' AS Lines
                  FROM       Capspay.Tc_timecard_header tch
                  INNER JOIN Capspay.Tc_timecard_day tcd ON Tcd.Timecard_header_id = Tch.Timecard_header_id
                                                            AND Tcd.Is_deleted = 0
                  INNER JOIN Capspay.Tc_timecard_gross tcg ON Tch.Timecard_header_id = Tcg.Timecard_header_id
                                                              AND Tcd.Timecard_day_id = Tcg.Timecard_day_id
                                                              AND Tcg.Is_deleted = 0
                  INNER JOIN Capspay.Pa_batch pb ON Pb.Batch_id = Tch.Batch_id
                                                    AND Pb.Is_deleted = 0
                  INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                        AND Proj.Is_deleted = 0
                  INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                     AND Cl.Is_deleted = 0
                  INNER JOIN Capspay.Em_occupation occ ON Occ.Occupation_id = COALESCE(Tcg.Occupation_id, Tcd.Occupation_id, Tch.Occupation_id)
                                                          AND Occ.Is_deleted = 0
                  INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                         AND Sched_occ.Is_deleted = 0
                  WHERE      Tch.Is_deleted = 0
                             AND Pb.Batch_type != 'Adjustment'
                             AND Cl.Client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (isnull(Tcg.Work_start_date, Tcd.G_date) BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (Proj.Project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR Pb.Batch_id = @P_Batch_Id)
                  UNION ALL
                  --HRC expenses and fringe lines for which timecard_day_id is null tcg
                  SELECT     DISTINCT
                             Tcg.Timecard_gross_id,
                             Tch.Timecard_header_id,
                             NULL AS Timecard_day_id,
                             Tch.Eor_employee_id,
                             Proj.Project_id,
                             Proj.Client_id,
                             Tcg.Pay_type_id,
                             Tcg.Work_start_date AS Work_start_date,
                             Sched_occ.Occ_code,
                             Tcg.Tk1_val,
                             isnull(Tcg.Client_prod_job_num_id, Tch.Client_prod_job_num_id) AS Client_prod_job_num_id,
                             'gross' AS Lines
                  FROM       Capspay.Tc_timecard_header tch
                  INNER JOIN Capspay.Tc_timecard_gross tcg ON Tch.Timecard_header_id = Tcg.Timecard_header_id
                                                              AND Tcg.Is_deleted = 0
                  INNER JOIN Capspay.Pa_batch pb ON Pb.Batch_id = Tch.Batch_id
                                                    AND Pb.Is_deleted = 0
                  INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                        AND Proj.Is_deleted = 0
                  INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                     AND Cl.Is_deleted = 0
                  INNER JOIN Capspay.Em_occupation occ ON Occ.Occupation_id = COALESCE(Tcg.Occupation_id, Tch.Occupation_id)
                                                          AND Occ.Is_deleted = 0
                  INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                         AND Sched_occ.Is_deleted = 0
                  WHERE      Tch.Is_deleted = 0
                             AND Tcg.Timecard_day_id IS NULL
                             AND Pb.Batch_type != 'Adjustment'
                             AND Cl.Client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (Tcg.Work_start_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (Proj.Project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR Pb.Batch_id = @P_Batch_Id)
                  UNION ALL
                  SELECT     DISTINCT
                             Tce.Timecard_expense_id,
                             Tch.Timecard_header_id,
                             NULL,
                             Tch.Eor_employee_id,
                             Proj.Project_id,
                             Proj.Client_id,
                             Tce.Pay_type_id,
                             Tce.Expense_date,
                             Sched_occ.Occ_code,
                             Tce.Tk1_val,
                             isnull(Tce.Client_prod_job_num_id, Tch.Client_prod_job_num_id) AS Client_prod_job_num_id,
                             'expense' AS Lines
                  FROM       Capspay.Tc_timecard_header tch
                  INNER JOIN Capspay.Tc_expense tce ON Tch.Timecard_header_id = Tce.Timecard_header_id
                                                       AND Tce.Is_deleted = 0
                  INNER JOIN Capspay.Pa_batch pb ON Pb.Batch_id = Tch.Batch_id
                                                    AND Pb.Is_deleted = 0
                  INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                        AND Proj.Is_deleted = 0
                  INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                     AND Cl.Is_deleted = 0
                  INNER JOIN Capspay.Em_occupation occ ON Occ.Occupation_id = Tch.Occupation_id
                                                          AND Occ.Is_deleted = 0
                  INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                         AND Sched_occ.Is_deleted = 0
                  WHERE      Tch.Is_deleted = 0
                             AND Pb.Batch_type != 'Adjustment'
                             AND isnull(Tch.Timecard_type_id, 0) != 5
                             AND Cl.Client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (Tce.Expense_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (Proj.Project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR Pb.Batch_id = @P_Batch_Id)
                  UNION ALL
                  SELECT     DISTINCT
                             Tco.Timecard_other_pay_id,
                             Tch.Timecard_header_id,
                             NULL,
                             Tch.Eor_employee_id,
                             Proj.Project_id,
                             Proj.Client_id,
                             Tco.Pay_type_id,
                             Tco.Other_pay_date,
                             Sched_occ.Occ_code,
                             Tco.Tk1_val,
                             Tch.Client_prod_job_num_id,
                             'otherpay' AS Lines
                  FROM       Capspay.Tc_timecard_header tch
                  INNER JOIN Capspay.Tc_other_pay tco ON Tch.Timecard_header_id = Tco.Timecard_header_id
                                                         AND Tco.Is_deleted = 0
                  INNER JOIN Capspay.Pa_batch pb ON Pb.Batch_id = Tch.Batch_id
                                                    AND Pb.Is_deleted = 0
                  INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                        AND Proj.Is_deleted = 0
                  INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                     AND Cl.Is_deleted = 0
                  INNER JOIN Capspay.Em_occupation occ ON Occ.Occupation_id = Tch.Occupation_id
                                                          AND Occ.Is_deleted = 0
                  INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                         AND Sched_occ.Is_deleted = 0
                  WHERE      Tch.Is_deleted = 0
                             AND Pb.Batch_type != 'Adjustment'
                             AND isnull(Tch.Timecard_type_id, 0) != 5
                             AND Cl.Client_id = @P_Client_Id
                             AND (@P_Work_Start_Date_From IS NULL
                                   OR (Tco.Other_pay_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                             AND (@P_Show_All_Projects = 1
                                   OR (Proj.Project_id = @P_Project_Id))
                             AND (@P_Show_All_Batches = 1
                                   OR Pb.Batch_id = @P_Batch_Id)) AS A;

          CREATE INDEX Ix_#dpk_pmt_keys
            ON #dpk_pmt_keys(Client_id, Work_start_date, Eor_employee_id, Project_id, Pay_type_id, Client_prod_job_num_id, Tk1_val, Occ_code, Timecard_gross_id)
            Include(Timecard_header_id, Timecard_day_id)

          CREATE TABLE #tmp_pre_results
            (
               Lastname               VARCHAR(50),
               Firstname              VARCHAR(50),
               Ssn                    VARCHAR(10),
               Projectname            VARCHAR(45),
               Batchid                BIGINT,
               Workstartdate          DATE,
               Performancetype        VARCHAR(500),
               Paymenttype            VARCHAR(20),
               Costcode               VARCHAR(20),
               Clientprojectjobnumber VARCHAR(50),
               Payunits               DECIMAL(9, 2),
               Payrate                DECIMAL(16, 6),
               Payamount              DECIMAL(20, 6),
               Timecardheaderid       BIGINT,
               Isadjustment           BIT,
               Batchstatus            VARCHAR(100),
               Timecard_gross_id      BIGINT,
               Totalcount             BIGINT,
               Detailtype             VARCHAR(10)
            )

          CREATE TABLE #tmp_results
            (
               Id                     INT IDENTITY,
               Lastname               VARCHAR(50),
               Firstname              VARCHAR(50),
               Ssn                    VARCHAR(10),
               Projectname            VARCHAR(45),
               Batchid                BIGINT,
               Workstartdate          DATE,
               Performancetype        VARCHAR(500),
               Paymenttype            VARCHAR(20),
               Costcode               VARCHAR(20),
               Clientprojectjobnumber VARCHAR(50),
               Payunits               DECIMAL(9, 2),
               Payrate                DECIMAL(16, 6),
               Payamount              DECIMAL(20, 6),
               Timecardheaderid       BIGINT,
               Isadjustment           BIT,
               Batchstatus            VARCHAR(100),
               Timecard_gross_id      BIGINT,
               Totalcount             BIGINT,
               Detailtype             VARCHAR(10)
            )

          INSERT INTO #tmp_pre_results
                      (Lastname,
                       Firstname,
                       Ssn,
                       Projectname,
                       Batchid,
                       Workstartdate,
                       Performancetype,
                       Paymenttype,
                       Costcode,
                       Clientprojectjobnumber,
                       Payunits,
                       Payrate,
                       Payamount,
                       Timecardheaderid,
                       Isadjustment,
                       Batchstatus,
                       Timecard_gross_id,
                       Totalcount,
                       Detailtype)
          SELECT          DISTINCT
                          Emp_m.Last_name AS Lastname,
                          Emp_m.First_name AS Firstname,
                          Emp_m.Ssn AS Ssn,
                          Proj.Proj_name AS Projectname,
                          Pb.Batch_id AS Batchid,
                          isnull(Tcg.Work_start_date, Tcd.G_date) AS Workstartdate,
                          concat(Sched_occ.Occ_code, '-', Sched_occ.[description]) AS Performancetype,
                          Tcg.Pay_type AS Paymenttype,
                          Tcg.Tk1_val AS Costcode,
					 Cpjn.Prod_job_num AS Clientprojectjobnumber,
                          Tcg.G_hours AS Payunits,
                          isnull(Tcg.Pay_rate, Tcd.Pay_rate) AS Payrate,
                          Tcg.G_gross AS Payamount,
                          Tcg.Timecard_header_id AS Timecardheaderid,
                          iif(Tcha.Timecard_header_adjustment_id IS NOT NULL, 1, 0) AS Isadjustment,
                          Pb.Batch_status AS Batchstatus,
                          Tcg.Timecard_gross_id,
                          NULL AS Totalcount,
                          '01-details' AS Detailtype
          FROM            #dpk_pmt_keys dpk
          INNER JOIN      Capspay.Cl_client cl ON Cl.Client_id = Dpk.Client_id
                                                  AND Cl.Client_id = @P_Client_Id
                                                  AND Cl.Is_deleted = 0
          INNER JOIN      Capspay.Cl_project proj ON Proj.Client_id = Cl.Client_id
                                                     AND Proj.Is_deleted = 0
          INNER JOIN      Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                 AND Pb.Is_deleted = 0
          INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                            AND Tch.Is_deleted = 0
          INNER JOIN      Capspay.Tc_timecard_day tcd ON Tcd.Timecard_header_id = Tch.Timecard_header_id
                                                         AND Tcd.Is_deleted = 0
          INNER JOIN      Capspay.Tc_timecard_gross tcg ON Tcg.Timecard_header_id = Tch.Timecard_header_id
                                                           AND Tcg.Timecard_day_id = Tcd.Timecard_day_id
                                                           AND Tcg.Is_deleted = 0
          INNER JOIN      Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Tch.Eor_employee_id
                                                         AND Emp.Is_deleted = 0
          INNER JOIN      Capspay.Eo_eor_employee_master emp_m ON Emp_m.Eor_employee_master_id = Emp.Eor_employee_master_id
                                                                  AND Emp_m.Is_deleted = 0
          INNER JOIN      Capspay.Em_occupation occ ON Occ.Occupation_id = COALESCE(Tcg.Occupation_id, Tcd.Occupation_id, Tch.Occupation_id)
                                                       AND Occ.Is_deleted = 0
          INNER JOIN      Capspay.Hg_schedule_occupation sched_occ ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                      AND Sched_occ.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_adjustment_id = Tch.Timecard_header_id
                                                                        AND Tcha.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_security_user usr ON Usr.Security_user_id = Tcg.Updated_by
          LEFT OUTER JOIN Capspay.Cl_client_prod_job_num cpjn ON Cpjn.Client_prod_job_num_id = COALESCE(Tcg.Client_prod_job_num_id,Tcd.Client_prod_job_num_id,Tch.Client_prod_job_num_id) AND Cpjn.Is_deleted=0
          WHERE           Tch.Is_deleted = 0
                          AND Pb.Batch_type != 'Adjustment'
                          AND isnull(Tcg.Work_start_date, Tcd.G_date) = Dpk.Work_start_date
                          AND Emp.Eor_employee_id = Dpk.Eor_employee_id
                          AND Dpk.Lines = 'gross'
                          AND (@P_Show_All_Projects = 1
                                OR Proj.Project_id = Dpk.Project_id)
                          AND Tcg.Timecard_gross_id != Dpk.Timecard_gross_id
                          AND (@P_Is_Check_Payment_Type = 0
                                OR isnull(Tcg.Pay_type_id, '') = isnull(Dpk.Pay_type_id, ''))
                          AND (@P_Is_Check_Costcode = 0
                                OR (COALESCE(Tcg.Tk1_val, '') = COALESCE(Dpk.Tk1_val, '')))
                          AND (@P_Is_Check_Cpjn = 0
                                OR (COALESCE(Tcg.Client_prod_job_num_id, Tcd.Client_prod_job_num_id, Tch.Client_prod_job_num_id, '') = COALESCE(Dpk.Client_prod_job_num_id, '')))
                          AND (@P_Work_Start_Date_From IS NULL
                                OR isnull(Tcg.Work_start_date, Tcd.G_date) BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                          AND (@P_Is_Check_Performance_Type = 0
                                OR isnull(Sched_occ.Occ_code, '') = isnull(Dpk.Occ_code, ''));

          --HRC expenses and fringe lines for which timecard_day_id is null tcg
          INSERT INTO #tmp_pre_results
                      (Lastname,
                       Firstname,
                       Ssn,
                       Projectname,
                       Batchid,
                       Workstartdate,
                       Performancetype,
                       Paymenttype,
                       Costcode,
                       Clientprojectjobnumber,
                       Payunits,
                       Payrate,
                       Payamount,
                       Timecardheaderid,
                       Isadjustment,
                       Batchstatus,
                       Timecard_gross_id,
                       Totalcount,
                       Detailtype)
          SELECT          DISTINCT
                          Emp_m.Last_name AS Lastname,
                          Emp_m.First_name AS Firstname,
                          Emp_m.Ssn AS Ssn,
                          Proj.Proj_name AS Projectname,
                          Pb.Batch_id AS Batchid,
                          Tcg.Work_start_date AS Workstartdate,
                          concat(Sched_occ.Occ_code, '-', Sched_occ.[description]) AS Performancetype,
                          Tcg.Pay_type AS Paymenttype,
                          Tcg.Tk1_val AS Costcode,
					 Cpjn.Prod_job_num AS Clientprojectjobnumber,
                          Tcg.G_hours AS Payunits,
                          Tcg.Pay_rate AS Payrate,
                          Tcg.G_gross AS Payamount,
                          Tcg.Timecard_header_id AS Timecardheaderid,
                          Iif(Tcha.Timecard_header_adjustment_id IS NOT NULL, 1, 0) AS Isadjustment,
                          Pb.Batch_status AS Batchstatus,
                          Tcg.Timecard_gross_id,
                          NULL AS Totalcount,
                          '01-details' AS Detailtype
          FROM            #dpk_pmt_keys Dpk
          INNER JOIN      Capspay.Cl_client Cl ON Cl.Client_id = Dpk.Client_id
                                                  AND Cl.Client_id = @P_Client_Id
                                                  AND Cl.Is_deleted = 0
          INNER JOIN      Capspay.Cl_project Proj ON Proj.Client_id = Cl.Client_id
                                                     AND Proj.Is_deleted = 0
          INNER JOIN      Capspay.Pa_batch Pb ON Pb.Project_id = Proj.Project_id
                                                 AND Pb.Is_deleted = 0
          INNER JOIN      Capspay.Tc_timecard_header Tch ON Tch.Batch_id = Pb.Batch_id
                                                            AND Tch.Is_deleted = 0
          INNER JOIN      Capspay.Tc_timecard_gross Tcg ON Tcg.Timecard_header_id = Tch.Timecard_header_id
                                                           AND Tcg.Is_deleted = 0
          INNER JOIN      Capspay.Eo_eor_employee Emp ON Emp.Eor_employee_id = Tch.Eor_employee_id
                                                         AND Emp.Is_deleted = 0
          INNER JOIN      Capspay.Eo_eor_employee_master Emp_m ON Emp_m.Eor_employee_master_id = Emp.Eor_employee_master_id
                                                                  AND Emp_m.Is_deleted = 0
          INNER JOIN      Capspay.Em_occupation Occ ON Occ.Occupation_id = COALESCE(Tcg.Occupation_id, Tch.Occupation_id)
                                                       AND Occ.Is_deleted = 0
          INNER JOIN      Capspay.Hg_schedule_occupation Sched_occ ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                      AND Sched_occ.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_timecard_header_adjustment Tcha ON Tcha.Timecard_header_adjustment_id = Tch.Timecard_header_id
                                                                        AND Tcha.Is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_security_user Usr ON Usr.Security_user_id = Tcg.Updated_by
		LEFT OUTER JOIN Capspay.Cl_client_prod_job_num Cpjn ON Cpjn.Client_prod_job_num_id = Isnull(Tcg.Client_prod_job_num_id,Tch.Client_prod_job_num_id) AND Cpjn.Is_deleted=0
          WHERE           Tch.Is_deleted = 0
                          AND Tcg.Timecard_day_id IS NULL
                          AND Dpk.Timecard_day_id IS NULL
                          AND Pb.Batch_type != 'Adjustment'
                          AND Tcg.Work_start_date = Dpk.Work_start_date
                          AND Emp.Eor_employee_id = Dpk.Eor_employee_id
                          AND Dpk.Lines = 'gross'
                          AND (@P_Show_All_Projects = 1
                                OR Proj.Project_id = Dpk.Project_id)
                          AND Tcg.Timecard_gross_id != Dpk.Timecard_gross_id
                          AND (@P_Is_Check_Payment_Type = 0
                                OR Isnull(Tcg.Pay_type_id, '') = Isnull(Dpk.Pay_type_id, ''))
                          AND (@P_Is_Check_Costcode = 0
                                OR (COALESCE(Tcg.Tk1_val, '') = COALESCE(Dpk.Tk1_val, '')))
                          AND (@P_Is_Check_Cpjn = 0
                                OR (COALESCE(Tcg.Client_prod_job_num_id, Tch.Client_prod_job_num_id, '') = COALESCE(Dpk.Client_prod_job_num_id, '')))
                          AND (@P_Work_Start_Date_From IS NULL
                                OR Tcg.Work_start_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                          AND (@P_Is_Check_Performance_Type = 0
                                OR Isnull(Sched_occ.Occ_code, '') = Isnull(Dpk.Occ_code, ''));

          INSERT INTO #tmp_pre_results
                      (Lastname,
                       Firstname,
                       Ssn,
                       Projectname,
                       Batchid,
                       Workstartdate,
                       Performancetype,
                       Paymenttype,
                       Costcode,
                       Clientprojectjobnumber,
                       Payunits,
                       Payrate,
                       Payamount,
                       Timecardheaderid,
                       Isadjustment,
                       Batchstatus,
                       Timecard_gross_id,
                       Totalcount,
                       Detailtype)
          SELECT     DISTINCT
                     Emp_m.Last_name AS Lastname,
                     Emp_m.First_name AS Firstname,
                     Emp_m.Ssn AS Ssn,
                     Proj.Proj_name AS Projectname,
                     Pb.Batch_id AS Batchid,
                     Tce.Expense_date AS Workstartdate,
                     concat(Sched_occ.Occ_code, '-', Sched_occ.[description]) AS Performancetype,
                     Exp_def.Am_pay_code AS Paymenttype,
                     Tce.Tk1_val AS Costcode,
                     Cpjn.Prod_job_num AS Clientprojectjobnumber,
                     Tce.Expense_quantity AS Payunits,
                     Tce.Expense_rate AS Payrate,
                     Tce.Expense_amount AS Payamount,
                     Tce.Timecard_header_id AS Timecardheaderid,
                     iif(Tcha.Timecard_header_adjustment_id IS NOT NULL, 1, 0) AS Isadjustment,
                     Pb.Batch_status AS Batchstatus,
                     Tce.Timecard_expense_id,
                     NULL AS Totalcount,
                     '01-details' AS Detailtype
          FROM       Capspay.Tc_timecard_header tch
          INNER JOIN Capspay.Tc_expense tce ON Tce.Timecard_header_id = Tch.Timecard_header_id
                                               AND Tce.Is_deleted = 0
          INNER JOIN Capspay.Pa_batch pb ON Pb.Batch_id = Tch.Batch_id
                                            AND Pb.Is_deleted = 0
          INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                AND Proj.Is_deleted = 0
          INNER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Tch.Eor_employee_id
          INNER JOIN Capspay.Eo_eor_employee_master emp_m ON Emp_m.Eor_employee_master_id = Emp.Eor_employee_master_id
                                                             AND Emp_m.Is_deleted = 0
          INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj. Client_id
          INNER JOIN #dpk_pmt_keys dpk ON Cl.Client_id = Dpk.Client_id
          INNER JOIN Capspay.Em_occupation occ ON Occ.Occupation_id = Tch.Occupation_id
                                                  AND Occ.Is_deleted = 0
          INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                 AND Sched_occ.Is_deleted = 0
          LEFT JOIN  Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_adjustment_id = Tch.Timecard_header_id
                                                                   AND Tcha.Is_deleted = 0
          LEFT JOIN  Capspay.Sys_security_user usr ON Usr.Security_user_id = Tce.Updated_by
          INNER JOIN Capspay.As_expense_definition exp_def ON Exp_def.Expense_definition_id = Tce.Expense_definition_id
                                                              AND Exp_def.Is_deleted = 0
		LEFT OUTER JOIN Capspay.Cl_client_prod_job_num cpjn ON Cpjn.Client_prod_job_num_id = isnull(Tce.Client_prod_job_num_id,Tch.Client_prod_job_num_id) AND Cpjn.Is_deleted=0
          WHERE      Tch.Is_deleted = 0
                     AND Pb.Batch_type != 'Adjustment'
                     AND isnull(Tch.Timecard_type_id, 0) != 5
                     AND Tce.Expense_date = Dpk.Work_start_date
                     AND Emp.Eor_employee_id = Dpk.Eor_employee_id
                     AND Dpk.Lines = 'expense'
                     AND (@P_Show_All_Projects = 1
                           OR isnull(Proj.Project_id, '') = isnull(Dpk.Project_id, ''))
                     AND Tce.Timecard_expense_id != Dpk.Timecard_gross_id
                     AND (@P_Is_Check_Payment_Type = 0
                           OR isnull(Tce.Pay_type_id, '') = isnull(Dpk.Pay_type_id, '')
                         --OR a.paymenttype = dpk.pay_type
                         )
                     AND (@P_Is_Check_Costcode = 0
                           OR (COALESCE(Tce.Tk1_val, '') = COALESCE(Dpk.Tk1_val, '')))
                     AND (@P_Is_Check_Cpjn = 0
                           OR (isnull(Tce.Client_prod_job_num_id, '') = COALESCE(Dpk.Client_prod_job_num_id, '')))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR Tce.Expense_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                     AND (@P_Is_Check_Performance_Type = 0
                           OR isnull(Sched_occ.Occ_code, '') = isnull(Dpk.Occ_code, ''));

          --Other Pay
          INSERT INTO #tmp_pre_results
                      (Lastname,
                       Firstname,
                       Ssn,
                       Projectname,
                       Batchid,
                       Workstartdate,
                       Performancetype,
                       Paymenttype,
                       Costcode,
                       Clientprojectjobnumber,
                       Payunits,
                       Payrate,
                       Payamount,
                       Timecardheaderid,
                       Isadjustment,
                       Batchstatus,
                       Timecard_gross_id,
                       Totalcount,
                       Detailtype)
          SELECT     DISTINCT
                     Emp_m.Last_name AS Lastname,
                     Emp_m.First_name AS Firstname,
                     Emp_m.Ssn AS Ssn,
                     Proj.Proj_name AS Projectname,
                     Pb.Batch_id AS Batchid,
                     Tco.Other_pay_date AS Workstartdate,
                     concat(Sched_occ.Occ_code, '-', Sched_occ.[description]) AS Performancetype,
                     Exp_def.Am_pay_code AS Paymenttype,
                     Tco.Tk1_val AS Costcode,
                     Cpjn.Prod_job_num AS Clientprojectjobnumber,
                     Tco.Other_pay_quantity AS Payunits,
                     Tco.Other_pay_rate AS Payrate,
                     Tco.Other_pay_total_gross AS Payamount,
                     Tch.Timecard_header_id AS Timecardheaderid,
                     iif(Tcha.Timecard_header_adjustment_id IS NOT NULL, 1, 0) AS Isadjustment,
                     Pb.Batch_status AS Batchstatus,
                     Tco.Timecard_other_pay_id,
                     NULL AS Totalcount,
                     '01-details' AS Detailtype
          FROM       Capspay.Tc_timecard_header tch
          INNER JOIN Capspay.Tc_other_pay tco ON Tco.Timecard_header_id = Tch.Timecard_header_id
                                                 AND Tco.Is_deleted = 0
          INNER JOIN Capspay.Pa_batch pb ON Pb.Batch_id = Tch.Batch_id
                                            AND Pb.Is_deleted = 0
          INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                AND Proj.Is_deleted = 0
          INNER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_id = Tch.Eor_employee_id
                                                    AND Emp.Is_deleted = 0
          INNER JOIN Capspay.Eo_eor_employee_master emp_m ON Emp_m.Eor_employee_master_id = Emp.Eor_employee_master_id
                                                             AND Emp_m.Is_deleted = 0
          INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj. Client_id
                                             AND Cl.Is_deleted = 0
          INNER JOIN #dpk_pmt_keys dpk ON Cl.Client_id = Dpk.Client_id
          INNER JOIN Capspay.Em_occupation occ ON Occ.Occupation_id = Tch.Occupation_id
                                                  AND Occ.Is_deleted = 0
          INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                 AND Sched_occ.Is_deleted = 0
          LEFT JOIN  Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_adjustment_id = Tch.Timecard_header_id
                                                                   AND Tcha.Is_deleted = 0
          LEFT JOIN  Capspay.Sys_security_user usr ON Usr.Security_user_id = Tco.Updated_by
          INNER JOIN Capspay.As_other_pay_definition exp_def ON Exp_def.Other_pay_definition_id = Tco.Other_pay_definition_id
                                                                AND Exp_def.Is_deleted = 0
	     LEFT OUTER JOIN Capspay.Cl_client_prod_job_num cpjn ON Cpjn.Client_prod_job_num_id = Tch.Client_prod_job_num_id AND Cpjn.Is_deleted=0
          WHERE      Tch.Is_deleted = 0
                     AND Pb.Batch_type != 'Adjustment'
                     AND isnull(Tch.Timecard_type_id, 0) != 5
                     AND Tco.Other_pay_date = Dpk.Work_start_date
                     AND Emp.Eor_employee_id = Dpk.Eor_employee_id
                     AND Dpk.Lines = 'otherpay'
                     AND (@P_Show_All_Projects = 1
                           OR isnull(Proj.Project_id, '') = isnull(Dpk.Project_id, ''))
                     AND Tco.Timecard_other_pay_id != Dpk.Timecard_gross_id
                     AND (@P_Is_Check_Payment_Type = 0
                           OR isnull(Tco.Pay_type_id, '') = isnull(Dpk.Pay_type_id, '')
                         --OR a.paymenttype = dpk.pay_type
                         )
                     AND (@P_Is_Check_Costcode = 0
                           OR (COALESCE(Tco.Tk1_val, '') = COALESCE(Dpk.Tk1_val, '')))
                     AND (@P_Is_Check_Cpjn = 0
                           OR (isnull(Tch.Client_prod_job_num_id, '') = COALESCE(Dpk.Client_prod_job_num_id, '')))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR Tco.Other_pay_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To)
                     AND (@P_Is_Check_Performance_Type = 0
                           OR isnull(Sched_occ.Occ_code, '') = isnull(Dpk.Occ_code, ''));

          --Results Insert
          SET @Sql = 'INSERT INTO #tmp_results SELECT * FROM #tmp_pre_results WHERE 1 = 1'
                     + isnull(@P_Filter, ' and 2=2 ') + 'ORDER BY '
                     + isnull(@P_Order_By, ' 1 ') + ' OFFSET '
                     + CONVERT(VARCHAR, @P_Offset)
                     + ' ROWS FETCH NEXT '
                     + CONVERT(VARCHAR, @P_Pagelimit)
                     + ' ROWS ONLY'

          EXECUTE Sp_executesql
            @Sql;

          --Total Records Insert
          SET @Sql =
          'INSERT INTO #tmp_results SELECT '''' AS lastName, '''' AS firstName, '''' AS ssn, NULL AS projectName, 
	   NULL AS batchId, NULL AS workStartDate, '''' AS performanceType, NULL AS paymentType, NULL AS costCode, NULL AS clientProjectJobNumber, NULL AS payUnits, NULL AS payRate, 
	   NULL AS payAmount, NULL AS timecardHeaderId, 0 AS isAdjustment, NULL AS batchStatus, null, COUNT(*) AS totalCount, ''02-Totals'' AS detailType FROM #tmp_pre_results WHERE 1 = 1'
          + @P_Filter;

          --PRINT @Sql
          EXECUTE Sp_executesql
            @Sql;

          SELECT *
          FROM   #tmp_results
          ORDER  BY
            Id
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

