use caps_pay_payroll_stage
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
declare @P_Client_Id              VARCHAR(MAX),
                                                  @P_Project_Id             VARCHAR(MAX),
                                                  @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                                  @P_Invoice_Group_Id_From  BIGINT=1325723,
                                                  @P_Invoice_Group_Id_To    BIGINT=1325723,
                                                  @P_Invoice_Num_From       BIGINT,
                                                  @P_Invoice_Num_To         BIGINT,
                                                  @P_Batch_Id_From          BIGINT,
                                                  @P_Batch_Id_To            BIGINT,
                                                  @P_Ssn_From               VARCHAR(10),
                                                  @P_Ssn_To                 VARCHAR(10),
                                                  @P_Invoice_Date_From      DATE,
                                                  @P_Invoice_Date_To        DATE,
                                                  @P_Aggregate_By           VARCHAR(50),
                                                  @P_Eor_Id                 TINYINT=1,
                                                  @P_User_Id                INT=10347,
                                                  @P_Report_Id              TINYINT,--1 - Batch Entry Audit, 2 - Features, 3 - BMP
                                                  @P_Is_Gtn_Process         BIT=0,
                                                                                                                                                                                      @P_Is_Gtn                                                                   BIT,
                                                                                                                                                                                      @P_ReportId                                                INT
                              BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      --  variables
      DECLARE @V_Username VARCHAR(255);
      DECLARE @V_Eor_Name VARCHAR(255);
      DECLARE @V_Logo_Path VARCHAR(500);
      DECLARE @V_Cliprod_Count INT;
      DECLARE @Sql NVARCHAR(MAX);
      DECLARE @V_Print_Params VARCHAR(MAX);
      DECLARE @V_Batch_Count INT;
      DECLARE @V_Errors_Count INT;
      DECLARE @Report_name VARCHAR(10);

      IF @P_Report_Id IS NULL
        SET @P_Report_Id = 1

               
                              
      IF OBJECT_ID('tempdb..#tmp_cba') IS NOT NULL
        SET @Report_name = (SELECT *     
                            FROM   #tmp_cba);

      -- Changes made as per Ticket# 1834
     SET @V_Batch_Count = (SELECT     isnull(COUNT(DISTINCT pb.batch_id), 0)
                            FROM       Capspay.Pa_Batch pb
                            INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                 AND inv.is_deleted = 0
                            INNER JOIN Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = inv.invoice_group_id
                                                                        AND invg.is_deleted = 0
                            WHERE pb.Is_Deleted = 0 AND inv.invoice_group_id = isnull(@P_Invoice_Group_Id_From, 0));

        IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = (CASE
                                 WHEN @V_Batch_Count > 1 THEN
                                   'Invoice'
                                 ELSE
                                   'Timecard'
                               END);
--select @P_Aggregate_By


      --IF @P_Aggregate_By IS NULL
      --  SET @P_Aggregate_By = 'Timecard';
      SET @V_Username = (SELECT concat(isnull(Usr.first_name, ''), ' ', isnull(Usr.last_name, ''))
                         FROM   Capspay.Sys_Security_User usr
                         WHERE  Usr.security_user_id = @P_User_Id);
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   Capspay.Aa_Eor
                         WHERE  eor_id = @P_Eor_Id
                                AND is_deleted = 0);
      SET @V_Logo_Path = (SELECT isnull(RTRIM(LTRIM(logo_path)), '')
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0);

      IF OBJECT_ID('tempdb..#BEAKeys') IS NOT NULL
        DROP TABLE #beakeys;

      IF OBJECT_ID('tempdb..#BEATx') IS NOT NULL
        DROP TABLE #beatx;

      IF OBJECT_ID('tempdb..#BEATxGarTrust') IS NOT NULL
        DROP TABLE #beatxgartrust;

      IF OBJECT_ID('tempdb..#BEAHol') IS NOT NULL
        DROP TABLE #beahol;

      IF OBJECT_ID('tempdb..#beavac') IS NOT NULL
        DROP TABLE #beavac;

      IF OBJECT_ID('tempdb..#BEAAgg') IS NOT NULL
        DROP TABLE #beaagg;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#beatxtemp') IS NOT NULL
        DROP TABLE #beatxtemp

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_gross_occ') IS NOT NULL
        DROP TABLE #tmp_gross_occ

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results

      CREATE TABLE #beakeys
        (
           tracking_key_set_id    SMALLINT,
           project_employee_id    INT,
           eor_employee_id        INT,
           batch_id               BIGINT,
           pay_sheet_id           BIGINT,
           timecard_header_id     BIGINT,
           start_of_week          DATE,
           client_prod_job_num_id INT,
           pay_frequency          VARCHAR(10),
           as_of_date             DATETIME,
           is_suppress_pension    BIT,
           is_corp                BIT,
           invoice_group_id       BIGINT,
           is_dd                  BIT,
           is_paper_less          BIT,
           is_features            BIT,
           aggregate_by           VARCHAR(50),
           timecard_type          VARCHAR(5)
        );

      CREATE INDEX Ix_beakeys_eor_employee_id
        ON #beakeys( eor_employee_id );

      CREATE INDEX Ix_beakeys_pay_sheet_id
        ON #beakeys( pay_sheet_id );

      CREATE INDEX Ix_beakeys_timecard_header_id
        ON #beakeys( timecard_header_id );

      CREATE TABLE #beaagg
        (
           aggregate_by        VARCHAR(50),
           aggregate_by_header VARCHAR(20),
           invoice_group_id    BIGINT,
           client_name         VARCHAR(4000),
           client_id           VARCHAR(4000),
           am_customer_num     VARCHAR(4000),
           client_type         VARCHAR(4000),
           proj_name           VARCHAR(MAX),
           project_id          VARCHAR(4000),
           job_number          VARCHAR(4000),
           [description]       VARCHAR(4000),
           am_job_num          VARCHAR(4000),
           [batches]           VARCHAR(4000),
           batch_notes         VARCHAR(4000)
        );

      CREATE INDEX Ix_beaagg_invoice_group_id
        ON #beaagg( invoice_group_id );

      CREATE TABLE #beatx
        (
           table_id               INT IDENTITY,
           project_employee_id    BIGINT DEFAULT NULL,
           timecard_header_id     BIGINT DEFAULT NULL,
           tx_type                INT DEFAULT '0' NOT NULL,
           union_id               VARCHAR(20) DEFAULT '',
           work_state             VARCHAR(20) DEFAULT NULL,
           loc_code               VARCHAR(50) DEFAULT NULL,
           loc_name               VARCHAR(45) DEFAULT NULL,
           loc_state              VARCHAR(2) DEFAULT NULL,
           contract_type          VARCHAR(20),
           [contract_name]        VARCHAR(128),
           wcomp_type_code        VARCHAR(15) DEFAULT NULL,
           sort_order             VARCHAR(20) DEFAULT NULL,
           occ_code               VARCHAR(20) DEFAULT NULL,
           occ_description        VARCHAR(255) DEFAULT NULL,
           client_prod_job_num_id INT NULL,
           prod_job_num           VARCHAR(15) DEFAULT '' NOT NULL,
           prod_job_desc          VARCHAR(60) DEFAULT '' NOT NULL,
           work_start_date        DATETIME DEFAULT NULL,
           work_end_date          DATETIME DEFAULT NULL,
           ac_ln1                 VARCHAR(MAX),
           ac_ln2                 VARCHAR(MAX),
           tk1_val                VARCHAR(20) DEFAULT NULL,
           tk2_val                VARCHAR(20) DEFAULT NULL,
           tk3_val                VARCHAR(20) DEFAULT NULL,
           tk4_val                VARCHAR(20) DEFAULT NULL,
           tk5_val                VARCHAR(20) DEFAULT NULL,
           tk6_val                VARCHAR(20) DEFAULT NULL,
           tk7_val                VARCHAR(20) DEFAULT NULL,
           tk8_val                VARCHAR(20) DEFAULT NULL,
           tk9_val                VARCHAR(20) DEFAULT NULL,
           tk10_val               VARCHAR(20) DEFAULT NULL,
           cost_code_hdr          VARCHAR(15) DEFAULT '' NOT NULL,
           cost_code              VARCHAR(50) DEFAULT '' NOT NULL,
           payment_type           VARCHAR(255) DEFAULT NULL,
           pay_units              DECIMAL(31, 2) DEFAULT 0,
           calc_rate              DECIMAL(20, 6) DEFAULT '0.000000' NOT NULL,
           pay_amount             DECIMAL(20, 6) DEFAULT 0,
           taxable_pay_amount     DECIMAL(31, 2) DEFAULT 0,
           non_taxable_pay_amount DECIMAL(31, 2) DEFAULT 0,
           pension_hours          DECIMAL(31, 2) DEFAULT NULL,
           rate_units             VARCHAR(3) DEFAULT NULL,
           is_hide_rate           TINYINT DEFAULT 0,
           vac_hol_paid           DECIMAL(31, 2) DEFAULT 0,
           holiday_accrued        DECIMAL(35, 2) DEFAULT '0.00' NOT NULL,
                                 isinfoonly             BIT,
           paytypecode            varchar(300),
           is_billable_deduction  INT DEFAULT '0' NOT NULL,
           hour_units             DECIMAL(31, 2) DEFAULT 0,
           timecard_type          VARCHAR(5),
           dup_tc                 INT
        );

      CREATE INDEX Ix_beatx_timecard_header_id
        ON #beatx( timecard_header_id );

      CREATE TABLE #beatxtemp
        (
           consecutive_group_id   VARCHAR(10),
           prev_work_end_date     DATE,
           table_id               INT,
           project_employee_id    BIGINT DEFAULT NULL,
           timecard_header_id     BIGINT DEFAULT NULL,
           tx_type                INT DEFAULT '0' NOT NULL,
           union_id               VARCHAR(20) DEFAULT '',
           work_state             VARCHAR(20) DEFAULT NULL,
           loc_code               VARCHAR(50) DEFAULT NULL,
           loc_name               VARCHAR(45) DEFAULT NULL,
           loc_state              VARCHAR(2) DEFAULT NULL,
           contract_type          VARCHAR(20),
           [contract_name]        VARCHAR(128),
           wcomp_type_code        VARCHAR(15) DEFAULT NULL,
           sort_order             VARCHAR(20) DEFAULT NULL,
           occ_code               VARCHAR(20) DEFAULT NULL,
           occ_description        VARCHAR(255) DEFAULT NULL,
           client_prod_job_num_id INT NULL,
           prod_job_num           VARCHAR(15) DEFAULT '' NOT NULL,
           prod_job_desc          VARCHAR(60) DEFAULT '' NOT NULL,
           work_start_date        DATETIME DEFAULT NULL,
           work_end_date          DATETIME DEFAULT NULL,
           ac_ln1                 VARCHAR(MAX),
           ac_ln2                 VARCHAR(MAX),
           tk1_val                VARCHAR(20) DEFAULT NULL,
           tk2_val                VARCHAR(20) DEFAULT NULL,
           tk3_val                VARCHAR(20) DEFAULT NULL,
           tk4_val                VARCHAR(20) DEFAULT NULL,
           tk5_val                VARCHAR(20) DEFAULT NULL,
           tk6_val                VARCHAR(20) DEFAULT NULL,
           tk7_val                VARCHAR(20) DEFAULT NULL,
           tk8_val                VARCHAR(20) DEFAULT NULL,
           tk9_val                VARCHAR(20) DEFAULT NULL,
           tk10_val               VARCHAR(20) DEFAULT NULL,
           cost_code_hdr          VARCHAR(15) DEFAULT '' NOT NULL,
           cost_code              VARCHAR(50) DEFAULT '' NOT NULL,
           payment_type           VARCHAR(255) DEFAULT NULL,
           pay_units              DECIMAL(31, 2) DEFAULT NULL,
           calc_rate              DECIMAL(20, 6) DEFAULT '0.000000' NOT NULL,
           pay_amount             DECIMAL(31, 2) DEFAULT 0,
           taxable_pay_amount     DECIMAL(31, 2) DEFAULT 0,
           non_taxable_pay_amount DECIMAL(31, 2) DEFAULT 0,
           pension_hours          DECIMAL(31, 2) DEFAULT NULL,
           rate_units             VARCHAR(3) DEFAULT NULL,
           is_hide_rate           TINYINT,
           vac_hol_paid           DECIMAL(31, 2) DEFAULT NULL,
           holiday_accrued        DECIMAL(35, 2) DEFAULT '0.00' NOT NULL,
                                 isinfoonly             BIT,
           paytypecode            varchar(300),
           is_billable_deduction  INT DEFAULT '0' NOT NULL,
           hour_units             DECIMAL(31, 2) DEFAULT NULL,
           timecard_type          VARCHAR(5),
           dup_tc                 INT
        )

      CREATE INDEX Ix_beatxtemp_timecard_header_id
        ON #beatxtemp(timecard_header_id)

      CREATE TABLE #beatxgartrust
        (
           project_employee_id BIGINT DEFAULT NULL,
           pay_sheet_id        BIGINT DEFAULT NULL,
           timecard_header_id  BIGINT DEFAULT NULL,
           work_start_date     DATE DEFAULT NULL,
           work_end_date       DATE DEFAULT NULL,
           tx_type             INT DEFAULT '0' NOT NULL,
           sort_order          VARCHAR(20) DEFAULT NULL,
           cost_code           VARCHAR(50) DEFAULT '' NOT NULL,
           payment_type        VARCHAR(255) DEFAULT NULL,
           pay_amount          DECIMAL(31, 2) DEFAULT NULL
        );

      CREATE INDEX Ix_beatxgartrust_timecard_header_id
        ON #beatxgartrust( timecard_header_id );

      CREATE TABLE #working_table
        (
           table_id                  INT,
           consecutive_sets_id       INT,
           consecutive_subset_id     INT,
           consecutive_group_calc_id INT,
           prev_work_end_date        DATE,
           work_start_date           DATE,
           is_exempt                 BIT
        )

      CREATE NONCLUSTERED INDEX Ix_#working_table_consecutive_sets_id
        ON [dbo].[#working_table] ([consecutive_sets_id])

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )

                              SET @Sql
                              = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '''
                                 + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ''' UNION ALL Select ''') + '''';

      EXEC sp_executesql
        @Sql

      --  -------------------------
      --  Keys
      --  -------------------------
      IF (@P_Is_Gtn_Process = 1)
        BEGIN
            INSERT INTO #beakeys
            SELECT          DISTINCT
                            isnull(Proj.tracking_key_set_id, Cl.tracking_key_set_id) AS Tracking_key_set_id,
                            Tch.project_employee_id,
                            Cl_emp.eor_employee_id,
                            Pb.batch_id,
                            Tch.pay_sheet_id,
                            Tch.timecard_header_id,
                            Tch.start_of_week,
                            isnull(Cpjn.client_prod_job_num_id, 0) AS Client_prod_job_num_id,
                            CASE
                              WHEN COALESCE(Ps.pay_frequency, iif(isnull(tch.pay_freq, '') = '', NULL, tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) IS NULL THEN
                                'W'
                              ELSE
                                COALESCE(Ps.pay_frequency, iif(isnull(tch.pay_freq, '') = '', NULL, tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)
                            END AS Pay_frequency,
                            CASE
                              WHEN Ig.pay_date IS NULL THEN
                                GETDATE()
                              ELSE
                                CONVERT( VARCHAR, Ig.pay_date) + ' 23:59:59'
                            END AS As_of_date,
                            CASE
                              WHEN Cl.is_force_no_fringe_calc = 1
                                    OR isnull(Tch.is_no_pension, 0) = 1 THEN
                                1
                              ELSE
                                0
                            END AS Is_suppress_pension,
                            iif(emp.employee_type_id = 2, 1, 0) AS Is_corp,
                            isnull(Ig.invoice_group_id, 0) AS Invoice_group_id,
                            CASE
                              WHEN emp.is_direct_deposit = 1 THEN
                                1
                              ELSE
                                0
                            END AS Is_dd,
                            0 AS Is_paper_less,
                            CASE
                              WHEN UPPER(RTRIM(LTRIM(Tks.set_name))) = 'FEATURES' THEN
                                1
                              ELSE
                                0
                            END AS Is_features,
                            CASE
                              WHEN @P_Aggregate_By = 'Timecard' THEN
                                CAST(Tch.timecard_header_id AS VARCHAR)
                              WHEN @P_Aggregate_By = 'Batch' THEN
                                CAST(Pb.batch_id AS VARCHAR)
                              WHEN @P_Aggregate_By = 'Invoice' THEN
                                CONVERT(VARCHAR, Inv.invoice_num)
                              WHEN @P_Aggregate_By = 'CPJN' THEN
                                CONVERT(VARCHAR, isnull(Cpjn.client_prod_job_num_id, 0))
                              WHEN @P_Aggregate_By = 'Project' THEN
                                Proj.proj_name
                              ELSE
                                CAST(Tch.timecard_header_id AS VARCHAR)
                            END AS Aggregate_by,
                            tc_type.timecard_type
                                                                           
                                                                                                         
            FROM            Capspay.Pr_Invoice_Group ig
            INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                      AND inv.is_deleted = 0
            INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                   AND pb.is_deleted = 0
            INNER JOIN      Capspay.Tc_Timecard_Header tch ON Pb.batch_id = Tch.batch_id
                                                              AND Tch.is_deleted = 0
            INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id AND proj.Is_Deleted = 0
            INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id AND cl.Is_Deleted = 0
            INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id AND proj_emp.Is_Deleted = 0
            INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id AND cl_emp.Is_Deleted = 0
            LEFT JOIN       Capspay.Ps_Pay_Sheet ps ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                       AND Ps.is_deleted = 0
            INNER JOIN      Capspay.Eo_Eor_Employee emp ON COALESCE(Ps.eor_employee_id, Cl_emp.eor_employee_id) = emp.eor_employee_id
                                                           AND emp.is_deleted = 0
            LEFT JOIN       Capspay.Cl_Client_Prod_Job_Num cpjn ON Tch.client_prod_job_num_id = Cpjn.client_prod_job_num_id
                                                                   AND Cpjn.is_deleted = 0
            LEFT JOIN       Capspay.Su_Tracking_Key_Set tks ON COALESCE(Proj.tracking_key_set_id, Cl.tracking_key_set_id) = Tks.tracking_key_set_id AND tks.Is_Deleted = 0
            LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                                AND tc_type.is_deleted = 0
            WHERE           (@P_Invoice_Group_Id_From IS NULL
                              OR (Ig.invoice_group_id = CONVERT(BIGINT, @P_Invoice_Group_Id_From)))
                            AND emp.eor_id = @P_Eor_Id
                            AND ig.is_deleted = 0
        END
      ELSE
        BEGIN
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

            IF @P_Client_Id IS NOT NULL
              BEGIN
                  SET @V_Print_Params = concat(@V_Print_Params, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                                   concat(';', icl.am_customer_num)
                                                                                            FROM   Capspay.Cl_Client icl
                                                                                            JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id AND icl.Is_Deleted = 0
                                                                                            ORDER  BY
                                                                                             concat(';', icl.am_customer_num)
                                                                                            FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
              END

            IF @P_Project_Id IS NOT NULL
              BEGIN
                  SET @V_Print_Params = concat(@V_Print_Params, 'Project : ', (SELECT DISTINCT
                                                                                      STUFF((SELECT DISTINCT
                                                                                                    concat(';', icl.proj_name)
                                                                                             FROM   Capspay.Cl_Project icl
                                                                                             JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id AND icl.Is_Deleted = 0
                                                                                             ORDER  BY
                                                                                              concat(';', icl.proj_name)
                                                                                             FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
              END

            IF @P_Client_Prod_Job_Num_Id IS NOT NULL
              BEGIN
                  SET @V_Print_Params = concat(@V_Print_Params, 'Job : ', (SELECT DISTINCT
                                                                                  STUFF((SELECT DISTINCT
                                                                                                concat(';', icl.prod_job_num)
                                                                                         FROM   Capspay.Cl_Client_Prod_Job_Num icl
                                                                                         JOIN   #tmp_client_prod_job_num_id ON #tmp_Client_Prod_Job_Num_Id.client_prod_job_num_id = icl.prod_job_num AND icl.Is_Deleted = 0
                                                                                         ORDER  BY
                                                                                          concat(';', icl.prod_job_num)
                                                                                         FOR XML PATH ('')), 1, 1, '') AS Prod_Job_Num), ';    ')
              END

            IF @P_Invoice_Group_Id_From IS NOT NULL
              BEGIN
                  SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Group : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From))

                  IF @P_Invoice_Group_Id_To IS NOT NULL
                     AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
                    SET @V_Print_Params = concat(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To))
                  ELSE
                    SET @V_Print_Params = concat(@V_Print_Params, ';    ')
              END

            IF @P_Invoice_Num_From IS NOT NULL
              BEGIN
                  SET @V_Print_Params = concat(@V_Print_Params, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From))

                  IF @P_Invoice_Num_To IS NOT NULL
                     AND @P_Invoice_Num_To != @P_Invoice_Num_From
                    SET @V_Print_Params = concat(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Invoice_Num_To))
                  ELSE
                    SET @V_Print_Params = concat(@V_Print_Params, ';    ')
              END

            IF @P_Batch_Id_From IS NOT NULL
              BEGIN
                  SET @V_Print_Params = concat(@V_Print_Params, 'Batch : ', CONVERT(VARCHAR, @P_Batch_Id_From))

                  IF @P_Batch_Id_To IS NOT NULL
                     AND @P_Batch_Id_To != @P_Batch_Id_From
                    SET @V_Print_Params = concat(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Batch_Id_To))
                  ELSE
                    SET @V_Print_Params = concat(@V_Print_Params, ';    ')
              END

            IF @P_Ssn_From IS NOT NULL
              BEGIN
                  SET @V_Print_Params = concat(@V_Print_Params, 'SSN : ', @P_Ssn_From)

                  IF @P_Ssn_To IS NOT NULL
                     AND @P_Ssn_To != @P_Ssn_From
                    SET @V_Print_Params = concat(@V_Print_Params, ' to ', @P_Ssn_To)
                  ELSE
                    SET @V_Print_Params = concat(@V_Print_Params, ';    ')
              END

            IF @P_Invoice_Date_From IS NOT NULL
              BEGIN
                  SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Date : ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

                  IF @P_Invoice_Date_To IS NOT NULL
                     AND @P_Invoice_Date_To != @P_Invoice_Date_From
                    SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
                  ELSE
                    SET @V_Print_Params = concat(@V_Print_Params, ';    ')
              END

            IF @P_Aggregate_By IS NOT NULL
              SET @V_Print_Params = concat(@V_Print_Params, 'Aggregate By: ', @P_Aggregate_By, ';    ')

            INSERT INTO #beakeys
            SELECT          DISTINCT
                            isnull(Proj.tracking_key_set_id, Cl.tracking_key_set_id) AS Tracking_key_set_id,
                            Tch.project_employee_id,
                            Cl_emp.eor_employee_id,
                            Pb.batch_id,
                            Tch.pay_sheet_id,
                            Tch.timecard_header_id,
                            Tch.start_of_week,
                            isnull(Cpjn.client_prod_job_num_id, 0) AS Client_prod_job_num_id,
                            CASE
                              WHEN COALESCE(Ps.pay_frequency, iif(isnull(tch.pay_freq, '') = '', NULL, tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) IS NULL THEN
                                'W'
                              ELSE
                                COALESCE(Ps.pay_frequency, iif(isnull(tch.pay_freq, '') = '', NULL, tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)
                            END AS Pay_frequency,
                            CASE
                              WHEN Ig.pay_date IS NULL THEN
                                GETDATE()
                              ELSE
                                CONVERT( VARCHAR, Ig.pay_date) + ' 23:59:59'
                            END AS As_of_date,
                            CASE
                              WHEN Cl.is_force_no_fringe_calc = 1
                                    OR isnull(Tch.is_no_pension, 0) = 1 THEN
                                1
                              ELSE
                                0
                            END AS Is_suppress_pension,
                            iif(emp.employee_type_id = 2, 1, 0) AS Is_corp,
                            isnull(Ig.invoice_group_id, 0) AS Invoice_group_id,
                            CASE
                              WHEN emp.is_direct_deposit = 1 THEN
                                1
                              ELSE
                                0
                            END AS Is_dd,
                            0 AS Is_paper_less,
                            CASE
                              WHEN UPPER(RTRIM(LTRIM(Tks.set_name))) = 'FEATURES' THEN
                                1
                              ELSE
                                0
                            END AS Is_features,
                            CASE
                              WHEN @P_Aggregate_By = 'Timecard' THEN
                                CAST(Tch.timecard_header_id AS VARCHAR)
                              WHEN @P_Aggregate_By = 'Batch' THEN
                                CAST(Pb.batch_id AS VARCHAR)
                              WHEN @P_Aggregate_By = 'Invoice' THEN
                                CONVERT(VARCHAR, Inv.invoice_num)
                              WHEN @P_Aggregate_By = 'CPJN' THEN
                                CONVERT(VARCHAR, isnull(Cpjn.client_prod_job_num_id, 0))
                              WHEN @P_Aggregate_By = 'Project' THEN
                                Proj.proj_name
                              ELSE
                                CAST(Tch.timecard_header_id AS VARCHAR)
                            END AS Aggregate_by,
                            tc_type.timecard_type
            FROM            Capspay.Pa_Batch pb
            INNER JOIN      Capspay.Tc_Timecard_Header tch ON Pb.batch_id = Tch.batch_id
                                                              AND Tch.is_deleted = 0
            INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id AND proj.is_deleted = 0
            INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id AND cl.is_deleted = 0
            INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                                                                                                                     AND proj_emp.is_deleted = 0
            INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id  AND cl_emp.is_deleted = 0
            LEFT JOIN       Capspay.Ps_Pay_Sheet ps ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                       AND Ps.is_deleted = 0
            INNER JOIN      Capspay.Eo_Eor_Employee emp ON COALESCE(Ps.eor_employee_id, Cl_emp.eor_employee_id) = emp.eor_employee_id
                                                           AND emp.is_deleted = 0
            LEFT JOIN       Capspay.Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                                      AND Inv.is_deleted = 0
            LEFT JOIN       Capspay.Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
                                                           AND Ig.is_deleted = 0
            LEFT JOIN       Capspay.Cl_Client_Prod_Job_Num cpjn ON Tch.client_prod_job_num_id = Cpjn.client_prod_job_num_id
                                                                   AND Cpjn.is_deleted = 0
            LEFT JOIN       Capspay.Su_Tracking_Key_Set tks ON COALESCE(Proj.tracking_key_set_id, Cl.tracking_key_set_id) = Tks.tracking_key_set_id AND tks.Is_Deleted = 0
            LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                                AND tc_type.is_deleted = 0
            WHERE           (@P_Batch_Id_From IS NULL
                              OR (Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                            AND (@P_Invoice_Group_Id_From IS NULL
                                  OR (Ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                            AND (@P_Invoice_Num_From IS NULL
                                  OR (Inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                            AND (@P_Ssn_From IS NULL
                                  OR (Cl_emp.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                            AND (@P_Client_Id IS NULL
                                  OR (Cl.client_id IN (SELECT client_id
                                                       FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                  OR (Proj.project_id IN (SELECT project_id
                                                          FROM   #tmp_project_id)))
                            AND (@P_Client_Prod_Job_Num_Id IS NULL
                                  OR (Cpjn.prod_job_num IN (SELECT client_prod_job_num_id
                                                            FROM   #tmp_client_prod_job_num_id)))
                            AND (@P_Invoice_Date_From IS NULL
                                  OR (Ig.pay_date >= @P_Invoice_Date_From
                                      AND Ig.pay_date <= @P_Invoice_Date_To))
                            AND emp.eor_id = @P_Eor_Id
                            AND Pb.is_deleted = 0
        END

      --      update is_DD if DD payment exists
      UPDATE #beakeys
      SET    is_dd = 1,
             is_paper_less = ps.is_paper_less
      FROM   #beakeys b_key
             INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = b_key.pay_sheet_id AND ps.Is_Deleted = 0
             INNER JOIN Capspay.Ps_Payment pp ON B_key.pay_sheet_id = pp.pay_sheet_id
                                                 AND Pp.payment_type = 'D'
                                                 AND Pp.is_deleted = 0;

                              IF OBJECT_ID('tempdb..#fedemployeelist') IS NOT NULL
                              DROP TABLE #fedemployeelist;

                              SELECT DISTINCT #beakeys.eor_employee_id,#beakeys.as_of_date, fed.Eor_Employee_W4_Fed_Id,fed.Effective_Date,fed.is_latest,fed.is_current_w4_federal
                                             INTO #fedemployeelist
                              FROM #beakeys
                              INNER JOIN CapsPay.eo_eor_employee_w4_fed fed ON #beakeys.eor_employee_id = fed.eor_employee_id and fed.is_deleted=0

                              create index ix_#fedemployeelist on #fedemployeelist(eor_employee_id) include(as_of_date,Eor_Employee_W4_Fed_Id,Effective_Date,is_latest,is_current_w4_federal);
                              IF OBJECT_ID('tempdb..#emp_fed_id') IS NOT NULL
                              DROP TABLE #emp_fed_id

                              CREATE TABLE #emp_fed_id
                              (Eor_Employee_W4_Fed_Id BIGINT,
                              Eor_Employee_Id BIGINT,
                              Effective_DATE DATE);

                                             ;WITH eor_employee_w4_fed
                     AS (SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
                                                                                FROM #fedemployeelist fed
                                                                                          JOIN (
                                                                                          SELECT     
                                              iemp_w4_fed.eor_employee_id,
                                              MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM       #fedemployeelist iemp_w4_fed
                         WHERE      CAST(iemp_w4_fed.effective_date AS DATE) <= iemp_w4_fed.as_of_date
                                    AND YEAR(iemp_w4_fed.as_of_date) <= 2020
                                    AND NOT EXISTS (SELECT 1
                                                    FROM   #fedemployeelist ifed
                                                    WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                           AND ifed.is_current_w4_federal = 1)
                         GROUP BY
                           iemp_w4_fed.eor_employee_id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.Effective_Date = fed.Effective_Date
                                                                                             WHERE fed.Is_Current_W4_Federal=0
                         UNION all
                         SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
                                                                                FROM #fedemployeelist fed
                                                                                          JOIN (
                                                                                          SELECT     
                                              iemp_w4_fed.eor_employee_id,
                                              MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM       #fedemployeelist iemp_w4_fed
                         WHERE      CAST(iemp_w4_fed.effective_date AS DATE) <= iemp_w4_fed.as_of_date
                                    AND YEAR(iemp_w4_fed.as_of_date) < 2020
                                    AND iemp_w4_fed.is_current_w4_federal = 0
                                    AND iemp_w4_fed.is_latest = 1
                         GROUP BY
                           iemp_w4_fed.eor_employee_id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.Effective_Date = fed.Effective_Date
                                                                                             WHERE fed.Is_Current_W4_Federal=0
                         UNION all
                         SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
                                                                                FROM #fedemployeelist fed
                                                                                          JOIN (
                                                                                          SELECT     
                                              iemp_w4_fed.eor_employee_id,
                                              MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM       #fedemployeelist iemp_w4_fed
                         WHERE      CAST(iemp_w4_fed.effective_date AS DATE) <= iemp_w4_fed.as_of_date
                                    AND YEAR(iemp_w4_fed.as_of_date) >= 2020
                                    AND iemp_w4_fed.is_current_w4_federal = 1
                                    AND iemp_w4_fed.is_latest = 1
                         GROUP BY
                           iemp_w4_fed.eor_employee_id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.Effective_Date = fed.Effective_Date
                                                                                             WHERE fed.Is_Current_W4_Federal=1
                         UNION all
                         SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
                                                                                FROM #fedemployeelist fed
                                                                                          JOIN (
                                                                                          SELECT     
                                              iemp_w4_fed.eor_employee_id,
                                              MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM       #fedemployeelist iemp_w4_fed
                         WHERE      CAST(iemp_w4_fed.effective_date AS DATE) <= iemp_w4_fed.as_of_date
                                    AND YEAR(iemp_w4_fed.as_of_date) >= 2020
                                    AND NOT EXISTS (SELECT 1
                                                    FROM   #fedemployeelist ifed
                                                    WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                           AND ifed.is_current_w4_federal = 1)
                         GROUP BY
                           iemp_w4_fed.eor_employee_id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.Effective_Date = fed.Effective_Date
                                                                                             WHERE fed.Is_Current_W4_Federal=0
                                                                                             )
                Insert Into #emp_fed_id
                                                            SELECT distinct eor_employee_w4_fed.Eor_Employee_W4_Fed_Id,
                                eor_employee_w4_fed.eor_employee_id,
                                eor_employee_w4_fed.Effective_Date
                FROM   eor_employee_w4_fed;

      SELECT gl.*,
             dense_rank()
               OVER(
                 PARTITION BY contract_id, union_id, location_id, occupation_id, work_start_date, work_end_date, pay_type_id, pay_type, pay_type_code
                 ORDER BY grossid) AS dup_tc
      INTO   #tmp_gross_lines
      FROM   (SELECT     concat('G', tcg.timecard_gross_id) AS grossId,
                         tch.timecard_header_id,
                         tcd.timecard_day_id,
                         tcg.timecard_gross_id,
                         NULL AS Timecard_Expense_Id,
                         NULL AS Timecard_Other_Pay_Id,
                         isnull(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                         tch.eor_employee_id,
                         isnull(tcg.contract_id, tch.contract_id) AS contract_id,
                         un.union_local_id,
                         un.union_id,
                         tch.hire_location_id,
                         isnull(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                         loc.location_id,
                         proj_loc.project_location_id,
                         COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                         occ.occupation_id,
                         sched_occ.schedule_occupation_id,
                         --tcg.work_status,
                         sched_occ.occ_code,
                         sched_occ.[description] AS occ_desc,
                         COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS pay_rate,
                         COALESCE(tcg.hourly_pay_rate, tcd.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                         COALESCE(tcg.hourly_ot_rate, tcd.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                         --tcd.g_guarantee_hours,
                         isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                         isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                         --tcd.g_grid_index,
                         tch.rate_units,
                         --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                         tcg.work_state,
                         tcg.tk1_val,
                         tcg.tk2_val,
                         tcg.tk3_val,
                         tcg.tk4_val,
                         tcg.tk5_val,
                         tcg.tk6_val,
                         tcg.tk7_val,
                         tcg.tk8_val,
                         tcg.tk9_val,
                         tcg.tk10_val,
                         tcg.pay_type_code AS Pay_Type_Code,
                         tcg.pay_type,
                         tcg.g_calc_pay_rate AS calc_rate,
                         tcg.g_mult AS multiplier,
                         tcg.g_hours AS pay_units,
                         tcg.g_gross AS pay_amount,
                         tcg.actual_work_hours,
                         tcg.g_pension_hours AS pension_hours,
                         tcg.hourly_scale_rate,
                         tcg.benefit_hourly_scale_rate,
                         tcg.sort_order,
                         tcg.pay_type_id,
                         tcg.is_multiple,
                         tcg.is_usage,
                         tcg.is_other_pay,
                         tcg.scale,
                         tcg.is_vacationable AS is_vacation,
                         tcg.is_holidayable AS is_holiday,
                         tcg.is_misc,
                         tcg.is_expense,
                         tcg.is_taxable,
                         tcg.is_compable,
                         tcg.is_pensionable AS is_fringeable,
                         tcg.is_commissionable,
                         tcg.is_feesable,
                         tcg.rev_mask,
                         tcg.exp_mask,
                         --tcg.work_zone,
                         --tcg.is_on_prod,
                         tcg.job_gl,
                         tcg.proj_gl,
                         tcg.work_div,
                         tcg.work_dept,
                         tcg.rev_mask_corp,
                         tcg.exp_mask_corp,
                         tcg.is_supplemental_pay,
                         tcg.geocode,
                         tcg.is_override_pay_amount,
                         tcg.is_deleted,
                         tcg.update_count,
                         tcg.updated_on,
                         tcg.updated_by,
                         tcg.is_hide_rate,
                         tcg.is_override_sick_time_hours,
                         tcg.sick_time_hours,
                         tcg.expense_location,
                         0 AS tc_expense
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #beakeys ON #beakeys.timecard_header_id = tch.timecard_header_id
              INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.timecard_day_id = tcd.timecard_day_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id) AND occ.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id) AND proj_loc.Is_Deleted = 0
              INNER JOIN Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                    AND loc.is_deleted = 0
              INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                      AND un.is_deleted = 0
              WHERE      tch.is_deleted = 0
              --Hourcard expenses with timecard day is null
              UNION ALL
              SELECT     concat('G', tcg.timecard_gross_id) AS grossId,
                         tch.timecard_header_id,
                         NULL AS timecard_day_id,
                         tcg.timecard_gross_id,
                         NULL AS Timecard_Expense_Id,
                         NULL AS Timecard_Other_Pay_Id,
                         isnull(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                         tch.eor_employee_id,
                         isnull(tcg.contract_id, tch.contract_id) AS contract_id,
                         un.union_local_id,
                         un.union_id,
                         tch.hire_location_id,
                         isnull(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                         loc.location_id,
                         proj_loc.project_location_id,
                         COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                         occ.occupation_id,
                         sched_occ.schedule_occupation_id,
                         --tcg.work_status,
                         sched_occ.occ_code,
                         sched_occ.[description] AS occ_desc,
                         COALESCE(tcg.pay_rate, tch.pay_rate) AS pay_rate,
                         COALESCE(tcg.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                         COALESCE(tcg.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                         --tcd.g_guarantee_hours,
                         tcg.work_start_date AS Work_Start_Date,
                         tcg.work_end_date AS Work_End_Date,
                         --tcd.g_grid_index,
                         tch.rate_units,
                         --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                         tcg.work_state,
                         tcg.tk1_val,
                         tcg.tk2_val,
                         tcg.tk3_val,
                         tcg.tk4_val,
                         tcg.tk5_val,
                         tcg.tk6_val,
                         tcg.tk7_val,
                         tcg.tk8_val,
                         tcg.tk9_val,
                         tcg.tk10_val,
                         tcg.pay_type_code AS Pay_Type_Code,
                         tcg.pay_type,
                         tcg.g_calc_pay_rate AS calc_rate,
                         tcg.g_mult AS multiplier,
                         tcg.g_hours AS pay_units,
                         tcg.g_gross AS pay_amount,
                         tcg.actual_work_hours,
                         tcg.g_pension_hours AS pension_hours,
                         tcg.hourly_scale_rate,
                         tcg.benefit_hourly_scale_rate,
                         tcg.sort_order,
                         tcg.pay_type_id,
                         tcg.is_multiple,
                         tcg.is_usage,
                         tcg.is_other_pay,
                         tcg.scale,
                         tcg.is_vacationable AS is_vacation,
                         tcg.is_holidayable AS is_holiday,
                         tcg.is_misc,
                         tcg.is_expense,
                         tcg.is_taxable,
                         tcg.is_compable,
                         tcg.is_pensionable AS is_fringeable,
                         tcg.is_commissionable,
                         tcg.is_feesable,
                         tcg.rev_mask,
                         tcg.exp_mask,
                         --tcg.work_zone,
                         --tcg.is_on_prod,
                         tcg.job_gl,
                         tcg.proj_gl,
                         tcg.work_div,
                         tcg.work_dept,
                         tcg.rev_mask_corp,
                         tcg.exp_mask_corp,
                         tcg.is_supplemental_pay,
                         tcg.geocode,
                         tcg.is_override_pay_amount,
                         tcg.is_deleted,
                         tcg.update_count,
                         tcg.updated_on,
                         tcg.updated_by,
                         tcg.is_hide_rate,
                         tcg.is_override_sick_time_hours,
                         tcg.sick_time_hours,
                         tcg.expense_location,
                         0 AS tc_expense
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id) AND occ.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id AND proj_loc.Is_Deleted = 0
              INNER JOIN Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                    AND loc.is_deleted = 0
              INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                      AND un.is_deleted = 0
              INNER JOIN #beakeys ON #beakeys.timecard_header_id = tch.timecard_header_id
              WHERE      tch.is_deleted = 0
                         AND tcg.timecard_day_id IS NULL
              --Expenses
              UNION ALL
              SELECT     concat('E', tce.timecard_expense_id) AS grossId,
                         tch.timecard_header_id,
                         NULL AS timecard_day_id,
                         NULL AS timecard_gross_id,
                         tce.timecard_expense_id AS Timecard_Expense_Id,
                         NULL AS Timecard_Other_Pay_Id,
                         tch.project_employee_id AS Project_Employee_Id,
                         tch.eor_employee_id,
                         tch.contract_id AS contract_id,
                         un.union_local_id,
                         un.union_id,
                         tch.hire_location_id,
                         tch.voucher_number AS Voucher_Number,
                         loc.location_id,
                         proj_loc.project_location_id,
                         COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                         occ.occupation_id,
                         sched_occ.schedule_occupation_id,
                         --NULL AS work_status,
                         sched_occ.occ_code,
                         sched_occ.[description] AS occ_desc,
                         tce.expense_rate AS pay_rate,
                         tch.hourly_pay_rate AS Hourly_Pay_Rate,
                         tch.hourly_ot_rate AS Hourly_Ot_Rate,
                         --0 AS g_guarantee_hours,
                         tce.expense_date AS Work_Start_Date,
                         tce.expense_date AS Work_End_Date,
                         --99 AS g_grid_index,
                         tch.rate_units,
                         --99 AS Work_Day_Num,
                         loc.loc_state AS work_state,
                         tce.tk1_val,
                         tce.tk2_val,
                         tce.tk3_val,
                         tce.tk4_val,
                         tce.tk5_val,
                         tce.tk6_val,
                         tce.tk7_val,
                         tce.tk8_val,
                         tce.tk9_val,
                         tce.tk10_val,
                         exp_def.expense_code AS Pay_Type_Code,
                         exp_def.am_pay_code AS Pay_type,
                         tce.expense_rate AS calc_rate,
                         100 AS multiplier,
                         tce.expense_quantity AS pay_units,
                         tce.expense_amount AS pay_amount,
                         0 AS actual_work_hours,
                         iif(tce.is_fringeable = 1, iif(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                         0 AS hourly_scale_rate,
                         0 AS benefit_hourly_scale_rate,
                         tce.sort_order AS sort_order,
                         tce.pay_type_id,
                         tce.is_multiple AS is_multiple,
                         tce.is_usage AS is_usage,
                         0 AS is_other_pay,
                         scale AS scale,
                         tce.is_vacation AS is_vacation,
                         tce.is_holiday AS is_holiday,
                         tce.is_misc AS is_misc,
                         tce.is_expense AS is_expense,
                         tce.is_taxable,
                         tce.is_compable AS is_compable,
                         tce.is_fringeable AS is_fringeable,
                         tce.is_commissionable AS is_commissionable,
                         tce.is_feesable AS is_feesable,
                         tce.rev_mask AS rev_mask,
                         tce.exp_mask AS exp_mask,
                         --NULL AS work_zone,
                         --0 AS is_on_prod,
                         NULL AS job_gl,
                         NULL AS proj_gl,
                         NULL AS work_div,
                         NULL AS work_dept,
                         rev_mask_corp AS rev_mask_corp,
                         exp_mask_corp AS exp_mask_corp,
                         is_supplemental_pay AS is_supplemental_pay,
                         loc.geocode,
                         0 AS is_override_pay_amount,
                         tce.is_deleted,
                         tce.update_count,
                         tce.updated_on,
                         tce.updated_by,
                         0 AS is_hide_rate,
                         0 AS is_override_sick_time_hours,
                         0 AS sick_time_hours,
                         tce.expense_location,
                         1 AS tc_expense
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                   AND tce.is_deleted = 0
              INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id AND occ.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id) AND proj_loc.Is_Deleted = 0
              INNER JOIN Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                    AND loc.is_deleted = 0
              INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                      AND un.is_deleted = 0
              INNER JOIN Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                  AND exp_def.is_deleted = 0
              INNER JOIN #beakeys ON #beakeys.timecard_header_id = tch.timecard_header_id
              WHERE      tch.is_deleted = 0
                         AND isnull(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT     concat('O', tco.timecard_other_pay_id) AS grossId,
                         tch.timecard_header_id,
                         NULL AS timecard_day_id,
                         NULL AS timecard_gross_id,
                         NULL AS Timecard_Expense_Id,
                         tco.timecard_other_pay_id AS Timecard_Other_Pay_Id,
                         tch.project_employee_id AS Project_Employee_Id,
                         tch.eor_employee_id,
                         tch.contract_id,
                         un.union_local_id,
                         un.union_id,
                         tch.hire_location_id,
                         tch.voucher_number AS Voucher_Number,
                         loc.location_id,
                         proj_loc.project_location_id,
                         tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                         occ.occupation_id,
                         sched_occ.schedule_occupation_id,
                         --NULL AS work_status,
                         sched_occ.occ_code,
                         sched_occ.[description] AS occ_desc,
                         tco.other_pay_rate AS pay_rate,
                         tch.hourly_pay_rate AS Hourly_Pay_Rate,
                         tch.hourly_ot_rate AS Hourly_Ot_Rate,
                         --0 AS g_guarantee_hours,
                         tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_date AS Work_End_Date,
                         --NULL AS g_grid_index,
                         tch.rate_units,
                         --NULL AS Work_Day_Num,
                         loc.loc_state AS work_state,
                         tco.tk1_val,
                         tco.tk2_val,
                         tco.tk3_val,
                         tco.tk4_val,
                         tco.tk5_val,
                         tco.tk6_val,
                         tco.tk7_val,
                         tco.tk8_val,
                         tco.tk9_val,
                         tco.tk10_val,
                         other_pay_def.other_pay_code AS Pay_Type_Code,
                         other_pay_def.am_pay_code AS Pay_type,
                         tco.other_pay_rate AS calc_rate,
                         100 AS multiplier,
                         tco.other_pay_quantity AS pay_units,
                         tco.other_pay_total_gross AS pay_amount,
                         0 AS actual_work_hours,
                         iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                         0 AS hourly_scale_rate,
                         0 AS benefit_hourly_scale_rate,
                         sort_order AS sort_order,
                         tco.pay_type_id,
                         is_multiple AS is_multiple,
                         is_usage AS is_usage,
                         1 AS is_other_pay,
                         scale AS scale,
                         is_vacation is_vacation,
                         is_holiday is_holiday,
                         is_misc AS is_misc,
                         is_expense AS is_expense,
                         is_taxable AS is_taxable,
                         is_compable AS is_compable,
                         is_fringeable is_fringeable,
                         is_commissionable AS is_commissionable,
                         is_feesable AS is_feesable,
                         rev_mask AS rev_mask,
                         exp_mask AS exp_mask,
                         --NULL AS work_zone,
                         --1 AS is_on_prod,
                         NULL AS job_gl,
                         NULL AS proj_gl,
                         NULL AS work_div,
                         NULL AS work_dept,
                         rev_mask_corp AS rev_mask_corp,
                         exp_mask_corp AS exp_mask_corp,
                         tco.is_supplemental_pay AS is_supplemental_pay,
                         loc.geocode,
                         0 AS is_override_pay_amount,
                         tco.is_deleted,
                         tco.update_count,
                         tco.updated_on,
                         tco.updated_by,
                         0 AS is_hide_rate,
                         0 AS is_override_sick_time_hours,
                         0 AS sick_time_hours,
                         NULL AS expense_location,
                         0 AS tc_expense
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                     AND tco.is_deleted = 0
              INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id AND occ.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id AND proj_loc.Is_Deleted = 0
              INNER JOIN Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                    AND loc.is_deleted = 0
              INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                      AND un.is_deleted = 0
              INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                          AND other_pay_def.is_deleted = 0
              INNER JOIN #beakeys ON #beakeys.timecard_header_id = tch.timecard_header_id
              WHERE      tch.is_deleted = 0
                         AND isnull(tch.timecard_type_id, 0) != 5) gl

      CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines(timecard_header_id)

      /* as 1278 update Job title with expense job title */
      SELECT a.Timecard_Header_Id,
             a.Schedule_Occupation_Id,
             a.Occ_Code,
             a.occ_desc,
             a.Work_Start_Date
      INTO   #tmp_gross_occ
      FROM   (SELECT     tch.timecard_header_id,
                         sched_occ.schedule_occupation_id,
                         sched_occ.occ_code,
                         sched_occ.[description] AS occ_desc,
                         isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #beakeys ON #beakeys.timecard_header_id = tch.timecard_header_id
              INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.timecard_day_id = tcd.timecard_day_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id) AND occ.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              WHERE      tch.is_deleted = 0
              --Hourcard expenses with timecard day is null
              UNION ALL
              SELECT     tch.timecard_header_id,
                         sched_occ.schedule_occupation_id,
                         sched_occ.occ_code,
                         sched_occ.[description] AS occ_desc,
                         tcg.work_start_date AS Work_Start_Date
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id) AND occ.Is_Deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN #beakeys ON #beakeys.timecard_header_id = tch.timecard_header_id
              WHERE      tch.is_deleted = 0
                         AND tcg.timecard_day_id IS NULL) a

      UPDATE #tmp_gross_lines
      SET    schedule_occupation_id = g_exp.schedule_occupation_id,
             occ_code = g_exp.occ_code,
             occ_desc = g_exp.occ_desc
      FROM   #tmp_gross_lines g_lines
             INNER JOIN #tmp_gross_occ g_exp ON g_exp.timecard_header_id = g_lines.timecard_header_id
                                                AND g_exp.work_start_date = g_lines.work_start_date
      WHERE  g_lines.tc_expense = 1

      --Holiday Amount
      SELECT     #beakeys.timecard_header_id,
                 SUM(isnull(Tcf.fringe_amount, 0)) AS Holiday_accrued
      INTO       #beahol
      FROM       #beakeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #beakeys.timecard_header_id = Tch.timecard_header_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcf ON Tch.timecard_header_id = Tcf.timecard_header_id
                                          AND 0 = Tcf.is_deleted
      INNER JOIN Capspay.Fr_Fringe_Line fl ON Tcf.fr_fringe_line_id = Fl.fr_fringe_line_id
      INNER JOIN Capspay.Fr_Fringe_Type ft ON Fl.fr_fringe_type_id = Ft.fr_fringe_type_id
      WHERE      Ft.is_holiday = 1
                 AND Fl.is_pay_to_employee = 0
      GROUP      BY
        #beakeys.timecard_header_id

      --Vacation Amount
      SELECT tcg.timecard_header_id,
             SUM(iif(tcg.is_vacation = 1, isnull(Tcg.pay_amount, 0), 0)) AS Vac_hol_paid
      INTO   #beavac
      FROM   #tmp_gross_lines tcg
      WHERE  tcg.is_deleted = 0
      GROUP  BY
        tcg.timecard_header_id

                              DROP TABLE IF EXISTS #beaermamt
                              -------401k_amount---------
                              SELECT     #beakeys.timecard_header_id,
                                                            fl.Is_Info_Only,
                                                            CONCAT(fl.Pay_Type_Code,' : ' ,SUM(tcf.Fringe_Amount))AS Pay_Type_Code
      INTO       #beaermamt
   FROM       #beakeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #beakeys.timecard_header_id = Tch.timecard_header_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcf ON Tch.timecard_header_id = Tcf.timecard_header_id
                                          AND 0 = Tcf.is_deleted
      INNER JOIN Capspay.Fr_Fringe_Line fl ON Tcf.fr_fringe_line_id = Fl.fr_fringe_line_id
      INNER JOIN Capspay.Fr_Fringe_Type ft ON Fl.fr_fringe_type_id = Ft.fr_fringe_type_id
                 LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tchadj ON tchadj.Timecard_Header_Id = #beakeys.Timecard_Header_Id
      WHERE     tcf.Er_Match_Max_Percent>0.00  AND fl.Is_Info_Only=1
      GROUP      BY
        #beakeys.timecard_header_id, fl.Is_Info_Only,
                                                            fl.Pay_Type_Code
                                                            DROP TABLE IF EXISTS #tmp_er
                              SELECT timecard_header_id,
                        Is_Info_Only,
                        STRING_AGG(Pay_Type_Code,' , ') AS Pay_Type_Code
                                                            INTO #tmp_er
                                                            FROM #beaermamt
                                                            GROUP BY timecard_header_id,Is_Info_Only
     --  ---------------------------------
      --  transactions: earnings
      --  ---------------------------------
      INSERT INTO #beatx
      SELECT     #beakeys.project_employee_id,
                 #beakeys.timecard_header_id,
                 1 AS Tx_type,
                 Un.union_id,
                 Tcg.work_state,
                 iif(@P_Report_Id IN (2, 3)
                     AND pt.is_show_hours = 1, iif((tcg.expense_location IS NULL
                                                     OR tcg.expense_location = ''), loc.loc_code, tcg.expense_location), iif((@Report_name = 'cba'
                                                                                                                               OR ISNULL(@P_Report_Id,0) != 1), loc.loc_code, loc.loc_code + ' ' + proj_loc.zip))
                 AS
                 loc_code,
                 iif(@P_Report_Id IN (2, 3)
                     AND pt.is_show_hours = 1, '', loc.loc_name) AS loc_name,
                 iif(@P_Report_Id IN (2, 3)
                     AND pt.is_show_hours = 1, '', loc.loc_state) AS loc_state,
                 Cont_Type.contract_type,
                 Cont.[contract_name],
                 Sched_occ.wcomp_type_code,
                 COALESCE(Pt.sort_order, Tcg.pay_type) AS Sort_order,
                 COALESCE(Sched_occ.occ_code, '') AS Occ_code,
                 COALESCE(Sched_occ.[description], '') AS Occ_description,
                 cpjn.client_prod_job_num_id,
                 isnull(Cpjn.prod_job_num, '') AS Prod_job_num,
                 isnull(Cpjn.[description], '') AS Prod_job_desc,
                 Tcg.work_start_date AS Work_start_date,
                 Tcg.work_end_date AS Work_end_date,
                 iif(@P_Report_Id IN (1, 2), REPLACE((concat('<SPAN STYLE="white-space: pre">', CASE
                                                                                                  WHEN isnull(Tks.tk1_name, '') = '' THEN
                                                                                                    ''
                                                                                                  ELSE
                                                                                                    CONCAT(Tks.tk1_name, ' : <b>', iif(isnull(tcga.tk1_val, '')='', tcg.tk1_val, tcga.tk1_val)
                                                                                                                                         , '</b>','&nbsp;','&nbsp;')
                                                                                                END, CASE
                                                                                                       WHEN isnull(Tks.tk2_name, '') = '' THEN
                                                                                                         ''
                                                                                                       ELSE
                                                                                                         CONCAT(Tks.tk2_name, ' : <b>', iif(isnull(tcga.tk2_val, '')='', tcg.tk2_val, tcga.tk2_val)
                                                                                                                                             , '</b>','&nbsp;','&nbsp;')
                                                                                                     END, CASE
                                                                                                            WHEN isnull(Tks.tk3_name, '') = '' THEN
                                                                                                              ''
                                                                                                            ELSE
                                                                                                              CONCAT(Tks.tk3_name, ' : <b>', iif(isnull(tcga.tk3_val, '')='', tcg.tk3_val,
                                                                                                                                                  tcga.tk3_val)
                                                                                                                                                  , '</b>','&nbsp;','&nbsp;')
                                                                                                          END, CASE
                                                                                                                 WHEN isnull(Tks.tk4_name, '') = '' THEN
                                                                                                                   ''
                                                                                                                 ELSE
                                                                                                                   CONCAT(Tks.tk4_name, ' : <b>', iif(isnull(tcga.tk4_val, '')='', tcg.tk4_val,
                                                                                                                                                       tcga.tk4_val)
                                                                                                                                                       , '</b>','&nbsp;','&nbsp;')
                                                                                                               END, CASE
                                                                                                                      WHEN isnull(Tks.tk5_name, '') = '' THEN
                                                                                                                        ''
                                                                                                                      ELSE
                                                                                                                        CONCAT(Tks.tk5_name, ' : <b>', 
                                                                                                                        iif(isnull(tcga.tk5_val, '')='', tcg.tk5_val,
                                                                                                                        tcga.tk5_val)
                                                                                                                        , '</b>','&nbsp;','&nbsp;')
                                                                                                                    END, '</SPAN>')), '^', '&nbsp;'), REPLACE((
                 concat('<SPAN STYLE="white-space: pre">', CASE
                 WHEN isnull(Tks.tk3_name, '') = '' THEN
                   ''
                 ELSE
                   CONCAT(Tks.tk3_name, ' : <b>', 
                   iif(isnull(tcga.tk3_val, '')='', tcg.tk3_val,
                   tcga.tk3_val)
                   , '</b>','&nbsp;','&nbsp;')
                       END, CASE
                              WHEN isnull(Tks.tk2_name, '') = ''
                            THEN
                                ''
                              ELSE
                                CONCAT(Tks.tk2_name, ' : <b>',
                                iif( isnull(tcga.tk2_val,
                                     '')='',
                                     tcg.tk2_val, tcga.tk2_val)
                                     ,
                                '</b>','&nbsp;','&nbsp;')
                            END, CASE
                                   WHEN isnull(Tks.tk1_name, '')
                                        = '' THEN
                                     ''
                                   ELSE
                                    concat(Tks.tk1_name,
                                     ' : <b>', 
                                     iif(isnull(tcga.tk1_val, ''
                                     )='',
                                     tcg.tk1_val, tcga.tk1_val)
                                     ,
                                     '</b>','&nbsp;','&nbsp;')
                                 END, CASE
                                        WHEN
                 isnull(Tks.tk4_name, '') = ''
                                      THEN
                                          ''
                                        ELSE
                 CONCAT(Tks.tk4_name, ' : <b>',
                
                 iif(isnull(tcga.tk4_val, '')='', tcg.tk4_val, tcga.tk4_val)
                 , '</b>','&nbsp;','&nbsp;')
                                      END, CASE
                                             WHEN isnull(Tks.tk5_name, '') = '' THEN
                                               ''
                                             ELSE
                                              concat(Tks.tk5_name, ' : <b>', iif(isnull(tcga.tk5_val, '')='', tcg.tk5_val, tcga.tk5_val)
                                                                                   , '</b>','&nbsp;','&nbsp;')
                                           END, '</SPAN>')), '^', '&nbsp;'))AS Ac_ln1,
                 REPLACE((concat('<SPAN STYLE="white-space: pre">', CASE
                                                                      WHEN isnull(Tks.tk6_name, '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        concat(Tks.tk6_name, ' : <b>', iif(isnull(tcga.tk6_val, '')='', tcg.tk6_val, tcga.tk6_val)
                                                                                                            , '</b>','&nbsp;','&nbsp;')
                                                                    END, CASE
                                                                           WHEN isnull(Tks.tk7_name, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat(Tks.tk7_name, ' : <b>', iif(isnull(tcga.tk7_val, '')='', tcg.tk7_val, tcga.tk7_val)
                                                                                                                 , '</b>','&nbsp;','&nbsp;')
                                                                         END, CASE
                                                                                WHEN isnull(Tks.tk8_name, '') = '' THEN
                                                                                  ''
                                                                                ELSE
                                                                                  concat(Tks.tk8_name, ' : <b>', iif(isnull(tcga.tk8_val, '')='', tcg.tk8_val, tcga.tk8_val)
                                                                                                                      , '</b>','&nbsp;','&nbsp;')
                                                                              END, CASE
                                                                                     WHEN isnull(Tks.tk9_name, '') = '' THEN
                                                                                       ''
                                                                                     ELSE
                                                                                       concat(Tks.tk9_name, ' : <b>',iif(isnull(tcga.tk9_val, '')='', tcg.tk9_val, tcga.tk9_val)
                                                                                                                           , '</b>','&nbsp;','&nbsp;')
                                                                                   END, CASE
                                                                                          WHEN isnull(Tks.tk10_name, '') = '' THEN
                                                                                            ''
                                                                                          ELSE
                                                                                            concat(Tks.tk10_name, ' : <b>', iif(isnull(tcga.tk10_val, '')='', tcg.tk10_val, tcga.tk10_val)
                                                                                                                                 , '</b>','&nbsp;','&nbsp;')
                                                                                        END, '</SPAN>')), '^', '&nbsp;') AS Ac_ln2,
                 COALESCE(tcga.tk1_val, Tcg.tk1_val, '') AS tk1_val,
                 isnull(tcga.tk2_val, Tcg.tk2_val) AS tk2_val,
                 isnull(tcga.tk3_val, Tcg.tk3_val) AS tk3_val,
                 isnull(tcga.tk4_val, Tcg.tk4_val) AS tk4_val,
                 isnull(tcga.tk5_val, Tcg.tk5_val) AS tk5_val,
                 isnull(tcga.tk6_val, Tcg.tk6_val) AS tk6_val,
                 isnull(tcga.tk7_val, Tcg.tk7_val) AS tk7_val,
                 isnull(tcga.tk8_val, Tcg.tk8_val) AS tk8_val,
                 isnull(tcga.tk9_val, Tcg.tk9_val) AS tk9_val,
                 isnull(tcga.tk10_val, Tcg.tk10_val) AS tk10_val,
                 isnull(Tks.tk1_name, '') AS Cost_code_hdr,
                 COALESCE(tcga.tk1_val, Tcg.tk1_val, '') AS Cost_code,
                 iif(@P_Report_Id IN (2, 3)
                     AND #beakeys.timecard_type = 'HRC', concat(pt.pay_type, ' - ', pt.[description]), concat(COALESCE(tcg.pay_type_code, pt.pay_type), ' - ', pt.[description])) AS payment_type,
                 SUM(iif(@P_Report_Id IN (2, 3)
                         AND pt.is_show_hours = 1, 0, COALESCE(tcga.split_hours, Tcg.pay_units, 0))) AS pay_units,
                 Tcg.calc_rate,
                 SUM(COALESCE(tcga.split_gross, Tcg.pay_amount, 0)) AS Pay_amount,
                 -SUM(iif(Tcg.is_taxable = 1, COALESCE(tcga.split_gross, Tcg.pay_amount, 0), 0)) AS Taxable_Pay_amount,
                 -SUM(iif(Tcg.is_taxable = 0, COALESCE(tcga.split_gross, Tcg.pay_amount, 0), 0)) AS Non_Taxable_Pay_amount,
                 SUM(CASE
                       WHEN is_suppress_pension = 1 THEN
                         NULL
                       ELSE
                         isnull(Tcg.pension_hours, 0)
                     END) AS Pension_hours,
                 iif(@P_Report_Id IN (2, 3)
                     AND #beakeys.timecard_type = 'HRC', 'H', Tcg.rate_units) AS rate_units,
                 tcg.is_hide_rate,
                 isnull(vac.vac_hol_paid, 0) AS Vac_hol_paid,
                 isnull(Hol.holiday_accrued, 0) AS Holiday_accrued,
                                                            er.Is_Info_Only,
                                                            er.Pay_Type_Code,
                 0 AS Is_billable_deduction,
                 SUM(iif(@P_Report_Id IN (2, 3)
                         AND pt.is_show_hours = 1, COALESCE(tcga.split_hours, tcg.pay_units, 0), 0)) AS hour_units,
                 #beakeys.timecard_type,
                 iif(@P_Report_Id NOT IN (2, 3), tcg.dup_tc, 2) AS dup_tc
      FROM       #beakeys
      INNER JOIN #tmp_gross_lines Tcg ON #beakeys.timecard_header_id = Tcg.timecard_header_id
                                         AND Tcg.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type Pt ON Tcg.pay_type_id = Pt.pay_type_id
                                           AND Pt.is_deleted = 0
      LEFT JOIN  Capspay.Su_Location Loc ON tcg.location_id = Loc.location_id AND loc.Is_Deleted = 0
      LEFT JOIN  CapsPay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                                                         AND proj_loc.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Union_Local Un ON tcg.union_local_id = Un.union_local_id AND un.Is_Deleted = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation Sched_occ ON Tcg.schedule_occupation_id = Sched_occ.schedule_occupation_id AND Sched_occ.Is_Deleted = 0
      LEFT JOIN  Capspay.Hg_Contract Cont ON tcg.contract_id = Cont.contract_id AND cont.Is_Deleted = 0
      LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id AND cont_type.Is_Deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set Tks ON #beakeys.tracking_key_set_id = Tks.tracking_key_set_id AND tks.Is_Deleted = 0
      LEFT JOIN  #beahol Hol ON #beakeys.timecard_header_id = Hol.timecard_header_id
      LEFT JOIN  #beavac vac ON vac.timecard_header_id = #beakeys.timecard_header_id
                 LEFT JOIN  #tmp_er er ON er.timecard_header_id = #beakeys.timecard_header_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num Cpjn ON Tcg.client_prod_job_num_id = Cpjn.client_prod_job_num_id
                                                        AND Cpjn.is_deleted = 0
      LEFT JOIN  CapsPay.tc_timecard_gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                         AND tcga.is_deleted = 0
      WHERE      (@P_Client_Prod_Job_Num_Id IS NULL
                   OR Cpjn.prod_job_num IN (SELECT client_prod_job_num_id
                                            FROM   #tmp_client_prod_job_num_id))
      GROUP      BY
        #beakeys.project_employee_id,
        #beakeys.timecard_header_id,
        #beakeys.timecard_type,
        Un.union_id,
        Tcg.work_state,
        iif(@P_Report_Id IN (2, 3)
            AND pt.is_show_hours = 1, iif((tcg.expense_location IS NULL
                                            OR tcg.expense_location = ''), loc.loc_code, tcg.expense_location), iif((@Report_name = 'cba'
                                                                                                                      OR ISNULL(@P_Report_Id,0) != 1), loc.loc_code, loc.loc_code + ' ' + proj_loc.zip)),
        iif(@P_Report_Id IN (2, 3)
            AND pt.is_show_hours = 1, '', loc.loc_name),
        iif(@P_Report_Id IN (2, 3)
            AND pt.is_show_hours = 1, '', loc.loc_state),
        Cont_Type.contract_type,
        Cont.[contract_name],
        Sched_occ.wcomp_type_code,
        COALESCE(Pt.sort_order, Tcg.pay_type),
        COALESCE(Sched_occ.occ_code, ''),
        COALESCE(Sched_occ.[description], ''),
        cpjn.client_prod_job_num_id,
        isnull(Cpjn.prod_job_num, ''),
        isnull(Cpjn.[description], ''),
        Tcg.work_start_date,
        er.Is_Info_Only,
        er.Pay_Type_Code,
        Tcg.work_end_date,
        iif(@P_Report_Id IN (1, 2), REPLACE((concat('<SPAN STYLE="white-space: pre">', CASE
                                                                                         WHEN isnull(Tks.tk1_name, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           CONCAT(Tks.tk1_name, ' : <b>', iif(isnull(tcga.tk1_val, '')='', tcg.tk1_val, tcga.tk1_val)
                                                                                                                               , '</b>','&nbsp;','&nbsp;')
                                                                                       END, CASE
                                                                                              WHEN isnull(Tks.tk2_name, '') = '' THEN
                                                                                                ''
                                                                                              ELSE
                                                                                               concat(Tks.tk2_name, ' : <b>', iif(isnull(tcga.tk2_val, '')='', tcg.tk2_val, tcga.tk2_val)
                                                                                                                                    , '</b>','&nbsp;','&nbsp;')
                                                                                            END, CASE
                                                                                                   WHEN isnull(Tks.tk3_name, '') = '' THEN
                                                                                                     ''
                                                                                                   ELSE
                                                                                                    CONCAT(Tks.tk3_name, ' : <b>', iif(isnull(tcga.tk3_val, '')='', tcg.tk3_val, tcga.tk3_val)
                                                                                                                                         , '</b>','&nbsp;','&nbsp;')
                                                                                                 END, CASE
                                                                                                        WHEN isnull(Tks.tk4_name, '') = '' THEN
                                                                                                          ''
                                                                                                        ELSE
                                                                                                          CONCAT(Tks.tk4_name, ' : <b>', iif(isnull(tcga.tk4_val, '')='', tcg.tk4_val,
                                                                                                                                              tcga.tk4_val)
                                                                                                                                              , '</b>','&nbsp;','&nbsp;')
                                                                                                      END, CASE
                                                                                                             WHEN isnull(Tks.tk5_name, '') = '' THEN
                                                                                                               ''
                                                                                                             ELSE
                                                                                                               concat(Tks.tk5_name, ' : <b>', iif(isnull(tcga.tk5_val, '')='', tcg.tk5_val,
                                                                                                                                                   tcga.tk5_val)
                                                                                                                                                   , '</b>','&nbsp;','&nbsp;')
                                                                                                           END, '</SPAN>')), '^', '&nbsp;'), REPLACE((concat('<SPAN STYLE="white-space: pre">', CASE
                                                                                                                                                      WHEN isnull(Tks.tk3_name, '') = '' THEN
                                                                                                                                                        ''
                                                                                                                                                      ELSE
                                                                                                                                                        concat(Tks.tk3_name, ' : <b>', 
                                                                                                                                                        iif(isnull(tcga.tk3_val, '')='', tcg.tk3_val,
                                                                                                                                                        tcga.tk3_val)
                                                                                                                                                       , '</b>','&nbsp;','&nbsp;')
                                                                                                                                                            END, CASE
                                                                                                                                                                   WHEN isnull(Tks.tk2_name, '') = ''
                                                                                                                                                                 THEN
                                                                                                                                                                     ''
                                                                                                                                                                   ELSE
                                                                                                                                                                     concat(Tks.tk2_name, ' : <b>',
                                                                                                                                                                     iif( isnull(tcga.tk2_val, '')=
                                                                                                                                                                          '',
                                                                                                                                                                          tcg.tk2_val, tcga.tk2_val)
                                                                                                                                                                          ,
                                                                                                                                                                     '</b>','&nbsp;','&nbsp;')
                                                                                                                                                                 END, CASE
                                                                                                                                                                        WHEN isnull(Tks.tk1_name, '') =
                                                                                                                                                                             ''
                                                                                                                                                                      THEN
                                                                                                                                                                          ''
                                                                                                                                                                        ELSE
                                                                                                                                                                          concat(Tks.tk1_name, ' : <b>',
                                                                                                                                                                          
                                                                                                                                                                          iif(isnull(tcga.tk1_val, '')=
                                                                                                                                                                          ''
                                                                                                                                                                          ,
                                                                                                                                                                          tcg.tk1_val, tcga.tk1_val)
                                                                                                                                                                         ,
                                                                                                                                                                          '</b>','&nbsp;','&nbsp;')
                                                                                                                                                                      END, CASE
                                                                                                                                                                             WHEN
                                                                                                                                                      isnull(Tks.tk4_name, '') = ''
                                                                                                                                                                           THEN
                                                                                                                                                                               ''
                                                                                                                                                                             ELSE
                                                                                                                                                      concat(Tks.tk4_name, ' : <b>',
                                                                                                                                                      
        iif(isnull(tcga.tk4_val, '')='', tcg.tk4_val, tcga.tk4_val)
        , '</b>','&nbsp;','&nbsp;')
                             END, CASE
                                    WHEN isnull(Tks.tk5_name, '') = '' THEN
                                      ''
                                    ELSE
                                      concat(Tks.tk5_name, ' : <b>', iif(isnull(tcga.tk5_val, '')='', tcg.tk5_val, tcga.tk5_val)
                                                                          , '</b>','&nbsp;','&nbsp;')
                                  END, '</SPAN>')), '^', '&nbsp;')),
        REPLACE((concat('<SPAN STYLE="white-space: pre">', CASE
                                                             WHEN isnull(Tks.tk6_name, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat(Tks.tk6_name, ' : <b>', iif(isnull(tcga.tk6_val, '')='', tcg.tk6_val, tcga.tk6_val)
                                                                                                   , '</b>','&nbsp;','&nbsp;')
                                                           END, CASE
                                                                  WHEN isnull(Tks.tk7_name, '') = '' THEN
                                                                    ''
                                                                  ELSE
                                                                    concat(Tks.tk7_name, ' : <b>', iif(isnull(tcga.tk7_val, '')='', tcg.tk7_val, tcga.tk7_val)
                                                                                                        , '</b>','&nbsp;','&nbsp;')
                                                                END, CASE
                                                                       WHEN isnull(Tks.tk8_name, '') = '' THEN
                                                                         ''
                                                                       ELSE
                                                                         concat(Tks.tk8_name, ' : <b>', iif(isnull(tcga.tk8_val, '')='', tcg.tk8_val, tcga.tk8_val)
                                                                                                             , '</b>','&nbsp;','&nbsp;')
                                                                     END, CASE
                                                                            WHEN isnull(Tks.tk9_name, '') = '' THEN
                                                                              ''
                                                                            ELSE
                                                                              concat(Tks.tk9_name, ' : <b>', iif(isnull(tcga.tk9_val, '')='', tcg.tk9_val, tcga.tk9_val)
                                                                                                                  , '</b>','&nbsp;','&nbsp;')
                                                                          END, CASE
                                                                                 WHEN isnull(Tks.tk10_name, '') = '' THEN
                                                                                   ''
                                                                                 ELSE
                                                                                   concat(Tks.tk10_name, ' : <b>', iif(isnull(tcga.tk10_val, '')='', tcg.tk10_val, tcga.tk10_val)
                                                                                                                        , '</b>','&nbsp;','&nbsp;')
                                                                               END, '</SPAN>')), '^', '&nbsp;'),
        COALESCE(tcga.tk1_val, Tcg.tk1_val, ''),
        isnull(tcga.tk2_val, Tcg.tk2_val),
        isnull(tcga.tk3_val, Tcg.tk3_val),
        isnull(tcga.tk4_val, Tcg.tk4_val),
        isnull(tcga.tk5_val, Tcg.tk5_val),
        isnull(tcga.tk6_val, Tcg.tk6_val),
        isnull(tcga.tk7_val, Tcg.tk7_val),
        isnull(tcga.tk8_val, Tcg.tk8_val),
        isnull(tcga.tk9_val, Tcg.tk9_val),
        isnull(tcga.tk10_val, Tcg.tk10_val),
        isnull(Tks.tk1_name, ''),
        isnull(Tcg.tk1_val, ''),
        iif(@P_Report_Id IN (2, 3)
            AND #beakeys.timecard_type = 'HRC', concat(pt.pay_type, ' - ', pt.[description]), concat(COALESCE(tcg.pay_type_code, pt.pay_type), ' - ', pt.[description])),
        Tcg.calc_rate,
        iif(@P_Report_Id IN (2, 3)
            AND #beakeys.timecard_type = 'HRC', 'H', Tcg.rate_units),
        tcg.is_hide_rate,
        isnull(Hol.holiday_accrued, 0),
        isnull(vac.vac_hol_paid, 0),
        iif(@P_Report_Id NOT IN (2, 3), tcg.dup_tc, 2),
                                                            er.Is_Info_Only,
                                                            er.Pay_Type_Code

      IF @P_Report_Id IN (2, 3)
        BEGIN
            INSERT INTO #beatxtemp
            SELECT NULL,
                   NULL,
                   *
            FROM   #beatx

            INSERT INTO #working_table
            SELECT table_id,
                   consecutive_group_id,
                   row_number()
                     OVER(
                       PARTITION BY consecutive_group_id
                       ORDER BY work_start_date),
                   consecutive_group_id,
                   prev_work_end_date,
                   work_start_date,
                   iif(@P_Report_Id = 3
                       AND occ_description LIKE '%exempt%', 1, iif(@P_Report_Id = 2, 1, 0)) AS is_Exempt
            FROM   (SELECT table_id,
                           dense_rank()
                             OVER(
                               ORDER BY project_employee_id, a.timecard_header_id, tx_type, union_id, work_state, loc_code, loc_name, loc_state, contract_type, [contract_name], wcomp_type_code,
                             sort_order,
                             occ_code,
                             occ_description, client_prod_job_num_id, prod_job_num, prod_job_desc, ac_ln1, ac_ln2, tk1_val, tk2_val, tk3_val, tk4_val, tk5_val, tk6_val, tk7_val, tk8_val, tk9_val,
                             tk10_val,
                             cost_code_hdr
                             ,
                             cost_code, payment_type, calc_rate, rate_units, is_hide_rate, is_billable_deduction, timecard_type) AS Consecutive_group_id,
                           a.prev_work_end_date,
                           a.work_start_date,
                           a.occ_description
                    FROM   (SELECT lag(work_end_date)
                                     OVER(
                                       PARTITION BY project_employee_id, timecard_header_id, tx_type, union_id, work_state, loc_code, loc_name, loc_state, contract_type, [contract_name],
                                     wcomp_type_code
                                     ,
                                     sort_order,
                                     occ_code,
                                     occ_description, client_prod_job_num_id, prod_job_num, prod_job_desc, ac_ln1, ac_ln2, tk1_val, tk2_val, tk3_val, tk4_val, tk5_val, tk6_val, tk7_val, tk8_val,
                                     tk9_val
                                     ,
                                     tk10_val
                                     ,
                                     cost_code_hdr
                                     ,
                                     cost_code, payment_type, calc_rate, rate_units, is_hide_rate, is_billable_deduction, timecard_type
                                       ORDER BY work_start_date, work_end_date, table_id) AS prev_work_end_date,
                                   *
                            FROM   #beatx) AS a) AS temp1;

            EXEC Capspay.rp_consecutive_day_grouping

            UPDATE #beatxtemp
            SET    consecutive_group_id = #working_Table.consecutive_group_calc_id
            FROM   #beatxtemp
                   JOIN #working_table ON #beatxtemp.table_id = #working_Table.table_id

            ----------------------------------------------------------
            TRUNCATE TABLE #beatx;

            INSERT INTO #beatx
            SELECT project_employee_id,
                   timecard_header_id,
                   tx_type,
                   union_id,
                   work_state,
                   loc_code,
                   loc_name,
                   loc_state,
                   contract_type,
                   [contract_name],
                   wcomp_type_code,
                   sort_order,
                   occ_code,
                   occ_description,
                   client_prod_job_num_id,
                   prod_job_num,
                   prod_job_desc,
                   MIN(work_start_date) work_start_date,
                   MAX(work_end_date) work_end_date,
                   ac_ln1,
                   ac_ln2,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   cost_code_hdr,
                   cost_code,
                   payment_type,
                   SUM(pay_units) pay_units,
                   calc_rate,
                   SUM(pay_amount) pay_amount,
                   -SUM(taxable_pay_amount) taxable_pay_amount,
                   -SUM(non_taxable_pay_amount) non_taxable_pay_amount,
                   SUM(pension_hours) pension_hours,
                   rate_units,
                   is_hide_rate,
                   vac_hol_paid vac_hol_paid,
                   holiday_accrued holiday_accrued,
                                                               isnull(isinfoonly,0),
                                                               isnull(paytypecode,0),
                   is_billable_deduction,
                   SUM(hour_units) hour_units,
                   timecard_type,
                   dup_tc
            FROM   #beatxtemp
            GROUP  BY
              project_employee_id,
              timecard_header_id,
              vac_hol_paid,
              holiday_accrued,
                                    isinfoonly,
                                    paytypecode,
              tx_type,
              union_id,
              work_state,
              loc_code,
              loc_name,
              loc_state,
              contract_type,
              [contract_name],
              wcomp_type_code,
              sort_order,
              occ_code,
              occ_description,
              client_prod_job_num_id,
              prod_job_num,
              prod_job_desc,
              ac_ln1,
              ac_ln2,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              tk10_val,
              cost_code_hdr,
              cost_code,
              payment_type,
              calc_rate,
              rate_units,
              is_hide_rate,
              is_billable_deduction,
              timecard_type,
              consecutive_group_id,
              dup_tc
        END

      --  ----------------------
      --  transactions: deductions
      --  ----------------------
      --  Regular
      INSERT INTO #beatx
                  (project_employee_id,
                   timecard_header_id,
                   work_start_date,
                   work_end_date,
                   tx_type,
                   is_billable_deduction,
                   sort_order,
                   cost_code,
                   payment_type,
                   pay_amount,
                   holiday_accrued,
                   vac_hol_paid,
                                                               isinfoonly,
                                                               paytypecode
                                                               )
      SELECT     #beakeys.project_employee_id,
                 #beakeys.timecard_header_id,
                 NULL,
                 NULL,
                 2 AS Tx_type,
                 isnull(Ded_type.is_billable_deduction, 0),
                 100000 AS Sort_order,--    ded_type.sort_order,
                 iif(@P_Report_Id = 3, concat(CASE
                                                WHEN isnull(ded.tk3_val, '') > '' THEN
                                                  ded.tk3_val
                                                ELSE
                                                  ''
                                              END, CASE
                                                     WHEN isnull(ded.tk2_val, '') > '' THEN
                                                       concat(' | ', ded.tk2_val)
                                                     ELSE
                                                       ''
                                                   END, CASE
                                                          WHEN isnull(ded.tk1_val, '') = '' THEN
                                                            ''
                                                          ELSE
                                                            concat(' | ', isnull(ded.tk1_val, ''))
                                                        END, CASE
                                                               WHEN isnull(ded.tk4_val, '') > '' THEN
                                                                 concat(' | ', ded.tk4_val)
                                                               ELSE
                                                                 ''
                                                             END, CASE
                                                                    WHEN isnull(ded.tk5_val, '') > '' THEN
                                                                      concat(' |', ded.tk5_val)
                                                                    ELSE
                                                                      ''
                                                                  END, CASE
                                                                         WHEN isnull(ded.tk6_val, '') > '' THEN
                                                                           concat(' | ', ded.tk6_val)
                                                                         ELSE
                                                                           ''
                                                                       END, CASE
                                                                              WHEN isnull(ded.tk7_val, '') > '' THEN
                                                                                concat(' | ', ded.tk7_val)
                                                                              ELSE
                                                                                ''
                                                                            END, CASE
                                                                                   WHEN isnull(ded.tk8_val, '') > '' THEN
                                                                                     concat(' | ', ded.tk8_val)
                                                                                   ELSE
                                                                                     ''
                                                                                 END, CASE
                                                                                        WHEN isnull(ded.tk9_val, '') > '' THEN
                                                                                          concat(' | ', ded.tk9_val)
                                                                                        ELSE
                                                                                          ''
                                                                                      END, CASE
                                                                                             WHEN isnull(ded.tk10_val, '') > '' THEN
                                                                                               concat(' | ', ded.tk10_val)
                                                                                             ELSE
                                                                                               ''
                                                                                           END), concat(CASE
                                                                                                          WHEN ded.tk1_val = '' THEN
                                                                                                            ''
                                                                                                          ELSE
                                                                                                            isnull(ded.tk1_val, '')
                                                                                                        END, CASE
                                                                                                               WHEN isnull(ded.tk2_val, '') > '' THEN
                                                                                                                 concat(' | ', ded.tk2_val)
                                                                                                               ELSE
                                                                                                                 ''
                                                                                                             END, CASE
                                                                                                                    WHEN isnull(ded.tk3_val, '') > '' THEN
                                                                                                                      concat(' | ', ded.tk3_val)
                                                                                                                    ELSE
                                                                                                                      ''
                                                                                                                  END, CASE
                                                                                                                         WHEN isnull(ded.tk4_val, '') > '' THEN
                                                                                                                           concat(' | ', ded.tk4_val)
                                                                                                                         ELSE
                                                                                                                           ''
                                                                                                                       END, CASE
                                                                                                                              WHEN isnull(ded.tk5_val, '') > '' THEN
                                                                                                                                concat(' |', ded.tk5_val)
                                                                                                                              ELSE
                                                                                                                                ''
                                                                                                                            END, CASE
                                                                                                                                   WHEN isnull(ded.tk6_val, '') > '' THEN
                                                                                                                                     concat(' | ', ded.tk6_val)
                                                                                                                                   ELSE
                                                                                                                                     ''
                                                                                                                                 END, CASE
                                                                                                                                        WHEN isnull(ded.tk7_val, '') > '' THEN
                                                                                                                                          concat(' | ', ded.tk7_val)
                                                                                                                                        ELSE
                                                                                                                                          ''
                                                                                                                                      END, CASE
                                                                                                                                             WHEN isnull(ded.tk8_val, '') > '' THEN
                                                                                                                                               concat(' | ', ded.tk8_val)
                                                                                                                                             ELSE
                                                                                                                                               ''
                                                                                                                                           END, CASE
                                                                                                                                                  WHEN isnull(ded.tk9_val, '') > '' THEN
                                                                                                                                                    concat(' | ', ded.tk9_val)
                                                                                                                                                  ELSE
                                                                                                                                                    ''
                                                                                                                                                END, CASE
                                                                                                                                                       WHEN isnull(ded.tk10_val, '') > '' THEN
                                                                                                                                                         concat(' | ', ded.tk10_val)
                                                                                                                                                       ELSE
                                                                                                                                                         ''
                                                                                                                                                     END)) AS Cost_code,
                 Ded_type.deduction_type + ' - '
                 + Ded_type.[description] AS Payment_type,
                 SUM(isnull(ded.amount, 0)) AS Pay_amount,
                 isnull(hol.holiday_accrued, 0),
                 isnull(vac.vac_hol_paid, 0),
                                                            eramt.Is_Info_Only,
                                                            eramt.Pay_Type_Code
FROM       #beakeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #beakeys.timecard_header_id = Tch.timecard_header_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction ded ON Tch.timecard_header_id = ded.timecard_header_id
                                                      AND ded.is_deleted = 0
                                                      AND ded.is_not_taken = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded.deduction_type_id = Ded_type.deduction_type_id AND ded_type.Is_Deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Deduction emp_ded ON ded.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id AND emp_ded.Is_Deleted = 0
      LEFT JOIN  #beahol Hol ON #beakeys.timecard_header_id = Hol.timecard_header_id
      LEFT JOIN  #beavac vac ON vac.timecard_header_id = #beakeys.timecard_header_id
                 LEFT JOIN  #tmp_er eramt ON eramt.timecard_header_id = #beakeys.timecard_header_id
      GROUP      BY
        #beakeys.project_employee_id,
        #beakeys.timecard_header_id,
        isnull(hol.holiday_accrued, 0),
        isnull(vac.vac_hol_paid, 0),
                                                            eramt.Is_Info_Only,
                                                            eramt.Pay_Type_Code,
        isnull(Ded_type.is_billable_deduction, 0),
        iif(@P_Report_Id = 3, concat(CASE
                                       WHEN isnull(ded.tk3_val, '') > '' THEN
                                         ded.tk3_val
                                       ELSE
                                         ''
                                     END, CASE
                                            WHEN isnull(ded.tk2_val, '') > '' THEN
                                              concat(' | ', ded.tk2_val)
                                            ELSE
                                              ''
                                          END, CASE
                                                 WHEN isnull(ded.tk1_val, '') = '' THEN
                                                   ''
                                                 ELSE
                                                   concat(' | ', isnull(ded.tk1_val, ''))
                                               END, CASE
                                                      WHEN isnull(ded.tk4_val, '') > '' THEN
                                                        concat(' | ', ded.tk4_val)
                                                      ELSE
                                                        ''
                                                    END, CASE
                                                           WHEN isnull(ded.tk5_val, '') > '' THEN
                                                             concat(' |', ded.tk5_val)
                                                           ELSE
                                                             ''
                                                         END, CASE
                                                                WHEN isnull(ded.tk6_val, '') > '' THEN
                                                                  concat(' | ', ded.tk6_val)
                                                                ELSE
                                                                  ''
                                                              END, CASE
                                                                     WHEN isnull(ded.tk7_val, '') > '' THEN
                                                                       concat(' | ', ded.tk7_val)
                                                                     ELSE
                                                                       ''
                                                                   END, CASE
                                                                          WHEN isnull(ded.tk8_val, '') > '' THEN
                                                                            concat(' | ', ded.tk8_val)
                                                                          ELSE
                                                                            ''
                                                                        END, CASE
                                                                               WHEN isnull(ded.tk9_val, '') > '' THEN
                                                                                 concat(' | ', ded.tk9_val)
                                                                               ELSE
                                                                                 ''
                                                                             END, CASE
                                                                                    WHEN isnull(ded.tk10_val, '') > '' THEN
                                                                                      concat(' | ', ded.tk10_val)
                                                                                    ELSE
                                                                                      ''
                                                                                  END), concat(CASE
                                                                                                 WHEN ded.tk1_val = '' THEN
                                                                                                   ''
                                                                                                 ELSE
                                                                                                   isnull(ded.tk1_val, '')
                                                                                               END, CASE
                                                                                                      WHEN isnull(ded.tk2_val, '') > '' THEN
                                                                                                        concat(' | ', ded.tk2_val)
                                                                                                      ELSE
                                                                                                        ''
                                                                                                    END, CASE
                                                                                                           WHEN isnull(ded.tk3_val, '') > '' THEN
                                                                                                             concat(' | ', ded.tk3_val)
                                                                                                           ELSE
                                                                                                             ''
                                                                                                         END, CASE
                                                                                                                WHEN isnull(ded.tk4_val, '') > '' THEN
                                                                                                                  concat(' | ', ded.tk4_val)
                                                                                                                ELSE
                                                                                                                  ''
                                                                                                              END, CASE
                                                                                                                     WHEN isnull(ded.tk5_val, '') > '' THEN
                                                                                                                       concat(' |', ded.tk5_val)
                                                                                                                     ELSE
                                                                                                                       ''
                                                                                                                   END, CASE
                                                                                                                          WHEN isnull(ded.tk6_val, '') > '' THEN
                                                                                                                            concat(' | ', ded.tk6_val)
                                                                                                                          ELSE
                                                                                                                            ''
                                                                                                                        END, CASE
                                                                                                                               WHEN isnull(ded.tk7_val, '') > '' THEN
                                                                                                                                 concat(' | ', ded.tk7_val)
                                                                                                                               ELSE
                                                                                                                                 ''
                                                                                                                             END, CASE
                                                                                                                                    WHEN isnull(ded.tk8_val, '') > '' THEN
                                                                                                                                      concat(' | ', ded.tk8_val)
                                                                                                                                    ELSE
                                                                                                                                      ''
                                                                                                                                  END, CASE
                                                                                                                                         WHEN isnull(ded.tk9_val, '') > '' THEN
                                                                                                                                           concat(' | ', ded.tk9_val)
                                                                                                                                         ELSE
                                                                                                                                           ''
                                                                                                                                       END, CASE
                                                                                                                                              WHEN isnull(ded.tk10_val, '') > '' THEN
                                                                                                                                                concat(' | ', ded.tk10_val)
                                                                                                                                              ELSE
                                                                                                                                                ''
                                                                                                                                            END)),
        Ded_type.deduction_type + ' - '
        + Ded_type.[description]
      HAVING
        SUM(isnull(ded.amount, 0)) != 0

      --  Garnishments
      INSERT INTO #beatxgartrust
                  (project_employee_id,
                   pay_sheet_id,
                   timecard_header_id,
                   work_start_date,
                   work_end_date,
                   tx_type,
                   sort_order,
                   cost_code,
                   payment_type,
                   pay_amount)
      SELECT     #beakeys.project_employee_id,
                 #beakeys.pay_sheet_id,
                 #beakeys.timecard_header_id,
                 NULL,
                 NULL,
                 2 AS Tx_type,
                 300000 AS Sort_order,--    eor_garn.sort_order,
                 '' AS Cost_code,
                 concat(garn_type.garnishment_type, isnull(concat(' - ', CASE
                                                                           WHEN COALESCE(Eo_garn.case_identifier, Eo_garn.order_identifier) = '' THEN
                                                                             NULL
                                                                           ELSE
                                                                             COALESCE(Eo_garn.case_identifier, Eo_garn.order_identifier)
                                                                         END), '')) AS Payment_type,
                 SUM(isnull(Pd.amount, 0)) AS Pay_amount
      FROM       #beakeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #beakeys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Deduction pd ON Ps.pay_sheet_id = Pd.pay_sheet_id
                                            AND Pd.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn ON Pd.eor_employee_garnishment_id = Eo_garn.eor_employee_garnishment_id AND eo_garn.Is_Deleted = 0
      LEFT JOIN  Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eo_garn.garnishment_type_id
                                                          AND garn_type.is_deleted = 0
      GROUP      BY
        #beakeys.project_employee_id,
        #beakeys.pay_sheet_id,
        #beakeys.timecard_header_id,
        concat(garn_type.garnishment_type, isnull(concat(' - ', CASE
                                                                  WHEN COALESCE(Eo_garn.case_identifier, Eo_garn.order_identifier) = '' THEN
                                                                    NULL
                                                                  ELSE
                                                                    COALESCE(Eo_garn.case_identifier, Eo_garn.order_identifier)
                                                                END), ''));

      --  Trust Funds
      INSERT INTO #beatxgartrust
                  (project_employee_id,
                   pay_sheet_id,
                   timecard_header_id,
                   work_start_date,
                   work_end_date,
                   tx_type,
                   sort_order,
                   cost_code,
                   payment_type,
                   pay_amount)
      SELECT     #beakeys.project_employee_id,
                 #beakeys.pay_sheet_id,
                 #beakeys.timecard_header_id,
                 NULL,
                 NULL,
                 2 AS Tx_type,
                 400000 AS Sort_order,
                 '' AS Cost_code,
                 concat('Trust Fund', isnull(concat(' - ', CASE
                                                             WHEN COALESCE(Vendor2.vendor_name, Vendor.vendor_name) = '' THEN
                                                               NULL
                                                             ELSE
                                                               COALESCE(Vendor2.vendor_name, Vendor.vendor_name)
                                                           END), '')) AS Payment_type,
                 SUM(isnull(Pd.amount, 0)) AS Pay_amount
      FROM       #beakeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #beakeys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Deduction pd ON Ps.pay_sheet_id = Pd.pay_sheet_id
                                            AND Pd.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund emp_mtf ON Pd.eor_employee_minor_trust_fund_id = Emp_mtf.eor_employee_minor_trust_fund_id AND Emp_mtf.Is_Deleted = 0
      LEFT JOIN  Capspay.Pr_Vendor vendor ON Emp_mtf.pr_vendor_id = Vendor.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor vendor2 ON Emp_mtf.pr_vendor2_id = Vendor2.pr_vendor_id
      GROUP      BY
        #beakeys.project_employee_id,
        #beakeys.pay_sheet_id,
        #beakeys.timecard_header_id,
        concat('Trust Fund', isnull(concat(' - ', CASE
                                                    WHEN COALESCE(Vendor2.vendor_name, Vendor.vendor_name) = '' THEN
                                                      NULL
                                                    ELSE
                                                      COALESCE(Vendor2.vendor_name, Vendor.vendor_name)
                                                  END), ''));

      INSERT INTO #beatx
                  (project_employee_id,
                   timecard_header_id,
                   work_start_date,
                   work_end_date,
                   tx_type,
                   sort_order,
                   cost_code,
                   payment_type,
                   pay_amount)
      SELECT project_employee_id,
             MAX(timecard_header_id) AS Timecard_header_id,
             NULL,
             NULL,
             2 AS Tx_type,
             sort_order,
             '' AS Cost_code,
             payment_type,
             pay_amount
      FROM   #beatxgartrust
      GROUP  BY
        pay_sheet_id,
        project_employee_id,
        sort_order,
        payment_type,
        pay_amount;

      --  is this a cliProd-- type report?
      SET @V_Cliprod_Count = (SELECT COUNT(DISTINCT prod_job_num)
                              FROM   #beatx
                              WHERE  ISNULL(prod_job_num,'') != '');

      --
      --      -------------------------------------
      --      allowances for res state, work states
      --      -------------------------------------
      IF OBJECT_ID('tempdb..#tmp_ig_employee_states') IS NOT NULL
        DROP TABLE #tmp_ig_employee_states;

      CREATE TABLE #tmp_ig_employee_states
        (
           eor_employee_id BIGINT,
           [state]         VARCHAR(20),
           pay_sheet_id    BIGINT,
           info_date       DATETIME
        );

      CREATE INDEX Ix1_zz_ig_employee_states
        ON #tmp_ig_employee_states( eor_employee_id, state );

      INSERT INTO #tmp_ig_employee_states
                  (eor_employee_id,
                   [state],
                   pay_sheet_id,
                   info_date)
      --      res state
      SELECT    DISTINCT
                #beakeys.eor_employee_id,
                Eor_emp_addr.[state],
                #beakeys.pay_sheet_id,
                #beakeys.as_of_date
      FROM      #beakeys
      LEFT JOIN(SELECT     Pcg.timecard_header_id,
                           Eor_emp_addr_max.eor_employee_id,
                           MAX(Eor_emp_addr_max.effective_date) AS Max_effective_date
                FROM       #beakeys pcg
                INNER JOIN Capspay.Eo_Eor_Employee_Address eor_emp_addr_max ON Pcg.eor_employee_id = Eor_emp_addr_max.eor_employee_id
                WHERE      Eor_emp_addr_max.is_deleted = 0
                           AND Eor_emp_addr_max.addr_type = 'P'
                                                                                             AND DATEADD(d,DATEDIFF(d,0,Eor_emp_addr_max.effective_date),0) <= Pcg.as_of_date
                GROUP      BY
                 Pcg.timecard_header_id,
                 Eor_emp_addr_max.eor_employee_id) eor_emp_addr_effective ON #beakeys.timecard_header_id = Eor_emp_addr_effective.timecard_header_id
      LEFT JOIN Capspay.Eo_Eor_Employee_Address eor_emp_addr ON #beakeys.timecard_header_id = Eor_emp_addr_effective.timecard_header_id
                                                                AND Eor_emp_addr_effective.eor_employee_id = Eor_emp_addr.eor_employee_id
                                                                AND Eor_emp_addr_effective.max_effective_date = Eor_emp_addr.effective_date
                                                                AND Eor_emp_addr.addr_type = 'P'
                                                                AND Eor_emp_addr.is_deleted = 0
      WHERE     #beakeys.is_corp = 0
      UNION --      work state
      SELECT     DISTINCT
                 #beakeys.eor_employee_id,
                 Tcg.work_state,
                 #beakeys.pay_sheet_id,
                 #beakeys.as_of_date
      FROM       #beakeys
      INNER JOIN #tmp_gross_lines tcg ON #beakeys.timecard_header_id = tcg.timecard_header_id
                                         AND tcg.is_deleted = 0
      WHERE      #beakeys.is_corp = 0

      IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w4') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w4;

      CREATE TABLE #tmp_ig_employee_state_w4
        (
           eor_employee_id BIGINT,
           [state]         VARCHAR(20),
           info_date       DATETIME,
           w4source        VARCHAR(15),
           w4_parms        VARCHAR(MAX)
        );

      EXECUTE Capspay.rp_get_allowances_for_states;

      --      duplicate for non-res
      IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w42') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w42;

      SELECT eor_employee_id,
             state,
             info_date,
             w4source,
             w4_parms
      INTO   #tmp_ig_employee_state_w42
      FROM   #tmp_ig_employee_state_w4;

      --
      --      summarize into single row per pay_sheet
      --
      IF OBJECT_ID('tempdb..#state_withholding') IS NOT NULL
        DROP TABLE #state_withholding;

      SELECT    DISTINCT
                #beakeys.pay_sheet_id AS Pay_sheet_id,
                #beakeys.eor_employee_id,
                concat('<SPAN STYLE="white-space: pre">', 'Res State:', REPLICATE('&nbsp;', 5), '<b>', Eor_emp_addr.[state], REPLICATE('&nbsp;', 18), '</b>', isnull(W4_res.w4_parms, ''), '</SPAN>') AS
                Res_statetaxfiling,
                CASE
                  WHEN W4_non_res.[state] IS NULL THEN
                    NULL
                  ELSE
                    '<SPAN STYLE="white-space: pre">'
                    + STUFF(( SELECT DISTINCT concat('Oth State:', REPLICATE('&nbsp;', 5), '<b>', isnull(W4_non_res1.state, ''), REPLICATE('&nbsp;', 18), '</b>', isnull(W4_non_res1.w4_parms, ''),
                    '<br>'
                    )
                    FROM
                    #tmp_ig_employee_state_w42 w4_non_res1 WHERE W4_non_res1.eor_employee_id = Eor_emp_addr.eor_employee_id AND Eor_emp_addr.[state] != W4_non_res1.state AND W4_non_res1.info_date =
                    #beakeys.as_of_date FOR XML PATH( '' ), TYPE ).value( '.', 'NVARCHAR(MAX)' ), 1, 0, '')
                    + '</SPAN>'
                END AS Other_statetaxfiling,
                #beakeys.as_of_date
      INTO      #state_withholding
      FROM      #beakeys --  address
      LEFT JOIN(SELECT     Pcg.timecard_header_id,
                           Eor_emp_addr_max.eor_employee_id,
                           MAX(Eor_emp_addr_max.effective_date) AS Max_effective_date
                FROM       #beakeys pcg
                INNER JOIN Capspay.Eo_Eor_Employee_Address eor_emp_addr_max ON Pcg.eor_employee_id = Eor_emp_addr_max.eor_employee_id
                WHERE      Eor_emp_addr_max.is_deleted = 0
                           AND Eor_emp_addr_max.addr_type = 'P'
                           AND DATEADD(d,DATEDIFF(d,0,Eor_emp_addr_max.effective_date),0) <= Pcg.as_of_date
                GROUP      BY
                 Pcg.timecard_header_id,
                 Eor_emp_addr_max.eor_employee_id) eor_emp_addr_effective ON #beakeys.timecard_header_id = Eor_emp_addr_effective.timecard_header_id
      LEFT JOIN Capspay.Eo_Eor_Employee_Address eor_emp_addr ON #beakeys.timecard_header_id = Eor_emp_addr_effective.timecard_header_id
                                                                AND Eor_emp_addr_effective.eor_employee_id = Eor_emp_addr.eor_employee_id
                                                                AND Eor_emp_addr_effective.max_effective_date = Eor_emp_addr.effective_date
                                                                AND Eor_emp_addr.addr_type = 'P'
                                                                AND Eor_emp_addr.is_deleted = 0
      LEFT JOIN #tmp_ig_employee_state_w4 w4_res ON Eor_emp_addr.eor_employee_id = W4_res.eor_employee_id
                                                    AND Eor_emp_addr.[state] = W4_res.[state]
                                                    AND W4_res.info_date = #beakeys.as_of_date
      LEFT JOIN #tmp_ig_employee_state_w42 w4_non_res ON Eor_emp_addr.eor_employee_id = W4_non_res.eor_employee_id
                                                         AND Eor_emp_addr.[state] != W4_non_res.[state]
                                                         AND W4_non_res.info_date = #beakeys.as_of_date

      --      aggregates
      INSERT INTO #beaagg
      SELECT aggregate_by,
             MAX(aggregate_by_header),
             MAX(invoice_group_id) AS Invoice_group_id,
             MAX(client_name) AS Client_name,
             MAX(client_id) AS client_id,
             MAX(am_customer_num) AS Am_customer_num,
             MAX(client_type) AS client_type,
             MAX(proj_name) AS Proj_name,
             MAX(project_id) AS project_id,
             MAX(job_number) AS Job_number,
             MAX(description) AS Description,
             MAX(am_job_num) AS Am_job_num,
             MAX(batches) AS Batches,
             MAX(batch_notes) AS Batch_notes
      FROM   (SELECT     DISTINCT
                         CASE
                           WHEN @P_Aggregate_By = 'Timecard' THEN
                             CAST(Keys.timecard_header_id AS CHAR)
                           WHEN @P_Aggregate_By = 'Batch' THEN
                             CAST(Pb.batch_id AS CHAR)
                           WHEN @P_Aggregate_By = 'Invoice' THEN
                             CONVERT(VARCHAR, Inv.invoice_num)
                           WHEN @P_Aggregate_By = 'CPJN' THEN
                             CONVERT(VARCHAR, Keys.client_prod_job_num_id)
                           WHEN @P_Aggregate_By = 'Project' THEN
                             Proj.proj_name
                           ELSE
                             CAST(Keys.timecard_header_id AS CHAR)
                         END AS Aggregate_by,
                         @P_Aggregate_By AS Aggregate_by_header,
                         Keys.invoice_group_id AS Invoice_group_id,
                         CASE
                           WHEN isnull(Claddr.production_company, '') != '' THEN
                             Claddr.production_company
                           ELSE
                             Cl.client_name
                         END AS Client_name,
                         cl.client_id,
                         STUFF((SELECT    DISTINCT
                                          concat(',', COALESCE(Inv_cli1.am_customer_num, Cli1.am_customer_num))
                                FROM      Capspay.Cl_Client cli1
                                LEFT JOIN Capspay.Cl_Client inv_cli1 ON Ig.client_id = Inv_cli1.client_id
                                WHERE     Proj.client_id = Cli1.client_id AND cli1.Is_Deleted = 0
                                ORDER     BY
                                 concat(',', COALESCE(Inv_cli1.am_customer_num, Cli1.am_customer_num))
                                FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '') AS Am_customer_num,
                         REPLACE(STUFF((SELECT DISTINCT
                                               concat(',', proj_cont_type.contract_type)
                                        FROM   Capspay.Cl_Project proj1
                                        JOIN   Capspay.Hg_Contract_Type proj_cont_type ON proj_cont_type.contract_type_id = proj1.contract_type_id
                                                                                          AND proj_cont_type.is_deleted = 0
                                        WHERE  Pb.project_id = Proj1.project_id AND proj1.Is_Deleted = 0
                                        ORDER  BY
                                         concat(',', proj_cont_type.contract_type)
                                        FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, ''), '&amp;', '&') AS client_type,
                         CASE
                           WHEN @P_Aggregate_By = 'CPJN' THEN
                             REPLACE((STUFF((SELECT     DISTINCT
                                                        concat(',', Proj1.proj_name)
                                             FROM       #beakeys keys1
                                             INNER JOIN Capspay.Pa_Batch batch1 ON Keys1.batch_id = Batch1.batch_id
                                                                                   AND Batch1.is_deleted = 0
                                             INNER JOIN Capspay.Cl_Project proj1 ON Batch1.project_id = Proj1.project_id AND proj1.Is_Deleted = 0
                                             WHERE      Keys1.client_prod_job_num_id = Keys.client_prod_job_num_id 
                                             ORDER      BY
                                              concat(',', Proj1.proj_name)
                                             FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '')), '&amp;', '&')
                           ELSE
                             REPLACE((STUFF((SELECT DISTINCT
                                                    concat(',', Proj1.proj_name)
                                             FROM   Capspay.Cl_Project proj1
                                             WHERE  Pb.project_id = Proj1.project_id AND proj1.Is_Deleted = 0
                                             ORDER  BY
                                              concat(',', Proj1.proj_name)
                                             FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '')), '&amp;', '&')
                         END AS Proj_name,
                         proj.project_id,
                         STUFF((SELECT DISTINCT
                                       concat(',', Proj1.job_number)
                                FROM   Capspay.Cl_Project proj1
                                WHERE  Pb.project_id = Proj1.project_id AND proj1.Is_Deleted = 0
                                ORDER  BY
                                 concat(',', Proj1.job_number)
                                FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '') AS Job_number,
                         REPLACE(STUFF((SELECT DISTINCT
                                               concat(',', Proj1.[description])
                                        FROM   Capspay.Cl_Project proj1
                                        WHERE  Pb.project_id = Proj1.project_id AND proj1.Is_Deleted = 0
                                        ORDER  BY
                                         concat(',', Proj1.[description])
                                        FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, ''), '&amp;', '&') AS Description,
                         STUFF((SELECT DISTINCT
                                       concat(',', Proj1.am_job_num)
                                FROM   Capspay.Cl_Project proj1
                                WHERE  Pb.project_id = Proj1.project_id AND proj1.Is_Deleted = 0
                                ORDER  BY
                                 concat(',', Proj1.am_job_num)
                                FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '') AS Am_job_num,
                         CASE
                           WHEN @P_Aggregate_By = 'Timecard'
                                 OR @P_Aggregate_By = 'Batch'
                                 OR @P_Aggregate_By = 'Invoice' THEN
                             STUFF((SELECT DISTINCT
                                           concat(',', Batch1.batch_id)
                                    FROM   Capspay.Pa_Batch batch1
                                    WHERE  Keys.batch_id = Batch1.batch_id
                                           AND Batch1.is_deleted = 0
                                    ORDER  BY
                                     concat(',', Batch1.batch_id)
                                    FOR XML PATH( '' ), TYPE).value( '.', 'NVARCHAR(MAX)' ), 1, 1, '')
                           ELSE
                             ''
                         END AS Batches,
                         CASE
                           WHEN @P_Aggregate_By = 'Timecard' THEN
                             REPLACE(STUFF((SELECT     DISTINCT
                                                       concat(', ', Batchmsg.batch_notes)
                                            --                batch notes
                                            FROM       #beakeys keys1
                                            INNER JOIN Capspay.Pa_Batch batch1 ON Keys1.batch_id = Batch1.batch_id
                                                                                  AND Batch1.is_deleted = 0
                                            LEFT JOIN  Capspay.Pr_Invoice inv1 ON Batch1.invoice_id = Inv1.invoice_id
                                                                                  AND Inv1.is_deleted = 0
                                            LEFT JOIN  Capspay.Pr_Invoice_Group inv_grp1 ON Inv1.invoice_group_id = Inv_grp1.invoice_group_id
                                                                                            AND Inv_grp1.is_deleted = 0
                                            INNER JOIN Capspay.Ax_Office office1 ON COALESCE(Inv_grp1.invoice_office_id, Batch1.invoice_office_id) = Office1.office_id AND office1.Is_Deleted = 0
                                            INNER JOIN Capspay.Cl_Project proj1 ON Batch1.project_id = Proj1.project_id AND proj1.Is_Deleted = 0
                                            INNER JOIN Capspay.Cl_Client cli1 ON Proj1.client_id = Cli1.client_id AND cli1.Is_Deleted = 0
                                            LEFT JOIN  (SELECT     DISTINCT
                                                                   #beakeys.batch_id,
                                                                   REPLACE(STUFF((SELECT DISTINCT
                                                                                         concat('; ', S.comment)
                                                                                  FROM   Capspay.Su_Text s
                                                                                  WHERE  B.batch_id = S.parent_key
                                                                                         AND S.parent_table IN('VABN', 'BAT')
                                                                                         AND S.is_show_on_invoice = 1
                                                                                         AND S.is_deleted = 0
                                                                                  FOR XML PATH( '' )), 1, 2, ''), '&amp;', '&') AS Batch_notes
                                                        FROM       #beakeys
                                                        INNER JOIN Capspay.Pa_Batch b ON #beakeys.batch_id = B.batch_id
                                                                                         AND B.is_deleted = 0
                                                        INNER JOIN Capspay.Su_Text s ON B.batch_id = S.parent_key
                                                                                        AND S.parent_table IN('VABN', 'BAT')
                                                                                        AND S.is_show_on_invoice = 1
                                                                                        AND S.is_deleted = 0) batchMsg ON Keys1.batch_id = Batchmsg.batch_id
                                            WHERE      Keys.timecard_header_id = Keys1.timecard_header_id
                                            ORDER      BY
                                             concat(', ', Batchmsg.batch_notes)
                                            FOR XML PATH( '' )), 1, 2, ''), '&amp;', '&')
                           WHEN @P_Aggregate_By = 'Batch' THEN
                             REPLACE(STUFF((SELECT     DISTINCT
                                                       concat(', ', Batchmsg.batch_notes)
                                            --                batch notes
                                            FROM       #beakeys keys1
                                            INNER JOIN Capspay.Pa_Batch batch1 ON Keys1.batch_id = Batch1.batch_id
                                                                                  AND Batch1.is_deleted = 0
                                            LEFT JOIN  Capspay.Pr_Invoice inv1 ON Batch1.invoice_id = Inv1.invoice_id
                                                                                  AND Inv1.is_deleted = 0
                                            LEFT JOIN  Capspay.Pr_Invoice_Group inv_grp1 ON Inv1.invoice_group_id = Inv_grp1.invoice_group_id
                                                                                            AND Inv_grp1.is_deleted = 0
                                            INNER JOIN Capspay.Ax_Office office1 ON COALESCE(Inv_grp1.invoice_office_id, Batch1.invoice_office_id) = Office1.office_id
                                            INNER JOIN Capspay.Cl_Project proj1 ON Batch1.project_id = Proj1.project_id
                                            INNER JOIN Capspay.Cl_Client cli1 ON Proj1.client_id = Cli1.client_id
                                            LEFT JOIN  (SELECT     DISTINCT
                                                                   #beakeys.batch_id,
                                                                   REPLACE(STUFF((SELECT DISTINCT
                                                                                         concat('; ', S.comment)
                                                                                  FROM   Capspay.Su_Text s
                                                                                  WHERE  B.batch_id = S.parent_key
                                                                                         AND S.parent_table IN('VABN', 'BAT')
                                                                                         AND S.is_show_on_invoice = 1
                                                                                         AND S.is_deleted = 0
                                                                                  FOR XML PATH( '' )), 1, 2, ''), '&amp;', '&') AS Batch_notes
                                                        FROM       #beakeys
                                                        INNER JOIN Capspay.Pa_Batch b ON #beakeys.batch_id = B.batch_id
                                                                                         AND B.is_deleted = 0
                                                        INNER JOIN Capspay.Su_Text s ON B.batch_id = S.parent_key
                                                                                        AND S.parent_table IN('VABN', 'BAT')
                                                                                        AND S.is_show_on_invoice = 1
                                                                                        AND S.is_deleted = 0) batchMsg ON Keys1.batch_id = Batchmsg.batch_id
                                            WHERE      Pb.batch_id = Batch1.batch_id
                                            ORDER      BY
                                             concat(', ', Batchmsg.batch_notes)
                                            FOR XML PATH( '' )), 1, 2, ''), '&amp;', '&')
                           WHEN @P_Aggregate_By = 'Invoice' THEN
                             REPLACE(STUFF((SELECT     DISTINCT
                                                       concat(', ', Batchmsg.batch_notes)
                                            --                batch notes
                                            FROM       #beakeys keys1
                                            INNER JOIN Capspay.Pa_Batch batch1 ON Keys1.batch_id = Batch1.batch_id
                                                                                  AND Batch1.is_deleted = 0
                                            LEFT JOIN  Capspay.Pr_Invoice inv1 ON Batch1.invoice_id = Inv1.invoice_id
                                                                                  AND Inv1.is_deleted = 0
                                            LEFT JOIN  Capspay.Pr_Invoice_Group inv_grp1 ON Inv1.invoice_group_id = Inv_grp1.invoice_group_id
                                                                                            AND Inv_grp1.is_deleted = 0
                                            INNER JOIN Capspay.Ax_Office office1 ON COALESCE(Inv_grp1.invoice_office_id, Batch1.invoice_office_id) = Office1.office_id
                                            INNER JOIN Capspay.Cl_Project proj1 ON Batch1.project_id = Proj1.project_id
                                            INNER JOIN Capspay.Cl_Client cli1 ON Proj1.client_id = Cli1.client_id
                                            LEFT JOIN  (SELECT     DISTINCT
                                                                   #beakeys.batch_id,
                                                                   REPLACE(STUFF((SELECT DISTINCT
                                                                                         concat('; ', S.comment)
                                                                                  FROM   Capspay.Su_Text s
                                                                                  WHERE  B.batch_id = S.parent_key
                                                                                         AND S.parent_table IN('VABN', 'BAT')
                                                                                         AND S.is_show_on_invoice = 1
                                                                                         AND S.is_deleted = 0
                                                                                  FOR XML PATH( '' )), 1, 2, ''), '&amp;', '&') AS Batch_notes
                                                        FROM       #beakeys
                                                        INNER JOIN Capspay.Pa_Batch b ON #beakeys.batch_id = B.batch_id
                                                                                         AND B.is_deleted = 0
                                                        INNER JOIN Capspay.Su_Text s ON B.batch_id = S.parent_key
                                                                                        AND S.parent_table IN('VABN', 'BAT')
                                                                                        AND S.is_show_on_invoice = 1
                                                                                        AND S.is_deleted = 0) batchMsg ON Keys1.batch_id = Batchmsg.batch_id
                                            WHERE      Inv.invoice_num = Inv1.invoice_num
                                            ORDER      BY
                                             concat(', ', Batchmsg.batch_notes)
                                            FOR XML PATH( '' )), 1, 2, ''), '&amp;', '&')
                           ELSE
                             ''
                         END AS Batch_notes
              FROM       #beakeys keys
              INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Keys.timecard_header_id
                                                           AND Tch.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = Pb.batch_id
                                                AND Pb.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                                   AND Inv.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
                                                        AND Ig.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Project inv_proj ON Ig.project_id = Inv_proj.project_id
              LEFT JOIN  Capspay.Cl_Client inv_cli ON Ig.client_id = inv_cli.client_id
              INNER JOIN Capspay.Ax_Office office ON COALESCE(Ig.invoice_office_id, Pb.invoice_office_id) = office.office_id
              INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
              INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
              LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON Cl.client_id = Claddr.client_id
                                                                     AND Claddr.addr_type = 'P'
                                                                     AND Claddr.is_deleted = 0) AS a
      GROUP  BY
        a.aggregate_by
      ORDER  BY
        a.aggregate_by;

      --
      --  Final resultset
      --
      -- CREATE TEMPORARY TABLE BEArs
      SELECT     DISTINCT
                 @V_Eor_Name AS eor_name,
                 @V_Logo_Path AS logo_path,
                 Ofc.process_center_name AS Process_center_name,
                 isnull(Ofc.addr_line_1, '') AS Addr_Line_1,
                 isnull(Ofc.addr_line_2, '') AS Addr_Line_2,
                 isnull(Ofc.addr_city, '') AS Addr_City,
                 isnull(Ofc.addr_state, '') AS Addr_State,
                 isnull(Ofc.addr_zip, '') AS Addr_Zip,
                 isnull(Ofc.addr_country, '') AS Addr_Country,
                 isnull(Ofc.phone, '') AS phone,
                 #beaagg.client_name AS Client_Name,
                 #beaagg.am_customer_num AS am_customer_num,
                 #beaagg.client_type AS client_type,
                 #beaagg.proj_name AS Proj_Name,
                 #beaagg.project_id AS project_id,
                 #beaagg.job_number AS job_number,
                 #beaagg.[description] AS description,
                 #beaagg.am_job_num AS am_job_num,
                 CASE
                   WHEN @P_Aggregate_By = 'Work Date' THEN
                     CONVERT(VARCHAR, #beatx.work_start_date)
                   ELSE
                     #beaagg.aggregate_by
                 END AS aggregate_by,
                 #beaagg.aggregate_by_header AS aggregate_by_header,
                 #beaagg.[batches] AS batches,
                 #beaagg.batch_notes AS batch_notes,
                 Ig.pay_date AS pay_date,
                 emp_keys.project_employee_id AS idproject_employee,
                 emp_keys.eor_employee_id AS ideor_employee,
                 (isnull(emp_keys.eor_last_name + ', ', '')) + isnull(emp_keys.eor_first_name, '') + (isnull(' ' + emp_keys.eor_middle_initial, '')) AS employee_name,
                                                            em_master.email AS email,
                                                            em_master.Phone1 AS phone1,
                                                            em_master.Phone2 AS phone2,
                                                            
                 CASE
                   WHEN LEN(isnull(emp_keys.eor_ssn, '')) > 8 THEN
                     STUFF((STUFF(emp_keys.eor_ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     emp_keys.eor_ssn
                 END AS SSN,
                 eor_ssn_masked AS SSN_masked,
                 emp_keys.am_employee_num AS employee_number,
                 COALESCE(RTRIM(LTRIM(isnull(Eor_emp_addr_mail.addr_line_1, NULL))) + (CASE
                                                                                         WHEN RTRIM(LTRIM(isnull(Eor_emp_addr_mail.addr_line_2, ''))) = '' THEN
                                                                                           ', '
                                                                                         ELSE
                                                                                           ' ' + Eor_emp_addr_mail.addr_line_2 + ', '
                                                                                       END) + isnull(Eor_emp_addr_mail.city, '') + ', ' + isnull(Eor_emp_addr_mail.[state], '') + ' ' + isnull(
                          Eor_emp_addr_mail.zip, '')
                          + ' ' + (CASE
                                   WHEN(isnull(Eor_emp_addr_mail.country, 'US') = 'US') THEN
                                     ''
                                   ELSE
                                     Eor_emp_addr_mail.country
                                   END), RTRIM(LTRIM(isnull(Eor_emp_addr.addr_line_1, NULL))) + (CASE
                                                                                                   WHEN RTRIM(LTRIM(isnull(Eor_emp_addr.addr_line_2, ''))) = '' THEN
                                                                                                     ', '
                                                                                                   ELSE
                                                                                                     ' ' + Eor_emp_addr.addr_line_2 + ', '
                                                                                                 END) + isnull(Eor_emp_addr.city, '') + ', ' + isnull(Eor_emp_addr.[state], '') + ' ' + isnull(
                                         Eor_emp_addr.zip, '') +
                                         ' ' + (CASE
                                                                 WHEN(isnull(Eor_emp_addr.country, 'US') = 'US') THEN
                                                                   ''
                                                                 ELSE
                                                                   Eor_emp_addr.country
                                                END)) AS emp_address,
                 Agent.agent_name AS agent_name,
                 RTRIM(LTRIM(isnull(Agent.addr_line_1, NULL))) + (CASE
                                                                    WHEN RTRIM(LTRIM(isnull(Agent.addr_line_2, ''))) = '' THEN
                                                                      ', '
                                                                    ELSE
                                                                      ' ' + Agent.addr_line_2 + ', '
                                                                  END) + isnull(Agent.city, '') + ', ' + isnull(Agent.[state], '') + ' ' + isnull(Agent.zip, '') + ' ' + (CASE
                                                                                                                                                                            WHEN(
                 isnull(Agent.country, 'US') = 'US') THEN
                                                                                                                                                                              ''
                                                                                                                                                                            ELSE
                                                                                                                                                                              Agent.country
                                                                                                                                                                          END) AS agent_address,
                 Loan_out.corp_name AS corp_name,
                 Loan_out.fed_id,
                 COALESCE(RTRIM(LTRIM(isnull(Eor_emp_addr_mail.addr_line_1, NULL))) + (CASE
                                                                                         WHEN RTRIM(LTRIM(isnull(Eor_emp_addr_mail.addr_line_2, ''))) = '' THEN
                                                                                           ', '
                                                                                         ELSE
                                                                                           ' ' + Eor_emp_addr_mail.addr_line_2 + ', '
                                                                                       END) + isnull(Eor_emp_addr_mail.city, '') + ', ' + isnull(Eor_emp_addr_mail.[state], '') + ' ' + isnull(
                          Eor_emp_addr_mail.zip, '')
                          + ' ' + (CASE
                                   WHEN(isnull(Eor_emp_addr_mail.country, 'US') = 'US') THEN
                                     ''
                                   ELSE
                                     Eor_emp_addr_mail.country
                                   END), RTRIM(LTRIM(isnull(Loan_out.addr_line_1, NULL))) + (CASE
                                                                                               WHEN RTRIM(LTRIM(isnull(Loan_out.addr_line_2, ''))) = '' THEN
                                                                                                 ', '
                                                                                               ELSE
                                                                                                 ' ' + Loan_out.addr_line_2 + ', '
                                                                                             END) + isnull(Loan_out.city, '') + ', ' + isnull(Loan_out.[state], '') + ' ' + isnull (Loan_out.zip, '') +
                                         ' ' +
                                         (CASE
                                            WHEN(
                                                                 isnull(Loan_out.country, 'US') = 'US') THEN
                                            ''
                                          ELSE
                                         Loan_out.country
                                          END)) AS
                 corp_address,
                 Emp_type.description AS employee_type,
                 --W4lu.description AS filing_status,
                                                            CASE WHEN w4_fed.is_fwt_exempt = 1
                           AND w4_fed.exempt_expiry >= Ig.pay_date THEN 'Exempt' ELSE W4lu.description end AS filing_status,
                 W4_fed.num_allowances AS num_allowances,
                 W4_fed.additional_wh AS additional_wh,
                 -- --3166
                 -- When a corporation is listed, the FWT Exempt should default to YES, instead of NO
                 -- w4_fed.is_fwt_exempt,
                 iif(@P_Report_Id = 1
                     AND Emp_type.description = 'Corporation', 1, W4_fed.is_fwt_exempt) AS is_fwt_exempt,
                 W4_fed.exempt_expiry AS exempt_expiry,
                 Eor_emp_addr.[state] AS res_state,
                 #beakeys.pay_frequency AS pay_frequency,
                 #state_Withholding.res_statetaxfiling AS res_stateTaxFiling,
                 #state_Withholding.other_statetaxfiling AS other_stateTaxFiling,
                 W4_fed.sui_state AS sui_state,
                 Ig.invoice_group_id AS idInvoice_group,
                 Inv.invoice_num AS invoice_num,
                 --  transactions
                 #beatx.client_prod_job_num_id,
                 #beatx.prod_job_num,
                 #beatx.prod_job_desc AS prod_job_desc,
                 #beatx.work_start_date AS work_start_date,
                 #beatx.work_end_date AS work_end_date,
                 #beatx.tx_type,
                 #beatx.union_id,
                 #beatx.work_state,
                 #beatx.loc_code,
                 #beatx.loc_name AS loc_name,
                 #beatx.loc_state AS loc_state,
                 #beatx.contract_type,
                 #beatx.contract_name,
                 #beatx.wcomp_type_code,
                 #beatx.sort_order,
                 #beatx.occ_code,
                 #beatx.occ_description AS occ_description,
                 #beatx.ac_ln1,
                 #beatx.ac_ln2,
                 #beatx.tk1_val AS Tk1_val,
                 #beatx.tk2_val AS Tk2_val,
                 #beatx.tk3_val AS Tk3_val,
                 #beatx.tk4_val AS Tk4_val,
                 #beatx.tk5_val AS Tk5_val,
                 #beatx.tk6_val AS Tk6_val,
                 #beatx.tk7_val AS Tk7_val,
                 #beatx.tk8_val AS Tk8_val,
                 #beatx.tk9_val AS Tk9_val,
                 #beatx.tk10_val AS Tk10_val,
                 CASE
                   WHEN #beakeys.is_features = 1
                        AND #beatx.tx_type = 1 THEN
                     ''
                   ELSE
                     #beatx.cost_code_hdr
                 END AS cost_code_hdr,
                 CASE
                   WHEN #beakeys.is_features = 1
                        AND #beatx.tx_type = 1 THEN
                     ''
                   ELSE
                     #beatx.cost_code
                 END AS cost_code,
                 #beatx.payment_type,
                 #beatx.pay_units AS pay_units,
                 #beatx.calc_rate,
                 #beatx.pay_amount AS pay_amount,
                 -#beatx.taxable_pay_amount AS taxable_pay_amount,
                 -#beatx.non_taxable_pay_amount AS non_taxable_pay_amount,
                 #beatx.pension_hours AS pension_hours,
                 #beatx.rate_units AS rate_units,
                 #beatx.is_hide_rate,
                 #beatx.vac_hol_paid AS vac_hol_paid,
                 #beatx.holiday_accrued AS holiday_accrued,
                                                            #beatx.isinfoonly,
                                                            #beatx.paytypecode,
                 #beatx.is_billable_deduction AS is_billable_deduction,
                 CASE
                   WHEN @V_Cliprod_Count > 0 THEN
                     1
                   ELSE
                     0
                 END AS is_CPJN_report,
                 CASE
                   WHEN LEN(isnull(tk2_val, '') + isnull(tk3_val, '')
                            + isnull(tk4_val, '') + isnull(tk5_val, '')) > 0
                         OR #beakeys.is_features = 1 THEN
                     1
                   ELSE
                     0
                 END AS is_print_ln1,
                 CASE
                   WHEN LEN(isnull(tk6_val, '') + isnull(tk7_val, '')
                            + isnull(tk8_val, '') + isnull(tk9_val, '')
                            + isnull(tk10_val, '')) > 0 THEN
                     1
                   ELSE
                     0
                 END AS is_print_ln2,
                 #beakeys.is_dd AS is_DD,
                 #beakeys.is_paper_less AS is_paper_less,
                 @V_Username AS UserName,
                 iif(@P_Report_Id IN (2, 3), #beatx.hour_units, 0) AS hour_units,
                 CASE
                   WHEN @P_Aggregate_By = 'Timecard' THEN
                     #beaagg.batches
                   WHEN @P_Aggregate_By = 'Batch' THEN
                     #beaagg.batches
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     #beaagg.aggregate_by
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     isnull(#beatx.prod_job_num + ' : '
                            + #beatx.prod_job_desc, '')
                   WHEN @P_Aggregate_By = 'Project' THEN
                     #beaagg.proj_name
                   WHEN @P_Aggregate_By = 'Work Date' THEN
                     CONVERT(VARCHAR, #beatx.work_start_date)
                   ELSE
                     #beaagg.batches
                 END sort_by_aggregate,
                 CASE
                   WHEN @P_Aggregate_By = 'Timecard' THEN
                     #beakeys.start_of_week
                 END AS start_of_week,
                 #beakeys.batch_id /*batch id column is required for consolidated batches same employee in two batches with same info. Ex: 303154*/
                 ,
                 tch.timecard_header_id,
                 #beatx.dup_tc AS dup_tc,
                                                            w4_fed.Is_Multiple_Jobs,
                                                            w4_fed.Dependent_Amounts,
                                                            w4_fed.Other_Income,
                                                            w4_fed.Deductions,
                                                            w4_fed.Is_Current_W4_Federal,
                                                            clientEmp.Client_Employee_Alternate_Id,
                                                pb.Due_Date as Check_Print_Date,
                                                            0 as isConsolidatedInvoice

      INTO       #tmp_results
     FROM       #beakeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #beakeys.timecard_header_id = Tch.timecard_header_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                        AND Pb.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                           AND Inv.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
                                                AND Ig.is_deleted = 0
      --LEFT JOIN  CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = #beakeys.Pay_Sheet_Id
                                                                                          --                                                                                       AND ps.Is_Deleted = 0
      INNER JOIN Capspay.Ax_Office ofc ON COALESCE(Ig.invoice_office_id, Pb.invoice_office_id) = Ofc.office_id
      INNER JOIN #beaagg ON #beakeys.aggregate_by = #beaagg.aggregate_by
      INNER JOIN Capspay.Vw_Employee_Keys emp_keys ON emp_keys.project_employee_id = tch.project_employee_id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master em_master ON em_master.Eor_Employee_Master_Id = emp_keys.Eor_Employee_Master_Id AND em_master.Is_Deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp_keys.eor_employee_id = Emp.eor_employee_id
                 LEFT JOIN Capspay.Eo_Eor_Employee_Client clientEmp ON clientEmp.Client_Id = #beaagg.client_id
                                                                           AND clientEmp.Is_Deleted = 0 AND clientEmp.Eor_Employee_Id = emp.Eor_Employee_Id
      INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON Emp.eor_loan_out_corp_id = Loan_out.eor_loan_out_corp_id
                                                          AND Emp_type.employee_type_id = 2
      INNER JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id AND projemp.Is_Deleted=0
                 LEFT JOIN  Capspay.Ax_Agent agent ON IIF(ISNULL(projemp.Is_Pay_To_Agent,0)=1,projemp.Agent_Id,Emp.agent_id) = Agent.agent_id --  W4 Fed
      LEFT JOIN #emp_fed_id fedid ON fedid.Eor_Employee_Id = #beakeys.eor_employee_id
                 LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON fedid.Eor_Employee_W4_Fed_Id = w4_fed.Eor_Employee_W4_Fed_Id
                                                          AND W4_fed.is_deleted = 0 --  address (perm)
                 
      LEFT JOIN  (SELECT     Pcg.timecard_header_id,
                             Eor_emp_addr_max.eor_employee_id,
                             MAX(Eor_emp_addr_max.effective_date) AS Max_effective_date
                  FROM       #beakeys pcg
                  INNER JOIN Capspay.Eo_Eor_Employee_Address eor_emp_addr_max ON Pcg.eor_employee_id = Eor_emp_addr_max.eor_employee_id
                  WHERE      Eor_emp_addr_max.is_deleted = 0
                             AND Eor_emp_addr_max.addr_type = 'P'
                             AND DATEADD(d,DATEDIFF(d,0,Eor_emp_addr_max.effective_date),0) <= Pcg.as_of_date
                  GROUP      BY
                   Pcg.timecard_header_id,
                   Eor_emp_addr_max.eor_employee_id) eor_emp_addr_effective ON Tch.timecard_header_id = Eor_emp_addr_effective.timecard_header_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON Tch.timecard_header_id = Eor_emp_addr_effective.timecard_header_id
                                                                 AND Eor_emp_addr_effective.eor_employee_id = Eor_emp_addr.eor_employee_id
                                                                 AND Eor_emp_addr_effective.max_effective_date = Eor_emp_addr.effective_date
                                                                 AND Eor_emp_addr.addr_type = 'P'
                                                                 AND Eor_emp_addr.is_deleted = 0 --  address (mail)
      LEFT JOIN  (SELECT     Pcg.timecard_header_id,
                             Eor_emp_addr_max.eor_employee_id,
                             MAX(Eor_emp_addr_max.effective_date) AS Max_effective_date
                  FROM       #beakeys pcg
                  INNER JOIN Capspay.Eo_Eor_Employee_Address eor_emp_addr_max ON Pcg.eor_employee_id = Eor_emp_addr_max.eor_employee_id
                  WHERE      Eor_emp_addr_max.is_deleted = 0
                             AND Eor_emp_addr_max.addr_type = 'M'
                             AND DATEADD(d,DATEDIFF(d,0,Eor_emp_addr_max.effective_date),0) <= Pcg.as_of_date
                  GROUP      BY
                   Pcg.timecard_header_id,
                   Eor_emp_addr_max.eor_employee_id) eor_emp_addr_effective_mail ON Tch.timecard_header_id = Eor_emp_addr_effective_mail.timecard_header_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr_mail ON Tch.timecard_header_id = Eor_emp_addr_effective_mail.timecard_header_id
                                                                      AND Eor_emp_addr_effective_mail.eor_employee_id = Eor_emp_addr_mail.eor_employee_id
                                                                      AND Eor_emp_addr_effective_mail.max_effective_date = Eor_emp_addr_mail.effective_date
                                                                      AND Eor_emp_addr_mail.addr_type = 'M'
                                                                      AND Eor_emp_addr_mail.is_mailing_active = 1
                                                                      AND Eor_emp_addr_mail.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup w4lu ON W4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND W4lu.value = W4_fed.filing_status
      LEFT JOIN  #beatx ON #beakeys.timecard_header_id = #beatx.timecard_header_id
      LEFT JOIN  #state_withholding ON Eor_emp_addr.eor_employee_id = #state_Withholding.eor_employee_id
                                       AND #beakeys.as_of_date = #state_Withholding.as_of_date


                              DROP TABLE IF EXISTS #consolidatedbatches;
                              SELECT t.idInvoice_group
                              INTO #consolidatedbatches
                              FROM #tmp_results t
                              JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = t.idInvoice_group AND inv.Is_Deleted=0
                              JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
                              GROUP BY t.idInvoice_group
                              HAVING COUNT(DISTINCT pb.Batch_Id)>1



                              UPDATE t SET t.isConsolidatedInvoice=1
                              FROM #consolidatedbatches c
                              JOIN #tmp_results t ON t.idInvoice_group = c.idInvoice_group

      SELECT eor_name,
             logo_path,
             process_center_name,
             addr_line_1,
             addr_line_2,
             addr_city,
             addr_state,
             addr_zip,
             addr_country,
             phone,
             client_name,
             am_customer_num,
             client_type,
             proj_name,
             project_id,
             job_number,
             description,
             am_job_num,
             aggregate_by,
             aggregate_by_header,
             batches,
             batch_notes,
             pay_date,
             idproject_employee,
             ideor_employee,
             employee_name,
                                             ISNULL(email, '') AS email,
                                             ISNULL('(' + Stuff(Stuff(phone1,7,0,'-'),4,0,') '), '') AS phone1,
                                             ISNULL('(' + Stuff(Stuff(phone2,7,0,'-'),4,0,') '), '') AS phone2,
             ssn,
             ssn_masked,
             employee_number,
             emp_address,
             agent_name,
             agent_address,
             corp_name,
             fed_id,
             corp_address,
             employee_type,
             filing_status,
             num_allowances,
             additional_wh,
             is_fwt_exempt,
             exempt_expiry,
             res_state,
             pay_frequency,
             res_statetaxfiling,
             other_statetaxfiling,
             sui_state,
             idinvoice_group,
             invoice_num,
             client_prod_job_num_id,
             prod_job_num,
             prod_job_desc,
             work_start_date,
             work_end_date,
             tx_type,
             union_id,
             work_state,
             loc_code,
             loc_name,
             loc_state,
             contract_type,
             contract_name,
             wcomp_type_code,
             sort_order,
             occ_code,
             occ_description,
             ac_ln1,
             ac_ln2,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             tk6_val,
             tk7_val,
             tk8_val,
             tk9_val,
             tk10_val,
             cost_code_hdr,
             cost_code,
             payment_type,
             pay_units AS pay_units,
             calc_rate,
             pay_amount AS pay_amount,
             taxable_pay_amount AS taxable_pay_amount,
             non_taxable_pay_amount AS non_taxable_pay_amount,
             pension_hours AS pension_hours,
             rate_units,
             is_hide_rate,
             vac_hol_paid AS vac_hol_paid,
             holiday_accrued AS holiday_accrued,
                                             isinfoonly,
                                             paytypecode,
             is_billable_deduction,
             is_cpjn_report,
             is_print_ln1,
             is_print_ln2,
             is_dd,
             is_paper_less,
             username,
             hour_units,
             sort_by_aggregate,
             start_of_week,
             @V_Print_Params AS Params,
             dense_rank()
               OVER(
                 PARTITION BY contract_type, contract_name, union_id, loc_code, occ_description, cost_code, work_start_date, work_end_date, payment_type, wcomp_type_code
                 ORDER BY timecard_header_id) AS dr,
             dup_tc,
                                             Is_Multiple_Jobs,
                                             Dependent_Amounts,
                                             Other_Income,
                                             Deductions,
                                             Is_Current_W4_Federal,
                                             Client_Employee_Alternate_Id,
                                             Check_Print_Date,
                                             isConsolidatedInvoice
      INTO   #tmp_pre_results
   FROM   #tmp_results
                 DROP TABLE IF EXISTS #tmp_errors
      CREATE TABLE #tmp_errors
       (
           first_name         VARCHAR(50),
           last_name          VARCHAR(50),
           ssn                VARCHAR(10),
           timecard_header_id BIGINT,
           error_message      VARCHAR(MAX)
        );
               
                  DECLARE @ig_totals_sp_call BIT=0;
                  IF OBJECT_ID('tempdb..#getInvoiceGroupTotalsByReport') IS NOT NULL
                 BEGIN

                 SELECT @ig_totals_sp_call=1
                 WHERE EXISTS(SELECT 1 FROM #getInvoiceGroupTotalsByReport WHERE gatherTotals=1);

                 END;
      IF(@P_Report_Id = 1 AND @ig_totals_sp_call=0)
        BEGIN
            INSERT INTO #tmp_errors
            EXEC [CapsPay].[rp_timecard_gtn_errors]
              @P_Client_Id,
              @P_Project_Id,
              @P_Client_Prod_Job_Num_Id,
              @P_Invoice_Group_Id_From,
              @P_Invoice_Group_Id_To,
              @P_Invoice_Num_From,
              @P_Invoice_Num_To,
              @P_Batch_Id_From,
              @P_Batch_Id_To,
              @P_Ssn_From,
              @P_Ssn_To,
              @P_Invoice_Date_From,
              @P_Invoice_Date_To,
              @P_Eor_Id,
              @P_User_Id,
              @P_Is_Gtn_Process

            SET @V_Errors_Count = (SELECT COUNT(*)
                                   FROM   #tmp_errors);
        END;

                              --DECLARE @V_Is_Finalize BIT=0;
                              --SELECT @V_Is_Finalize=ISNULL(ig.Is_Finalized,0) 
                              -- FROM CapsPay.Pr_Invoice_Group ig
                              -- WHERE ig.Invoice_Group_Id=@P_Invoice_Group_Id_From
                              -- AND @P_Is_Gtn=1
                              -- AND ig.Is_Deleted=0

        
                              IF(@ig_totals_sp_call=1)
                              BEGIN
                              --BEGIN TRY
  --      BEGIN TRANSACTION IGT_batch_entry_audit;
                              --INSERT INTO CapsPay.Invoice_Group_Totals
                              --(
                              --    Invoice_Group_Id,
                              --    Report_Id,
                              --    SP_Name,
                              --    Invoice_Total,
                              --            Sub_Report_Id
                              --)
                              SELECT DISTINCT
                                 #tmp_pre_results.idInvoice_group AS Invoice_Group_Id,
                                IIF(@Report_name = 'cba',670,@P_ReportId) AS Report_Id,
                                 IIF(@Report_name = 'cba','CapsPay.rp_client_batch_entry_audit','CapsPay.rp_batch_entry_audit') AS SP_Name,
                                 SUM(#tmp_pre_results.pay_amount) AS Invoice_Total,
                                 1 AS Sub_Report_Id
                              FROM #tmp_pre_results
                              WHERE tx_type=1
                              GROUP BY #tmp_pre_results.idInvoice_group;
                              --COMMIT TRANSACTION IGT_batch_entry_audit;
   --      END TRY
   --      BEGIN CATCH
   --          ROLLBACK TRANSACTION IGT_batch_entry_audit;
   --          THROW;
   --      END CATCH;
                              END;
               ELSE
               BEGIN
      SELECT eor_name,
             logo_path,
             process_center_name,
             addr_line_1,
             addr_line_2,
             addr_city,
             addr_state,
             addr_zip,
             addr_country,
             phone,
             client_name,
             am_customer_num,
             client_type,
             proj_name,
             project_id,
             job_number,
             description,
             am_job_num,
             aggregate_by,
             aggregate_by_header,
             batches,
             batch_notes,
             pay_date,
             idproject_employee,
             ideor_employee,
             employee_name,
                                             email,
                                             phone1,
                                             phone2,
             ssn,
             ssn_masked,
             employee_number,
             emp_address,
             agent_name,
             agent_address,
             corp_name,
             fed_id,
             corp_address,
             employee_type,
             filing_status,
             num_allowances,
             additional_wh,
             is_fwt_exempt,
             exempt_expiry,
             res_state,
             pay_frequency,
             res_statetaxfiling,
             other_statetaxfiling,
             sui_state,
             idinvoice_group,
             invoice_num,
             client_prod_job_num_id,
             prod_job_num,
             prod_job_desc,
             work_start_date,
             work_end_date,
             tx_type,
             union_id,
             work_state,
             loc_code,
             loc_name,
             loc_state,
             contract_type,
             contract_name,
             wcomp_type_code,
             sort_order,
             occ_code,
             occ_description,
             ac_ln1,
             ac_ln2,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             tk6_val,
             tk7_val,
             tk8_val,
             tk9_val,
             tk10_val,
             cost_code_hdr,
             cost_code,
             payment_type,
             SUM(pay_units) AS pay_units,
             calc_rate,
             SUM(pay_amount) AS pay_amount,
             -SUM(taxable_pay_amount) AS taxable_pay_amount,
             -SUM(non_taxable_pay_amount) AS non_taxable_pay_amount,
             SUM(pension_hours) AS pension_hours,
             rate_units,
             is_hide_rate,
             SUM(vac_hol_paid) AS vac_hol_paid,
             SUM(holiday_accrued) AS holiday_accrued,
                                             isinfoonly,
                                             paytypecode,
             is_billable_deduction,
             is_cpjn_report,
             is_print_ln1,
             is_print_ln2,
             is_dd,
             is_paper_less,
             username,
             hour_units,
             sort_by_aggregate,
             start_of_week,
             @V_Print_Params AS Params,
             iif(@P_Report_Id = 1, @V_Errors_Count, 0) AS errors_count,
                                             Is_Multiple_Jobs,
                                             Dependent_Amounts,
                                             Other_Income,
                                             Deductions,
                                             Is_Current_W4_Federal,
                                             Client_Employee_Alternate_Id,
                                             Check_Print_Date,
                                             isConsolidatedInvoice

     FROM   #tmp_pre_results
      GROUP  BY
        eor_name,
        logo_path,
        process_center_name,
        addr_line_1,
        addr_line_2,
        addr_city,
        addr_state,
        addr_zip,
        addr_country,
        phone,
        client_name,
        am_customer_num,
        client_type,
        proj_name,
        project_id,
        job_number,
        description,
                              isinfoonly,
                              paytypecode,
        am_job_num,
        aggregate_by,
        aggregate_by_header,
        batches,
        batch_notes,
        pay_date,
        idproject_employee,
        ideor_employee,
        employee_name,
                              email,
                              phone1,
                              phone2,
        ssn,
        ssn_masked,
        employee_number,
        emp_address,
        agent_name,
        agent_address,
        corp_name,
        fed_id,
        corp_address,
        employee_type,
        filing_status,
        num_allowances,
        additional_wh,
        is_fwt_exempt,
        exempt_expiry,
        res_state,
        pay_frequency,
        res_statetaxfiling,
        other_statetaxfiling,
        sui_state,
        idinvoice_group,
        invoice_num,
        client_prod_job_num_id,
        prod_job_num,
        prod_job_desc,
        work_start_date,
        work_end_date,
        tx_type,
        union_id,
        work_state,
        loc_code,
        loc_name,
        loc_state,
        contract_type,
        contract_name,
        wcomp_type_code,
        sort_order,
        occ_code,
        occ_description,
        ac_ln1,
        ac_ln2,
        tk1_val,
        tk2_val,
        tk3_val,
        tk4_val,
        tk5_val,
        tk6_val,
        tk7_val,
        tk8_val,
        tk9_val,
        tk10_val,
        cost_code_hdr,
        cost_code,
        payment_type,
        calc_rate,
        rate_units,
        is_hide_rate,
        is_billable_deduction,
        is_cpjn_report,
        is_print_ln1,
        is_print_ln2,
        is_dd,
        is_paper_less,
        username,
        hour_units,
        sort_by_aggregate,
        start_of_week,
        dr,
        dup_tc,
                              Is_Multiple_Jobs,
                              Dependent_Amounts,
                              Other_Income,
                              Deductions,
                              Is_Current_W4_Federal,
                              Client_Employee_Alternate_Id,
                              Check_Print_Date,
                              isConsolidatedInvoice
      ORDER  By
        sort_by_aggregate,
        employee_name,
        ssn,
        fed_id,
        start_of_week,
        aggregate_by,
        tx_type,
        work_start_date,
        sort_order,
        payment_type,
        iif(@P_Report_Id = 1, loc_code, NULL);
                              END;
      IF OBJECT_ID('tempdb..#BEAKeys') IS NOT NULL
        DROP TABLE #beakeys;

      IF OBJECT_ID('tempdb..#BEATx') IS NOT NULL
        DROP TABLE #beatx;

      IF OBJECT_ID('tempdb..#BEATxGarTrust') IS NOT NULL
        DROP TABLE #beatxgartrust;

      IF OBJECT_ID('tempdb..#BEAHol') IS NOT NULL
        DROP TABLE #beahol;

      IF OBJECT_ID('tempdb..#beavac') IS NOT NULL
        DROP TABLE #beavac;

      IF OBJECT_ID('tempdb..#BEAAgg') IS NOT NULL
        DROP TABLE #beaagg;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#beatxtemp') IS NOT NULL
        DROP TABLE #beatxtemp

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_gross_occ') IS NOT NULL
        DROP TABLE #tmp_gross_occ

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results
  END;
GO
