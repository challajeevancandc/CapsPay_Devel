SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[rp_phbp_aso_report] @P_Office_Id          INT,
                                                @P_Client_Id          VARCHAR(Max),
                                                @P_Union_Local_Id     VARCHAR(Max),
                                                @P_Contract_Id        VARCHAR(Max),
                                                @P_Invoice_Num_From   BIGINT,
                                                @P_Invoice_Num_To     BIGINT,
                                                @P_Job_Num            VARCHAR(Max),
                                                @P_Batch_Id_From      BIGINT,
                                                @P_Batch_Id_To        BIGINT,
                                                @P_Invoice_Date_From  DATE,
                                                @P_Invoice_Date_To    DATE,
                                                @P_Check_Date_From    DATE,
                                                @P_Check_Date_To      DATE,
                                                @P_Work_Date_From     DATE,
                                                @P_Work_Date_To       DATE,
                                                @P_Sort_By            VARCHAR(50),
                                                @P_Is_Show_Adjustment SMALLINT,
                                                @P_Is_Print_Params    TINYINT,
                                                @P_Eor_Id             TINYINT,
                                                @P_User_Id            INT
-- User running report
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Username VARCHAR(8000);
      DECLARE @Swgv_Field_Delimiter VARCHAR(8000);
      DECLARE @Swgv_Ptransmissiondate VARCHAR(8000);
      DECLARE @Swgv_Paramstr VARCHAR(8000);
      DECLARE @Swgv_Rownum VARCHAR(8000);
      DECLARE @Sql NVARCHAR(Max);

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from CR, not Application					
        BEGIN
            SET @P_Office_Id = NULL;
            SET @P_Client_Id = 'RSAU01';
            SET @P_Union_Local_Id = NULL;
            SET @P_Contract_Id = 'PHBP, PHBP2-PSA-AICP';
            SET @P_Invoice_Num_From = NULL;
            SET @P_Invoice_Num_To = NULL;
            SET @P_Job_Num = NULL;
            SET @P_Batch_Id_From = NULL;
            SET @P_Batch_Id_To = NULL;
            SET @P_Invoice_Date_From = '2014-02-02';
            SET @P_Invoice_Date_To = '2014-02-21';
            SET @P_Check_Date_From = NULL;
            SET @P_Check_Date_To = NULL;
            SET @P_Work_Date_From = NULL;
            SET @P_Work_Date_To = NULL;
            SET @P_Sort_By = 'Client';
            SET @P_Eor_Id = '1';
            SET @P_User_Id = (SELECT security_user_id
                              FROM   Capspay.Sys_Security_User
                              WHERE  user_id = 'manusd'
                                     AND is_deleted = 0);
        END;

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      /*Read union*/
      CREATE TABLE #tmp_union_id
        (
           union_local_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_union_id Select '
                 + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      /*Read Contract*/
      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                 + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      /*Read Contract*/
      CREATE TABLE #tmp_job_num
        (
           job_num VARCHAR(50)
        );

      SET @Sql = 'INSERT INTO #tmp_job_Num Select '
                 + REPLACE(@P_Job_Num, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      IF @P_Sort_By IS NULL
        SET @P_Sort_By = 'Client';

      IF @P_Is_Show_Adjustment IS NULL
        SET @P_Is_Show_Adjustment = 1; -- include

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Swgv_Paramstr = '';

      IF @P_Eor_Id IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Corp: '
                             + (SELECT corp_name
                                FROM   Capspay.Aa_Eor
                                WHERE  eor_id = @P_Eor_Id)
                             + ';    ';

      IF @P_Office_Id IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Office: '
                             + (SELECT process_center_name
                                FROM   Capspay.Ax_Office
                                WHERE  office_id = @P_Office_Id)
                             + ';    ';

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                          concat(';', icl.am_customer_num)
                                                                                   FROM   Capspay.Cl_Client icl
                                                                                   JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                   ORDER  BY
                                                                                    concat(';', icl.am_customer_num)
                                                                                   FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ');
        END;

      IF @P_Union_Local_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Union: ', (SELECT STUFF((SELECT DISTINCT
                                                                                         concat(';', ulc.union_id)
                                                                                  FROM   Capspay.Ax_Union_Local ulc
                                                                                  JOIN   #tmp_union_id tu ON tu.union_local_id = ulc.union_local_id
                                                                                  ORDER  BY
                                                                                   concat(';', ulc.union_id)
                                                                                  FOR Xml Path ('')), 1, 1, '') AS union_id), ';    ');
        END;

      IF @P_Contract_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Contract: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            concat(';', hcont.contract_name)
                                                                                     FROM   Capspay.Hg_Contract hcont
                                                                                     JOIN   #tmp_contract_id tc ON tc.contract_id = hcont.contract_id
                                                                                     ORDER  BY
                                                                                      concat(';', hcont.contract_name)
                                                                                     FOR Xml Path ('')), 1, 1, '') AS union_id), ';    ');
        END;

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice #: ', @P_Invoice_Num_From);

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Invoice_Num_To, ';    ');
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ');
        END;

      IF @P_Job_Num IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Job #: ', @P_Job_Num, ';    ');
        END;

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Batch #: ', @P_Batch_Id_From);

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Batch_Id_To, ';    ');
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ');
        END;

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Date: ', format(@P_Invoice_Date_From, 'MM/dd/yyyy'));

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(@P_Invoice_Date_To, 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ');
        END;

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Check Date: ', format(@P_Check_Date_From, 'MM/dd/yyyy'));

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(@P_Check_Date_To, 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ');
        END;

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work Date: ', format(@P_Work_Date_From, 'MM/dd/yyyy'));

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(@P_Work_Date_To, 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ');
        END;

      IF @P_Sort_By IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Sort By: ', @P_Sort_By, ';    ');
      ELSE
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ');

      IF @P_Is_Show_Adjustment IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Adjustments: ', (CASE @P_Is_Show_Adjustment
                                                                        WHEN 0 THEN
                                                                          'Exclude'
                                                                        WHEN 1 THEN
                                                                          'Include'
                                                                        WHEN 2 THEN
                                                                          'Adjustments only'
                                                                      END), ';    ');

      -- Drop temporary tables
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      IF OBJECT_ID('tempdb..#tmpFringe') IS NOT NULL
        DROP TABLE #tmpfringe;

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal;

      ----------------------------------------------------------------------------------------------------
      --
      -- 	report resultset
      --
      CREATE TABLE #tfinal
        (
           ccustno        VARCHAR(20),-- Unused in Crystal report
           cempno         VARCHAR(20),-- unused in Crystal report
           cfname         VARCHAR(50),
           clname         VARCHAR(50),
		   empemail		  VARCHAR(100),
           cminitial      VARCHAR(50),
           cssn           VARCHAR(15),
           cbirthdate     DATE,
           caddr          VARCHAR(100),
           ccity          VARCHAR(40),
           cstate         VARCHAR(10),
           czip           VARCHAR(15),
           ccompany       VARCHAR(100),
           cworkstate     VARCHAR(40),
           cperftype      VARCHAR(40),
           cperfdesc      VARCHAR(80),-- Unused in Crystal report
           cjobname       VARCHAR(100),
           dworkstart     DATE,
           dworkend       DATE,
           nunits         DECIMAL(20, 2),
           ndays          INT,
           npaid          DECIMAL(20, 2),
           lrelease       SMALLINT,-- Unused in Crystal report
           cf001col       VARCHAR(40),-- Unused in Crystal report
           nf001amt       DECIMAL(20, 2),
           cemail         VARCHAR(50),-- Unsed in Crystal report
           dcheck         VARCHAR(50),
           is_negative    SMALLINT,
           union_dues     DECIMAL(16, 2),
           -- additional columns for AM variables    
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(50),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(Max),
		   fringe_rate    DECIMAL(16, 6)
        );

      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT ccustno,
                   cempno,
                   cfname,
                   clname,
				   empemail,
                   cssn,
                   cbirthdate,
                   caddr,
                   ccity,
                   cstate,
                   czip,
                   ccompany,
                   cworkstate,
                   cperftype,
                   cperfdesc,
                   cjobname,
                   dworkstart,
                   dworkend,
                   nunits,
                   ndays,
                   npaid,
                   lrelease,
                   cf001col,
                   nf001amt,
                   cemail,
                   dcheck,
                   -- additional columns for AM variables    
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr,
				   fringe_rate
            FROM   #tfinal;

            RETURN;
        END;

      --	
      --	gross
      --
      SELECT idpay_sheet,
             is_negative,
             idscheduleoccupation,
             ideor_employee,
             idclient,
             idproject,
             idcontract,
             idunionlocal,
             cworkstate,
             cperftype,
             cperfdesc,
             work_start_date AS dworkstart,
             work_end_date AS dworkend,
             work_days AS ndays,
             --    DATEDIFF(work_end_date, work_start_date) + 1 as ndays,
             pension_hours AS nunits,
             pay_amounts AS npaid
      INTO   #tmpgross
      FROM   (SELECT     ps.pay_sheet_id AS idpay_sheet,
                         isnull((CASE
                                   WHEN tcha.is_void_check > tcha.is_negative_adjustment THEN
                                     tcha.is_void_check
                                   ELSE
                                     tcha.is_negative_adjustment
                                 END), 0) AS is_negative,
                         tcg.schedule_occupation_id AS idscheduleoccupation,
                         MAX(tch.eor_employee_id) AS idEor_employee,
                         MAX(proj.client_id) AS idClient,
                         MAX(pb.project_id) AS idProject,
                         MAX(tcg.contract_id) AS idContract,
                         MAX(tcg.union_local_id) AS idUnionLocal,
                         STUFF((SELECT     DISTINCT
                                           concat(',', tgross.work_state)
                                FROM       CapsPay.tc_timecard_gross tgross
                                INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON tgross.timecard_header_id = tcHeader.timecard_header_id
                                                                                  AND tcHeader.is_deleted = 0
                                WHERE      tcHeader.pay_sheet_id = ps.pay_sheet_id
                                           AND tgross.is_deleted = 0
                                ORDER      BY
                                 concat(',', tgross.work_state)
                                FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS cworkstate,
                         MAX(sch_occ.occ_code) AS cperftype,
                         MAX(sch_occ.[description]) AS cperfdesc,
                         MIN(tcg.work_start_date) AS work_start_date,
                         MAX(tcg.work_end_date) AS work_end_date,
                         CASE
                           WHEN MIN(tch.timecard_type_id) = 5 THEN
                             DATEDIFF(Dd, MAX(tcg.work_start_date), MAX(tcg.work_end_date))
                             + 1
                           ELSE
                             (COUNT(DISTINCT (CASE
                                                WHEN isnull(tcg.actual_work_hours, 0) != 0 THEN
                                                  tcg.work_start_date
                                                ELSE
                                                  NULL
                                              END)))
                         END AS work_days,
                         SUM(isnull(tcg.g_pension_hours, 0)) AS pension_hours,
                         SUM(tcg.g_gross) AS pay_amounts
              FROM       CapsPay.vw_tc_timecard_gross tcg
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                           AND tch.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                       AND tcha.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pay_type ON tcg.pay_type_id = pay_type.pay_type_id
              INNER JOIN Capspay.Hg_Schedule_Occupation sch_occ ON tcg.schedule_occupation_id = sch_occ.schedule_occupation_id
              INNER JOIN Capspay.Hg_Schedule sch ON sch_occ.schedule_id = sch.schedule_id
              INNER JOIN Capspay.Hg_Union_Contract un_con ON sch.union_contract_id = un_con.union_contract_id
              INNER JOIN Capspay.Ax_Union_Local unLocal ON un_con.union_local_id = unLocal.union_local_id
              INNER JOIN Capspay.Hg_Contract cont ON un_con.contract_id = cont.contract_id
              INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND ig.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
              INNER JOIN Capspay.Ax_Office ofc ON pb.office_id = ofc.office_id
              WHERE      ig.eor_id = @P_Eor_Id
                         AND ig.is_sent_to_accounting = 1
                         AND ofc.process_center_name = isnull((SELECT process_center_name
                                                               FROM   Capspay.Ax_Office
                                                               WHERE  office_id = @P_Office_Id), ofc.process_center_name)
                         AND (@P_Client_Id IS NULL
                               OR (cl.client_id IN (SELECT *
                                                    FROM   #tmp_client_id)))
                         AND (@P_Invoice_Num_From IS NULL
                               OR inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_From)
                         AND (@P_Job_Num IS NULL
                               OR (proj.job_number IN (SELECT *
                                                       FROM   #tmp_job_num)))
                         AND (@P_Batch_Id_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                         AND (@P_Invoice_Date_From IS NULL
                               OR ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Check_Date_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tcg.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND (@P_Union_Local_Id IS NULL
                               OR (unLocal.union_local_id IN (SELECT *
                                                              FROM   #tmp_union_id)))
                         AND (@P_Contract_Id IS NULL
                               OR (cont.contract_id IN (SELECT *
                                                        FROM   #tmp_contract_id)))
                         AND tcg.is_pensionable = 1
					AND tcg.Is_Deleted = 0
              GROUP      BY
                ps.pay_sheet_id,
                isnull((CASE
                          WHEN tcha.is_void_check > tcha.is_negative_adjustment THEN
                            tcha.is_void_check
                          ELSE
                            tcha.is_negative_adjustment
                        END), 0),
                tcg.schedule_occupation_id
              -- Expenses
              UNION ALL
              SELECT     ps.pay_sheet_id,
                         isnull((CASE
                                   WHEN tcha.is_void_check > tcha.is_negative_adjustment THEN
                                     tcha.is_void_check
                                   ELSE
                                     tcha.is_negative_adjustment
                                 END), 0) AS is_negative,
                         tce.schedule_occupation_id,
                         MAX(tch.eor_employee_id) AS idEor_employee,
                         MAX(proj.client_id) AS idClient,
                         MAX(pb.project_id) AS idProject,
                         MAX(cont.contract_id) AS idContract,
                         MAX(unLocal.union_local_id) AS idUnionLocal,
                         STUFF((SELECT     DISTINCT
                                           concat(',', tgross.work_state)
                                FROM       CapsPay.tc_timecard_gross tgross
                                INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON tgross.timecard_header_id = tcHeader.timecard_header_id
                                                                                  AND tcHeader.is_deleted = 0
                                WHERE      tcHeader.pay_sheet_id = ps.pay_sheet_id
                                           AND tgross.is_deleted = 0
                                ORDER      BY
                                 concat(',', tgross.work_state)
                                FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS cworkstate,
                         MAX(sch_occ.occ_code) AS cperftype,
                         MAX(sch_occ.[description]) AS cperfdesc,
                         MIN(tce.expense_date) AS work_start_date,
                         MAX(tce.expense_date) AS work_end_date,
                         CASE
                           WHEN MIN(tch.timecard_type_id) = 5 THEN
                             DATEDIFF(Dd, MAX(tce.expense_date), MAX(tce.expense_date))
                             + 1
                           ELSE
                             NULL
                         END AS work_days,
                         SUM(iif(tce.is_fringeable = 1, iif(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0)) AS pension_hours,
                         SUM(tce.expense_amount) AS pay_amounts
              FROM       CapsPay.vw_tc_expense tce
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tce.timecard_header_id = tch.timecard_header_id
                                                           AND tch.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                       AND tcha.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pay_type ON tce.pay_type_id = pay_type.pay_type_id
              INNER JOIN Capspay.Hg_Schedule_Occupation sch_occ ON tce.schedule_occupation_id = sch_occ.schedule_occupation_id
              INNER JOIN Capspay.Hg_Schedule sch ON sch_occ.schedule_id = sch.schedule_id
              INNER JOIN Capspay.Hg_Union_Contract un_con ON sch.union_contract_id = un_con.union_contract_id
              INNER JOIN Capspay.Ax_Union_Local unLocal ON un_con.union_local_id = unLocal.union_local_id
              INNER JOIN Capspay.Hg_Contract cont ON un_con.contract_id = cont.contract_id
              INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND ig.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
              INNER JOIN Capspay.Ax_Office ofc ON pb.office_id = ofc.office_id
              WHERE      ig.eor_id = @P_Eor_Id
                         AND ig.is_sent_to_accounting = 1
                         AND ofc.process_center_name = isnull((SELECT process_center_name
                                                               FROM   Capspay.Ax_Office
                                                               WHERE  office_id = @P_Office_Id), ofc.process_center_name)
                         AND (@P_Client_Id IS NULL
                               OR (cl.client_id IN (SELECT *
                                                    FROM   #tmp_client_id)))
                         AND (@P_Invoice_Num_From IS NULL
                               OR inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_From)
                         AND (@P_Job_Num IS NULL
                               OR (proj.job_number IN (SELECT *
                                                       FROM   #tmp_job_num)))
                         AND (@P_Batch_Id_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                         AND (@P_Invoice_Date_From IS NULL
                               OR ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Check_Date_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tce.expense_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND (@P_Union_Local_Id IS NULL
                               OR (unLocal.union_local_id IN (SELECT *
                                                              FROM   #tmp_union_id)))
                         AND (@P_Contract_Id IS NULL
                               OR (cont.contract_id IN (SELECT *
                                                        FROM   #tmp_contract_id)))
                         AND tce.is_fringeable = 1
					AND tce.Is_Deleted = 0
              GROUP      BY
                ps.pay_sheet_id,
                isnull((CASE
                          WHEN tcha.is_void_check > tcha.is_negative_adjustment THEN
                            tcha.is_void_check
                          ELSE
                            tcha.is_negative_adjustment
                        END), 0),
                tce.schedule_occupation_id
              UNION ALL
              /*OtherPay*/
              SELECT     ps.pay_sheet_id,
                         isnull((CASE
                                   WHEN tcha.is_void_check > tcha.is_negative_adjustment THEN
                                     tcha.is_void_check
                                   ELSE
                                     tcha.is_negative_adjustment
                                 END), 0) AS is_negative,
                         tco.schedule_occupation_id,
                         MAX(tch.eor_employee_id) AS idEor_employee,
                         MAX(proj.client_id) AS idClient,
                         MAX(pb.project_id) AS idProject,
                         MAX(cont.contract_id) AS idContract,
                         MAX(unLocal.union_local_id) AS idUnionLocal,
                         STUFF((SELECT     DISTINCT
                                           concat(',', tgross.work_state)
                                FROM       CapsPay.tc_timecard_gross tgross
                                INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON tgross.timecard_header_id = tcHeader.timecard_header_id
                                                                                  AND tcHeader.is_deleted = 0
                                WHERE      tcHeader.pay_sheet_id = ps.pay_sheet_id
                                           AND tgross.is_deleted = 0
                                ORDER      BY
                                 concat(',', tgross.work_state)
                                FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS cworkstate,
                         MAX(sch_occ.occ_code) AS cperftype,
                         MAX(sch_occ.[description]) AS cperfdesc,
                         MIN(tco.other_pay_date) AS work_start_date,
                         MAX(tco.other_pay_date) AS work_end_date,
                         CASE
                           WHEN MIN(tch.timecard_type_id) = 5 THEN
                             DATEDIFF(Dd, MAX(tco.other_pay_date), MAX(tco.other_pay_date))
                             + 1
                           ELSE
                             NULL
                         END AS work_days,
                         SUM(iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0)) AS pension_hours,
                         SUM(tco.other_pay_total_gross) AS pay_amounts
              FROM       CapsPay.vw_Tc_Other_Pay tco
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tco.timecard_header_id = tch.timecard_header_id
                                                           AND tch.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                       AND tcha.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pay_type ON tco.pay_type_id = pay_type.pay_type_id
              INNER JOIN Capspay.Hg_Schedule_Occupation sch_occ ON tco.schedule_occupation_id = sch_occ.schedule_occupation_id
              INNER JOIN Capspay.Hg_Schedule sch ON sch_occ.schedule_id = sch.schedule_id
              INNER JOIN Capspay.Hg_Union_Contract un_con ON sch.union_contract_id = un_con.union_contract_id
              INNER JOIN Capspay.Ax_Union_Local unLocal ON un_con.union_local_id = unLocal.union_local_id
              INNER JOIN Capspay.Hg_Contract cont ON un_con.contract_id = cont.contract_id
              INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND ig.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
              INNER JOIN Capspay.Ax_Office ofc ON pb.office_id = ofc.office_id
              WHERE      ig.eor_id = @P_Eor_Id
                         AND ig.is_sent_to_accounting = 1
                         AND ofc.process_center_name = isnull((SELECT process_center_name
                                                               FROM   Capspay.Ax_Office
                                                               WHERE  office_id = @P_Office_Id), ofc.process_center_name)
                         AND (@P_Client_Id IS NULL
                               OR (cl.client_id IN (SELECT *
                                                    FROM   #tmp_client_id)))
                         AND (@P_Invoice_Num_From IS NULL
                               OR inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_From)
                         AND (@P_Job_Num IS NULL
                               OR (proj.job_number IN (SELECT *
                                                       FROM   #tmp_job_num)))
                         AND (@P_Batch_Id_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                         AND (@P_Invoice_Date_From IS NULL
                               OR ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                         AND (@P_Check_Date_From IS NULL
                               OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                         AND (@P_Work_Date_From IS NULL
                               OR tco.other_pay_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                         AND (@P_Union_Local_Id IS NULL
                               OR (unLocal.union_local_id IN (SELECT *
                                                              FROM   #tmp_union_id)))
                         AND (@P_Contract_Id IS NULL
                               OR (cont.contract_id IN (SELECT *
                                                        FROM   #tmp_contract_id)))
                         AND tco.is_fringeable = 1
					AND tco.Is_Deleted = 0
              GROUP      BY
                ps.pay_sheet_id,
                isnull((CASE
                          WHEN tcha.is_void_check > tcha.is_negative_adjustment THEN
                            tcha.is_void_check
                          ELSE
                            tcha.is_negative_adjustment
                        END), 0),
                tco.schedule_occupation_id) AS tx;

      --
      --	pay_sheet keys
      --
      SELECT idpay_sheet,
             idscheduleoccupation
      INTO   #tmpkeys
      FROM   #tmpgross
      GROUP  BY
        idpay_sheet,
        idscheduleoccupation;

      -- fringes
      --
      CREATE TABLE #tmpfringe
        (
           idpay_sheet          BIGINT,
           is_negative          SMALLINT,
           idunionlocal         BIGINT,
           idscheduleoccupation BIGINT,
           idinvoice_group      BIGINT,
           ideor_employee       BIGINT,
           union_code           VARCHAR(50),
           rate_group           VARCHAR(50),
           production_code      VARCHAR(50),
           occ_code             VARCHAR(50),
           startofweek          DATE,
           work_date            DATE,
           hourly_pay_rate      DECIMAL(16, 4),
           fringe_hours         DECIMAL(16, 2),
           fringe_amount        DECIMAL(16, 2),
           fring_sub_type       VARCHAR(50),
		   fringe_rate          DECIMAL(16, 6)
        );

      INSERT INTO #tmpfringe
                  (idpay_sheet,
                   is_negative,
                   idunionlocal,
                   idscheduleoccupation,
                   idinvoice_group,
                   ideor_employee,
                   union_code,
                   rate_group,
                   production_code,
                   occ_code,
                   startofweek,
                   work_date,
                   hourly_pay_rate,
                   fringe_hours,
                   fringe_amount,
                   fring_sub_type,
				   fringe_rate)
      SELECT     #tmpkeys.idpay_sheet,
                 CASE
                   WHEN @P_Is_Show_Adjustment >= 1 THEN
                     isnull(tcha.is_negative_adjustment, 0)
                   ELSE
                     0
                 END AS is_negative,
                 MAX(unLocal.union_local_id),
                 #tmpkeys.idscheduleoccupation,
                 MAX(ps.invoice_group_id),
                 MAX(ps.eor_employee_id),
                 MAX(unContBenefit.union_code),
                 MAX(unContBenefit.rate_group),
                 MAX(unContBenefit.production_code),
                 isnull(MAX(hgScheduleOcc.occ_code), '') AS occ_code,
                 MAX(tch.start_of_week),
                 MAX(tcDay.g_date) AS work_date,
                 SUM(tcDay.hourly_pay_rate),
                 SUM(isnull(tcDay.g_pension_hours, 0)) AS fringe_hours,
                 SUM(isnull(tcf.fringe_amount, 0)) AS fringe_amount,
                 MAX(frType.fringe_sub_type),
				 tcf.Fringe_Rate
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.idpay_sheet = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                          AND #tmpkeys.idscheduleoccupation = tcf.schedule_occupation_id
                                          AND tcf.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON tcf.fr_fringe_line_id = frLine.fr_fringe_line_id AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON tcf.timecard_day_id = tcDay.timecard_day_id
                                                  AND tcDay.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(tcf.schedule_occupation_id, #tmpkeys.idscheduleoccupation) = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract un_con ON hgSchedule.union_contract_id = un_con.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON un_con.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON un_con.contract_id = cont.contract_id
      LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group unContBenefit ON un_con.union_contract_id = unContBenefit.union_contract_id
      LEFT JOIN  Capspay.Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
      GROUP      BY
        #tmpkeys.idpay_sheet,
        CASE
          WHEN @P_Is_Show_Adjustment >= 1 THEN
            isnull(tcha.is_negative_adjustment, 0)
          ELSE
            0
        END,
        #tmpkeys.idscheduleoccupation,
		tcf.Fringe_Rate;

      CREATE TABLE #tworking
        (
           idpay_sheet     BIGINT,
           is_negative     SMALLINT,
           ideor_employee  BIGINT,
		   empemail	       VARCHAR(100),
           ideor           BIGINT,
           idproject       BIGINT,
           idclient        BIGINT,
           idinvoice_group BIGINT,
           ccustno         VARCHAR(20),-- Unused in Crystal report
           cempno          VARCHAR(20),-- unused in Crystal report
           cfname          VARCHAR(50),
           clname          VARCHAR(50),
           cminitial       VARCHAR(50),
           cssn            VARCHAR(15),
           cbirthdate      DATE,
           caddr           VARCHAR(100),
           ccity           VARCHAR(40),
           cstate          VARCHAR(40),
           czip            VARCHAR(15),
           ccompany        VARCHAR(100),
           cjobname        VARCHAR(100),
           dcheck          VARCHAR(50),
           union_dues      DECIMAL(16, 2),
           -- additional columns for AM variables    
           am_creportuser  VARCHAR(50),
           am_ccompany     VARCHAR(50),
           am_ctitle       VARCHAR(50),
           paramstr        VARCHAR(Max),
        -- INDEX (idPay_sheet, is_negative)
        );

      CREATE INDEX Pindex
        ON #tworking (idpay_sheet, is_negative);

      INSERT INTO #tworking
                  (idpay_sheet,
                   is_negative,
                   ideor_employee,
				   empemail,
                   ideor,
                   idproject,
                   idclient,
                   idinvoice_group,
                   ccustno,
                   cempno,
                   cfname,
                   clname,
                   cminitial,
                   cssn,
                   cbirthdate,
                   caddr,
                   ccity,
                   cstate,
                   czip,
                   ccompany,
                   cjobname,
                   dcheck,
                   union_dues,
                   -- additional columns for AM variables    
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT     #tmpkeys.idpay_sheet,
                 isnull((CASE
                           WHEN tcha.is_void_check > tcha.is_negative_adjustment THEN
                             tcha.is_void_check
                           ELSE
                             tcha.is_negative_adjustment
                         END), 0) AS is_negative,
                 MAX(ps.eor_employee_id),
				 MAX(emp_m.Email) AS empemail,
                 MAX(ig.eor_id),
                 MAX(proj.project_id),
                 MAX(cl.client_id),
                 MAX(ig.invoice_group_id),
                 MAX(cl.am_customer_num) AS ccustno,
                 MAX(emp.am_employee_num) AS cempno,
                 MAX(ps.first_name) AS cfname,
                 MAX(ps.last_name) AS clname,
                 MAX(ps.middle_initial) AS cminitial,
                 CASE
                   WHEN LEN(isnull(MAX(ps.ssn), '')) > 8 THEN
                     STUFF((STUFF(MAX(ps.ssn), 4, 0, '-')), 7, 0, '-')
                   ELSE
                     MAX(ps.ssn)
                 END AS cssn,
                 MAX(emp_m.birth_date) AS cbirthdate,
                 concat(RTRIM(MAX(emp_addr.addr_line_1)), (' ' + MAX(emp_addr.addr_line_2))) AS caddr,
                 MAX(emp_addr.city),
                 MAX(emp_addr.[state]),
                 MAX(emp_addr.zip),
                 MAX(cl.client_name) AS company,
                 MAX(proj.proj_name) AS cjobname,
                 MAX(ps.pay_date) AS dcheck,
                 CASE
                   WHEN UPPER(MIN(ded_class.description)) = 'UNION DUES' THEN
                     isnull(SUM(tc_ded.amount), 0)
                   ELSE
                     0
                 END union_dues,
                 -- additional columns for AM variables
                 concat(isnull(MAX(ss_user.first_name), ''), ' ', isnull(MAX(ss_user.last_name), '')) AS AM_cReportUser,
                 MAX(eor.corp_name) AS AM_cCompany,
                 'ASO Report' AS AM_cTitle,
                 CASE
                   WHEN @P_Is_Print_Params = 1 THEN
                     @Swgv_Paramstr
                   ELSE
                     ''
                 END AS paramStr
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.idpay_sheet = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_address_res_id = emp_addr.eor_employee_address_id
      INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
      INNER JOIN Capspay.Em_Employee emp ON proj_emp.employee_id = emp.employee_id
                                            AND cl.client_id = emp.client_id
      INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      LEFT JOIN  Capspay.Sys_Security_User ss_user ON ss_user.security_user_id = @P_User_Id
      LEFT JOIN  Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                         AND tc_ded.is_not_taken = 0
                                                         AND tc_ded.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
      LEFT JOIN  Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
      LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id -- #3784
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      GROUP      BY
        #tmpkeys.idpay_sheet,
        isnull((CASE
                  WHEN tcha.is_void_check > tcha.is_negative_adjustment THEN
                    tcha.is_void_check
                  ELSE
                    tcha.is_negative_adjustment
                END), 0);

      -- ORDER BY NULL
      -- -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      INSERT INTO #tfinal
                  (ccustno,
                   cempno,
                   cfname,
                   clname,
				   empemail,
                   cminitial,
                   cssn,
                   cbirthdate,
                   caddr,
                   ccity,
                   cstate,
                   czip,
                   ccompany,
                   cworkstate,
                   cperftype,
                   cperfdesc,
                   cjobname,
                   dworkstart,
                   dworkend,
                   nunits,
                   ndays,
                   npaid,
                   lrelease,
                   cf001col,
                   nf001amt,
                   cemail,
                   dcheck,
                   is_negative,
                   union_dues,
                   -- additional columns for AM variables    
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr,
				   fringe_rate)
      SELECT     tw.ccustno,
                 tw.cempno,
                 tw.cfname,
                 tw.clname,
				 tw.empemail,
                 tw.cminitial,
                 tw.cssn,
                 tw.cbirthdate,
                 tw.caddr,
                 tw.ccity,
                 tw.cstate,
                 tw.czip,
                 tw.ccompany,
                 td.cworkstate,
                 td.cperftype,
                 td.cperfdesc,
                 tw.cjobname,
                 td.dworkstart,
                 td.dworkend,
                 td.nunits,
                 td.ndays,
                 td.npaid,
                 NULL AS lrelease,
                 tf.fring_sub_type AS cF001col,
                 tf.fringe_amount AS nF001amt,
                 NULL AS cemail,
                 CAST(tw.dcheck AS VARCHAR(50)) AS dcheck,
                 tw.is_negative,
                 tw.union_dues,
                 -- additional columns for AM variables    
                 am_creportuser,
                 am_ccompany,
                 am_ctitle,
                 paramstr,
				 tf.fringe_rate
      FROM       #tworking tw
      INNER JOIN #tmpgross td ON tw.idpay_sheet = td.idpay_sheet
                                 AND tw.is_negative = td.is_negative
      inner JOIN #tmpfringe tf ON td.idpay_sheet = tf.idpay_sheet
                                  AND td.idscheduleoccupation = tf.idscheduleoccupation
                                  AND td.is_negative = tf.is_negative;

      --	final, sorted resultset	
      --
      SELECT ccustno,
             cempno,
             cfname,
             clname,
			 ISNULL(empemail,'') as empemail,
             cminitial,
             cssn,
             cbirthdate,
             caddr,
             ccity,
             cstate,
             czip,
             ccompany,
             cworkstate,
             cperftype,
             cperfdesc,
             cjobname,
             dworkstart,
             dworkend,
             nunits,
             ndays,
             npaid,
             lrelease,
             cf001col,
             nf001amt,
             cemail,
             dcheck,
             union_dues,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr,
			 fringe_rate
      FROM   #tfinal
      ORDER  BY
        CASE
          WHEN @P_Sort_By = 'Client' THEN
            ccompany
          WHEN @P_Sort_By = 'Employee Name' THEN
            concat(cfname, clname)
          WHEN @P_Sort_By = 'SSN' THEN
            cssn
        END,
        cjobname,
        cssn,
        cstate,
        cperfdesc,
        dworkstart,
        dworkend,
        is_negative DESC;

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_union_id') IS NOT NULL
        DROP TABLE #tmp_union_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_job_num') IS NOT NULL
        DROP TABLE #tmp_job_num;

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      IF OBJECT_ID('tempdb..#tmpFringe') IS NOT NULL
        DROP TABLE #tmpfringe;

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal;
  ----------------------------------------------------------------------------------------------------
  END; 
