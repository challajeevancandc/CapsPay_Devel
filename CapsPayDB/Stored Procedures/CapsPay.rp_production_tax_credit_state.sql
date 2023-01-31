SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_production_tax_credit_state] @P_Res_State          VARCHAR(50),
                                                           @P_Work_State         VARCHAR(50),
                                                           @P_Office             TINYINT,
                                                           @P_Client_Ids         VARCHAR(MAX),
                                                           @P_Project_Ids        VARCHAR(MAX),
                                                           @P_Job_Numbers        VARCHAR(MAX),
                                                           @P_Invoice_Group_From BIGINT,
                                                           @P_Invoice_Group_To   BIGINT,
                                                           @P_Invoice_From       BIGINT,
                                                           @P_Invoice_To         BIGINT,
                                                           @P_Batch_From         BIGINT,
                                                           @P_Batch_To           BIGINT,
                                                           @P_Invoice_Date_From  DATE,
                                                           @P_Invoice_Date_To    DATE,
                                                           @P_Check_Date_From    DATE,
                                                           @P_Check_Date_To      DATE,
                                                           @P_Work_Date_From     DATE,
                                                           @P_Work_Date_To       DATE,
                                                           @P_Eor                TINYINT,
                                                           @P_User_Id            INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- Development
      DECLARE @V_Office_Id VARCHAR(8000)
      DECLARE @V_Sql NVARCHAR(Max);
	  DROP TABLE IF EXISTS #tmp_client_id
      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql
		DROP TABLE IF EXISTS #tmp_project_id
      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql
		DROP TABLE IF EXISTS #tmp_job_numbers
      CREATE TABLE #tmp_job_numbers
        (
           job_number VARCHAR(15)
        )

      SET @V_Sql='INSERT INTO #tmp_job_numbers Select '
                 + REPLACE(@P_Job_Numbers, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Ids = NULL
            SET @P_Project_Ids = NULL
            SET @P_Job_Numbers = NULL
            SET @P_Invoice_Group_From = NULL
            SET @P_Invoice_Group_To = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = 80515
            SET @P_Batch_To = 80515
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Eor = '1'
            SET @P_User_Id = 1799
        END

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      --
      --  Variables 
      --
      SET @V_Office_Id = (SELECT office_id
                          FROM   Capspay.Ax_Office
                          WHERE  office_id = @P_Office
                                 AND is_deleted = 0)
		DROP TABLE IF EXISTS #tmptax
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #fragg

      IF OBJECT_ID('tempdb..#FRAgg2') IS NOT NULL
        DROP TABLE #fragg2

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice

      IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross

      IF OBJECT_ID('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpbatchfees

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch

      IF OBJECT_ID('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmptcdef

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpWorkedStates') IS NOT NULL
        DROP TABLE #tmpworkedstates

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpkeys
        (
           idinvoice             BIGINT,
           idbatch               BIGINT,
           idclient_prod_job_num BIGINT,
           idunionlocal          BIGINT,
           idscheduleoccupation  BIGINT,
           job_desc              VARCHAR(255),
           idtimecard_header     BIGINT,
           idproject_employee    BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(20),
           payee                 VARCHAR(255),
           address_1             VARCHAR(50),
           address_2             VARCHAR(50),
           city                  VARCHAR(50),
           state                 VARCHAR(2),
           zip                   VARCHAR(10),
           country               VARCHAR(2),
           ideor_loan_out_corp   BIGINT
        )

      CREATE TABLE #tmptcdef
        (
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           idscheduleoccupation  BIGINT
        )

      CREATE TABLE #tmpbilling
        (
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           idunionlocal          BIGINT,
           idscheduleoccupation  BIGINT,
           billing_state         VARCHAR(1000),
           tax_fica              DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_medi              DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_fui               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_sui               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_other             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_wcomp             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_phw               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_vac               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_handling          DECIMAL(18, 2) DEFAULT '0.00' NOT NULL
        )

      CREATE TABLE #fragg
        (
           idclient           BIGINT,
           client_name        VARCHAR(100),
           am_customer_num    VARCHAR(50),
           aggregate_by       VARCHAR(50),
           aggregate_by_value VARCHAR(100),
           proj_name          VARCHAR(8000),
           job_number         VARCHAR(8000)
        )

      --  ---------------------------
      --  Grab the keys
      --  ---------------------------
      INSERT #tmpkeys
      SELECT DISTINCT
             idinvoice,
             idbatch,
             idclient_prod_job_num,
             idunionlocal,
             idscheduleoccupation,
             job_desc,
             idtimecard_header,
             idproject_employee,
             ideor_employee,
             ssn,
             payee,
             address_1,
             address_2,
             city,
             [state],
             zip,
             country,
             ideor_loan_out_corp
      FROM   (SELECT     Inv.invoice_id AS Idinvoice,
                         tch.batch_id AS Idbatch,
                         isnull(cpjn.client_prod_job_num_id, 0) AS Idclient_prod_job_num,
                         COALESCE(tcg.union_local_id, tch.union_local_id, 0) AS Idunionlocal,
                         isnull(tcg.schedule_occupation_id, 0) AS Idscheduleoccupation,
                         isnull(sched_occ.description, 0) AS Job_desc,
                         tcg.timecard_header_id AS Idtimecard_header,
                         NULL AS Idproject_employee,
                         tch.eor_employee_id AS Ideor_employee,
                         ps.ssn AS Ssn,
                         (isnull(CONVERT(VARCHAR, eor_master.last_name + ', '), '')) + isnull(CONVERT(VARCHAR, eor_master.first_name), '') + (
                         isnull(CONVERT(VARCHAR, ' ' + eor_master.middle_initial), ''))
                         AS Payee
                                ,
                         Emp_addr.addr_line_1 AS Address_1,
                         Emp_addr.addr_line_2 AS Address_2,
                         Emp_addr.city AS City,
                         Emp_addr.state AS State,
                         Emp_addr.zip AS Zip,
                         Emp_addr.country AS Country,
                         ps.eor_loan_out_corp_id AS Ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = Inv.invoice_group_id
                                                   AND Inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = pb.batch_id
                                                           AND Tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = Proj.project_id
                                                    AND proj.is_deleted = 0
                                                    AND (@P_Project_Ids IS NULL
                                                          OR proj.project_id IN (@P_Project_Ids))
              INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
                                                 AND (@P_Client_Ids IS NULL
                                                       OR cl.client_id IN (@P_Client_Ids))
              INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = Tch.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON eor.eor_employee_id = ps.eor_employee_id
                                                        AND eor.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master eor_master ON eor_master.eor_employee_master_id = eor.eor_employee_master_id
                                                                      AND eor_master.is_deleted = 0
              INNER JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_id = emp_addr.eor_employee_id
                                                                     AND emp_addr.is_latest = 1
                                                                     AND emp_addr.addr_type = 'P'
                                                                     AND emp_addr.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0) = cpjn.client_prod_job_num_id
                                                                AND cpjn.is_deleted = 0
              INNER JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              WHERE      (ig.eor_id = @P_Eor
                          AND (@P_Invoice_Group_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_To))
                          AND (@P_Invoice_From IS NULL
                                OR (Inv.invoice_num >= @P_Invoice_From
                                    AND Inv.invoice_num <= @P_Invoice_To))
                          AND (@V_Office_Id IS NULL
                                OR (pb.office_id = @V_Office_Id))
                          AND (@P_Client_Ids IS NULL
                                OR (cl.client_id IN (SELECT client_id
                                                     FROM   #tmp_client_id)))
                          AND (@P_Project_Ids IS NULL
                                OR (Proj.project_id IN (SELECT project_id
                                                        FROM   #tmp_project_id)))
                          AND (@P_Job_Numbers IS NULL
                                OR (Proj.job_number IN (SELECT job_number
                                                        FROM   #tmp_job_numbers)))
                          AND (@P_Batch_From IS NULL
                                OR (pb.batch_id >= @P_Batch_From
                                    AND pb.batch_id <= @P_Batch_To))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Check_Date_From IS NULL
                                OR (ig.pay_date >= @P_Check_Date_From
                                    AND ig.pay_date <= @P_Check_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (tcg.work_start_date <= @P_Work_Date_From
                                    AND tcg.work_start_date >= @P_Work_Date_To))
                          AND (@P_Work_State IS NULL
                                OR (tcg.work_state = @P_Work_State))
                          AND (@P_Res_State IS NULL
                                OR (Emp_addr.state = @P_Res_State))
                          AND (ig.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_From IS NOT NULL
                                     AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                     OR (@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                     OR (@P_Batch_From IS NOT NULL
                                         AND @P_Batch_From = @P_Batch_To)))
                          AND ig.is_deleted = 0)
              UNION ALL
              SELECT     Inv.invoice_id AS Idinvoice,
                         tch.batch_id AS Idbatch,
                         isnull(cpjn.client_prod_job_num_id, 0) AS Idclient_prod_job_num,
                         COALESCE(tch.union_local_id, 0) AS Idunionlocal,
                         isnull(tcg.schedule_occupation_id, 0) AS Idscheduleoccupation,
                         isnull(sched_occ.description, 0) AS Job_desc,
                         tcg.timecard_header_id AS Idtimecard_header,
                         NULL AS Idproject_employee,
                         tch.eor_employee_id AS Ideor_employee,
                         ps.ssn AS Ssn,
                         (isnull(CONVERT(VARCHAR, eor_master.last_name + ', '), '')) + isnull(CONVERT(VARCHAR, eor_master.first_name), '') + (
                         isnull(CONVERT(VARCHAR, ' ' + eor_master.middle_initial), ''))
                         AS Payee
                         ,
                         Emp_addr.addr_line_1 AS Address_1,
                         Emp_addr.addr_line_2 AS Address_2,
                         Emp_addr.city AS City,
                         Emp_addr.state AS State,
                         Emp_addr.zip AS Zip,
                         Emp_addr.country AS Country,
                         ps.eor_loan_out_corp_id AS Ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = Inv.invoice_group_id
                                                   AND Inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = pb.batch_id
                                                           AND Tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = Proj.project_id
                                                    AND proj.is_deleted = 0
                                                    AND (@P_Project_Ids IS NULL
                                                          OR proj.project_id IN (@P_Project_Ids))
              INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
                                                 AND (@P_Client_Ids IS NULL
                                                       OR cl.client_id IN (@P_Client_Ids))
              INNER JOIN CapsPay.tc_expense tcg ON tcg.timecard_header_id = Tch.timecard_header_id
                                                   AND tcg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON eor.eor_employee_id = ps.eor_employee_id
                                                        AND eor.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master eor_master ON eor_master.eor_employee_master_id = eor.eor_employee_master_id
                                                                      AND eor_master.is_deleted = 0
              INNER JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_id = emp_addr.eor_employee_id
                                                                     AND emp_addr.is_latest = 1
                                                                     AND emp_addr.addr_type = 'P'
                                                                     AND emp_addr.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0) = cpjn.client_prod_job_num_id
                                                                AND cpjn.is_deleted = 0
              INNER JOIN  Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                      AND occ.is_deleted = 0
              INNER JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                     AND sched_occ.is_deleted = 0
              WHERE      (ig.eor_id = @P_Eor
                          AND (@P_Invoice_Group_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_To))
                          AND (@P_Invoice_From IS NULL
                                OR (Inv.invoice_num >= @P_Invoice_From
                                    AND Inv.invoice_num <= @P_Invoice_To))
                          AND (@V_Office_Id IS NULL
                                OR (pb.office_id = @V_Office_Id))
                          AND (@P_Client_Ids IS NULL
                                OR (cl.client_id IN (SELECT client_id
                                                     FROM   #tmp_client_id)))
                          AND (@P_Project_Ids IS NULL
                                OR (Proj.project_id IN (SELECT project_id
                                                        FROM   #tmp_project_id)))
                          AND (@P_Job_Numbers IS NULL
                                OR (Proj.job_number IN (SELECT job_number
                                                        FROM   #tmp_job_numbers)))
                          AND (@P_Batch_From IS NULL
                                OR (pb.batch_id >= @P_Batch_From
                                    AND pb.batch_id <= @P_Batch_To))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Check_Date_From IS NULL
                                OR (ig.pay_date >= @P_Check_Date_From
                                    AND ig.pay_date <= @P_Check_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (tcg.expense_date <= @P_Work_Date_From
                                    AND tcg.expense_date >= @P_Work_Date_To))
                          AND (@P_Work_State IS NULL
                                OR (tcg.work_state = @P_Work_State))
                          AND (@P_Res_State IS NULL
                                OR (Emp_addr.state = @P_Res_State))
                          AND (ig.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_From IS NOT NULL
                                     AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                     OR (@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                     OR (@P_Batch_From IS NOT NULL
                                         AND @P_Batch_From = @P_Batch_To)))
                          AND ig.is_deleted = 0)
              UNION ALL
              SELECT     Inv.invoice_id AS Idinvoice,
                         tch.batch_id AS Idbatch,
                         isnull(cpjn.client_prod_job_num_id, 0) AS Idclient_prod_job_num,
                         COALESCE(tch.union_local_id, 0) AS Idunionlocal,
                         isnull(sched_occ.schedule_occupation_id, 0) AS Idscheduleoccupation,
                         isnull(sched_occ.description, 0) AS Job_desc,
                         tcg.timecard_header_id AS Idtimecard_header,
                         NULL AS Idproject_employee,
                         tch.eor_employee_id AS Ideor_employee,
                         ps.ssn AS Ssn,
                         (isnull(CONVERT(VARCHAR, eor_master.last_name + ', '), '')) + isnull(CONVERT(VARCHAR, eor_master.first_name), '') + (
                         isnull(CONVERT(VARCHAR, ' ' + eor_master.middle_initial), ''))
                         AS Payee
                         ,
                         Emp_addr.addr_line_1 AS Address_1,
                         Emp_addr.addr_line_2 AS Address_2,
                         Emp_addr.city AS City,
                         Emp_addr.state AS State,
                         Emp_addr.zip AS Zip,
                         Emp_addr.country AS Country,
                         ps.eor_loan_out_corp_id AS Ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = Inv.invoice_group_id
                                                   AND Inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = pb.batch_id
                                                           AND Tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = Proj.project_id
                                                    AND proj.is_deleted = 0
                                                    AND (@P_Project_Ids IS NULL
                                                          OR proj.project_id IN (@P_Project_Ids))
              INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
                                                 AND (@P_Client_Ids IS NULL
                                                       OR cl.client_id IN (@P_Client_Ids))
              INNER JOIN CapsPay.Tc_Other_Pay tcg ON tcg.timecard_header_id = Tch.timecard_header_id
                                                     AND tcg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON eor.eor_employee_id = ps.eor_employee_id
                                                        AND eor.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master eor_master ON eor_master.eor_employee_master_id = eor.eor_employee_master_id
                                                                      AND eor_master.is_deleted = 0
              INNER JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_id = emp_addr.eor_employee_id
                                                                     AND emp_addr.is_latest = 1
                                                                     AND emp_addr.addr_type = 'P'
                                                                     AND emp_addr.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON COALESCE(tch.client_prod_job_num_id, pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0) = cpjn.client_prod_job_num_id
                                                                AND cpjn.is_deleted = 0
              INNER JOIN  Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                      AND occ.is_deleted = 0
              INNER JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                     AND sched_occ.is_deleted = 0
              WHERE      (ig.eor_id = @P_Eor
                          AND (@P_Invoice_Group_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_To))
                          AND (@P_Invoice_From IS NULL
                                OR (Inv.invoice_num >= @P_Invoice_From
                                    AND Inv.invoice_num <= @P_Invoice_To))
                          AND (@V_Office_Id IS NULL
                                OR (pb.office_id = @V_Office_Id))
                          AND (@P_Client_Ids IS NULL
                                OR (cl.client_id IN (SELECT client_id
                                                     FROM   #tmp_client_id)))
                          AND (@P_Project_Ids IS NULL
                                OR (Proj.project_id IN (SELECT project_id
                                                        FROM   #tmp_project_id)))
                          AND (@P_Job_Numbers IS NULL
                                OR (Proj.job_number IN (SELECT job_number
                                                        FROM   #tmp_job_numbers)))
                          AND (@P_Batch_From IS NULL
                                OR (pb.batch_id >= @P_Batch_From
                                    AND pb.batch_id <= @P_Batch_To))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Check_Date_From IS NULL
                                OR (ig.pay_date >= @P_Check_Date_From
                                    AND ig.pay_date <= @P_Check_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (tcg.other_pay_date <= @P_Work_Date_From
                                    AND tcg.other_pay_date >= @P_Work_Date_To))
                          AND (@P_Work_State IS NULL
                                OR (tcg.work_state = @P_Work_State))
                          AND (@P_Res_State IS NULL
                                OR (Emp_addr.state = @P_Res_State))
                          AND (ig.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_From IS NOT NULL
                                     AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                     OR (@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                     OR (@P_Batch_From IS NOT NULL
                                         AND @P_Batch_From = @P_Batch_To)))
                          AND ig.is_deleted = 0)) AS a

      --	TC defaults
      INSERT #tmptcdef
      SELECT idtimecard_header,
             MAX(idclient_prod_job_num) AS Idclient_prod_job_num,
             MAX(idscheduleoccupation) AS Idscheduleoccupation
      FROM   #tmpkeys
      GROUP  BY
        idtimecard_header

      --  ----------------------------
      --  gross earnings
      --  ----------------------------
      SELECT idinvoice,
             idtimecard_header,
             idclient_prod_job_num,
             isnull(idunionlocal, 0) AS Idunionlocal,
             isnull(idscheduleoccupation, 0) AS Idscheduleoccupation,
             SUM(taxable_gross) AS Taxable_gross,
             SUM(vac_gross) AS Vac_gross,
             SUM(total_gross) AS Total_gross,
             NULL AS Work_state,
             MIN(work_start_date) AS Work_start_date,
             MAX(work_end_date) AS Work_end_date,
             SUM(pay_units) AS Pay_units
      INTO   #tmpgross
      FROM   (SELECT     #tmpkeys.idinvoice AS Idinvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(tcg.client_prod_job_num_id, 0) AS Idclient_prod_job_num,
                         isnull(tcg.union_local_id, 0) AS Idunionlocal,
                         isnull(tcg.schedule_occupation_id, 0) AS Idscheduleoccupation,
                         CASE
                           WHEN Emp_type.employee_type != 'CORP'
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pt.is_holiday, 0) = 1
                                         OR isnull(pt.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS Taxable_gross,
                         CASE
                           WHEN isnull(pt.is_holiday, 0) = 1
                                 OR isnull(pt.is_vacation, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS Vac_gross,
                         CASE
                           WHEN NOT(isnull(pt.is_holiday, 0) = 1
                                     OR isnull(pt.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS Total_gross,
                         NULL AS Work_state,
                         tcg.work_start_date AS Work_start_date,
                         tcg.work_end_date AS Work_end_date,
                         iif(tch.rate_units = 'D'
                             AND sched_occ.description LIKE '%exempt%', 8, 1) * isnull(tcg.g_hours, 0) AS Pay_units
              FROM       (SELECT DISTINCT
                                 idinvoice,
                                 ideor_employee,
                                 idtimecard_header
                          FROM   #tmpkeys) AS #tmpkeys
              INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = #tmpkeys.ideor_employee
              INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
              LEFT JOIN  Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmpkeys.idtimecard_header
                                                           AND tch.is_deleted = 0
              LEFT JOIN  CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = #tmpkeys.idtimecard_header
                                                          AND tcg.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
              LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              WHERE      (@P_Work_State IS NULL
                           OR (tcg.work_state = @P_Work_State))
              UNION ALL
              SELECT     #tmpkeys.idinvoice AS Idinvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(tcg.client_prod_job_num_id, 0) AS Idclient_prod_job_num,
                         0 AS Idunionlocal,
                         isnull(tcg.schedule_occupation_id, 0) AS Idscheduleoccupation,
                         CASE
                           WHEN Emp_type.employee_type != 'CORP'
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pt.is_holiday, 0) = 1
                                         OR isnull(pt.is_vacation, 0) = 1) THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS Taxable_gross,
                         CASE
                           WHEN isnull(pt.is_holiday, 0) = 1
                                 OR isnull(pt.is_vacation, 0) = 1 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS Vac_gross,
                         CASE
                           WHEN NOT(isnull(pt.is_holiday, 0) = 1
                                     OR isnull(pt.is_vacation, 0) = 1) THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS Total_gross,
                         NULL AS Work_state,
                         tcg.expense_date AS Work_start_date,
                         tcg.expense_date AS Work_end_date,
                         isnull(tcg.expense_quantity, 0) AS Pay_units
              FROM       (SELECT DISTINCT
                                 idinvoice,
                                 ideor_employee,
                                 idtimecard_header
                          FROM   #tmpkeys) AS #tmpkeys
              INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = #tmpkeys.ideor_employee
              INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
              LEFT JOIN  CapsPay.vw_tc_expense tcg ON tcg.timecard_header_id = #tmpkeys.idtimecard_header
                                                   AND tcg.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
              WHERE      (@P_Work_State IS NULL
                           OR (tcg.work_state = @P_Work_State))
              UNION ALL
              SELECT     #tmpkeys.idinvoice AS Idinvoice,
                         #tmpkeys.idtimecard_header,
                         0 AS Idclient_prod_job_num,
                         0 AS Idunionlocal,
                         isnull(tcg.schedule_occupation_id, 0) AS Idscheduleoccupation,
                         CASE
                           WHEN Emp_type.employee_type != 'CORP'
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pt.is_holiday, 0) = 1
                                         OR isnull(pt.is_vacation, 0) = 1) THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS Taxable_gross,
                         CASE
                           WHEN isnull(pt.is_holiday, 0) = 1
                                 OR isnull(pt.is_vacation, 0) = 1 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS Vac_gross,
                         CASE
                           WHEN NOT(isnull(pt.is_holiday, 0) = 1
                                     OR isnull(pt.is_vacation, 0) = 1) THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS Total_gross,
                         NULL AS Work_state,
                         tcg.other_pay_date AS Work_start_date,
                         tcg.other_pay_date AS Work_end_date,
                         isnull(tcg.other_pay_quantity, 0) AS Pay_units
              FROM       (SELECT DISTINCT
                                 idinvoice,
                                 ideor_employee,
                                 idtimecard_header
                          FROM   #tmpkeys) AS #tmpkeys
              INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = #tmpkeys.ideor_employee
              INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
              LEFT JOIN  CapsPay.vw_Tc_Other_Pay tcg ON tcg.timecard_header_id = #tmpkeys.idtimecard_header
                                                     AND tcg.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
              WHERE      (@P_Work_State IS NULL
                           OR (tcg.work_state = @P_Work_State))) AS a
      GROUP  BY
        idinvoice,
        idtimecard_header,
        idclient_prod_job_num,
        isnull(idunionlocal, 0),
        isnull(idscheduleoccupation, 0)

      UPDATE Tcg
      SET    Tcg.idclient_prod_job_num = keys.idclient_prod_job_num
      FROM   #tmpgross tcg
             JOIN #tmpkeys keys ON tcg.idtimecard_header = keys.idtimecard_header
                                   AND tcg.idscheduleoccupation = keys.idscheduleoccupation
      WHERE  isnull(Tcg.idclient_prod_job_num, 0) = 0

      UPDATE Tcg
      SET    Tcg.idunionlocal = keys.idunionlocal
      FROM   #tmpgross tcg
             JOIN #tmpkeys keys ON tcg.idtimecard_header = keys.idtimecard_header
                                   AND tcg.idscheduleoccupation = keys.idscheduleoccupation
      WHERE  isnull(Tcg.idunionlocal, 0) = 0
	  DROP TABLE IF EXISTS #tmp_work_states_1
      SELECT DISTINCT
             proj_name,
             work_state
      INTO   #tmp_work_states_1
      FROM   (SELECT     proj.proj_name,
                         tcg.work_state
              FROM       #tmpkeys
              INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = #tmpkeys.idtimecard_header
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = Batch.batch_id
                                                   AND Batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
              UNION ALL
              SELECT     proj.proj_name,
                         tcg.work_state
              FROM       #tmpkeys
              INNER JOIN CapsPay.tc_expense tcg ON tcg.timecard_header_id = #tmpkeys.idtimecard_header
                                                   AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = Batch.batch_id
                                                   AND Batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
              UNION ALL
              SELECT     proj.proj_name,
                         tcg.work_state
              FROM       #tmpkeys
              INNER JOIN CapsPay.Tc_Other_Pay tcg ON tcg.timecard_header_id = #tmpkeys.idtimecard_header
                                                     AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = Batch.batch_id
                                                   AND Batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id) AS a

      SELECT STUFF((SELECT DISTINCT
                           concat(', ', i.work_state)
                    FROM   #tmp_work_states_1 i
                    WHERE  i.proj_name = o.proj_name
                           AND i.work_state = @P_Work_State
                           AND LTRIM(RTRIM(i.work_state)) != ''
                    ORDER  BY
                     concat(', ', i.work_state)
                    FOR Xml Path ('')), 1, 2, '') AS Work_state,
             o.proj_name
      INTO   #tmpworkedstates
      FROM   #tmp_work_states_1 AS o

	  DROP TABLE IF EXISTS #taxkeys
	   SELECT #tmpkeys.idscheduleoccupation,
				MAX(#tmpkeys.idtimecard_header) AS idtimecard_header,
				#tmpkeys.ideor_employee,
				#tmpkeys.idunionlocal,
				#tmpkeys.state,
                 emp_tax.Ps_Eor_Tax_Id
	  INTO #taxkeys
	  FROM #tmpkeys 
	  JOIN CapsPay.Tc_Timecard_Header tch ON #tmpkeys.idbatch=tch.Batch_Id AND tch.Is_Deleted=0
	  AND #tmpkeys.ideor_employee=tch.Eor_Employee_Id
	  JOIN Capspay.Ps_Eor_Tax emp_tax ON emp_tax.timecard_header_id = tch.Timecard_Header_Id
                                               AND emp_tax.is_deleted = 0 AND EMP_TAX.Is_Employee_Tax=1
      WHERE  emp_tax.Tax_Type LIKE '%-SIT-%' AND 
	emp_tax.state IN (SELECT work_state FROM   #tmpworkedstates)
				 AND
				 emp_tax.State IS NOT NULL
	GROUP BY #tmpkeys.idscheduleoccupation,
				#tmpkeys.ideor_employee,
				#tmpkeys.idunionlocal,
				#tmpkeys.state,
                 emp_tax.Ps_Eor_Tax_Id

	 
	   SELECT t.idscheduleoccupation,
				t.idtimecard_header,
				t.ideor_employee,
				t.idunionlocal,
				t.state,
                 SUM(ISNULL(emp_tax.amount, 0)) AS state_tax
	  INTO #tmptax
	  FROM #taxkeys t
	  JOIN Capspay.Ps_Eor_Tax emp_tax ON emp_tax.Ps_Eor_Tax_Id = t.Ps_Eor_Tax_Id

	 GROUP BY t.idscheduleoccupation,
				t.idtimecard_header,
				t.ideor_employee,
				t.idunionlocal,
				t.state
				 --emp_tax.state

				 
      --  ----------------------------
      --  billed taxes
      --  ----------------------------
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              tax_fica,
              tax_medi,
              tax_fui,
              tax_sui,
              tax_other,
              fee_wcomp,
              fee_phw,
              fee_vac,
              fee_handling)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 #tmpkeys.idunionlocal AS Idunionlocal,
                 COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation, #tmpkeys.idscheduleoccupation) AS Idscheduleoccupation,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                     Billing.tk_work_state
                   ELSE
                     (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                          Billing.work_state
                        ELSE
                          Billing.state
                      END)
                 END AS Billing_state,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'FICA' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_fica,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'MED' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_medi,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'FUI' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_fui,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'SUI' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_sui,
                 SUM(CASE
                       WHEN NOT(isnull(Taxtype.overhead_type, 'OTHER') IN('FICA', 'MED', 'FUI', 'SUI', 'WC')) THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_other,
                 SUM(CASE
                       WHEN isnull(Taxtype.overhead_type, 'OTHER') = 'WC' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_wcomp,
                 0 AS Fee_phw,
                 0 AS Fee_vac,
                 0 AS Fee_handling
      FROM       #tmpkeys
      INNER JOIN #tmptcdef ON #tmpkeys.idtimecard_header = #tmptcdef.idtimecard_header
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON #tmpkeys.idtimecard_header = Billing.timecard_header_id
                                                            AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                            AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation,
                                                                                                #tmpkeys.idscheduleoccupation, 0)
                                                            AND Billing.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Tax_Type taxType ON Billing.tax_type_id = Taxtype.tax_type_id
                                                AND Taxtype.is_employer = 1
      WHERE      @P_Work_State IS NULL
                  OR (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                          Billing.tk_work_state
                        ELSE
                          (CASE
                             WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                               Billing.work_state
                             ELSE
                               Billing.state
                           END)
                      END = @P_Work_State)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation, #tmpkeys.idscheduleoccupation),
        CASE
          WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
            Billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                 Billing.work_state
               ELSE
                 Billing.state
             END)
        END

      --  ----------------------------
      --  billed WC
      --  ----------------------------
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              fee_wcomp)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 #tmpkeys.idunionlocal,
                 COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0) AS Idscheduleoccupation,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                     Billing.tk_work_state
                   ELSE
                     (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                          Billing.work_state
                        ELSE
                          Billing.state
                      END)
                 END AS Billing_state,
                 SUM(isnull(Billing.amount, 0)) AS Fee_wcomp
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp billing ON #tmpkeys.idtimecard_header = Billing.timecard_header_id
                                                                     AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                                     AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation)
                                                                     AND Billing.is_deleted = 0
      WHERE      @P_Work_State IS NULL
                  OR (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                          Billing.tk_work_state
                        ELSE
                          (CASE
                             WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                               Billing.work_state
                             ELSE
                               Billing.state
                           END)
                      END = @P_Work_State)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0),
        CASE
          WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
            Billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                 Billing.work_state
               ELSE
                 Billing.state
             END)
        END

      --  ----------------------------
      --  billable deductions
      --  ----------------------------
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              tax_other)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 #tmpkeys.idunionlocal AS Idunionlocal,
                 COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation, #tmpkeys.idscheduleoccupation) AS Idscheduleoccupation,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                     Billing.tk_work_state
                   ELSE
                     (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                          Billing.work_state
                        ELSE
                          Billing.state
                      END)
                 END AS Billing_state,
                 SUM(isnull(billing.amount, 0)) AS tax_other
      FROM       #tmpkeys
      INNER JOIN #tmptcdef ON #tmpkeys.idtimecard_header = #tmptcdef.idtimecard_header
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON #tmpkeys.idtimecard_header = Billing.timecard_header_id
                                                                  AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                                  AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation,
                                                                                                      #tmpkeys.idscheduleoccupation,
                                                                                                      0)
                                                                  AND Billing.is_deleted = 0
      WHERE      @P_Work_State IS NULL
                  OR (CASE
                        WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                          Billing.tk_work_state
                        ELSE
                          (CASE
                             WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                               Billing.work_state
                             ELSE
                               Billing.state
                           END)
                      END = @P_Work_State)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmptcdef.idscheduleoccupation, #tmpkeys.idscheduleoccupation),
        CASE
          WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
            Billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                 Billing.work_state
               ELSE
                 Billing.state
             END)
        END

      --  ----------------------------
      --  fees
      --  ----------------------------
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              tax_fica,
              tax_medi,
              tax_fui,
              tax_sui,
              tax_other,
              fee_wcomp,
              fee_phw,
              fee_vac,
              fee_handling)
      SELECT    #tmpkeys.idtimecard_header,
                COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                #tmpkeys.idunionlocal AS Idunionlocal,
                COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0) AS Idscheduleoccupation,
                CASE
                  WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                    Billing.tk_work_state
                  ELSE
                    (CASE
                       WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                         Billing.work_state
                       ELSE
                         Billing.state
                     END)
                END AS Billing_state,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'FICA' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Tax_fica,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'MED' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Tax_medi,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'FUI' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Tax_fui,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'SUI' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Tax_sui,
                0 AS Tax_other,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'WC' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Fee_wcomp,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'PW' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Fee_phw,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'VAC' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Fee_vac,
                SUM(CASE
                      WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'HAND' THEN
                        isnull(Billing.amount, 0)
                      ELSE
                        0
                    END) AS Fee_handling
      FROM      #tmpkeys
      LEFT JOIN Capspay.Tc_Timecard_Billing_Fee billing ON #tmpkeys.idtimecard_header = Billing.timecard_header_id
                                                           AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                           AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation)
                                                           AND Billing.is_deleted = 0
      LEFT JOIN Capspay.Cf_Fee_Type feeType ON Billing.fee_type_id = Feetype.fee_type_id
      LEFT JOIN Capspay.Cc_Overhead_Type OHType ON Feetype.overhead_type_id = Ohtype.overhead_type_id
      WHERE     @P_Work_State IS NULL
                 OR (CASE
                       WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
                         Billing.tk_work_state
                       ELSE
                         (CASE
                            WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                              Billing.work_state
                            ELSE
                              Billing.state
                          END)
                     END = @P_Work_State)
      GROUP     BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0),
        CASE
          WHEN isnull(CONVERT(VARCHAR, Billing.tk_work_state), '') != '' THEN
            Billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(CONVERT(VARCHAR, Billing.work_state), '') != '' THEN
                 Billing.work_state
               ELSE
                 Billing.state
             END)
        END

      --  
      --  union fringes (hol/vac and ph&w)
      --  
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              idscheduleoccupation,
              billing_state,
              fee_phw,
              fee_vac)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS Idclient_prod_job_num,
                 #tmpkeys.idunionlocal AS Idunionlocal,
                 COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0) AS Idscheduleoccupation,
                 Loc.loc_state AS Loc_state,
                 SUM(CASE
                       WHEN (Frtype.is_vacation = 0
                             AND Frtype.is_holiday = 0) THEN
                         isnull(Billing.fringe_amount, 0)
                       ELSE
                         0
                     END) AS Fee_phw,
                 0
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmpkeys.idtimecard_header
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON #tmpkeys.idtimecard_header = Tcday.timecard_header_id
                                                  AND Tcday.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON Tcday.timecard_day_id = Billing.timecard_day_id
                                              AND #tmpkeys.idclient_prod_job_num = COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                              AND #tmpkeys.idscheduleoccupation = COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation)
                                              AND Tcday.timecard_header_id = Billing.timecard_header_id -- Added by Peter Sperling 3/5/13 - prevents bad rows being counted
                                              AND Billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON Billing.fr_fringe_line_id = Frline.fr_fringe_line_id
                                                  AND Frline.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON Frline.fr_fringe_type_id = Frtype.fr_fringe_type_id
      INNER JOIN Capspay.Su_Location loc ON isnull(Tcday.location_id, tch.location_id) = Loc.location_id
                                            AND Loc.is_deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR (Loc.loc_state = @P_Work_State))
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(Billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        COALESCE(Billing.schedule_occupation_id, #tmpkeys.idscheduleoccupation, 0),
        Loc.loc_state

      -- 
      --  Batch Fees (rolled up to invoice)
      -- 
      SELECT DISTINCT
             idbatch,
             idclient_prod_job_num,
			 ideor_employee
      INTO   #tmpkeysbatch
      FROM   #tmpkeys

      SELECT     Inv_grp.client_id AS Idclient,
                 Batch.invoice_id AS Idinvoice,
                 'Project' AS Aggregate_by,
                 MAX(Proj.proj_name) AS Aggregate_by_value,
                 isnull(Cliprod.client_prod_job_num_id, 0) AS Idclient_prod_job_num,
                 Feetype.fee_type AS Fee_type,
                 Feetype.description AS Fee_description,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'FICA' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_fica,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'MED' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_medi,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'FUI' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_fui,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'SUI' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Tax_sui,
                 0 AS Tax_other,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'WC' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_wcomp,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'PW' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_phw,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'VAC' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_vac,
                 SUM(CASE
                       WHEN isnull(Ohtype.overhead_type, 'OTHER') = 'HAND' THEN
                         isnull(Billing.amount, 0)
                       ELSE
                         0
                     END) AS Fee_handling,ideor_employee
      INTO       #tmpbatchfees
      FROM       #tmpkeysbatch
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeysbatch.idbatch = Batch.batch_id
                                           AND Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Batch.invoice_id = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON Inv.invoice_group_id = Inv_grp.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
      INNER JOIN Capspay.Pa_Batch_Billing billing ON Batch.batch_id = Billing.batch_id
                                                     AND Billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON Billing.fee_type_id = Feetype.fee_type_id
      LEFT JOIN  Capspay.Cc_Overhead_Type OHType ON Feetype.overhead_type_id = Ohtype.overhead_type_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(#tmpkeysbatch.idclient_prod_job_num, Batch.client_prod_job_num_id, Proj.client_prod_job_num_id, 0) =
                                                           Cliprod.client_prod_job_num_id
                                                           AND Cliprod.is_deleted = 0
      GROUP      BY
        Batch.invoice_id,#tmpkeysbatch.ideor_employee,
        isnull(Cliprod.client_prod_job_num_id, 0),
        Feetype.description,
        Inv_grp.client_id,
        Feetype.fee_type

      SELECT TOP 0 *
      INTO   #tmpkeys2
      FROM   #tmpkeys

      INSERT #tmpkeys2
      SELECT *
      FROM   #tmpkeys

      SELECT idinvoice
      INTO   #tmpinvoice
      FROM   #tmpgross
      GROUP  BY
        idinvoice

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------
      --  final resultset
      --  -----------------------
      --
      --	aggregates
      --	
      INSERT #fragg
      SELECT     Inv_cli.client_id AS Idclient,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, Claddr.production_company), '') != '' THEN
                     Claddr.production_company
                   ELSE
                     Cli.client_name
                 END AS Client_name,
                 COALESCE(Inv_cli.am_customer_num, Cli.am_customer_num) AS Am_customer_num,
                 'Project' AS Aggregate_by,
                 Proj.proj_name AS Aggregate_by_value,
                 Proj.proj_name AS Project_name,
                 STUFF((SELECT DISTINCT
                               concat(',', Proj2.job_number)
                        FROM   Capspay.Cl_Project proj2
                        WHERE  Proj.project_id = Proj2.project_id
                               AND Proj2.is_deleted = 0
                        ORDER  BY
                         concat(',', Proj2.job_number)
                        FOR Xml Path ('')), 1, 1, '') AS Job_number
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = Batch.batch_id
                                           AND Batch.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice inv ON Batch.invoice_id = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice_Group inv_grp ON Inv.invoice_group_id = Inv_grp.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client inv_cli ON Inv_grp.client_id = Inv_cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON Proj.client_id = Cli.client_id
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON Cli.client_id = Claddr.client_id
                                                             AND Claddr.addr_type = 'P'
                                                             AND Claddr.is_deleted = 0
      GROUP      BY
        Inv_cli.client_id,
        Proj.proj_name,
        CASE
          WHEN isnull(CONVERT(VARCHAR, Claddr.production_company), '') != '' THEN
            Claddr.production_company
          ELSE
            Cli.client_name
        END,
        COALESCE(Inv_cli.am_customer_num, Cli.am_customer_num),
        Proj.project_id
      ORDER      BY
        aggregate_by_value

      SELECT TOP 0 *
      INTO   #fragg2
      FROM   #fragg

      INSERT #fragg2
      SELECT *
      FROM   #fragg

      --  ------------------
      --  output table
      --  ------------------
      CREATE TABLE #tresult
        (
           aggregate_by       VARCHAR(50),
           aggregate_by_value VARCHAR(100),
           addr_line_1        VARCHAR(50),
           addr_line_2        VARCHAR(50),
           addr_city          VARCHAR(50),
           addr_state         VARCHAR(50),
           addr_zip           VARCHAR(50),
           addr_country       VARCHAR(50),
           addr_verified      BIT,
           am_customer_num    VARCHAR(50),
           client_name        VARCHAR(100),
           proj_name          VARCHAR(3000),
           job_number         VARCHAR(3000),
           ideor_employee     BIGINT,
           payee              VARCHAR(150),
           ssn                VARCHAR(20),
           job_desc           VARCHAR(255),
           corp_name          VARCHAR(150),
           corp_number        VARCHAR(20),
           pay_units          DECIMAL(18, 2),
           --nontaxable_gross   DECIMAL(18, 2), Removed as part of #4850
           total_gross        DECIMAL(18, 2),
           --corp_gross         DECIMAL(18, 2), Removed as part of #4850
           tax_fica           DECIMAL(18, 2),
           tax_medi           DECIMAL(18, 2),
           tax_fui            DECIMAL(18, 2),
           tax_sui            DECIMAL(18, 2),
           fee_wcomp          DECIMAL(18, 2),
           fee_phw            DECIMAL(18, 2),
           fee_vac            DECIMAL(18, 2),
           othertaxes         DECIMAL(18, 2),-- Added as part of #4850
           fee_handling       DECIMAL(18, 2),
           taxable_gross      DECIMAL(18, 2),
           work_state         VARCHAR(200),
           work_start_date    DATE,
           work_end_date      DATE,
           logo_path          VARCHAR(100),
           order_by_1         VARCHAR(150),
           order_by_2         VARCHAR(150),
		   state_tax		  DECIMAL (18,2)
        )

      INSERT #tresult
      SELECT     'Project' AS Aggregate_by,
                 #fragg.aggregate_by_value,
                 isnull(#tmpkeys.address_1, '') AS Addr_line_1,
                 isnull(#tmpkeys.address_2, '') AS Addr_line_2,
                 isnull(#tmpkeys.city, '') AS Addr_city,
                 isnull(#tmpkeys.state, '') AS Addr_state,
                 isnull(#tmpkeys.zip, '') AS Addr_zip,
                 isnull(#tmpkeys.country, '') AS Addr_country,
                 1 AS Addr_verified,
                 #fragg.am_customer_num AS Am_customer_num,
                 #fragg.client_name AS Client_name,
                 #fragg.proj_name AS Proj_name,
                 #fragg.job_number AS Job_number,
                 #tmpkeys.ideor_employee AS Ideor_employee,
                 #tmpkeys.payee AS Payee,
                 #tmpkeys.ssn,
                 #tmpkeys.job_desc AS Job_desc,
                 IIF(Ps.Eor_loan_out_corp_id IS NOT NULL,IIF(CHARINDEX('/',Ps.Payee)>0,SUBSTRING(Ps.Payee,1,Charindex('/',Ps.Payee)-1),Loan_out.corp_name), NULL) AS Corp_name,
                 Loan_out.fed_id AS Corp_number,
                 SUM(isnull(Pcgross.pay_units, 0)) AS Pay_units,
                 SUM(isnull(Pcgross.total_gross, 0)) AS Total_gross,
                 SUM(isnull(Billing.tax_fica, 0)) AS Tax_fica,
                 SUM(isnull(Billing.tax_medi, 0)) AS Tax_medi,
                 SUM(isnull(Billing.tax_fui, 0)) AS Tax_fui,
                 SUM(isnull(Billing.tax_sui, 0)) AS Tax_sui,
                 SUM(isnull(Billing.fee_wcomp, 0)) AS Fee_wcomp,
                 SUM(isnull(Billing.fee_phw, 0)) AS Fee_phw,
                 SUM(isnull(Pcgross.vac_gross, 0))
                 + SUM(isnull(Billing.fee_vac, 0)) AS Fee_vac,
                 SUM(isnull(Billing.othertaxes, 0)) AS Othertaxes,
                 SUM(isnull(Billing.fee_handling, 0)) AS Fee_handling,
                 SUM(isnull(Pcgross.taxable_gross, 0)) AS Taxable_gross,
                 NULL AS Work_state,
                 MIN(Pcgross.work_start_date) AS Work_start_date,
                 MAX(Pcgross.work_end_date) AS Work_end_date,
                 isnull(CONVERT(VARCHAR, Eor.logo_path), '') AS Logo_path,
                 #fragg.aggregate_by_value AS Order_by_1,
                 #tmpkeys.payee AS Order_by_2,
				 SUM(ISNULL(tax.state_tax,0))*IIF(SUM(isnull(Pcgross.total_gross, 0))=0,1,SUM(isnull(Pcgross.total_gross, 0)))/
				 IIF(SUM(isnull(sumGross.total_gross, 0))=0,1,SUM(isnull(sumGross.total_gross, 0))) AS state_tax
				  FROM     #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpkeys.idtimecard_header = Tch.timecard_header_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON Tch.batch_id = Batch.batch_id
                                           AND Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Batch.invoice_id = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON Inv.invoice_group_id = Inv_grp.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Batch.project_id = Proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON Inv_grp.client_id = Cli.client_id
      INNER JOIN Capspay.Ax_Office office ON COALESCE(Inv_grp.invoice_office_id, Batch.invoice_office_id) = Office.office_id
      INNER JOIN Capspay.Aa_Eor eor ON Inv_grp.eor_id = Eor.eor_id
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted = 0
      LEFT JOIN  (SELECT Billing.idtimecard_header,
                         Billing.idclient_prod_job_num,
                         Billing.idunionlocal,
                         Billing.idscheduleoccupation,
                         STUFF((SELECT DISTINCT
                                       concat(', ', Billing1.billing_state)
                                FROM   #tmpbilling billing1
                                WHERE  Billing.idtimecard_header = Billing1.idtimecard_header
                                       AND Billing.idclient_prod_job_num = Billing1.idclient_prod_job_num
                                       AND Billing.idunionlocal = Billing1.idunionlocal
                                       AND Billing.idscheduleoccupation = Billing1.idscheduleoccupation
                                ORDER  BY
                                 concat(', ', Billing1.billing_state)
                                FOR Xml Path ('')), 1, 2, '') AS Billing_state,
                         SUM(isnull(Billing.tax_fica, 0)) AS Tax_fica,
                         SUM(isnull(Billing.tax_medi, 0)) AS Tax_medi,
                         SUM(isnull(Billing.tax_fui, 0)) AS Tax_fui,
                         SUM(isnull(Billing.tax_sui, 0)) AS Tax_sui,
                         SUM(isnull(Billing.fee_wcomp, 0)) AS Fee_wcomp,
                         SUM(isnull(Billing.fee_phw, 0)) AS Fee_phw,
                         SUM(isnull(Billing.fee_vac, 0)) AS Fee_vac,
                         SUM(isnull(Billing.fee_handling, 0)) AS Fee_handling,
                         SUM(isnull(Billing.tax_other, 0)) AS Othertaxes
                  FROM   #tmpbilling billing
                  GROUP  BY
                   Billing.idtimecard_header,
                   Billing.idclient_prod_job_num,
                   Billing.idunionlocal,
                   Billing.idscheduleoccupation) billing ON #tmpkeys.idtimecard_header = Billing.idtimecard_header
                                                            AND #tmpkeys.idclient_prod_job_num = Billing.idclient_prod_job_num
                                                            AND #tmpkeys.idunionlocal = Billing.idunionlocal
                                                            AND #tmpkeys.idscheduleoccupation = Billing.idscheduleoccupation
      LEFT JOIN  (SELECT Pcgross.idtimecard_header,
                         Pcgross.idclient_prod_job_num,
                         Pcgross.idunionlocal,
                         Pcgross.idscheduleoccupation,
                         SUM(isnull(Pcgross.taxable_gross, 0)) AS Taxable_gross,
                         SUM(isnull(Pcgross.vac_gross, 0)) AS Vac_gross,
                         SUM(isnull(Pcgross.total_gross, 0)) AS Total_gross,
                         MIN(Pcgross.work_start_date) AS Work_start_date,
                         MAX(Pcgross.work_end_date) AS Work_end_date,
                         SUM(isnull(Pcgross.pay_units, 0)) AS Pay_units
                  FROM   #tmpgross pcGross
                  GROUP  BY
                   Pcgross.idtimecard_header,
                   Pcgross.idclient_prod_job_num,
                   Pcgross.idunionlocal,
                   Pcgross.idscheduleoccupation) pcGross ON #tmpkeys.idtimecard_header = Pcgross.idtimecard_header
                                                            AND #tmpkeys.idclient_prod_job_num = Pcgross.idclient_prod_job_num
                                                            AND #tmpkeys.idunionlocal = Pcgross.idunionlocal
                                                            AND #tmpkeys.idscheduleoccupation = Pcgross.idscheduleoccupation
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON #tmpkeys.ideor_loan_out_corp = Loan_out.eor_loan_out_corp_id
      INNER JOIN #tmpinvoice ON Inv.invoice_id = #tmpinvoice.idinvoice
      LEFT JOIN  #fragg ON Inv_grp.client_id = #fragg.idclient
                           AND Proj.proj_name = #fragg.aggregate_by_value
	  LEFT JOIN #tmptax tax ON tax.idscheduleoccupation = #tmpkeys.idscheduleoccupation AND tax.idtimecard_header = #tmpkeys.idtimecard_header
	  AND tax.ideor_employee = #tmpkeys.ideor_employee AND #tmpkeys.idunionlocal=tax.idunionlocal
	  AND #tmpkeys.state=tax.state
	  LEFT JOIN (			 SELECT Pcgross.idtimecard_header,
                         Pcgross.idclient_prod_job_num,
                         Pcgross.idunionlocal,
                        -- Pcgross.idscheduleoccupation,
                         SUM(isnull(Pcgross.taxable_gross, 0)) AS Taxable_gross,
                         SUM(isnull(Pcgross.vac_gross, 0)) AS Vac_gross,
                         SUM(isnull(Pcgross.total_gross, 0)) AS Total_gross,
                         MIN(Pcgross.work_start_date) AS Work_start_date,
                         MAX(Pcgross.work_end_date) AS Work_end_date,
                         SUM(isnull(Pcgross.pay_units, 0)) AS Pay_units
						 --INTO #sum_gross
                  FROM   #tmpgross pcGross
                  GROUP  BY
                   Pcgross.idtimecard_header,
                   Pcgross.idclient_prod_job_num,
                   Pcgross.idunionlocal) sumGross ON #tmpkeys.idtimecard_header = Pcgross.idtimecard_header
                                                            AND #tmpkeys.idclient_prod_job_num = Pcgross.idclient_prod_job_num
                                                            AND #tmpkeys.idunionlocal = Pcgross.idunionlocal
      GROUP      BY
        Cli.client_id,
        #fragg.aggregate_by_value,
        #tmpkeys.ssn,
        #tmpkeys.job_desc,
        isnull(#tmpkeys.address_1, ''),
        isnull(#tmpkeys.address_2, ''),
        isnull(#tmpkeys.city, ''),
        isnull(#tmpkeys.state, ''),
        isnull(#tmpkeys.zip, ''),
        isnull(#tmpkeys.country, ''),
        #fragg.am_customer_num,
        #fragg.client_name,
        #fragg.proj_name,
        #fragg.job_number,
        #tmpkeys.ideor_employee,
        #tmpkeys.payee,
        #tmpkeys.ssn,
        #tmpkeys.job_desc,
        IIF(Ps.Eor_loan_out_corp_id IS NOT NULL,IIF(CHARINDEX('/',Ps.Payee)>0,SUBSTRING(Ps.Payee,1,Charindex('/',Ps.Payee)-1),Loan_out.corp_name), NULL),
        Loan_out.fed_id,
        isnull(CONVERT(VARCHAR, Eor.logo_path), '')
      UNION
      SELECT     Billing.aggregate_by AS Aggregate_by,
                 Billing.aggregate_by_value,
                 NULL AS Addr_line_1,
                 NULL AS Addr_line_2,
                 NULL AS Addr_city,
                 NULL AS Addr_state,
                 NULL AS Addr_zip,
                 NULL AS Addr_country,
                 1 AS Addr_verified,
                 #fragg2.am_customer_num AS Am_customer_num,
                 #fragg2.client_name AS Client_name,
                 #fragg2.proj_name AS Proj_name,
                 #fragg2.job_number AS Job_number,
                 billing.ideor_employee AS Ideor_employee,
                 Billing.fee_description,
                 NULL,
                 NULL AS Job_desc,
                 NULL AS Corp_name,
                 NULL AS Corp_number,
                 NULL,
                 0 AS Total_gross,
                 SUM(isnull(Billing.tax_fica, 0)) AS Tax_fica,
                 SUM(isnull(Billing.tax_medi, 0)) AS Tax_medi,
                 SUM(isnull(Billing.tax_fui, 0)) AS Tax_fui,
                 SUM(isnull(Billing.tax_sui, 0)) AS Tax_sui,
                 SUM(isnull(Billing.fee_wcomp, 0)) AS Fee_wcomp,
                 SUM(isnull(Billing.fee_phw, 0)) AS Fee_phw,
                 SUM(isnull(Billing.fee_vac, 0)) AS Fee_vac,
                 0,
                 SUM(isnull(Billing.fee_handling, 0)) AS Fee_handling,
                 0 AS Taxable_gross,
                 NULL,
                 NULL,
                 NULL,
                 isnull(CONVERT(VARCHAR, Eor.logo_path), '') AS Logo_path,
                 Billing.aggregate_by_value AS Order_by_1,
                 'ZZZZ' AS Order_by_2,
				 0 AS state_tax
      FROM       (SELECT Billing.idinvoice,
                         Billing.idclient_prod_job_num,
                         Billing.aggregate_by AS Aggregate_by,
                         Billing.aggregate_by_value,
                         Billing.fee_description,
                         SUM(isnull(Billing.tax_fica, 0)) AS Tax_fica,
                         SUM(isnull(Billing.tax_medi, 0)) AS Tax_medi,
                         SUM(isnull(Billing.tax_fui, 0)) AS Tax_fui,
                         SUM(isnull(Billing.tax_sui, 0)) AS Tax_sui,
                         SUM(isnull(Billing.fee_wcomp, 0)) AS Fee_wcomp,
                         SUM(isnull(Billing.fee_phw, 0)) AS Fee_phw,
                         SUM(isnull(Billing.fee_vac, 0)) AS Fee_vac,
                         SUM(isnull(Billing.fee_handling, 0)) AS Fee_handling,
						 billing.ideor_employee
                  FROM   #tmpbatchfees billing
                  GROUP  BY
                   Billing.idinvoice,billing.ideor_employee,
                   Billing.idclient_prod_job_num,
                   Billing.aggregate_by_value,
                   Billing.fee_description,
                   Billing.aggregate_by) billing
      INNER JOIN Capspay.Pr_Invoice inv ON Billing.idinvoice = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON Inv.invoice_group_id = Inv_grp.invoice_group_id
                                                     AND Inv_grp.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON Inv_grp.invoice_office_id = Office.office_id
      INNER JOIN Capspay.Aa_Eor eor ON Inv_grp.eor_id = Eor.eor_id
      INNER JOIN #fragg2 ON Inv_grp.client_id = #fragg2.idclient
                            AND Billing.aggregate_by_value = #fragg2.aggregate_by_value
      GROUP      BY
        Inv_grp.client_id,billing.ideor_employee,
        Billing.aggregate_by_value,
        Billing.fee_description,
        Billing.aggregate_by,
        #fragg2.am_customer_num,
        #fragg2.client_name,
        #fragg2.proj_name,
        #fragg2.job_number,
        isnull(CONVERT(VARCHAR, Eor.logo_path), '')

      UPDATE #tresult
      SET    work_state = Ws.work_state
      FROM   #tresult
             INNER JOIN #tmpworkedstates ws ON #tresult.proj_name = Ws.proj_name

      --
      --
      --    
      SELECT *
      FROM   #tresult
      ORDER  BY
        am_customer_num,
        order_by_1,
        order_by_2

		
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #fragg

      IF OBJECT_ID('tempdb..#FRAgg2') IS NOT NULL
        DROP TABLE #fragg2

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice

      IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross

      IF OBJECT_ID('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpbatchfees

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch

      IF OBJECT_ID('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmptcdef

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpWorkedStates') IS NOT NULL
        DROP TABLE #tmpworkedstates
  ----------------------------------------------------------------------------------------------------
  END

GO