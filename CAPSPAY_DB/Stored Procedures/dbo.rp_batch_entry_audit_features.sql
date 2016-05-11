SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[rp_batch_entry_audit_features] @Pclient_From       VARCHAR(50),
                                                      @Pclient_To         VARCHAR(50),
                                                      @Pproject_From      VARCHAR(50),
                                                      @Pproject_To        VARCHAR(50),
                                                      @Pcpjob_From        VARCHAR(50),
                                                      @Pcpjob_To          VARCHAR(50),
                                                      @Pinvoicegroup_From VARCHAR(50),
                                                      @Pinvoicegroup_To   VARCHAR(50),
                                                      @Pinvoice_From      VARCHAR(50),
                                                      @Pinvoice_To        VARCHAR(50),
                                                      @Pbatch_From        VARCHAR(50),
                                                      @Pbatch_To          VARCHAR(50),
                                                      @Pssn_From          VARCHAR(50),
                                                      @Pssn_To            VARCHAR(50),
                                                      @Pinvoicedate_From  VARCHAR(50),
                                                      @Pinvoicedate_To    VARCHAR(50),
                                                      @Paggregateby       VARCHAR(50),
                                                      @Peor               BIGINT,
                                                      @Puserid            BIGINT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns transaction audit data (header) for a range of parameters
      --              ** Used by both the Internal and Client reports **
      -- Params:      see above
      --
      -- Test:       
  /*
  CALL rp_batch_entry_audit_features (
      null, -- client
      null,
  	null, -- project
      null,
      null, -- CPjob
      null,
      483, -- invoice group
      483,
      null, -- invoice
      null,
      null, -- batch
      null,
      null, -- ssn
      null,
      null, -- Invoice Date
      null, 
      null, -- Aggregate By
      1,
      8);
  */
      --  -----------------------------------
      --  variables
      --  -----------------------------------
      DECLARE @Swgv_Username VARCHAR(255)
      DECLARE @Swgv_Eor_Name VARCHAR(255)
      DECLARE @Swgv_Logo_Path VARCHAR(500)
      DECLARE @Swgv_Cliprod_Count INT

      IF isnull(@Paggregateby, '') = ''
        SET @Paggregateby = 'Paycard'

      SET @Swgv_Username = (SELECT isnull(usr.first_name, '') + ' '
                                   + isnull(usr.last_name, '')
                            FROM   Sys_security_user usr
                            WHERE  usr.idsecurity_user = @Puserid)
      SET @Swgv_Eor_Name = (SELECT corp_name
                            FROM   Aa_eor
                            WHERE  ideor = @Peor
                                   AND deleted = 0)
      SET @Swgv_Logo_Path = (SELECT isnull(logo_path, '')
                             FROM   Aa_eor
                             WHERE  ideor = @Peor
                                    AND deleted = 0)

      IF OBJECT_ID('tempdb..#BEAKeys') IS NOT NULL
        DROP TABLE #beakeys

      IF OBJECT_ID('tempdb..#BEAKeys1') IS NOT NULL
        DROP TABLE #beakeys1

      IF OBJECT_ID('tempdb..#BEAKeys2') IS NOT NULL
        DROP TABLE #beakeys2

      IF OBJECT_ID('tempdb..#BEAKeys3') IS NOT NULL
        DROP TABLE #beakeys3

      IF OBJECT_ID('tempdb..#BEABatch') IS NOT NULL
        DROP TABLE #beabatch

      IF OBJECT_ID('tempdb..#BEATx') IS NOT NULL
        DROP TABLE #beatx

      IF OBJECT_ID('tempdb..#BEATxGarTrust') IS NOT NULL
        DROP TABLE #beatxgartrust

      IF OBJECT_ID('tempdb..#BEAHol') IS NOT NULL
        DROP TABLE #beahol

      IF OBJECT_ID('tempdb..#BEAAgg') IS NOT NULL
        DROP TABLE #beaagg

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table

      CREATE TABLE #beakeys
        (
           idtracking_key_set    BIGINT,
           idproject_employee    BIGINT,
           ideor_employee        BIGINT,
           idbatch               BIGINT,
           idpay_sheet           BIGINT,
           idpay_card            BIGINT,
           startofweek           DATE,
           idclient_prod_job_num BIGINT,
           pay_frequency         VARCHAR(10),
           as_of_date            DATETIME,
           is_suppress_pension   SMALLINT,
           is_corp               SMALLINT,
           idinvoice_group       BIGINT,
           is_dd                 SMALLINT,
           is_paper_less         TINYINT,
           is_features           SMALLINT,
           aggregate_by          VARCHAR(50),
           timecard_type         VARCHAR(5)
        )

      CREATE INDEX Ix_beakeys_ideor_employee
        ON #beakeys(ideor_employee)

      CREATE INDEX Ix_beakeys_idpay_sheet
        ON #beakeys(idpay_sheet)

      CREATE INDEX Ix_beakeys_idpay_card
        ON #beakeys(idpay_card)

      CREATE TABLE #beaagg
        (
           aggregate_by        VARCHAR(50),
           aggregate_by_header VARCHAR(20),
           idinvoice_group     BIGINT,
           client_name         VARCHAR(4000),
           am_customer_num     VARCHAR(4000),
           client_type         VARCHAR(4000),
           proj_name           VARCHAR(4000),
           job_number          VARCHAR(4000),
           description         VARCHAR(4000),
           am_job_num          VARCHAR(4000),
           batches             VARCHAR(4000),
           batch_notes         VARCHAR(4000)
        )

      CREATE INDEX Ix_beaagg_idinvoice_group
        ON #beaagg(idinvoice_group)

      CREATE TABLE #beatx
        (
           idtable               INT IDENTITY,
           idproject_employee    BIGINT DEFAULT NULL,
           idpay_card            BIGINT DEFAULT NULL,
           tx_type               INT DEFAULT '0' NOT NULL,
           union_id              VARCHAR(20) DEFAULT '',
           work_state            VARCHAR(20) DEFAULT NULL,
           loc_code              VARCHAR(50) DEFAULT NULL,
           loc_name              VARCHAR(45) DEFAULT NULL,
           loc_state             VARCHAR(2) DEFAULT NULL,
           contract_type         VARCHAR(20),
           contract_name         VARCHAR(128),
           wcomp_type_code       VARCHAR(15) DEFAULT NULL,
           sort_order            VARCHAR(20) DEFAULT NULL,
           occ_code              VARCHAR(20) DEFAULT NULL,
           occ_description       VARCHAR(255) DEFAULT NULL,
           prod_job_num          VARCHAR(15) DEFAULT '' NOT NULL,
           prod_job_desc         VARCHAR(60) DEFAULT '' NOT NULL,
           work_start_date       DATETIME DEFAULT NULL,
           work_end_date         DATETIME DEFAULT NULL,
           ac_ln1                VARCHAR(Max),
           ac_ln2                VARCHAR(Max),
           tk1_val               VARCHAR(20) DEFAULT NULL,
           tk2_val               VARCHAR(15) DEFAULT NULL,
           tk3_val               VARCHAR(15) DEFAULT NULL,
           tk4_val               VARCHAR(15) DEFAULT NULL,
           tk5_val               VARCHAR(15) DEFAULT NULL,
           tk6_val               VARCHAR(15) DEFAULT NULL,
           tk7_val               VARCHAR(15) DEFAULT NULL,
           tk8_val               VARCHAR(15) DEFAULT NULL,
           tk9_val               VARCHAR(15) DEFAULT NULL,
           tk10_val              VARCHAR(15) DEFAULT NULL,
           cost_code_hdr         VARCHAR(15) DEFAULT '' NOT NULL,
           cost_code             VARCHAR(50) DEFAULT '' NOT NULL,
           payment_type          VARCHAR(63) DEFAULT NULL,
           pay_units             DECIMAL(31, 2) DEFAULT NULL,
           calc_rate             DECIMAL(20, 6) DEFAULT '0.000000' NOT NULL,
           pay_amount            DECIMAL(31, 2) DEFAULT NULL,
           pension_hours         DECIMAL(31, 2) DEFAULT NULL,
           rate_units            VARCHAR(3) DEFAULT NULL,
           is_hide_rate          TINYINT,
           vac_hol_paid          DECIMAL(31, 2) DEFAULT NULL,
           holiday_accrued       DECIMAL(35, 2) DEFAULT '0.00' NOT NULL,
           is_billable_deduction INT DEFAULT '0' NOT NULL,
           hour_units            DECIMAL(31, 2) DEFAULT NULL,
           timecard_type         VARCHAR(5)
        )

      CREATE INDEX Ix_beatx_idpay_card
        ON #beatx(idpay_card)

      CREATE TABLE #beatxtemp
        (
           idconsecutive_group   VARCHAR(10),
           prev_work_end_date    DATE,
           idtable               INT,
           idproject_employee    BIGINT DEFAULT NULL,
           idpay_card            BIGINT DEFAULT NULL,
           tx_type               INT DEFAULT '0' NOT NULL,
           union_id              VARCHAR(20) DEFAULT '',
           work_state            VARCHAR(20) DEFAULT NULL,
           loc_code              VARCHAR(50) DEFAULT NULL,
           loc_name              VARCHAR(45) DEFAULT NULL,
           loc_state             VARCHAR(2) DEFAULT NULL,
           contract_type         VARCHAR(20),
           contract_name         VARCHAR(128),
           wcomp_type_code       VARCHAR(15) DEFAULT NULL,
           sort_order            VARCHAR(20) DEFAULT NULL,
           occ_code              VARCHAR(20) DEFAULT NULL,
           occ_description       VARCHAR(255) DEFAULT NULL,
           prod_job_num          VARCHAR(15) DEFAULT '' NOT NULL,
           prod_job_desc         VARCHAR(60) DEFAULT '' NOT NULL,
           work_start_date       DATETIME DEFAULT NULL,
           work_end_date         DATETIME DEFAULT NULL,
           ac_ln1                VARCHAR(Max),
           ac_ln2                VARCHAR(Max),
           tk1_val               VARCHAR(20) DEFAULT NULL,
           tk2_val               VARCHAR(15) DEFAULT NULL,
           tk3_val               VARCHAR(15) DEFAULT NULL,
           tk4_val               VARCHAR(15) DEFAULT NULL,
           tk5_val               VARCHAR(15) DEFAULT NULL,
           tk6_val               VARCHAR(15) DEFAULT NULL,
           tk7_val               VARCHAR(15) DEFAULT NULL,
           tk8_val               VARCHAR(15) DEFAULT NULL,
           tk9_val               VARCHAR(15) DEFAULT NULL,
           tk10_val              VARCHAR(15) DEFAULT NULL,
           cost_code_hdr         VARCHAR(15) DEFAULT '' NOT NULL,
           cost_code             VARCHAR(50) DEFAULT '' NOT NULL,
           payment_type          VARCHAR(63) DEFAULT NULL,
           pay_units             DECIMAL(31, 2) DEFAULT NULL,
           calc_rate             DECIMAL(20, 6) DEFAULT '0.000000' NOT NULL,
           pay_amount            DECIMAL(31, 2) DEFAULT NULL,
           pension_hours         DECIMAL(31, 2) DEFAULT NULL,
           rate_units            VARCHAR(3) DEFAULT NULL,
           is_hide_rate          TINYINT,
           vac_hol_paid          DECIMAL(31, 2) DEFAULT NULL,
           holiday_accrued       DECIMAL(35, 2) DEFAULT '0.00' NOT NULL,
           is_billable_deduction INT DEFAULT '0' NOT NULL,
           hour_units            DECIMAL(31, 2) DEFAULT NULL,
           timecard_type         VARCHAR(5)
        )

      CREATE INDEX Ix_beatxtemp_idpay_card
        ON #beatxtemp(idpay_card)

      CREATE TABLE #beatxgartrust
        (
           idproject_employee BIGINT DEFAULT NULL,
           idpay_sheet        BIGINT DEFAULT NULL,
           idpay_card         BIGINT DEFAULT NULL,
           work_start_date    DATETIME DEFAULT NULL,
           work_end_date      DATETIME DEFAULT NULL,
           tx_type            INT DEFAULT '0' NOT NULL,
           sort_order         VARCHAR(20) DEFAULT NULL,
           cost_code          VARCHAR(50) DEFAULT '' NOT NULL,
           payment_type       VARCHAR(63) DEFAULT NULL,
           pay_amount         DECIMAL(31, 2) DEFAULT NULL
        )

      CREATE INDEX Ix_beatxgartrust_idpay_card
        ON #beatxgartrust(idpay_card)

      CREATE TABLE #working_table
        (
           idtable                  INT,
           idconsecutive_sets       INT,
           idconsecutive_subset     INT,
           idconsecutive_group_calc INT,
           prev_work_end_date       DATE,
           work_start_date          DATE,
           isexempt                 BIT
        )

      --  -------------------------
      --  Keys
      --  -------------------------
      INSERT #beakeys
      SELECT     COALESCE(MAX(proj.idtracking_key_set), MAX(cli.idtracking_key_set)) AS idTracking_key_set,
                 payCard.idproject_employee,
                 eor_emp.ideor_employee,
                 batch.idbatch,
                 tcHeader.idpay_sheet,
                 payCard.idpay_card,
                 tcHeader.startofweek,
                 isnull(MAX(cliProd.idclient_prod_job_num), 0) AS idclient_prod_job_num,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, COALESCE(MAX(sheet.pay_frequency), MAX(eor_emp.pay_frequency))), '') = '' THEN
                     'W'
                   ELSE
                     COALESCE(MAX(sheet.pay_frequency), MAX(eor_emp.pay_frequency))
                 END AS pay_frequency,
                 CASE
                   WHEN MAX(inv_grp.pay_date) IS NULL THEN
                     GETDATE()
                   ELSE
                     CONVERT(VARCHAR, MAX(inv_grp.pay_date))
                     + ' 23:59:59'
                 END AS as_of_date,
                 CASE
                   WHEN isnull(MAX(cli.is_force_no_fringe_calc), 0) = 1
                         OR isnull(MAX(tcHeader.is_no_pension), 0) = 1 THEN
                     1
                   ELSE
                     0
                 END AS is_suppress_pension,
                 payCard.is_corp,
                 isnull(inv_grp.idinvoice_group, 0) AS idInvoice_group,
                 CASE
                   WHEN MAX(eor_emp.is_direct_deposit) = 1 THEN
                     1
                   ELSE
                     0
                 END AS is_DD,
                 iif(MAX(emp_payment.is_paperless_check_stub) = 1
                     AND MAX(eor_emp.is_direct_deposit) = 1, 1, 0) AS is_paper_less,
                 CASE
                   WHEN UPPER(RTRIM(LTRIM(MAX(tks.set_name)))) = 'FEATURES' THEN
                     1
                   ELSE
                     0
                 END AS is_features,
                 CASE
                   WHEN @Paggregateby = 'Paycard' THEN
                     CAST(payCard.idpay_card AS CHAR)
                   WHEN @Paggregateby = 'Batch' THEN
                     CAST(batch.idbatch AS CHAR)
                   WHEN @Paggregateby = 'Invoice' THEN
                     CONVERT(VARCHAR, MAX(inv.invoice_num))
                   WHEN @Paggregateby = 'CPJN' THEN
                     CONVERT(VARCHAR, isnull(MAX(cliProd.idclient_prod_job_num), 0))
                   WHEN @Paggregateby = 'Project' THEN
                     MAX(proj.proj_name)
                   ELSE
                     CAST(payCard.idpay_card AS CHAR)
                 END AS aggregate_by,
                 tcHeader.timecard_type
      FROM       Pc_pay_card payCard
      INNER JOIN Pa_batch batch ON payCard.idbatch = batch.idbatch
                                   AND batch.deleted = 0
      INNER JOIN Tc_timecard_header tcHeader ON payCard.idtimecard_header = tcHeader.idtimecard_header
                                                AND tcHeader.deleted = 0
      INNER JOIN Cl_project proj ON batch.idproject = proj.idproject
      INNER JOIN Cl_client cli ON proj.idclient = cli.idclient
      INNER JOIN Em_project_employee proj_emp ON payCard.idproject_employee = proj_emp.idproject_employee
      INNER JOIN Em_employee emp ON proj_emp.idemployee = emp.idemployee
      LEFT JOIN  Ps_pay_sheet sheet ON tcHeader.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN Eo_eor_employee eor_emp ON COALESCE(sheet.ideor_employee, payCard.ideor_employee, emp.ideor_employee) = eor_emp.ideor_employee
                                            AND eor_emp.deleted = 0
      LEFT JOIN  Pr_invoice inv ON batch.idinvoice = inv.idinvoice
                                   AND inv.deleted = 0
      LEFT JOIN  Pr_invoice_group inv_grp ON inv.idinvoice_group = inv_grp.idinvoice_group
                                             AND inv_grp.deleted = 0
      LEFT JOIN  Cl_client_prod_job_num cliProd ON tcHeader.idclient_prod_job_num = cliProd.idclient_prod_job_num
                                                   AND cliProd.deleted = 0
      LEFT JOIN  Su_tracking_key_set tks ON COALESCE(proj.idtracking_key_set, cli.idtracking_key_set) = tks.idtracking_key_set
      LEFT JOIN  Eo_eor_employee_payment emp_payment ON emp_payment.ideor_employee = eor_emp.ideor_employee
                                                        AND emp_payment.deleted = 0
      WHERE      (@Pbatch_From IS NULL
                   OR (batch.idbatch >= @Pbatch_From
                       AND batch.idbatch <= @Pbatch_To))
                 AND (@Pinvoicegroup_From IS NULL
                       OR (inv_grp.idinvoice_group >= @Pinvoicegroup_From
                           AND inv_grp.idinvoice_group <= @Pinvoicegroup_To))
                 AND (@Pinvoice_From IS NULL
                       OR (inv.invoice_num >= @Pinvoice_From
                           AND inv.invoice_num <= @Pinvoice_To))
                 AND (@Pssn_From IS NULL
                       OR (eor_emp.ssn >= @Pssn_From
                           AND eor_emp.ssn <= @Pssn_To))
                 AND (@Pclient_From IS NULL
                       OR (cli.am_customer_num >= @Pclient_From
                           AND cli.am_customer_num <= @Pclient_To))
                 AND (@Pproject_From IS NULL
                       OR (proj.proj_name >= @Pproject_From
                           AND proj.proj_name <= @Pproject_To))
                 AND (@Pcpjob_From IS NULL
                       OR (cliProd.prod_job_num >= @Pcpjob_From
                           AND cliProd.prod_job_num <= @Pcpjob_To))
                 AND ((@Pinvoicedate_From IS NULL
                        OR (inv_grp.pay_date >= @Pinvoicedate_From
                            AND inv_grp.pay_date <= @Pinvoicedate_To))
                       OR (@Pinvoicedate_From IS NULL
                            OR (batch.pay_date >= @Pinvoicedate_From
                                AND batch.pay_date <= @Pinvoicedate_To)))
                 AND eor_emp.ideor = @Peor
                 AND payCard.deleted = 0
      GROUP      BY
        payCard.idpay_card,
        payCard.idproject_employee,
        eor_emp.ideor_employee,
        batch.idbatch,
        tcHeader.idpay_sheet,
        tcHeader.startofweek,
        tcHeader.timecard_type,
        payCard.is_corp,
        inv_grp.idinvoice_group

      --	update is_DD if DD payment exists
      UPDATE #beakeys
      SET    is_dd = 1,
             is_paper_less = sheet.is_paper_less
      FROM   #beakeys k
             INNER JOIN Dbo.Ps_pay_sheet sheet ON sheet.idpay_sheet = k.idpay_sheet
                                                  AND sheet.deleted = 0
             INNER JOIN Ps_payment pay ON k.idpay_sheet = pay.idpay_sheet
                                          AND pay.payment_type = 'D'
                                          AND pay.deleted = 0;

      --  create copies for the sub-queries later
      SELECT TOP 0 *
      INTO   #beakeys1
      FROM   #beakeys

      INSERT #beakeys1
      SELECT *
      FROM   #beakeys

      SELECT TOP 0 *
      INTO   #beakeys2
      FROM   #beakeys

      INSERT #beakeys2
      SELECT *
      FROM   #beakeys

      SELECT TOP 0 *
      INTO   #beakeys3
      FROM   #beakeys

      INSERT #beakeys3
      SELECT *
      FROM   #beakeys

      SELECT DISTINCT
             idbatch
      INTO   #beabatch
      FROM   #beakeys

      CREATE INDEX Ix_beabatch_idbatch
        ON #beabatch(idbatch)

      --  ---------------------------------
      --  transactions: earnings
      --  ---------------------------------
      INSERT #beatx
      SELECT     #beakeys.idproject_employee,
                 #beakeys.idpay_card,
                 1 AS tx_type,
                 unionlocal.union_id,
                 pcGross.work_state,
                 CASE
                   WHEN MAX(payType.is_show_hours) = 1 THEN
                     COALESCE(MAX(pcGross.expense_location), location.loc_code)
                   ELSE
                     location.loc_code
                 END AS loc_code,
                 CASE
                   WHEN MAX(payType.is_show_hours) = 1 THEN
                     ''
                   ELSE
                     location.loc_name
                 END AS loc_name,
                 CASE
                   WHEN MAX(payType.is_show_hours) = 1 THEN
                     ''
                   ELSE
                     location.loc_state
                 END AS loc_state,
                 hgContract.contract_type,
                 hgContract.contract_name,
                 hgScheduleOcc.wcomp_type_code,
                 COALESCE(payType.sort_order, pcGross.am_pay_code) AS sort_order,
                 COALESCE(MAX(hgScheduleOcc.occ_code), MAX(pcGross.occ_code), '') AS occ_code,
                 COALESCE(MAX(hgScheduleOcc.description), MAX(pcGross.occ_description), '') AS occ_description,
                 isnull(cliProd.prod_job_num, '') AS prod_job_num,
                 isnull(MAX(cliProd.description), '') AS prod_job_desc,
                 CAST(pcGross.work_start_date AS DATE) AS work_start_date,
                 CAST(pcGross.work_end_date AS DATE) AS work_end_date,
                 REPLACE(('<SPAN STYLE="white-space: pre">' + CASE WHEN isnull(MAX(tks.tk1_name), '') = '' THEN '' ELSE MAX(tks.tk1_name)+' : <b>'+ LEFT(COALESCE(tcga.tk1_val, pcGross.tk1_val, '') +
                          REPLICATE ('^', 20
                          ), 20)
                          +
                                  '</b>' END + CASE WHEN isnull ( MAX(tks.tk2_name), '') = '' THEN '' ELSE MAX(tks.tk2_name) +' : <b>'+ LEFT(isnull(tcga.tk2_val, pcGross.tk2_val) + REPLICATE('^', 20),
                          20) +
                          '</b>' END
                          + CASE WHEN isnull(MAX(tks.tk3_name), '') = '' THEN '' ELSE MAX(tks.tk3_name) +' : <b>'+ LEFT(isnull(tcga.tk3_val, pcGross.tk3_val) + REPLICATE('^', 20), 20) +'</b>' END +
                          CASE
                          WHEN
                                  isnull(MAX(tks.tk4_name), '') = '' THEN '' ELSE MAX(tks.tk4_name) +' : <b>'+ LEFT(isnull(tcga.tk4_val, pcGross.tk4_val) + REPLICATE('^', 20), 20) +'</b>' END + CASE
                          WHEN
                          isnull(MAX(
                          tks.tk5_name), '') = ''
                                  THEN '' ELSE MAX(tks.tk5_name)+' : <b>'+ LEFT( isnull(tcga.tk5_val, pcGross.tk5_val) + REPLICATE('^', 20), 20) +'</b>' END + '</SPAN>'), '^', '&nbsp;') AS AC_ln1,
                 REPLACE(('<SPAN STYLE="white-space: pre">' + CASE WHEN isnull(MAX(tks.tk6_name), '') = '' THEN '' ELSE MAX(tks.tk6_name) +' : <b>'+ LEFT(isnull(tcga.tk6_val, pcGross.tk6_val) +
                          REPLICATE(
                          '^', 20), 20
                          ) +
                                  '</b>' END + CASE WHEN isnull (MAX(tks.tk7_name), '') = '' THEN '' ELSE MAX(tks.tk7_name)+' : <b>'+ LEFT(isnull(tcga.tk7_val, pcGross.tk7_val) + REPLICATE('^', 20),
                          20)
                          +
                          '</b>' END
                          + CASE WHEN isnull(MAX(tks.tk8_name), '') = '' THEN '' ELSE MAX(tks.tk8_name)+' : <b>'+ LEFT(isnull(tcga.tk8_val, pcGross.tk8_val) + REPLICATE('^', 20), 20) +'</b>' END +
                          CASE
                          WHEN
                                  isnull(MAX(tks.tk9_name), '') = '' THEN '' ELSE MAX(tks.tk9_name) +' : <b>'+ LEFT(isnull(tcga.tk9_val, pcGross.tk9_val) + REPLICATE('^', 20), 20) +'</b>' END + CASE
                          WHEN
                          isnull(MAX(
                          tks.tk10_name), '') = ''
                                  THEN '' ELSE MAX(tks.tk10_name) + ' : <b>'+ LEFT (isnull(tcga.tk10_val, pcGross.tk10_val) + REPLICATE('^', 20), 20) +'</b>' END + '</SPAN>'), '^', '&nbsp;') AS AC_ln2
                 ,
                 COALESCE(tcga.tk1_val, pcGross.tk1_val, '') AS tk1_val,
                 isnull(tcga.tk2_val, pcGross.tk2_val) AS tk2_val,
                 isnull(tcga.tk3_val, pcGross.tk3_val) AS tk3_val,
                 isnull(tcga.tk4_val, pcGross.tk4_val) AS tk4_val,
                 isnull(tcga.tk5_val, pcGross.tk5_val) AS tk5_val,
                 isnull(tcga.tk6_val, pcGross.tk6_val) AS tk6_val,
                 isnull(tcga.tk7_val, pcGross.tk7_val) AS tk7_val,
                 isnull(tcga.tk8_val, pcGross.tk8_val) AS tk8_val,
                 isnull(tcga.tk9_val, pcGross.tk9_val) AS tk9_val,
                 isnull(tcga.tk10_val, pcGross.tk10_val) AS tk10_val,
                 isnull(MAX(tks.tk1_name), '') AS cost_code_hdr,
                 COALESCE(tcga.tk1_val, pcGross.tk1_val, '') AS cost_code,
                 iif(#beakeys.timecard_type = 'HRC', MAX(payType.pay_type) + ' - '
                                                     + MAX(payType.description), COALESCE(MAX(pcGross.pay_type_code), MAX(payType.pay_type))
                                                                                 + ' - ' + MAX(payType.description)) AS payment_type,
                 --COALESCE(MAX(pcGross.pay_type_code), MAX(payType.pay_type))
                 --+ ' - ' + MAX(payType.description) AS payment_type,
                 CASE
                   WHEN MAX(payType.is_show_hours) = 0 THEN
                     SUM(COALESCE(tcga.split_hours, pcGross.pay_units, 0))
                   ELSE
                     0
                 END AS pay_units,
                 pcGross.calc_rate,
                 SUM(COALESCE(tcga.split_gross, pcGross.pay_amount, 0)) AS pay_amount,
                 CASE
                   WHEN MAX(is_suppress_pension) = 1 THEN
                     NULL
                   ELSE
                     SUM(isnull(pcGross.pension_hours, 0))
                 END AS pension_hours,
                 iif(#beakeys.timecard_type = 'HRC', 'H', pcGross.rate_units) AS rate_units,
                 pcGross.is_hide_rate,
                 --    SUM(IF(IFNULL(payType.is_holiday,0) = 1 OR IFNULL(payType.is_vacation,0) = 1, IFNULL(pcGross.pay_amount,0), 0)) AS vac_hol_paid,
                 SUM(CONVERT(INT, CASE
                                    WHEN isnull(payType.is_vacation, 0) = 1 THEN
                                      isnull(pcGross.pay_amount, 0)
                                    ELSE
                                      0
                                  END)) AS vac_hol_paid,
                 isnull(MAX(hol.holiday_accrued), 0) AS holiday_accrued,
                 0 AS is_billable_deduction,
                 CASE
                   WHEN MAX(payType.is_show_hours) = 1 THEN
                     SUM(COALESCE(tcga.split_hours, pcGross.pay_units, 0))
                   ELSE
                     0
                 END AS hour_units,
                 #beakeys.timecard_type
      FROM       #beakeys
      INNER JOIN Pc_pay_card_gross pcGross ON #beakeys.idpay_card = pcGross.idpay_card
                                              AND pcGross.deleted = 0
      INNER JOIN Pr_pay_type payType ON pcGross.idpay_type = payType.idpay_type
                                        AND payType.deleted = 0
      LEFT JOIN  Su_location location ON pcGross.idlocation = location.idlocation
      LEFT JOIN  Ax_union_local unionlocal ON pcGross.idunionlocal = unionlocal.idunionlocal
      LEFT JOIN  Hg_schedule_occupation hgScheduleOcc ON pcGross.idscheduleoccupation = hgScheduleOcc.idscheduleoccupation
      LEFT JOIN  Hg_contract hgContract ON pcGross.idcontract = hgContract.idcontract
      LEFT JOIN  Su_tracking_key_set tks ON #beakeys.idtracking_key_set = tks.idtracking_key_set
      LEFT JOIN  Dbo.Tc_timecard_gross_alloc tcga ON tcga.timecard_gross_id = pcGross.idtimecard_gross
                                                     AND tcga.is_deleted = 0
      LEFT JOIN  (SELECT     #beakeys2.idpay_card,
                             SUM(isnull(tf.fringe_amount, 0)) AS holiday_accrued
                  FROM       #beakeys2
                  INNER JOIN Pc_pay_card payCard ON #beakeys2.idpay_card = payCard.idpay_card
                                                    AND payCard.deleted = 0
                  INNER JOIN Tc_fringe tf ON payCard.idtimecard_header = tf.idtimecard_header
                                             AND 0 = tf.deleted
                  INNER JOIN Fr_fringe_line fl ON tf.idfr_fringe_line = fl.idfr_fringe_line
                  INNER JOIN Fr_fringe_type ft ON fl.idfr_fringe_type = ft.idfr_fringe_type
                  WHERE      ft.is_holiday = 1
                             AND fl.pay_to_employee = 0
                  GROUP      BY
                   #beakeys2.idpay_card) hol ON #beakeys.idpay_card = hol.idpay_card
      LEFT JOIN  Cl_client_prod_job_num cliProd ON pcGross.idclient_prod_job_num = cliProd.idclient_prod_job_num
                                                   AND cliProd.deleted = 0
      WHERE      (@Pcpjob_From IS NULL
                   OR (cliProd.prod_job_num >= @Pcpjob_From
                       AND cliProd.prod_job_num <= @Pcpjob_To))
      GROUP      BY
        #beakeys.idproject_employee,
        #beakeys.idpay_card,
        #beakeys.timecard_type,
        pcGross.work_start_date,
        pcGross.work_end_date,
        unionlocal.union_id,
        location.loc_code,
        pcGross.work_state,
        hgContract.contract_type,
        hgContract.contract_name,
        COALESCE(pcGross.g_guarantee_hours, hgScheduleOcc.guarantee_hours),
        hgScheduleOcc.guarantee_days,
        hgScheduleOcc.wcomp_type_code,
        COALESCE(payType.sort_order, pcGross.am_pay_code),
        COALESCE(hgScheduleOcc.occ_code, pcGross.occ_code, ''),
        pcGross.hourly_pay_rate,
        pcGross.hourly_ot_rate,
        pcGross.pay_rate,
        cliProd.prod_job_num,
        pcGross.calc_rate,
        pcGross.multiplier,
        pcGross.rate_units,
        pcGross.is_hide_rate,
        location.loc_name,
        location.loc_state,
        COALESCE(tcga.tk1_val, pcGross.tk1_val, ''),
        isnull(tcga.tk2_val, pcGross.tk2_val),
        isnull(tcga.tk3_val, pcGross.tk3_val),
        isnull(tcga.tk4_val, pcGross.tk4_val),
        isnull(tcga.tk5_val, pcGross.tk5_val),
        isnull(tcga.tk6_val, pcGross.tk6_val),
        isnull(tcga.tk7_val, pcGross.tk7_val),
        isnull(tcga.tk8_val, pcGross.tk8_val),
        isnull(tcga.tk9_val, pcGross.tk9_val),
        isnull(tcga.tk10_val, pcGross.tk10_val)

      INSERT INTO #beatxtemp
      SELECT NULL,
             NULL,
             *
      FROM   #beatx

      INSERT INTO #working_table
      SELECT idtable,
             idconsecutive_group,
             row_number()
               OVER(
                 Partition BY idconsecutive_group
                 ORDER BY work_start_date),
             idconsecutive_group,
             prev_work_end_date,
             work_start_date,
             /*for features reports no restriction of is_exempt*/
             1 AS isExempt
      FROM   (SELECT idtable,
                     dense_rank()
                       OVER(
                         ORDER BY idproject_employee, idpay_card, tx_type, union_id, work_state, loc_code, loc_name, loc_state, contract_type, contract_name, wcomp_type_code, sort_order, occ_code,
                       occ_description,
                       prod_job_num, prod_job_desc, ac_ln1, ac_ln2, tk1_val, tk2_val, tk3_val, tk4_val, tk5_val, tk6_val, tk7_val, tk8_val, tk9_val, tk10_val, cost_code_hdr, cost_code, payment_type,
                       calc_rate,
                       rate_units,
                       is_hide_rate, is_billable_deduction, timecard_type) AS idConsecutive_group,
                     a.prev_work_end_date,
                     a.work_start_date,
                     a.occ_description
              FROM   (SELECT lag(work_end_date)
                               OVER(
                                 Partition BY idproject_employee, idpay_card, tx_type, union_id, work_state, loc_code, loc_name, loc_state, contract_type, contract_name, wcomp_type_code, sort_order,
                               occ_code,
                               occ_description,
                               prod_job_num, prod_job_desc, ac_ln1, ac_ln2, tk1_val, tk2_val, tk3_val, tk4_val, tk5_val, tk6_val, tk7_val, tk8_val, tk9_val, tk10_val, cost_code_hdr, cost_code,
                               payment_type,
                               calc_rate,
                               rate_units,
                               is_hide_rate, is_billable_deduction, timecard_type
                                 ORDER BY work_start_date, work_end_date, idtable) AS prev_work_end_date,
                             *
                      FROM   #beatx) AS a) AS temp1;

      EXEC rp_consecutive_day_grouping

      UPDATE #beatxtemp
      SET    idconsecutive_group = #working_table.idconsecutive_group_calc
      FROM   #beatxtemp
             JOIN #working_table ON #beatxtemp.idtable = #working_table.idtable

      ----------------------------------------------------------
      TRUNCATE TABLE #beatx;

      INSERT INTO #beatx
      SELECT idproject_employee,
             idpay_card,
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
             SUM(pension_hours) pension_hours,
             rate_units,
             is_hide_rate,
             SUM(vac_hol_paid) vac_hol_paid,
             SUM(holiday_accrued) holiday_accrued,
             is_billable_deduction,
             SUM(hour_units) hour_units,
             timecard_type
      FROM   #beatxtemp
      GROUP  BY
        idproject_employee,
        idpay_card,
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
        idconsecutive_group

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  ----------------------
      --  transactions: deductions
      --  ----------------------
      --  Regular
      INSERT #beatx
             (idproject_employee,
              idpay_card,
              work_start_date,
              work_end_date,
              tx_type,
              is_billable_deduction,
              sort_order,
              cost_code,
              payment_type,
              pay_amount)
      SELECT     #beakeys.idproject_employee,
                 #beakeys.idpay_card,
                 NULL,
                 NULL,
                 2 AS tx_type,
                 isnull(MAX(ded_type.is_billable_deduction), 0),
                 100000 AS sort_order,--    ded_type.sort_order,
                 CASE WHEN MAX(ded.tk1_val) = '' THEN '' ELSE isnull(MAX(ded.tk1_val), '') END + CASE WHEN isnull(MAX(ded.tk2_val), '') > '' THEN ' | '+MAX(ded.tk2_val) ELSE '' END + CASE WHEN isnull(
                 MAX(
                 ded.tk3_val), '') > '' THEN ' | '+MAX(ded.tk3_val) ELSE '' END + CASE WHEN isnull(MAX(ded.tk4_val), '') > '' THEN ' | '+MAX(ded.tk4_val) ELSE '' END + CASE WHEN
                 isnull(MAX(ded.tk5_val),
                 '')
                 > '' THEN
                 ' |'+MAX(
                 ded.tk5_val) ELSE '' END + CASE WHEN isnull(MAX(ded.tk6_val), '') > '' THEN ' | '+MAX(ded.tk6_val) ELSE '' END + CASE WHEN isnull(MAX(ded.tk7_val), '') > '' THEN
                 ' | '+MAX(ded.tk7_val)
                 ELSE
                 '' END +
                 CASE WHEN isnull(MAX(ded.tk8_val), '') > '' THEN ' | '+MAX(ded.tk8_val) ELSE '' END + CASE WHEN isnull(MAX(ded.tk9_val), '') > '' THEN ' | '+MAX(ded.tk9_val) ELSE '' END + CASE WHEN
                 isnull(MAX(ded.tk10_val), '') > '' THEN ' | '+MAX(ded.tk10_val) ELSE '' END AS cost_code,
                 ded_type.deduction_type + ' - '
                 + ded_type.description AS payment_type,
                 SUM(isnull(ded.amount, 0)) AS pay_amount
      FROM       #beakeys
      INNER JOIN Pc_pay_card payCard ON #beakeys.idpay_card = payCard.idpay_card
                                        AND payCard.deleted = 0
      INNER JOIN Tc_timecard_deduction ded ON payCard.idtimecard_header = ded.idtimecard_header
                                              AND ded.deleted = 0
                                              AND ded.is_not_taken = 0
      INNER JOIN Pr_deduction_type ded_type ON ded.iddeduction_type = ded_type.iddeduction_type
      LEFT JOIN  Eo_eor_employee_deduction emp_ded ON ded.ideor_employee_deduction = emp_ded.ideor_employee_deduction
      GROUP      BY
        #beakeys.idproject_employee,
        #beakeys.idpay_card,
        ded_type.deduction_type + ' - '
        + ded_type.description

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  Garnishments
      INSERT #beatxgartrust
             (idproject_employee,
              idpay_sheet,
              idpay_card,
              work_start_date,
              work_end_date,
              tx_type,
              sort_order,
              cost_code,
              payment_type,
              pay_amount)
      SELECT     #beakeys.idproject_employee,
                 #beakeys.idpay_sheet,
                 #beakeys.idpay_card,
                 NULL,
                 NULL,
                 2 AS tx_type,
                 300000 AS sort_order,--    eor_garn.sort_order,
                 '' AS cost_code,
                 eo_garn.garnishment_type + isnull(' - '+CASE WHEN COALESCE(eo_garn.case_identifier, eo_garn.order_identifier) = '' THEN NULL ELSE COALESCE(eo_garn.case_identifier,
                 eo_garn.order_identifier)
                 END, '')
                 AS payment_type,
                 SUM(isnull(ded.amount, 0)) AS pay_amount
      FROM       #beakeys
      INNER JOIN Ps_pay_sheet sheet ON #beakeys.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN Ps_deduction ded ON sheet.idpay_sheet = ded.idpay_sheet
                                     AND ded.deleted = 0
      INNER JOIN Eo_eor_employee_garnishment eo_garn ON ded.ideor_employee_garnishment = eo_garn.ideor_employee_garnishment
      GROUP      BY
        #beakeys.idproject_employee,
        #beakeys.idpay_sheet,
        #beakeys.idpay_card,
        eo_garn.garnishment_type + isnull(' - '+CASE WHEN COALESCE(eo_garn.case_identifier, eo_garn.order_identifier) = '' THEN NULL ELSE COALESCE(eo_garn.case_identifier, eo_garn.order_identifier)
      END,
      '')

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  Trust Funds
      INSERT #beatxgartrust
             (idproject_employee,
              idpay_sheet,
              idpay_card,
              work_start_date,
              work_end_date,
              tx_type,
              sort_order,
              cost_code,
              payment_type,
              pay_amount)
      SELECT     #beakeys.idproject_employee,
                 #beakeys.idpay_sheet,
                 #beakeys.idpay_card,
                 NULL,
                 NULL,
                 2 AS tx_type,
                 400000 AS sort_order,
                 '' AS cost_code,
                 'Trust Fund' + isnull(' - '+CASE WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN NULL ELSE COALESCE(vendor2.vendor_name, vendor.vendor_name) END, '') AS payment_type,
                 SUM(isnull(ded.amount, 0)) AS pay_amount
      FROM       #beakeys
      INNER JOIN Ps_pay_sheet sheet ON #beakeys.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN Ps_deduction ded ON sheet.idpay_sheet = ded.idpay_sheet
                                     AND ded.deleted = 0
      INNER JOIN Eo_eor_employee_minor_trust_fund eo_trust ON ded.ideor_employee_minor_trust_fund = eo_trust.ideor_employee_minor_trust_fund
      LEFT JOIN  Pr_vendor vendor ON eo_trust.idpr_vendor = vendor.idpr_vendor
      LEFT JOIN  Pr_vendor vendor2 ON eo_trust.idpr_vendor2 = vendor2.idpr_vendor
      GROUP      BY
        #beakeys.idproject_employee,
        #beakeys.idpay_sheet,
        #beakeys.idpay_card,
        'Trust Fund' + isnull(' - '+CASE WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN NULL ELSE COALESCE(vendor2.vendor_name, vendor.vendor_name) END, '')

      INSERT #beatx
             (idproject_employee,
              idpay_card,
              work_start_date,
              work_end_date,
              tx_type,
              sort_order,
              cost_code,
              payment_type,
              pay_amount)
      SELECT idproject_employee,
             MAX(idpay_card) AS idPay_card,
             NULL,
             NULL,
             2 AS tx_type,
             sort_order,
             '' AS cost_code,
             payment_type,
             pay_amount
      FROM   #beatxgartrust
      GROUP  BY
        idpay_sheet,
        idproject_employee,
        sort_order,
        payment_type,
        pay_amount;

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  Vac and Holiday accruals - redux
      SELECT #beatx.idpay_card,
             MAX(vac_hol_paid) AS vac_hol_paid,
             MAX(holiday_accrued) AS holiday_accrued
      INTO   #beahol
      FROM   #beatx
      GROUP  BY
        #beatx.idpay_card

      CREATE INDEX Ix_beahol_idpay_card
        ON #beahol(idpay_card)

      --  set all rows to the same value
      UPDATE #beatx
      SET    vac_hol_paid = isnull(#beahol.vac_hol_paid, 0),
             holiday_accrued = isnull(#beahol.holiday_accrued, 0)
      FROM   #beatx
             INNER JOIN #beahol ON #beatx.idpay_card = #beahol.idpay_card

      --  is this a cliProd-- type report?
      SET @Swgv_Cliprod_Count = (SELECT COUNT(DISTINCT prod_job_num)
                                 FROM   #beatx
                                 WHERE  prod_job_num != '')

      --
      --	-------------------------------------
      --	allowances for res state, work states
      --	-------------------------------------
      IF OBJECT_ID('tempdb..#zz_ig_employee_states') IS NOT NULL
        DROP TABLE #zz_ig_employee_states

      CREATE TABLE #zz_ig_employee_states
        (
           ideor_employee BIGINT,
           state          VARCHAR(5),
           idpay_sheet    BIGINT,
           info_date      DATETIME
        )

      CREATE INDEX Ix1_zz_ig_employee_states
        ON #zz_ig_employee_states(ideor_employee, state)

      INSERT INTO #zz_ig_employee_states
                  (ideor_employee,
                   state,
                   idpay_sheet,
                   info_date)
      --	res state
      SELECT    DISTINCT
                #beakeys.ideor_employee,
                eor_emp_addr.state,
                #beakeys.idpay_sheet,
                #beakeys.as_of_date
      FROM      #beakeys
      LEFT JOIN(SELECT     pcg.idpay_card,
                           eor_emp_addr_max.ideor_employee,
                           MAX(eor_emp_addr_max.effective_date) AS max_effective_date
                FROM       #beakeys3 pcg
                INNER JOIN Eo_eor_employee_address eor_emp_addr_max ON pcg.ideor_employee = eor_emp_addr_max.ideor_employee
                WHERE      eor_emp_addr_max.deleted = 0
                           AND eor_emp_addr_max.address_type = 'P'
                           AND CONVERT(DATE, eor_emp_addr_max.effective_date) <= pcg.as_of_date
                GROUP      BY
                 pcg.idpay_card,
                 eor_emp_addr_max.ideor_employee) eor_emp_addr_effective ON #beakeys.idpay_card = eor_emp_addr_effective.idpay_card
      LEFT JOIN Eo_eor_employee_address eor_emp_addr ON #beakeys.idpay_card = eor_emp_addr_effective.idpay_card
                                                        AND eor_emp_addr_effective.ideor_employee = eor_emp_addr.ideor_employee
                                                        AND eor_emp_addr_effective.max_effective_date = eor_emp_addr.effective_date
                                                        AND eor_emp_addr.address_type = 'P'
                                                        AND eor_emp_addr.deleted = 0
      WHERE     #beakeys.is_corp = 0
      UNION --	work state
      SELECT     DISTINCT
                 #beakeys1.ideor_employee,
                 pcGross.work_state,
                 #beakeys1.idpay_sheet,
                 #beakeys1.as_of_date
      FROM       #beakeys1
      INNER JOIN Pc_pay_card_gross pcGross ON #beakeys1.idpay_card = pcGross.idpay_card
                                              AND pcGross.deleted = 0
      WHERE      #beakeys1.is_corp = 0
      GROUP      BY
        #beakeys1.ideor_employee,
        pcGross.work_state,
        #beakeys1.idpay_sheet,
        #beakeys1.as_of_date

      IF OBJECT_ID('tempdb..#zz_ig_employee_state_w4') IS NOT NULL
        DROP TABLE #zz_ig_employee_state_w4

      CREATE TABLE #zz_ig_employee_state_w4
        (
           ideor_employee BIGINT,
           state          VARCHAR(5),
           info_date      DATETIME,
           w4source       VARCHAR(15),
           w4_parms       VARCHAR(Max)
        )

      EXECUTE rp_get_allowances_for_states

      --	duplicate for non-res
      IF OBJECT_ID('tempdb..#zz_ig_employee_state_w42') IS NOT NULL
        DROP TABLE #zz_ig_employee_state_w42

      SELECT *
      INTO   #zz_ig_employee_state_w42
      FROM   #zz_ig_employee_state_w4

      --	
      --	summarize into single row per pay_sheet
      --
      IF OBJECT_ID('tempdb..#state_withholding') IS NOT NULL
        DROP TABLE #state_withholding

      SELECT    MAX(#beakeys.idpay_sheet) AS idPay_sheet,
                #beakeys.ideor_employee,
                concat('<SPAN STYLE="white-space: pre">', 'Res State:', REPLICATE('&nbsp;', 5), '<b>', MAX(eor_emp_addr.state), REPLICATE('&nbsp;', 18), '</b>', isnull(MAX(w4_res.w4_parms), ''),
                '</SPAN>')
                AS
                res_stateTaxFiling,
                CASE
                  WHEN MAX(w4_non_res.state) IS NULL THEN
                    NULL
                  ELSE
                    '<SPAN STYLE="white-space: pre">'
                    + /*GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT 
                                                                                                                                                				REPLACE(RPAD('Oth State:',15,'^'),'^','&nbsp;'),
                                                                                                                                                				'<b>', REPLACE(RPAD(IFNULL(w4_non_res.state,''),20,'^'),'^','&nbsp;'),'</b>',
                                                                                                                                                				IFNULL(w4_non_res.W4_parms,'') SEPARATOR '<br>'
                                                                                                                                                			)*/
                    REPLACE(STUFF(( SELECT DISTINCT concat('Oth State:', REPLICATE('&nbsp;', 5), '<b>', isnull(w4_non_res1.state, ''), REPLICATE('&nbsp;', 18), '</b>', isnull(w4_non_res1.w4_parms, '')
                    ,
                    '<br>') FROM
                    #zz_ig_employee_state_w42 w4_non_res1 WHERE w4_non_res1.ideor_employee = MAX(eor_emp_addr.ideor_employee) AND MAX(eor_emp_addr.state) != w4_non_res1.state AND w4_non_res1.info_date
                    =
                    #beakeys.as_of_date FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 0, ''), '&amp;', '&')
                    + '</SPAN>'
                END AS other_stateTaxFiling,
                #beakeys.as_of_date
      INTO      #state_withholding
      FROM      #beakeys
      --  address
      LEFT JOIN(SELECT     pcg.idpay_card,
                           eor_emp_addr_max.ideor_employee,
                           MAX(eor_emp_addr_max.effective_date) AS max_effective_date
                FROM       #beakeys3 pcg
                INNER JOIN Eo_eor_employee_address eor_emp_addr_max ON pcg.ideor_employee = eor_emp_addr_max.ideor_employee
                WHERE      eor_emp_addr_max.deleted = 0
                           AND eor_emp_addr_max.address_type = 'P'
                           AND CONVERT(DATE, eor_emp_addr_max.effective_date) <= pcg.as_of_date
                GROUP      BY
                 pcg.idpay_card,
                 eor_emp_addr_max.ideor_employee) eor_emp_addr_effective ON #beakeys.idpay_card = eor_emp_addr_effective.idpay_card
      LEFT JOIN Eo_eor_employee_address eor_emp_addr ON #beakeys.idpay_card = eor_emp_addr_effective.idpay_card
                                                        AND eor_emp_addr_effective.ideor_employee = eor_emp_addr.ideor_employee
                                                        AND eor_emp_addr_effective.max_effective_date = eor_emp_addr.effective_date
                                                        AND eor_emp_addr.address_type = 'P'
                                                        AND eor_emp_addr.deleted = 0
      LEFT JOIN #zz_ig_employee_state_w4 w4_res ON eor_emp_addr.ideor_employee = w4_res.ideor_employee
                                                   AND eor_emp_addr.state = w4_res.state
                                                   AND w4_res.info_date = #beakeys.as_of_date
      LEFT JOIN #zz_ig_employee_state_w42 w4_non_res ON eor_emp_addr.ideor_employee = w4_non_res.ideor_employee
                                                        AND eor_emp_addr.state != w4_non_res.state
                                                        AND w4_non_res.info_date = #beakeys.as_of_date
      GROUP     BY
        #beakeys.ideor_employee,
        #beakeys.as_of_date

      --
      --	aggregates
      --	
      INSERT #beaagg
      SELECT     CASE
                   WHEN @Paggregateby = 'Paycard' THEN
                     CAST(keys.idpay_card AS CHAR)
                   WHEN @Paggregateby = 'Batch' THEN
                     CAST(batch.idbatch AS CHAR)
                   WHEN @Paggregateby = 'Invoice' THEN
                     CONVERT(VARCHAR, inv.invoice_num)
                   WHEN @Paggregateby = 'CPJN' THEN
                     CONVERT(VARCHAR, keys.idclient_prod_job_num)
                   WHEN @Paggregateby = 'Project' THEN
                     proj.proj_name
                   ELSE
                     CAST(keys.idpay_card AS CHAR)
                 END AS aggregate_by,
                 @Paggregateby AS aggregate_by_header,
                 MAX(keys.idinvoice_group) AS idInvoice_group,
                 CASE
                   WHEN isnull(MAX(clAddr.production_company), '') != '' THEN
                     MAX(clAddr.production_company)
                   ELSE
                     MAX(cli.client_name)
                 END AS Client_Name,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT COALESCE(inv_cli.am_customer_num,cli.am_customer_num) ORDER BY COALESCE(inv_cli.am_customer_num,cli.am_customer_num))*/
                 STUFF((SELECT    DISTINCT
                                  concat(',', COALESCE(inv_cli1.am_customer_num, cli1.am_customer_num))
                        FROM      Cl_client cli1
                        LEFT JOIN Cl_client inv_cli1 ON MAX(inv_grp.idclient) = inv_cli1.idclient
                        WHERE     MAX(proj.idclient) = cli1.idclient
                        ORDER     BY
                         concat(',', COALESCE(inv_cli1.am_customer_num, cli1.am_customer_num))
                        FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS am_customer_num,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.contract_type ORDER BY proj.contract_type)*/
                 REPLACE(STUFF((SELECT DISTINCT
                                       concat(',', proj1.contract_type)
                                FROM   Cl_project proj1
                                WHERE  MAX(batch.idproject) = proj1.idproject
                                ORDER  BY
                                 concat(',', proj1.contract_type)
                                FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, ''), '&amp;', '&') AS client_type,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.Proj_Name ORDER BY proj.Proj_Name)*/
                 CASE
                   WHEN @Paggregateby = 'CPJN' THEN
                     REPLACE((STUFF((SELECT     DISTINCT
                                                concat(',', proj1.proj_name)
                                     FROM       #beakeys keys1
                                     INNER JOIN Pa_batch batch1 ON keys1.idbatch = batch1.idbatch
                                                                   AND batch1.deleted = 0
                                     INNER JOIN Cl_project proj1 ON batch1.idproject = proj1.idproject
                                     WHERE      keys1.idclient_prod_job_num = MAX(keys.idclient_prod_job_num)
                                     ORDER      BY
                                      concat(',', proj1.proj_name)
                                     FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '')), '&amp;', '&')
                   ELSE
                     REPLACE((STUFF((SELECT DISTINCT
                                            concat(',', proj1.proj_name)
                                     FROM   Cl_project proj1
                                     WHERE  MAX(batch.idproject) = proj1.idproject
                                     ORDER  BY
                                      concat(',', proj1.proj_name)
                                     FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '')), '&amp;', '&')
                 END AS Proj_Name,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.job_number ORDER BY proj.job_number)*/
                 STUFF((SELECT DISTINCT
                               concat(',', proj1.job_number)
                        FROM   Cl_project proj1
                        WHERE  MAX(batch.idproject) = proj1.idproject
                        ORDER  BY
                         concat(',', proj1.job_number)
                        FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS job_number,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.description ORDER BY proj.description)*/
                 REPLACE(STUFF((SELECT DISTINCT
                                       concat(',', proj1.description)
                                FROM   Cl_project proj1
                                WHERE  MAX(batch.idproject) = proj1.idproject
                                ORDER  BY
                                 concat(',', proj1.description)
                                FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, ''), '&amp;', '&') AS description,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.am_job_num ORDER BY proj.am_job_num)*/
                 STUFF((SELECT DISTINCT
                               concat(',', proj1.am_job_num)
                        FROM   Cl_project proj1
                        WHERE  MAX(batch.idproject) = proj1.idproject
                        ORDER  BY
                         concat(',', proj1.am_job_num)
                        FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS am_job_num,
                 CASE
                   WHEN @Paggregateby = 'Paycard'
                         OR @Paggregateby = 'Batch'
                         OR @Paggregateby = 'Invoice' THEN /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT batch.idBatch ORDER BY batch.idBatch)*/
                     STUFF((SELECT DISTINCT
                                   concat(',', batch1.idbatch)
                            FROM   Pa_batch batch1
                            WHERE  MAX(keys.idbatch) = batch1.idbatch
                                   AND batch1.deleted = 0
                            ORDER  BY
                             concat(',', batch1.idbatch)
                            FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
                   ELSE
                     ''
                 END AS batches,
                 CASE
                   WHEN @Paggregateby = 'Paycard' THEN
                     REPLACE(STUFF((SELECT     DISTINCT
                                               concat(', ', batchMsg.batch_notes)
                                    -- 	batch notes
                                    FROM       #beakeys keys1
                                    INNER JOIN Pa_batch batch1 ON keys1.idbatch = batch1.idbatch
                                                                  AND batch1.deleted = 0
                                    LEFT JOIN  Pr_invoice inv1 ON batch1.idinvoice = inv1.idinvoice
                                                                  AND inv1.deleted = 0
                                    LEFT JOIN  Pr_invoice_group inv_grp1 ON inv1.idinvoice_group = inv_grp1.idinvoice_group
                                                                            AND inv_grp1.deleted = 0
                                    INNER JOIN Ax_office office1 ON COALESCE(inv_grp1.idoffice_invoice, batch1.idoffice_invoice) = office1.idoffice
                                    INNER JOIN Cl_project proj1 ON batch1.idproject = proj1.idproject
                                    INNER JOIN Cl_client cli1 ON proj1.idclient = cli1.idclient
                                    LEFT JOIN  (SELECT     #beabatch.idbatch,
                                                           /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT s.comment SEPARATOR '; ')*/
                                                           REPLACE(STUFF((SELECT DISTINCT
                                                                                 concat('; ', s.comment)
                                                                          FROM   Su_text s
                                                                          WHERE  b.idbatch = s.parent_key
                                                                                 AND s.parent_table IN('VABN', 'BAT')
                                                                                 AND s.is_show_on_invoice = 1
                                                                                 AND s.deleted = 0
                                                                          FOR Xml Path('')), 1, 2, ''), '&amp;', '&') AS batch_notes
                                                FROM       #beabatch
                                                INNER JOIN Pa_batch b ON #beabatch.idbatch = b.idbatch
                                                                         AND b.deleted = 0
                                                INNER JOIN Su_text s ON b.idbatch = s.parent_key
                                                                        AND s.parent_table IN('VABN', 'BAT')
                                                                        AND s.is_show_on_invoice = 1
                                                                        AND s.deleted = 0) batchMsg ON keys1.idbatch = batchMsg.idbatch
                                    WHERE      MAX(keys.idpay_card) = keys1.idpay_card
                                    ORDER      BY
                                     concat(', ', batchMsg.batch_notes)
                                    FOR Xml Path('')), 1, 2, ''), '&amp;', '&')
                   WHEN @Paggregateby = 'Batch' THEN
                     REPLACE(STUFF((SELECT     DISTINCT
                                               concat(', ', batchMsg.batch_notes)
                                    -- 	batch notes
                                    FROM       #beakeys keys1
                                    INNER JOIN Pa_batch batch1 ON keys1.idbatch = batch1.idbatch
                                                                  AND batch1.deleted = 0
                                    LEFT JOIN  Pr_invoice inv1 ON batch1.idinvoice = inv1.idinvoice
                                                                  AND inv1.deleted = 0
                                    LEFT JOIN  Pr_invoice_group inv_grp1 ON inv1.idinvoice_group = inv_grp1.idinvoice_group
                                                                            AND inv_grp1.deleted = 0
                                    INNER JOIN Ax_office office1 ON COALESCE(inv_grp1.idoffice_invoice, batch1.idoffice_invoice) = office1.idoffice
                                    INNER JOIN Cl_project proj1 ON batch1.idproject = proj1.idproject
                                    INNER JOIN Cl_client cli1 ON proj1.idclient = cli1.idclient
                                    LEFT JOIN  (SELECT     #beabatch.idbatch,
                                                           /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT s.comment SEPARATOR '; ')*/
                                                           REPLACE(STUFF((SELECT DISTINCT
                                                                                 concat('; ', s.comment)
                                                                          FROM   Su_text s
                                                                          WHERE  b.idbatch = s.parent_key
                                                                                 AND s.parent_table IN('VABN', 'BAT')
                                                                                 AND s.is_show_on_invoice = 1
                                                                                 AND s.deleted = 0
                                                                          FOR Xml Path('')), 1, 2, ''), '&amp;', '&') AS batch_notes
                                                FROM       #beabatch
                                                INNER JOIN Pa_batch b ON #beabatch.idbatch = b.idbatch
                                                                         AND b.deleted = 0
                                                INNER JOIN Su_text s ON b.idbatch = s.parent_key
                                                                        AND s.parent_table IN('VABN', 'BAT')
                                                                        AND s.is_show_on_invoice = 1
                                                                        AND s.deleted = 0) batchMsg ON keys1.idbatch = batchMsg.idbatch
                                    WHERE      MAX(batch.idbatch) = batch1.idbatch
                                    ORDER      BY
                                     concat(', ', batchMsg.batch_notes)
                                    FOR Xml Path('')), 1, 2, ''), '&amp;', '&')
                   WHEN @Paggregateby = 'Invoice' THEN /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT batchMsg.batch_notes ORDER BY batchMsg.batch_notes)*/
                     REPLACE(STUFF((SELECT     DISTINCT
                                               concat(', ', batchMsg.batch_notes)
                                    -- 	batch notes
                                    FROM       #beakeys keys1
                                    INNER JOIN Pa_batch batch1 ON keys1.idbatch = batch1.idbatch
                                                                  AND batch1.deleted = 0
                                    LEFT JOIN  Pr_invoice inv1 ON batch1.idinvoice = inv1.idinvoice
                                                                  AND inv1.deleted = 0
                                    LEFT JOIN  Pr_invoice_group inv_grp1 ON inv1.idinvoice_group = inv_grp1.idinvoice_group
                                                                            AND inv_grp1.deleted = 0
                                    INNER JOIN Ax_office office1 ON COALESCE(inv_grp1.idoffice_invoice, batch1.idoffice_invoice) = office1.idoffice
                                    INNER JOIN Cl_project proj1 ON batch1.idproject = proj1.idproject
                                    INNER JOIN Cl_client cli1 ON proj1.idclient = cli1.idclient
                                    LEFT JOIN  (SELECT     #beabatch.idbatch,
                                                           /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT s.comment SEPARATOR '; ')*/
                                                           REPLACE(STUFF((SELECT DISTINCT
                                                                                 concat('; ', s.comment)
                                                                          FROM   Su_text s
                                                                          WHERE  b.idbatch = s.parent_key
                                                                                 AND s.parent_table IN('VABN', 'BAT')
                                                                                 AND s.is_show_on_invoice = 1
                                                                                 AND s.deleted = 0
                                                                          FOR Xml Path('')), 1, 2, ''), '&amp;', '&') AS batch_notes
                                                FROM       #beabatch
                                                INNER JOIN Pa_batch b ON #beabatch.idbatch = b.idbatch
                                                                         AND b.deleted = 0
                                                INNER JOIN Su_text s ON b.idbatch = s.parent_key
                                                                        AND s.parent_table IN('VABN', 'BAT')
                                                                        AND s.is_show_on_invoice = 1
                                                                        AND s.deleted = 0) batchMsg ON keys1.idbatch = batchMsg.idbatch
                                    WHERE      MAX(inv.invoice_num) = inv1.invoice_num
                                    ORDER      BY
                                     concat(', ', batchMsg.batch_notes)
                                    FOR Xml Path('')), 1, 2, ''), '&amp;', '&')
                   ELSE
                     ''
                 END AS batch_notes
      FROM       #beakeys keys
      INNER JOIN Pa_batch batch ON keys.idbatch = batch.idbatch
                                   AND batch.deleted = 0
      LEFT JOIN  Pr_invoice inv ON batch.idinvoice = inv.idinvoice
                                   AND inv.deleted = 0
      LEFT JOIN  Pr_invoice_group inv_grp ON inv.idinvoice_group = inv_grp.idinvoice_group
                                             AND inv_grp.deleted = 0
      LEFT JOIN  Cl_project inv_proj ON inv_grp.idproject = inv_proj.idproject
      LEFT JOIN  Cl_client inv_cli ON inv_grp.idclient = inv_cli.idclient
      INNER JOIN Ax_office office ON COALESCE(inv_grp.idoffice_invoice, batch.idoffice_invoice) = office.idoffice
      INNER JOIN Cl_project proj ON batch.idproject = proj.idproject
      INNER JOIN Cl_client cli ON proj.idclient = cli.idclient
      LEFT JOIN  Cl_client_billing_contact clAddr ON cli.idclient = clAddr.idclient
                                                     AND clAddr.addr_type = 'P'
                                                     AND clAddr.deleted = 0
      GROUP      BY
        CASE
          WHEN @Paggregateby = 'Paycard' THEN
            CAST(keys.idpay_card AS CHAR)
          WHEN @Paggregateby = 'Batch' THEN
            CAST(batch.idbatch AS CHAR)
          WHEN @Paggregateby = 'Invoice' THEN
            CONVERT(VARCHAR, inv.invoice_num)
          WHEN @Paggregateby = 'CPJN' THEN
            CONVERT(VARCHAR, keys.idclient_prod_job_num)
          WHEN @Paggregateby = 'Project' THEN
            proj.proj_name
          ELSE
            CAST(keys.idpay_card AS CHAR)
        END
      ORDER      BY
        aggregate_by

      --
      --  Final resultset
      --
      -- CREATE TEMPORARY TABLE BEArs
      SELECT     @Swgv_Eor_Name AS eor_name,
                 @Swgv_Logo_Path AS logo_path,
                 MAX(office.process_center_name) AS Process_Center_Name,
                 isnull(MAX(office.addr_line_1), '') AS Addr_Line_1,
                 isnull(MAX(office.addr_line_2), '') AS Addr_Line_2,
                 isnull(MAX(office.addr_city), '') AS Addr_City,
                 isnull(MAX(office.addr_state), '') AS Addr_State,
                 isnull(MAX(office.addr_zip), '') AS Addr_Zip,
                 isnull(MAX(office.addr_country), '') AS Addr_Country,
                 isnull(MAX(office.phone), '') AS phone,
                 MAX(#beaagg.client_name) AS Client_Name,
                 MAX(#beaagg.am_customer_num) AS am_customer_num,
                 MAX(#beaagg.client_type) AS client_type,
                 MAX(#beaagg.proj_name) AS Proj_Name,
                 MAX(#beaagg.job_number) AS job_number,
                 MAX(#beaagg.description) AS description,
                 MAX(#beaagg.am_job_num) AS am_job_num,
                 CASE
                   WHEN @Paggregateby = 'Work Date' THEN
                     CONVERT(VARCHAR, #beatx.work_start_date)
                   ELSE
                     #beaagg.aggregate_by
                 END AS aggregate_by,
                 MAX(#beaagg.aggregate_by_header) AS aggregate_by_header,
                 MAX(#beaagg.batches) AS batches,
                 MAX(#beaagg.batch_notes) AS batch_notes,
                 MAX(inv_grp.pay_date) AS pay_date,
                 MAX(proj_emp.idproject_employee) AS idproject_employee,
                 MAX(eor_emp.ideor_employee) AS ideor_employee,
                 (isnull(MAX(eor_emp.last_name) + ', ', '')) + isnull(MAX(eor_emp.first_name), '') + (isnull(' ' + MAX(eor_emp.middle_initial), '')) AS employee_name,
                 CASE
                   WHEN LEN(isnull(eor_emp.ssn, '')) > 8 THEN
                     STUFF((STUFF(eor_emp.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     eor_emp.ssn
                 END AS SSN,
                 'xxx-xx-' + MAX(eor_emp.ssn_last_4) AS SSN_masked,
                 MAX(emp.am_employee_num) AS employee_number,
                 COALESCE(RTRIM(LTRIM(isnull(MAX(eor_emp_addr_mail.address_1), NULL))) + (CASE
                                                                                            WHEN RTRIM(LTRIM(isnull(MAX(eor_emp_addr_mail.address_2), ''))) = '' THEN
                                                                                              ', '
                                                                                            ELSE
                                                                                              ' ' + MAX(eor_emp_addr_mail.address_2) + ', '
                                                                                          END) + isnull(MAX(eor_emp_addr_mail.city), '') + ', ' + isnull(MAX(eor_emp_addr_mail.state), '') + ' ' +
                          isnull(
                          MAX(
                          eor_emp_addr_mail.zip), '') + ' ' + (CASE
                                                                 WHEN (isnull(MAX(eor_emp_addr_mail.country), 'US') = 'US') THEN
                                                                   ''
                                                                 ELSE
                                                                   MAX(eor_emp_addr_mail.country)
                                                               END), RTRIM(LTRIM(isnull(MAX(eor_emp_addr.address_1), NULL))) + (CASE
                                                                                                                                  WHEN RTRIM(LTRIM(isnull(MAX(eor_emp_addr.address_2), ''))) = '' THEN
                                                                                                                                    ', '
                                                                                                                                  ELSE
                                                                                                                                    ' ' + MAX(eor_emp_addr.address_2) + ', '
                                                                                                                                END) + isnull(MAX(eor_emp_addr.city), '') + ', ' +
                                                                     isnull(MAX(
                                                                     eor_emp_addr.state), '') +
                                                                     ' ' + isnull(MAX(eor_emp_addr.zip), '') + ' ' + (CASE
                                                                                                                         WHEN (isnull(MAX(eor_emp_addr.country), 'US') = 'US') THEN
                                                                                                                           ''
                                                                                                                         ELSE
                                                                                                                           MAX(eor_emp_addr.country)
                                                                                                                      END
                                                                                                                         )) AS emp_address,
                 MAX(agent.agent_name) AS agent_name,
                 RTRIM(LTRIM(isnull(MAX(agent.address1), NULL))) + (CASE
                                                                      WHEN RTRIM(LTRIM(isnull(MAX(agent.address2), ''))) = '' THEN
                                                                        ', '
                                                                      ELSE
                                                                        ' ' + MAX(agent.address2) + ', '
                                                                    END) + isnull(MAX(agent.city), '') + ', ' + isnull(MAX(agent.state), '') + ' ' + isnull(MAX(agent.zip), '') + ' ' + (
                 CASE
                   WHEN
                 (
                 isnull(
  MAX(agent.country),
  'US') =
  'US') THEN
    ''
  ELSE
  MAX(agent.country)
  END) AS agent_address,
  MAX(loan_out.corp_name) AS corp_name,
  loan_out.fed_id,
  COALESCE(RTRIM(LTRIM(isnull(MAX(eor_emp_addr_mail.address_1), NULL))) + (CASE
  WHEN RTRIM(LTRIM(isnull(MAX(eor_emp_addr_mail.address_2), ''))) = '' THEN
  ', '
  ELSE
  ' ' + MAX(eor_emp_addr_mail.address_2) + ', '
  END) + isnull(MAX(eor_emp_addr_mail.city), '') + ', ' + isnull(MAX(eor_emp_addr_mail.state), '') + ' ' + isnull(MAX(
  eor_emp_addr_mail.zip), '') + ' ' + (CASE
  WHEN (isnull(MAX(eor_emp_addr_mail.country), 'US') = 'US') THEN
  ''
  ELSE
  MAX(eor_emp_addr_mail.country)
  END), RTRIM(LTRIM(isnull(MAX(loan_out.address_1), NULL))) + (CASE
  WHEN RTRIM(LTRIM(isnull(MAX(loan_out.address_2), ''))) = '' THEN
  ', '
  ELSE
  ' ' + MAX(loan_out.address_2) + ', '
  END) + isnull(MAX(loan_out.city), '') + ', ' + isnull(MAX(loan_out.state), '') + ' ' + isnull
  (MAX(loan_out.zip), '') + ' ' + (CASE
  WHEN (
  isnull(MAX(loan_out.country), 'US') = 'US') THEN
  ''
  ELSE
  MAX(loan_out.country)
  END)) AS corp_address,
  MAX(emp_type.description) AS employee_type,
  MAX(w4lu.description) AS filing_status,
  MAX(w4_fed.num_allowances) AS num_allowances,
  MAX(w4_fed.additional_wh) AS additional_wh,
  -- --3166 
  -- When a corporation is listed, the FWT Exempt should default to YES, instead of NO 
  -- w4_fed.is_fwt_exempt,
  MAX(w4_fed.is_fwt_exempt) AS is_fwt_exempt,
  MAX(w4_fed.exempt_expiry) AS exempt_expiry,
  MAX(eor_emp_addr.state) AS res_state,
  MAX(#beakeys.pay_frequency) AS pay_frequency,
  MAX(#state_withholding.res_statetaxfiling) AS res_stateTaxFiling,
  MAX(#state_withholding.other_statetaxfiling) AS other_stateTaxFiling,
  MAX(w4_fed.sui_state) AS sui_state,
  MAX(inv_grp.idinvoice_group) AS idInvoice_group,
  MAX(inv.invoice_num) AS invoice_num,
  --  transactions
  #beatx.prod_job_num,
  MAX(#beatx.prod_job_desc) AS prod_job_desc,
  #beatx.work_start_date AS work_start_date,
  #beatx.work_end_date AS work_end_date,
  #beatx.tx_type,
  #beatx.union_id,
  #beatx.work_state,
  #beatx.loc_code,
  MAX(#beatx.loc_name) AS loc_name,
  MAX(#beatx.loc_state) AS loc_state,
  #beatx.contract_type,
  #beatx.contract_name,
  #beatx.wcomp_type_code,
  #beatx.sort_order,
  #beatx.occ_code,
  MAX(#beatx.occ_description) AS occ_description,
  #beatx.ac_ln1,
  #beatx.ac_ln2,
  MAX(#beatx.tk1_val) AS tk1_val,
  MAX(#beatx.tk2_val) AS tk2_val,
  MAX(#beatx.tk3_val) AS tk3_val,
  MAX(#beatx.tk4_val) AS tk4_val,
  MAX(#beatx.tk5_val) AS tk5_val,
  MAX(#beatx.tk6_val) AS tk6_val,
  MAX(#beatx.tk7_val) AS tk7_val,
  MAX(#beatx.tk8_val) AS tk8_val,
  MAX(#beatx.tk9_val) AS tk9_val,
  MAX(#beatx.tk10_val) AS tk10_val,
  CASE
  WHEN MAX(#beakeys.is_features) = 1
  AND #beatx.tx_type = 1 THEN
  ''
  ELSE
  MAX(#beatx.cost_code_hdr)
  END AS cost_code_hdr,
  CASE
  WHEN MAX(#beakeys.is_features) = 1
  AND #beatx.tx_type = 1 THEN
  ''
  ELSE
  MAX(#beatx.cost_code)
  END AS cost_code,
  #beatx.payment_type,
  SUM(#beatx.pay_units) AS pay_units,
  #beatx.calc_rate,
  SUM(#beatx.pay_amount) AS pay_amount,
  SUM(#beatx.pension_hours) AS pension_hours,
  MAX(#beatx.rate_units) AS rate_units,
  SUM(#beatx.vac_hol_paid) AS vac_hol_paid,
  SUM(#beatx.holiday_accrued) AS holiday_accrued,
  MAX(#beatx.is_billable_deduction) AS is_billable_deduction,
  CASE
  WHEN @Swgv_Cliprod_Count > 0 THEN
  1
  ELSE
  0
  END AS is_CPJN_report,
  CASE
  WHEN LEN(MAX(tk2_val) + MAX(tk3_val) + MAX(tk4_val)
  + MAX(tk5_val)) > 0
  OR MAX(#beakeys.is_features) = 1 THEN
  1
  ELSE
  0
  END AS is_print_ln1,
  CASE
  WHEN LEN(MAX(tk6_val) + MAX(tk7_val) + MAX(tk8_val)
  + MAX(tk9_val) + MAX(tk10_val)) > 0 THEN
  1
  ELSE
  0
  END AS is_print_ln2,
  MAX(#beakeys.is_dd) AS is_DD,
  MAX(#beakeys.is_paper_less) AS is_paper_less,
  @Swgv_Username AS UserName,
  SUM(#beatx.hour_units) AS hour_units
  FROM       #beakeys
  INNER JOIN Pc_pay_card payCard ON #beakeys.idpay_card = payCard.idpay_card
  AND payCard.deleted = 0
  INNER JOIN Pa_batch batch ON payCard.idbatch = batch.idbatch
  AND batch.deleted = 0
  LEFT JOIN  Pr_invoice inv ON batch.idinvoice = inv.idinvoice
  AND inv.deleted = 0
  LEFT JOIN  Pr_invoice_group inv_grp ON inv.idinvoice_group = inv_grp.idinvoice_group
  AND inv_grp.deleted = 0
  INNER JOIN Ax_office office ON COALESCE(inv_grp.idoffice_invoice, batch.idoffice_invoice) = office.idoffice
  INNER JOIN #beaagg ON #beakeys.aggregate_by = #beaagg.aggregate_by
  INNER JOIN Em_project_employee proj_emp ON payCard.idproject_employee = proj_emp.idproject_employee
  INNER JOIN Em_employee emp ON proj_emp.idemployee = emp.idemployee
  INNER JOIN Eo_eor_employee eor_emp ON COALESCE(payCard.ideor_employee, emp.ideor_employee) = eor_emp.ideor_employee
  INNER JOIN Aa_employee_type emp_type ON eor_emp.idemployee_type = emp_type.idemployee_type
  LEFT JOIN  Eo_eor_loan_out_corp loan_out ON eor_emp.ideor_loan_out_corp = loan_out.ideor_loan_out_corp
  AND payCard.is_corp = 1
  LEFT JOIN  Ax_agent agent ON eor_emp.idagent = agent.idagent
  --  W4 Fed
  LEFT JOIN  (SELECT     pcg.idpay_card,
  w4_fed_max.ideor_employee,
  MAX(w4_fed_max.effective_date) AS max_effective_date
  FROM       #beakeys1 pcg
  INNER JOIN Eo_eor_employee_w4_fed w4_fed_max ON pcg.ideor_employee = w4_fed_max.ideor_employee
  WHERE      CONVERT(DATE, w4_fed_max.effective_date) <= pcg.as_of_date
  AND w4_fed_max.deleted = 0
  GROUP      BY
  pcg.idpay_card,
  w4_fed_max.ideor_employee) w4_effective ON payCard.idpay_card = w4_effective.idpay_card
  LEFT JOIN  Eo_eor_employee_w4_fed w4_fed ON payCard.idpay_card = w4_effective.idpay_card
  AND w4_effective.ideor_employee = w4_fed.ideor_employee
  AND w4_effective.max_effective_date = w4_fed.effective_date
  AND w4_fed.deleted = 0
  --  address (perm)
  LEFT JOIN  (SELECT     pcg.idpay_card,
  eor_emp_addr_max.ideor_employee,
  MAX(eor_emp_addr_max.effective_date) AS max_effective_date
  FROM       #beakeys3 pcg
  INNER JOIN Eo_eor_employee_address eor_emp_addr_max ON pcg.ideor_employee = eor_emp_addr_max.ideor_employee
  WHERE      eor_emp_addr_max.deleted = 0
  AND eor_emp_addr_max.address_type = 'P'
  AND CONVERT(DATE, eor_emp_addr_max.effective_date) <= pcg.as_of_date
  GROUP      BY
  pcg.idpay_card,
  eor_emp_addr_max.ideor_employee) eor_emp_addr_effective ON payCard.idpay_card = eor_emp_addr_effective.idpay_card
  LEFT JOIN  Eo_eor_employee_address eor_emp_addr ON payCard.idpay_card = eor_emp_addr_effective.idpay_card
  AND eor_emp_addr_effective.ideor_employee = eor_emp_addr.ideor_employee
  AND eor_emp_addr_effective.max_effective_date = eor_emp_addr.effective_date
  AND eor_emp_addr.address_type = 'P'
  AND eor_emp_addr.deleted = 0
  --  address (mail)
  LEFT JOIN  (SELECT     pcg.idpay_card,
  eor_emp_addr_max.ideor_employee,
  MAX(eor_emp_addr_max.effective_date) AS max_effective_date
  FROM       #beakeys2 pcg
  INNER JOIN Eo_eor_employee_address eor_emp_addr_max ON pcg.ideor_employee = eor_emp_addr_max.ideor_employee
  WHERE      eor_emp_addr_max.deleted = 0
  AND eor_emp_addr_max.address_type = 'M'
  AND CONVERT(DATE, eor_emp_addr_max.effective_date) <= pcg.as_of_date
  GROUP      BY
  pcg.idpay_card,
  eor_emp_addr_max.ideor_employee) eor_emp_addr_effective_mail ON payCard.idpay_card = eor_emp_addr_effective_mail.idpay_card
  LEFT JOIN  Eo_eor_employee_address eor_emp_addr_mail ON payCard.idpay_card = eor_emp_addr_effective_mail.idpay_card
  AND eor_emp_addr_effective_mail.ideor_employee = eor_emp_addr_mail.ideor_employee
  AND eor_emp_addr_effective_mail.max_effective_date = eor_emp_addr_mail.effective_date
  AND eor_emp_addr_mail.address_type = 'M'
  AND eor_emp_addr_mail.is_mailing_active = 1
  AND eor_emp_addr_mail.deleted = 0
  LEFT JOIN  Su_lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
  AND w4lu.value = w4_fed.filing_status
  LEFT JOIN  #beatx ON #beakeys.idpay_card = #beatx.idpay_card
  LEFT JOIN  #state_withholding ON eor_emp_addr.ideor_employee = #state_withholding.ideor_employee
  AND #beakeys.as_of_date = #state_withholding.as_of_date
  GROUP      BY
  CASE
  WHEN @Paggregateby = 'Work Date' THEN
  CONVERT(VARCHAR, #beatx.work_start_date)
  ELSE
  #beaagg.aggregate_by
  END,
  eor_emp.ssn,
  loan_out.fed_id,
  #beatx.work_start_date,
  #beatx.work_end_date,
  #beatx.tx_type,
  #beatx.union_id,
  #beatx.work_state,
  #beatx.loc_code,
  #beatx.contract_type,
  #beatx.contract_name,
  #beatx.wcomp_type_code,
  #beatx.occ_code,
  #beatx.prod_job_num,
  #beatx.sort_order,
  #beatx.ac_ln1,
  #beatx.ac_ln2,
  #beatx.payment_type,
  #beatx.calc_rate
  ORDER      BY
  CASE
  WHEN @Paggregateby = 'Paycard' THEN
  MAX(#beaagg.batches)
  WHEN @Paggregateby = 'Batch' THEN
  MAX(#beaagg.batches)
  WHEN @Paggregateby = 'Invoice' THEN
  MAX(#beaagg.aggregate_by)
  WHEN @Paggregateby = 'CPJN' THEN
  isnull(#beatx.prod_job_num + ' : '
  + MAX(#beatx.prod_job_desc), '')
  WHEN @Paggregateby = 'Project' THEN
  MAX(#beaagg.proj_name)
  WHEN @Paggregateby = 'Work Date' THEN
  CONVERT(VARCHAR, #beatx.work_start_date)
  ELSE
  MAX(#beaagg.batches)
  END,
  employee_name,
  eor_emp.ssn,
  loan_out.fed_id,
  CASE
  WHEN @Paggregateby = 'Paycard' THEN
  MAX(startofweek)
  END,
  aggregate_by,
  #beatx.tx_type,
  #beatx.work_start_date,
  #beatx.sort_order,
  #beatx.payment_type

      IF OBJECT_ID('tempdb..#BEAKeys') IS NOT NULL
        DROP TABLE #beakeys

      IF OBJECT_ID('tempdb..#BEAKeys1') IS NOT NULL
        DROP TABLE #beakeys1

      IF OBJECT_ID('tempdb..#BEAKeys2') IS NOT NULL
        DROP TABLE #beakeys2

      IF OBJECT_ID('tempdb..#BEAKeys3') IS NOT NULL
        DROP TABLE #beakeys3

      IF OBJECT_ID('tempdb..#BEABatch') IS NOT NULL
        DROP TABLE #beabatch

      IF OBJECT_ID('tempdb..#BEATx') IS NOT NULL
        DROP TABLE #beatx

      IF OBJECT_ID('tempdb..#BEATxGarTrust') IS NOT NULL
        DROP TABLE #beatxgartrust

      IF OBJECT_ID('tempdb..#BEAHol') IS NOT NULL
        DROP TABLE #beahol

      IF OBJECT_ID('tempdb..#BEAAgg') IS NOT NULL
        DROP TABLE #beaagg
  END 
GO
GRANT EXECUTE ON  [dbo].[rp_batch_entry_audit_features] TO [db_executor]
GO
