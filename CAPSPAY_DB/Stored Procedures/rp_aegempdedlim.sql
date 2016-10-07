SET QUOTED_IDENTIFIER OFF;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[rp_aegempdedlim] @pClient_from      VARCHAR(50),
                                             @pClient_to        VARCHAR(50),
                                             @pInvoice_from     VARCHAR(50),
                                             @pInvoice_to       VARCHAR(50),
                                             @pJob_from         VARCHAR(50),
                                             @pJob_to           VARCHAR(50),
                                             @pBatch_from       VARCHAR(50),
                                             @pBatch_to         VARCHAR(50),
                                             @pSSN_from         VARCHAR(50),
                                             @pSSN_to           VARCHAR(50),
                                             @pInvoiceDate_from VARCHAR(50),
                                             @pInvoiceDate_to   VARCHAR(50),

                                             -- Regular parameters
                                             @pSortBy           VARCHAR(50),
                                             @peor              BIGINT,
                                             @pUserId           BIGINT,
                                             @pPrintParams      SMALLINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      --Handling empty string and zeoroes
      IF @pClient_from = ''
        SET @pClient_from = NULL;

      IF @pClient_to = ''
        SET @pClient_to = NULL;

      IF @pInvoice_from = ''
        SET @pInvoice_from = NULL;

      IF @pInvoice_to = ''
        SET @pInvoice_to = NULL;

      IF @pJob_from = ''
        SET @pJob_from = NULL;

      IF @pJob_to = ''
        SET @pJob_to = NULL;

      IF @pBatch_from = ''
        SET @pBatch_from = NULL;

      IF @pBatch_to = ''
        SET @pBatch_to = NULL;

      IF @pSSN_from = ''
        SET @pSSN_from = NULL;

      IF @pSSN_to = ''
        SET @pSSN_to = NULL;

      IF @pInvoiceDate_from = ''
        SET @pInvoiceDate_from = NULL;

      IF @pInvoiceDate_to = ''
        SET @pInvoiceDate_to = NULL;

      -- Handling To params
      IF @pInvoice_to IS NULL
        SET @pInvoice_to = @pInvoice_from;

      IF @pBatch_to IS NULL
        SET @pBatch_to = @pBatch_from;

      IF @pSSN_to IS NULL
        SET @pSSN_to = @pSSN_from;

      --
      -- --------------------------------------------------------------------------------
      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tAmountsEmp') IS NOT NULL
        DROP TABLE #tAmountsEmp;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking;

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tFinal;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys;

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      DECLARE @ParamStr VARCHAR(MAX);
      DECLARE @Sql NVARCHAR(MAX);

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@pClient_from, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@pJob_from, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      SET @ParamStr = '';

      IF @peor IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Corp: ', (SELECT corp_name
                                                     FROM   CapsPay.Aa_eor
                                                     WHERE  eor_id = @peor), ';    ');

      IF @pInvoice_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice #: ', @pInvoice_from);

            IF @pInvoice_to IS NOT NULL
               AND @pInvoice_to != @pInvoice_from
              SET @ParamStr = concat(@ParamStr, ' to ', @pInvoice_to, ';    ');
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      IF @pBatch_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Batch #: ', @pBatch_from);

            IF @pJob_from IS NOT NULL
               AND @pBatch_to != @pBatch_from
              SET @ParamStr = concat(@ParamStr, ' to ', @pBatch_to, ';    ');
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      IF @pSSN_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Employee #: ', @pSSN_from);

            IF @pSSN_to IS NOT NULL
               AND @pSSN_to != @pSSN_from
              SET @ParamStr = concat(@ParamStr, ' to ', @pSSN_to, ';    ');
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', @pInvoiceDate_from); --CONVERT(VARCHAR, CONVERT(DATETIME,@pInvoiceDate_from),100) ) 
            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @ParamStr = concat(@ParamStr, ' to ', @pInvoiceDate_to); --CONVERT(VARCHAR, CONVERT(DATETIME,@pInvoiceDate_to),100), ';    ')  
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ');
        END;

      IF @pSortBy IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Sort By: ', @pSortBy);
      ELSE
        SET @ParamStr = concat(@ParamStr, ';    ');

      --Keys
      CREATE TABLE #tmpKeys
        (
           idpay_sheet    BIGINT,
           ideor_employee INT,
           idclient       INT,
           idproject      INT
        );

      -- amounts per employee or YTD amounts.
      CREATE TABLE #tAmountsEmp
        (
           idpay_sheet    BIGINT,
           ideor_employee BIGINT,
           deduction_type VARCHAR(50),
           description    VARCHAR(50),
           nytdded        DECIMAL(16, 2),
           ndedlimit      DECIMAL(16, 2),
           period         VARCHAR(10)
        );

      --Find Keys
      INSERT INTO #tmpKeys
                  (idpay_sheet,
                   ideor_employee,
                   idclient,
                   idproject)
      SELECT     tcHed.pay_sheet_id AS idpay_sheet,
                 tcHed.eor_employee_id AS ideor_employee,
                 inv_grp.client_id AS idclient,
                 inv_grp.project_id AS idproject
      FROM       CapsPay.Pa_batch batch
      INNER JOIN CapsPay.Pr_invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_invoice_group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN CapsPay.Tc_timecard_header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN CapsPay.Eo_eor_employee eor ON tcHed.eor_employee_id = eor.eor_employee_id
      INNER JOIN CapsPay.Eo_eor_employee_master mast ON eor.eor_employee_master_id = mast.eor_employee_master_id
      INNER JOIN CapsPay.Cl_client clc ON inv_grp.client_id = clc.client_id
      INNER JOIN CapsPay.Cl_project clp ON inv_grp.project_id = clp.project_id
      WHERE      inv_grp.eor_id = @peor
                 AND mast.ssn BETWEEN isnull(@pSSN_from, mast.ssn) AND isnull(@pSSN_to, mast.ssn)
                 AND (@pClient_from IS NULL
                       OR (clc.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@pJob_from IS NULL
                       OR (clp.project_id IN (SELECT *
                                              FROM   #tmp_project_id)))
                 AND inv.invoice_num BETWEEN isnull(@pInvoice_from, inv.invoice_num) AND isnull(@pInvoice_to, inv.invoice_num)
                 AND batch.batch_id BETWEEN isnull(@pBatch_from, batch.batch_id) AND isnull(@pBatch_to, batch.batch_id)
                 AND inv_grp.pay_date BETWEEN isnull(@pInvoiceDate_from, inv_grp.pay_date) AND isnull(@pInvoiceDate_to, inv_grp.pay_date);

      INSERT INTO #tAmountsEmp
                  (idpay_sheet,
                   ideor_employee,
                   deduction_type,
                   description,
                   nytdded,
                   ndedlimit,
                   period)
      -- YTD amounts together
      -- YTD amounts deductions, limits and period
      SELECT    ded.idpay_sheet,
                ded.ideor_employee,
                ded.deduction_type,
                ded.description,
                ded.nytdded,
                isnull(lim.ndedlimit, 0) AS ndedlimit,
                isnull(lim.period, 'A') AS period
      FROM      (SELECT     pps.pay_sheet_id AS idpay_sheet,
                            eorem.eor_employee_id AS ideor_employee,
                            MAX(pdt.deduction_type_id) AS idDeduction_type,
                            pdt.deduction_type,
                            MAX(pdt.description) AS description,
                            SUM(isnull(amount, 0)) AS nytdded
                 FROM       CapsPay.Tc_timecard_deduction ttd
                 INNER JOIN CapsPay.Pr_deduction_type pdt ON ttd.deduction_type_id = pdt.deduction_type_id
                                                             AND ttd.is_deleted = 0
                                                             AND ttd.is_not_taken = 0
                                                             AND pdt.is_deleted = 0
                 INNER JOIN Capspay.Tc_timecard_header tth ON ttd.timecard_header_id = tth.timecard_header_id
                                                              AND tth.is_deleted = 0
                 INNER JOIN CapsPay.Ps_pay_sheet pps ON tth.pay_sheet_id = pps.pay_sheet_id
                                                        AND pps.is_deleted = 0
                 INNER JOIN CapsPay.Eo_eor_employee eorem ON pps.eor_employee_id = eorem.eor_employee_id
                                                             AND eorem.is_deleted = 0
                 WHERE      pps.pay_year = isnull(YEAR(GETDATE()), pps.pay_year)
                 GROUP      BY
                  pps.pay_sheet_id,
                  eorem.eor_employee_id,
                  pdt.deduction_type) ded
      LEFT JOIN (
                -- Deductions limit and period
                SELECT     DISTINCT
                           ed.eor_employee_id AS ideor_employee,
                           ed.deduction_type_id AS idDeduction_type,
                           pdt.deduction_type,
                           pdt.description,
                           CASE ed.cap_ytd_amt
                             WHEN 0 THEN
                               ed.cap_lifetime_amt
                             ELSE
                               ed.cap_ytd_amt
                           END AS ndedlimit,
                           CASE ed.cap_ytd_amt
                             WHEN 0 THEN
                               'Y'
                             ELSE
                               'A'
                           END AS period
                 FROM       CapsPay.Eo_eor_employee_deduction ed
                 INNER JOIN CapsPay.Pr_deduction_type pdt ON ed.deduction_type_id = pdt.deduction_type_id
                 WHERE      pdt.is_deleted = 0) lim ON ded.ideor_employee = lim.ideor_employee
                                                       AND ded.iddeduction_type = lim.iddeduction_type
      UNION ALL
      -- YTD amounts garnishments
      SELECT     psd.pay_sheet_id AS idpay_sheet,
                 eg.eor_employee_id AS ideor_employee,
                 garnType.garnishment_type AS deduction_type,
                 MAX(eg.identifier) AS description,
                 SUM(isnull(amount, 0)) AS nytdded,
                 isnull(SUM(eg.amt_due), 0) AS ndedlimit,
                 isnull(MAX(eg.pay_cycle), 'A') AS period
      FROM       CapsPay.Ps_deduction psd
      INNER JOIN CapsPay.Eo_eor_employee_garnishment eg ON psd.eor_employee_garnishment_id = eg.eor_employee_garnishment_id
                                                           AND eg.is_deleted = 0
                                                           AND psd.is_deleted = 0
      INNER JOIN CapsPay.Pr_garnishment_type garnType ON eg.garnishment_type_id = garnType.garnishment_type_id
      INNER JOIN CapsPay.Eo_eor_employee eorem ON eg.eor_employee_id = eorem.eor_employee_id
                                                  AND eorem.is_deleted = 0
      GROUP      BY
        psd.pay_sheet_id,
        eg.eor_employee_id,
        garnType.garnishment_type
      UNION ALL
      -- YTD amounts minor trust fund
      SELECT     MAX(psd.pay_sheet_id) AS idpay_sheet,
                 emtf.eor_employee_id AS ideor_employee,
                 'MINOR TRUST' AS deduction_type,
                 'MINOR TRUST' AS description,
                 SUM(isnull(amount, 0)) AS nytdded,
                 0.00 AS ndedlimit,
                 'N/A' AS period
      FROM       CapsPay.Ps_deduction psd
      INNER JOIN CapsPay.Eo_eor_employee_minor_trust_fund emtf ON psd.eor_employee_minor_trust_fund_id = emtf.eor_employee_minor_trust_fund_id
                                                                  AND emtf.is_deleted = 0
                                                                  AND psd.is_deleted = 0
      INNER JOIN CapsPay.Ps_pay_sheet pps ON psd.pay_sheet_id = pps.pay_sheet_id
                                             AND pps.is_deleted = 0
      INNER JOIN CapsPay.Eo_eor_employee eorem ON emtf.eor_employee_id = eorem.eor_employee_id
                                                  AND eorem.is_deleted = 0
      GROUP      BY
        emtf.eor_employee_id;

      -- Create table tWorking
      CREATE TABLE #tWorking
        (
           cjobno         VARCHAR(50),
           ccompany       VARCHAR(100),
           cjobname       VARCHAR(50),
           cjobprod       VARCHAR(50),
           cempname       VARCHAR(50),
           cssn           VARCHAR(15),
           cpono          VARCHAR(50),
           cstatus        VARCHAR(10),
           cfedid         VARCHAR(20),
           cempno         VARCHAR(20),
           cempyco        VARCHAR(50),
           idpay_sheet    BIGINT,
           ideor_employee BIGINT,
           ideor          BIGINT,
           idproject      BIGINT,
           idclient       BIGINT,
           idbatch        BIGINT,
           invoice_date   DATE,
           invoice_num    VARCHAR(15),
           -- additional columns for AM variables    
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        );

      -- Create working table
      INSERT INTO #tWorking
                  (cjobno,
                   ccompany,
                   cjobname,
                   cjobprod,
                   cempname,
                   cssn,
                   cpono,
                   cstatus,
                   cfedid,
                   cempno,
                   cempyco,
                   idpay_sheet,
                   ideor_employee,
                   ideor,
                   idproject,
                   idclient,
                   idbatch,
                   invoice_date,
                   invoice_num,
                   -- additional columns for AM variables
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT          DISTINCT
                      clp.job_number AS cjobno,
                      clc.client_name AS company,
                      clp.proj_name AS cjobname,
                      contType.contract_type AS cjobprod,
                      concat(mast.last_name, ', ', mast.first_name, ', ', mast.middle_initial) AS cempname,
                      concat('xxx', '-', 'xx', '-', isnull(RIGHT(mast.ssn, 4), 'xxxx')) AS cssn,
                      clcpjn.prod_job_num AS cpono,
                      eorem.status AS cstatus,
                      NULL AS cfedid,
                      NULL AS cempno,
                      NULL AS cempyco,
                      pps.pay_sheet_id AS idpay_sheet,
                      eorem.eor_employee_id AS ideor_employee,
                      prig.eor_id AS ideor,
                      clp.project_id AS idProject,
                      clc.client_id AS idClient,
                      pab.batch_id AS idBatch,
                      prig.pay_date AS invoice_date,
                      pri.invoice_num,
                      concat(isnull(ss_user.first_name, ''), ' ', isnull(ss_user.last_name, '')) AS AM_cReportUser,
                      eor.corp_name AS AM_cCompany,
                      'Employee Deduction Limit (AEG)' AS AM_cTitle,
                      CASE
                        WHEN @pPrintParams = 1 THEN
                          @ParamStr
                        ELSE
                          ''
                      END AS paramStr
      FROM            CapsPay.Pr_invoice_group prig
      INNER JOIN      CapsPay.Pr_invoice pri ON prig.invoice_group_id = pri.invoice_group_id
                                                AND pri.is_deleted = 0
                                                AND prig.is_deleted = 0
      INNER JOIN      CapsPay.Pa_batch pab ON pri.invoice_id = pab.invoice_id
                                              AND pab.is_deleted = 0
      INNER JOIN      CapsPay.Cl_client clc ON prig.client_id = clc.client_id
      INNER JOIN      CapsPay.Cl_project clp ON prig.project_id = clp.project_id
      LEFT JOIN       CapsPay.Cl_client_prod_job_num clcpjn ON clp.client_prod_job_num_id = clcpjn.client_prod_job_num_id
      INNER JOIN      CapsPay.Hg_contract_type contType ON clp.contract_type_id = contType.contract_type_id
      INNER JOIN      CapsPay.Ps_pay_sheet pps ON prig.invoice_group_id = pps.invoice_group_id
                                                  AND pps.is_deleted = 0
      INNER JOIN      CapsPay.Em_project_employee proj_emp ON pps.project_employee_id = proj_emp.project_employee_id
                                                              AND proj_emp.is_deleted = 0
      INNER JOIN      CapsPay.Em_employee em ON proj_emp.employee_id = em.employee_id
                                                AND em.is_deleted = 0
      INNER JOIN      CapsPay.Eo_eor_employee eorem ON pps.eor_employee_id = eorem.eor_employee_id
                                                       AND eorem.is_deleted = 0
      INNER JOIN      CapsPay.Eo_eor_employee_master mast ON eorem.eor_employee_master_id = mast.eor_employee_master_id
      INNER JOIN      CapsPay.Aa_employee_type emp_type ON eorem.employee_type_id = emp_type.employee_type_id
                                                           AND emp_type.is_deleted = 0
      LEFT OUTER JOIN CapsPay.Eo_eor_loan_out_corp eorloc ON eorem.eor_loan_out_corp_id = eorloc.eor_loan_out_corp_id
                                                             AND eorloc.is_deleted = 0
      LEFT JOIN       CapsPay.Aa_eor eor ON prig.eor_id = eor.eor_id
                                            AND eor.is_deleted = 0
      LEFT JOIN       CapsPay.Ax_office axo ON pab.office_id = axo.office_id
                                               AND axo.is_deleted = 0
      LEFT JOIN       CapsPay.Sys_security_user ss_user ON ss_user.security_user_id = @pUserId
                                                           AND ss_user.is_deleted = 0
      WHERE           prig.eor_id = @peor
                      AND mast.ssn BETWEEN isnull(@pSSN_from, mast.ssn) AND isnull(@pSSN_to, mast.ssn)
                      AND (@pClient_from IS NULL
                            OR (clc.client_id IN (SELECT *
                                                  FROM   #tmp_client_id)))
                      AND (@pJob_from IS NULL
                            OR (clp.project_id IN (SELECT *
                                                   FROM   #tmp_project_id)))
                      AND pri.invoice_num BETWEEN isnull(@pInvoice_from, pri.invoice_num) AND isnull(@pInvoice_to, pri.invoice_num)
                      AND pab.batch_id BETWEEN isnull(@pBatch_from, pab.batch_id) AND isnull(@pBatch_to, pab.batch_id)
                      AND prig.pay_date BETWEEN isnull(@pInvoiceDate_from, prig.pay_date) AND isnull(@pInvoiceDate_to, prig.pay_date);

      -- Create final report table
      CREATE TABLE #tFinal
        (
           caggregate     VARCHAR(50),-- This is invoice --
           cjobno         VARCHAR(50),
           cinvtrans      VARCHAR(50),-- This is probably batch number -- use pa_batch_am_trans
           dinvoice       DATE,-- 
           dinvworkstart  DATE,--
           dinvworkend    DATE,--
           ccompany       VARCHAR(100),
           cjobname       VARCHAR(50),
           cpono          VARCHAR(50),-- Unknown value in new system, set to null, reported in spreadsheet AEG-Missing-Columns.xsl
           cjobprod       VARCHAR(50),-- Job type
           paygroup       VARCHAR(50),-- Probably from invoice pay group    
           cstatus        VARCHAR(25),-- Employee Status
           cempno         VARCHAR(20),-- Null, not used in original rpt
           cempname       VARCHAR(50),
           ssn            VARCHAR(15),
           cdedcode       VARCHAR(25),
           cshortdesc     VARCHAR(50),
           lapply         VARCHAR(25),-- Null, not used in original rpt.
           nytdmax        DECIMAL(16, 10),-- Null, not used in original rpt    
           ndedlimit      DECIMAL(16, 2),
           cdedtype       VARCHAR(25),-- Deduction Rate, Null, not used in original rpt    
           ndedamt        DECIMAL(16, 2),-- Deduction Amount, Null, not used in original rpt    
           period         VARCHAR(10),
           nytdded        DECIMAL(16, 2),
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        );

      INSERT INTO #tFinal
                  (caggregate,-- This is invoice --
                   cjobno,
                   cinvtrans,-- This is probably batch number -- use pa_batch_am_trans
                   dinvoice,--
                   dinvworkstart,--
                   dinvworkend,--        
                   ccompany,
                   cjobname,
                   cpono,-- Unknown value in new system, set to null, reported in spreadsheet AEG-Missing-Columns.xsl
                   cjobprod,-- Job type
                   paygroup,-- Probably from invoice pay group    
                   cstatus,-- Employee Status
                   cempno,-- Null, not used in original rpt
                   cempname,
                   ssn,
                   cdedcode,
                   cshortdesc,
                   lapply,-- Null, not used in original rpt.
                   nytdmax,-- Null, not used in original rpt    
                   ndedlimit,
                   cdedtype,-- Deduction Rate, Null, not used in original rpt    
                   ndedamt,-- Deduction Amount, Null, not used in original rpt		    
                   period,
                   nytdded,
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT     tw.invoice_num,
                 tw.cjobno,
                 tw.idbatch AS cinvtrans,
                 tw.invoice_date AS dinvoice,
                 tMaxWork.work_start_date,
                 tMaxWork.work_end_date,
                 tw.ccompany,
                 tw.cjobname,
                 tw.cpono,-- Added 7/25/2012
                 tw.cjobprod,-- Job type from tWorking
                 '2' AS PayGroup,-- Probably from invoice pay group    
                 tw.cstatus,-- Employee Status
                 tw.cempno,
                 tw.cempname,
                 tw.cssn,
                 ta.deduction_type AS cdedcode,
                 ta.description AS cshortdesc,
                 NULL AS lapply,
                 NULL AS nytdmax,
                 isnull(ta.ndedlimit, 0),
                 NULL AS cdedtype,
                 NULL AS ndedamt,
                 isnull(ta.period, 'A'),
                 ta.nytdded,
                 tw.am_creportuser,
                 tw.am_ccompany,
                 tw.am_ctitle,
                 tw.paramstr
      FROM       #tWorking tw
      INNER JOIN #tAmountsEmp ta ON tw.ideor_employee = ta.ideor_employee
      INNER JOIN (SELECT ideor_employee,
                         idclient,
                         idproject,
                         idpay_sheet,
                         MIN(work_start_date) AS work_start_date,
                         MAX(work_end_date) AS work_end_date
                  FROM   (SELECT     #tmpkeys.ideor_employee,
                                     #tmpkeys.idclient,
                                     #tmpkeys.idproject,
                                     #tmpkeys.idpay_sheet,
                                     MIN(gross.work_start_date) AS work_start_date,
                                     MAX(gross.work_end_date) AS work_end_date
                          FROM       #tmpKeys
                          INNER JOIN CapsPay.Tc_timecard_header tched ON #tmpkeys.idpay_sheet = tcHed.pay_sheet_id
                                                                         AND tcHed.is_deleted = 0
                          INNER JOIN CapsPay.Tc_timecard_gross gross ON tched.timecard_header_id = gross.timecard_header_id
                                                                        AND gross.is_deleted = 0
                          GROUP      BY
                            #tmpkeys.ideor_employee,
                            #tmpkeys.idclient,
                            #tmpkeys.idproject,
                            #tmpkeys.idpay_sheet
                          UNION ALL
                          SELECT     #tmpkeys.ideor_employee,
                                     #tmpkeys.idclient,
                                     #tmpkeys.idproject,
                                     #tmpkeys.idpay_sheet,
                                     MIN(expense.expense_date) AS work_start_date,
                                     MIN(expense.expense_date) AS work_end_date
                          FROM       #tmpKeys
                          INNER JOIN CapsPay.Tc_timecard_header tched ON #tmpkeys.idpay_sheet = tcHed.pay_sheet_id
                                                                         AND tcHed.is_deleted = 0
                          INNER JOIN CapsPay.Tc_expense expense ON tched.timecard_header_id = expense.timecard_header_id
                                                                   AND expense.is_deleted = 0
                          GROUP      BY
                            #tmpkeys.ideor_employee,
                            #tmpkeys.idclient,
                            #tmpkeys.idproject,
                            #tmpkeys.idpay_sheet
                          UNION ALL
                          SELECT     #tmpkeys.ideor_employee,
                                     #tmpkeys.idclient,
                                     #tmpkeys.idproject,
                                     #tmpkeys.idpay_sheet,
                                     MIN(other.other_pay_date) AS work_start_date,
                                     MIN(other.other_pay_date) AS work_end_date
                          FROM       #tmpKeys
                          INNER JOIN CapsPay.Tc_timecard_header tched ON #tmpkeys.idpay_sheet = tcHed.pay_sheet_id
                                                                         AND tcHed.is_deleted = 0
                          INNER JOIN CapsPay.Tc_other_pay other ON tched.timecard_header_id = other.timecard_header_id
                                                                   AND other.is_deleted = 0
                          GROUP      BY
                            #tmpkeys.ideor_employee,
                            #tmpkeys.idclient,
                            #tmpkeys.idproject,
                            #tmpkeys.idpay_sheet) zz
                  GROUP  BY
                   ideor_employee,
                   idclient,
                   idproject,
                   idpay_sheet) tMaxWork ON tw.ideor_employee = tMaxWork.ideor_employee
                                            AND tw.idpay_sheet = tMaxWork.idpay_sheet;

      SELECT caggregate,
             cjobno,
             cinvtrans,
             format(dinvoice, 'M/d/yy') AS dinvoice,
             format(dinvworkstart, 'M/d/yy') AS dinvworkstart,
             format(dinvworkend, 'M/d/yy') AS dinvworkend,
             ccompany,
             cjobname,
             cpono,
             cjobprod,
             paygroup,
             cstatus,
             cempno,
             cempname,
             ssn,
             cdedcode,
             cshortdesc,
             lapply,
             nytdmax,
             ndedlimit,
             cdedtype,
             ndedamt,
             period,
             nytdded,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tFinal
      ORDER  BY
        cstatus,
        cdedcode,
        cempname,
        caggregate;

      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tAmountsEmp') IS NOT NULL
        DROP TABLE #tAmountsEmp;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking;

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tFinal;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys;
  END; 
