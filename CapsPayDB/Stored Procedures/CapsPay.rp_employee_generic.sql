SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_employee_generic] @P_Client_Id             VARCHAR(Max),
                                                @P_Project_Id            VARCHAR(Max),
                                                @P_Invoice_Group_Id_From BIGINT,
                                                @P_Invoice_Group_Id_To   BIGINT,
                                                @P_Invoice_From          BIGINT,
                                                @P_Invoice_To            BIGINT,
                                                @P_Batch_From            BIGINT,
                                                @P_Batch_To              BIGINT,
                                                @P_Ssn_From              VARCHAR(10),
                                                @P_Ssn_To                VARCHAR(10),
                                                @P_Work_State            VARCHAR(50),
                                                @P_Invoice_Date_From     DATE,
                                                @P_Invoice_Date_To       DATE,
                                                @P_Work_Date_From        DATE,
                                                @P_Work_Date_To          DATE,
                                                @P_Birth_Date_From       DATE,
                                                @P_Birth_Date_To         DATE,
                                                @P_Radio_Button          VARCHAR(25),-- 'All', 'Paid', 'Not Paid'
                                                @P_Aggregate_By          VARCHAR(50),
                                                @P_Order_By              VARCHAR(50),
                                                @P_Print_Params          SMALLINT,
                                                @P_Eor_Id                TINYINT,
                                                @P_User_Id               INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Param_Str VARCHAR(Max)
      DECLARE @V_User_Name VARCHAR(100)
      DECLARE @V_Eor_Id VARCHAR(100)
      DECLARE @V_Report_Title VARCHAR(50)
      DECLARE @V_Sql NVARCHAR(Max);
	  DECLARE @V_Employees INT
      DECLARE @V_Min_Work_Date DATE
      DECLARE @V_Max_Work_Date DATE
      DECLARE @V_Date_Diff INT
      DECLARE @I INT=0
      DECLARE @J INT=0

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_Id_From = NULL
            SET @P_Invoice_Group_Id_To = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Ssn_From = NULL
            SET @P_Ssn_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Birth_Date_From = NULL
            SET @P_Birth_Date_To = NULL
            SET @P_Radio_Button = 'All'
            SET @P_Aggregate_By = 'EOR Employee'
            SET @P_Order_By = 'SSN'
            SET @P_Print_Params = 1
            SET @P_Eor_Id = 1
            SET @P_User_Id = 8
        END

      SET @V_Param_Str = ''

      IF @P_Radio_Button IS NULL
        SET @P_Radio_Button= 'All'

		      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ',(SELECT STUFF((SELECT DISTINCT
                                                                                                   concat(';', icl.Am_Customer_Num)
                                                                                            FROM   Capspay.Cl_Client icl
                                                                                            JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                            ORDER  BY
                                                                                             concat(';', icl.Am_Customer_Num)
                                                                                            FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Project: ',  (SELECT DISTINCT
                                                                                      STUFF((SELECT DISTINCT
                                                                                                    concat(';', icl.proj_name)
                                                                                             FROM   Capspay.Cl_Project icl
                                                                                             JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                             ORDER  BY
                                                                                              concat(';', icl.proj_name)
                                                                                             FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_Str =concat(@V_Param_Str, 'SSN: ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Ssn_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Work_State IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Work State: ', @P_Work_State, ';    ')

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Work Date: ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Birth_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Birth Date: ', format(CONVERT(DATE, @P_Birth_Date_From), 'MM/dd/yyyy'))

            IF @P_Birth_Date_To IS NOT NULL
               AND @P_Birth_Date_To != @P_Birth_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Birth_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Radio_Button IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Paid/Unpaid: ', iif(@P_Radio_Button='true','Yes','No'), ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Order_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Order By: ', @P_Order_By, ';    ')

      --  -----------------------------------
      --  Variables/Temp tables 
      --  -----------------------------------
      --
      --  variables 
      --
      SET @V_User_Name = (SELECT concat(isnull((usr.first_name), ''), ' ', isnull((usr.last_name), ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Eor_Id = (SELECT corp_name
                       FROM   Capspay.Aa_Eor
                       WHERE  eor_id = @P_Eor_Id
                              AND is_deleted = 0)
      SET @V_Report_Title = 'EMPLOYEE LISTING'

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;



      CREATE TABLE #treport
        (
           aggregateby    VARCHAR(100),
           ideor_employee BIGINT,
           client_name    VARCHAR(100),
           project_name   VARCHAR(75),
           employee_name  VARCHAR(75),
           ssn            VARCHAR(15),
           ssn_masked     VARCHAR(15),
           gender         CHAR(1),
           birthdate      DATE,
           hiredate       DATE,
           address        VARCHAR(150),
           corp_name      VARCHAR(100),
           fed_id         VARCHAR(50),
           res_state      VARCHAR(50),
           filing_status  VARCHAR(50),
           num_allowances VARCHAR(50),
           workdays       DECIMAL(10, 0),
           workdates      VARCHAR(1024),
           last_pay_date  DATE,
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      SELECT *
      INTO   #tmpkeys
      FROM   (SELECT     ps.eor_employee_id,
                         MAX(cl.client_id) AS idClient,
                         MAX(proj.project_id) AS idProject,
                         MAX(ps.pay_sheet_id) AS max_idPay_sheet,
                         MAX(ps.pay_date) AS max_pay_date,
                         COUNT(tcg.work_start_date) AS workdays,
						 tcg.Work_Start_Date AS Work_Start_Date,
						 tcg.Work_End_Date AS Work_End_Date,
                         concat((isnull(concat(MAX(ps.last_name), ', '), '')), isnull(MAX(ps.first_name), ''), isnull(concat(' ', MAX(ps.middle_initial)), '')) AS employee_name,
                         CASE
                           WHEN LEN(isnull(MAX(ps.ssn), '')) > 8 THEN
                             STUFF((STUFF(MAX(ps.ssn), 4, 0, '-')), 7, 0, '-')
                           ELSE
                             MAX(ps.ssn)
                         END AS SSN,
                         concat('xxx-xx-', SUBSTRING(MAX(ps.ssn), 6, 4))AS SSN_masked,
                         MAX(ps.eor_loan_out_corp_id) AS ideor_loan_out_corp,
                         MAX(ps.eor_employee_w4_fed_id) AS ideor_employee_w4_fed,
                         MAX(ps.eor_employee_address_res_id) AS ideor_employee_address_res
              FROM       Capspay.Ps_Pay_Sheet ps
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
              INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                        AND 0 = ig.is_deleted
              INNER JOIN Capspay.Pr_Invoice inv ON ps.invoice_group_id = inv.invoice_group_id
                                                   AND 0 = inv.is_deleted
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND 0 = pb.is_deleted
              INNER JOIN Capspay.Cl_Project Proj ON pb.project_id = proj.project_id
                                                    AND Proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
              WHERE      @P_Radio_Button != 'Not Paid'
                         AND (ig.eor_id = @P_Eor_Id
                              AND (@P_Ssn_From IS NULL
                                    OR (ps.ssn >= @P_Ssn_From
                                        AND ps.ssn <= @P_Ssn_To))
                              AND (@P_Work_State IS NULL
                                    OR (tcg.work_state = @P_Work_State))
                              AND (@P_Invoice_Group_Id_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT *
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT *
                                                            FROM   #tmp_project_id)))
                              AND (@P_Batch_From IS NULL
                                    OR (pb.batch_id >= @P_Batch_From
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (@P_Work_Date_From IS NULL
                                    OR (tcg.work_start_date >= @P_Work_Date_From
                                        AND tcg.work_end_date <= @P_Work_Date_To))
                              AND (@P_Birth_Date_From IS NULL
                                    OR (emp_master.birth_date >= @P_Birth_Date_From
                                        AND emp_master.birth_date <= @P_Birth_Date_To))
                              AND tcg.actual_work_hours != 0
                              AND ig.is_finalized = 1
                              AND ig.is_deleted = 0)
              GROUP      BY
                ps.eor_employee_id,
				tcg.Work_Start_Date,
				tcg.Work_End_Date

              UNION --  in a client or project, but no pay_sheet (only when client or project is specified)
              SELECT     emp.eor_employee_id,
                         MAX(cl.client_id) AS idClient,
                         MAX(proj_emp.project_id) AS idProject,
                         NULL AS max_idPay_sheet,
                         NULL AS max_pay_date,
                         0 AS workdays,
						 NULL AS Work_Start_Date,
						 NULL AS Work_End_Date,
                         concat((isnull(concat(MAX(emp_master.last_name), ', '), '')), isnull(MAX(emp_master.first_name), ''), (isnull(concat(' ', MAX(emp_master.middle_initial)), ''))) AS
                         employee_name
                         ,
                         CASE
                           WHEN LEN(isnull(MAX(emp_master.ssn), '')) > 8 THEN
                             STUFF((STUFF(MAX(emp_master.ssn), 4, 0, '-')), 7, 0, '-')
                           ELSE
                             MAX(emp_master.ssn)
                         END AS SSN,
                         concat('xxx-xx-', SUBSTRING(MAX(emp_master.ssn), 6, 4)) AS SSN_masked,
                         NULL AS ideor_loan_out_corp,
                         -- MAX(emp_master) AS ideor_loan_out_corp,
                         MAX(w4_fed.eor_employee_w4_fed_id) AS ideor_employee_w4_fed,
                         MAX(emp_addr.eor_employee_address_id) AS ideor_employee_address
              FROM       Capspay.Cl_Project proj
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj.project_id = proj_emp.project_id
                                                                 AND proj_emp.is_deleted = 0
              INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                       AND cl_emp.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
              LEFT JOIN  Capspay.Ps_Pay_Sheet ps ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND ps.is_deleted = 0
              --  W4 Fed
              LEFT JOIN  (SELECT     w4_fed_max.eor_employee_id,
                                     MAX(w4_fed_max.effective_date) AS max_effective_date
                          FROM       Capspay.Em_Project_Employee proj_emp
                          INNER JOIN Capspay.Cl_Project proj ON proj_emp.project_id = proj.project_id
                                                                AND proj.is_deleted = 0
                          INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                             AND cl.is_deleted = 0
                          INNER JOIN Capspay.Em_Employee emp ON proj_emp.employee_id = emp.employee_id
                                                                AND emp.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4_fed_max ON emp.eor_employee_id = w4_fed_max.eor_employee_id
                                                                                  AND w4_fed_max.is_deleted = 0
                          WHERE      (cl.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)
                                       OR proj.project_id IN (SELECT *
                                                              FROM   #tmp_project_id)
                                       OR (emp.ssn >= @P_Ssn_From
                                           AND emp.ssn <= @P_Ssn_To))
                                     AND CONVERT(DATE, w4_fed_max.effective_date) <= CONVERT(DATE, GETDATE())
                          GROUP      BY
                           w4_fed_max.eor_employee_id) w4_effective ON emp.eor_employee_id = w4_effective.eor_employee_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON w4_effective.eor_employee_id = w4_fed.eor_employee_id
                                                                  AND w4_effective.max_effective_date = w4_fed.effective_date
              --  address
              LEFT JOIN  (SELECT     emp_addr.eor_employee_id,
                                     MAX(emp_addr.effective_date) AS max_effective_date
                          FROM       Capspay.Em_Project_Employee proj_emp
                          INNER JOIN Capspay.Cl_Project proj ON proj_emp.project_id = proj.project_id
                                                                AND proj.is_deleted = 0
                          INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                             AND cl.is_deleted = 0
                          INNER JOIN Capspay.Em_Employee emp ON proj_emp.employee_id = emp.employee_id
                                                                AND emp.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON emp.eor_employee_id = emp_addr.eor_employee_id
                                                                                 AND emp_addr.is_deleted = 0
                          WHERE      (cl.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)
                                       OR proj.project_id IN (SELECT *
                                                              FROM   #tmp_project_id)
                                       OR (emp.ssn >= @P_Ssn_From
                                           AND emp.ssn <= @P_Ssn_To)
                                          AND emp_addr.addr_type = 'P'
                                          AND CONVERT(DATE, emp_addr.effective_date) <= CONVERT(DATE, GETDATE()))
                          GROUP      BY
                           emp_addr.eor_employee_id) eor_emp_addr_effective ON emp.eor_employee_id = eor_emp_addr_effective.eor_employee_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON eor_emp_addr_effective.eor_employee_id = emp_addr.eor_employee_id
                                                                     AND eor_emp_addr_effective.max_effective_date = emp_addr.effective_date
                                                                     AND emp_addr.addr_type = 'P'
                                                                     AND emp_addr.is_deleted = 0
              WHERE      @P_Radio_Button != 'Paid'
                         AND (cl.client_id IN(SELECT * FROM #tmp_client_id)
                               OR proj.project_id IN (SELECT * FROM #tmp_project_id)
                               OR (emp_master.ssn >= @P_Ssn_From
                                   AND emp_master.ssn <= @P_Ssn_To))
                         AND (@P_Birth_Date_From IS NULL
                               OR (emp_master.birth_date >= @P_Birth_Date_From
                                   AND emp_master.birth_date <= @P_Birth_Date_To))
                         AND ps.pay_sheet_id IS NULL
                         --AND emp.ideor = @P_Eor_Id
                         AND proj.is_deleted = 0
              GROUP      BY
                emp.eor_employee_id) AS TabAl



				      SELECT Eor_Employee_Id,
             work_start_date AS min_work_date,
             work_end_date AS max_work_date,
             row_number()
               OVER(
                 ORDER BY Eor_Employee_Id) AS rownum
      INTO   #tmp_pay_sheet_emp_work_dates
      FROM   #tmpkeys

	  CREATE TABLE #generic_gross_dates_stuff
        (
           eor_employee_id    BIGINT,
           work_start_date DATE,
           dt              INT,
           dm              INT,
           dy              INT
        )

      SET @V_Employees=(SELECT COUNT(*)
                         FROM   #tmp_pay_sheet_emp_work_dates)

      WHILE @J <= @V_Employees
        BEGIN
            SELECT @V_Min_Work_Date = min_work_date,
                   @V_Max_Work_Date = max_work_date
            FROM   #tmp_pay_sheet_emp_work_dates
            WHERE  rownum = @J

            SET @V_Date_Diff= DATEDIFF(Day, @V_Min_Work_Date, @V_Max_Work_Date)

            WHILE @I <= @V_Date_Diff
              BEGIN
                  INSERT INTO #generic_gross_dates_stuff
                  SELECT DISTINCT
                         Eor_Employee_Id,
                         DATEADD(Day, @I, @V_Min_Work_Date),
                         DATENAME(Day, DATEADD(Day, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(Day, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(Day, @I, @V_Min_Work_Date)) AS dy
                  FROM   #tmp_pay_sheet_emp_work_dates
                  WHERE  rownum = @J

                  SET @I=@I + 1
              END

            SET @I=0
            SET @J=@J + 1
        END

      SELECT DISTINCT
             *
      INTO   #generic_dates_stuff
      FROM   #generic_gross_dates_stuff

      SELECT DISTINCT
             t2.eor_employee_id,
             dense_rank()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,
             concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.eor_employee_id = t2.eor_employee_id
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR Xml Path('')), 1, 1, '')) AS returnval
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2

      SELECT DISTINCT
             t2.eor_employee_id,
             dense_rank()
               OVER(
                 ORDER BY dy) AS rk,
             concat(STUFF((SELECT concat(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.eor_employee_id = t2.eor_employee_id
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR Xml Path('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2
	 
      SELECT DISTINCT
             t2.eor_employee_id,
             STUFF((SELECT concat(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.eor_employee_id = t2.eor_employee_id
                    ORDER  BY
                     rk
                    FOR Xml Path('')), 1, 1, '') AS returnval
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2



      --  -----------------------------------
      --  output table 
      --  -----------------------------------
      INSERT #treport
             (aggregateby,
              ideor_employee,
              client_name,
              project_name,
              employee_name,
              ssn,
              ssn_masked,
              gender,
              birthdate,
              hiredate,
              address,
              corp_name,
              fed_id,
              res_state,
              filing_status,
              num_allowances,
              workdays,
              workdates,
              last_pay_date,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     MAX(CASE
                       WHEN @P_Aggregate_By = 'EOR Employee' THEN
                         #tmpkeys.ssn
                       WHEN @P_Aggregate_By = 'Client Employee' THEN
                         cl.client_name
                       WHEN @P_Aggregate_By = 'Project Employee' THEN
                         proj.proj_name
                       ELSE
                         #tmpkeys.ssn
                     END) AS aggregateBy,
                 MAX(#tmpkeys.eor_employee_id) AS ideor_employee,
                 MAX(cl.client_name) AS client_name,
                 MAX(proj.proj_name) AS project_name,
                 MAX(#tmpkeys.employee_name) AS employee_name,
                 #tmpkeys.ssn,
                 MAX(#tmpkeys.ssn_masked) AS SSN_masked,
                 MAX(emp_master.gender) AS gender,
                 MAX(emp_master.birth_date) AS birth_date,
                 MAX(eor_emp.eor_hire_date) AS hire_date,
                 MAX(concat(isnull(eor_emp_addr.addr_line_1, NULL), (CASE
                                                                       WHEN (isnull(eor_emp_addr.addr_line_2, '') = '') THEN
                                                                         ', '
                                                                       ELSE
                                                                         concat(' ', eor_emp_addr.addr_line_2, ', ')
                                                                     END), isnull(eor_emp_addr.city, ''), ', ', isnull(eor_emp_addr.state, ''), ' ', isnull(eor_emp_addr.zip, ''), ' ', (CASE
                                                                                                                                                                                           WHEN (
                         isnull(eor_emp_addr.country, 'US') = 'US') THEN
                                                                                                                                                                                             ''
                                                                                                                                                                                           ELSE
      eor_emp_addr.country
      END))) AS address,
      MAX(loan_out.corp_name) AS corp_name,
      MAX(loan_out.fed_id) AS fed_id,
      MAX(eor_emp_addr.state) AS res_state,
      MAX(w4lu.description) AS filing_status,
      MAX(w4_fed.num_allowances) AS num_allowances,
      COUNT(#tmpkeys.workdays) AS workdays,
      MAX(work_days.returnval) AS workdates,
      MAX(#tmpkeys.max_pay_date) AS last_pay_date,
      @V_User_Name AS AM_cReportUser,
      @V_Eor_Id AS AM_cCompany,
      @V_Report_Title AS AM_cTitle,
      CASE
      WHEN @P_Print_Params = 1 THEN
      @V_Param_Str
      ELSE
      ''
      END
      FROM       #tmpkeys
      LEFT JOIN  Capspay.Ps_Pay_Sheet ps ON #tmpkeys.max_idpay_sheet = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON #tmpkeys.idclient = cl.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON #tmpkeys.idproject = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON #tmpkeys.eor_employee_id = eor_emp.eor_employee_id
                                                    AND eor_emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON #tmpkeys.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
                                                          AND loan_out.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON #tmpkeys.ideor_employee_w4_fed = w4_fed.eor_employee_w4_fed_id
      LEFT JOIN  Capspay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND w4lu.value = w4_fed.filing_status
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON #tmpkeys.ideor_employee_address_res = eor_emp_addr.eor_employee_address_id
	  LEFT JOIN  #generic_dates_stuff4 work_days ON work_days.eor_employee_id = #tmpkeys.Eor_Employee_Id
      GROUP      BY
        #tmpkeys.ssn,
        CASE
          WHEN @P_Aggregate_By = 'EOR Employee' THEN
            #tmpkeys.ssn
          WHEN @P_Aggregate_By = 'Client Employee' THEN
            cl.am_customer_num
          WHEN @P_Aggregate_By = 'Project Employee' THEN
            proj.proj_name
          ELSE
            #tmpkeys.ssn
        END

      --@V_User_Name,@V_Eor_Id,@V_Report_Title
      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT *
      FROM   #treport
      ORDER  BY
        employee_name

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;
  END 


GO
