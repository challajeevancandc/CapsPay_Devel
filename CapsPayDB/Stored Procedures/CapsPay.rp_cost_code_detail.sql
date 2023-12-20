
/****** Object:  StoredProcedure [CapsPay].[rp_cost_code_detail]    Script Date: 2/12/2020 2:37:11 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_cost_code_detail] @P_Office_Id             VARCHAR(Max),
                                                 @P_Client_Id             VARCHAR(Max),
                                                 @P_Project_Id            VARCHAR(Max),
                                                 @P_Invoice_Group_Id_From BIGINT,
                                                 @P_Invoice_Group_Id_To   BIGINT,
                                                 @P_Invoice_Id_From       BIGINT,
                                                 @P_Invoice_Id_To         BIGINT,
                                                 @P_Batch_Id_From         BIGINT,
                                                 @P_Batch_Id_To           BIGINT,
                                                 @P_Invoice_Date_From     DATE,
                                                 @P_Invoice_Date_To       DATE,
                                                 @P_Eor_Id                TINYINT,
                                                 @P_User_Id               INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --  Development
      DECLARE @V_Row_Number VARCHAR(8000)
      DECLARE @V_Pay_Sheet_Id VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(8000)
      DECLARE @V_Eor_Name VARCHAR(8000)
      DECLARE @V_Logo_Path VARCHAR(8000)
      DECLARE @Sql NVARCHAR(Max);
      DECLARE @V_Timecard_Header_Id AS Capspay.UTP_TBL_ID
      DECLARE @V_Gross_Lines AS Capspay.UTP_TBL_GROSS_LINES

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from report design, not Application
        BEGIN
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_Id_From = NULL
            SET @P_Invoice_Group_Id_To = NULL
            SET @P_Invoice_Id_From = NULL
            SET @P_Invoice_Id_To = NULL
            SET @P_Batch_Id_From = '58197'
            SET @P_Batch_Id_To = '58197'
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Eor_Id = 1
            SET @P_User_Id = 8
        END

      --  check for valid parameters
      --  temp tables and variables
      SET @V_Row_Number = 1
      SET @V_Pay_Sheet_Id = 0
      SET @V_User_Name = (SELECT isnull(CONVERT(VARCHAR, usr.first_name), '')
                                 + ' '
                                 + isnull(CONVERT(VARCHAR, usr.last_name), '')
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   Capspay.Aa_Eor
                         WHERE  eor_id = @P_Eor_Id
                                AND is_deleted = 0)
      SET @V_Logo_Path = (SELECT isnull(CONVERT(VARCHAR, logo_path), '')
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0)

      IF OBJECT_ID('tempdb..#tmpCRKeys') IS NOT NULL
        DROP TABLE #tmpcrkeys

      IF OBJECT_ID('tempdb..#tmpCRKeys0') IS NOT NULL
        DROP TABLE #tmpcrkeys0

      IF OBJECT_ID('tempdb..#tmpcrkeys') IS NOT NULL
        DROP TABLE #tmpcrkeys

      IF OBJECT_ID('tempdb..#tmpCRTx') IS NOT NULL
        DROP TABLE #tmpcrtx

      IF OBJECT_ID('tempdb..#tmpCRAgg') IS NOT NULL
        DROP TABLE #tmpcragg

      IF OBJECT_ID('tempdb..#tmpCRAgg2') IS NOT NULL
        DROP TABLE #tmpcragg2

      IF OBJECT_ID('tempdb..#tmpCRAgg3') IS NOT NULL
        DROP TABLE #tmpcragg3

      IF OBJECT_ID('tempdb..#tmpCRAgg4') IS NOT NULL
        DROP TABLE #tmpcragg4

      IF OBJECT_ID('tempdb..#tmpCRAgg5') IS NOT NULL
        DROP TABLE #tmpcragg5

      IF OBJECT_ID('tempdb..#tmpCRRegister') IS NOT NULL
        DROP TABLE #tmpcrregister

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_state_effective

      IF OBJECT_ID('tempdb..#tmpCC') IS NOT NULL
        DROP TABLE #tmpcc

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      CREATE TABLE #tmpcrkeys
        (
           eor_id              BIGINT,
           client_id           BIGINT,
           cost_group_id       BIGINT,
           invoice_id          BIGINT,
           pay_sheet_id        BIGINT,
           occ_description     VARCHAR(100),
           work_state          VARCHAR(50),
           union_name          VARCHAR(100),
           tracking_key_set_id BIGINT,
           is_feature          SMALLINT
        )

      CREATE TABLE #tmpcrtx
        (
           table_id       BIGINT IDENTITY,
           invoice_id     BIGINT,
           pay_sheet_id   BIGINT,
           tx_type        VARCHAR(10),
           tx_occupation  VARCHAR(100),
           tx_work_state  VARCHAR(50),
           tx_union_name  VARCHAR(100),
           tx_cost_code   VARCHAR(500),
           tx_work_start  DATE,
           tx_work_end    DATE,
           tx_description VARCHAR(100),
           tx_units       DECIMAL(18, 2),
           tx_rate        DECIMAL(20, 6),
           tx_rate_type   VARCHAR(20),
           tx_scale       DECIMAL(18, 2),
           tx_amount      DECIMAL(20, 2),
           tx_sort        VARCHAR(50),
           rownum         BIGINT NULL,
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmpcragg
        (
           table_id       BIGINT IDENTITY,
           client_id      BIGINT,
           invoice_id     BIGINT,
           category_code  VARCHAR(50),
           category_desc  VARCHAR(100),
           cost_code      VARCHAR(50),
           cost_code_desc VARCHAR(250),
           pay_sheet_id   BIGINT,
           tx_type        VARCHAR(20),
           tx_occupation  VARCHAR(250),
           tx_work_state  VARCHAR(50),
           tx_union_name  VARCHAR(100),
           tx_cost_code   VARCHAR(500),
           tx_work_start  DATE,
           tx_work_end    DATE,
           tx_description VARCHAR(100),
           tx_units       DECIMAL(18, 2),
           tx_rate        DECIMAL(20, 6),
           tx_rate_type   VARCHAR(20),
           tx_scale       DECIMAL(18, 2),
           tx_amount      DECIMAL(20, 2),
           tx_sort        VARCHAR(50),
           rownum         BIGINT NULL,
           totalrownum    BIGINT NULL,
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmpcragg2
        (
           table_id       BIGINT IDENTITY,
           client_id      BIGINT,
           invoice_id     BIGINT,
           category_code  VARCHAR(50),
           category_desc  VARCHAR(100),
           cost_code      VARCHAR(50),
           cost_code_desc VARCHAR(250),
           pay_sheet_id   BIGINT,
           tx_type        VARCHAR(20),
           tx_occupation  VARCHAR(250),
           tx_work_state  VARCHAR(50),
           tx_union_name  VARCHAR(100),
           tx_cost_code   VARCHAR(500),
           tx_work_start  DATE,
           tx_work_end    DATE,
           tx_description VARCHAR(100),
           tx_units       DECIMAL(18, 2),
           tx_rate        DECIMAL(20, 6),
           tx_rate_type   VARCHAR(20),
           tx_scale       DECIMAL(18, 2),
           tx_amount      DECIMAL(20, 2),
           tx_sort        VARCHAR(50),
           rownum         BIGINT NULL,
           totalrownum    BIGINT NULL,
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmpcragg3
        (
           table_id       BIGINT IDENTITY,
           client_id      BIGINT,
           invoice_id     BIGINT,
           category_code  VARCHAR(50),
           category_desc  VARCHAR(100),
           cost_code      VARCHAR(50),
           cost_code_desc VARCHAR(250),
           pay_sheet_id   BIGINT,
           tx_type        VARCHAR(20),
           tx_occupation  VARCHAR(250),
           tx_work_state  VARCHAR(50),
           tx_union_name  VARCHAR(100),
           tx_cost_code   VARCHAR(500),
           tx_work_start  DATE,
           tx_work_end    DATE,
           tx_description VARCHAR(100),
           tx_units       DECIMAL(18, 2),
           tx_rate        DECIMAL(20, 6),
           tx_rate_type   VARCHAR(20),
           tx_scale       DECIMAL(18, 2),
           tx_amount      DECIMAL(20, 2),
           tx_sort        VARCHAR(50),
           rownum         BIGINT NULL,
           totalrownum    BIGINT NULL,
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmpcragg4
        (
           table_id       BIGINT IDENTITY,
           client_id      BIGINT,
           invoice_id     BIGINT,
           category_code  VARCHAR(50),
           category_desc  VARCHAR(100),
           cost_code      VARCHAR(50),
           cost_code_desc VARCHAR(250),
           pay_sheet_id   BIGINT,
           tx_type        VARCHAR(20),
           tx_occupation  VARCHAR(250),
           tx_work_state  VARCHAR(50),
           tx_union_name  VARCHAR(100),
           tx_cost_code   VARCHAR(500),
           tx_work_start  DATE,
           tx_work_end    DATE,
           tx_description VARCHAR(100),
           tx_units       DECIMAL(18, 2),
           tx_rate        DECIMAL(20, 6),
           tx_rate_type   VARCHAR(20),
           tx_scale       DECIMAL(18, 2),
           tx_amount      DECIMAL(20, 2),
           tx_sort        VARCHAR(50),
           rownum         BIGINT NULL,
           totalrownum    BIGINT NULL,
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmpcragg5
        (
           table_id       BIGINT IDENTITY,
           client_id      BIGINT,
           invoice_id     BIGINT,
           category_code  VARCHAR(50),
           category_desc  VARCHAR(100),
           cost_code      VARCHAR(50),
           cost_code_desc VARCHAR(250),
           pay_sheet_id   BIGINT,
           tx_type        VARCHAR(20),
           tx_occupation  VARCHAR(250),
           tx_work_state  VARCHAR(50),
           tx_union_name  VARCHAR(50),
           tx_cost_code   VARCHAR(500),
           tx_work_start  DATE,
           tx_work_end    DATE,
           tx_description VARCHAR(100),
           tx_units       DECIMAL(18, 2),
           tx_rate        DECIMAL(20, 6),
           tx_rate_type   VARCHAR(20),
           tx_scale       DECIMAL(18, 2),
           tx_amount      DECIMAL(20, 2),
           tx_sort        VARCHAR(50),
           rownum         BIGINT NULL,
           totalrownum    BIGINT NULL,
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --  -----------------------------------
      --  Grab the keys
      --  -----------------------------------
      INSERT #tmpcrkeys
      SELECT     ig.eor_id AS eor_id,
                 cl.client_id AS client_id,
                 COALESCE(proj.cost_group_id,cl.cost_group_id) AS cost_group_id,
                 pb.invoice_id AS invoice_id,
                 ps.pay_sheet_id,
                 MAX(sched_occ.description) AS occ_description,
                 MAX(tcg.work_state) AS work_state,
                 MAX(un.description) AS union_name,
                 COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id) AS tracking_key_set_id,
                 CASE
                   WHEN cl_type.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                              AND un.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
      LEFT JOIN  Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                   AND cl_type.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Id_From
                           AND inv.invoice_num <= @P_Invoice_Id_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT client_id
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND ((@P_Invoice_Group_Id_From IS NOT NULL
                        OR @P_Invoice_Id_From IS NOT NULL
                        OR @P_Batch_Id_From IS NOT NULL)
                       OR ig.is_finalized = 1)
                 AND ig.is_deleted = 0
      GROUP BY ig.eor_id,
                 cl.client_id,
                 COALESCE(proj.cost_group_id,cl.cost_group_id),
                 pb.invoice_id,
                 ps.pay_sheet_id,
                 COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id),
                 CASE
                   WHEN cl_type.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END
      UNION
      SELECT     DISTINCT
                 ig.eor_id AS eor_id,
                 cl.client_id AS client_id,
                 COALESCE(proj.cost_group_id,cl.cost_group_id) AS cost_group_id,
                 pb.invoice_id AS invoice_id,
                 ps.pay_sheet_id,
                 MAX(sched_occ.description) AS occ_description,
                 MAX(tcg.work_state) AS work_state,
                 MAX(un.description) AS union_name,
                 COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id) AS tracking_key_set_id,
                 CASE
                   WHEN cl_type.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN CapsPay.tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                           AND tcg.is_deleted = 0
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                              AND un.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
      LEFT JOIN  Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                   AND cl_type.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Id_From
                           AND inv.invoice_num <= @P_Invoice_Id_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT client_id
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND ((@P_Invoice_Group_Id_From IS NOT NULL
                        OR @P_Invoice_Id_From IS NOT NULL
                        OR @P_Batch_Id_From IS NOT NULL)
                       OR ig.is_finalized = 1)
                 AND ig.is_deleted = 0
      GROUP BY ig.eor_id,
                 cl.client_id,
                 COALESCE(proj.cost_group_id,cl.cost_group_id),
                 pb.invoice_id,
                 ps.pay_sheet_id,
                 COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id),
                 CASE
                   WHEN cl_type.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END
      UNION
      SELECT     DISTINCT
                 ig.eor_id AS eor_id,
                 cl.client_id AS client_id,
                 COALESCE(proj.cost_group_id,cl.cost_group_id) AS cost_group_id,
                 pb.invoice_id AS invoice_id,
                 ps.pay_sheet_id,
                 MAX(sched_occ.description) AS occ_description,
                 MAX(tcg.work_state) AS work_state,
                 MAX(un.description) AS union_name,
                 COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id) AS tracking_key_set_id,
                 CASE
                   WHEN cl_type.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN CapsPay.Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                             AND tcg.is_deleted = 0
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                              AND un.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
      LEFT JOIN  Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                   AND cl_type.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Id_From
                           AND inv.invoice_num <= @P_Invoice_Id_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT client_id
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND ((@P_Invoice_Group_Id_From IS NOT NULL
                        OR @P_Invoice_Id_From IS NOT NULL
                        OR @P_Batch_Id_From IS NOT NULL)
                       OR ig.is_finalized = 1)
                 AND ig.is_deleted = 0
      GROUP BY ig.eor_id,
                 cl.client_id,
                 COALESCE(proj.cost_group_id,cl.cost_group_id),
                 pb.invoice_id,
                 ps.pay_sheet_id,
                 COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id),
                 CASE
                   WHEN cl_type.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END

      --  create dummy pay_sheet (id = -1)row for each invoice (used for batch fees)
      INSERT #tmpcrkeys
      SELECT eor_id,
             client_id,
             cost_group_id,
             invoice_id,
             -1 AS pay_sheet_id,
             '' AS occ_description,
             '' AS work_state,
             '' AS union_name,
             MAX(tracking_key_set_id),
             MAX(is_feature)
      FROM   #tmpcrkeys
      GROUP  BY
        eor_id,
        client_id,
        cost_group_id,
        invoice_id

      --  create dummy pay_sheet (id = 0)row for each invoice (used for aggregates)
      INSERT #tmpcrkeys
      SELECT eor_id,
             client_id,
             cost_group_id,
             invoice_id,
             0 AS pay_sheet_id,
             '' AS occ_description,
             '' AS work_state,
             '' AS union_name,
             MAX(tracking_key_set_id),
             MAX(is_feature)
      FROM   #tmpcrkeys
      GROUP  BY
        eor_id,
        client_id,
        cost_group_id,
        invoice_id

      INSERT INTO @V_Timecard_Header_Id
      SELECT     DISTINCT
                 tch.timecard_header_id
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN #tmpcrkeys ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
      WHERE      tch.is_deleted = 0

      INSERT INTO @V_Gross_Lines
      EXEC Capspay.[rp_gross_lines]
        @V_Timecard_Header_Id;

      --  Transactions
      --  Gross Pay
      INSERT #tmpcrtx
             (invoice_id,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmpcrkeys.invoice_id,
                 #tmpcrkeys.pay_sheet_id,
                 'a' AS tx_type,
                 COALESCE(sched_occ.description, tcg.occ_desc, '') AS tx_occupation,
                 loc.loc_state AS tx_state,
                 un.description AS tx_union_name,
                 CASE WHEN tcg.tk1_val = '' THEN '000' ELSE tcg.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk2_val), '') > '' THEN ' | '+tcg.tk2_val ELSE '' END + CASE WHEN isnull ( CONVERT(
                 VARCHAR,
                 tcg.tk3_val), '') > '' THEN ' | '+tcg.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk4_val), '') > '' THEN ' | '+tcg.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT(
                 VARCHAR,
                 tcg.tk5_val), '')
                 > '' THEN ' | '+tcg.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk6_val), '') > '' THEN ' | '+tcg.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk7_val),
                 '') >
                 '' THEN
                 ' | '+tcg.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk8_val), '') > '' THEN ' | '+tcg.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk9_val), '') > ''
                 THEN
                 ' | '+tcg.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk10_val), '') > '' THEN ' | '+tcg.tk10_val ELSE '' END AS tx_cost_code,
                 MIN(tcg.work_start_date) AS tx_work_start,
                 MAX(tcg.work_end_date) AS tx_work_end,
                 pt.description AS tx_description,
                 SUM(tcg.pay_units) AS tx_units,
                 tcg.calc_rate AS tx_rate,
                 NULL AS tx_rate_type,
                 (CONVERT(DECIMAL, tcg.multiplier) / 100) AS tx_scale,
                 SUM(tcg.pay_amount) AS tx_amount,
                 MAX(pt.sort_order) AS tx_sort
      FROM       (SELECT DISTINCT
                         pay_sheet_id,
                         tracking_key_set_id,
                         invoice_id
                  FROM   #tmpcrkeys) AS #tmpcrkeys
      INNER JOIN @V_Gross_Lines tcg ON #tmpcrkeys.pay_sheet_id = tcg.pay_sheet_id
      INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract un_cont ON sched.union_contract_id = un_cont.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
      LEFT JOIN  Capspay.Su_Location loc ON tcg.location_id = loc.location_id
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmpcrkeys.tracking_key_set_id = tks.tracking_key_set_id
      GROUP      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        CASE WHEN tcg.tk1_val = '' THEN '000' ELSE tcg.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk2_val), '') > '' THEN ' | '+tcg.tk2_val ELSE '' END + CASE WHEN isnull( CONVERT( VARCHAR,
        tcg.tk3_val), '') > '' THEN ' | '+tcg.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk4_val), '') > '' THEN ' | '+tcg.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT(VARCHAR,
        tcg.tk5_val), '') >
        '' THEN ' | '+tcg.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk6_val), '') > '' THEN ' | '+tcg.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk7_val), '') > ''
      THEN
        ' | '+tcg.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk8_val), '') > '' THEN ' | '+tcg.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk9_val), '') > '' THEN
        ' | '+tcg.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcg.tk10_val), '') > '' THEN ' | '+tcg.tk10_val ELSE '' END,
        COALESCE(sched_occ.description, tcg.occ_desc, ''),
        loc.loc_state,
        un.description,
        pt.description,
        tcg.calc_rate,
        (CONVERT(DECIMAL, tcg.multiplier) / 100)
      ORDER      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        tx_cost_code,
        tx_sort,
        tx_description

      --  Fringes (Billing, excl WC)
      INSERT #tmpcrtx
             (invoice_id,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmpcrkeys.invoice_id,
                 #tmpcrkeys.pay_sheet_id,
                 'b' AS tx_type,
                 COALESCE(sched_occ.description, #tmpcrkeys.occ_description, '') AS tx_occupation,
                 COALESCE(CASE
                            WHEN tcb.work_state = '' THEN
                              NULL
                            ELSE
                              tcb.work_state
                          END, #tmpcrkeys.work_state) AS tx_work_state,
                 COALESCE(un.description, #tmpcrkeys.union_name) AS tx_union_name,
                 COALESCE(tcb.tk1_val_fringe, CASE WHEN tcb.tk1_val = '' THEN '000' ELSE tcb.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk2_val), '') > '' THEN ' | '+tcb.tk2_val ELSE '' END +
                                              CASE
                                              WHEN isnull
                                              (CONVERT( VARCHAR,
                                              tcb.tk3_val), '') > '' THEN ' | '+tcb.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk4_val), '') > '' THEN ' | '+tcb.tk4_val ELSE '' END +
                                              CASE
                                              WHEN isnull(
                                              CONVERT
                                              ( VARCHAR, tcb.tk5_val), '') > '' THEN ' | '+tcb.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk6_val), '') > '' THEN ' | '+tcb.tk6_val
                                              ELSE
                                              ''
                                              END + CASE
                                              WHEN isnull(CONVERT(VARCHAR, tcb.tk7_val), '') > '' THEN ' | '+ tcb.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk8_val), '') > '' THEN
                                              ' | '+
                                              tcb.tk8_val
                                              ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk9_val), '') > '' THEN ' | '+ tcb.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR,
                                              tcb.tk10_val), ''
                                              ) > ''
                                              THEN ' | '+tcb.tk10_val ELSE '' END) AS tx_cost_code,
                 NULL AS tx_work_start,
                 NULL AS tx_work_end,
                 tcb.description AS tx_description,
                 SUM(isnull(tcb.amount_billed_on, 0)) AS tx_units,
                 COALESCE(CASE
                            WHEN client_fee.rate != 0 THEN
                              client_fee.rate
                            ELSE
                              NULL
                          END, CASE
                                 WHEN isnull(CONVERT(VARCHAR, feeType.fee_type), '') = '' THEN
                                   tcb.tax_rate
                                 ELSE
                                   feeType.rate
                               END) AS tx_rate,
                 COALESCE(MAX(feeType.rate_type), MAX(tcb.calc_by), '') AS tx_rate_type,
                 NULL AS tx_scale,
                 SUM(tcb.amount) AS tx_amount,
                 'a' AS tx_sort
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing tcb ON tch.timecard_header_id = tcb.timecard_header_id
                                                    AND tcb.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON tcb.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id=#tmpcrkeys.invoice_id
	  AND inv.Is_Deleted=0
	  INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
	  AND ig.Is_Deleted=0
      LEFT JOIN  Capspay.Cl_Client_Fee client_fee ON #tmpcrkeys.client_id = client_fee.client_id
                                                     AND tcb.fee_type_id = client_fee.fee_type_id
                                                     AND client_fee.is_deleted = 0
													 AND client_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=client_fee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date 
																				AND fee.Effective_Date<= GETDATE()
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON tcb.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                             AND isnull(sched_occ.description, '') = isnull(#tmpcrkeys.occ_description, '')
      LEFT JOIN  Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract un_cont ON sched.union_contract_id = un_cont.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                              AND isnull(un.description, '') = isnull(#tmpcrkeys.union_name, '')
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmpcrkeys.tracking_key_set_id = tks.tracking_key_set_id
      WHERE      isnull(tcb.line_type, '') != 'W'
      GROUP      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        COALESCE(tcb.tk1_val_fringe, CASE WHEN tcb.tk1_val = '' THEN '000' ELSE tcb.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk2_val), '') > '' THEN ' | '+tcb.tk2_val ELSE '' END + CASE
                                     WHEN
                                     isnull
                                     (CONVERT( VARCHAR,
                                     tcb.tk3_val), '') > '' THEN ' | '+tcb.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk4_val), '') > '' THEN ' | '+tcb.tk4_val ELSE '' END + CASE WHEN
                                     isnull(
                                     CONVERT
                                     ( VARCHAR, tcb.tk5_val), '') > '' THEN ' | '+tcb.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk6_val), '') > '' THEN ' | '+tcb.tk6_val ELSE '' END
                                     +
                                     CASE
                                     WHEN isnull(CONVERT(VARCHAR, tcb.tk7_val), '') > '' THEN ' | '+ tcb.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk8_val), '') > '' THEN
                                     ' | '+tcb.tk8_val
                                     ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk9_val), '') > '' THEN ' | '+ tcb.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk10_val), '') >
                                     ''
                                     THEN
                                     ' | '+tcb.tk10_val ELSE '' END),
        COALESCE(sched_occ.description, #tmpcrkeys.occ_description, ''),
        COALESCE(CASE
                   WHEN tcb.work_state = '' THEN
                     NULL
                   ELSE
                     tcb.work_state
                 END, #tmpcrkeys.work_state),
        COALESCE(un.description, #tmpcrkeys.union_name),
        tcb.description,
        COALESCE(CASE
                   WHEN client_fee.rate != 0 THEN
                     client_fee.rate
                   ELSE
                     NULL
                 END, CASE
                        WHEN isnull(CONVERT(VARCHAR, feeType.fee_type), '') = '' THEN
                          tcb.tax_rate
                        ELSE
                          feeType.rate
                      END)
      ORDER      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        tx_cost_code,
        MAX(tcb.line_type) DESC,
        tx_description

      --  Fringes (WC)
      --  effective dated WC rates
      SELECT     #tmpcrkeys.invoice_id,
                 ws.wc_group_id,
                 ws.wc_code_id,
                 ws.state,
                 MAX(ws.effective_date) AS effective_date,
                 MAX(ws.sub_wc_code) AS sub_wc_code
      INTO       #wc_state_effective
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Pr_Invoice inv ON #tmpcrkeys.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Cf_Wc_State ws ON COALESCE(ig.wc_group_id, proj.wc_group_id, cl.wc_group_id) = ws.wc_group_id
      WHERE      CONVERT(DATE, ws.effective_date) <= ig.pay_date
                 AND ws.is_employee_workers_comp = 0
      GROUP      BY
        #tmpcrkeys.invoice_id,
        ws.wc_group_id,
        ws.wc_code_id,
        ws.state

      INSERT #tmpcrtx
             (invoice_id,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmpcrkeys.invoice_id,
                 #tmpcrkeys.pay_sheet_id,
                 'b' AS tx_type,
                 COALESCE(sched_occ.description, #tmpcrkeys.occ_description, '') AS tx_occupation,
                 COALESCE(CASE
                            WHEN tcb.work_state = '' THEN
                              NULL
                            ELSE
                              tcb.work_state
                          END, #tmpcrkeys.work_state) AS tx_work_state,
                 COALESCE(un.description, #tmpcrkeys.union_name) AS tx_union_name,
                 COALESCE(tcb.tk1_val_fringe, CASE WHEN tcb.tk1_val = '' THEN '000' ELSE tcb.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk2_val), '') > '' THEN ' | '+tcb.tk2_val ELSE '' END +
                                              CASE
                                              WHEN isnull
                                              (CONVERT( VARCHAR,
                                              tcb.tk3_val), '') > '' THEN ' | '+tcb.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk4_val), '') > '' THEN ' | '+tcb.tk4_val ELSE '' END +
                                              CASE
                                              WHEN isnull(
                                              CONVERT
                                              ( VARCHAR, tcb.tk5_val), '') > '' THEN ' | '+tcb.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk6_val), '') > '' THEN ' | '+tcb.tk6_val
                                              ELSE
                                              ''
                                              END + CASE
                                              WHEN isnull(CONVERT(VARCHAR, tcb.tk7_val), '') > '' THEN ' | '+ tcb.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk8_val), '') > '' THEN
                                              ' | '+
                                              tcb.tk8_val
                                              ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk9_val), '') > '' THEN ' | '+ tcb.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR,
                                              tcb.tk10_val), ''
                                              ) > ''
                                              THEN ' | '+tcb.tk10_val ELSE '' END) AS tx_cost_code,
                 NULL AS tx_work_start,
                 NULL AS tx_work_end,
                 tcb.description AS tx_description,
                 SUM(isnull(tcb.amount_billed_on, 0)) AS tx_units,
                 wcState.rate AS tx_rate,
                 MAX(tcb.calc_by) AS tx_rate_type,
                 NULL AS tx_scale,
                 SUM(tcb.amount) AS tx_amount,
                 'b' AS tx_sort
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Cl_Client cl ON #tmpcrkeys.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing tcb ON tch.timecard_header_id = tcb.timecard_header_id
                                                    AND tcb.is_deleted = 0
      INNER JOIN Capspay.Cf_Wc_Code wcType ON tcb.wc_code_id = wcType.wc_code_id
                                              AND wcType.is_deleted = 0
      LEFT JOIN  #wc_state_effective ON #tmpcrkeys.invoice_id = #wc_State_Effective.invoice_id
                                        AND cl.wc_group_id = #wc_State_Effective.wc_group_id
                                        AND tcb.wc_code_id = #wc_State_Effective.wc_code_id
                                        AND tcb.work_state = #wc_State_Effective.state
      LEFT JOIN  Capspay.Cf_Wc_State wcState ON #wc_State_Effective.wc_group_id = wcState.wc_group_id
                                                AND #wc_State_Effective.wc_code_id = wcState.wc_code_id
                                                AND #wc_State_Effective.state = wcState.state
                                                AND #wc_State_Effective.effective_date = wcState.effective_date
                                                AND wcState.sub_wc_code = #wc_State_Effective.sub_wc_code
                                                AND wcState.is_deleted = 0
                                                AND wcState.is_employee_workers_comp = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON tcb.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                             AND isnull(sched_occ.description, '') = isnull(#tmpcrkeys.occ_description, '')
      LEFT JOIN  Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract un_cont ON sched.union_contract_id = un_cont.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                              AND isnull(un.description, '') = isnull(#tmpcrkeys.union_name, '')
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmpcrkeys.tracking_key_set_id = tks.tracking_key_set_id
      WHERE      tcb.line_type = 'W'
      GROUP      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        COALESCE(tcb.tk1_val_fringe, CASE WHEN tcb.tk1_val = '' THEN '000' ELSE tcb.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk2_val), '') > '' THEN ' | '+tcb.tk2_val ELSE '' END + CASE
                                     WHEN
                                     isnull
                                     (CONVERT( VARCHAR,
                                     tcb.tk3_val), '') > '' THEN ' | '+tcb.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk4_val), '') > '' THEN ' | '+tcb.tk4_val ELSE '' END + CASE WHEN
                                     isnull(
                                     CONVERT
                                     ( VARCHAR, tcb.tk5_val), '') > '' THEN ' | '+tcb.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk6_val), '') > '' THEN ' | '+tcb.tk6_val ELSE '' END
                                     +
                                     CASE
                                     WHEN isnull(CONVERT(VARCHAR, tcb.tk7_val), '') > '' THEN ' | '+ tcb.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk8_val), '') > '' THEN
                                     ' | '+tcb.tk8_val
                                     ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk9_val), '') > '' THEN ' | '+ tcb.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk10_val), '') >
                                     ''
                                     THEN
                                     ' | '+tcb.tk10_val ELSE '' END),
        COALESCE(sched_occ.description, #tmpcrkeys.occ_description, ''),
        COALESCE(CASE
                   WHEN tcb.work_state = '' THEN
                     NULL
                   ELSE
                     tcb.work_state
                 END, #tmpcrkeys.work_state),
        COALESCE(un.description, #tmpcrkeys.union_name),
        tcb.description,
        wcState.rate
      ORDER      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        tx_cost_code,
        tx_description

      --  Fringes (Union)
      INSERT #tmpcrtx
             (invoice_id,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmpcrkeys.invoice_id,
                 #tmpcrkeys.pay_sheet_id,
                 'b' AS tx_type,
                 COALESCE(sched_occ.description, #tmpcrkeys.occ_description, '') AS tx_occupation,
                 #tmpcrkeys.work_state AS tx_state,
                 COALESCE(un.description, #tmpcrkeys.union_name) AS tx_union_name,
                 COALESCE(tcb.tk1_val_fringe, CASE WHEN tcb.tk1_val = '' THEN '000' ELSE tcb.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk2_val), '') > '' THEN ' | '+tcb.tk2_val ELSE '' END +
                                              CASE
                                              WHEN isnull
                                              (CONVERT( VARCHAR,
                                              tcb.tk3_val), '') > '' THEN ' | '+tcb.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk4_val), '') > '' THEN ' | '+tcb.tk4_val ELSE '' END +
                                              CASE
                                              WHEN isnull(
                                              CONVERT
                                              ( VARCHAR, tcb.tk5_val), '') > '' THEN ' | '+tcb.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk6_val), '') > '' THEN ' | '+tcb.tk6_val
                                              ELSE
                                              ''
                                              END + CASE
                                              WHEN isnull(CONVERT(VARCHAR, tcb.tk7_val), '') > '' THEN ' | '+ tcb.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk8_val), '') > '' THEN
                                              ' | '+
                                              tcb.tk8_val
                                              ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk9_val), '') > '' THEN ' | '+ tcb.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR,
                                              tcb.tk10_val), ''
                                              ) > ''
                                              THEN ' | '+tcb.tk10_val ELSE '' END) AS tx_cost_code,
                 NULL AS tx_work_start,
                 NULL AS tx_work_end,
                 COALESCE(isnull(CONVERT(VARCHAR, frType.fringe_sub_type), ''), isnull(CONVERT(VARCHAR, ' - ' + frType.description), '')) AS tx_description,
                 SUM(isnull(tcb.fringe_quantity, 0)) AS tx_units,
                 CASE
                   WHEN MAX(tcb.calc_by) = '%' THEN
                     (MAX(tcb.fringe_rate) * 100)
                   ELSE
                     MAX(tcb.fringe_rate)
                 END AS tx_rate,
                 MAX(tcb.calc_by) AS tx_rate_type,
                 NULL AS tx_scale,
                 SUM(isnull(tcb.fringe_amount, 0)) AS tx_amount,
                 'c' AS tx_sort
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpcrkeys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcb ON tch.timecard_header_id = tcb.timecard_header_id
                                          AND tcb.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON tcb.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON tcb.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                             AND isnull(sched_occ.description, '') = isnull(#tmpcrkeys.occ_description, '')
      LEFT JOIN  Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract un_cont ON sched.union_contract_id = un_cont.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                              AND isnull(un.description, '') = isnull(#tmpcrkeys.union_name, '')
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmpcrkeys.tracking_key_set_id = tks.tracking_key_set_id
      WHERE      frType.is_holiday = 0
                 AND frType.is_vacation = 0
      GROUP      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        COALESCE(sched_occ.description, #tmpcrkeys.occ_description, ''),
        COALESCE(tcb.tk1_val_fringe, CASE WHEN tcb.tk1_val = '' THEN '000' ELSE tcb.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk2_val), '') > '' THEN ' | '+tcb.tk2_val ELSE '' END + CASE
                                     WHEN
                                     isnull
                                     (CONVERT( VARCHAR,
                                     tcb.tk3_val), '') > '' THEN ' | '+tcb.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk4_val), '') > '' THEN ' | '+tcb.tk4_val ELSE '' END + CASE WHEN
                                     isnull(
                                     CONVERT
                                     ( VARCHAR, tcb.tk5_val), '') > '' THEN ' | '+tcb.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk6_val), '') > '' THEN ' | '+tcb.tk6_val ELSE '' END
                                     +
                                     CASE
                                     WHEN isnull(CONVERT(VARCHAR, tcb.tk7_val), '') > '' THEN ' | '+ tcb.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk8_val), '') > '' THEN
                                     ' | '+tcb.tk8_val
                                     ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk9_val), '') > '' THEN ' | '+ tcb.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk10_val), '') >
                                     ''
                                     THEN
                                     ' | '+tcb.tk10_val ELSE '' END),
        #tmpcrkeys.work_state,
        COALESCE(un.description, #tmpcrkeys.union_name),
        COALESCE(isnull(CONVERT(VARCHAR, frType.fringe_sub_type), ''), isnull(CONVERT(VARCHAR, ' - ' + frType.description), '')),
        CASE
          WHEN tcb.calc_by = '%' THEN
            (tcb.fringe_rate * 100)
          ELSE
            tcb.fringe_rate
        END
      ORDER      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        tx_cost_code,
        tx_description

      --  Batch Fees
      INSERT #tmpcrtx
             (invoice_id,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmpcrkeys.invoice_id,
                 #tmpcrkeys.pay_sheet_id,
                 'b' AS tx_type,
                 #tmpcrkeys.occ_description AS tx_occupation,
                 #tmpcrkeys.work_state AS tx_state,
                 #tmpcrkeys.union_name AS tx_union_name,
                 CASE WHEN tcb.tk1_val = '' THEN '000' ELSE tcb.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk2_val), '') > '' THEN ' | '+tcb.tk2_val ELSE '' END + CASE WHEN isnull ( CONVERT(
                 VARCHAR,
                 tcb.tk3_val), '') > '' THEN ' | '+tcb.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk4_val), '') > '' THEN ' | '+tcb.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT(
                 VARCHAR,
                 tcb.tk5_val), '')
                 > '' THEN ' | '+tcb.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk6_val), '') > '' THEN ' | '+tcb.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk7_val),
                 '') >
                 '' THEN
                 ' | '+tcb.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk8_val), '') > '' THEN ' | '+tcb.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk9_val), '') > ''
                 THEN
                 ' | '+tcb.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk10_val), '') > '' THEN ' | '+tcb.tk10_val ELSE '' END AS tx_cost_code,
                 NULL AS tx_work_start,
                 NULL AS tx_work_end,
                 COALESCE(tcb.description, isnull(CONVERT(VARCHAR, feeType.description), '')) AS tx_description,
                 0 AS tx_units,
                 COALESCE(client_fee.rate, feeType.rate) AS tx_rate,
                 COALESCE(MAX(feeType.rate_type), MAX(tcb.calc_by)) AS tx_rate_type,
                 NULL AS tx_scale,
                 SUM(isnull(tcb.amount, 0)) AS tx_amount,
                 'd' AS tx_sort
      FROM       #tmpcrkeys
      INNER JOIN Capspay.Pa_Batch pb ON #tmpcrkeys.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch_Billing tcb ON pb.batch_id = tcb.batch_id
                                                 AND tcb.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON tcb.fee_type_id = feeType.fee_type_id
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id=#tmpcrkeys.invoice_id
	  AND inv.Is_Deleted=0
	  INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
	  AND ig.Is_Deleted=0
      LEFT JOIN  Capspay.Cl_Client_Fee client_fee ON proj.client_id = client_fee.client_id
                                                     AND tcb.fee_type_id = client_fee.fee_type_id
                                                     AND client_fee.is_deleted = 0
													  AND client_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=client_fee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND fee.Effective_Date<= GETDATE()
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
      WHERE      #tmpcrkeys.pay_sheet_id = -1
      GROUP      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        #tmpcrkeys.occ_description,
        CASE WHEN tcb.tk1_val = '' THEN '000' ELSE tcb.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk2_val), '') > '' THEN ' | '+tcb.tk2_val ELSE '' END + CASE WHEN isnull( CONVERT( VARCHAR,
        tcb.tk3_val), '') > '' THEN ' | '+tcb.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk4_val), '') > '' THEN ' | '+tcb.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT(VARCHAR,
        tcb.tk5_val), '') >
        '' THEN ' | '+tcb.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk6_val), '') > '' THEN ' | '+tcb.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk7_val), '') > ''
      THEN
        ' | '+tcb.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk8_val), '') > '' THEN ' | '+tcb.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk9_val), '') > '' THEN
        ' | '+tcb.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, tcb.tk10_val), '') > '' THEN ' | '+tcb.tk10_val ELSE '' END,
        #tmpcrkeys.work_state,
        #tmpcrkeys.union_name,
        COALESCE(tcb.description, isnull(CONVERT(VARCHAR, feeType.description), '')),
        COALESCE(client_fee.rate, feeType.rate)
      ORDER      BY
        #tmpcrkeys.invoice_id,
        #tmpcrkeys.pay_sheet_id,
        tx_cost_code,
        tx_description

      --  create aggregate table and 
      --  roll-ups for Cost Code and Category 
      --	aggr. CCs
      SELECT     cl.client_id,
                 ct.cat_type AS category_code,
                 MAX(ct.description) AS category_desc,
                 MAX(cgd.description) AS cost_code_desc,
                 CASE WHEN cc.tk1_val = '' THEN '000' ELSE cc.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk2_val), '') > '' THEN ' | '+cc.tk2_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR
                 ,
                 cc.tk3_val), ''
                 ) > '' THEN ' | '+cc.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk4_val), '') > '' THEN ' | '+cc.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT( VARCHAR, cc.tk5_val),
                 '') >
                 '' THEN
                 ' | '+cc.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk6_val), '') > '' THEN ' | '+cc.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk7_val), '') > '' THEN
                 ' | '
                 +cc.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk8_val), '') > '' THEN ' | '+cc.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk9_val), '') > '' THEN
                 ' | '+cc.tk9_val ELSE
                 '' END +
                 CASE WHEN isnull(CONVERT(VARCHAR, cc.tk10_val), '') > '' THEN ' | '+cc.tk10_val ELSE '' END AS cost_code,
                 --            cc.tk1_val AS cost_code,
                 MAX(cgd.description) AS cost_code_occupation
      INTO       #tmpcc
      FROM       #tmpcrkeys cl
      INNER JOIN Capspay.Cc_Cost_Group cg ON cl.eor_id = cg.eor_id
                                             AND cl.cost_group_id = cg.cost_group_id
                                             AND cg.is_deleted = 0
      INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cg.cost_group_id = cgd.cost_group_id
                                                     AND cgd.is_deleted = 0
      INNER JOIN Capspay.Cc_Cost_Code cc ON cgd.cost_code_id = cc.cost_code_id
                                            AND cl.eor_id = cc.eor_id
                                            AND cc.is_deleted = 0
      INNER JOIN Capspay.Cc_Cat_Type ct ON cgd.cat_type_id = ct.cat_type_id
                                           AND cl.eor_id = ct.eor_id
                                           AND ct.is_deleted = 0
      GROUP      BY
        cl.client_id,
        ct.cat_type,
        CASE WHEN cc.tk1_val = '' THEN '000' ELSE cc.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk2_val), '') > '' THEN ' | '+cc.tk2_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR,
      cc.tk3_val),
      ''
        ) > '' THEN ' | '+cc.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk4_val), '') > '' THEN ' | '+cc.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT ( VARCHAR, cc.tk5_val), '') >
      ''
      THEN
        ' | '+cc.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk6_val), '') > '' THEN ' | '+cc.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk7_val), '') > '' THEN
      ' | '+cc.tk7_val
        ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk8_val), '') > '' THEN ' | '+cc.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk9_val), '') > '' THEN ' | '+cc.tk9_val ELSE ''
      END +
        CASE WHEN isnull(CONVERT(VARCHAR, cc.tk10_val), '') > '' THEN ' | '+cc.tk10_val ELSE '' END

      --  base agg (tx plus category and CC)
      INSERT #tmpcragg
             (client_id,
              invoice_id,
              category_code,
              category_desc,
              cost_code,
              cost_code_desc,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_amount,
              tx_scale,
              tx_sort)
      SELECT     #tmpcrkeys.client_id,
                 #tmpcrkeys.invoice_id,
                 isnull(CONVERT(VARCHAR, category_code), '') AS category_code,
                 isnull(CONVERT(VARCHAR, category_desc), '') AS category_desc,
                 isnull(CONVERT(VARCHAR, cost_code), '') AS cost_code,
                 isnull(CONVERT(VARCHAR, cost_code_desc), '') AS cost_code_desc,
                 #tmpcrtx.pay_sheet_id,
                 #tmpcrtx.tx_type,
                 cost_code_occupation AS tx_occupation,
                 #tmpcrtx.tx_work_state,
                 #tmpcrtx.tx_union_name,
                 #tmpcrtx.tx_work_start,
                 #tmpcrtx.tx_work_end,
                 #tmpcrtx.tx_description,
                 #tmpcrtx.tx_units,
                 #tmpcrtx.tx_rate,
                 #tmpcrtx.tx_rate_type,
                 #tmpcrtx.tx_amount,
                 #tmpcrtx.tx_scale,
                 #tmpcrtx.tx_sort
      FROM       #tmpcrtx
      INNER JOIN (SELECT DISTINCT
                         invoice_id,
                         pay_sheet_id,
                         client_id
                  FROM   #tmpcrkeys) AS #tmpcrkeys ON #tmpcrtx.invoice_id = #tmpcrkeys.invoice_id
                                                      AND #tmpcrtx.pay_sheet_id = #tmpcrkeys.pay_sheet_id
      LEFT JOIN  #tmpcc cc ON #tmpcrkeys.client_id = cc.client_id
                              AND #tmpcrtx.tx_cost_code = cc.cost_code
      ORDER      BY
        category_code,
        cost_code,
        #tmpcrtx.invoice_id,
        #tmpcrtx.pay_sheet_id,
        #tmpcrtx.tx_type,
        cost_code_occupation,
        #tmpcrtx.tx_work_state,
        #tmpcrtx.tx_union_name,
        #tmpcrtx.tx_work_start,
        #tmpcrtx.tx_work_end,
        #tmpcrtx.tx_sort,
        #tmpcrtx.tx_description,
        #tmpcrtx.tx_units

      SET IDENTITY_INSERT #tmpcragg2 ON

      INSERT #tmpcragg2
             (table_id,
              client_id,
              invoice_id,
              category_code,
              category_desc,
              cost_code,
              cost_code_desc,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort,
              rownum,
              totalrownum)
      SELECT table_id,
             client_id,
             invoice_id,
             category_code,
             category_desc,
             cost_code,
             cost_code_desc,
             pay_sheet_id,
             tx_type,
             tx_occupation,
             tx_work_state,
             tx_union_name,
             tx_cost_code,
             tx_work_start,
             tx_work_end,
             tx_description,
             tx_units,
             tx_rate,
             tx_rate_type,
             tx_scale,
             tx_amount,
             tx_sort,
             rownum,
             totalrownum
      FROM   #tmpcragg

      SET IDENTITY_INSERT #tmpcragg2 OFF
      SET IDENTITY_INSERT #tmpcragg3 ON

      INSERT #tmpcragg3
             (table_id,
              client_id,
              invoice_id,
              category_code,
              category_desc,
              cost_code,
              cost_code_desc,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort,
              rownum,
              totalrownum)
      SELECT table_id,
             client_id,
             invoice_id,
             category_code,
             category_desc,
             cost_code,
             cost_code_desc,
             pay_sheet_id,
             tx_type,
             tx_occupation,
             tx_work_state,
             tx_union_name,
             tx_cost_code,
             tx_work_start,
             tx_work_end,
             tx_description,
             tx_units,
             tx_rate,
             tx_rate_type,
             tx_scale,
             tx_amount,
             tx_sort,
             rownum,
             totalrownum
      FROM   #tmpcragg

      SET IDENTITY_INSERT #tmpcragg3 OFF

      --  calc other aggregates
      --  cost code aggregate
      --  skip if only 1 pay sheet for the agg
      INSERT #tmpcragg
             (client_id,
              invoice_id,
              category_code,
              category_desc,
              cost_code,
              cost_code_desc,
              pay_sheet_id,
              tx_work_start,
              tx_work_end,
              tx_type,
              tx_union_name,
              tx_occupation,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount)
      SELECT     client_id,
                 #tmpcragg2.invoice_id,
                 category_code,
                 MAX(category_desc),
                 cost_code,
                 MAX(cost_code_desc),
                 0 AS pay_sheet_id,
                 MIN(tx_work_start) AS tx_work_start,
                 MAX(tx_work_end) AS tx_work_end,
                 tx_type,
                 CASE
                   WHEN tx_type = 'a' THEN
                     tx_union_name
                   ELSE
                     ''
                 END,
                 CASE
                   WHEN tx_type = 'a' THEN
                     tx_occupation
                   ELSE
                     ''
                 END,
                 tx_description,
                 SUM(tx_units) AS tx_units,
                 tx_rate,
                 MAX(tx_rate_type),
                 tx_scale,
                 SUM(tx_amount) AS tx_amount
      FROM       #tmpcragg2
      INNER JOIN(SELECT invoice_id,
                        category_code AS cat,
                        cost_code AS cost,
                        COUNT(DISTINCT pay_sheet_id) AS paysheet_count
                 FROM   #tmpcragg3
                 GROUP  BY
                  invoice_id,
                  category_code,
                  cost_code) aggCnt ON #tmpcragg2.invoice_id = aggCnt.invoice_id
                                       AND #tmpcragg2.category_code = aggCnt.cat
                                       AND #tmpcragg2.cost_code = aggCnt.cost
      WHERE      paysheet_count > 1
      GROUP      BY
        client_id,
        #tmpcragg2.invoice_id,
        category_code,
        cost_code,
        tx_type,
        CASE
          WHEN tx_type = 'a' THEN
            tx_union_name
          ELSE
            ''
        END,
        CASE
          WHEN tx_type = 'a' THEN
            tx_occupation
          ELSE
            ''
        END,
        tx_sort,
        tx_description,
        tx_rate,
        tx_scale

      --category_desc,cost_code_desc,tx_rate_type
      --  category aggregate
      --  skip if only 1 pay sheet for the agg
      INSERT #tmpcragg
             (client_id,
              invoice_id,
              category_code,
              category_desc,
              cost_code,
              cost_code_desc,
              pay_sheet_id,
              tx_work_start,
              tx_work_end,
              tx_type,
              tx_union_name,
              tx_occupation,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount)
      SELECT     client_id,
                 #tmpcragg2.invoice_id,
                 category_code,
                 MAX(category_desc),
                 '' AS cost_code,
                 '' AS cost_code_desc,
                 0 AS pay_sheet_id,
                 MIN(tx_work_start) AS tx_work_start,
                 MAX(tx_work_end) AS tx_work_end,
                 tx_type,
                 CASE
                   WHEN tx_type = 'a' THEN
                     tx_union_name
                   ELSE
                     ''
                 END,
                 CASE
                   WHEN tx_type = 'a' THEN
                     tx_occupation
                   ELSE
                     ''
                 END,
                 tx_description,
                 SUM(tx_units) AS tx_units,
                 tx_rate,
                 tx_rate_type,
                 tx_scale,
                 SUM(tx_amount) AS tx_amount
      FROM       #tmpcragg2
      INNER JOIN(SELECT invoice_id,
                        category_code AS cat,
                        COUNT(DISTINCT pay_sheet_id) AS paysheet_count
                 FROM   #tmpcragg3
                 GROUP  BY
                  invoice_id,
                  category_code) aggCnt ON #tmpcragg2.invoice_id = aggCnt.invoice_id
                                           AND #tmpcragg2.category_code = aggCnt.cat
      WHERE      paysheet_count > 1
                 AND isnull(CONVERT(VARCHAR, category_code), '') != ''
      GROUP      BY
        client_id,
        #tmpcragg2.invoice_id,
        category_code,
        tx_type,
        CASE
          WHEN tx_type = 'a' THEN
            tx_union_name
          ELSE
            ''
        END,
        CASE
          WHEN tx_type = 'a' THEN
            tx_occupation
          ELSE
            ''
        END,
        tx_sort,
        tx_description,
        tx_rate,
        tx_rate_type,
        tx_scale

      --
      --  work-around for issue with referencing temp table more than once in same query: clone the table
      --
      --SELECT TOP 0 * INTO #tmpCRAgg4 FROM #tmpCRAgg
      SET IDENTITY_INSERT #tmpcragg4 ON

      INSERT #tmpcragg4
             (table_id,
              client_id,
              invoice_id,
              category_code,
              category_desc,
              cost_code,
              cost_code_desc,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort,
              rownum,
              totalrownum)
      SELECT table_id,
             client_id,
             invoice_id,
             category_code,
             category_desc,
             cost_code,
             cost_code_desc,
             pay_sheet_id,
             tx_type,
             tx_occupation,
             tx_work_state,
             tx_union_name,
             tx_cost_code,
             tx_work_start,
             tx_work_end,
             tx_description,
             tx_units,
             tx_rate,
             tx_rate_type,
             tx_scale,
             tx_amount,
             tx_sort,
             rownum,
             totalrownum
      FROM   #tmpcragg

      SET IDENTITY_INSERT #tmpcragg4 OFF

      --
      --  sequence number within the inv, cat, code, pay sheet and type
      --
      UPDATE #tmpcragg
      SET    rownum = (SELECT COUNT(*)
                       FROM   #tmpcragg4
                       WHERE  #tmpcragg4.invoice_id = #tmpcragg.invoice_id
                              AND #tmpcragg4.category_code = #tmpcragg.category_code
                              AND #tmpcragg4.cost_code = #tmpcragg.cost_code
                              AND #tmpcragg4.pay_sheet_id = #tmpcragg.pay_sheet_id
                              AND #tmpcragg4.tx_type = #tmpcragg.tx_type
                              AND #tmpcragg4.table_id <= #tmpcragg.table_id)

      --SELECT TOP 0 * INTO #tmpCRAgg5 FROM #tmpCRAgg
      --INSERT #tmpCRAgg5 SELECT * FROM #tmpCRAgg
      SET IDENTITY_INSERT #tmpcragg5 ON

      INSERT #tmpcragg5
             (table_id,
              client_id,
              invoice_id,
              category_code,
              category_desc,
              cost_code,
              cost_code_desc,
              pay_sheet_id,
              tx_type,
              tx_occupation,
              tx_work_state,
              tx_union_name,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort,
              rownum,
              totalrownum)
      SELECT table_id,
             client_id,
             invoice_id,
             category_code,
             category_desc,
             cost_code,
             cost_code_desc,
             pay_sheet_id,
             tx_type,
             tx_occupation,
             tx_work_state,
             tx_union_name,
             tx_cost_code,
             tx_work_start,
             tx_work_end,
             tx_description,
             tx_units,
             tx_rate,
             tx_rate_type,
             tx_scale,
             tx_amount,
             tx_sort,
             rownum,
             totalrownum
      FROM   #tmpcragg

      SET IDENTITY_INSERT #tmpcragg5 OFF

      --  this is for report 'Print When Expression' only
      UPDATE #tmpcragg
      SET    totalrownum = (SELECT MAX(rownum)
                            FROM   #tmpcragg5
                            WHERE  #tmpcragg5.invoice_id = #tmpcragg.invoice_id
                                   AND #tmpcragg5.category_code = #tmpcragg.category_code
                                   AND #tmpcragg5.cost_code = #tmpcragg.cost_code
                                   AND #tmpcragg5.pay_sheet_id = #tmpcragg.pay_sheet_id
                                   AND #tmpcragg5.tx_type = #tmpcragg.tx_type)

      --  Client/Project/Employee data
      PRINT 'C'

      SELECT     DISTINCT
                 office.process_center_name AS Process_Center_Name,
                 isnull(office.addr_line_1, '') AS Addr_Line_1,
                 isnull(office.addr_line_2, '') AS Addr_Line_2,
                 isnull(office.addr_city, '') AS Addr_City,
                 isnull(office.addr_state, '') AS Addr_State,
                 isnull(office.addr_zip, '') AS Addr_Zip,
                 isnull(office.addr_country, '') AS Addr_Country,
                 isnull(office.phone, '') AS phone,
                 isnull(office.fax, '') AS fax,
                 '' AS email,
                 #tmpcrkeys.invoice_id,
                 #tmpcrkeys.pay_sheet_id,
                 cl.am_customer_num AS am_customer_num,
                 cl.client_id AS client_id,
                 REPLACE((STUFF((SELECT DISTINCT
                                        concat(',', cli1.client_name)
                                 FROM   Capspay.Cl_Client cli1
                                 WHERE  proj.client_id = cli1.client_id
                                 ORDER  BY
                                  concat(',', cli1.client_name)
                                 FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Client_Name,
                 STUFF((SELECT     DISTINCT
                                   concat(',', cont_type.contract_type)
                        FROM       Capspay.Cl_Project proj3
                        INNER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj3.contract_type_id
                                                                         AND cont_type.is_deleted = 0
                        WHERE      pb.project_id = proj3.project_id
                                   AND proj3.is_deleted = 0
                        ORDER      BY
                         concat(',', cont_type.contract_type)
                        FOR Xml Path ('')), 1, 1, '') AS client_type,
                 STUFF((SELECT DISTINCT
                               concat(',', proj4.proj_name)
                        FROM   Capspay.Cl_Project proj4
                        WHERE  pb.project_id = proj4.project_id
                               AND proj4.is_deleted = 0
                        ORDER  BY
                         concat(',', proj4.proj_name)
                        FOR Xml Path ('')), 1, 1, '') AS Proj_Name,
                 STUFF((SELECT DISTINCT
                               concat(',', proj2.job_number)
                        FROM   Capspay.Cl_Project proj2
                        WHERE  pb.project_id = proj2.project_id
                               AND proj2.is_deleted = 0
                        ORDER  BY
                         concat(',', proj2.job_number)
                        FOR Xml Path ('')), 1, 1, '') AS job_number,
                 inv.invoice_num AS invoice_num,
                 STUFF((SELECT DISTINCT
                               concat(',', batch1.batch_id)
                        FROM   Capspay.Pa_Batch batch1
                        WHERE  inv.invoice_id = batch1.invoice_id
                               AND batch1.is_deleted = 0
                        ORDER  BY
                         concat(',', batch1.batch_id)
                        FOR Xml Path ('')), 1, 1, '') AS batches,
                 ps.project_employee_id AS project_employee_id,
                 ps.eor_employee_id AS eor_employee_id,
                 CASE
                   WHEN LEN(isnull(ps.ssn, '')) > 8 THEN
                     STUFF((STUFF(ps.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     ps.ssn
                 END AS SSN,
                 (isnull(ps.last_name + ', ', '')) + isnull(ps.first_name, '') + (isnull(' ' + ps.middle_initial, '')) AS payee,
                 loan_out.corp_name AS corp_name,
                 loan_out.fed_id AS fed_id,
                 ig.invoice_group_id AS invoice_group_id,
                 ig.pay_date AS pay_date
      INTO       #tmpcrregister
      FROM       (SELECT DISTINCT
                         invoice_id,
                         pay_sheet_id
                  FROM   #tmpcrkeys) AS #tmpcrkeys
      INNER JOIN Capspay.Pr_Invoice inv ON #tmpcrkeys.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
      LEFT JOIN  Capspay.Ps_Pay_Sheet ps ON #tmpcrkeys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id

      --  final RS
      SELECT     REPLACE(#tmpcrregister.process_center_name, '&amp;', '&') AS Process_Center_Name,
                 #tmpcrregister.addr_line_1,
                 #tmpcrregister.addr_line_2,
                 #tmpcrregister.addr_city,
                 #tmpcrregister.addr_state,
                 #tmpcrregister.addr_zip,
                 #tmpcrregister.addr_country,
                 #tmpcrregister.phone,
                 #tmpcrregister.fax,
                 #tmpcrregister.email,
                 #tmpcragg.category_code,
                 REPLACE(#tmpcragg.category_desc, '&amp;', '&') AS category_desc,
                 #tmpcragg.cost_code,
                 REPLACE(#tmpcragg.cost_code_desc, '&amp;', '&') AS cost_code_desc,
                 #tmpcrregister.client_id AS idClient,
                 #tmpcrregister.pay_sheet_id AS idPay_sheet,
                 #tmpcrregister.am_customer_num,
                 REPLACE(#tmpcrregister.client_name, '&amp;', '&') AS Client_Name,
                 REPLACE(#tmpcrregister.client_type, '&amp;', '&') AS client_type,
                 REPLACE(#tmpcrregister.proj_name, '&amp;', '&') AS Proj_Name,
                 #tmpcrregister.job_number,
                 #tmpcrregister.invoice_num,
                 #tmpcrregister.batches,
                 #tmpcrregister.project_employee_id AS idProject_employee,
                 #tmpcrregister.eor_employee_id AS ideor_employee,
                 #tmpcrregister.ssn,
                 #tmpcrregister.payee,
                 REPLACE(#tmpcrregister.corp_name, '&amp;', '&') AS corp_name,
                 #tmpcrregister.fed_id,
                 #tmpcrregister.invoice_group_id AS idInvoice_group,
                 #tmpcrregister.pay_date,
                 #tmpcragg.tx_type,
                 REPLACE(#tmpcragg.tx_occupation, '&amp;', '&') AS tx_occupation,
                 #tmpcragg.tx_work_state,
                 REPLACE(#tmpcragg.tx_union_name, '&amp;', '&') AS tx_union_name,
                 #tmpcragg.tx_work_start,
                 #tmpcragg.tx_work_end,
                 #tmpcragg.tx_description,
                 #tmpcragg.tx_units,
                 CASE
                   WHEN #tmpcragg.tx_rate = 0 THEN
                     NULL
                   ELSE
                     #tmpcragg.tx_rate
                 END AS tx_rate,
                 CASE
                   WHEN #tmpcragg.tx_rate = 0 THEN
                     NULL
                   ELSE
                     lu.description
                 END AS tx_rate_type,
                 #tmpcragg.tx_scale,
                 #tmpcragg.tx_amount,
                 #tmpcragg.rownum,
                 #tmpcragg.totalrownum,
                 #tmpcrregister.invoice_num AS aggregate_by,
                 @V_Eor_Name AS eor_name,
                 @V_Logo_Path AS logo_path,
                 @V_User_Name AS UserName
      FROM       #tmpcragg
      INNER JOIN #tmpcrregister ON #tmpcrregister.invoice_id = #tmpcragg.invoice_id
                                   AND #tmpcrregister.pay_sheet_id = #tmpcragg.pay_sheet_id
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = #tmpcragg.tx_rate_type
      ORDER      BY
        REPLACE(#tmpcrregister.client_name, '&amp;', '&'),
        REPLACE(#tmpcrregister.proj_name, '&amp;', '&'),
        #tmpcrregister.invoice_num,
        #tmpcragg.category_code,
        CASE
          WHEN #tmpcragg.cost_code = '' THEN
            'z'
          ELSE
            'a'
        END,
        #tmpcragg.cost_code,
        CASE
          WHEN #tmpcragg.pay_sheet_id = 0 THEN
            'z'
          ELSE
            'a'
        END,
        CASE
          WHEN isnull(CONVERT(VARCHAR, #tmpcrregister.payee), '') = '' THEN
            'z'
          ELSE
            #tmpcrregister.payee
        END,
        #tmpcrregister.ssn,
        #tmpcrregister.pay_sheet_id,
        #tmpcragg.tx_type,
        #tmpcragg.rownum,
        #tmpcragg.tx_sort,
        #tmpcragg.tx_description,
        #tmpcragg.tx_units,
        #tmpcragg.tx_rate,
        #tmpcragg.tx_scale,
        #tmpcragg.tx_amount

      IF OBJECT_ID('tempdb..#tmpCRKeys') IS NOT NULL
        DROP TABLE #tmpcrkeys

      IF OBJECT_ID('tempdb..#tmpCRKeys0') IS NOT NULL
        DROP TABLE #tmpcrkeys0

      IF OBJECT_ID('tempdb..#tmpcrkeys') IS NOT NULL
        DROP TABLE #tmpcrkeys

      IF OBJECT_ID('tempdb..#tmpCRTx') IS NOT NULL
        DROP TABLE #tmpcrtx

      IF OBJECT_ID('tempdb..#tmpCRAgg') IS NOT NULL
        DROP TABLE #tmpcragg

      IF OBJECT_ID('tempdb..#tmpCRAgg2') IS NOT NULL
        DROP TABLE #tmpcragg2

      IF OBJECT_ID('tempdb..#tmpCRAgg3') IS NOT NULL
        DROP TABLE #tmpcragg3

      IF OBJECT_ID('tempdb..#tmpCRAgg4') IS NOT NULL
        DROP TABLE #tmpcragg4

      IF OBJECT_ID('tempdb..#tmpCRAgg5') IS NOT NULL
        DROP TABLE #tmpcragg5

      IF OBJECT_ID('tempdb..#tmpCRRegister') IS NOT NULL
        DROP TABLE #tmpcrregister

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_state_effective

      IF OBJECT_ID('tempdb..#tmpCC') IS NOT NULL
        DROP TABLE #tmpcc
  END 
GO


