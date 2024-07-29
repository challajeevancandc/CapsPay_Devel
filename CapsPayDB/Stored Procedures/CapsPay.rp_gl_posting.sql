SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[rp_gl_posting] @Pclient_From       VARCHAR(50),
                                           @Pclient_To         VARCHAR(50),
                                           @Pinvoicegroup_From VARCHAR(50),
                                           @Pinvoicegroup_To   VARCHAR(50),
                                           @Pinvoice_From      VARCHAR(50),
                                           @Pinvoice_To        VARCHAR(50),
                                           @Pinvoicedate_From  VARCHAR(50),
                                           @Pinvoicedate_To    VARCHAR(50),
                                           @Paggregateby       VARCHAR(50),
                                           @Pprintparams       SMALLINT,
                                           @Peor               BIGINT,
                                           @Puserid            BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Swgv_Paramstr VARCHAR(8000);
      DECLARE @V_User_Name VARCHAR(100);
      DECLARE @V_Eor_Name VARCHAR(45);
      DECLARE @Swgv_Logo_Path VARCHAR(8000);
      DECLARE @Sql NVARCHAR(MAX);

      IF ISNULL(CONVERT(VARCHAR, @Peor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @Peor = '57';
            SET @Pclient_From = NULL;
            SET @Pinvoicegroup_From = 9851;
            SET @Pinvoicegroup_To = 9851;
            SET @Pinvoice_From = NULL;
            SET @Pinvoice_To = NULL;
            SET @Pinvoicedate_From = NULL;
            SET @Pinvoicedate_To = NULL;
            SET @Paggregateby = '(Invoice)';
            SET @Puserid = 1799;
        END;

	IF @Pinvoicegroup_To IS NULL SET @Pinvoicegroup_To = @Pinvoicegroup_From
	IF @Pinvoice_To IS NULL SET @Pinvoice_To = @Pinvoice_From

	--Handling empty string and zeoroes
     IF @Pclient_From = ''
        SET @Pclient_From = NULL; 
     IF @Pclient_To = ''
        SET @Pclient_To = NULL; 
     IF @Pinvoicegroup_From = ''
        SET @Pinvoicegroup_From = NULL; 
     IF @Pinvoicegroup_To = ''
        SET @Pinvoicegroup_To = NULL; 
     IF @Pinvoice_From = ''
        SET @Pinvoice_From = NULL; 
     IF @Pinvoice_To = ''
        SET @Pinvoice_To = NULL; 
     IF @Pinvoicedate_From = ''
        SET @Pinvoicedate_From = NULL; 
     IF @Pinvoicedate_To = ''
        SET @Pinvoicedate_To = NULL; 

    --Handling empty to parameter
    IF @Pinvoicegroup_To IS NULL SET @Pinvoicegroup_To=@Pinvoicegroup_From
    IF @Pinvoice_To IS NULL SET @Pinvoice_To=@Pinvoice_From

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      IF @Paggregateby IS NULL
        SET @Paggregateby = '(Invoice)';

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Swgv_Paramstr = '';

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@Pclient_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF @Peor IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Corp: ', (SELECT corp_name
                                                               FROM   Capspay.Aa_Eor
                                                               WHERE  eor_id = @Peor), ';    ');

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Clients: ', (SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.am_customer_num)
                                                                                    FROM   Capspay.Cl_Client icl
                                                                                    JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                    ORDER  BY
                                                                                     CONCAT(';', icl.am_customer_num)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ');
        END;

      IF @Pinvoicegroup_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice Group: ', @Pinvoicegroup_From);

            IF @Pinvoicegroup_To IS NOT NULL
               AND @Pinvoicegroup_To != @Pinvoicegroup_From
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @Pinvoicegroup_To, ';    ');
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
        END;

      IF @Pinvoice_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice #: ', @Pinvoice_From);

            IF @Pinvoice_To IS NOT NULL
               AND @Pinvoice_To != @Pinvoice_From
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @Pinvoice_To, ';    ');
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
        END;

      IF @Pinvoicedate_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice Date: ', FORMAT(CONVERT(DATE, @Pinvoicedate_From), 'MM/dd/yyyy'));

            IF @Pinvoicedate_To IS NOT NULL
               AND @Pinvoicedate_To != @Pinvoicedate_From
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(CONVERT(DATE, @Pinvoicedate_To), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
        END;

      IF @Paggregateby IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Aggregate By: ', @Paggregateby, ';    ');
      ELSE
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');

      SET @V_User_Name = (SELECT CONCAT(ISNULL((usr.first_name), ''), ' ', ISNULL((usr.last_name), ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @Puserid);
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   Capspay.Aa_Eor
                         WHERE  eor_id = @Peor
                                AND is_deleted = 0);
      SET @Swgv_Logo_Path = (SELECT ISNULL(logo_path, '')
                             FROM   Capspay.Aa_Eor
                             WHERE  eor_id = @Peor
                                    AND is_deleted = 0);

      ----------------------------------------------------------------------------------------------------
      --  Temp tables
      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys;

      IF OBJECT_ID('tempdb..#tmp_keys_inv') IS NOT NULL
        DROP TABLE #tmp_keys_inv;

      IF OBJECT_ID('tempdb..#tmp_tx') IS NOT NULL
        DROP TABLE #tmp_tx;

      IF OBJECT_ID('tempdb..#tmp_Tx2') IS NOT NULL
        DROP TABLE #tmp_tx2;

      IF OBJECT_ID('tempdb..#tmp_Hdr') IS NOT NULL
        DROP TABLE #tmp_hdr;

      IF OBJECT_ID('tempdb..#tmp_Result') IS NOT NULL
        DROP TABLE #tmp_result;

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmp_keys
        (
           idinvoice             BIGINT,
           idbatch               BIGINT,
           idclient_prod_job_num BIGINT,
           idpay_card            BIGINT,
           idtimecard_header     BIGINT,
           dinvworkstart         DATE,
           dinvworkend           DATE,
           cprojectgl            VARCHAR(150) NULL,
           cjobgl                VARCHAR(150) NULL,
           cworkdiv              VARCHAR(150) NULL,
           chomedivname          VARCHAR(150) NULL,
           cworkdept             VARCHAR(150) NULL,
           chomedeptname         VARCHAR(150),
           cengageid             VARCHAR(150) NULL
        );

      CREATE INDEX Ix_idpay_card
        ON #tmp_keys(idpay_card);

      CREATE INDEX Ix_idtimecard_header
        ON #tmp_keys(idtimecard_header);

      CREATE TABLE #tmp_keys_inv
        (
           idinvoice             BIGINT,
           idclient_prod_job_num BIGINT,
           dinvworkstart         DATE,
           dinvworkend           DATE
        );

      CREATE INDEX Ix_idinvoice
        ON #tmp_keys_inv(idinvoice);

      CREATE TABLE #tmp_hdr
        (
           caggregate            VARCHAR(150),
           cfiltercust           VARCHAR(150),
           cfilterinvdt          VARCHAR(150),
           cjobno                VARCHAR(150) NULL,
           cinvtrans             VARCHAR(1000),
           dinvoice              DATE,
           dinvworkstart         DATE,
           dinvworkend           DATE,
           ccompany              VARCHAR(150),
           cjobname              VARCHAR(150),
           cpono                 VARCHAR(150),
           idclient_prod_job_num BIGINT,
           cjobprod              VARCHAR(150),
           ccustprdno            VARCHAR(150),
           cprddesc              VARCHAR(150)
        );

      CREATE INDEX Ix_caggregate
        ON #tmp_hdr(caggregate, idclient_prod_job_num);

      CREATE TABLE #tmp_tx
        (
           noffset               SMALLINT,
           crectype              VARCHAR(20),
           ndisporder            INT,
           caggregate            VARCHAR(150),
           idclient_prod_job_num BIGINT,
           cprojectgl            VARCHAR(150) NULL,
           cjobgl                VARCHAR(150) NULL,
           cworkdiv              VARCHAR(150) NULL,
           chomedivname          VARCHAR(150) NULL,
           cworkdept             VARCHAR(150) NULL,
           chomedeptname         VARCHAR(150),
           cengageid             VARCHAR(150) NULL,
           cpaydesc              VARCHAR(150),
           cpaytype              VARCHAR(120),
           nunits                DECIMAL(10, 4),
           ndebit                DECIMAL(18, 2),
           ncredit               DECIMAL(18, 2)
        );

      CREATE INDEX Ix_caggregate
        ON #tmp_tx(caggregate, idclient_prod_job_num);

      ----------------------------------------------------------------------------------------------------
      --  ---------------------------
      --  Grab the keys
      --  ---------------------------
      INSERT #tmp_keys
      SELECT     MAX(inv.invoice_id) AS idInvoice,
                 MAX(batch.batch_id) AS idBatch,
                 ISNULL(prod_job.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 -- MAX(tcg.idPay_card)
                 NULL AS idPay_card,
                 tcg.timecard_header_id,
                 MIN(tcg.work_start_date) AS dinvworkstart,
                 MAX(tcg.work_end_date) AS dinvworkend,
                 MAX(CASE
                       WHEN ISNULL(tks.tk2_name, 'PROJ-GL') = tks.tk2_name THEN
                         tcg.tk1_val
                       ELSE
                         ''
                     END) AS cprojectgl,
                 MAX(CASE
                       WHEN ISNULL(tks.tk1_name, 'JOB-GL') = tks.tk1_name THEN
                         tcg.tk2_val
                       ELSE
                         ''
                     END) AS cjobgl,
                 MAX(CASE
                       WHEN ISNULL(tks.tk3_name, 'WORK-DIV') = tks.tk3_name THEN
                         tcg.tk3_val
                       ELSE
                         ''
                     END) AS cworkdiv,
                 NULL AS chomedivname,
                 MAX(CASE
                       WHEN ISNULL(tks.tk4_name, 'WORK-DEPT') = tks.tk4_name THEN
                         tcg.tk4_val
                       ELSE
                         ''
                     END) AS cworkdept,
                 NULL AS chomedeptname,
                 '' AS cengageid
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Tc_Timecard_Header tch ON batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet pps ON tch.pay_sheet_id = pps.pay_sheet_id
                                             AND pps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON COALESCE(tch.eor_employee_id, pps.eor_employee_id) = eor_emp.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON pps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num prod_job ON COALESCE(tcg.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = prod_job.client_prod_job_num_id
                                                            AND prod_job.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON COALESCE(proj.tracking_key_set_id, cli.tracking_key_set_id) = tks.tracking_key_set_id
      WHERE      (inv_grp.eor_id = @Peor
                  AND (@Pinvoicegroup_From IS NULL
                        OR (inv_grp.invoice_group_id BETWEEN @Pinvoicegroup_From AND @Pinvoicegroup_To))
                  AND (@Pinvoice_From IS NULL
                        OR (inv.invoice_num BETWEEN @Pinvoice_From AND @Pinvoice_To))
                  AND (@Pclient_From IS NULL
                        OR (cli.client_id IN (SELECT client_id
                                              FROM   #tmp_client_id)))
                  AND (@Pinvoicedate_From IS NULL
                        OR (inv_grp.pay_date BETWEEN @Pinvoicedate_From AND @Pinvoicedate_To))
                  AND (inv_grp.is_sent_to_accounting = 1
                        OR ((@Pinvoicegroup_From IS NOT NULL
                             AND @Pinvoicegroup_From = @Pinvoicegroup_To)
                             OR (@Pinvoice_From IS NOT NULL
                                 AND @Pinvoice_From = @Pinvoice_To)))
                  AND inv_grp.is_deleted = 0)
      GROUP      BY
        tcg.timecard_header_id,
        ISNULL(prod_job.client_prod_job_num_id, 0);

      --SELECT * FROM #tmp_keys
      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --	invoice keys
      INSERT #tmp_keys_inv
      SELECT idinvoice,
             idclient_prod_job_num,
             MIN(dinvworkstart) AS dinvworkstart,
             MAX(dinvworkend) AS dinvworkend
      FROM   #tmp_keys
      GROUP  BY
        idinvoice,
        idclient_prod_job_num;

      --SELECT * FROM #tmp_keys_inv
      --END 
      --  ----------------------------
      --  header
      --  ----------------------------
      IF ISNULL(@Paggregateby, '(Invoice)') = '(Invoice)'
        INSERT #tmp_hdr
        SELECT     inv.invoice_num AS caggregate,
                   '' AS cFilterCust,
                   '' AS cFilterInvDt,
                   '' AS cjobno,
                   STUFF((SELECT DISTINCT
                                 CONCAT(',', pb1.batch_id)
                          FROM   Capspay.Pa_Batch pb1
                          WHERE  MAX(inv.invoice_id) = pb1.invoice_id
                                 AND pb1.is_deleted = 0
                          ORDER  BY
                           CONCAT(',', pb1.batch_id)
                          FOR XML PATH('')), 1, 1, '') AS cinvtrans,
                   MAX(inv_grp.pay_date) AS dinvoice,
                   MIN(dinvworkstart) AS dinvworkstart,
                   MAX(dinvworkend) AS dinvworkend,
                   MAX(CASE
                         WHEN ISNULL((clAddr.production_company), '') != '' THEN
                           clAddr.production_company
                         ELSE
                           cli.client_name
                       END) AS ccompany,
                   STUFF((SELECT     DISTINCT
                                     CONCAT(',', c_proj2.proj_name)
                          FROM       #tmp_keys_inv tmp_inv1
                          INNER JOIN Capspay.Pr_Invoice inv2 ON tmp_inv1.idinvoice = inv2.invoice_id
                                                                AND inv2.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group pr_inv_grp1 ON inv2.invoice_group_id = pr_inv_grp1.invoice_group_id
                                                                             AND pr_inv_grp1.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch pabatch12 ON inv2.invoice_id = pabatch12.invoice_id
                                                                   AND pabatch12.is_deleted = 0
                          INNER JOIN Capspay.Cl_Project c_proj2 ON pabatch12.project_id = c_proj2.project_id
                                                                   AND c_proj2.is_deleted = 0
                          WHERE      inv.invoice_num = inv2.invoice_num
                          ORDER      BY
                           CONCAT(',', c_proj2.proj_name)
                          FOR XML PATH('')), 1, 1, '') AS cjobname,
                   MAX(proj.job_number) AS cpono,
                   MAX(tmp_inv.idclient_prod_job_num) AS idclient_prod_job_num,
                   STUFF((SELECT     DISTINCT
                                     CONCAT(',', con_type.contract_type)
                          FROM       #tmp_keys_inv tmp_key1
                          INNER JOIN Capspay.Pr_Invoice inv1 ON tmp_key1.idinvoice = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp1 ON inv1.invoice_group_id = inv_grp1.invoice_group_id
                                                                          AND inv_grp1.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch pb2 ON inv1.invoice_id = pb2.invoice_id
                                                             AND pb2.is_deleted = 0
                          INNER JOIN Capspay.Cl_Project c_proj1 ON pb2.project_id = c_proj1.project_id
                                                                   AND c_proj1.is_deleted = 0
                          LEFT JOIN  Capspay.Hg_Contract_Type con_type ON con_type.contract_type_id = c_proj1.contract_type_id
                                                                          AND con_type.is_deleted = 0
                          WHERE      inv.invoice_num = inv1.invoice_num
                          ORDER      BY
                           CONCAT(',', con_type.contract_type)
                          FOR XML PATH('')), 1, 1, '') AS cjobprod,
                   ISNULL(MAX(cliProd.prod_job_num), '') AS ccustprdno,
                   ISNULL(MAX(cliProd.description), '') AS cprddesc
        FROM       #tmp_keys_inv tmp_inv
        INNER JOIN Capspay.Pr_Invoice inv ON tmp_inv.idinvoice = inv.invoice_id
                                             AND inv.is_deleted = 0
        INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                       AND inv_grp.is_deleted = 0
        INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                          AND pb.is_deleted = 0
        INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                              AND proj.is_deleted = 0
        INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
                                            AND cli.is_deleted = 0
        LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                               AND clAddr.addr_type = 'P'
                                                               AND clAddr.is_deleted = 0
        LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON tmp_inv.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                             AND cliProd.is_deleted = 0
        GROUP      BY
          inv.invoice_num;
      ELSE
        INSERT #tmp_hdr
        SELECT     'Merge' AS caggregate,
                   ISNULL((SELECT STUFF((SELECT DISTINCT
                                                CONCAT('-', icl.am_customer_num)
                                         FROM   Capspay.Cl_Client icl
                                         JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                         ORDER  BY
                                          CONCAT('-', icl.am_customer_num)
                                         FOR XML PATH ('')), 1, 1, '')), '') AS cFilterCust,
                   CONCAT(ISNULL(CONCAT(FORMAT(CONVERT(DATE, @Pinvoicedate_From), 'MM/dd/yyyy'), ' - '), ''), ISNULL(FORMAT(CONVERT(DATE, @Pinvoicedate_To), 'MM/dd/yyyy'), '')) AS cFilterInvDt,
                   '' AS cjobno,
                   '' AS cinvtrans,
                   NULL AS dinvoice,
                   MIN(dinvworkstart) AS dinvworkstart,
                   MAX(dinvworkend) AS dinvworkend,
                   '' AS ccompany,
                   '' AS cjobname,
                   '' AS cpono,
                   0 AS idclient_prod_job_num,
                   '' AS cjobprod,
                   '' AS ccustprdno,
                   '' AS cprddesc
        FROM       #tmp_keys_inv tmp_inv
        INNER JOIN Capspay.Pr_Invoice inv ON tmp_inv.idinvoice = inv.invoice_id
                                             AND inv.is_deleted = 0
        INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                       AND inv_grp.is_deleted = 0
        INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                          AND pb.is_deleted = 0
        INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                              AND proj.is_deleted = 0
        INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
                                            AND cli.is_deleted = 0
        LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                               AND clAddr.addr_type = 'P'
                                                               AND clAddr.is_deleted = 0
        LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON tmp_inv.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                             AND cliProd.is_deleted = 0;

      INSERT #tmp_tx
             (noffset,
              crectype,
              ndisporder,
              caggregate,
              idclient_prod_job_num,
              cprojectgl,
              cjobgl,
              cworkdiv,
              chomedivname,
              cworkdept,
              chomedeptname,
              cengageid,
              cpaydesc,
              cpaytype,
              nunits,
              ndebit,
              ncredit)
      SELECT     1 AS nOffset,
                 'E' AS crectype,
                 1 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 COALESCE(MAX(tcg.client_prod_job_num_id), MAX(tmp_key.idclient_prod_job_num)) AS idclient_prod_job_num,
                 ISNULL(tcg.tk2_val, '') AS cprojectgl,
                 ISNULL(tcg.tk1_val, '') AS cjobgl,
                 ISNULL(tcg.tk3_val, '') AS cworkdiv,
                 tmp_key.chomedivname AS chomedivname,
                 ISNULL(tcg.tk4_val, '') AS cworkdept,
                 tmp_key.chomedeptname AS chomedeptname,
                 '' AS cengageid,
                 pay_type.description AS cpaydesc,
                 pay_type.pay_type AS cpaytype,
                 SUM(tcg.g_hours) AS nunits,
                 SUM(tcg.g_gross) AS ndebit,
                 0 AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tmp_key.idtimecard_header = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tmp_key.idclient_prod_job_num = ISNULL(tcg.client_prod_job_num_id, 0)
                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON tcg.pay_type_id = pay_type.pay_type_id
      GROUP      BY
        inv.invoice_num,
        ISNULL(tcg.client_prod_job_num_id, 0),
        ISNULL(tcg.tk1_val, ''),
        ISNULL(tcg.tk2_val, ''),
        ISNULL(tcg.tk3_val, ''),
        tmp_key.chomedivname,
        ISNULL(tcg.tk4_val, ''),
        tmp_key.chomedeptname,
        pay_type.pay_type,
        pay_type.description
      UNION ALL
      SELECT     1 AS nOffset,
                 'E' AS crectype,
                 1 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 COALESCE(MAX(tce.client_prod_job_num_id), MAX(tmp_key.idclient_prod_job_num)) AS idclient_prod_job_num,
                 ISNULL(tce.tk2_val, '') AS cprojectgl,
                 ISNULL(tce.tk1_val, '') AS cjobgl,
                 ISNULL(tce.tk3_val, '') AS cworkdiv,
                 tmp_key.chomedivname AS chomedivname,
                 ISNULL(tce.tk4_val, '') AS cworkdept,
                 tmp_key.chomedeptname AS chomedeptname,
                 '' AS cengageid,
                 pay_type.description AS cpaydesc,
                 pay_type.pay_type AS cpaytype,
                 SUM(tce.expense_quantity) AS nunits,
                 SUM(tce.expense_amount) AS ndebit,
                 0 AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tmp_key.idtimecard_header = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_expense tce ON tch.timecard_header_id = tce.timecard_header_id
                                           AND tmp_key.idclient_prod_job_num = ISNULL(tce.client_prod_job_num_id, 0)
                                           AND tce.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON tce.pay_type_id = pay_type.pay_type_id
      GROUP      BY
        inv.invoice_num,
        ISNULL(tce.client_prod_job_num_id, 0),
        ISNULL(tce.tk1_val, ''),
        ISNULL(tce.tk2_val, ''),
        ISNULL(tce.tk3_val, ''),
        tmp_key.chomedivname,
        ISNULL(tce.tk4_val, ''),
        tmp_key.chomedeptname,
        pay_type.pay_type,
        pay_type.description
      UNION ALL
      SELECT     1 AS nOffset,
                 'E' AS crectype,
                 1 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 NULL AS idclient_prod_job_num,
                 ISNULL(tco.tk2_val, '') AS cprojectgl,
                 ISNULL(tco.tk1_val, '') AS cjobgl,
                 ISNULL(tco.tk3_val, '') AS cworkdiv,
                 tmp_key.chomedivname AS chomedivname,
                 ISNULL(tco.tk4_val, '') AS cworkdept,
                 tmp_key.chomedeptname AS chomedeptname,
                 '' AS cengageid,
                 pay_type.description AS cpaydesc,
                 pay_type.pay_type AS cpaytype,
                 SUM(tco.other_pay_quantity) AS nunits,
                 SUM(tco.other_pay_total_gross) AS ndebit,
                 0 AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tmp_key.idtimecard_header = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tch.timecard_header_id = tco.timecard_header_id
                                             AND tco.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pay_type ON tco.pay_type_id = pay_type.pay_type_id
      GROUP      BY
        inv.invoice_num,
        ISNULL(tco.tk1_val, ''),
        ISNULL(tco.tk2_val, ''),
        ISNULL(tco.tk3_val, ''),
        tmp_key.chomedivname,
        ISNULL(tco.tk4_val, ''),
        tmp_key.chomedeptname,
        pay_type.pay_type,
        pay_type.description;

      --
      --	billing (taxes)
      --
      INSERT #tmp_tx
             (noffset,
              crectype,
              ndisporder,
              caggregate,
              idclient_prod_job_num,
              cprojectgl,
              cjobgl,
              cworkdiv,
              chomedivname,
              cworkdept,
              chomedeptname,
              cengageid,
              cpaydesc,
              cpaytype,
              nunits,
              ndebit,
              ncredit)
      SELECT     1 AS nOffset,
                 'T' AS crectype,
                 3 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num) AS idclient_prod_job_num,
                 ISNULL(billing.tk2_val, '') AS cprojectgl,
                 ISNULL(billing.tk1_val, '') AS cjobgl,
                 ISNULL(billing.tk3_val, '') AS cworkdiv,
                 tmp_key.chomedivname AS chomedivname,
                 ISNULL(billing.tk4_val, '') AS cworkdept,
                 tmp_key.chomedeptname AS chomedeptname,
                 '' AS cengageid,
                 taxType.description AS cpaydesc,
                 REPLACE((Capspay.fn_regex_replace_gl_posting('[0-9\-]', '', taxType.tax_type)), 'ER_', '') AS cpaytype,
                 0 AS nunits,
                 SUM(billing.amount) AS ndebit,
                 0 AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON tmp_key.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON tmp_key.idtimecard_header = billing.timecard_header_id
                                                            AND tmp_key.idclient_prod_job_num = COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num)
                                                            AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      GROUP      BY
        inv.invoice_num,
        COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num),
        ISNULL(billing.tk1_val, ''),
        ISNULL(billing.tk2_val, ''),
        ISNULL(billing.tk3_val, ''),
        tmp_key.chomedivname,
        ISNULL(billing.tk4_val, ''),
        tmp_key.chomedeptname,
        REPLACE((Capspay.fn_regex_replace_gl_posting('[0-9\-]', '', taxType.tax_type)), 'ER_', ''),
        taxType.description;

      --
      --	billing (WC)
      --
      INSERT #tmp_tx
             (noffset,
              crectype,
              ndisporder,
              caggregate,
              idclient_prod_job_num,
              cprojectgl,
              cjobgl,
              cworkdiv,
              chomedivname,
              cworkdept,
              chomedeptname,
              cengageid,
              cpaydesc,
              cpaytype,
              nunits,
              ndebit,
              ncredit)
      SELECT     1 AS nOffset,
                 'WC' AS crectype,
                 3 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num) AS idclient_prod_job_num,
                 ISNULL(billing.tk2_val, '') AS cprojectgl,
                 ISNULL(billing.tk1_val, '') AS cjobgl,
                 ISNULL(billing.tk3_val, '') AS cworkdiv,
                 tmp_key.chomedivname AS chomedivname,
                 ISNULL(billing.tk4_val, '') AS cworkdept,
                 tmp_key.chomedeptname AS chomedeptname,
                 '' AS cengageid,
                 'WC' AS cpaydesc,
                 'WC' AS cpaytype,
                 0 AS nunits,
                 SUM(billing.amount) AS ndebit,
                 0 AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tmp_key.idtimecard_header = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp billing ON tmp_key.idtimecard_header = billing.timecard_header_id
                                                                     AND tmp_key.idclient_prod_job_num = COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num)
                                                                     AND billing.is_deleted = 0
      GROUP      BY
        inv.invoice_num,
        COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num),
        ISNULL(billing.tk1_val, ''),
        ISNULL(billing.tk2_val, ''),
        ISNULL(billing.tk3_val, ''),
        tmp_key.chomedivname,
        ISNULL(billing.tk4_val, ''),
        tmp_key.chomedeptname;

      --
      --	billing (Fees)
      --
      INSERT #tmp_tx
             (noffset,
              crectype,
              ndisporder,
              caggregate,
              idclient_prod_job_num,
              cprojectgl,
              cjobgl,
              cworkdiv,
              chomedivname,
              cworkdept,
              chomedeptname,
              cengageid,
              cpaydesc,
              cpaytype,
              nunits,
              ndebit,
              ncredit)
      SELECT     1 AS nOffset,
                 'F' AS crectype,
                 4 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num) AS idclient_prod_job_num,
                 ISNULL(billing.tk2_val, '') AS cprojectgl,
                 ISNULL(billing.tk1_val, '') AS cjobgl,
                 ISNULL(billing.tk3_val, '') AS cworkdiv,
                 tmp_key.chomedivname AS chomedivname,
                 ISNULL(billing.tk4_val, '') AS cworkdept,
                 tmp_key.chomedeptname AS chomedeptname,
                 '' AS cengageid,
                 feeType.description AS cpaydesc,
                 feeType.fee_type AS cpaytype,
                 0 AS nunits,
                 SUM(billing.amount) AS ndebit,
                 0 AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tmp_key.idtimecard_header = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee billing ON tmp_key.idtimecard_header = billing.timecard_header_id
                                                            AND tmp_key.idclient_prod_job_num = COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num)
                                                            AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
      GROUP      BY
        inv.invoice_num,
        COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num),
        ISNULL(billing.tk1_val, ''),
        ISNULL(billing.tk2_val, ''),
        ISNULL(billing.tk3_val, ''),
        tmp_key.chomedivname,
        ISNULL(billing.tk4_val, ''),
        tmp_key.chomedeptname,
        feeType.fee_type,
        feeType.description;

      --
      --	fringes
      --
      INSERT #tmp_tx
             (noffset,
              crectype,
              ndisporder,
              caggregate,
              idclient_prod_job_num,
              cprojectgl,
              cjobgl,
              cworkdiv,
              chomedivname,
              cworkdept,
              chomedeptname,
              cengageid,
              cpaydesc,
              cpaytype,
              nunits,
              ndebit,
              ncredit)
      SELECT     1 AS nOffset,
                 'T' AS crectype,
                 3 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 COALESCE(fringe.client_prod_job_num_id, tmp_key.idclient_prod_job_num) AS idclient_prod_job_num,
                 ISNULL(fringe.tk2_val, '') AS cprojectgl,
                 ISNULL(fringe.tk1_val, '') AS cjobgl,
                 ISNULL(fringe.tk3_val, '') AS cworkdiv,
                 tmp_key.chomedivname AS chomedivname,
                 ISNULL(fringe.tk4_val, '') AS cworkdept,
                 tmp_key.chomedeptname AS chomedeptname,
                 '' AS cengageid,
                 ISNULL(frType.description, '') AS cpaydesc,
                 ISNULL(frType.fringe_sub_type, '') AS cpaytype,
                 0 AS nunits,
                 SUM(fringe.fringe_amount) AS ndebit,
                 0 AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tmp_key.idtimecard_header = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe fringe ON tmp_key.idtimecard_header = fringe.timecard_header_id
                                             AND tmp_key.idclient_prod_job_num = COALESCE(fringe.client_prod_job_num_id, tmp_key.idclient_prod_job_num)
                                             AND fringe.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON fringe.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1 AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      GROUP      BY
        inv.invoice_num,
        COALESCE(fringe.client_prod_job_num_id, tmp_key.idclient_prod_job_num),
        ISNULL(fringe.tk1_val, ''),
        ISNULL(fringe.tk2_val, ''),
        ISNULL(fringe.tk3_val, ''),
        tmp_key.chomedivname,
        ISNULL(fringe.tk4_val, ''),
        tmp_key.chomedeptname,
        ISNULL(frType.fringe_sub_type, ''),
        ISNULL(frType.description, '');

      --	batch fees
      --
      --
      -- Credit OFFSET TO Account:8888 (E, T)
      --
      SELECT TOP 0 *
      INTO   #tmp_tx2
      FROM   #tmp_tx;

      INSERT #tmp_tx2
      SELECT *
      FROM   #tmp_tx;

      INSERT #tmp_tx
             (noffset,
              crectype,
              ndisporder,
              caggregate,
              idclient_prod_job_num,
              cprojectgl,
              cjobgl,
              cworkdiv,
              chomedivname,
              cworkdept,
              chomedeptname,
              cengageid,
              cpaydesc,
              cpaytype,
              nunits,
              ndebit,
              ncredit)
      SELECT 2 AS nOffset,
             crectype,
             ndisporder,
             caggregate,
             idclient_prod_job_num,
             '000' AS cprojectgl,
             '000' AS cjobgl,
             '' AS cworkdiv,
             '' AS chomedivname,
             '' AS cworkdept,
             '' AS chomedeptname,
             '8888' AS cengageid,
             cpaydesc,
             cpaytype,
             SUM(nunits) AS nunits,
             0 AS ndebit,
             SUM(ndebit) AS ncredit
      FROM   #tmp_tx2
      GROUP  BY
        crectype,
        ndisporder,
        caggregate,
        idclient_prod_job_num,
        cpaydesc,
        cpaytype;

      --
      --	billable deductions
      --
      INSERT #tmp_tx
             (noffset,
              crectype,
              ndisporder,
              caggregate,
              idclient_prod_job_num,
              cprojectgl,
              cjobgl,
              cworkdiv,
              chomedivname,
              cworkdept,
              chomedeptname,
              cengageid,
              cpaydesc,
              cpaytype,
              nunits,
              ndebit,
              ncredit)
      SELECT     2 AS nOffset,
                 'D' AS crectype,
                 2 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num) AS idclient_prod_job_num,
                 '000' AS cprojectgl,
                 '000' AS cjobgl,
                 '' AS cworkdiv,
                 '' AS chomedivname,
                 '' AS cworkdept,
                 '' AS chomedeptname,
                 '8888' AS cengageid,
                 ISNULL(dedType.description, '') AS cpaydesc,
                 ISNULL(dedType.deduction_type, '') AS cpaytype,
                 0 AS nunits,
                 0 AS ndebit,
                 SUM(billing.amount) AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tmp_key.idtimecard_header = billing.timecard_header_id
                                                                  AND tmp_key.idclient_prod_job_num = COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num)
                                                                  AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
      GROUP      BY
        inv.invoice_num,
        COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num),
        ISNULL((dedType.description), ''),
        ISNULL((dedType.deduction_type), '');

      --
      --	billable deductions: offset (9999)
      --
      INSERT #tmp_tx
             (noffset,
              crectype,
              ndisporder,
              caggregate,
              idclient_prod_job_num,
              cprojectgl,
              cjobgl,
              cworkdiv,
              chomedivname,
              cworkdept,
              chomedeptname,
              cengageid,
              cpaydesc,
              cpaytype,
              nunits,
              ndebit,
              ncredit)
      SELECT     3 AS nOffset,
                 'D' AS crectype,
                 2 AS ndisporder,
                 inv.invoice_num AS caggregate,
                 COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num) AS idclient_prod_job_num,
                 '000' AS cprojectgl,
                 '000' AS cjobgl,
                 '' AS cworkdiv,
                 '' AS chomedivname,
                 '' AS cworkdept,
                 '' AS chomedeptname,
                 '9999' AS cengageid,
                 ISNULL(dedType.description, '') AS cpaydesc,
                 ISNULL(dedType.deduction_type, '') AS cpaytype,
                 0 AS nunits,
                 SUM(billing.amount) AS ndebit,
                 0 AS ncredit
      FROM       #tmp_keys tmp_key
      INNER JOIN Capspay.Pr_Invoice inv ON tmp_key.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tmp_key.idtimecard_header = billing.timecard_header_id
                                                                  AND tmp_key.idclient_prod_job_num = COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num)
                                                                  AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
      GROUP      BY
        inv.invoice_num,
        COALESCE(billing.client_prod_job_num_id, tmp_key.idclient_prod_job_num),
        ISNULL((dedType.description), ''),
        ISNULL((dedType.deduction_type), '');

      --  ----------------------------
      --  final resulset
      --  ----------------------------
      CREATE TABLE #tmp_result
        (
           caggregate     VARCHAR(150),
           cfiltercust    VARCHAR(150),
           cfilterinvdt   VARCHAR(150),
           cjobno         VARCHAR(150) NULL,
           cinvtrans      VARCHAR(1000),
           dinvoice       DATE,
           dinvworkstart  DATE,
           dinvworkend    DATE,
           ccompany       VARCHAR(150),
           cjobname       VARCHAR(150),
           cpono          VARCHAR(150),
           cjobprod       VARCHAR(150),
           ccustprdno     VARCHAR(150),
           cprddesc       VARCHAR(150),
           noffset        SMALLINT,
           crectype       CHAR(2),
           ndisporder     INT,
           cprojectgl     VARCHAR(150) NULL,
           cjobgl         VARCHAR(150) NULL,
           cworkdiv       VARCHAR(150) NULL,
           chomedivname   VARCHAR(150) NULL,
           cworkdept      VARCHAR(150) NULL,
           chomedeptname  VARCHAR(150),
           cengageid      VARCHAR(150) NULL,
           cpaydesc       VARCHAR(150),
           cpaytype       VARCHAR(120),
           nunits         DECIMAL(10, 4),
           ndebit         DECIMAL(18, 2),
           ncredit        DECIMAL(18, 2),
           am_creportuser VARCHAR(150),
           am_ccompany    VARCHAR(150),
           am_ctitle      VARCHAR(150),
           paramstr       VARCHAR(1000)
        );

      INSERT #tmp_result
      SELECT    #tmp_Tx.caggregate,
                #tmp_Hdr.cfiltercust,
                #tmp_Hdr.cfilterinvdt,
                #tmp_Hdr.cjobno,
                #tmp_Hdr.cinvtrans,
                #tmp_Hdr.dinvoice,
                #tmp_Hdr.dinvworkstart,
                #tmp_Hdr.dinvworkend,
                #tmp_Hdr.ccompany,
                #tmp_Hdr.cjobname,
                #tmp_Hdr.cpono,
                #tmp_Hdr.cjobprod,
                #tmp_Hdr.ccustprdno,
                #tmp_Hdr.cprddesc,
                #tmp_Tx.noffset,
                #tmp_Tx.crectype,
                #tmp_Tx.ndisporder,
                #tmp_Tx.cprojectgl,
                #tmp_Tx.cjobgl,
                #tmp_Tx.cworkdiv,
                #tmp_Tx.chomedivname,
                #tmp_Tx.cworkdept,
                #tmp_Tx.chomedeptname,
                #tmp_Tx.cengageid,
                #tmp_Tx.cpaydesc,
                #tmp_Tx.cpaytype,
                #tmp_Tx.nunits,
                #tmp_Tx.ndebit,
                #tmp_Tx.ncredit,
                -- additional columns for AM variables
                @V_User_Name AS AM_cReportUser,
                @V_Eor_Name AS AM_cCompany,
                'G/L Posting Report' AS AM_cTitle,
                @Swgv_Paramstr AS paramStr
      FROM      #tmp_tx
      LEFT JOIN #tmp_hdr ON #tmp_Tx.caggregate = #tmp_Hdr.caggregate
                            AND #tmp_Tx.idclient_prod_job_num = #tmp_Hdr.idclient_prod_job_num;

      SELECT caggregate,
             cfiltercust,
             cfilterinvdt,
             cjobno,
             cinvtrans,
             FORMAT(dinvoice, 'M/d/yy') AS dinvoice,
             FORMAT(dinvworkstart, 'M/d/yy') AS dinvworkstart,
             FORMAT(dinvworkend, 'M/d/yy') AS dinvworkend,
             dinvworkstart,
             dinvworkend,
             ccompany,
             cjobname,
             cpono,
             cjobprod,
             ccustprdno,
             cprddesc,
             noffset,
             crectype,
             ndisporder,
             cprojectgl,
             cjobgl,
             cworkdiv,
             chomedivname,
             cworkdept,
             chomedeptname,
             cengageid,
             cpaydesc,
             cpaytype,
             nunits,
             ndebit,
             ncredit,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tmp_result
      ORDER  BY
        caggregate,
        noffset,
        cprojectgl,
        cjobgl,
        cworkdiv,
        cworkdept,
        cengageid,
        ndisporder,
        nunits DESC;

      ----------------------------------------------------------------------------------------------------
      --  Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys;

      IF OBJECT_ID('tempdb..#tmp_keys_inv') IS NOT NULL
        DROP TABLE #tmp_keys_inv;

      IF OBJECT_ID('tempdb..#tmp_tx') IS NOT NULL
        DROP TABLE #tmp_tx;

      IF OBJECT_ID('tempdb..#tmp_tx2') IS NOT NULL
        DROP TABLE #tmp_tx2;

      IF OBJECT_ID('tempdb..#tmp_Hdr') IS NOT NULL
        DROP TABLE #tmp_hdr;

      IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
        DROP TABLE #tmp_result;
  ----------------------------------------------------------------------------------------------------
  END; 
