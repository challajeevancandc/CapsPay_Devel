SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_alpha_ded_reg_aeg] @Pinvoicegroup_From VARCHAR(50),
                                                  @Pinvoicegroup_To   VARCHAR(50),
                                                  @Pclient_From       VARCHAR(50),
                                                  @Pclient_To         VARCHAR(50),
                                                  @Pinvoice_From      VARCHAR(50),
                                                  @Pinvoice_To        VARCHAR(50),
                                                  @Pjob_From          VARCHAR(50),
                                                  @Pjob_To            VARCHAR(50),
                                                  @Pbatch_From        VARCHAR(50),
                                                  @Pbatch_To          VARCHAR(50),
                                                  @Pinvoicedate_From  VARCHAR(50),
                                                  @Pinvoicedate_To    VARCHAR(50),
                                                  @Pssn_From          VARCHAR(50),
                                                  @Pssn_To            VARCHAR(50),
                                                  @Paggregateby       VARCHAR(25),
                                                  @Psortby            VARCHAR(50),
                                                  @Peor               BIGINT,
                                                  @Puserid            BIGINT,
                                                  @Pprintparams       SMALLINT
AS
    SPROC:

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      IF OBJECT_ID('tempdb..#tDeductions') IS NOT NULL
        DROP TABLE #tdeductions

      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tearnings

      IF OBJECT_ID('tempdb..#tEarnings1') IS NOT NULL
        DROP TABLE #tearnings1

      IF OBJECT_ID('tempdb..#tEarnings2') IS NOT NULL
        DROP TABLE #tearnings2

      IF OBJECT_ID('tempdb..#tFilterPaysheet') IS NOT NULL
        DROP TABLE #tfilterpaysheet

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id

    --Handling empty string and zeoroes
      IF @Pinvoicegroup_From = ''
        SET @Pinvoicegroup_From = NULL;

      IF @Pinvoicegroup_To = ''
        SET @Pinvoicegroup_To = NULL;

      IF @Pclient_From = ''
        SET @Pclient_From = NULL;

      IF @Pclient_To = ''
        SET @Pclient_To = NULL;

      IF @Pinvoice_From = ''
        SET @Pinvoice_From = NULL;

      IF @Pinvoice_To = ''
        SET @Pinvoice_To = NULL;

      IF @Pjob_From = ''
        SET @Pjob_From = NULL;

      IF @Pjob_To = ''
        SET @Pjob_To = NULL;

      IF @Pbatch_From = ''
        SET @Pbatch_From = NULL;

      IF @Pbatch_To = ''
        SET @Pbatch_To = NULL;

      IF @Pinvoicedate_From = ''
        SET @Pinvoicedate_From = NULL;

      IF @Pinvoicedate_To = ''
        SET @Pinvoicedate_To = NULL;

      IF @Pssn_From = ''
        SET @Pssn_From = NULL;

      IF @Pssn_To = ''
        SET @Pssn_To = NULL;

      IF @Paggregateby = ''
        SET @Paggregateby = NULL;


      -- Handling To params
      IF @Pinvoicegroup_To IS NULL
        SET @Pinvoicegroup_To = @Pinvoicegroup_From

      IF @Pinvoice_To IS NULL
        SET @Pinvoice_To = @Pinvoice_From

      IF @Pbatch_To IS NULL
        SET @Pbatch_To = @Pbatch_From

      IF @Pssn_To IS NULL
        SET @Pssn_To = @Pssn_From

      --------------------------------------------------
      --Temp Tables
      --------------------------------------------------
      DECLARE @Sql NVARCHAR(MAX)

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_client_id Select '
                     + REPLACE(@Pclient_From, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_job_id
        (
           job_id VARCHAR(20)
        )

      IF @Pjob_From IS NOT NULL
        BEGIN
            SET @Pjob_From='''' + REPLACE(@Pjob_From, ',', ''',''') + ''''
            SET @Sql='INSERT INTO #tmp_job_id Select '
                     + REPLACE(@Pjob_From, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      DECLARE @Paramstr VARCHAR(8000) --VARBINARY(8000)

      SET @Paramstr = ''

      IF @Peor IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Corp: ', (SELECT corp_name
                                                     FROM   Capspay.Aa_eor
                                                     WHERE  eor_id = @Peor), ';    ')

      IF @Pclient_From IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Client #: ', (SELECT     CONVERT(VARCHAR(MAX), clc.am_customer_num)
                                                                    + ', '
                                                         FROM       Capspay.Cl_client clc
                                                         INNER JOIN #tmp_client_id ON clc.client_id = #tmp_client_id.client_id
                                                         FOR XML PATH('')))

      IF @Pinvoice_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice #: ', @Pinvoice_From)

            IF @Pinvoice_To IS NOT NULL
               AND @Pinvoice_To != @Pinvoice_From
              SET @Paramstr = concat(@Paramstr, ' to ', @Pinvoice_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @Pjob_From IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Job #: ', @Pjob_From)

      IF @Pbatch_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Batch #: ', @Pbatch_From)

            IF @Pbatch_To IS NOT NULL
               AND @Pbatch_To != @Pbatch_From
              SET @Paramstr = concat(@Paramstr, ' to ', @Pbatch_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @Pinvoicedate_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Date: ', format(CONVERT(DATE, @Pinvoicedate_From), 'MM/dd/yyyy'))

            IF @Pinvoicedate_To IS NOT NULL
               AND @Pinvoicedate_To != @Pinvoicedate_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CONVERT(DATE, @Pinvoicedate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @Pssn_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'SSN #: ', @Pssn_From)

            IF @Pssn_To IS NOT NULL
               AND @Pssn_To != @Pssn_From
              SET @Paramstr = concat(@Paramstr, ' to ', @Pssn_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @Paggregateby IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Aggregate By: ', @Paggregateby)
      ELSE
        SET @Paramstr = concat(@Paramstr, ';    ')

      IF @Psortby IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Sort By: ', @Psortby)
      ELSE
        SET @Paramstr =concat(@Paramstr, ';    ')

      -- Final report
      CREATE TABLE #tfinal
        (
           caggregate     VARCHAR(25),
           cjobno         VARCHAR(8000),
           cinvtrans      VARCHAR(8000),
           dinvoice       DATE,
           dinvworkstart  DATE,
           dinvworkend    DATE,
           ccustno        VARCHAR(25),
           company        VARCHAR(100),
           cjobname       VARCHAR(50),
           cpono          VARCHAR(50),
           cjobprod       VARCHAR(50),
           ccustprodno    VARCHAR(50),
           cprddesc       VARCHAR(100),
           crectype       VARCHAR(50),
           cdeddesc       VARCHAR(100),
           cempno         VARCHAR(25),-- Unused in original report
           cempname       VARCHAR(50),
           cssn           VARCHAR(25),
           ndedamt        DECIMAL(16, 2),
           nytdpaid       DECIMAL(16, 2),
           caggregateby   VARCHAR(25),-- Used only to display the header in this report
           -- additional columns for AM variables    
           am_creportuser VARCHAR(100),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(100),
           paramstr       VARCHAR(255),
		   pay_date       DATE
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @Peor IS NULL
        BEGIN
            SELECT *
            FROM   #tfinal

            RETURN
        END

      CREATE TABLE #tfilterpaysheet
        (
           idpay_sheet BIGINT,
		   pay_date DATE,
           PRIMARY KEY(idpay_sheet)
        )

      INSERT INTO #tfilterpaysheet
                  (idpay_sheet,pay_date)
      SELECT     DISTINCT
                 paysht.pay_sheet_id AS idpay_sheet,
				 paysht.Pay_Date AS Pay_Date
      FROM       Capspay.Ps_pay_sheet paysht
      INNER JOIN Capspay.Pr_invoice_group inv_grp ON paysht.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
                                                     AND paysht.is_deleted = 0
      INNER JOIN Capspay.Pr_invoice inv ON inv.invoice_group_id = inv_grp.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_batch batch ON batch.invoice_id = inv.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Eo_eor_employee eor ON eor.eor_employee_id = paysht.eor_employee_id
      INNER JOIN Capspay.Eo_eor_employee_master mast ON eor.eor_employee_master_id = mast.eor_employee_master_id
      LEFT JOIN  Capspay.Cl_client cli ON inv_grp.client_id = cli.client_id
      LEFT JOIN  Capspay.Cl_project proj ON inv_grp.project_id = proj.project_id
      WHERE      (isnull(CONVERT(VARCHAR, @Peor), '') = ''
                   OR @Peor = inv_grp.eor_id)
                 AND (isnull(@Pinvoicegroup_From, '') = ''
                       OR @Pinvoicegroup_From <= inv_grp.invoice_group_id)
                 AND (isnull(@Pinvoicegroup_To, '') = ''
                       OR @Pinvoicegroup_To >= inv_grp.invoice_group_id)
                 AND (@Pclient_From IS NULL
                       OR (cli.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (isnull(@Pinvoice_From, '') = ''
                       OR @Pinvoice_From <= inv.invoice_num)
                 AND (isnull(@Pinvoice_To, '') = ''
                       OR @Pinvoice_To >= inv.invoice_num)
                 AND (isnull(@Pbatch_From, '') = ''
                       OR @Pbatch_From <= batch.batch_id)
                 AND (isnull(@Pbatch_To, '') = ''
                       OR @Pbatch_To >= batch.batch_id)
                 AND (isnull(@Pinvoicedate_From, '') = ''
                       OR @Pinvoicedate_From <= inv_grp.pay_date)
                 AND (isnull(@Pinvoicedate_To, '') = ''
                       OR @Pinvoicedate_To >= inv_grp.pay_date)
                 AND (@Pjob_From IS NULL
                       OR (proj.job_number IN (SELECT job_id
                                               FROM   #tmp_job_id)))
                 AND (isnull(@Pssn_From, '') = ''
                       OR @Pssn_From <= mast.ssn)
                 AND (isnull(@Pssn_To, '') = ''
                       OR @Pssn_To >= mast.ssn)


      CREATE TABLE #tdeductions
        (
           ideor                           BIGINT,
           idpay_sheet                     BIGINT,
           ideor_employee                  BIGINT,
           idinvoice_group                 BIGINT,
           finalized_date                  DATE,
           iddeduction_type                BIGINT,
           ideor_employee_garnishment      BIGINT,
           ideor_employee_minor_trust_fund BIGINT,
           deduction_description           VARCHAR(100),
           amount                          DECIMAL(18, 2),
           ytd_amount                      DECIMAL(18, 2)
        )

      CREATE TABLE #tearnings
        (
           ideor           BIGINT,
           idpay_sheet     BIGINT,
           idinvoice_group BIGINT,
           ideor_employee  BIGINT,
           invoice_number  VARCHAR(255),
           idbatch         VARCHAR(255),
           work_start_date DATE,
           work_end_date   DATE,
		   pay_date DATE
        )

      INSERT INTO #tdeductions
                  (ideor,
                   idpay_sheet,
                   ideor_employee,
                   idinvoice_group,
                   finalized_date,
                   iddeduction_type,
                   ideor_employee_garnishment,
                   ideor_employee_minor_trust_fund,
                   deduction_description,
                   amount,
                   ytd_amount)
      SELECT     inv_grp.eor_id,
                 paysht.pay_sheet_id,
                 paysht.eor_employee_id,
                 paysht.invoice_group_id,
                 isnull(inv_grp.finalized_date, GETDATE()) AS finalized_date,
                 ded.deduction_type_id,
                 NULL AS ideor_employee_garnishment,
                 NULL AS ideor_employee_minor_trust_fund,
                 concat(isnull(MAX(dedType.deduction_type), ''), ' - ', isnull(MAX(dedType.description), '')),
                 SUM(ded.amount) AS amount,
                 0 AS ytd_amount
      FROM       Capspay.Tc_timecard_deduction ded
      INNER JOIN Capspay.Tc_timecard_header tcHed ON ded.timecard_header_id = tcHed.timecard_header_id
                                                     AND tcHed.is_deleted = 0
                                                     AND ded.is_deleted = 0
      INNER JOIN Capspay.Ps_pay_sheet paysht ON paysht.pay_sheet_id = tcHed.pay_sheet_id
                                                AND paysht.is_deleted = 0
      INNER JOIN Capspay.Pr_invoice_group inv_grp ON inv_grp.invoice_group_id = paysht.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN #tfilterpaysheet ON #tfilterpaysheet.idpay_sheet = paysht.pay_sheet_id
      INNER JOIN Capspay.Pr_deduction_type dedType ON dedType.deduction_type_id = ded.deduction_type_id
      WHERE      ded.is_not_taken = 0
      GROUP      BY
        inv_grp.eor_id,
        paysht.pay_sheet_id,
        paysht.eor_employee_id,
        paysht.invoice_group_id,
        inv_grp.finalized_date,
        ded.deduction_type_id

      INSERT INTO #tdeductions
                  (ideor,
                   idpay_sheet,
                   ideor_employee,
                   idinvoice_group,
                   finalized_date,
                   iddeduction_type,
                   ideor_employee_garnishment,
                   ideor_employee_minor_trust_fund,
                   deduction_description,
                   amount,
                   ytd_amount)
      SELECT     inv_grp.eor_id AS ideor,
                 paysht.pay_sheet_id,
                 paysht.eor_employee_id,
                 paysht.invoice_group_id,
                 isnull(inv_grp.finalized_date, GETDATE()) AS finalized_date,
                 NULL AS iddeduction_type,
                 psDed.eor_employee_garnishment_id,
                 psDed.eor_employee_minor_trust_fund_id,
                 (CASE
                    WHEN psDed.eor_employee_minor_trust_fund_id IS NOT NULL THEN
                      concat('MINOR TRUST', ' - ', 'MINOR TRUST')
                    WHEN psDed.eor_employee_garnishment_id IS NOT NULL THEN
                      concat(isnull(MAX(garnType.garnishment_type), ''), ' - ', isnull(MAX(garn.identifier), ''))
                    ELSE
                      ''
                  END) AS cdeddesc,
                 SUM(psDed.amount) AS amount,
                 0 AS ytd_amount
      FROM       Capspay.Ps_deduction psDed
      INNER JOIN Capspay.Ps_pay_sheet paysht ON paysht.pay_sheet_id = psDed.pay_sheet_id
                                                AND paysht.is_deleted = 0
                                                AND psDed.is_deleted = 0
      INNER JOIN Capspay.Pr_invoice_group inv_grp ON inv_grp.invoice_group_id = paysht.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN #tfilterpaysheet ON #tfilterpaysheet.idpay_sheet = paysht.pay_sheet_id
      LEFT JOIN  Capspay.Eo_eor_employee_garnishment garn ON garn.eor_employee_garnishment_id = psDed.eor_employee_garnishment_id
      LEFT JOIN  Capspay.Eo_eor_employee_minor_trust_fund minor ON minor.eor_employee_minor_trust_fund_id = psDed.eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_garnishment_type garnType ON garn.garnishment_type_id = garnType.garnishment_type_id
      GROUP      BY
        inv_grp.eor_id,
        paysht.pay_sheet_id,
        paysht.eor_employee_id,
        paysht.invoice_group_id,
        inv_grp.finalized_date,
        psDed.eor_employee_garnishment_id,
        psDed.eor_employee_minor_trust_fund_id

      UPDATE #tdeductions
      SET    ytd_amount = #tdeductions.ytd_amount + isnull((SELECT SUM(ded.amount) FROM Capspay.Tc_timecard_deduction ded INNER JOIN Capspay.Tc_timecard_header tcHed ON ded.timecard_header_id =
                                 tcHed.timecard_header_id AND
                                 tcHed.is_deleted = 0 AND ded.is_deleted = 0 INNER JOIN Capspay.Ps_pay_sheet paysht ON paysht.pay_sheet_id = tcHed.pay_sheet_id AND paysht.is_deleted = 0 INNER JOIN
                                 Capspay.Pr_invoice_group inv_grp ON inv_grp.invoice_group_id = paysht.invoice_group_id AND inv_grp.is_deleted = 0 WHERE inv_grp.eor_id = #tdeductions.ideor AND
                                 paysht.eor_employee_id =
                                 #tdeductions.ideor_employee AND ded.deduction_type_id = #tdeductions.iddeduction_type AND (CASE WHEN paysht.pay_sheet_id = #tdeductions.idpay_sheet THEN 1 WHEN
                                 YEAR(inv_grp.finalized_date) = YEAR(
                                 #tdeductions.finalized_date) AND inv_grp.finalized_date <= #tdeductions.finalized_date THEN 1 ELSE 0 END) = 1), 0)

      UPDATE #tdeductions
      SET    ytd_amount = #tdeductions.ytd_amount + isnull((SELECT SUM(psDed.amount) FROM Capspay.Ps_deduction psDed INNER JOIN Capspay.Ps_pay_sheet paysht ON paysht.pay_sheet_id = psDed.pay_sheet_id
                          AND
                                 paysht.is_deleted = 0
                                 AND psDed.is_deleted = 0 INNER JOIN Capspay.Pr_invoice_group inv_grp ON inv_grp.invoice_group_id = paysht.invoice_group_id AND inv_grp.is_deleted = 0 WHERE
                          inv_grp.eor_id =
                                 #tdeductions.ideor AND paysht.eor_employee_id = #tdeductions.ideor_employee AND psDed.eor_employee_garnishment_id = #tdeductions.ideor_employee_garnishment AND(CASE
                          WHEN
                                 paysht.pay_sheet_id = #tdeductions.idpay_sheet THEN 1 WHEN YEAR(inv_grp.finalized_date) = YEAR(#tdeductions.finalized_date) AND inv_grp.finalized_date <=
                                 #tdeductions.finalized_date THEN 1 ELSE
                                 0 END) = 1), 0)

      UPDATE #tdeductions
      SET    ytd_amount = #tdeductions.ytd_amount + isnull((SELECT SUM(psDed.amount) FROM Capspay.Ps_deduction psDed INNER JOIN Capspay.Ps_pay_sheet paysht ON paysht.pay_sheet_id = psDed.pay_sheet_id
                          AND
                                 paysht.is_deleted = 0
                                 AND psDed.is_deleted = 0 INNER JOIN Capspay.Pr_invoice_group inv_grp ON inv_grp.invoice_group_id = paysht.invoice_group_id AND inv_grp.is_deleted = 0 WHERE
                          inv_grp.eor_id =
                                 #tdeductions.ideor AND paysht.eor_employee_id = #tdeductions.ideor_employee AND psDed.eor_employee_minor_trust_fund_id = #tdeductions.ideor_employee_minor_trust_fund
                          AND
                          (
                          CASE
                                 WHEN paysht.pay_sheet_id = #tdeductions.idpay_sheet THEN 1 WHEN YEAR(inv_grp.finalized_date) = YEAR(#tdeductions.finalized_date) AND inv_grp.finalized_date <=
                                 #tdeductions.finalized_date THEN 1 ELSE 0 END) = 1), 0)

      SELECT ideor,
             idpay_sheet,
             idinvoice_group,
             ideor_employee,
             invoice_num,
             idbatch,
             MIN(work_start_date) AS work_start_date,
             MAX(work_end_date) AS work_end_date,
			 pay_date
      INTO   #tearnings1
      FROM   (SELECT     inv_grp.eor_id AS ideor,
                         tcHed.pay_sheet_id AS idPay_Sheet,
                         inv_grp.invoice_group_id AS idInvoice_Group,
                         tcHed.eor_employee_id AS ideor_employee,
                         inv.invoice_num AS invoice_num,
                         batch.batch_id AS idbatch,
                         MIN(tcGross.work_start_date) AS work_start_date,
                         MAX(tcGross.work_end_date) AS work_end_date,
						 #tfilterpaysheet.pay_date AS pay_date
              FROM       Capspay.Tc_timecard_header tcHed
              INNER JOIN CapsPay.tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
                                                              AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Pa_batch batch ON batch.batch_id = tcHed.batch_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Pr_invoice inv ON batch.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_invoice_group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
              INNER JOIN #tfilterpaysheet ON #tfilterpaysheet.idpay_sheet = tcHed.pay_sheet_id
              GROUP      BY
                inv_grp.eor_id,
                tcHed.pay_sheet_id,
                inv_grp.invoice_group_id,
                tcHed.eor_employee_id,
                inv.invoice_num,
                batch.batch_id,
				#tfilterpaysheet.pay_date
              UNION ALL
              SELECT     inv_grp.eor_id AS ideor,
                         tcHed.pay_sheet_id AS idPay_Sheet,
                         inv_grp.invoice_group_id AS idInvoice_Group,
                         tcHed.eor_employee_id AS ideor_employee,
                         inv.invoice_num AS invoice_num,
                         batch.batch_id AS idbatch,
                         MIN(expense.expense_date) AS work_start_date,
                         MAX(expense.expense_date) AS work_end_date,
						 #tfilterpaysheet.pay_date AS pay_date
              FROM       Capspay.Tc_timecard_header tcHed
              INNER JOIN CapsPay.tc_expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
                                                       AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Pa_batch batch ON batch.batch_id = tcHed.batch_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Pr_invoice inv ON batch.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_invoice_group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
              INNER JOIN #tfilterpaysheet ON #tfilterpaysheet.idpay_sheet = tcHed.pay_sheet_id
              GROUP      BY
                inv_grp.eor_id,
                tcHed.pay_sheet_id,
                inv_grp.invoice_group_id,
                tcHed.eor_employee_id,
                inv.invoice_num,
                batch.batch_id,
				#tfilterpaysheet.pay_date
              UNION ALL
              SELECT     inv_grp.eor_id AS ideor,
                         tcHed.pay_sheet_id AS idPay_Sheet,
                         inv_grp.invoice_group_id AS idInvoice_Group,
                         tcHed.eor_employee_id AS ideor_employee,
                         inv.invoice_num AS invoice_num,
                         batch.batch_id AS idbatch,
                         MIN(other.other_pay_date) AS work_start_date,
                         MAX(other.other_pay_date) AS work_end_date,
						 #tfilterpaysheet.pay_date AS pay_date
              FROM       Capspay.Tc_timecard_header tcHed
              INNER JOIN CapsPay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
                                                       AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Pa_batch batch ON batch.batch_id = tcHed.batch_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Pr_invoice inv ON batch.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_invoice_group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
              INNER JOIN #tfilterpaysheet ON #tfilterpaysheet.idpay_sheet = tcHed.pay_sheet_id
              GROUP      BY
                inv_grp.eor_id,
                tcHed.pay_sheet_id,
                inv_grp.invoice_group_id,
                tcHed.eor_employee_id,
                inv.invoice_num,
                batch.batch_id,
				#tfilterpaysheet.pay_date)zz
      GROUP  BY
        ideor,
        idpay_sheet,
        idinvoice_group,
        ideor_employee,
        invoice_num,
        idbatch,
		pay_date

      SELECT ideor,
             idpay_sheet,
             idinvoice_group,
             ideor_employee,
             STUFF((SELECT DISTINCT
                           concat(',', i.invoice_num)
                    FROM   #tearnings1 i
                    WHERE  i.idpay_sheet = o.idpay_sheet
                           AND i.idinvoice_group = o.idinvoice_group
                           AND i.ideor_employee = o.ideor_employee
                    FOR XML PATH('')), 1, 1, '') AS invoice_number,
             STUFF((SELECT DISTINCT
                           concat(', ', i.idbatch)
                    FROM   #tearnings1 i
                    WHERE  --i.idpay_sheet = o.idpay_sheet
                           --AND 
					  i.idinvoice_group = o.idinvoice_group
                           --AND i.ideor_employee = o.ideor_employee
                    FOR XML PATH('')), 1, 1, '') AS idbatch,
             work_start_date,
             work_end_date,
			 pay_date
      INTO   #tearnings2
      FROM   #tearnings1 o

    IF OBJECT_ID('tempdb..#tmp_dates') IS NOT NULL
	   DROP TABLE #tmp_dates;

    SELECT  MIN(work_start_date) AS work_start_date,
		  MAX(work_end_date) AS work_end_date,
		  invoice_number,
		  idbatch,
		  idinvoice_group--,ideor_employee
    INTO    #tmp_dates
    FROM    #tearnings2
    GROUP BY invoice_number,
		  idbatch,
		  idinvoice_group;--,ideor_employee



      INSERT INTO #tearnings
                  (ideor,
                   idpay_sheet,
                   idinvoice_group,
                   ideor_employee,
                   invoice_number,
                   idbatch,
                   work_start_date,
                   work_end_date,
				   pay_date)
      SELECT ideor,
             idpay_sheet,
             idinvoice_group,
             ideor_employee,
             invoice_number,
             idbatch,
             MIN(work_start_date) AS work_start_date,
             MAX(work_end_date) AS work_end_date,
			 pay_date
      FROM   #tearnings2
      GROUP  BY
        ideor,
        idpay_sheet,
        idinvoice_group,
        ideor_employee,
        invoice_number,
        idbatch,
		pay_date

      -- pr_invoice_group.ideor
      INSERT INTO #tfinal
                  (caggregate,
                   cjobno,
                   cinvtrans,
                   dinvoice,
                   dinvworkstart,
                   dinvworkend,
                   ccustno,
                   company,
                   cjobname,
                   cpono,
                   cjobprod,
                   ccustprodno,
                   cprddesc,
                   crectype,
                   cdeddesc,
                   cempno,
                   cempname,
                   cssn,
                   ndedamt,
                   nytdpaid,
                   caggregateby,
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr,
				   pay_date)
      SELECT     CONVERT(VARCHAR(25), #tearnings.invoice_number) AS caggregate,
                 proj.job_number AS cjobno,
                 tdate.idbatch AS cjobtrans,
                 inv_grp.pay_date AS dinvoice,
                 tdate.work_start_date AS dinvworkstart,
                 tdate.work_end_date AS dinvworkend,
                 cli.am_customer_num AS ccustno,
                 cli.client_name AS company,
                 proj.proj_name AS cjobname,
                 cliProd.prod_job_num AS cpono,
                 hType.contract_type AS cjobprod,
                 isnull(cliProd.prod_job_num, '') AS ccustprodno,
                 isnull(cliProd.description, '') AS cprddesc,
                 'DEDUCTION-TOT' AS crectype,
                 #tdeductions.deduction_description AS cdeddesc,
                 #tdeductions.ideor_employee AS cempno,
                 concat(mast.last_name, ', ', mast.first_name, ' ', mast.middle_initial) AS cempname,
                 --    eo_eor_employee.SSN,
                 (CASE
                    WHEN LEN(mast.ssn) = 9 THEN
                      concat('xxx-xx-', RIGHT(mast.ssn, 4))
                    ELSE
                      mast.ssn
                  END) AS cssn,
                 #tdeductions.amount AS ndedamt,
                 #tdeductions.ytd_amount AS nytdded,

                 (CASE RTRIM(LTRIM(@Paggregateby))
                    WHEN 'Invoice' THEN
                      'Invoice'
                    ELSE
                      NULL
                  END) AS cAggregateBy,
                 concat(isnull(ss_user.first_name, ''), ' ', isnull(ss_user.last_name, '')) AS AM_cReportUser,
                 aeor.corp_name AS AM_cCompany,
                 'Alpha Deduction Register Report' AS AM_cTitle,
                 CASE
                   WHEN @Pprintparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END AS paramStr,
				 #tearnings.pay_date AS pay_date
      FROM       #tdeductions
      INNER JOIN #tearnings ON #tearnings.ideor = #tdeductions.ideor
                               AND #tearnings.idpay_sheet = #tdeductions.idpay_sheet
                               AND #tearnings.ideor_employee = #tdeductions.ideor_employee
      INNER JOIN Capspay.Eo_eor_employee eor ON eor.eor_employee_id = #tdeductions.ideor_employee
      INNER JOIN Capspay.Eo_eor_employee_master mast ON eor.eor_employee_master_id = mast.eor_employee_master_id
      INNER JOIN Capspay.Pr_invoice_group inv_grp ON inv_grp.invoice_group_id = #tdeductions.idinvoice_group
                                                     AND inv_grp.is_deleted = 0
      LEFT JOIN  Capspay.Aa_eor aeor ON aeor.eor_id = #tdeductions.ideor
      LEFT JOIN  Capspay.Sys_security_user ss_user ON ss_user.security_user_id = @Puserid
                                                      AND ss_user.is_deleted = 0
      LEFT JOIN  Capspay.Cl_project proj ON proj.project_id = inv_grp.project_id
      LEFT JOIN  Capspay.Cl_client_prod_job_num cliProd ON cliProd.client_prod_job_num_id = proj.client_prod_job_num_id
      LEFT JOIN  Capspay.Cl_client cli ON cli.client_id = inv_grp.client_id
      INNER JOIN Capspay.Hg_contract_type hType ON proj.contract_type_id = hType.contract_type_id
	 LEFT JOIN #tmp_dates tdate ON tdate.invoice_number = #tearnings.invoice_number /*AND tdate.ideor_employee = #tearnings.ideor_employee*/ AND tdate.idbatch = #tearnings.idbatch
      SELECT caggregate,
             isnull(cjobno, '') AS cjobno,
             cinvtrans,
             format(dinvoice, 'M/d/yy') AS dinvoice,
             format(dinvworkstart, 'M/d/yy') AS dinvworkstart,
             format(dinvworkend, 'M/d/yy') AS dinvworkend,
             ccustno,
             company,
             cjobname,
             cpono,
             cjobprod,
             ccustprodno,
             cprddesc,
             crectype,
             cdeddesc,
             cempno,
             cempname,
             cssn,
             ndedamt,
             nytdpaid,
             caggregateby,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr,
			 format(pay_date, 'M/d/yy') AS check_date
      FROM   #tfinal
      ORDER  BY
        caggregate,
        ccustprodno,
        crectype,
        cdeddesc,
        cempname

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      IF OBJECT_ID('tempdb..#tDeductions') IS NOT NULL
        DROP TABLE #tdeductions

      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tearnings

      IF OBJECT_ID('tempdb..#tEarnings1') IS NOT NULL
        DROP TABLE #tearnings1

      IF OBJECT_ID('tempdb..#tEarnings2') IS NOT NULL
        DROP TABLE #tearnings2

      IF OBJECT_ID('tempdb..#tFilterPaysheet') IS NOT NULL
        DROP TABLE #tfilterpaysheet

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id
  END;
  GO
