SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_customer_performance] @P_Client_Id       VARCHAR(MAX),
                                                    @P_Project_Id      VARCHAR(MAX),
                                                    @P_Batch_From      BIGINT,
                                                    @P_Batch_To        BIGINT,
                                                    @P_Ssn_From        VARCHAR(10),
                                                    @P_Ssn_To          VARCHAR(10),
                                                    @P_Check_Date_From DATE,
                                                    @P_Check_Date_To   DATE,
                                                    @P_Work_Date_From  DATE,
                                                    @P_Work_Date_To    DATE,
                                                    @P_Radio_Button    VARCHAR(1),
                                                    @P_Sort_By         VARCHAR(100),
                                                    @P_Print_Params    VARCHAR(1),
                                                    @P_Eor_Id          TINYINT,
                                                    @P_User_Id         INT
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Param_Str VARCHAR(8000)
      DECLARE @V_Sql NVARCHAR(MAX);

      IF OBJECT_ID('tempdb..#tFilter_pr_invoice_group') IS NOT NULL
        DROP TABLE #tfilter_pr_invoice_group

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      CREATE INDEX Ix_#tmp_client_id
        ON #tmp_client_id(client_id)

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      CREATE INDEX Ix_#tmp_project_id
        ON #tmp_project_id(project_id)

      SET @V_Sql='INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      SET @V_Param_Str = ''

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Client: ', (SELECT TOP 1 am_customer_num
                                                                 FROM   Capspay.Cl_Client
                                                                 WHERE  client_id IN (SELECT *
                                                                                      FROM   #tmp_client_id)), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Project: ', (SELECT TOP 1 proj_name
                                                                  FROM   Capspay.Cl_Project
                                                                  WHERE  project_id IN (SELECT *
                                                                                        FROM   #tmp_project_id)))
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'SSN: ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ', @P_Ssn_To, ';    ')
            ELSE
              SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Check Date: ', FORMAT(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy')) --FORMAT(CONVERT(DATE,@pInvoiceDate_from),'MM/d/yyyy')

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ', FORMAT(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Work Date: ', FORMAT(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ', FORMAT(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ')
        END

      IF @P_Radio_Button IS NOT NULL
        SET @V_Param_Str = CONCAT(@V_Param_Str, 'Exclude Music Contracts: ', @P_Radio_Button, ';    ')

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_Str = CONCAT(@V_Param_Str, 'Sort By: ', @P_Sort_By, ';    ')

      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT *
            FROM   #tresult

            RETURN
        END

      SELECT ccustno,
             ccompany,
             cempno,
             cempname,
             cperftype,
             cperfdesc,
             COUNT(DISTINCT njobs) AS njobs,
             COUNT(DISTINCT ndays) AS ndays,
             user_name,
             eor_corp_name,
             parameters
      FROM   (SELECT     cl.client_id AS ccustno,
                         cl.client_name AS ccompany,
                         cl_emp.am_employee_num AS cempno,
                         CONCAT(cl_emp.last_name, ', ', cl_emp.first_name) AS cempname,
                         sched_occ.occ_code AS cperftype,
                         sched_occ.description AS cperfdesc,
                         proj.project_id AS njobs,
                         tcg.work_start_date AS ndays,
                         CONCAT(COALESCE(sys_user.first_name, ''), ' ', COALESCE(sys_user.last_name, '')) AS user_name,
                         eor.corp_name AS eor_corp_name,
                         @V_Param_Str AS parameters
              FROM       CapsPay.vw_tc_timecard_gross tcg
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tcg.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice invc ON invc.invoice_id = pb.invoice_id
                                                    AND invc.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = invc.invoice_group_id
                                                          AND invg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Project proj ON proj.project_id = invg.project_id
              LEFT JOIN  Capspay.Cl_Client cl ON cl.client_id = invg.client_id
              LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
              LEFT JOIN  Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
              LEFT JOIN  Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              LEFT JOIN  Capspay.Aa_Eor eor ON eor.eor_id = cl.eor_id
              LEFT JOIN  Capspay.Hg_Contract con ON con.contract_id = tcg.contract_id
              LEFT JOIN  Capspay.Sys_Security_User sys_user ON sys_user.security_user_id = @P_User_Id
              WHERE      (@P_Client_Id IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@P_Project_Id IS NULL
                               OR proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id))
                         AND (@P_Batch_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To)
                         AND (@P_Ssn_From IS NULL
                               OR emp_master.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tcg.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (COALESCE(@P_Radio_Button, '') <> '1'
                               OR (con.am_contract_type NOT LIKE 'MVA2%'
                                   AND con.am_contract_type NOT LIKE 'MVA3%'
                                   AND con.am_contract_type NOT LIKE 'MVA4%'))
              --GROUP      BY
              --  cl.client_id,
              --  cl.client_name,
              --  cl_emp.am_employee_num,
              --  concat(cl_emp.last_name, ', ', cl_emp.first_name),
              --  sched_occ.occ_code,
              --  sched_occ.description,
              --  concat(COALESCE(sys_user.first_name, ''), ' ', COALESCE(sys_user.last_name, '')),
              --  eor.corp_name
              UNION ALL
              SELECT     cl.client_id AS ccustno,
                         cl.client_name AS ccompany,
                         cl_emp.am_employee_num AS cempno,
                         CONCAT(cl_emp.last_name, ', ', cl_emp.first_name) AS cempname,
                         sched_occ.occ_code AS cperftype,
                         sched_occ.description AS cperfdesc,
                         proj.project_id AS njobs,
                         tce.expense_date AS ndays,
                         CONCAT(COALESCE(sys_user.first_name, ''), ' ', COALESCE(sys_user.last_name, '')) AS user_name,
                         eor.corp_name AS eor_corp_name,
                         @V_Param_Str AS parameters
              FROM       CapsPay.vw_tc_expense tce
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tce.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice invc ON invc.invoice_id = pb.invoice_id
                                                    AND invc.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = invc.invoice_group_id
                                                          AND invg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Project proj ON proj.project_id = invg.project_id
              LEFT JOIN  Capspay.Cl_Client cl ON cl.client_id = invg.client_id
              LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
              LEFT JOIN  Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
              LEFT JOIN  Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tce.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              LEFT JOIN  Capspay.Aa_Eor eor ON eor.eor_id = cl.eor_id
              LEFT JOIN  Capspay.Hg_Contract con ON con.contract_id = tch.contract_id
              LEFT JOIN  Capspay.Sys_Security_User sys_user ON sys_user.security_user_id = @P_User_Id
              WHERE      (@P_Client_Id IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@P_Project_Id IS NULL
                               OR proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id))
                         AND (@P_Batch_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To)
                         AND (@P_Ssn_From IS NULL
                               OR emp_master.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tce.expense_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (COALESCE(@P_Radio_Button, '') <> '1'
                               OR (con.am_contract_type NOT LIKE 'MVA2%'
                                   AND con.am_contract_type NOT LIKE 'MVA3%'
                                   AND con.am_contract_type NOT LIKE 'MVA4%'))
              --GROUP      BY
              --  cl.client_id,
              --  cl.client_name,
              --  cl_emp.am_employee_num,
              --  concat(cl_emp.last_name, ', ', cl_emp.first_name),
              --  sched_occ.occ_code,
              --  sched_occ.description,
              --  concat(COALESCE(sys_user.first_name, ''), ' ', COALESCE(sys_user.last_name, '')),
              --  eor.corp_name
              UNION ALL
              SELECT     cl.client_id AS ccustno,
                         cl.client_name AS ccompany,
                         cl_emp.am_employee_num AS cempno,
                         CONCAT(cl_emp.last_name, ', ', cl_emp.first_name) AS cempname,
                         sched_occ.occ_code AS cperftype,
                         sched_occ.description AS cperfdesc,
                         proj.project_id AS njobs,
                         tco.other_pay_date AS ndays,
                         CONCAT(COALESCE(sys_user.first_name, ''), ' ', COALESCE(sys_user.last_name, '')) AS user_name,
                         eor.corp_name AS eor_corp_name,
                         @V_Param_Str AS parameters
              FROM       CapsPay.vw_Tc_Other_Pay tco
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tco.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice invc ON invc.invoice_id = pb.invoice_id
                                                    AND invc.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = invc.invoice_group_id
                                                          AND invg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Project proj ON proj.project_id = invg.project_id
              LEFT JOIN  Capspay.Cl_Client cl ON cl.client_id = invg.client_id
              LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
              LEFT JOIN  Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
              LEFT JOIN  Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tco.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              LEFT JOIN  Capspay.Aa_Eor eor ON eor.eor_id = cl.eor_id
              LEFT JOIN  Capspay.Hg_Contract con ON con.contract_id = tch.contract_id
              LEFT JOIN  Capspay.Sys_Security_User sys_user ON sys_user.security_user_id = @P_User_Id
              WHERE      (@P_Client_Id IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@P_Project_Id IS NULL
                               OR proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id))
                         AND (@P_Batch_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To)
                         AND (@P_Ssn_From IS NULL
                               OR emp_master.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tco.other_pay_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (COALESCE(@P_Radio_Button, '') <> '1'
                               OR (con.am_contract_type NOT LIKE 'MVA2%'
                                   AND con.am_contract_type NOT LIKE 'MVA3%'
                                   AND con.am_contract_type NOT LIKE 'MVA4%'))
             --GROUP      BY
             --  cl.client_id,
             --  cl.client_name,
             --  cl_emp.am_employee_num,
             --  concat(cl_emp.last_name, ', ', cl_emp.first_name),
             --  sched_occ.occ_code,
             --  sched_occ.description,
             --  concat(COALESCE(sys_user.first_name, ''), ' ', COALESCE(sys_user.last_name, '')),
             --  eor.corp_name
             ) AS emp
      GROUP  BY
        ccustno,
        ccompany,
        cempno,
        cempname,
        cperftype,
        cperfdesc,
        user_name,
        eor_corp_name,
        parameters
      ORDER  BY
        cempname
  END

GO 
