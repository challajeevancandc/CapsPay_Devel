SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_labor_distribution] @pOffice            VARCHAR(50),
                                               @P_Client_Id		   VARCHAR(MAX),
                                               @P_Project_Id	   VARCHAR(MAX),
                                               @P_Invoice_Group_From VARCHAR(50),
                                               @P_Invoice_Group_To   VARCHAR(50),
                                               @P_Invoice_From      VARCHAR(50),
                                               @P_Invoice_To        VARCHAR(50),
                                               @P_Batch_From        VARCHAR(50),
                                               @P_Batch_To          VARCHAR(50),
                                               @P_Invoice_Date_From  VARCHAR(50),
                                               @P_Invoice_Date_To    VARCHAR(50),
                                               @P_Work_Date_From     VARCHAR(50),
                                               @P_Work_Date_To       VARCHAR(50),
                                               @P_PrintParams       VARCHAR(1),
                                               @P_Eor               VARCHAR(50),
                                               @P_UserId            VARCHAR(50)
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- This procedure was converted on Wed Feb 18 18:41:41 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
      -- --------------------------------------------------------------------------------
      -- Target DB:  CAPS_PAYROLL
      --
      -- Description:
      --
      -- Params:
      --
      -- Test:	call rp_labor_distribution (NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      --			call rp_labor_distribution (NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, NULL)
      --		
      --
      -- --------------------------------------------------------------------------------
      DECLARE @ParamStr VARCHAR(8000);
      DECLARE @UserName VARCHAR(8000);
	  -----------------------------------------------------------------------------------
	  DECLARE @Sql NVARCHAR(Max);


	  ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings;

      IF OBJECT_ID('tempdb..#tFees') IS NOT NULL
        DROP TABLE #tFees;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult;
	  
	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

	  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      ----------------------------------------------------------------------------------------------------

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

      SET @ParamStr = '';

      IF @pOffice IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Office: ', @pOffice, ';    ');


      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Group: ', @P_Invoice_Group_From);

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_Group_To, ';    ');
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Number: ', @P_Invoice_From);

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_To, ';    ');
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Batch: ', @P_Batch_From);

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Batch_To, ';    ');
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Work Date: ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'));

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      SET @UserName = (SELECT concat(first_Name, ' ', last_name)
                             FROM   CapsPay.Sys_Security_User
                             WHERE  Is_Deleted = 0
                                    AND Security_User_Id = @P_UserId);

      CREATE TABLE #stt_earnings
        (
           idpay_card_gross             BIGINT,
           idpay_card                   BIGINT,
           is_negative_adjustment       SMALLINT,
           idbatch                      BIGINT,
           idinvoice                    BIGINT,
           Batch_Type                   VARCHAR(15),
           invoice_num                  VARCHAR(10),
           invoice_date                 DATE,
           idinvoice_group              BIGINT,
           idtimecard_header            BIGINT,
           idtimecard_day               BIGINT,
           idpay_sheet                  BIGINT,
           pay_sheet_pay_date           DATE,
           tk1_val                      VARCHAR(20),
           tk2_val                      VARCHAR(20),
           tk3_val                      VARCHAR(20),
           tk4_val                      VARCHAR(20),
           tk5_val                      VARCHAR(20),
           tk6_val                      VARCHAR(20),
           tk7_val                      VARCHAR(20),
           tk8_val                      VARCHAR(20),
           tk9_val                      VARCHAR(20),
           tk10_val                     VARCHAR(20),
           pay_multiplier               INT,
           calc_rate                    DECIMAL(20, 6),
           hourly_scale_rate            DECIMAL(20, 6),
           pay_units                    DECIMAL(9, 2),
           pay_amount                   DECIMAL(9, 2),
           regular_hours                DECIMAL(16, 2),
           regular_earnings             DECIMAL(16, 2),
           overtime_hours               DECIMAL(16, 2),
           overtime_earnings            DECIMAL(16, 2),
           vacation_hours               DECIMAL(16, 2),
           vacation_earnings            DECIMAL(16, 2),
           holiday_hours                DECIMAL(16, 2),
           holiday_earnings             DECIMAL(16, 2),
           pension_hours                DECIMAL(9, 2),
           invoice_group_pay_date       DATE,
           work_start_date              DATE,
           work_end_date                DATE,
           work_state                   VARCHAR(20),
           idscheduleoccupation         BIGINT,
           occ_code                     VARCHAR(20),
           occ_description              VARCHAR(128),
           idpay_type                   BIGINT,
           pay_type                     VARCHAR(20),
           pay_type_description         VARCHAR(40),
           pay_type_scale               DECIMAL(16, 4),
           pay_type_is_taxable          SMALLINT,
           pay_type_is_fringeable       SMALLINT,
           pay_type_is_regular_pay      SMALLINT,
           pay_type_is_overtime_pay     SMALLINT,
           pay_type_is_vacation         SMALLINT,
           pay_type_is_holiday          SMALLINT,
           pay_type_is_expense          SMALLINT,
           pay_type_is_session          SMALLINT,
           idunionlocal                 BIGINT,
           union_id                     VARCHAR(20),
           union_description            VARCHAR(255),
           idcontract                   BIGINT,
           contract_name                VARCHAR(128),
           contract_description         VARCHAR(255),
           contract_type                VARCHAR(20),
           idproject_employee           BIGINT,
           ideor_employee               BIGINT,
           eor_employee_last_name       VARCHAR(45),
           eor_employee_first_name      VARCHAR(45),
           eor_employee_middle_initial  VARCHAR(2),
           eor_employee_ssn             VARCHAR(10),
           eor_loan_out_corp_name       VARCHAR(45),
           eor_loan_out_corp_fed_id     VARCHAR(11),
           am_employee_num              VARCHAR(15),
           pay_card_is_corp             SMALLINT,
           ideor                        BIGINT,
           eor_corp_code                VARCHAR(8),
           eor_corp_name                VARCHAR(45),
           idoffice                     BIGINT,
           idoffice_invoice             BIGINT,
           office_process_center_name   VARCHAR(45),
           office_addr_line_1           VARCHAR(45),
           office_addr_line_2           VARCHAR(45),
           office_addr_city             VARCHAR(45),
           office_addr_state            VARCHAR(15),
           office_addr_zip              VARCHAR(10),
           office_addr_country          VARCHAR(25),
           office_phone                 VARCHAR(20),
           idclient                     BIGINT,
           client_name                  VARCHAR(100),
           idcost_group                 BIGINT,
           idproject                    BIGINT,
           proj_name                    VARCHAR(45),
           job_number                   VARCHAR(20),
           idclient_prod_job_num        BIGINT,
           client_prod_job_num          VARCHAR(15),
           client_prod_job_description  VARCHAR(60),
           idsignatory                  BIGINT,
           signatory_number             VARCHAR(10),
           signatory_name               VARCHAR(50),
           is_fringeable                SMALLINT,
           is_checks_printed            SMALLINT,
           is_sent_to_accounting        SMALLINT,
           invoice_group_finalized_date DATE
        );

      CREATE TABLE #stt_billings
        (
           idtimecard_billing          BIGINT,
           idtimecard_header           BIGINT,
           idpay_sheet                 BIGINT,
           pay_sheet_pay_date          DATE,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
           invoice_num                 VARCHAR(10),
           invoice_date                DATE,
           tk1_val                     VARCHAR(20),
           tk2_val                     VARCHAR(20),
           tk3_val                     VARCHAR(20),
           tk4_val                     VARCHAR(20),
           tk5_val                     VARCHAR(20),
           tk6_val                     VARCHAR(20),
           tk7_val                     VARCHAR(20),
           tk8_val                     VARCHAR(20),
           tk9_val                     VARCHAR(20),
           tk10_val                    VARCHAR(20),
           tk1_val_fringe              VARCHAR(20),
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           idfee_type                  BIGINT,
           fee_type                    VARCHAR(50),
           fee_description             VARCHAR(40),
           idoverhead_type             BIGINT,
           idtax_type                  BIGINT,
           tax_type                    VARCHAR(50),
           tax_type_overhead_type      VARCHAR(10),
           tax_type_mastertax_code     VARCHAR(30),
           tax_type_description        VARCHAR(255),
           tax_type_state              VARCHAR(2),
           tax_type_is_employer        SMALLINT,
           tax_type_is_fed             SMALLINT,
           tax_type_is_state           SMALLINT,
           tax_type_is_local           SMALLINT,
           idwc_code                   BIGINT,
           iddeduction_type            BIGINT,
           deduction_type              VARCHAR(20),
           deduction_type_description  VARCHAR(50),
           work_date                   DATE,
           work_state                  VARCHAR(20),
           line_type                   CHAR(1),
           billing_description         VARCHAR(50),
           amount                      DECIMAL(18, 2),
           fee_amount                  DECIMAL(18, 2),
           tax_amount                  DECIMAL(18, 2),
           wc_amount                   DECIMAL(18, 2),
           deduction_amount            DECIMAL(18, 2),
           er_fica                     DECIMAL(18, 2),
           er_medicare                 DECIMAL(18, 2),
           ee_fica                     DECIMAL(18, 2),
           ee_medicare                 DECIMAL(18, 2),
           er_futa                     DECIMAL(18, 2),
           er_suta                     DECIMAL(18, 2),
           ee_futa                     DECIMAL(18, 2),
           ee_suta                     DECIMAL(18, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           idproject_employee          BIGINT,
           ideor_employee              BIGINT,
           pay_card_is_corp            SMALLINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           eor_loan_out_corp_name      VARCHAR(45),
           eor_loan_out_corp_fed_id    VARCHAR(11),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(45),
           office_addr_line_2          VARCHAR(45),
           office_addr_city            VARCHAR(45),
           office_addr_state           VARCHAR(15),
           office_addr_zip             VARCHAR(10),
           office_addr_country         VARCHAR(25),
           office_phone                VARCHAR(20),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           proj_name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           idclient_prod_job_num       BIGINT,
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT
        );

      CREATE TABLE #stt_fringes
        (
           idtc_fringe                 BIGINT,
           idfr_fringe_line            BIGINT,
           idfr_fringe_type            BIGINT,
           idtimecard_header           BIGINT,
           idtimecard_day              BIGINT,
           idpay_sheet                 BIGINT,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
           batch_type                  VARCHAR(15),
           invoice_num                 VARCHAR(10),
           invoice_date                DATE,
           tk1_val                     VARCHAR(20),
           tk2_val                     VARCHAR(20),
           tk3_val                     VARCHAR(20),
           tk4_val                     VARCHAR(20),
           tk5_val                     VARCHAR(20),
           tk6_val                     VARCHAR(20),
           tk7_val                     VARCHAR(20),
           tk8_val                     VARCHAR(20),
           tk9_val                     VARCHAR(20),
           tk10_val                    VARCHAR(20),
           tk1_val_fringe              VARCHAR(20),
           idscheduleoccupation        BIGINT,
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           fringe_type                 VARCHAR(50),
           fringe_sub_type             VARCHAR(50),
           fringe_type_is_vacation     SMALLINT,
           fringe_type_is_holiday      SMALLINT,
           fringe_type_is_pension      SMALLINT,
           fringe_type_is_welfare      SMALLINT,
           fringe_type_is_annuity      SMALLINT,
           fringe_type_is_401k         SMALLINT,
           fringe_type_description     VARCHAR(200),
           fringe_quantity             DECIMAL(13, 4),
           fringe_rate                 DECIMAL(13, 6),
           fringe_multiplier_code      VARCHAR(20),
           fringe_amount               DECIMAL(13, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           idproject_employee          BIGINT,
           ideor_employee              BIGINT,
           pay_card_is_corp            SMALLINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           eor_loan_out_corp_name      VARCHAR(45),
           eor_loan_out_corp_fed_id    VARCHAR(11),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(45),
           office_addr_line_2          VARCHAR(45),
           office_addr_city            VARCHAR(45),
           office_addr_state           VARCHAR(15),
           office_addr_zip             VARCHAR(10),
           office_addr_country         VARCHAR(25),
           office_phone                VARCHAR(20),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           proj_name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           idclient_prod_job_num       BIGINT,
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT,
           fringe_line_pay_to_employee SMALLINT,
           idfr_fringe_rule            BIGINT,
           pay_type_code               VARCHAR(15),
           effective_date              DATE,
           rate_group                  VARCHAR(25),
           idcost_group                BIGINT,
           idcat_type2                 BIGINT
        );

      CREATE TABLE #tEarnings
        (
           idinvoice_group  BIGINT,
           idinvoice        BIGINT,
           ideor_employee   BIGINT,
           idpay_card_gross BIGINT,
           invoice_number   VARCHAR(10),
           invoice_date     DATE,
           company          VARCHAR(100),
           job_name         VARCHAR(50),
           po_number        VARCHAR(20),
           employee_name    VARCHAR(50),
           ssn              VARCHAR(11),
           fed_id           VARCHAR(11),
           employee_company VARCHAR(40),
           union_number     VARCHAR(10),
           cost_code        VARCHAR(100),
           cost_description VARCHAR(40),
           earnings_amount  DECIMAL(16, 2),
           eor_name         VARCHAR(45),
           user_name        VARCHAR(100)
        );

      CREATE TABLE #tFees
        (
           idinvoice_group    BIGINT,
           idInvoice          BIGINT,
           idEor_employee     BIGINT,
           idtimecard_billing BIGINT,
           cost_code          VARCHAR(100),
           fee_amount         DECIMAL(18, 2),
           wc_amount          DECIMAL(18, 2)
        );

      CREATE TABLE #tWorking
        (
           invoice_number   VARCHAR(10),
           invoice_date     DATE,
           company          VARCHAR(100),
           job_name         VARCHAR(50),
           po_number        VARCHAR(20),
           idEor_employee   BIGINT,
           employee_name    VARCHAR(50),
           ssn              VARCHAR(11),
           fed_id           VARCHAR(11),
           employee_company VARCHAR(40),
           union_number     VARCHAR(10),
           cost_code        VARCHAR(100),
           cost_description VARCHAR(40),
           fee_amount       DECIMAL(16, 2),
           paid             DECIMAL(16, 2),
           wc_amount        DECIMAL(16, 2),
           eor_name         VARCHAR(45),
           user_name        VARCHAR(100)
        );

      CREATE TABLE #tResult
        (
           cinvno     VARCHAR(10),
           crectype   VARCHAR(10),
           dinvoice   DATE,
           ccompany   VARCHAR(100),
           cjobname   VARCHAR(50),
           cpono      VARCHAR(20),
           cempname   VARCHAR(50),
           cssn       VARCHAR(11),
           cfedid     VARCHAR(11),
           cempyco    VARCHAR(40),
           cunionno   VARCHAR(10),
           ccostcode  VARCHAR(20),
           ccostdesc  VARCHAR(40),
           nfeeamt    DECIMAL(16, 2),
           npaid      DECIMAL(16, 2),
           nwcamt     DECIMAL(16, 2),
           eor_name   VARCHAR(45),
           user_name  VARCHAR(100),
           parameters VARCHAR(8000)
        );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor IS NULL
        BEGIN
            SELECT cinvno,
                   crectype,
                   dinvoice,
                   ccompany,
                   cjobname,
                   cpono,
                   cempname,
                   cssn,
                   cfedid,
                   cempyco,
                   cunionno,
                   ccostcode,
                   ccostdesc,
                   nfeeamt,
                   npaid,
                   nwcamt,
                   eor_name,
                   user_name,
                   parameters
            FROM   #tResult;

            RETURN;
        END;

      -- CALL rp_stt_earnings(peor, pInvoiceGroup_from, pInvoiceGroup_to, NULL, NULL, pInvoice_from, pInvoice_to, pBatch_from , pBatch_to, NULL, NULL, pOffice, pOffice, NULL, NULL, pClient_from, pClient_to, NULL, NULL, pProject_from, pProject_to, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      -- ;
      EXECUTE CapsPay.rp_stt_earnings_v2
        @P_Eor,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        @pOffice,
        @pOffice,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
		NULL,
		NULL,
        @P_Work_Date_From,
        @P_Work_Date_To,
		NULL,
		NULL

      INSERT INTO #tEarnings
                  (idinvoice_group,
                   idinvoice,
                   ideor_employee,
                   idpay_card_gross,
                   invoice_number,
                   invoice_date,
                   company,
                   job_name,
                   po_number,
                   employee_name,
                   ssn,
                   fed_id,
                   employee_company,
                   union_number,
                   cost_code,
                   cost_description,
                   earnings_amount,
                   eor_name,
                   user_name)
      SELECT e.idinvoice_group,
             e.idinvoice,
             e.ideor_employee,
             e.idpay_card_gross,
             e.invoice_num                                                                                         AS invoice_number,
             e.invoice_date,
             e.client_name                                                                                         AS company,
             e.proj_name                                                                                           AS job_name,
             e.job_number                                                                                          AS po_number,
             concat(e.eor_employee_last_name, ', ', e.eor_employee_first_name, ' ', e.eor_employee_middle_initial) AS employee_name,
             e.eor_employee_ssn                                                                                    AS ssn,
             e.eor_loan_out_corp_fed_id                                                                            AS fed_id,
             e.eor_loan_out_corp_name                                                                              AS employee_company,
             e.idunionlocal                                                                                        AS union_number,
             concat(( CASE
                        WHEN isnull(( e.tk1_val ), '') = '' THEN ''
                        ELSE e.tk1_val
                      END ), ( CASE
                                 WHEN isnull(( e.tk2_val ), '') = '' THEN ''
                                 ELSE concat('|', e.tk2_val)
                               END ), ( CASE
                                          WHEN isnull(( e.tk3_val ), '') = '' THEN ''
                                          ELSE concat('|', e.tk3_val)
                                        END ), ( CASE
                                                   WHEN isnull(( e.tk4_val ), '') = '' THEN ''
                                                   ELSE concat('|', e.tk4_val)
                                                 END ), ( CASE
                                                            WHEN isnull(( e.tk5_val ), '') = '' THEN ''
                                                            ELSE concat('|', e.tk5_val)
                                                          END ), ( CASE
                                                                     WHEN isnull(( e.tk6_val ), '') = '' THEN ''
                                                                     ELSE concat('|', e.tk6_val)
                                                                   END ), ( CASE
                                                                              WHEN isnull(( e.tk7_val ), '') = '' THEN ''
                                                                              ELSE concat('|', e.tk7_val)
                                                                            END ), ( CASE
                                                                                       WHEN isnull(( e.tk8_val ), '') = '' THEN ''
                                                                                       ELSE concat('|', e.tk8_val)
                                                                                     END ), ( CASE
                                                                                                WHEN isnull(( e.tk9_val ), '') = '' THEN ''
                                                                                                ELSE concat('|', e.tk9_val)
                                                                                              END ), ( CASE
                                                                                                         WHEN isnull(( e.tk10_val ), '') = '' THEN ''
                                                                                                         ELSE concat('|', e.tk10_val)
                                                                                                       END ))      AS cost_code,
             cc.cost_group_detail_description                                                                      AS cost_description,
             pay_amount                                                                                            AS earnings_amount,
             eor_corp_name                                                                                         AS eor_name,
             @UserName                                                                                       AS user_name
      FROM   #stt_earnings e
             LEFT JOIN CapsPay.Cl_Client cli
                    ON cli.Client_Id = e.idclient
                       AND cli.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = e.idproject
                       AND proj.Is_Deleted = 0
             LEFT JOIN(SELECT code.Eor_Id AS ideor,
                              code.Cost_Code_Id AS idcost_code,
                              code.tk1_val,
                              code.tk2_val,
                              code.tk3_val,
                              code.tk4_val,
                              code.tk5_val,
                              code.tk6_val,
                              code.tk7_val,
                              code.tk8_val,
                              code.tk9_val,
                              code.tk10_val,
                              code.acct_type           AS cost_code_acct_type,
                              code.description         AS cost_code_description,
                              cost_dtl.description AS cost_group_detail_description,
                              cost_grp.Cost_Group_Id AS idCost_group,
                              cost_grp.cost_group,
                              cost_grp.description        AS cost_group_description,
                              cat.Cat_Type_Id AS idcat_type,
                              cat.cat_type,
                              cat.description          AS cat_type_description
                       FROM   CapsPay.Cc_Cost_Group cost_grp
                              INNER JOIN CapsPay.Cc_Cost_Group_Detail cost_dtl
                                      ON cost_dtl.Cost_Group_Id = cost_grp.Cost_Group_Id
                                         AND cost_dtl.Is_Deleted = 0
                                         AND cost_grp.Is_Deleted = 0
                              INNER JOIN CapsPay.Cc_Cost_Code code
                                      ON code.Cost_Code_Id = cost_dtl.Cost_Code_Id
                                         AND code.Eor_Id = cost_grp.Eor_Id
                                         AND code.Is_Deleted = 0
                              INNER JOIN CapsPay.Cc_Cat_Type cat
                                      ON cat.Cat_Type_Id = cost_dtl.Cat_Type_Id
                                         AND cat.Eor_Id = cost_grp.Eor_Id
                                         AND cat.Is_Deleted = 0
                       WHERE ( isnull(@P_Eor, '') = ''
                                OR @P_Eor = cost_grp.Eor_Id )) cc
                    ON cc.ideor = e.ideor
                       AND cc.idcost_group = COALESCE(cli.Cost_Group_Id, proj.Cost_Group_Id)
                       AND isnull(( cc.tk1_val ), '') = isnull(( e.tk1_val ), '')
      WHERE ( isnull(( @P_Invoice_Date_From ), '') = ''
               OR @P_Invoice_Date_From <= e.invoice_group_pay_date )
            AND ( isnull(( @P_Invoice_Date_To ), '') = ''
                   OR @P_Invoice_Date_To >= e.invoice_group_pay_date )
            AND ( isnull(( @P_Work_Date_From ), '') = ''
                   OR @P_Work_Date_From <= e.work_start_date )
            AND ( isnull(( @P_Work_Date_To ), '') = ''
                   OR @P_Work_Date_To >= e.work_start_date );

      -- CALL rp_stt_billings(peor, pInvoiceGroup_from, pInvoiceGroup_to, NULL, NULL, pInvoice_from, pInvoice_to, pBatch_from , pBatch_to, NULL, NULL, pOffice, pOffice, NULL, NULL, pClient_from, pClient_to, NULL, NULL, pProject_from, pProject_to, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      -- ;
      EXECUTE CapsPay.rp_stt_billings_v2
        @P_Eor,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        @pOffice,
        @pOffice,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Work_Date_From,
        @P_Work_Date_To

      INSERT INTO #tFees
                  (idinvoice_group,
                   idInvoice,
                   idEor_employee,
                   idtimecard_billing,
                   cost_code,
                   fee_amount,
                   wc_amount)
      SELECT idinvoice_group,
             idinvoice,
             ideor_employee,
             idtimecard_billing,
             concat(( CASE
                        WHEN isnull(( tk1_val ), '') = '' THEN ''
                        ELSE tk1_val
                      END ), ( CASE
                                 WHEN isnull(( tk2_val ), '') = '' THEN ''
                                 ELSE concat('|', tk2_val)
                               END ), ( CASE
                                          WHEN isnull(( tk3_val ), '') = '' THEN ''
                                          ELSE concat('|', tk3_val)
                                        END ), ( CASE
                                                   WHEN isnull(( tk4_val ), '') = '' THEN ''
                                                   ELSE concat('|', tk4_val)
                                                 END ), ( CASE
                                                            WHEN isnull(( tk5_val ), '') = '' THEN ''
                                                            ELSE concat('|', tk5_val)
                                                          END ), ( CASE
                                                                     WHEN isnull(( tk6_val ), '') = '' THEN ''
                                                                     ELSE concat('|', tk6_val)
                                                                   END ), ( CASE
                                                                              WHEN isnull(( tk7_val ), '') = '' THEN ''
                                                                              ELSE concat('|', tk7_val)
                                                                            END ), ( CASE
                                                                                       WHEN isnull(( tk8_val ), '') = '' THEN ''
                                                                                       ELSE concat('|', tk8_val)
                                                                                     END ), ( CASE
                                                                                                WHEN isnull(( tk9_val ), '') = '' THEN ''
                                                                                                ELSE concat('|', tk9_val)
                                                                                              END ), ( CASE
                                                                                                         WHEN isnull(( tk10_val ), '') = '' THEN ''
                                                                                                         ELSE concat('|', tk10_val)
                                                                                                       END )) AS cost_code,
             ( CASE
                 WHEN line_type <> 'W' THEN amount
                 ELSE 0
               END )                                                                                          AS fee_amount,
             ( CASE
                 WHEN line_type = 'W' THEN amount
                 ELSE 0
               END )                                                                                          AS wc_amount
      FROM   #stt_billings;

      -- where line_type in ('F','W','R')
      -- CALL rp_stt_fringes(peor, pInvoiceGroup_from, pInvoiceGroup_to, NULL, NULL, pInvoice_from, pInvoice_to, pBatch_from , pBatch_to, NULL, NULL, pOffice, pOffice, NULL, NULL, pClient_from, pClient_to, NULL, NULL, pProject_from, pProject_to, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      -- ;
      EXECUTE CapsPay.rp_stt_fringes_v2
        @P_Eor,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        @pOffice,
        @pOffice,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Work_Date_From,
        @P_Work_Date_To

      INSERT INTO #tFees
                  (idinvoice_group,
                   idInvoice,
                   idEor_employee,
                   idtimecard_billing,
                   cost_code,
                   fee_amount,
                   wc_amount)
      SELECT idinvoice_group,
             idinvoice,
             ideor_employee,
             NULL                                                                                             AS idtimecard_billing,
             concat(( CASE
                        WHEN isnull(( tk1_val ), '') = '' THEN ''
                        ELSE tk1_val
                      END ), ( CASE
                                 WHEN isnull(( tk2_val ), '') = '' THEN ''
                                 ELSE concat('|', tk2_val)
                               END ), ( CASE
                                          WHEN isnull(( tk3_val ), '') = '' THEN ''
                                          ELSE concat('|', tk3_val)
                                        END ), ( CASE
                                                   WHEN isnull(( tk4_val ), '') = '' THEN ''
                                                   ELSE concat('|', tk4_val)
                                                 END ), ( CASE
                                                            WHEN isnull(( tk5_val ), '') = '' THEN ''
                                                            ELSE concat('|', tk5_val)
                                                          END ), ( CASE
                                                                     WHEN isnull(( tk6_val ), '') = '' THEN ''
                                                                     ELSE concat('|', tk6_val)
                                                                   END ), ( CASE
                                                                              WHEN isnull(( tk7_val ), '') = '' THEN ''
                                                                              ELSE concat('|', tk7_val)
                                                                            END ), ( CASE
                                                                                       WHEN isnull(( tk8_val ), '') = '' THEN ''
                                                                                       ELSE concat('|', tk8_val)
                                                                                     END ), ( CASE
                                                                                                WHEN isnull(( tk9_val ), '') = '' THEN ''
                                                                                                ELSE concat('|', tk9_val)
                                                                                              END ), ( CASE
                                                                                                         WHEN isnull(( tk10_val ), '') = '' THEN ''
                                                                                                         ELSE concat('|', tk10_val)
                                                                                                       END )) AS cost_code,
             fringe_amount                                                                                    AS fee_amount,
             0                                                                                                AS wc_amount
      FROM   #stt_fringes;

      INSERT INTO #tWorking
                  (invoice_number,
                   invoice_date,
                   company,
                   job_name,
                   po_number,
                   idEor_employee,
                   employee_name,
                   ssn,
                   fed_id,
                   employee_company,
                   union_number,
                   cost_code,
                   cost_description,
                   fee_amount,
                   paid,
                   wc_amount,
                   eor_name,
                   user_name)
      SELECT e.invoice_number,
             e.invoice_date,
             e.company,
             e.job_name,
             e.po_number,
             e.ideor_employee,
             e.employee_name,
             e.ssn,
             e.fed_id,
             e.employee_company,
             e.union_number,
             e.cost_code,
             e.cost_description,
             f.fee_amount,
             e.earnings_amount AS paid,
             f.wc_amount,
             e.eor_name,
             e.user_name
      FROM  (SELECT idinvoice,
                    ideor_employee,
                    invoice_number,
                    MAX(invoice_date)
                                         /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT invoice_date)*/
                                         AS invoice_date,
                    company,
                    job_name,
                    po_number,
                    employee_name,
                    ssn,
                    fed_id,
                    employee_company,
                    union_number,
                    cost_code,
                    cost_description,
                    SUM(earnings_amount) AS earnings_amount,
                    eor_name,
                    user_name
             FROM   #tEarnings
             GROUP  BY idinvoice,
                       ideor_employee,
                       invoice_number,
                       company,
                       job_name,
                       po_number,
                       employee_name,
                       ssn,
                       fed_id,
                       employee_company,
                       union_number,
                       cost_code,
                       cost_description,
                       eor_name,
                       user_name) e
            LEFT JOIN(SELECT idInvoice,
                             idEor_employee,
                             cost_code,
                             SUM(fee_amount) AS fee_amount,
                             SUM(wc_amount)  AS wc_amount
                      FROM   #tFees
                      GROUP  BY idInvoice,
                                idEor_employee,
                                cost_code) f
                   ON e.idinvoice = f.idinvoice
                      AND e.ideor_employee = f.ideor_employee
                      AND e.cost_code = f.cost_code;

      INSERT INTO #tResult
                  (cinvno,
                   crectype,
                   dinvoice,
                   ccompany,
                   cjobname,
                   cpono,
                   cempname,
                   cssn,
                   cfedid,
                   cempyco,
                   cunionno,
                   ccostcode,
                   ccostdesc,
                   nfeeamt,
                   npaid,
                   nwcamt,
                   eor_name,
                   user_name,
                   parameters)
      SELECT invoice_number,
             '01-empdtl'                                    AS crectype,
             format(CAST(invoice_date AS DATE), 'MM/dd/yy') AS invoice_date,
             company,
             job_name,
             po_number,
             employee_name,
             ssn,
             fed_id,
             employee_company,
             union_number,
             cost_code,
             cost_description,
             fee_amount,
             paid,
             wc_amount,
             eor_name,
             user_name,
             @ParamStr                                 AS parameters
      FROM   #tWorking;

      INSERT INTO #tResult
                  (cinvno,
                   crectype,
                   dinvoice,
                   ccompany,
                   cjobname,
                   cpono,
                   cempname,
                   cssn,
                   cfedid,
                   cempyco,
                   cunionno,
                   ccostcode,
                   ccostdesc,
                   nfeeamt,
                   npaid,
                   nwcamt,
                   eor_name,
                   user_name,
                   parameters)
      SELECT invoice_number,
             '02-codetot'    AS crectype,
             invoice_date,
             company,
             job_name,
             po_number,
             NULL            AS employee_name,
             NULL            AS ssn,
             NULL            AS fed_id,
             employee_company,
             NULL            AS union_number,
             cost_code,
             cost_description,
             SUM(fee_amount) AS fee_amount,
             SUM(paid)       AS paid,
             SUM(wc_amount)  AS wc_amount,
             eor_name,
             user_name,
             @ParamStr  AS parameters
      FROM   #tWorking
      GROUP  BY invoice_number,
                invoice_date,
                company,
                job_name,
                po_number,
                employee_company,
                cost_code,
                cost_description,
                eor_name,
                user_name;

      --,@ParamStr
      SELECT cinvno,
             crectype,
             format(dinvoice, 'M/d/yy') AS dinvoice,
             ccompany,
             cjobname,
             cpono,
             cempname,
             cssn,
             cfedid,
             cempyco,
             cunionno,
             ccostcode,
             ccostdesc,
             nfeeamt,
             npaid,
             nwcamt,
             eor_name,
             user_name,
             parameters
      FROM   #tResult
      ORDER  BY crectype,
                cinvno,
                cempname;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings;

      IF OBJECT_ID('tempdb..#tFees') IS NOT NULL
        DROP TABLE #tFees;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult;

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

	  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;
  ----------------------------------------------------------------------------------------------------	
  END;



