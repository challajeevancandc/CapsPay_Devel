SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_terminated_emp_aeg] @P_Client_Ids     VARCHAR(MAX),
                                           @P_Term_Date_From VARCHAR(50),
                                           @P_Term_Date_To   VARCHAR(50),
                                           @P_Sort_By        VARCHAR(50),
                                           @P_Eor_Id         BIGINT,
                                           @P_User_Id        BIGINT,
                                           @P_Print_Params   SMALLINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Swgv_Param_Str VARCHAR(8000)
      DECLARE @Sql NVARCHAR(MAX);

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Client_Ids = 'ANONYMOUS CONTENT - ANON01'
            SET @P_Term_Date_From = NULL
            SET @P_Term_Date_To = NULL
            SET @P_Sort_By = 'Invoice #'
            SET @P_Eor_Id = '1'
            SET @P_User_Id = '8'
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Swgv_Param_Str = ''

      IF @P_Eor_Id IS NOT NULL
        SET @Swgv_Param_Str = CONCAT(@Swgv_Param_Str, 'Corp: ', (SELECT corp_name
                                                                 FROM   Capspay.Aa_Eor
                                                                 WHERE  eor_id = @P_Eor_Id), ';    ')

      IF @P_Client_Ids IS NOT NULL
        BEGIN
            SET @Swgv_Param_Str = CONCAT(@Swgv_Param_Str, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            CONCAT(';', icl.am_customer_num)
                                                                                     FROM   Capspay.Cl_Client icl
                                                                                     JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                     ORDER  BY
                                                                                      CONCAT(';', icl.am_customer_num)
                                                                                     FOR XML PATH ('')), 1, 1, '') AS customerNumber), ';    ')
        END

      IF @P_Term_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Param_Str = CONCAT(@Swgv_Param_Str, 'Term Date: ', FORMAT(CONVERT(DATE, @P_Term_Date_From), 'MM/dd/yyyy'))

            IF @P_Term_Date_To IS NOT NULL
               AND @P_Term_Date_To != @P_Term_Date_From
              SET @Swgv_Param_Str = CONCAT(@Swgv_Param_Str, ' to ', FORMAT(CONVERT(DATE, @P_Term_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Param_Str = CONCAT(@Swgv_Param_Str, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @Swgv_Param_Str = CONCAT(@Swgv_Param_Str, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @Swgv_Param_Str = CONCAT(@Swgv_Param_Str, ';    ')

      IF OBJECT_ID('tempdb..#tmp_tWorking') IS NOT NULL
        DROP TABLE #tmp_tworking

      IF OBJECT_ID('tempdb..#tmp_tFinal') IS NOT NULL
        DROP TABLE #tmp_tfinal

      -- Create working table
      CREATE TABLE #tmp_tworking
        (
           ccustno        VARCHAR(50),
           ccompany       VARCHAR(100),
           ctermperiod    VARCHAR(50),-- This is concatenation of pTermDate_from and pTermDate_to.
           cempno         VARCHAR(50),-- Unused
           cssn           VARCHAR(25),
           cempname       VARCHAR(50),
           chomediv       VARCHAR(50),
           chomedept      VARCHAR(50),
           dlastworkdate  DATE,
           dterminate     DATE,
           ctermreas      VARCHAR(50),
           ideor_employee BIGINT,
           idclient       BIGINT,
           idproject      BIGINT,
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(MAX)
        )

      INSERT INTO #tmp_tworking
                  (ccustno,
                   ccompany,
                   ctermperiod,
                   cempno,
                   cssn,
                   cempname,
                   chomediv,
                   chomedept,
                   dlastworkdate,
                   dterminate,
                   ctermreas,
                   ideor_employee,
                   idclient,
                   idproject,
                   -- additional columns for AM variables    
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT     cl.am_customer_num AS ccustno,
                 cl.client_name AS ccompany,
                 CONCAT(FORMAT(CONVERT(DATE, @P_Term_Date_From), 'MM/dd/yyyy'), '-', FORMAT(CONVERT(DATE, @P_Term_Date_To), 'MM/dd/yyyy')) AS ctermperiod,
                 cl_emp.am_employee_num AS cempno,
                 CONCAT('xxx', '-', 'xx', '-', ISNULL(SUBSTRING(emp_master.ssn, 6, 4), 'xxxx')) AS cssn,
                 CONCAT(emp_master.last_name, ', ', emp_master.first_name, ', ', emp_master.middle_initial) AS cempname,
                 emp_master.home_division AS cHomediv,
                 emp_master.home_department AS chomeDept,
                 NULL AS dLastWorkDate,-- This field is set in tFinal
                 emp.term_date AS dterminate,-- This filed has null values in eo_eor_employee.
                 NULL AS ctermreas,-- This field is to be created at later, Manus D. has been aware of this.
                 emp.eor_employee_id,
                 proj.client_id,
                 proj.project_id,
                 -- additional columns for AM variables
                 CONCAT(ISNULL(usr.first_name, ''), ' ', ISNULL(usr.last_name, '')) AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 'Terminated Employees Report (AEG)' AS AM_cTitle,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @Swgv_Param_Str
                   ELSE
                     ''
                 END AS paramStr
      FROM       Capspay.Eo_Eor_Employee emp
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      LEFT JOIN  Capspay.Em_Employee cl_emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                               AND cl_emp.is_deleted = 0
                                               AND emp.is_deleted = 0
      LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                         AND proj_emp.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project proj ON proj_emp.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Eor eor ON emp.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
                                                  AND usr.is_deleted = 0
      WHERE      emp.eor_id = @P_Eor_Id
                 AND emp.status = 'T'
                 AND (cl.client_id IS NULL
                       OR cl.client_id IN (SELECT *
                                           FROM   #tmp_client_id))
                 AND (emp.term_date IS NULL
                       OR @P_Term_Date_From IS NULL
                       OR emp.term_date BETWEEN @P_Term_Date_From AND @P_Term_Date_To)

      -- Create final report table
      CREATE TABLE #tmp_tfinal
        (
           ccustno        VARCHAR(50),
           ccompany       VARCHAR(100),
           ctermperiod    VARCHAR(50),-- This is concatenation of pTermDate_from and pTermDate_to.
           cempno         VARCHAR(50),-- Unused
           cssn           VARCHAR(25),
           cempname       VARCHAR(50),
           chomediv       VARCHAR(50),
           chomedept      VARCHAR(50),
           dlastworkdate  DATE,
           dterminate     DATE,
           ctermreas      VARCHAR(50),
           -- additional columns for AM variables    
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      INSERT INTO #tmp_tfinal
                  (ccustno,
                   ccompany,
                   ctermperiod,
                   cempno,
                   cssn,
                   cempname,
                   chomediv,
                   chomedept,
                   dlastworkdate,
                   dterminate,
                   ctermreas,
                   -- additional columns for AM variables    
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT    tw.ccustno,
                tw.ccompany,
                tw.ctermperiod,
                tw.cempno,
                tw.cssn,
                tw.cempname,
                tw.chomediv,
                tw.chomedept,
                max_work.most_recent AS dLastWorkDate,
                tw.dterminate,
                tw.ctermreas,
                -- additional columns for AM variables    
                tw.am_creportuser,
                tw.am_ccompany,
                tw.am_ctitle,
                tw.paramstr
      FROM      #tmp_tworking tw
      LEFT JOIN(SELECT     tch.eor_employee_id,
                           cp.client_id,
                           cp.project_id,
                           MAX(tcg.work_end_date) AS most_recent
                FROM       CapsPay.vw_tc_timecard_gross tcg
                INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                             AND tch.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ISNULL(tch.eor_employee_id, 0)
                                                          AND emp.is_deleted = 0
                INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                  AND pb.is_deleted = 0
                INNER JOIN Capspay.Cl_Project cp ON cp.project_id = pb.project_id
                                                    AND cp.is_deleted = 0
                                                    AND tch.eor_employee_id IS NOT NULL
                WHERE      (@P_Client_Ids IS NULL
                             OR cp.client_id IN (SELECT *
                                                 FROM   #tmp_client_id))
                           AND (@P_Term_Date_From IS NULL
                                 OR emp.term_date BETWEEN @P_Term_Date_From AND @P_Term_Date_To)
                GROUP      BY
                 tch.eor_employee_id,
                 cp.client_id,
                 cp.project_id) max_work ON tw.ideor_employee = max_work.eor_employee_id
                                            AND tw.idclient = max_work.client_id
                                            AND tw.idproject = max_work.project_id

      SELECT *
      FROM   #tmp_tfinal
      ORDER  BY
        ccustno,
        cempname

      IF OBJECT_ID('tempdb..#tmp_tWorking') IS NOT NULL
        DROP TABLE #tmp_tworking

      IF OBJECT_ID('tempdb..#tmp_tFinal') IS NOT NULL
        DROP TABLE #tmp_tfinal
  END

GO 
