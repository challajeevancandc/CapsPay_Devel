SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_register] @P_Office                 VARCHAR(45),
                                        @P_Client_Id              VARCHAR(MAX),
                                        @P_Project_Id             VARCHAR(MAX),
                                        @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                        @P_Invoice_Group_From     BIGINT,
                                        @P_Invoice_Group_To       BIGINT,
                                        @P_Invoice_From           BIGINT,
                                        @P_Invoice_To             BIGINT,
                                        @P_Batch_From             BIGINT,
                                        @P_Batch_To               BIGINT,
                                        @P_Ssn_From               VARCHAR(10),
                                        @P_Ssn_To                 VARCHAR(10),
                                        @P_Invoice_Date_From      DATE,
                                        @P_Invoice_Date_To        DATE,
                                        @P_Work_Date_From         DATE,
                                        @P_Work_Date_To           DATE,
                                        @P_Check_Date_From        DATE,
                                        @P_Check_Date_To          DATE,
                                        @P_Aggregate_By           VARCHAR(50),
                                        @P_Order_By               VARCHAR(50),
                                        @P_Eor                    TINYINT,
                                        @P_User_Id                INT,
                                        @P_Is_Gtn_Process         BIT,
										@P_Union_Local_Id         VARCHAR(MAX),
										@P_Contract_Id			  VARCHAR(MAX)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
      DECLARE @V_User_Name VARCHAR(250)
      DECLARE @V_Eor VARCHAR(45)
      DECLARE @V_Pay_Sheets INT
      DECLARE @V_Min_Work_Date DATE
      DECLARE @V_Max_Work_Date DATE
      DECLARE @V_Date_Diff INT
      DECLARE @I INT=0
      DECLARE @J INT=0
      DECLARE @Sql NVARCHAR(MAX);

      IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = NULL
            SET @P_Invoice_Group_From = NULL
            SET @P_Invoice_Group_To = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = 58808
            SET @P_Batch_To = 58808
            SET @P_Ssn_From = NULL
            SET @P_Ssn_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Aggregate_By = 'Invoice'
            SET @P_Order_By = 'Check'
            SET @P_Eor = '1'
            SET @P_User_Id = 1799
        END

      --  temp tables and variables
      IF ISNULL(@P_Client_Prod_Job_Num_Id, '') != ''
        SET @P_Aggregate_By = 'CPJN'

      IF ISNULL(@P_Aggregate_By, '') = ''
        SET @P_Aggregate_By = 'Invoice'

      SET @V_User_Name = (SELECT CONCAT(ISNULL(Usr.first_name, ''), ' ', ISNULL(Usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  Usr.security_user_id = @P_User_Id)
      SET @V_Eor = (SELECT corp_name
                    FROM   Capspay.Aa_Eor
                    WHERE  eor_id = @P_Eor
                           AND is_deleted = 0)

      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_IWR_Keys') IS NOT NULL
        DROP TABLE #tmp_iwr_keys

      IF OBJECT_ID('tempdb..#tmp_IWR_Tx') IS NOT NULL
        DROP TABLE #tmp_iwr_tx

      IF OBJECT_ID('tempdb..#tmp_IWRC_Tab') IS NOT NULL
        DROP TABLE #tmp_iwrc_tab

      IF OBJECT_ID('tempdb..#tmp_IWR_Register') IS NOT NULL
        DROP TABLE #tmp_iwr_register

      IF OBJECT_ID('tempdb..#tmp_IWR_Payments') IS NOT NULL
        DROP TABLE #tmp_iwr_payments

      IF OBJECT_ID('tempdb..#tmp_Chk_Seq') IS NOT NULL
        DROP TABLE #tmp_chk_seq

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_check_dd_amount') IS NOT NULL
        DROP TABLE #tmp_check_dd_amount

      IF OBJECT_ID('tempdb..#tmp_concated_fields') IS NOT NULL
        DROP TABLE #tmp_concated_fields

      IF OBJECT_ID('tempdb..#tmp_ps_work_dates') IS NOT NULL
        DROP TABLE #tmp_ps_work_dates

      IF OBJECT_ID('tempdb..#tmp_tcg_work_date_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_tcg_work_date_pay_sheets

      IF OBJECT_ID('tempdb..#tmp_tcg_cpjn_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_tcg_cpjn_pay_sheets

      IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_pay_sheets

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#tmp_pay_sheet_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_emp_work_dates

      IF OBJECT_ID('tempdb..#generic_dates_stuff1') IS NOT NULL
        DROP TABLE #generic_dates_stuff1

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff
	  
	  IF OBJECT_ID('tempdb..#generic_dates_stuff_11') IS NOT NULL
        DROP TABLE #generic_dates_stuff_11

	  IF OBJECT_ID('tempdb..#generic_dates_stuff_22') IS NOT NULL
        DROP TABLE #generic_dates_stuff_22

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
		DROP TABLE #tmp_union_local_id;

	  IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
		DROP TABLE #tmp_contract_id;

      CREATE TABLE #tmp_iwrc_tab
        (
           table_id               BIGINT IDENTITY,
           pay_sheet_id           BIGINT NOT NULL,
           is_negative            SMALLINT,
           client_prod_job_num_id BIGINT,
           rownum                 BIGINT,
           pay_type_order         VARCHAR(10),
           pay_type_code          VARCHAR(150),
           work_state             VARCHAR(20),
           pay_units              DECIMAL(18, 4),
           pay_rate               DECIMAL(18, 4),
           pay_gross              DECIMAL(18, 2),
           pay_taxable_gross      DECIMAL(18, 2),
           pay_nontaxable_gross   DECIMAL(18, 2),
           pay_taxable_units      DECIMAL(18, 2),
           pay_nontaxable_units   DECIMAL(18, 2),
           ded_type_code          VARCHAR(150),
           ded_units              DECIMAL(18, 4),
           ded_rate               DECIMAL(18, 4),
           ded_gross              DECIMAL(18, 2),
           PRIMARY KEY(table_id)
        )

      --CREATE INDEX Ix_tmp_iwrc_tab_pay_sheet_id
      --  ON #tmp_iwrc_tab(pay_sheet_id)

      --CREATE INDEX Ix_tmp_iwrc_tab_pay_sheet_id_rownum
      --  ON #tmp_iwrc_tab(pay_sheet_id, rownum)

      CREATE TABLE #tmp_iwr_tx
        (
           table_id               BIGINT IDENTITY,
           pay_sheet_id           BIGINT,
           is_negative            SMALLINT,
           zero_net               SMALLINT,
           client_prod_job_num_id BIGINT,
           tx_type                VARCHAR(10),
           rownum                 BIGINT NULL,
           pay_type_code          VARCHAR(150),
           work_state             VARCHAR(20),
           pay_units              DECIMAL(18, 4),
           pay_rate               DECIMAL(18, 4),
           sort_order             VARCHAR(20),--BIGINT,
           pay_gross              DECIMAL(18, 2),
           pay_taxable_gross      DECIMAL(18, 2),
           pay_nontaxable_gross   DECIMAL(18, 2),
           pay_taxable_units      DECIMAL(18, 2),
           pay_nontaxable_units   DECIMAL(18, 2),
           PRIMARY KEY(table_id)
        )

      --CREATE INDEX Ix_tmp_iwr_tx_pay_sheet_id
      --  ON #tmp_iwr_tx(pay_sheet_id)

      --CREATE INDEX Ix_tmp_iwr_tx_pay_sheet_id_rownum_tx_type
      --  ON #tmp_iwr_tx(pay_sheet_id, rownum, tx_type)

      CREATE TABLE #tmp_iwr_keys
        (
           table_id               BIGINT IDENTITY,
           pay_sheet_id           BIGINT,
           client_prod_job_num_id BIGINT,
           eor_employee_id        BIGINT,
           as_of_date             DATETIME,
           is_corp                SMALLINT,
		   timecard_header_id     BIGINT,
           PRIMARY KEY(table_id)
        )

      --CREATE INDEX Ix_tmp_iwr_keys_pay_sheet_id
      --  ON #tmp_iwr_keys(pay_sheet_id)
      --  INCLUDE (Is_corp, Eor_employee_id, Client_prod_job_num_id)

      CREATE TABLE #tmp_chk_seq
        (
           pay_sheet_id  BIGINT,
           ps_payment_id BIGINT,
           PRIMARY KEY(pay_sheet_id)
        )

      --CREATE INDEX Ix_tmp_chk_seq_pay_sheet_id_payment
      --  ON #tmp_chk_seq(pay_sheet_id, ps_payment_id)

      CREATE TABLE #tmp_iwr_register
        (
           pay_sheet_id           BIGINT DEFAULT '0' NOT NULL,
           process_center_name    VARCHAR(45) NOT NULL,
           addr_line_1            VARCHAR(45) DEFAULT '' NOT NULL,
           addr_line_2            VARCHAR(45) DEFAULT '' NOT NULL,
           addr_city              VARCHAR(45) DEFAULT '' NOT NULL,
           addr_state             VARCHAR(15) DEFAULT '' NOT NULL,
           addr_zip               VARCHAR(10) DEFAULT '' NOT NULL,
           addr_country           VARCHAR(25) DEFAULT '' NOT NULL,
           phone                  VARCHAR(20) DEFAULT '' NOT NULL,
           am_customer_num        VARCHAR(15) DEFAULT NULL,
           client_id              BIGINT DEFAULT '0' NOT NULL,
           client_name            VARCHAR(4000),
           client_type            VARCHAR(4000),
           proj_name              VARCHAR(4000),
           job_number             VARCHAR(4000),
           project_id             BIGINT DEFAULT NULL,
           project_employee_id    BIGINT DEFAULT NULL,
           eor_employee_id        BIGINT NOT NULL,
           ssn                    VARCHAR(10) DEFAULT NULL,
           ssn_masked             VARCHAR(11) DEFAULT NULL,
           payee                  VARCHAR(95) DEFAULT '' NOT NULL,
           emp_address            VARCHAR(171) DEFAULT NULL,
           agent_name             VARCHAR(40),
           agent_address          VARCHAR(157) DEFAULT NULL,
           corp_name              VARCHAR(45) DEFAULT NULL,
           fed_id                 VARCHAR(11) DEFAULT NULL,
           corp_address           VARCHAR(192) DEFAULT NULL,
           is_corp                INT DEFAULT NULL,
           employee_type          VARCHAR(200),
           res_state              VARCHAR(2) DEFAULT NULL,
           filing_status          VARCHAR(255),
           num_allowances         SMALLINT DEFAULT '0',
           res_statetaxfiling     VARCHAR(MAX),
           other_statetaxfiling   VARCHAR(MAX),
           pay_date               DATE DEFAULT NULL,
			check_date             DATE DEFAULT NULL,
           invoice_group_id       BIGINT DEFAULT '0' NOT NULL,
           client_prod_job_num_id INT NULL,
           prod_job_num           VARCHAR(15) DEFAULT '' NOT NULL,
           prod_job_desc          VARCHAR(60) DEFAULT '' NOT NULL,
           invoices               VARCHAR(2000),
           batches                VARCHAR(2000),
           occ_description        VARCHAR(2000),
           pay_frequency          VARCHAR(2) DEFAULT NULL,
           unionlocal             VARCHAR(2000),
           work_states            VARCHAR(2000),
           min_work_date          DATE,
           max_work_date          DATE,
           --work_days              VARCHAR(2000),
           ps_payment_id          BIGINT DEFAULT NULL,
           payment_type           VARCHAR(1) DEFAULT NULL,
           check_number           VARCHAR(40) DEFAULT NULL,
           check_status           VARCHAR(1) DEFAULT NULL,
           check_amount           DECIMAL(38, 2) DEFAULT NULL,
           dd_amount              DECIMAL(38, 2) DEFAULT NULL,
           aggregate_by           VARCHAR(75) DEFAULT NULL,
           aggregate_by_header    VARCHAR(75) DEFAULT NULL,
           order_by_1             VARCHAR(115) DEFAULT NULL,
           order_by_2             VARCHAR(115) DEFAULT NULL,
           eor_name               VARCHAR(45) DEFAULT NULL,
           logo_path              VARCHAR(8000) DEFAULT '' NOT NULL,
           username               VARCHAR(50)
        --    PRIMARY KEY (pay_sheet_id),
        )

      --CREATE INDEX Ix_tmp_iwr_register_pay_sheet_id
      --  ON #tmp_iwr_register(pay_sheet_id)
      --  INCLUDE (Ps_payment_id, Check_number)

      CREATE TABLE #tmp_gross_lines
        (
           table_id               INT IDENTITY PRIMARY KEY,
           timecard_header_id     BIGINT,
           eor_employee_id        INT,
           client_prod_job_num_id INT,
           work_start_date        DATE,
           work_state             VARCHAR(20),
           pay_units              DECIMAL(9, 2),
           pay_amount             DECIMAL(20, 6),
           pay_type_id            INT,
           is_taxable             BIT,
           pay_sheet_id           INT,
           location_id            INT,
           occ_description        VARCHAR(255),
           calc_rate              DECIMAL(16, 6),
           work_end_date          DATE,
           union_local_id         INT,
           union_description      VARCHAR(255),
           loc_code               VARCHAR(15),
           client_name            VARCHAR(100),
           proj_name              VARCHAR(45),
           job_number             VARCHAR(20),
           contract_type          VARCHAR(30),
           invoice_num            BIGINT,
           batch_id               BIGINT,
           client_id              BIGINT
        )

      --CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
      --  ON #tmp_gross_lines(pay_sheet_id)

      CREATE TABLE #tmp_tcg_work_date_pay_sheets
        (
           pay_sheet_id INT
        )

      --CREATE INDEX Ix_#tmp_tcg_work_date_pay_sheets_pay_sheet_id
      --  ON #tmp_tcg_work_date_pay_sheets(pay_sheet_id)

      CREATE TABLE #tmp_tcg_cpjn_pay_sheets
        (
           pay_sheet_id INT
        )

      --CREATE INDEX Ix_#tmp_tcg_cpjn_pay_sheets_pay_sheet_id
      --  ON #tmp_tcg_cpjn_pay_sheets(pay_sheet_id)

      CREATE TABLE #tmp_pay_sheets
        (
           pay_sheet_id INT
        )

      --CREATE INDEX Ix_#tmp_pay_sheets_pay_sheet_id
      --  ON #tmp_pay_sheets(pay_sheet_id)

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

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )

      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        );
      
      SET @Sql = 'INSERT INTO #tmp_union_local_id Select '
                 + Replace( @P_Union_Local_Id, ',', ' UNION ALL Select ' );
      
      EXEC Sp_executesql
        @Sql;
      
      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );
      
      SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                 + Replace(@P_Contract_Id, ',', ' UNION ALL Select ');
      
      EXEC Sp_executesql
        @Sql; 

      IF (@P_Is_Gtn_Process = 1)
        BEGIN
            --Gross
            INSERT INTO #tmp_gross_lines
            --SELECT *
            --FROM   (
				   SELECT     tcg.timecard_header_id,
                               ps.eor_employee_id,
                               COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                               tcg.work_start_date,
                               tcg.work_state,
                               tcg.g_hours AS pay_units,
                               tcg.g_gross AS pay_amount,
                               tcg.pay_type_id,
                               tcg.is_taxable,
                               ps.pay_sheet_id,
                               loc.location_id,
                               sched_occ.description AS occ_desc,
                               tcg.g_calc_pay_rate AS calc_rate,
                               tcg.work_end_date,
                               tcg.union_local_id,
                               un_local.[description] AS union_description,
                               loc.loc_code,
                               cl.client_name,
                               cp.proj_name,
                               cp.job_number,
                               cont_type.contract_type,
                               inv.invoice_num,
                               tch.batch_id,
                               cl.client_id
                    FROM       CapsPay.Tc_Timecard_Gross tcg
                    JOIN       CapsPay.Tc_Timecard_Header tch (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id
                                                                          AND tch.is_deleted = 0
                    JOIN       CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                              AND tcd.timecard_day_id = tcg.timecard_day_id
                                                              AND tcd.is_deleted = 0
                    JOIN       CapsPay.Ps_Pay_Sheet ps (NOLOCK) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                    JOIN       CapsPay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                               AND pb.is_deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv (NOLOCK) ON inv.invoice_id = pb.invoice_id
                                                                  AND inv.is_deleted = 0
                    INNER JOIN CapsPay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                                     AND occ.is_deleted = 0
                    INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                                AND proj_loc.is_deleted = 0
                    INNER JOIN Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                   AND loc.is_deleted = 0
                    INNER JOIN CapsPay.Ax_Union_Local un_local ON un_local.union_local_id = tcg.union_local_id
                                                                  AND un_local.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                        AND cp.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = cp.client_id
                                                       AND cl.is_deleted = 0
                    LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cp.contract_type_id
                                                                     AND cont_type.is_deleted = 0
                    WHERE      ps.invoice_group_id = @P_Invoice_Group_From
                               AND tcg.is_deleted = 0
                   -- UNION ALL
                    INSERT INTO #tmp_gross_lines
					SELECT     tce.timecard_header_id,
                               ps.eor_employee_id,
                               COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                               tce.expense_date,
                               tce.work_state,
                               tce.expense_quantity AS pay_units,
                               tce.expense_amount AS pay_amount,
                               tce.pay_type_id,
                               tce.is_taxable,
                               ps.pay_sheet_id,
                               loc.location_id,
                               sched_occ.description AS occ_desc,
                               tce.expense_rate AS calc_rate,
                               tce.expense_date,
                               tch.union_local_id,
                               un_local.[description] AS union_description,
                               loc.loc_code,
                               cl.client_name,
                               cp.proj_name,
                               cp.job_number,
                               cont_type.contract_type,
                               inv.invoice_num,
                               tch.batch_id,
                               cl.client_id
                    FROM       CapsPay.Tc_Expense tce
                    JOIN       CapsPay.Tc_Timecard_Header tch (NOLOCK) ON tch.timecard_header_id = tce.timecard_header_id
                                                                          AND tch.is_deleted = 0
                    JOIN       CapsPay.Ps_Pay_Sheet ps (NOLOCK) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                    JOIN       CapsPay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                               AND pb.is_deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv (NOLOCK) ON inv.invoice_id = pb.invoice_id
                                                                  AND inv.is_deleted = 0
                    INNER JOIN CapsPay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = tch.occupation_id
                                                                     AND occ.is_deleted = 0
                    INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                    LEFT JOIN  Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                                AND proj_loc.is_deleted = 0
                    INNER JOIN Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                   AND loc.is_deleted = 0
                    INNER JOIN CapsPay.Ax_Union_Local un_local ON un_local.union_local_id = tch.union_local_id
                                                                  AND un_local.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                        AND cp.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = cp.client_id
                                                       AND cl.is_deleted = 0
                    LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cp.contract_type_id
                                                                     AND cont_type.is_deleted = 0
                    WHERE      ps.invoice_group_id = @P_Invoice_Group_From
                               AND tce.is_deleted = 0
                               AND ISNULL(tch.timecard_type_id, 0) != 5
                   -- UNION ALL
				   INSERT INTO #tmp_gross_lines
                    SELECT     tco.timecard_header_id,
                               ps.eor_employee_id,
                               tch.client_prod_job_num_id,
                               tco.other_pay_date,
                               tco.work_state,
                               tco.other_pay_quantity AS pay_units,
                               tco.other_pay_total_gross AS pay_amount,
                               tco.pay_type_id,
                               tco.is_taxable,
                               ps.pay_sheet_id,
                               loc.location_id,
                               sched_occ.description AS occ_desc,
                               tco.other_pay_rate AS calc_rate,
                               tco.other_pay_date,
                               tch.union_local_id,
                               un_local.[description] AS union_description,
                               loc.loc_code,
                               cl.client_name,
                               cp.proj_name,
                               cp.job_number,
                               cont_type.contract_type,
                               inv.invoice_num,
                               tch.batch_id,
                               cl.client_id
                    FROM       CapsPay.Tc_Other_Pay tco
                    JOIN       CapsPay.Tc_Timecard_Header tch (NOLOCK) ON tch.timecard_header_id = tco.timecard_header_id
                                                                          AND tch.is_deleted = 0
                    JOIN       CapsPay.Ps_Pay_Sheet ps (NOLOCK) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                    JOIN       CapsPay.Pa_Batch pb (NOLOCK) ON pb.batch_id = tch.batch_id
                                                               AND pb.is_deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv (NOLOCK) ON inv.invoice_id = pb.invoice_id
                                                                  AND inv.is_deleted = 0
                    INNER JOIN CapsPay.Em_Occupation occ (NOLOCK) ON occ.occupation_id = tch.occupation_id
                                                                     AND occ.is_deleted = 0
                    INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ (NOLOCK) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                    LEFT JOIN  Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = tch.project_location_id
                                                                                AND proj_loc.is_deleted = 0
                    INNER JOIN Capspay.Su_Location loc (NOLOCK) ON loc.location_id = proj_loc.location_id
                                                                   AND loc.is_deleted = 0
                    INNER JOIN CapsPay.Ax_Union_Local un_local ON un_local.union_local_id = tch.union_local_id
                                                                  AND un_local.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                        AND cp.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = cp.client_id
                                                       AND cl.is_deleted = 0
                    LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cp.contract_type_id
                                                                     AND cont_type.is_deleted = 0
                    WHERE      ps.invoice_group_id = @P_Invoice_Group_From
                               AND tco.is_deleted = 0
                               AND ISNULL(tch.timecard_type_id, 0) != 5
							   --) AS tmp_tcg
        END
      ELSE IF (@P_Is_Gtn_Process = 0)
        BEGIN
            --pay sheets for given parameters
            INSERT INTO #tmp_pay_sheets
            SELECT DISTINCT
                   pay_sheet_id
            FROM   (SELECT     Ps.pay_sheet_id
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Ig.invoice_group_id
                                                          AND Ig.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                          AND Proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                       AND Cl.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office ofc ON Pb.office_id = Ofc.office_id
                                                        AND Ofc.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                 AND Tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                AND Tcg.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(Tcg.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE      Ig.eor_id = @P_Eor
                               AND (@P_Invoice_Group_From IS NULL
                                     OR (Ig.invoice_group_id >= @P_Invoice_Group_From
                                         AND Ig.invoice_group_id <= @P_Invoice_Group_To))
                               AND (@P_Invoice_From IS NULL
                                     OR (Inv.invoice_num >= @P_Invoice_From
                                         AND Inv.invoice_num <= @P_Invoice_To))
                               AND (@P_Batch_From IS NULL
                                     OR (Pb.batch_id >= @P_Batch_From
                                         AND Pb.batch_id <= @P_Batch_To))
                               AND (@P_Ssn_From IS NULL
                                     OR (Ps.ssn >= @P_Ssn_From
                                         AND Ps.ssn <= @P_Ssn_To))
                               AND (@P_Office IS NULL
                                     OR (Ofc.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (Cl.client_id IN (SELECT *
                                                          FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (Ig.pay_date >= @P_Invoice_Date_From
                                         AND Ig.pay_date <= @P_Invoice_Date_To))
                               AND (@P_Work_Date_From IS NULL
                                     OR (Tcg.work_start_date >= @P_Work_Date_From
                                         AND Tcg.work_start_date <= @P_Work_Date_To))
                               AND (@P_Client_Prod_Job_Num_Id IS NULL
                                     OR Cpjn.prod_job_num IN (SELECT *
                                                              FROM   #tmp_client_prod_job_num_id))
                               AND (@P_Check_Date_From IS NULL
                                     OR (Ps.pay_date >= @P_Check_Date_From
                                         AND Ps.pay_date <= @P_Check_Date_To))
                               AND (Ig.is_sent_to_accounting = 1
                                     OR ((@P_Invoice_Group_From IS NOT NULL
                                          AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                          OR (@P_Invoice_From IS NOT NULL
                                              AND @P_Invoice_From = @P_Invoice_To)
                                          OR (@P_Batch_From IS NOT NULL
                                              AND @P_Batch_From = @P_Batch_To)))
                               AND Ig.is_deleted = 0
							   AND (@P_Union_Local_Id IS NULL
                                OR (tcg.Union_Local_Id IN (SELECT union_local_id
                                                            FROM   #tmp_union_local_id)))
							  AND (@P_Contract_Id IS NULL
                                OR (tcg.Contract_Id IN (SELECT contract_id
                                                            FROM   #tmp_contract_id)))
                    UNION ALL
                    SELECT     Ps.pay_sheet_id
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Ig.invoice_group_id
                                                          AND Ig.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                          AND Proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                       AND Cl.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office ofc ON Pb.office_id = Ofc.office_id
                                                        AND Ofc.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                 AND Tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Expense tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcg.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(Tcg.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE      Ig.eor_id = @P_Eor
                               AND (@P_Invoice_Group_From IS NULL
                                     OR (Ig.invoice_group_id >= @P_Invoice_Group_From
                                         AND Ig.invoice_group_id <= @P_Invoice_Group_To))
                               AND (@P_Invoice_From IS NULL
                                     OR (Inv.invoice_num >= @P_Invoice_From
                                         AND Inv.invoice_num <= @P_Invoice_To))
                               AND (@P_Batch_From IS NULL
                                     OR (Pb.batch_id >= @P_Batch_From
                                         AND Pb.batch_id <= @P_Batch_To))
                               AND (@P_Ssn_From IS NULL
                                     OR (Ps.ssn >= @P_Ssn_From
                                         AND Ps.ssn <= @P_Ssn_To))
                               AND (@P_Office IS NULL
                                     OR (Ofc.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (Cl.client_id IN (SELECT *
                                                          FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (Ig.pay_date >= @P_Invoice_Date_From
                                         AND Ig.pay_date <= @P_Invoice_Date_To))
                               AND (@P_Work_Date_From IS NULL
                                     OR (Tcg.expense_date >= @P_Work_Date_From
                                         AND Tcg.expense_date <= @P_Work_Date_To))
                               AND (@P_Client_Prod_Job_Num_Id IS NULL
                                     OR Cpjn.prod_job_num IN (SELECT *
                                                              FROM   #tmp_client_prod_job_num_id))
                               AND (@P_Check_Date_From IS NULL
                                     OR (Ps.pay_date >= @P_Check_Date_From
                                         AND Ps.pay_date <= @P_Check_Date_To))
                               AND (Ig.is_sent_to_accounting = 1
                                     OR ((@P_Invoice_Group_From IS NOT NULL
                                          AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                          OR (@P_Invoice_From IS NOT NULL
                                              AND @P_Invoice_From = @P_Invoice_To)
                                          OR (@P_Batch_From IS NOT NULL
                                              AND @P_Batch_From = @P_Batch_To)))
                               AND Ig.is_deleted = 0
							   AND (@P_Union_Local_Id IS NULL
                                OR (tch.Union_Local_Id IN (SELECT union_local_id
                                                            FROM   #tmp_union_local_id)))
							  AND (@P_Contract_Id IS NULL
                                OR (tch.Contract_Id IN (SELECT contract_id
                                                            FROM   #tmp_contract_id)))
                    UNION ALL
                    SELECT     Ps.pay_sheet_id
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Ig.invoice_group_id
                                                          AND Ig.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                          AND Proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                       AND Cl.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office ofc ON Pb.office_id = Ofc.office_id
                                                        AND Ofc.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                 AND Tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Other_Pay tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                           AND Tcg.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(tch.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE      Ig.eor_id = @P_Eor
                               AND (@P_Invoice_Group_From IS NULL
                                     OR (Ig.invoice_group_id >= @P_Invoice_Group_From
                                         AND Ig.invoice_group_id <= @P_Invoice_Group_To))
                               AND (@P_Invoice_From IS NULL
                                     OR (Inv.invoice_num >= @P_Invoice_From
                                         AND Inv.invoice_num <= @P_Invoice_To))
                               AND (@P_Batch_From IS NULL
                                     OR (Pb.batch_id >= @P_Batch_From
                                         AND Pb.batch_id <= @P_Batch_To))
                               AND (@P_Ssn_From IS NULL
                                     OR (Ps.ssn >= @P_Ssn_From
                                         AND Ps.ssn <= @P_Ssn_To))
                               AND (@P_Office IS NULL
                                     OR (Ofc.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (Cl.client_id IN (SELECT *
                                                          FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (Ig.pay_date >= @P_Invoice_Date_From
                                         AND Ig.pay_date <= @P_Invoice_Date_To))
                               AND (@P_Work_Date_From IS NULL
                                     OR (Tcg.other_pay_date >= @P_Work_Date_From
                                         AND Tcg.other_pay_date <= @P_Work_Date_To))
                               AND (@P_Client_Prod_Job_Num_Id IS NULL
                                     OR Cpjn.prod_job_num IN (SELECT *
                                                              FROM   #tmp_client_prod_job_num_id))
                               AND (@P_Check_Date_From IS NULL
                                     OR (Ps.pay_date >= @P_Check_Date_From
                                         AND Ps.pay_date <= @P_Check_Date_To))
                               AND (Ig.is_sent_to_accounting = 1
                                     OR ((@P_Invoice_Group_From IS NOT NULL
                                          AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                          OR (@P_Invoice_From IS NOT NULL
                                              AND @P_Invoice_From = @P_Invoice_To)
                                          OR (@P_Batch_From IS NOT NULL
                                              AND @P_Batch_From = @P_Batch_To)))
                               AND Ig.is_deleted = 0
							    AND (@P_Union_Local_Id IS NULL
                                OR (tch.Union_Local_Id IN (SELECT union_local_id
                                                            FROM   #tmp_union_local_id)))
							  AND (@P_Contract_Id IS NULL
                                OR (tch.Contract_Id IN (SELECT contract_id
                                                            FROM   #tmp_contract_id)))
							   ) AS a
							  

            --Gross
            INSERT INTO #tmp_gross_lines
            --SELECT *
            --FROM   (
					SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    ISNULL(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                                    Tcg.work_state,
                                    Tcg.g_hours AS Pay_units,
                                    Tcg.g_gross AS Pay_amount,
                                    Tcg.pay_type_id,
                                    Tcg.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tcg.g_calc_pay_rate AS Calc_rate,
                                    ISNULL(Tcg.work_end_date, Tcd.g_date) AS Work_end_date,
                                    Un_local.union_local_id,
                                    Un_local.[description] AS Union_description,
                                    Loc.loc_code,
                                    Cl.client_name,
                                    Proj.proj_name,
                                    Proj.job_number,
                                    Cont_type.contract_type,
                                    Inv.invoice_num,
                                    Pb.batch_id,
                                    Cl.client_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmp_pay_sheets ON #tmp_Pay_Sheets.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcd.is_deleted = 0
                    INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                                     AND Tcg.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tcd.occupation_id, Tch.occupation_id)
                                                                 AND Occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                                 AND Sched.is_deleted = 0
                    LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = COALESCE(Tcg.project_location_id, Tcd.project_location_id, tch.project_location_id)
                                                                            AND Proj_loc.is_deleted = 0
                    LEFT JOIN       Capspay.Su_Location loc ON Loc.location_id = COALESCE(Proj_loc.location_id, tcg.location_id, Tcd.location_id)
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
					                AND (@P_Union_Local_Id IS NULL
										OR (tcg.Union_Local_Id IN (SELECT union_local_id
																FROM   #tmp_union_local_id)))
									AND (@P_Contract_Id IS NULL
										OR (tcg.Contract_Id IN (SELECT contract_id
																FROM   #tmp_contract_id)))
                   -- UNION ALL
                    --Hour card expenses with no timecard day
					INSERT INTO #tmp_gross_lines
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tcg.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    Tcg.work_start_date AS Work_start_date,
                                    Tcg.work_state,
                                    Tcg.g_hours AS Pay_units,
                                    Tcg.g_gross AS Pay_amount,
                                    Tcg.pay_type_id,
                                    Tcg.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tcg.g_calc_pay_rate AS Calc_rate,
                                    Tcg.work_end_date AS Work_end_date,
                                    Un_local.union_local_id,
                                    Un_local.[description] AS Union_description,
                                    Loc.loc_code,
                                    Cl.client_name,
                                    Proj.proj_name,
                                    Proj.job_number,
                                    Cont_type.contract_type,
                                    Inv.invoice_num,
                                    Pb.batch_id,
                                    Cl.client_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmp_pay_sheets ON #tmp_Pay_Sheets.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcg.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tch.occupation_id)
                                                                 AND Occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                                 AND Sched.is_deleted = 0
                    LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = ISNULL(Tcg.project_location_id, tch.project_location_id)
                                                                            AND Proj_loc.is_deleted = 0
                    LEFT JOIN       Capspay.Su_Location loc ON Loc.location_id = ISNULL(Proj_loc.location_id, tcg.location_id)
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND Tcg.timecard_day_id IS NULL
									AND (@P_Union_Local_Id IS NULL
										OR (tcg.Union_Local_Id IN (SELECT union_local_id
																FROM   #tmp_union_local_id)))
									AND (@P_Contract_Id IS NULL
										OR (tcg.Contract_Id IN (SELECT contract_id
																FROM   #tmp_contract_id)))
                    --Expenses
                    --UNION ALL
					INSERT INTO #tmp_gross_lines
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tce.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    Tce.expense_date AS Work_start_date,
                                    Loc.loc_state AS Work_state,
                                    Tce.expense_quantity AS Pay_units,
                                    Tce.expense_amount AS Pay_amount,
                                    Tce.pay_type_id,
                                    Tce.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tce.expense_rate AS Pay_rate,
                                    Tce.expense_date AS Work_end_date,
                                    Un_local.union_local_id,
                                    Un_local.[description] AS Union_description,
                                    Loc.loc_code,
                                    Cl.client_name,
                                    Proj.proj_name,
                                    Proj.job_number,
                                    Cont_type.contract_type,
                                    Inv.invoice_num,
                                    Pb.batch_id,
                                    Cl.client_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmp_pay_sheets ON #tmp_Pay_Sheets.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                              AND Tce.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                                 AND occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                                 AND Sched.is_deleted = 0
                    LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = ISNULL(Tce.project_location_id, Tch.project_location_id)
                                                                            AND Proj_loc.is_deleted = 0
                    LEFT JOIN       Capspay.Su_Location loc ON Loc.location_id = COALESCE(Tce.location_id, Proj_loc.location_id, Tch.location_id)
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = tch.union_local_id
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND ISNULL(Tch.timecard_type_id, 0) != 5
									AND (@P_Union_Local_Id IS NULL
										OR (tch.Union_Local_Id IN (SELECT union_local_id
																FROM   #tmp_union_local_id)))
									AND (@P_Contract_Id IS NULL
										OR (tch.Contract_Id IN (SELECT contract_id
																FROM   #tmp_contract_id)))
                    --Other Pay
                    --UNION ALL
					INSERT INTO #tmp_gross_lines
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    Tch.client_prod_job_num_id AS Client_prod_job_num_id,
                                    Tco.other_pay_date AS Work_start_date,
                                    Loc.loc_state AS Work_state,
                                    Tco.other_pay_quantity AS Pay_units,
                                    Tco.other_pay_total_gross AS Pay_amount,
                                    Tco.pay_type_id,
                                    is_taxable AS Is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tco.other_pay_rate AS Pay_rate,
                                    Tco.other_pay_date AS Work_end_date,
                                    Un_local.union_local_id,
                                    Un_local.[description] AS Union_description,
                                    Loc.loc_code,
                                    Cl.client_name,
                                    Proj.proj_name,
                                    Proj.job_number,
                                    Cont_type.contract_type,
                                    Inv.invoice_num,
                                    Pb.batch_id,
                                    Cl.client_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmp_pay_sheets ON #tmp_Pay_Sheets.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                                AND Tco.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                                 AND occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                                 AND Sched.is_deleted = 0
                    LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = Tch.project_location_id
                                                                            AND Proj_loc.is_deleted = 0
                    LEFT JOIN       Capspay.Su_Location loc ON Loc.location_id = ISNULL(Proj_loc.location_id, tch.location_id)
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = tch.union_local_id
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND ISNULL(Tch.timecard_type_id, 0) != 5
									AND (@P_Union_Local_Id IS NULL
										OR (tch.Union_Local_Id IN (SELECT union_local_id
																FROM   #tmp_union_local_id)))
									AND (@P_Contract_Id IS NULL
										OR (tch.Contract_Id IN (SELECT contract_id
																FROM   #tmp_contract_id)))
									--) AS A
        END

      --  Grab the keys
      INSERT #tmp_iwr_keys
             (pay_sheet_id,
              client_prod_job_num_id,
              eor_employee_id,
              as_of_date,
              is_corp,
			  timecard_header_id)
      SELECT     DISTINCT
                 Ps.pay_sheet_id,
                 ISNULL(gl.client_prod_job_num_id, 0) AS Client_prod_job_num_id,
                 Ps.eor_employee_id AS Eor_employee_id,
                 COALESCE(Ig.finalized_date, CONCAT(Ig.pay_date, ' 23:59:59')) AS As_of_date,
                 CASE
                   WHEN Ps.eor_loan_out_corp_id IS NULL THEN
                     0
                   ELSE
                     1
                 END AS Is_corp,
				 gl.timecard_header_id
      FROM       (SELECT DISTINCT
                         pay_sheet_id,
						 timecard_header_id,
                         client_prod_job_num_id
                  FROM   #tmp_gross_lines) gl
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON gl.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0

      --  Transactions
      --  Earnings - gross pay
      INSERT INTO #tmp_iwr_tx
                  (pay_sheet_id,
                   is_negative,
                   tx_type,
                   pay_type_code,
                   work_state,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT          #tmp_Iwr_Keys.pay_sheet_id,
                      IIF(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment) AS Is_negative,
                      'PAY' AS Tx_type,
                      Pt.description AS Pay_type_code,
                      Loc.loc_code AS Work_state,
                      SUM(Tcg.pay_units) AS Pay_units,
                      Tcg.calc_rate AS Tx_rate,
                      MAX(Pt.sort_order) AS Sort_order,
                      SUM(Tcg.pay_amount) AS Pay_gross,
                      SUM(CASE
                            WHEN ISNULL(Tcg.is_taxable, 1) = 1 THEN
                              Tcg.pay_amount
                            ELSE
                              0
                          END) AS Pay_taxable_gross,
                      SUM(CASE
                            WHEN ISNULL(Tcg.is_taxable, 1) = 0 THEN
                              Tcg.pay_amount
                            ELSE
                              0
                          END) AS Pay_nontaxable_gross,
                      SUM(CASE
                            WHEN ISNULL(Tcg.is_taxable, 1) = 1 THEN
                              Tcg.pay_units
                            ELSE
                              0
                          END) AS Pay_taxable_units,
                      SUM(CASE
                            WHEN ISNULL(Tcg.is_taxable, 1) = 0 THEN
                              Tcg.pay_units
                            ELSE
                              0
                          END) AS Pay_nontaxable_units
      FROM            #tmp_iwr_keys
      INNER JOIN      #tmp_gross_lines tcg ON #tmp_Iwr_Keys.pay_sheet_id = Tcg.pay_sheet_id
		AND #tmp_iwr_keys.timecard_header_id=tcg.timecard_header_id
		AND ISNULL(#tmp_Iwr_Keys.client_prod_job_num_id, 0) = ISNULL(tcg.client_prod_job_num_id, 0)
		AND ISNULL(#tmp_Iwr_Keys.eor_employee_id, 0) = ISNULL(tcg.eor_employee_id, 0)
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tcg.timecard_header_id
                                                                    AND Tcha.is_deleted = 0
      LEFT JOIN       Capspay.Pr_Pay_Type pt ON Tcg.pay_type_id = Pt.pay_type_id
      LEFT JOIN       Capspay.Su_Location loc ON Tcg.location_id = Loc.location_id
      GROUP           BY
        #tmp_Iwr_Keys.pay_sheet_id,
        IIF(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment),
        Pt.description,
        Tcg.work_state,
        Loc.loc_code,
        Tcg.calc_rate
      ORDER           BY
        #tmp_Iwr_Keys.pay_sheet_id,
        sort_order,
        Pt.description,
        Tcg.work_state,
        is_negative DESC,
        tx_rate

      --  Deductions - employee tax
      INSERT INTO #tmp_iwr_tx
                  (pay_sheet_id,
                   is_negative,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT          #tmp_Iwr_Keys.pay_sheet_id,
                      ISNULL(IIF(Tcha_void.is_void_check > Tcha_void.is_negative_adjustment, Tcha_void.is_void_check, Tcha_void.is_negative_adjustment), 0) AS Is_negative,
                      'DED' AS Tx_type,
                      CONCAT(Tax_type.description, CASE
                                                     WHEN is_supplemental_pay = 1 THEN
                                                       ' (Sup)'
                                                     ELSE
                                                       ''
                                                   END) AS Pay_type_code,
                      0 AS Pay_units,
                      0 AS Pay_rate,
                      CONCAT(CASE
                               WHEN Tax_type.is_fed = 1 THEN
                                 'a'
                               WHEN Emp_tax.state = Empaddr.state THEN
                                 'b'
                               ELSE
                                 'c'
                             END, ISNULL(Tax_type.sort_order, '1')) AS Sort_order,
                      SUM(ISNULL(Emp_tax.amount, 0)) AS Pay_gross,
                      0 AS Taxable_gross,
                      0 AS Nontaxable_gross,
                      0 AS Taxable_units,
                      0 AS Nontaxable_units
      FROM            (SELECT DISTINCT
                              pay_sheet_id,
							  timecard_header_id
                       FROM   #tmp_iwr_keys) AS #tmp_iwr_keys
      INNER JOIN      Capspay.Ps_Pay_Sheet ps ON #tmp_Iwr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                                 AND Ps.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
		AND tch.Timecard_Header_Id = #tmp_iwr_keys.timecard_header_id
                                                        AND Tch.is_deleted = 0
      INNER JOIN      Capspay.Ps_Eor_Tax emp_tax ON Tch.timecard_header_id = Emp_tax.timecard_header_id
                                                    AND Emp_tax.is_employee_tax = 1
                                                    AND Emp_tax.is_deleted = 0
      INNER JOIN      Capspay.Pr_Tax_Type tax_type ON Emp_tax.tax_type_id = Tax_type.tax_type_id
      LEFT JOIN       Capspay.Tc_Timecard_Header tch_void ON Emp_tax.timecard_header_void_id = Tch_void.timecard_header_id
                                                             AND Tch_void.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha_void ON Tcha_void.timecard_header_id = Tch_void.timecard_header_id
                                                                         AND Tcha_void.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee_Address empAddr ON Ps.eor_employee_address_res_id = Empaddr.eor_employee_address_id
      GROUP           BY
        #tmp_Iwr_Keys.pay_sheet_id,
        ISNULL(IIF(Tcha_void.is_void_check > Tcha_void.is_negative_adjustment, Tcha_void.is_void_check, Tcha_void.is_negative_adjustment), 0),
        CONCAT(CASE
                 WHEN Tax_type.is_fed = 1 THEN
                   'a'
                 WHEN Emp_tax.state = Empaddr.state THEN
                   'b'
                 ELSE
                   'c'
               END, ISNULL(Tax_type.sort_order, '1')),
        CONCAT(Tax_type.description, CASE
                                       WHEN is_supplemental_pay = 1 THEN
                                         ' (Sup)'
                                       ELSE
                                         ''
                                     END)
      ORDER           BY
        #tmp_Iwr_Keys.pay_sheet_id,
        sort_order,
        is_negative DESC

      --  Deductions - regular
      INSERT INTO #tmp_iwr_tx
                  (pay_sheet_id,
                   is_negative,
                   tx_type,
                   zero_net,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT          #tmp_Iwr_Keys.pay_sheet_id,
                      ISNULL(IIF(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0) AS Is_negative,
                      'DED' AS Tx_type,
                      Ded.is_zero_net AS Zero_net,
                      Ded_type.description AS Payment_type,
                      0 AS Pay_units,
                      0 AS Pay_rate,
                      Ded.deduction_type_id AS Sort_order,
                      SUM(ISNULL(Ded.amount, 0)) AS Pay_gross,
                      0 AS Taxable_gross,
                      0 AS Nontaxable_gross,
                      0 AS Taxable_units,
                      0 AS Nontaxable_units
      FROM            (SELECT DISTINCT
                              pay_sheet_id,
							  timecard_header_id
                       FROM   #tmp_iwr_keys) AS #tmp_iwr_keys
      INNER JOIN      Capspay.Ps_Pay_Sheet ps ON #tmp_Iwr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                                 AND Ps.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
	  AND tch.Timecard_Header_Id = #tmp_iwr_keys.timecard_header_id
                                                        AND Tch.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                    AND Tcha.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Deduction ded ON Tch.timecard_header_id = Ded.timecard_header_id
                                                           AND Ded.is_not_taken = 0
                                                           AND Ded.is_deleted = 0
                                                           AND Ded.is_not_taken = 0
      INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON Ded.deduction_type_id = Ded_type.deduction_type_id
      GROUP           BY
        #tmp_Iwr_Keys.pay_sheet_id,
        ISNULL(IIF(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0),
        Ded.is_zero_net,
        Ded.deduction_type_id,
        Ded_type.description
      ORDER           BY
        #tmp_Iwr_Keys.pay_sheet_id,
        tx_type,
        sort_order,
        Ded_type.description,
        is_negative

      --  Deductions - garnishments
      INSERT INTO #tmp_iwr_tx
                  (pay_sheet_id,
                   is_negative,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     #tmp_Iwr_Keys.pay_sheet_id,
                 IIF(garn.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0) AS Is_negative,
                 'DED' AS Tx_type,
                 CONCAT(eo_garn.employee_ganishment_description, ISNULL(CONCAT(' - ', COALESCE(CASE
                                                                                                 WHEN Eo_garn.case_identifier = '' THEN
                                                                                                   NULL
                                                                                                 ELSE
                                                                                                   Eo_garn.case_identifier
                                                                                               END, CASE
                                                                                                      WHEN Eo_garn.order_identifier = '' THEN
                                                                                                        NULL
                                                                                                      ELSE
                                                                                                        Eo_garn.order_identifier
                                                                                                    END, CASE
                                                                                                           WHEN Eo_garn.identifier = '' THEN
                                                                                                             NULL
                                                                                                           ELSE
                                                                                                             Eo_garn.identifier
                                                                                                         END)), '')) AS Pay_type_code,
                 0 AS Pay_units,
                 0 AS Pay_rate,
                 100000 AS Sort_order,
                 SUM(ISNULL(Garn.amount, 0)) AS Pay_gross,
                 0 AS Taxable_gross,
                 0 AS Nontaxable_gross,
                 0 AS Taxable_units,
                 0 AS Nontaxable_units
      FROM       (SELECT DISTINCT
                         pay_sheet_id
                  FROM   #tmp_iwr_keys) AS #tmp_iwr_keys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Iwr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Deduction garn ON Ps.pay_sheet_id = Garn.pay_sheet_id
                                              AND Garn.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn ON Garn.eor_employee_garnishment_id = Eo_garn.eor_employee_garnishment_id
                                                                AND eo_garn.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Garnishment_Type garn_type ON Garn_type.garnishment_type_id = Eo_garn.garnishment_type_id
                                                          AND Garn_type.is_deleted = 0
      GROUP      BY
        #tmp_Iwr_Keys.pay_sheet_id,
        IIF(garn.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0),
        CONCAT(eo_garn.employee_ganishment_description, ISNULL(CONCAT(' - ', COALESCE(CASE
                                                                                        WHEN Eo_garn.case_identifier = '' THEN
                                                                                          NULL
                                                                                        ELSE
                                                                                          Eo_garn.case_identifier
                                                                                      END, CASE
                                                                                             WHEN Eo_garn.order_identifier = '' THEN
                                                                                               NULL
                                                                                             ELSE
                                                                                               Eo_garn.order_identifier
                                                                                           END, CASE
                                                                                                  WHEN Eo_garn.identifier = '' THEN
                                                                                                    NULL
                                                                                                  ELSE
                                                                                                    Eo_garn.identifier
                                                                                                END)), ''))
      ORDER      BY
        #tmp_Iwr_Keys.pay_sheet_id,
        tx_type,
        sort_order,
        pay_type_code,
        is_negative;

      -- Garnishment Credit
      INSERT INTO #tmp_iwr_tx
                  (pay_sheet_id,
                   is_negative,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     #tmp_Iwr_Keys.pay_sheet_id,
                 0 AS Is_negative,
                 'DED' AS Tx_type,
                 'Garnishment Credit' AS Pay_type_code,
                 0 AS Pay_units,
                 0 AS Pay_rate,
                 100000 AS Sort_order,
                 SUM(ISNULL(-garn_credit.amount, 0)) AS Pay_gross,
                 0 AS Taxable_gross,
                 0 AS Nontaxable_gross,
                 0 AS Taxable_units,
                 0 AS Nontaxable_units
      FROM       (SELECT DISTINCT
                         pay_sheet_id
                  FROM   #tmp_iwr_keys) AS #tmp_iwr_keys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Iwr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment_Credit garn_credit ON garn_credit.invoice_group_id = ps.invoice_group_id
                                                                           AND garn_credit.eor_employee_id = ps.eor_employee_id--garn_credit.pay_sheet_id = ps.pay_sheet_id
                                                                           AND garn_credit.is_deleted = 0
      GROUP      BY
        #tmp_Iwr_Keys.pay_sheet_id
      ORDER      BY
        #tmp_Iwr_Keys.pay_sheet_id,
        tx_type,
        sort_order,
        pay_type_code,
        is_negative

      --  Deductions - minor trust
      INSERT INTO #tmp_iwr_tx
                  (pay_sheet_id,
                   is_negative,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     #tmp_Iwr_Keys.pay_sheet_id,
                 IIF(trust.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0) AS Is_negative,
                 'DED' AS Tx_type,
                 CONCAT('Trust Fund', ISNULL(CONCAT(' - ', CASE
                                                             WHEN COALESCE(Vendor2.vendor_name, Vendor.vendor_name) = '' THEN
                                                               NULL
                                                             ELSE
                                                               COALESCE(Vendor2.vendor_name, Vendor.vendor_name)
                                                           END), '')) AS Pay_type_code,
                 0 AS Pay_units,
                 0 AS Pay_rate,
                 1000000 AS Sort_order,
                 SUM(ISNULL(Trust.amount, 0)) AS Pay_gross,
                 0 AS Taxable_gross,
                 0 AS Nontaxable_gross,
                 0 AS Taxable_units,
                 0 AS Nontaxable_units
      FROM       (SELECT DISTINCT
                         pay_sheet_id
                  FROM   #tmp_iwr_keys) AS #tmp_iwr_keys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Iwr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Deduction trust ON Ps.pay_sheet_id = Trust.pay_sheet_id
                                               AND Trust.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON Trust.eor_employee_minor_trust_fund_id = Eo_trust.eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_Vendor vendor ON Eo_trust.pr_vendor_id = Vendor.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor vendor2 ON Eo_trust.pr_vendor2_id = Vendor2.pr_vendor_id
      GROUP      BY
        #tmp_Iwr_Keys.pay_sheet_id,
        IIF(trust.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0),
        CONCAT('Trust Fund', ISNULL(CONCAT(' - ', CASE
                                                    WHEN COALESCE(Vendor2.vendor_name, Vendor.vendor_name) = '' THEN
                                                      NULL
                                                    ELSE
                                                      COALESCE(Vendor2.vendor_name, Vendor.vendor_name)
                                                  END), ''))
      ORDER      BY
        #tmp_Iwr_Keys.pay_sheet_id,
        tx_type,
        sort_order,
        pay_type_code,
        is_negative

      --  cross-tab transactions
      --  remove rows with 0 amount
      DELETE FROM #tmp_iwr_tx
      WHERE  pay_gross = 0

      --  sequence number within the pay sheet
         --UPDATE #tmp_iwr_tx
      --SET    rownum = T2.rownumber
      --FROM   #tmp_iwr_tx t1
      --       INNER JOIN (SELECT ROW_NUMBER()
      --                            OVER(
      --                              PARTITION BY pay_sheet_id, tx_type
      --                              ORDER BY table_id) Rownumber,
      --                          pay_sheet_id,
      --                          tx_type,
      --                          table_id
      --                   FROM   #tmp_iwr_tx) t2 ON T1.pay_sheet_id = T2.pay_sheet_id
      --                                             AND T1.tx_type = T2.tx_type
      --                                             AND T1.table_id = T2.table_id
			;with cte as 
			(select t1.rownum as rownum, t2.rownumber as rownumber 
             from #tmp_iwr_tx t1
				 INNER JOIN (SELECT ROW_NUMBER()
                                  OVER(
                                    PARTITION BY pay_sheet_id, tx_type
                                    ORDER BY table_id) Rownumber,
                                pay_sheet_id,
                                tx_type,
                                table_id
                         FROM   #tmp_iwr_tx) t2 ON T1.pay_sheet_id = T2.pay_sheet_id
                                                   AND T1.tx_type = T2.tx_type
                                                   AND T1.table_id = T2.table_id)
												   update cte set rownum=rownumber


      --  create cross-tab result set (Pay and Ded items side-by-side)
      INSERT #tmp_iwrc_tab
             (pay_sheet_id,
              rownum,
              is_negative,
              pay_type_code,
              work_state,
              pay_units,
              pay_rate,
              pay_gross,
              pay_taxable_gross,
              pay_nontaxable_gross,
              pay_taxable_units,
              pay_nontaxable_units,
              ded_type_code,
              ded_units,
              ded_rate,
              ded_gross)
      SELECT    T1.pay_sheet_id,
                COALESCE(T1.rownum, T2.rownum) AS Sequence,
                NULL AS Is_negative,
                NULL AS Pay_type_code,
                NULL AS Work_state,
                NULL AS Pay_units,
                NULL AS Pay_rate,
                NULL AS Pay_gross,
                NULL AS Pay_taxable_gross,
                NULL AS Pay_nontaxable_gross,
                NULL AS Pay_taxable_units,
                NULL AS Pay_nontaxable_units,
                NULL AS Ded_type_code,
                NULL AS Ded_units,
                NULL AS Ded_rate,
                NULL AS Ded_gross
      FROM      #tmp_iwr_tx t1
      LEFT JOIN #tmp_iwr_tx t2 ON T1.pay_sheet_id = T2.pay_sheet_id
                                  AND T1.rownum = T2.rownum
      GROUP     BY
        T1.pay_sheet_id,
        COALESCE(T1.rownum, T2.rownum)

          --UPDATE #tmp_iwrc_tab
      --SET    pay_type_code = T1.pay_type_code,
      --       is_negative = T1.is_negative,
      --       work_state = T1.work_state,
      --       pay_units = T1.pay_units,
      --       pay_rate = T1.pay_rate,
      --       pay_gross = T1.pay_gross,
      --       pay_taxable_gross = T1.pay_taxable_gross,
      --       pay_nontaxable_gross = T1.pay_nontaxable_gross,
      --       pay_taxable_units = T1.pay_taxable_units,
      --       pay_nontaxable_units = T1.pay_nontaxable_units
      --FROM   #tmp_iwrc_tab tr,
      --       #tmp_iwr_tx t1
      --WHERE  Tr.pay_sheet_id = T1.pay_sheet_id
      --       AND Tr.rownum = T1.rownum
      --       AND T1.tx_type = 'PAY'
/* OLD CODE
	;with cte1 as(
	select tr.pay_type_code as a, T1.pay_type_code,
             tr.is_negative as b, T1.is_negative,
             tr.work_state as c, T1.work_state,
             tr.pay_units as d, T1.pay_units,
             tr.pay_rate as e, T1.pay_rate,
             tr.pay_gross as f, T1.pay_gross,
             tr.pay_taxable_gross as g, T1.pay_taxable_gross,
             tr.pay_nontaxable_gross as h, T1.pay_nontaxable_gross,
             tr.pay_taxable_units as i, T1.pay_taxable_units,
             tr.pay_nontaxable_units as j, T1.pay_nontaxable_units
			  FROM   #tmp_iwrc_tab tr,
             #tmp_iwr_tx t1
      WHERE  Tr.pay_sheet_id = T1.pay_sheet_id
             AND Tr.rownum = T1.rownum
             AND T1.tx_type = 'PAY')
			 update cte1 set 
			 a= pay_type_code,
             b=is_negative,
             c= work_state,
             d= pay_units,
             e= pay_rate,
             f= pay_gross,
             g= pay_taxable_gross,
             h= pay_nontaxable_gross,
             i= pay_taxable_units,
             j= pay_nontaxable_units
*/
      --UPDATE #tmp_iwrc_tab
      --SET    ded_type_code = T1.pay_type_code,
      --       ded_units = T1.pay_units,
      --       ded_rate = T1.pay_rate,
      --       ded_gross = T1.pay_gross
      --FROM   #tmp_iwrc_tab tr,
      --       #tmp_iwr_tx t1
      --WHERE  Tr.pay_sheet_id = T1.pay_sheet_id
      --       AND Tr.rownum = T1.rownum
      --       AND T1.tx_type = 'DED'
/* OLD CODE
		;with cte2 as (
		select tr.ded_type_code as a, T1.pay_type_code,
             tr.ded_units as b, T1.pay_units,
             tr.ded_rate as c, T1.pay_rate,
             tr.ded_gross as d, T1.pay_gross
      FROM   #tmp_iwrc_tab tr,
             #tmp_iwr_tx t1
      WHERE  Tr.pay_sheet_id = T1.pay_sheet_id
             AND Tr.rownum = T1.rownum
             AND T1.tx_type = 'DED')
			 update cte2 set  a= pay_type_code,
							 b= pay_units,
							c= pay_rate,
							 d=pay_gross

*/

	;with cte1 as(
	select tr.pay_type_code as a, T1.pay_type_code,
             tr.is_negative as b, T1.is_negative,
             tr.work_state as c, T1.work_state,
             tr.pay_units as d, T1.pay_units,
             tr.pay_rate as e, T1.pay_rate,
             tr.pay_gross as f, T1.pay_gross,
             tr.pay_taxable_gross as g, T1.pay_taxable_gross,
             tr.pay_nontaxable_gross as h, T1.pay_nontaxable_gross,
             tr.pay_taxable_units as i, T1.pay_taxable_units,
             tr.pay_nontaxable_units as j, T1.pay_nontaxable_units
			  FROM   #tmp_iwrc_tab tr
             INNER JOIN #tmp_iwr_tx t1 ON Tr.pay_sheet_id = T1.pay_sheet_id 
										AND Tr.rownum = T1.rownum
             WHERE T1.tx_type = 'PAY')
			 update cte1 set 
			 a= pay_type_code,
             b=is_negative,
             c= work_state,
             d= pay_units,
             e= pay_rate,
             f= pay_gross,
             g= pay_taxable_gross,
             h= pay_nontaxable_gross,
             i= pay_taxable_units,
             j= pay_nontaxable_units


		;with cte2 as (
		select tr.ded_type_code as a, T1.pay_type_code,
             tr.ded_units as b, T1.pay_units,
             tr.ded_rate as c, T1.pay_rate,
             tr.ded_gross as d, T1.pay_gross
      FROM   #tmp_iwrc_tab tr
      INNER JOIN #tmp_iwr_tx t1 ON Tr.pay_sheet_id = T1.pay_sheet_id
								AND Tr.rownum = T1.rownum
             WHERE T1.tx_type = 'DED')
			 update cte2 set  a= pay_type_code,
							 b= pay_units,
							c= pay_rate,
							 d=pay_gross


      --	-------------------------------------
      --	allowances for res state, work states
      --	-------------------------------------
      IF OBJECT_ID('tempdb..#tmp_ig_employee_states') IS NOT NULL
        DROP TABLE #tmp_ig_employee_states

      CREATE TABLE #tmp_ig_employee_states
        (
           eor_employee_id BIGINT,
           state           VARCHAR(15),
           pay_sheet_id    BIGINT,
           info_date       DATETIME
        )

      --CREATE INDEX Ix_zz_ig_employee_states_eor_employee_id
      --  ON #tmp_ig_employee_states(eor_employee_id ASC, state)

      INSERT INTO #tmp_ig_employee_states
                  (eor_employee_id,
                   state,
                   pay_sheet_id,
                   info_date)
      --	res state
      SELECT     DISTINCT
                 #tmp_Iwr_Keys.eor_employee_id,
                 Eor_emp_addr.state,
                 #tmp_Iwr_Keys.pay_sheet_id,
                 #tmp_Iwr_Keys.as_of_date
      FROM       #tmp_iwr_keys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Iwr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON Ps.eor_employee_address_res_id = Eor_emp_addr.eor_employee_address_id
      WHERE      #tmp_Iwr_Keys.is_corp = 0
      -- work states
      UNION
      SELECT     DISTINCT
                 #tmp_Iwr_Keys.eor_employee_id,
                 Loc.loc_code AS Work_state,
                 #tmp_Iwr_Keys.pay_sheet_id,
                 MAX(#tmp_Iwr_Keys.as_of_date) AS As_of_date
      FROM       #tmp_iwr_keys
      INNER JOIN #tmp_gross_lines tcg ON #tmp_Iwr_Keys.pay_sheet_id = Tcg.pay_sheet_id
      LEFT JOIN  Capspay.Su_Location loc ON Tcg.location_id = Loc.location_id
      WHERE      #tmp_Iwr_Keys.is_corp = 0
      GROUP      BY
        #tmp_Iwr_Keys.eor_employee_id,
        Tcg.work_state,
        Loc.loc_code,
        #tmp_Iwr_Keys.pay_sheet_id

      IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w4') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w4

      CREATE TABLE #tmp_ig_employee_state_w4
        (
           eor_employee_id BIGINT,
           state           VARCHAR(5),
           info_date       DATETIME,
           w4source        VARCHAR(15),
           w4_parms        VARCHAR(MAX)
        )

      EXECUTE Capspay.rp_get_allowances_for_states

      --	duplicate for non-res
      IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w42') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w42

      SELECT *
      INTO   #tmp_ig_employee_state_w42
      FROM   #tmp_ig_employee_state_w4

      SELECT DISTINCT
             O_iwr_keys.pay_sheet_id,
             REPLACE(STUFF((SELECT DISTINCT
                                   CONCAT(',', Tcg.occ_description)
                            FROM   #tmp_gross_lines tcg
                            WHERE  tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
                            FOR XML PATH ('')), 1, 1, ''), '&amp;', '&') AS Occ_description,
             REPLACE(STUFF((SELECT DISTINCT
                                   CONCAT(',', tcg.union_description)
                            FROM   #tmp_gross_lines tcg
                            WHERE  tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
                            ORDER  BY
                             CONCAT(',', tcg.union_description)
                            FOR XML PATH ('')), 1, 1, ''), '&amp;', '&') AS Unionlocal,
             STUFF((SELECT DISTINCT
                           CONCAT(',', tcg.loc_code)
                    FROM   #tmp_gross_lines tcg
                    WHERE  tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER  BY
                     CONCAT(',', tcg.loc_code)
                    FOR XML PATH('')), 1, 1, '') AS Work_states,
             STUFF((SELECT    DISTINCT
                              CONCAT(',', CASE
                                            WHEN ISNULL(cl_billing_addr.production_company, '') != '' THEN
                                              cl_billing_addr.production_company
                                            ELSE
                                              tcg.client_name
                                          END)
                    FROM      #tmp_gross_lines tcg
                    LEFT JOIN Capspay.Cl_Client_Billing_Contact cl_billing_addr ON tcg.client_id = cl_billing_addr.client_id
                                                                                   AND cl_billing_addr.addr_type = 'P'
                                                                                   AND cl_billing_addr.is_deleted = 0
                    WHERE     tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER     BY
                     CONCAT(',', CASE
                                   WHEN ISNULL(cl_billing_addr.production_company, '') != '' THEN
                                     cl_billing_addr.production_company
                                   ELSE
                                     tcg.client_name
                                 END)
                    FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS Client_name,
             STUFF((SELECT     DISTINCT
                               CONCAT(',', iproj.proj_name)
                    FROM       #tmp_iwr_keys ikeys
                    INNER JOIN Capspay.Ps_Pay_Sheet ips ON ips.pay_sheet_id = ikeys.pay_sheet_id
                                                           AND ips.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice_Group iig ON iig.invoice_group_id = ips.invoice_group_id
                                                               AND iig.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice iinv ON iinv.invoice_group_id = iig.invoice_group_id
                                                          AND iinv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch ipb ON ipb.invoice_id = iinv.invoice_id
                                                       AND ipb.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project iproj ON iproj.project_id = ipb.project_id
                                                           AND iproj.is_deleted = 0
                    WHERE      ikeys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER      BY
                     CONCAT(',', iproj.proj_name)
                    FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS proj_name,
             STUFF((SELECT DISTINCT
                           CONCAT(',', tcg.contract_type)
                    FROM   #tmp_gross_lines tcg
                    WHERE  tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER  BY
                     CONCAT(',', tcg.contract_type)
                    FOR XML PATH('')), 1, 1, '') AS Client_type,
             STUFF((SELECT DISTINCT
                           CONCAT(',', tcg.job_number)
                    FROM   #tmp_gross_lines tcg
                    WHERE  tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER  BY
                     CONCAT(',', tcg.job_number)
                    FOR XML PATH('')), 1, 1, '') AS Job_number,
             STUFF((SELECT     DISTINCT
                               CONCAT(',', emp_addr.[state])
                    FROM       #tmp_iwr_keys i_iwr_keys
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = i_iwr_keys.pay_sheet_id
                                                          AND ps.is_deleted = 0
                    INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_address_id = ps.eor_employee_address_res_id
                    WHERE      I_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER      BY
                     CONCAT(',', emp_addr.[state])
                    FOR XML PATH('')), 1, 1, '') AS emp_addr_state,
             STUFF((SELECT     DISTINCT
                               ISNULL(w4_res.w4_parms, '')
                    FROM       #tmp_iwr_keys i_iwr_keys
                    INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_id = i_iwr_keys.eor_employee_id
                                                                           AND emp_addr.is_deleted = 0
                    INNER JOIN #tmp_ig_employee_state_w4 w4_res ON emp_addr.eor_employee_id = w4_res.eor_employee_id
                                                                   AND emp_addr.[state] = w4_res.[state]
                    WHERE      I_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER      BY
                     ISNULL(w4_res.w4_parms, '')
                    FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS W4_parms,
             STUFF((SELECT     DISTINCT
                               'Oth State:' + REPLICATE('&nbsp;', 5) + '<b>'
                               + ISNULL(W4_non_res2.state, '') + '</b>'
                               + REPLICATE('&nbsp;', 18)
                               + ISNULL(W4_non_res2.w4_parms, '') + '<br>'
                    FROM       #tmp_iwr_keys i_iwr_keys
                    INNER JOIN Capspay.Ps_Pay_Sheet ips ON ips.pay_sheet_id = i_iwr_keys.pay_sheet_id
                                                           AND ips.is_deleted = 0
                    INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_address_id = ips.eor_employee_address_res_id
                    LEFT JOIN  #tmp_ig_employee_state_w42 w4_non_res2 ON emp_addr.eor_employee_id = w4_non_res2.eor_employee_id
                                                                         AND emp_addr.state != W4_non_res2.state
                    WHERE      I_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER      BY
                     'Oth State:' + REPLICATE('&nbsp;', 5) + '<b>'
                     + ISNULL(W4_non_res2.state, '') + '</b>'
                     + REPLICATE('&nbsp;', 18)
                     + ISNULL(W4_non_res2.w4_parms, '') + '<br>'
                    FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS res_state_W4_parms,
             STUFF((SELECT     DISTINCT
                               CONCAT(',', inv.invoice_num)
                    FROM       #tmp_iwr_keys i_iwr_keys
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = i_iwr_keys.pay_sheet_id
                                                          AND ps.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                                         AND inv.is_deleted = 0
                    WHERE      I_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER      BY
                     CONCAT(',', inv.invoice_num)
                    FOR XML PATH('')), 1, 1, '') AS Invoices,
             STUFF((SELECT     DISTINCT
                               CONCAT(',', Pb.batch_id)
                    FROM       #tmp_iwr_keys i_iwr_keys
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = i_iwr_keys.pay_sheet_id
                                                          AND ps.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                      AND pb.is_deleted = 0
                    WHERE      I_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                    ORDER      BY
                     CONCAT(',', Pb.batch_id)
                    FOR XML PATH('')), 1, 1, '') AS [Batches]
      INTO   #tmp_concated_fields
      FROM   #tmp_iwr_keys O_iwr_keys

      --CREATE INDEX Ix_#tmp_concated_fields_pay_sheet_id
      --  ON #tmp_concated_fields(pay_sheet_id)
      --  INCLUDE(Occ_description, Unionlocal, Work_states, Client_name, Proj_name, Client_type, Job_number, Emp_addr_state, W4_parms, Res_state_w4_parms, Invoices, Batches)


      CREATE TABLE #generic_gross_dates_stuff
        (
           pay_sheet_id    BIGINT,
           work_start_date DATE,
           dt              INT,
           dm              INT,
           dy              INT
        )

     -- SET @V_Pay_Sheets=(SELECT COUNT(*)
     --                    FROM   #tmp_pay_sheet_emp_work_dates)

     ---- WHILE @J <= @V_Pay_Sheets
     --   BEGIN
     --       SELECT @V_Min_Work_Date = min_work_date,
     --              @V_Max_Work_Date = max_work_date
     --       FROM   #tmp_pay_sheet_emp_work_dates
     --       WHERE  rownum = @J

     --       SET @V_Date_Diff= DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date)

     --      -- WHILE @I <= @V_Date_Diff
     --         BEGIN
     --             INSERT INTO #generic_gross_dates_stuff
     --             SELECT DISTINCT
     --                    pay_sheet_id,
     --                    DATEADD(DAY, @I, @V_Min_Work_Date),
     --                    DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
     --                    MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
     --                    YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
     --             FROM   #tmp_pay_sheet_emp_work_dates
     --            -- WHERE  rownum = @J

     --            -- SET @I=@I + 1
     --         END

     --       --SET @I=0
     --       --SET @J=@J + 1
     --   END

      --SELECT DISTINCT
      --       *
      --INTO   #generic_dates_stuff
      --FROM   #generic_gross_dates_stuff

      --SELECT DISTINCT
      --       t2.pay_sheet_id,
      --       DENSE_RANK()
      --         OVER(
      --           ORDER BY dy, dm) AS rk,
      --       dy,
      --       CONCAT(' ', dm, '/', STUFF((SELECT CONCAT(', ', dt)
      --                                   FROM   #generic_dates_stuff AS t1
      --                                   WHERE  t1.pay_sheet_id = t2.pay_sheet_id
      --                                          AND t1.dm = t2.dm
      --                                          AND t1.dy = t2.dy
      --                                   GROUP  BY
      --                                    dt
      --                                   ORDER  BY
      --                                    CONVERT(INT, dt)
      --                                   FOR XML PATH('')), 1, 1, '')) AS returnval
      --INTO   #generic_dates_stuff2
      --FROM   #generic_dates_stuff AS t2

      --SELECT DISTINCT
      --       pay_sheet_id,
      --       DENSE_RANK()
      --         OVER(
      --           ORDER BY dy) AS rk,
      --       CONCAT(STUFF((SELECT CONCAT(',', t1.returnval)
      --                     FROM   #generic_dates_stuff2 t1
      --                     WHERE  t1.pay_sheet_id = t2.pay_sheet_id
      --                            AND t1.dy = t2.dy
      --                     ORDER  BY
      --                      rk
      --                     FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval
      --INTO   #generic_dates_stuff3
      --FROM   #generic_dates_stuff2 t2

      --SELECT DISTINCT
      --       t2.pay_sheet_id,
      --       STUFF((SELECT CONCAT(',', t1.returnval)
      --              FROM   #generic_dates_stuff3 t1
      --              WHERE  t1.pay_sheet_id = t2.pay_sheet_id
      --              ORDER  BY
      --               rk
      --              FOR XML PATH('')), 1, 1, '') AS returnval
      --INTO   #generic_dates_stuff4
      --FROM   #generic_dates_stuff3 t2

      SELECT     iwr_keys.pay_sheet_id,
                 SUM(IIF(pp.payment_type = 'C'
                         AND pp.check_number IS NOT NULL, ISNULL(pp.amount, 0), 0)) AS Check_amount,
                 SUM(IIF(pp.payment_type = 'D', ISNULL(pp.amount, 0), 0)) AS Dd_amount
      INTO       #tmp_check_dd_amount
      FROM       (SELECT DISTINCT
                         pay_sheet_id
                  FROM   #tmp_iwr_keys) AS iwr_keys
      INNER JOIN Capspay.Ps_Payment pp ON pp.pay_sheet_id = iwr_keys.pay_sheet_id
                                          AND pp.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON pp.timecard_header_void_id = Tcha.timecard_header_id
                                                               AND Tcha.is_deleted = 0
      WHERE      (pp.ps_payment_void_from_id IS NULL
                   OR (pp.payment_status = 'V'
                       AND ISNULL(Tcha.adjustment_type, '') != 'CREDIT_DEBIT'))
      GROUP      BY
        iwr_keys.pay_sheet_id

      SELECT     iwr_keys.pay_sheet_id,
                 MIN(IIF(tcha.is_negative_adjustment = 1, NULL, tcg.work_start_date)) AS Min_work_date,
                 MAX(IIF(tcha.is_negative_adjustment = 1, NULL, tcg.work_end_date)) AS Max_work_date
      INTO       #tmp_ps_work_dates
      FROM       #tmp_iwr_keys iwr_keys
      INNER JOIN #tmp_gross_lines tcg ON tcg.pay_sheet_id = iwr_keys.pay_sheet_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcg.timecard_header_id
                                                               AND tcha.is_deleted = 0
      GROUP      BY
        iwr_keys.pay_sheet_id

      --  ---------------------------------
      --  pay sheet header data
      --  ---------------------------------
      INSERT #tmp_iwr_register
      SELECT     DISTINCT
                 #tmp_Iwr_Keys.pay_sheet_id AS Pay_sheet_id,
                 Ofc.process_center_name AS Process_center_name,
                 ISNULL(Ofc.addr_line_1, '') AS Addr_line_1,
                 ISNULL(Ofc.addr_line_2, '') AS Addr_line_2,
                 ISNULL(Ofc.addr_city, '') AS Addr_city,
                 ISNULL(Ofc.addr_state, '') AS Addr_state,
                 ISNULL(Ofc.addr_zip, '') AS Addr_zip,
                 ISNULL(Ofc.addr_country, '') AS Addr_country,
                 ISNULL(Ofc.phone, '') AS Phone,
                 cl.am_customer_num AS Am_customer_num,
                 cl.client_id AS Client_id,
                 conc_fields.client_name AS Client_name,
                 conc_fields.client_type AS Client_type,
                 conc_fields.proj_name AS Proj_name,
                 conc_fields.job_number AS Job_number,
                 Ig.project_id AS Project_id,
                 Ps.project_employee_id AS project_employee_id,
                 Ps.eor_employee_id AS Eor_employee_id,
                 Ps.ssn AS Ssn,
                 CONCAT('xxx-xx-', SUBSTRING(Ps.ssn, 6, 4)) AS Ssn_masked,
                 CONCAT((ISNULL(CONCAT(Ps.last_name, ', '), '')), ISNULL(Ps.first_name, ''), (ISNULL(CONCAT(' ', Ps.middle_initial), ''))) AS Payee,
                 COALESCE((CASE
                             WHEN Eor_emp_addr_mail.addr_line_1 IS NULL THEN
                               NULL
                             ELSE
                               CONCAT(Eor_emp_addr_mail.addr_line_1, (CASE
                                                                        WHEN (ISNULL(Eor_emp_addr_mail.addr_line_2, '') = '') THEN
                                                                          ', '
                                                                        ELSE
                                                                          CONCAT(' ', Eor_emp_addr_mail.addr_line_2, ', ')
                                                                      END), ISNULL(Eor_emp_addr_mail.city, ''), ', ', ISNULL(Eor_emp_addr_mail.state, ''), ' ', ISNULL(Eor_emp_addr_mail.zip, ''), ' ',
                               ISNULL
                               (
                                      Eor_emp_addr_mail.country, ''))
                           END), (CASE
                                    WHEN Eor_emp_addr.addr_line_1 IS NULL THEN
                                      NULL
                                    ELSE
                                      CONCAT(Eor_emp_addr.addr_line_1, (CASE
                                                                          WHEN (ISNULL(Eor_emp_addr.addr_line_2, '') = '') THEN
                                                                            ', '
                                                                          ELSE
                                                                            CONCAT(' ', Eor_emp_addr.addr_line_2, ', ')
                                                                        END), ISNULL(Eor_emp_addr.city, ''), ', ', ISNULL(Eor_emp_addr.state, ''), ' ', ISNULL(Eor_emp_addr.zip, ''), ' ',
                                      ISNULL(Eor_emp_addr.country, ''))
                                  END)) AS Emp_address,
                 Agent.agent_name AS Agent_name,
                 CASE
                   WHEN Agent.addr_line_1 IS NULL THEN
                     NULL
                   ELSE
                     CONCAT(Agent.addr_line_1, (CASE
                                                  WHEN RTRIM(LTRIM(ISNULL(Agent.addr_line_2, ''))) = '' THEN
                                                    ', '
                                                  ELSE
                                                    CONCAT(' ', Agent.addr_line_2, ', ')
                                                END), ISNULL(Agent.city, ''), ', ', ISNULL(Agent.state, ''), ' ', ISNULL(Agent.zip, ''), ' ', (CASE
                                                                                                                                                 WHEN (ISNULL(Agent.country, 'US') = 'US') THEN
                                                                                                                                                   ''
                                                                                                                                                 ELSE
                                                                                                                                                   Agent.country
                                                                                                                                               END))
                 END AS Agent_address,
                 Loan_out.corp_name AS Corp_name,
                 Loan_out.fed_id AS Fed_id,
                 COALESCE((CASE
                             WHEN Eor_emp_addr_mail.addr_line_1 IS NULL THEN
                               NULL
                             ELSE
                               CONCAT(Eor_emp_addr_mail.addr_line_1, (CASE
                                                                        WHEN (ISNULL(Eor_emp_addr_mail.addr_line_2, '') = '') THEN
                                                                          ', '
                                                                        ELSE
                                                                          CONCAT(' ', Eor_emp_addr_mail.addr_line_2, ', ')
                                                                      END), ISNULL(Eor_emp_addr_mail.city, ''), ', ', ISNULL(Eor_emp_addr_mail.[state], ''), ' ', ISNULL(Eor_emp_addr_mail.zip, ''), ' '
                               ,
                               ISNULL (
                                      Eor_emp_addr_mail.country, ''))
                           END), (CASE
                                    WHEN Loan_out.addr_line_1 IS NULL THEN
                                      NULL
                                    ELSE
                                      CONCAT(Loan_out.addr_line_1, (CASE
                                                                      WHEN (ISNULL(Loan_out.addr_line_2, '') = '') THEN
                                                                        ', '
                                                                      ELSE
                                                                        CONCAT(' ', Loan_out.addr_line_2, ', ')
                                                                    END), ISNULL(Loan_out.city, ''), ', ', ISNULL(Loan_out.[state], ''), ' ', ISNULL(Loan_out.zip, ''), ' ',
                                      ISNULL(Loan_out.country, ''))
                                  END)) AS Corp_address,
                 CASE
                   WHEN UPPER(Emp_type.[description]) = 'CORPORATION' THEN
                     1
                   ELSE
                     0
                 END AS Is_corp,
                 Emp_type.[description] AS Employee_type,
                 Eor_emp_addr.[state] AS Res_state,
                 --W4lu.[description] AS Filing_status,
				 CASE WHEN w4_fed.is_fwt_exempt = 1
                           AND w4_fed.exempt_expiry >= ps.pay_date THEN 'Exempt' ELSE W4lu.[description] end AS Filing_status,
                 W4_fed.num_allowances AS Num_allowances,
                 CONCAT('<SPAN STYLE="white-space: pre">', REPLACE(SUBSTRING(ISNULL('Res State:', '') + REPLICATE('^', 15), 1, 15), '^', '&nbsp;'), '<b>',
                 REPLACE(SUBSTRING(
                         ISNULL(conc_fields.emp_addr_state, '')
                         + REPLICATE('^', 20), 1, 20), '^', '&nbsp;')
                 , '</b>', conc_fields.w4_parms, '</SPAN>') AS Res_statetaxfiling,
                 CASE
                   WHEN W4_non_res.state IS NULL THEN
                     NULL
                   ELSE
                     CONCAT('<SPAN STYLE="white-space: pre">', conc_fields.res_state_w4_parms, '</SPAN>')
                 END AS Other_statetaxfiling,
                 Ig.pay_date Pay_date,
				 ps.pay_date AS check_date,
                 Ig.invoice_group_id AS Invoice_group_id,
                 NULL AS Client_Prod_Job_Num_Id,
                 CASE
                   WHEN (@P_Aggregate_By = 'CPJN'
                          OR ISNULL(@P_Client_Prod_Job_Num_Id, '') != '') THEN
                     ISNULL(Cliprod.prod_job_num, '')
                   ELSE
                     ''
                 END AS Prod_job_num,
                 CASE
                   WHEN (@P_Aggregate_By = 'CPJN'
                          OR ISNULL(@P_Client_Prod_Job_Num_Id, '') != '') THEN
                     ISNULL(Cliprod.[description], '')
                   ELSE
                     ''
                 END AS Prod_job_desc,
                 conc_fields.invoices AS Invoices,
                 conc_fields.[batches] AS [Batches],
                 conc_fields.occ_description,
                 Ps.pay_frequency AS Pay_frequency,
                 conc_fields.unionlocal,
                 conc_fields.work_states,
                 ps_work_dates.min_work_date AS Min_work_date,
                 ps_work_dates.max_work_date AS Max_work_date,
                 --work_days.returnval AS Work_days,
                 NULL AS Ps_payment_id,
                 NULL AS Payment_type,
                 NULL AS Check_number,
                 NULL AS Check_status,
                 cd_amount.check_amount AS Check_amount,
                 cd_amount.dd_amount AS Dd_amount,
                 CASE
                   WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(Ig.invoice_group_id AS CHAR)
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     REPLACE(Cliprod.description, '&amp;', '&')
                   --ISNULL(concat(Cliprod.prod_job_num, ' : ', Cliprod.description), '')
                   WHEN @P_Aggregate_By = 'Project' THEN
                     REPLACE(CONVERT(VARCHAR(30), Proj.project_id), '&amp;', '&')
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     Ps.ssn
                   ELSE
                     CONVERT(VARCHAR(30), Inv.invoice_num)
                 END AS Aggregate_by,
                 @P_Aggregate_By AS Aggregate_by_header,
                 CASE
                   WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(Ig.invoice_group_id AS CHAR)
                   WHEN @P_Aggregate_By = 'Project' THEN
                     REPLACE(Proj.proj_name, '&amp;', '&')
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONCAT(Cliprod.prod_job_num, ' : ', Cliprod.[description]), '')
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CONCAT((ISNULL(CONCAT(Ps.last_name, ', '), '')), ISNULL(Ps.first_name, ''), (ISNULL(CONCAT(' ', Ps.middle_initial), '')), ISNULL(Ps.ssn, CAST(Ps.eor_employee_id AS CHAR)))
                   ELSE
                     'a1'
                 END AS Order_by_1,
                 CASE
                   WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CONCAT((ISNULL(CONCAT(Ps.last_name, ', '), '')), ISNULL(Ps.first_name, ''), (ISNULL(CONCAT(' ', Ps.middle_initial), '')), ISNULL(Ps.ssn, CAST(Ps.eor_employee_id AS CHAR)))
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     CAST(Ig.invoice_group_id AS VARCHAR)
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CAST(Ps.pay_sheet_id AS VARCHAR)
                   ELSE
                     'a1'
                 END AS Order_by_2,
                 Eor.corp_name AS Eor_name,
                 CASE
                   WHEN Eor.logo_path IS NULL
                         OR Eor.logo_path = '' THEN
                     ''
                   ELSE
                     Eor.logo_path
                 END AS Logo_path,
                 @V_User_Name AS Username
      FROM       #tmp_iwr_keys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Iwr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON Ps.invoice_group_id = Ig.invoice_group_id
                                                AND Ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                        AND Pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                            AND Proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                         AND Cl.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON Cl.client_id = Claddr.client_id
                                                             AND Claddr.addr_type = 'P'
                                                             AND Claddr.is_deleted = 0
      INNER JOIN Capspay.Ax_Office Ofc ON COALESCE(Ig.invoice_office_id, Pb.invoice_office_id) = Ofc.office_id
                                          AND Ofc.is_deleted = 0
      INNER JOIN #tmp_gross_lines tcg ON Ps.pay_sheet_id = Tcg.pay_sheet_id
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON Ig.eor_id = Eor.eor_id
                                       AND Eor.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Employee_Type emp_type ON Ps.employee_type_id = Emp_type.employee_type_id
                                                      AND Emp_type.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON Ps.eor_loan_out_corp_id = Loan_out.eor_loan_out_corp_id
                                                          AND Loan_out.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON Ps.eor_employee_w4_fed_id = W4_fed.eor_employee_w4_fed_id
      LEFT JOIN  Capspay.Su_Lookup w4lu ON W4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND W4lu.value = W4_fed.filing_status
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON Ps.eor_employee_address_res_id = Eor_emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr_mail ON Ps.eor_employee_address_mail_id = Eor_emp_addr_mail.eor_employee_address_id
                                                                      AND Eor_emp_addr_mail.is_mailing_active = 1
      LEFT JOIN  Capspay.Ax_Union_Local unionLocal ON Tcg.union_local_id = Unionlocal.union_local_id
                                                      AND Unionlocal.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmp_Iwr_Keys.client_prod_job_num_id = Cliprod.client_prod_job_num_id
                                                           AND Cliprod.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Agent agent ON Ps.agent_id = Agent.agent_id
                                           AND Ps.is_pay_to_agent = 1
                                           AND Agent.is_deleted = 0
      LEFT JOIN  #tmp_ig_employee_state_w4 w4_res ON Eor_emp_addr.eor_employee_id = W4_res.eor_employee_id
                                                     AND Eor_emp_addr.state = W4_res.state
      LEFT JOIN  #tmp_ig_employee_state_w42 w4_non_res ON Eor_emp_addr.eor_employee_id = W4_non_res.eor_employee_id
                                                          AND Eor_emp_addr.state != W4_non_res.state
      LEFT JOIN  #tmp_concated_fields conc_fields ON conc_fields.pay_sheet_id = Ps.pay_sheet_id
      LEFT JOIN  #tmp_check_dd_amount cd_amount ON cd_amount.pay_sheet_id = #tmp_Iwr_Keys.pay_sheet_id
      LEFT JOIN  #tmp_ps_work_dates ps_work_dates ON ps_work_dates.pay_sheet_id = #tmp_Iwr_Keys.pay_sheet_id
      --LEFT JOIN  #generic_dates_stuff4 work_days ON --work_days.eor_employee_id = #tmp_Iwr_Keys.eor_employee_id
      ----AND 
      --work_days.pay_sheet_id = #tmp_Iwr_Keys.pay_sheet_id

      --  payments (much better perf. as a separate update)
      --  find first payment for each pay_sheet (incl reissue)
      INSERT #tmp_chk_seq
      SELECT     #tmp_Iwr_Keys.pay_sheet_id,
                 MIN(COALESCE(Paymentreissue.ps_payment_id, Payment.ps_payment_id)) AS Ps_payment_id
      FROM       #tmp_iwr_keys
      INNER JOIN Capspay.Ps_Payment payment ON #tmp_Iwr_Keys.pay_sheet_id = Payment.pay_sheet_id
                                               AND Payment.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Payment paymentReissue ON Payment.ps_payment_id = Paymentreissue.ps_payment_reissue_from_id
                                                      AND Paymentreissue.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Payment.timecard_header_void_id = Tcha.timecard_header_id
                                                               AND Tcha.is_deleted = 0
      WHERE      (Payment.ps_payment_void_from_id IS NULL
                   OR (Payment.payment_status = 'V'
                       AND ISNULL(Tcha.adjustment_type, '') != 'CREDIT_DEBIT'))
      GROUP      BY
        #tmp_Iwr_Keys.pay_sheet_id

      --UPDATE #tmp_iwr_register
      --SET    ps_payment_id = #tmp_Chk_Seq.ps_payment_id,
      --       payment_type = Payment.payment_type,
      --       check_number = ISNULL(CAST(Payment.check_number AS VARCHAR), 'N/A'),
      --       check_status = Payment.payment_status
      --FROM   #tmp_iwr_register reg
      --       INNER JOIN #tmp_chk_seq ON Reg.pay_sheet_id = #tmp_Chk_Seq.pay_sheet_id
      --       INNER JOIN Capspay.Ps_Payment payment ON #tmp_Chk_Seq.ps_payment_id = Payment.ps_payment_id
      --                                                AND Payment.is_deleted = 0
		;with cte3 as (
		select reg.ps_payment_id as a,  #tmp_Chk_Seq.ps_payment_id,
             reg.payment_type as b, Payment.payment_type,
             reg.check_number as c,  Payment.check_number ,
             reg.check_status as d, Payment.payment_status
		FROM   #tmp_iwr_register reg
             INNER JOIN #tmp_chk_seq ON Reg.pay_sheet_id = #tmp_Chk_Seq.pay_sheet_id
             INNER JOIN Capspay.Ps_Payment payment ON #tmp_Chk_Seq.ps_payment_id = Payment.ps_payment_id
                                                      AND Payment.is_deleted = 0)
					update cte3 set a = ps_payment_id,
									b= payment_type,
									c= ISNULL(CAST(check_number AS VARCHAR), 'N/A'),
									d = payment_status

	   UPDATE #tmp_iwr_register
	   SET    check_number = ps.Check_Number
	   FROM   #tmp_iwr_register tw
			   JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = tw.pay_sheet_id
													  AND tch.is_deleted = 0
			   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted= 0
			   JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
																  AND tcha.is_deleted = 0
	   WHERE  tcha.adjustment_type = 'REISSUE_CHECK_PRIOR' 

      --  additional checks 
      SELECT     #tmp_Iwr_Register.pay_sheet_id,
                 aggregate_by,
                 order_by_1,
                 order_by_2,
                 #tmp_Iwr_Register.ssn,
                 #tmp_Iwr_Register.payee,
                 #tmp_Iwr_Register.pay_date,
				 #tmp_Iwr_Register.check_date,                 Payment.ps_payment_id,
                 Payment.payment_type,
                 ISNULL(CONVERT(VARCHAR, Payment.check_number), 'N/A') AS Check_number,
                 Payment.payment_status AS Check_status,
                 Payment.amount AS Check_amount
      INTO       #tmp_iwr_payments
      FROM       #tmp_iwr_register
      INNER JOIN Capspay.Ps_Payment paymentOne ON #tmp_Iwr_Register.ps_payment_id = Paymentone.ps_payment_id
                                                  AND Paymentone.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON Paymentone.pay_sheet_id = Payment.pay_sheet_id
                                               AND Payment.is_deleted = 0
      WHERE      ISNULL(CONVERT(VARCHAR, Payment.check_number), 'N/A') != #tmp_Iwr_Register.check_number
                 AND Payment.ps_payment_void_from_id IS NULL
                 AND Payment.payment_type = 'C'

	 
	-- SELECT DISTINCT pay_sheet_id INTO #temp FROM #tmp_iwr_register

	     --  SELECT pay_sheet_id,
      --       work_start_date AS min_work_date,
      --       work_end_date AS max_work_date,
      --       ROW_NUMBER()
      --         OVER(
      --           ORDER BY pay_sheet_id) AS rownum
      --INTO   #tmp_pay_sheet_emp_work_dates
      --FROM   #tmp_gross_lines
	 
	-- SELECT pay_sheet_id, work_start_date, work_end_date FROM #tmp_gross_lines

	 SELECT  DISTINCT Pay_Sheet_Id,Work_Start_Date,DAY(Work_Start_Date) AS dt,
				MONTH(Work_Start_Date) AS dm, YEAR(Work_Start_Date) AS dy
				INTO #generic_dates_stuff_11
                FROM #tmp_gross_lines WHERE work_start_date=work_end_date
				ORDER BY
                Work_Start_Date

	 SELECT pay_sheet_id,
             work_start_date AS min_work_date,
             work_end_date AS max_work_date,
             ROW_NUMBER()
               OVER(
                 ORDER BY pay_sheet_id) AS rownum
      INTO   #tmp_pay_sheet_emp_work_dates
      FROM   #tmp_gross_lines WHERE work_start_date<>work_end_date

	  --DECLARE @V_Pay_Sheets INT
   --   DECLARE @V_Min_Work_Date DATE
   --   DECLARE @V_Max_Work_Date DATE
   --   DECLARE @V_Date_Diff INT
   --   DECLARE @I INT=0
   --   DECLARE @J INT=0
   --   DECLARE @Sql NVARCHAR(MAX);

         CREATE TABLE #generic_dates_stuff_22
        (
           pay_sheet_id    BIGINT,
           work_start_date DATE,
           dt              INT,
           dm              INT,
           dy              INT
        )

      SET @V_Pay_Sheets=(SELECT COUNT(*)
                         FROM   #tmp_pay_sheet_emp_work_dates)

      WHILE @J <= @V_Pay_Sheets
        BEGIN
            SELECT @V_Min_Work_Date = min_work_date,
                   @V_Max_Work_Date = max_work_date
            FROM   #tmp_pay_sheet_emp_work_dates
            WHERE  rownum = @J

            SET @V_Date_Diff= DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date)

            WHILE @I <= @V_Date_Diff
              BEGIN
                 INSERT INTO #generic_dates_stuff_22 
                  SELECT DISTINCT
                         pay_sheet_id,
                         DATEADD(DAY, @I, @V_Min_Work_Date)AS Work_Start_Date,
                         DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
                    FROM   #tmp_pay_sheet_emp_work_dates
                  WHERE  rownum = @J

                  SET @I=@I + 1
              END

            SET @I=0
            SET @J=@J + 1
        END

	;WITH cte AS (SELECT * FROM #generic_dates_stuff_11
	UNION 
	SELECT * FROM #generic_dates_stuff_22)
	SELECT * INTO #generic_dates_stuff	 FROM cte		

	SELECT DISTINCT
             t2.pay_sheet_id,
             DENSE_RANK()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,
             CONCAT(' ', dm, '/', STUFF((SELECT CONCAT(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR XML PATH('')), 1, 1, '')) AS returnval
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2

      SELECT DISTINCT
             pay_sheet_id,
             DENSE_RANK()
               OVER(
                 ORDER BY dy) AS rk,
             CONCAT(STUFF((SELECT CONCAT(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2

      SELECT DISTINCT
             t2.pay_sheet_id,
             STUFF((SELECT CONCAT(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                    ORDER  BY
                     rk
                    FOR XML PATH('')), 1, 1, '') AS work_days
      INTO   #tmp_WorkDays
      FROM   #generic_dates_stuff3 t2

--SELECT DISTINCT Pay_Sheet_Id,t.month,year
--,CONCAT(month, '/', STUFF((SELECT  ', ' + CAST(day AS VARCHAR(max)) [text()]
--         FROM #t 
--         WHERE Pay_Sheet_Id = t.Pay_Sheet_Id
--		 AND month=t.month
--		 AND year=t.year
--		ORDER BY Work_Start_Date
--         FOR XML PATH(''), TYPE)
--        .value('.','NVARCHAR(MAX)'),1,2,' ')) work_days
--		INTO #t1		
--		FROM #t t
--		ORDER BY t.year,t.month


--SELECT DISTINCT Pay_Sheet_Id,
--STUFF((SELECT ', ',CONCAT(CAST(work_days AS VARCHAR(max)),'/',year) AS work_days FROM #t1 t
--		WHERE t.Pay_Sheet_Id=t1.Pay_Sheet_Id
--		ORDER BY Pay_Sheet_Id,year
--         FOR XML PATH(''), TYPE)
--        .value('.','NVARCHAR(MAX)'),1,2,' ') AS work_days
--INTO #temp1 FROM #t1 t1

        --final resultset
      SELECT    #tmp_Iwr_Register.pay_sheet_id AS idpay_sheet,
                #tmp_Iwr_Register.process_center_name,
                #tmp_Iwr_Register.addr_line_1,
                #tmp_Iwr_Register.addr_line_2,
                #tmp_Iwr_Register.addr_city,
                #tmp_Iwr_Register.addr_state,
                #tmp_Iwr_Register.addr_zip,
                #tmp_Iwr_Register.addr_country,
                #tmp_Iwr_Register.phone,
                #tmp_Iwr_Register.am_customer_num,
                #tmp_Iwr_Register.client_id AS idclient,
                #tmp_Iwr_Register.client_name,
                #tmp_Iwr_Register.client_type,
                #tmp_Iwr_Register.proj_name,
                #tmp_Iwr_Register.job_number,
                #tmp_Iwr_Register.project_id AS idproject,
                #tmp_Iwr_Register.project_employee_id AS idproject_employee,
                #tmp_Iwr_Register.eor_employee_id AS ideor_employee,
                #tmp_Iwr_Register.ssn,
                #tmp_Iwr_Register.ssn_masked,
                #tmp_Iwr_Register.payee,
                #tmp_Iwr_Register.emp_address,
                #tmp_Iwr_Register.agent_name,
                #tmp_Iwr_Register.agent_address,
                #tmp_Iwr_Register.corp_name,
                #tmp_Iwr_Register.fed_id,
                #tmp_Iwr_Register.corp_address,
                #tmp_Iwr_Register.is_corp,
                #tmp_Iwr_Register.employee_type,
                #tmp_Iwr_Register.res_state,
                #tmp_Iwr_Register.filing_status,
                #tmp_Iwr_Register.num_allowances,
                #tmp_Iwr_Register.res_statetaxfiling,
                #tmp_Iwr_Register.other_statetaxfiling,
                #tmp_Iwr_Register.pay_date,
				#tmp_Iwr_Register.check_date,
                #tmp_Iwr_Register.invoice_group_id AS idinvoice_group,
                #tmp_Iwr_Register.client_prod_job_num_id,
                #tmp_Iwr_Register.prod_job_num,
                #tmp_Iwr_Register.prod_job_desc,
                #tmp_Iwr_Register.invoices,
                #tmp_Iwr_Register.batches,
                #tmp_Iwr_Register.occ_description,
                #tmp_Iwr_Register.pay_frequency,
                #tmp_Iwr_Register.unionlocal,
                #tmp_Iwr_Register.work_states,
                #tmp_Iwr_Register.min_work_date,
                #tmp_Iwr_Register.max_work_date,
                 t.work_days,
                #tmp_Iwr_Register.ps_payment_id AS idps_payment,
                #tmp_Iwr_Register.payment_type,
                #tmp_Iwr_Register.check_number,
                #tmp_Iwr_Register.check_status,
                #tmp_Iwr_Register.check_amount,
                #tmp_Iwr_Register.dd_amount,
                #tmp_Iwr_Register.aggregate_by,
                #tmp_Iwr_Register.aggregate_by_header,
                #tmp_Iwr_Register.order_by_1,
                #tmp_Iwr_Register.order_by_2,
                #tmp_Iwr_Register.eor_name,
                #tmp_Iwr_Register.logo_path,
                #tmp_Iwr_Register.username,
                #tmp_Iwrc_Tab.pay_type_code,
                #tmp_Iwrc_Tab.work_state,
                #tmp_Iwrc_Tab.pay_units,
                #tmp_Iwrc_Tab.pay_rate,
                #tmp_Iwrc_Tab.pay_gross,
                #tmp_Iwrc_Tab.pay_taxable_gross,
                #tmp_Iwrc_Tab.pay_nontaxable_gross,
                #tmp_Iwrc_Tab.pay_taxable_units,
                #tmp_Iwrc_Tab.pay_nontaxable_units,
                #tmp_Iwrc_Tab.ded_type_code,
                #tmp_Iwrc_Tab.ded_units,
                #tmp_Iwrc_Tab.ded_rate,
                ISNULL(#tmp_Iwrc_Tab.ded_gross, 0) AS ded_gross,
                ISNULL((SELECT SUM(ded_gross)
                        FROM   #tmp_iwrc_tab
                        WHERE  ded_type_code = 'OFF-SETTING GARNISHMENT 1-TIME DEDUCTION'
                               AND pay_sheet_id = #tmp_Iwr_Register.pay_sheet_id
                               AND ded_gross < 0), 0) AS prev_garn_amnt
      FROM      #tmp_iwr_register
	 JOIN #tmp_WorkDays t ON t.Pay_Sheet_Id=#tmp_iwr_register.pay_sheet_id
      LEFT JOIN #tmp_chk_seq ON #tmp_Iwr_Register.pay_sheet_id = #tmp_Chk_Seq.pay_sheet_id
                                AND #tmp_Iwr_Register.ps_payment_id = #tmp_Chk_Seq.ps_payment_id
      LEFT JOIN #tmp_iwrc_tab ON #tmp_Iwr_Register.pay_sheet_id = #tmp_Iwrc_Tab.pay_sheet_id		
      ORDER     BY
        #tmp_Iwr_Register.order_by_1,
        #tmp_Iwr_Register.order_by_2,
        CASE
          WHEN ISNULL(@P_Order_By, 'Check') = 'Check' THEN
            #tmp_Iwr_Register.check_number
          WHEN @P_Order_By = 'Employee Number' THEN
            #tmp_Iwr_Register.ssn
          ELSE
            #tmp_Iwr_Register.payee
        END,
        #tmp_Iwr_Register.payee,
        #tmp_Iwr_Register.pay_date,
        #tmp_Iwr_Register.pay_sheet_id,
        #tmp_Iwr_Register.ps_payment_id,
        #tmp_Iwrc_Tab.rownum

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_IWR_Keys') IS NOT NULL
        DROP TABLE #tmp_iwr_keys

      IF OBJECT_ID('tempdb..#tmp_IWR_Tx') IS NOT NULL
        DROP TABLE #tmp_iwr_tx

      IF OBJECT_ID('tempdb..#tmp_IWRC_Tab') IS NOT NULL
        DROP TABLE #tmp_iwrc_tab

      IF OBJECT_ID('tempdb..#tmp_IWR_Register') IS NOT NULL
        DROP TABLE #tmp_iwr_register

      IF OBJECT_ID('tempdb..#tmp_IWR_Payments') IS NOT NULL
        DROP TABLE #tmp_iwr_payments

      IF OBJECT_ID('tempdb..#tmp_Chk_Seq') IS NOT NULL
        DROP TABLE #tmp_chk_seq

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_check_dd_amount') IS NOT NULL
        DROP TABLE #tmp_check_dd_amount

      IF OBJECT_ID('tempdb..#tmp_concated_fields') IS NOT NULL
        DROP TABLE #tmp_concated_fields

      IF OBJECT_ID('tempdb..#tmp_ps_work_dates') IS NOT NULL
        DROP TABLE #tmp_ps_work_dates

	  IF OBJECT_ID('tempdb..#tmp_WorkDays') IS NOT NULL
        DROP TABLE #tmp_WorkDays

	  IF OBJECT_ID('tempdb..#generic_dates_stuff_11') IS NOT NULL
        DROP TABLE #generic_dates_stuff_11

	  IF OBJECT_ID('tempdb..#generic_dates_stuff_22') IS NOT NULL
        DROP TABLE #generic_dates_stuff_22
  ----------------------------------------------------------------------------------------------------
  END

GO
