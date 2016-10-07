SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

ALTER PROCEDURE [CapsPay].[rp_wagedailybrk]@Pclient_From    VARCHAR(50),
                                            @Pclient_To      VARCHAR(50),-- Dummy
                                            @Pjob_From       VARCHAR(50),
                                            @Pjob_To         VARCHAR(50),-- Dummy
                                            @Pbatch_From     BIGINT,
                                            @Pbatch_To       BIGINT,
                                            @Pcheckdate_From VARCHAR(50),
                                            @Pcheckdate_To   VARCHAR(50),
                                            @Pworkdate_From  VARCHAR(50),
                                            @Pworkdate_To    VARCHAR(50),
                                            @Pradiobutton    VARCHAR(3),
                                            @Psortby         VARCHAR(50),
                                            @Peor            BIGINT,
                                            @Puserid         BIGINT,
                                            @Pprintparams    SMALLINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      --Handling empty string and zeoroes
      IF @Pclient_From = ''
        SET @Pclient_From = NULL;

      IF @Pclient_To = ''
        SET @Pclient_To = NULL;

      IF @Pjob_From = ''
        SET @Pjob_From = NULL;

      IF @Pjob_To = ''
        SET @Pjob_To = NULL;

      IF @Pbatch_From = 0
        SET @Pbatch_From = NULL;

      IF @Pbatch_To = 0
        SET @Pbatch_To = NULL;

      IF @Pcheckdate_From = ''
        SET @Pcheckdate_From = NULL;

      IF @Pcheckdate_To = ''
        SET @Pcheckdate_To = NULL;

      IF @Pworkdate_From = ''
        SET @Pworkdate_From = NULL;

      IF @Pworkdate_To = ''
        SET @Pworkdate_To = NULL;

      IF @Pradiobutton = ''
        SET @Pradiobutton = NULL;

      -- Handling To params
      IF @pBatch_to IS NULL
        SET @pBatch_to = @pBatch_from;

      DECLARE @Swgv_Paramstr VARCHAR(MAX)
      DECLARE @Sql NVARCHAR(MAX);

      CREATE TABLE #tmp_client_id
        (
           client_id BIGINT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@Pclient_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_job_num
        (
           job_num VARCHAR(100)
        );

      SET @Sql = 'INSERT INTO #tmp_job_num Select '
                 + REPLACE(@Pjob_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF COALESCE(CONVERT(VARCHAR, @Peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @Pclient_From = NULL
            SET @Pclient_To = NULL
            SET @Pjob_From = NULL
            SET @Pjob_To = NULL
            SET @Pbatch_From = NULL
            SET @Pbatch_To = NULL
            SET @Pcheckdate_From = '2011-10-01'
            SET @Pcheckdate_To = '2011-12-31'
            SET @Pworkdate_From = '2011-07-01'
            SET @Pworkdate_To = '2011-12-31'
            SET @Pradiobutton = 'Yes'
            SET @Psortby = 'Job #'
            SET @Peor = '1'
            SET @Puserid = '8'
            SET @Pprintparams = '1'
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Swgv_Paramstr = ''

      IF @Peor IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Corp: ', (SELECT corp_name
                                                               FROM   Capspay.Aa_eor
                                                               WHERE  eor_id = @Peor), ';    ')

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                          concat(';', icl.am_customer_num)
                                                                                   FROM   Capspay.Cl_client icl
                                                                                   JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                   ORDER  BY
                                                                                    concat(';', icl.am_customer_num)
                                                                                   FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
        END

      SET @Pjob_From='''' + REPLACE(@Pjob_From, ',', ''',''') + ''''

      IF @Pjob_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Job: ', @Pjob_From, ';    ')
        END

      IF @Pbatch_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Batch #: ', @Pbatch_From)

            IF @Pbatch_To IS NOT NULL
               AND @Pbatch_To != @Pbatch_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @Pbatch_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @Pcheckdate_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Check Date: ', format(CONVERT(DATE, @Pcheckdate_From), 'MM/dd/yyyy'))

            IF @Pcheckdate_To IS NOT NULL
               AND @Pcheckdate_To != @Pcheckdate_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CONVERT(DATE, @Pcheckdate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @Pworkdate_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work Date: ', format(CONVERT(DATE, @Pworkdate_From), 'MM/dd/yyyy'))

            IF @Pworkdate_To IS NOT NULL
               AND @Pworkdate_To != @Pworkdate_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CONVERT(DATE, @Pworkdate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @Pradiobutton IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Display Work Start Date: ', @Pradiobutton)
      ELSE
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')

      IF @Psortby IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Sort By: ', @Psortby)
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
              FROM       Capspay.Tc_timecard_gross tcg
              INNER JOIN Capspay.Tc_timecard_header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
              INNER JOIN Capspay.Pr_pay_type pt ON pt.pay_type_id = tcg.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@Pclient_From IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@Pjob_From IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@Pbatch_From IS NULL
                               OR pb.batch_id BETWEEN @Pbatch_From AND @Pbatch_To)
                         AND (@Pcheckdate_From IS NULL
                               OR ps.pay_date BETWEEN @Pcheckdate_From AND @Pcheckdate_To)
                         AND (@Pworkdate_From IS NULL
                               OR tcg.work_start_date BETWEEN @Pworkdate_From AND @Pworkdate_To)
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
              FROM       Capspay.Tc_expense tce
              INNER JOIN Capspay.Tc_timecard_header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = tce.schedule_occupation_id
              INNER JOIN Capspay.Pr_pay_type pt ON pt.pay_type_id = tce.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@Pclient_From IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@Pjob_From IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@Pbatch_From IS NULL
                               OR pb.batch_id BETWEEN @Pbatch_From AND @Pbatch_To)
                         AND (@Pcheckdate_From IS NULL
                               OR ps.pay_date BETWEEN @Pcheckdate_From AND @Pcheckdate_To)
                         AND (@Pworkdate_From IS NULL
                               OR tce.expense_date BETWEEN @Pworkdate_From AND @Pworkdate_To)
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
              FROM       Capspay.Tc_other_pay tco
              INNER JOIN Capspay.Tc_timecard_header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = tco.schedule_occupation_id
              INNER JOIN Capspay.Pr_pay_type pt ON pt.pay_type_id = tco.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@Pclient_From IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@Pjob_From IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@Pbatch_From IS NULL
                               OR pb.batch_id BETWEEN @Pbatch_From AND @Pbatch_To)
                         AND (@Pcheckdate_From IS NULL
                               OR ps.pay_date BETWEEN @Pcheckdate_From AND @Pcheckdate_To)
                         AND (@Pworkdate_From IS NULL
                               OR tco.other_pay_date BETWEEN @Pworkdate_From AND @Pworkdate_To)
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
             CASE @Pradiobutton
               WHEN 'Yes' THEN
                 1
               ELSE
                 0
             END AS llworkstart,
             -- additional columns for AM variables
             MAX(am_creportuser) AS AM_cReportUser,
             MAX(am_ccompany) AS AM_cReportUser,
             'Background Extras Daily Breakdown by Job' AS AM_cTitle,
             CASE @Pprintparams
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
                         WHERE  gross_lines.is_regular_pay = 1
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
              INNER JOIN Capspay.Pa_batch pb ON amts.idbatch = pb.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Ps_pay_sheet ps ON amts.idpay_sheet = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pr_invoice inv ON pb.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_invoice_group invg ON ps.invoice_group_id = invg.invoice_group_id
                                                          AND invg.is_deleted = 0
              INNER JOIN Capspay.Cl_project proj ON amts.idproject = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_client cl ON amts.idclient = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Eo_eor_employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Eo_eor_employee_master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              INNER JOIN Capspay.Em_employee cl_emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                       AND cl_emp.is_deleted = 0
              INNER JOIN Capspay.Aa_eor eor ON invg.eor_id = eor.eor_id
                                               AND eor.is_deleted = 0
              LEFT JOIN  Capspay.Sys_security_user sys_user ON sys_user.security_user_id = @Puserid -- user id     
                                                               AND sys_user.is_deleted = 0
              WHERE      (@Pworkdate_From IS NULL
                           OR amts.work_start_date BETWEEN @Pworkdate_From AND @Pworkdate_To)
                         AND (@Pbatch_From IS NULL
                               OR amts.idbatch BETWEEN @Pbatch_From AND @Pbatch_To)
                         AND (@Pcheckdate_From IS NULL
                               OR ps.pay_date BETWEEN @Pcheckdate_From AND @Pcheckdate_To)
                         AND (@Pclient_From IS NULL
                               OR cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id))
                         AND (@Pjob_From IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND eor.eor_id = @Peor) final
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

GO 
