CREATE PROCEDURE [CapsPay].[rp_wagedailybrk]@P_Client_Id              VARCHAR(Max),
                                            @P_Client_Prod_Job_Num_Id VARCHAR(Max),
                                            @P_Batch_Id_From          BIGINT,
                                            @P_Batch_Id_To            BIGINT,
                                            @P_Check_Date_From        DATE,
                                            @P_Check_Date_To          DATE,
                                            @P_Work_Date_From         DATE,
                                            @P_Work_Date_To           DATE,
                                            @P_Radio_Button           VARCHAR(3),
                                            @P_Sort_By                VARCHAR(50),
                                            @P_Eor_Id                 TINYINT,
                                            @P_User_Id                INT,
                                            @P_Print_Params           SMALLINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --Handling empty string and zeoroes
      IF @P_Client_Id = ''
        SET @P_Client_Id = NULL;

      IF @P_Client_Prod_Job_Num_Id = ''
        SET @P_Client_Prod_Job_Num_Id = NULL;

      IF @P_Batch_Id_From = 0
        SET @P_Batch_Id_From = NULL;

      IF @P_Batch_Id_To = 0
        SET @P_Batch_Id_To = NULL;

      IF @P_Check_Date_From = ''
        SET @P_Check_Date_From = NULL;

      IF @P_Check_Date_To = ''
        SET @P_Check_Date_To = NULL;

      IF @P_Work_Date_From = ''
        SET @P_Work_Date_From = NULL;

      IF @P_Work_Date_To = ''
        SET @P_Work_Date_To = NULL;

      IF @P_Radio_Button = ''
        SET @P_Radio_Button = NULL;

      -- Handling To params
      IF @P_Batch_Id_To IS NULL
        SET @P_Batch_Id_To = @P_Batch_Id_From;

      DECLARE @Swgv_Paramstr VARCHAR(Max)
      DECLARE @Sql NVARCHAR(Max);

      CREATE TABLE #tmp_client_id
        (
           client_id BIGINT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_job_num
        (
           job_num VARCHAR(100)
        );

      SET @Sql = 'INSERT INTO #tmp_job_num Select '
                 + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF COALESCE(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Client_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = NULL
            SET @P_Batch_Id_From = NULL
            SET @P_Batch_Id_To = NULL
            SET @P_Check_Date_From = '2011-10-01'
            SET @P_Check_Date_To = '2011-12-31'
            SET @P_Work_Date_From = '2011-07-01'
            SET @P_Work_Date_To = '2011-12-31'
            SET @P_Radio_Button = 'Yes'
            SET @P_Sort_By = 'Job #'
            SET @P_Eor_Id = '1'
            SET @P_User_Id = '8'
            SET @P_Print_Params = '1'
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Swgv_Paramstr = ''

      IF @P_Eor_Id IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Corp: ', (SELECT corp_name
                                                               FROM   Capspay.Aa_Eor
                                                               WHERE  eor_id = @P_Eor_Id), ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                          concat(';', icl.am_customer_num)
                                                                                   FROM   Capspay.Cl_Client icl
                                                                                   JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                   ORDER  BY
                                                                                    concat(';', icl.am_customer_num)
                                                                                   FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      SET @P_Client_Prod_Job_Num_Id=''''
                                    + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ''',''')
                                    + ''''

      IF @P_Client_Prod_Job_Num_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Job: ', @P_Client_Prod_Job_Num_Id, ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Batch #: ', @P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Batch_Id_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Check Date: ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work Date: ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @P_Radio_Button IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Display Work Start Date: ', @P_Radio_Button)
      ELSE
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')

      IF @P_Sort_By IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')

      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tmp_final') IS NOT NULL
        DROP TABLE #tmp_final

      -- Set up tFinal
      CREATE TABLE #tmp_final
        (
           client_name    VARCHAR(100),
           proj_name      VARCHAR(45),
           dworkstart     DATE,
           dworkend       DATE,
           cempname       VARCHAR(100),
           cfname         VARCHAR(30),-- For group by and order by statement below
           clname         VARCHAR(30),-- For group by and order by statement below
           cinitial       VARCHAR(25),-- For group by and order by statement below
           cempno         VARCHAR(100),-- For group by and order by statement below
           ssn            VARCHAR(50),
           performance    VARCHAR(45),
           cp001col       VARCHAR(45),
           cp005col       VARCHAR(45),
           cp010col       VARCHAR(45),
           cp015col       VARCHAR(45),
           cp020col       VARCHAR(45),
           cp025col       VARCHAR(45),
           cp030col       VARCHAR(45),
           st             DECIMAL(16, 2),
           ot             DECIMAL(16, 2),
           dt             DECIMAL(16, 2),
           mp             DECIMAL(16, 2),
           bump           DECIMAL(16, 2),
           wardrobe       DECIMAL(16, 2),
           mileage        DECIMAL(16, 2),
           llworkstart    SMALLINT,
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (SELECT     cl.client_id AS idclient,
                         proj.project_id AS idProject,
                         tch.pay_sheet_id AS idpay_sheet,
                         tch.batch_id AS idbatch,
                         tcg.work_start_date,
                         tcg.work_end_date,
                         tcg.g_gross AS pay_amount,
                         pt.description,
                         pt.is_overtime_pay,
                         pt.is_regular_pay,
                         sched_occ.description AS occ_description
              FROM       Capspay.Tc_Timecard_Gross tcg
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0 AND tcg.Is_Deleted=0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
              INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@P_Client_Id IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@P_Batch_Id_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tcg.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND sched_occ.occ_code IN ('EX', 'SI')
              UNION ALL
              SELECT     cl.client_id,
                         proj.project_id,
                         tch.pay_sheet_id,
                         tch.batch_id,
                         tce.expense_date AS Work_Start_Date,
                         tce.expense_date AS Work_End_Date,
                         tce.expense_amount AS pay_amount,
                         pt.[description],
                         pt.is_overtime_pay,
                         pt.is_regular_pay,
                         sched_occ.description AS occ_description
              FROM       Capspay.Tc_Expense tce
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0 AND tce.Is_Deleted=0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tce.schedule_occupation_id
              INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tce.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@P_Client_Id IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@P_Batch_Id_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tce.expense_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND sched_occ.occ_code IN ('EX', 'SI')
              UNION ALL
              SELECT     cl.client_id AS idclient,
                         proj.project_id AS idProject,
                         tch.pay_sheet_id AS idpay_sheet,
                         tch.batch_id AS idbatch,
                         tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_total_gross AS pay_amount,
                         pt.description,
                         pt.is_overtime_pay,
                         pt.is_regular_pay,
                         sched_occ.description AS occ_description
              FROM       Capspay.Tc_Other_Pay tco
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                           AND tch.is_deleted = 0 AND tco.Is_Deleted=0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tco.schedule_occupation_id
              INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tco.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@P_Client_Id IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@P_Batch_Id_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tco.other_pay_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND sched_occ.occ_code IN ('EX', 'SI')) AS a

      INSERT INTO #tmp_final
                  (client_name,
                   proj_name,
                   dworkstart,
                   dworkend,
                   cempname,
                   cfname,
                   clname,
                   cinitial,
                   cempno,
                   ssn,
                   performance,
                   cp001col,
                   cp005col,
                   cp010col,
                   cp015col,
                   cp020col,
                   cp025col,
                   cp030col,
                   st,
                   ot,
                   dt,
                   mp,
                   bump,
                   wardrobe,
                   mileage,
                   llworkstart,
                   -- additional columns for AM variables
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT client_name,
             proj_name,
             dworkstart,
             dworkend,
             concat(last_name, ', ', first_name, ' ', middle_initial) AS cempname,
             first_name AS cfname,
             last_name AS clname,
             middle_initial AS cinitial,
             am_employee_num AS cempno,
             ssn,
             performance,
             'ST' AS cP001col,
             'OT' AS cP005col,
             'DT' AS cP010col,
             'MP' AS cP015col,
             'Bump' AS cP020col,
             'Wardrobe' AS cP025col,
             'Mileage' AS cP030col,
             SUM(st),
             SUM(ot),
             SUM(dt),
             SUM(mp),
             SUM(bump),
             SUM(wardrobe),
             SUM(mileage),
             CASE @P_Radio_Button
               WHEN 'Yes' THEN
                 1
               ELSE
                 0
             END AS llworkstart,
             -- additional columns for AM variables
             MAX(am_creportuser) AS AM_cReportUser,
             MAX(am_ccompany) AS AM_cReportUser,
             'Background Extras Daily Breakdown by Job' AS AM_cTitle,
             CASE @P_Print_Params
               WHEN 1 THEN
                 @Swgv_Paramstr
               ELSE
                 ''
             END AS paramStr
      FROM   (SELECT     DISTINCT
                         cl.client_name,
                         proj.proj_name,
                         emp_master.first_name,
                         emp_master.last_name,
                         emp_master.middle_initial,
                         cl_emp.am_employee_num,
                         concat('XXX', '-', 'XX', '-', COALESCE(SUBSTRING(emp_master.ssn, 6, 4), 'XXXX')) AS ssn,
                         amts.work_start_date AS dworkstart,
                         amts.work_end_date AS dworkend,
                         amts.occ_description AS performance,
                         CASE amts.desct
                           WHEN 1 THEN
                             amts.pay_amount
                           ELSE
                             0
                         END AS st,
                         CASE amts.desct
                           WHEN 2 THEN
                             amts.pay_amount
                           ELSE
                             0
                         END AS ot,
                         CASE amts.desct
                           WHEN 3 THEN
                             amts.pay_amount
                           ELSE
                             0
                         END AS dt,
                         CASE amts.desct
                           WHEN 4 THEN
                             amts.pay_amount
                           ELSE
                             0
                         END AS mp,
                         CASE amts.desct
                           WHEN 5 THEN
                             amts.pay_amount
                           ELSE
                             0
                         END AS bump,
                         CASE amts.desct
                           WHEN 6 THEN
                             amts.pay_amount
                           ELSE
                             0
                         END AS wardrobe,
                         CASE amts.desct
                           WHEN 7 THEN
                             amts.pay_amount
                           ELSE
                             0
                         END AS mileage,
                         -- additional columns for AM variables
                         concat(COALESCE(sys_user.first_name, ''), ' ', COALESCE(sys_user.last_name, '')) AS AM_cReportUser,
                         eor.corp_name AS AM_cCompany
              FROM       (
                         -- straight pay
                         SELECT gross_lines.idclient,
                                gross_lines.idproject,
                                gross_lines.idpay_sheet,
                                gross_lines.idbatch,
                                gross_lines.work_start_date,
                                gross_lines.work_end_date,
                                1 AS desct,
                                gross_lines.description,
                                gross_lines.occ_description,
                                gross_lines.pay_amount
                         FROM   #tmp_gross_lines gross_lines
                         WHERE  gross_lines.description = 'STRAIGHT-TIME'
                         UNION
                         -- overtime pay        
                         SELECT gross_lines.idclient,
                                gross_lines.idproject,
                                gross_lines.idpay_sheet,
                                gross_lines.idbatch,
                                gross_lines.work_start_date,
                                gross_lines.work_end_date,
                                2 AS desct,
                                gross_lines.description,
                                gross_lines.occ_description,
                                gross_lines.pay_amount
                         FROM   #tmp_gross_lines gross_lines
                         WHERE  gross_lines.is_overtime_pay = 1
                         UNION
                         -- Double time
                         SELECT gross_lines.idclient,
                                gross_lines.idproject,
                                gross_lines.idpay_sheet,
                                gross_lines.idbatch,
                                gross_lines.work_start_date,
                                gross_lines.work_end_date,
                                3 AS desct,
                                gross_lines.description,
                                gross_lines.occ_description,
                                gross_lines.pay_amount
                         FROM   #tmp_gross_lines gross_lines
                         WHERE  gross_lines.is_regular_pay = 1 AND gross_lines.description = 'DOUBLE-TIME'
                         UNION
                         -- meal penalty
                         SELECT gross_lines.idclient,
                                gross_lines.idproject,
                                gross_lines.idpay_sheet,
                                gross_lines.idbatch,
                                gross_lines.work_start_date,
                                gross_lines.work_end_date,
                                4 AS desct,
                                gross_lines.description,
                                gross_lines.occ_description,
                                gross_lines.pay_amount
                         FROM   #tmp_gross_lines gross_lines
                         WHERE  gross_lines.description = 'MEAL PENALTY'
                         UNION
                         -- bump
                         SELECT gross_lines.idclient,
                                gross_lines.idproject,
                                gross_lines.idpay_sheet,
                                gross_lines.idbatch,
                                gross_lines.work_start_date,
                                gross_lines.work_end_date,
                                5 AS desct,
                                gross_lines.description,
                                gross_lines.occ_description,
                                gross_lines.pay_amount
                         FROM   #tmp_gross_lines gross_lines
                         WHERE  gross_lines.description = 'BUMP'
                         UNION
                         -- wardrobe
                         SELECT gross_lines.idclient,
                                gross_lines.idproject,
                                gross_lines.idpay_sheet,
                                gross_lines.idbatch,
                                gross_lines.work_start_date,
                                gross_lines.work_end_date,
                                6 AS desct,
                                gross_lines.description,
                                gross_lines.occ_description,
                                gross_lines.pay_amount
                         FROM   #tmp_gross_lines gross_lines
                         WHERE  gross_lines.description = 'WARDROBE'
                          UNION
                          -- mileage
                          SELECT gross_lines.idclient,
                                 gross_lines.idproject,
                                 gross_lines.idpay_sheet,
                                 gross_lines.idbatch,
                                 gross_lines.work_start_date,
                                 gross_lines.work_end_date,
                                 7 AS desct,
                                 gross_lines.description,
                                 gross_lines.occ_description,
                                 gross_lines.pay_amount
                          FROM   #tmp_gross_lines gross_lines
                          WHERE  gross_lines.description = 'MILEAGE') AS amts
              INNER JOIN Capspay.Pa_Batch pb ON amts.idbatch = pb.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON amts.idpay_sheet = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group invg ON ps.invoice_group_id = invg.invoice_group_id
                                                          AND invg.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON amts.idproject = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON amts.idclient = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              INNER JOIN Capspay.Em_Employee cl_emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                       AND cl_emp.is_deleted = 0
              INNER JOIN Capspay.Aa_Eor eor ON invg.eor_id = eor.eor_id
                                               AND eor.is_deleted = 0
              LEFT JOIN  Capspay.Sys_Security_User sys_user ON sys_user.security_user_id = @P_User_Id -- user id     
                                                               AND sys_user.is_deleted = 0
              WHERE      (@P_Work_Date_From IS NULL
                           OR amts.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND (@P_Batch_Id_From IS NULL
                               OR amts.idbatch BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (@P_Client_Id IS NULL
                               OR cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND eor.eor_id = @P_Eor_Id) final
      GROUP  BY
        final.am_employee_num,
        final.client_name,
        final.proj_name,
        final.dworkstart,
        final.dworkend,
        final.first_name,
        final.last_name,
        final.middle_initial,
        final.ssn,
        final.performance

      SELECT DISTINCT
             client_name,
             proj_name,
             format(dworkstart, 'M/d/yy') AS dworkstart,
             format(dworkend, 'M/d/yy') AS dworkend,
             cempname,
             cfname,
             clname,
             cinitial,
             cempno,
             ssn,
             performance,
             cp001col,
             cp005col,
             cp010col,
             cp015col,
             cp020col,
             cp025col,
             cp030col,
             st,
             ot,
             dt,
             mp,
             bump,
             wardrobe,
             mileage,
             llworkstart,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tmp_final
      ORDER  BY
        client_name,
        proj_name,
        dworkstart,
        dworkend,
        clname,
        cfname,
        cinitial,
        ssn,
        performance

      IF OBJECT_ID('tempdb..#tmp_final') IS NOT NULL
        DROP TABLE #tmp_final

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_job_num') IS NOT NULL
        DROP TABLE #tmp_job_num

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines
  END

Go 
