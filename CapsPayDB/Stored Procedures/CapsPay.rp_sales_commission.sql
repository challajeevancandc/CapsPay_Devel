SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE  PROCEDURE [CapsPay].[rp_sales_commission] @Pcorp             VARCHAR(50),
                                                @Pproductline_From VARCHAR(50),
                                                @Pproductline_To   VARCHAR(50),
                                                @Psalesperson_From VARCHAR(50),
                                                @Psalesperson_To   VARCHAR(50),
                                                @Pclient_From      VARCHAR(50),
                                                @Pclient_To        VARCHAR(50),
                                                @Pproject_From     VARCHAR(50),
                                                @Pproject_To       VARCHAR(50),
                                                @Pworkstate        VARCHAR(50),
                                                @Pinvoicedate_From VARCHAR(50),
                                                @Pinvoicedate_To   VARCHAR(50),
                                                @Pstatelist        VARCHAR(50),-- states to exclude
                                                @Pyr1percent       VARCHAR(50),
                                                @Pyr2percent       VARCHAR(50),
                                                @Pyr3percent       VARCHAR(50),
                                                @Paggregateby      VARCHAR(50),-- aggr by 'Customer' or 'Detail'
                                                @Pradiobutton      VARCHAR(50),-- 'Include clients with no activity?' ('Yes' or 'No')
                                                @Pprintparams      VARCHAR(1),
                                                @Peor              VARCHAR(50),
                                                @Puserid           VARCHAR(50)
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- Development
      --  -----------------------------------
      DECLARE @V_User_Name VARCHAR(255)
      DECLARE @V_Logo_Path VARCHAR(255)
      DECLARE @V_Report_Title VARCHAR(500)
      DECLARE @V_Paramstr VARCHAR(Max)
      DECLARE @Sql NVARCHAR(Max);

      IF isnull((@Peor), '') = '57' -- running from iReports/CR, not Application
        BEGIN
            SET @Pcorp = '3'
            SET @Pproductline_From = NULL
            SET @Pproductline_To = NULL
            SET @Psalesperson_From = NULL
            SET @Psalesperson_To = NULL
            SET @Pclient_From = NULL
            SET @Pclient_To = NULL
            SET @Pproject_From = NULL
            SET @Pproject_To = NULL
            SET @Pworkstate = NULL
            SET @Pinvoicedate_From = '2014-01-01'
            SET @Pinvoicedate_To = '2014-01-31'
            SET @Pstatelist = NULL
            SET @Pyr1percent = 0.05
            SET @Pyr2percent = 0.03
            SET @Pyr3percent = 0.01
            SET @Paggregateby = 'Customer'
            SET @Pradiobutton = 'No'
            SET @Pprintparams = 1
            SET @Peor = '1'
            SET @Puserid = 8
        END

	   --Handling empty string and zeoroes
        IF @Pcorp = ''
            SET @Pcorp = NULL;
        IF @Pproductline_From = ''
            SET @Pproductline_From = NULL;
        IF @Pproductline_To = ''
            SET @Pproductline_To = NULL;
        IF @Psalesperson_From = ''
            SET @Psalesperson_From = NULL;
        IF @Psalesperson_To = ''
            SET @Psalesperson_To = NULL;
        IF @Pclient_From = ''
            SET @Pclient_From = NULL;
        IF @Pclient_To = ''
            SET @Pclient_To = NULL;
        IF @Pproject_From = ''
            SET @Pproject_From = NULL;
        IF @Pproject_To = ''
            SET @Pproject_To = NULL;
        IF @Pworkstate = ''
            SET @Pworkstate = NULL;
        IF @Pinvoicedate_From = ''
            SET @Pinvoicedate_From = NULL;
        IF @Pinvoicedate_To = ''
            SET @Pinvoicedate_To = NULL;
        IF @Pstatelist = ''
            SET @Pstatelist = NULL;
        IF @Pyr1percent = ''
            SET @Pyr1percent = NULL;
        IF @Pyr2percent = ''
            SET @Pyr2percent = NULL;
        IF @Pyr3percent = ''
            SET @Pyr3percent = NULL;

      --  -----------------------------------
      --  check parameters
      --  -----------------------------------
      SET @V_User_Name = (SELECT concat(isnull((usr.first_name), ''), ' ', isnull((usr.last_name), ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @Puserid)
      SET @V_Logo_Path = (SELECT isnull((logo_path), '')
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @Peor
                                 AND is_deleted = 0)
      SET @V_Report_Title = 'Sales Commission Report'

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeys1') IS NOT NULL
        DROP TABLE #tmpkeys1

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      ----------------------------------------------------------------------------------------------------
      --
      --	output table
      --
      CREATE TABLE #tresult
        (
           eor_corp_name     VARCHAR(75),
           grpby             VARCHAR(50),
           ccustno           VARCHAR(50),
           ccompany          VARCHAR(150),
           cslpnno           VARCHAR(50),
           cprodline         VARCHAR(50),
           first_invoice     DATE,
           cssn              VARCHAR(20),
           cempname          VARCHAR(150) NULL,
           taxablewages1year DECIMAL(18, 2),
           corpwages1year    DECIMAL(18, 2),
           artistspay1year   DECIMAL(18, 2),
           taxablewages2year DECIMAL(18, 2),
           corpwages2year    DECIMAL(18, 2),
           artistspay2year   DECIMAL(18, 2),
           taxablewages3year DECIMAL(18, 2),
           corpwages3year    DECIMAL(18, 2),
           artistspay3year   DECIMAL(18, 2),
           yr1comm           DECIMAL(10, 2),
           yr2comm           DECIMAL(10, 2),
           yr3comm           DECIMAL(10, 2),
           -- additional columns for AM variables
           am_creportuser    VARCHAR(50),
           am_ccompany       VARCHAR(150),
           am_ctitle         VARCHAR(150),
           parameters        VARCHAR(1000)
        )

      IF @Peor IS NULL
        BEGIN
            SELECT eor_corp_name,
                   grpby,
                   ccustno,
                   ccompany,
                   cslpnno,
                   cprodline,
                   first_invoice,
                   cssn,
                   cempname,
                   taxablewages1year,
                   corpwages1year,
                   artistspay1year,
                   taxablewages2year,
                   corpwages2year,
                   artistspay2year,
                   taxablewages3year,
                   corpwages3year,
                   artistspay3year,
                   yr1comm,
                   yr2comm,
                   yr3comm,
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   parameters
            FROM   #tresult

            RETURN
        END

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@Pclient_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@Pproject_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --
      SET @V_Paramstr = ''

      IF @Pcorp IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Corp: ', (SELECT corp_name
                                                         FROM   Capspay.Aa_Eor
                                                         WHERE  eor_id = @Pcorp), ';    ')

      IF @Pproductline_From IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Product Line: ', @Pproductline_From)

            IF @Pproductline_To IS NOT NULL
               AND @Pproductline_To != @Pproductline_From
              SET @V_Paramstr = concat(@V_Paramstr, @Pproductline_To, ';   ')
            ELSE
              SET @V_Paramstr = concat(@V_Paramstr, ';    ')
        END

      IF @Psalesperson_From IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Salesperson: ', @Psalesperson_From)

            IF @Psalesperson_To IS NOT NULL
               AND @Psalesperson_To != @Psalesperson_From
              SET @V_Paramstr = concat(@V_Paramstr, @Psalesperson_To, ';   ')
            ELSE
              SET @V_Paramstr = concat(@V_Paramstr, ';    ')
        END

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                    concat(';', icl.am_customer_num)
                                                                             FROM   Capspay.Cl_Client icl
                                                                             JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                             ORDER  BY
                                                                              concat(';', icl.am_customer_num)
                                                                             FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @Pproject_From IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Project: ', (SELECT DISTINCT
                                                                       STUFF((SELECT DISTINCT
                                                                                     concat(';', icl.proj_name)
                                                                              FROM   Capspay.Cl_Project icl
                                                                              JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                              ORDER  BY
                                                                               concat(';', icl.proj_name)
                                                                              FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')

            IF @Pproject_To IS NOT NULL
               AND @Pproject_To != @Pproject_From
              SET @V_Paramstr = concat(@V_Paramstr, @Pproject_To, ';    ')
            ELSE
              SET @V_Paramstr = concat(@V_Paramstr, ';    ')
        END

      IF @Pworkstate IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Work State: ', @Pworkstate, ';    ')

      IF @Pinvoicedate_From IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Invoice Date: ', format(CONVERT(DATE, @Pinvoicedate_From), 'MM/dd/yyyy'))

            IF @Pinvoicedate_To IS NOT NULL
               AND @Pinvoicedate_To != @Pinvoicedate_From
              SET @V_Paramstr = concat(@V_Paramstr, ' to ', format(CONVERT(DATE, @Pinvoicedate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Paramstr = concat(@V_Paramstr, ';    ')
        END

      IF @Pstatelist IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Excluded States: ', @Pstatelist, ';   ')

      IF @Pyr1percent IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Year1 Comm%: ', @Pyr1percent, ';    ')

      IF @Pyr2percent IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Year2 Comm%: ', @Pyr2percent, ';    ')

      IF @Pyr3percent IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Year3+ Comm%: ', @Pyr3percent, ';    ')

      IF @Paggregateby IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Subtotal By Customer or Detail? ', @Paggregateby, ';    ')

      IF @Pradiobutton IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Include clients with no activity? ', @Pradiobutton, ';    ')

      --  -----------------------------------
      --  Grab the keys
      --  -----------------------------------
      SELECT *
      INTO   #tmpkeys
      FROM   (SELECT     MAX(eor.corp_name) AS corp_name,
                         ig.invoice_group_id,
                         MAX(cli.client_id) AS idClient,
                         MAX(cli.am_customer_num) AS am_customer_num,
                         MAX(cli.client_name) AS client_name,
                         CASE
                           WHEN @Paggregateby = 'Customer' THEN
                             MAX(PL.description)
                           ELSE
                             MAX(PL.product_line)
                         END AS product_line,
                         STUFF((SELECT DISTINCT
                                       concat(',', cliSP.salesperson_code)
                                FROM   Capspay.Cl_Client_Salesperson cliSP
                                WHERE  MAX(cli.client_id) = cliSP.client_id
                                       AND cliSP.is_deleted = 0
                                ORDER  BY
                                 concat(',', cliSP.salesperson_code)
                                FOR Xml Path ('')), 1, 1, '') AS salesperson_code
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND ig.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON ig.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON ig.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                               AND eor.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
                                                     AND office.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Salesperson cliSP ON cli.client_id = cliSP.client_id
                                                                AND cliSP.is_deleted = 0
              LEFT JOIN  Capspay.Ax_Sales_Person sp ON cliSP.sales_person_id = sp.sales_person_id
                                                       AND sp.is_deleted = 0
              LEFT JOIN  Capspay.Ax_Product_Line PL ON cli.product_line_id = PL.product_line_id
                                                       AND PL.is_deleted = 0
              WHERE      ig.eor_id = isnull(@Pcorp, ig.eor_id)
                         AND (@Pinvoicedate_From IS NULL
                               OR (ig.pay_date >= @Pinvoicedate_From
                                   AND ig.pay_date <= @Pinvoicedate_To))
                         AND (@Psalesperson_From IS NULL
                               OR (SP.salesperson_code >= @Psalesperson_From
                                   AND SP.salesperson_code <= @Psalesperson_To))
                         AND (@Pproductline_From IS NULL
                               OR (PL.product_line >= @Pproductline_From
                                   AND PL.product_line <= @Pproductline_To))
                         AND (@Pclient_From IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@Pproject_From IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND ig.is_sent_to_accounting = 1
              GROUP      BY
                ig.invoice_group_id
              UNION --	include clients with no activity
              SELECT     MAX(eor.corp_name) AS corp_name,
                         0 AS idInvoice_group,
                         MAX(cli.client_id) AS idClient,
                         cli.am_customer_num,
                         MAX(cli.client_name) AS client_name,
                         CASE
                           WHEN @Paggregateby = 'Customer' THEN
                             MAX(PL.description)
                           ELSE
                             MAX(PL.product_line)
                         END AS product_line,
                         STUFF((SELECT DISTINCT
                                       concat(',', cliSP.salesperson_code)
                                FROM   Capspay.Cl_Client_Salesperson cliSP
                                WHERE  MAX(cli.client_id) = cliSP.client_id
                                       AND cliSP.is_deleted = 0
                                ORDER  BY
                                 concat(',', cliSP.salesperson_code)
                                FOR Xml Path ('')), 1, 1, '') AS salesperson_code
              -- NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT cliSP.salesperson_code ORDER BY cliSP.salesperson_code)*/ AS salesperson_code
              FROM       Capspay.Cl_Client cli
              INNER JOIN Capspay.Cl_Project proj ON cli.client_id = proj.client_id
                                                    AND proj.is_deleted = 0
                                                    AND cli.is_deleted = 0
              INNER JOIN Capspay.Aa_Eor eor ON cli.eor_id = eor.eor_id
                                               AND eor.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Salesperson cliSP ON cli.client_id = cliSP.client_id
                                                                AND cliSP.is_deleted = 0
              LEFT JOIN  Capspay.Ax_Sales_Person sp ON cliSP.sales_person_id = sp.sales_person_id
                                                       AND sp.is_deleted = 0
              LEFT JOIN  Capspay.Ax_Product_Line pl ON cli.product_line_id = pl.product_line_id
                                                       AND PL.is_deleted = 0
              WHERE      (@Pradiobutton = 'Yes') --	include clients with no activity
                         AND (cli.eor_id = isnull(@Pcorp, cli.eor_id))
                         AND (@Pproductline_From IS NULL
                               OR (pl.product_line >= @Pproductline_From
                                   AND pl.product_line <= @Pproductline_To))
                         AND (@Psalesperson_From IS NULL
                               OR (sp.salesperson_code >= @Psalesperson_From
                                   AND sp.salesperson_code <= @Psalesperson_To))
                         AND (@Pclient_From IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@Pproject_From IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
              GROUP      BY
                cli.am_customer_num
             -- ORDER BY NULL
             -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
             ) AS TabAl

      -- 	work tables
      SELECT *
      INTO   #tmpkeys1
      FROM   #tmpkeys

      --  -----------------------------------
      --  Grab the details
      --  -----------------------------------
      --#tmpKeys.corp_name,#tmpKeys.idClient,#tmpKeys.Client_Name, #tmpKeys.salesperson_code,#tmpKeys.product_line,cliYear1.first_invoice
      SELECT     MAX(#tmpkeys.corp_name) AS corp_name,
                 MIN(#tmpkeys.idclient) AS idClient,
                 #tmpkeys.am_customer_num AS am_customer_num,
                 MIN(#tmpkeys.client_name) AS Client_Name,
                 MAX(#tmpkeys.salesperson_code) AS salesperson_code,
                 MAX(#tmpkeys.product_line) AS product_line,
                 MIN(cliYear1.first_invoice) AS first_invoice,
                 CASE
                   WHEN LEN(isnull((MAX(emp_master.ssn)), '')) > 8 THEN
                     STUFF((STUFF(MAX(emp_master.ssn), 4, 0, '-')), 7, 0, '-')
                   ELSE
                     MAX(emp_master.ssn)
                 END AS ssn,
                 concat(MAX(emp_master.last_name), ', ', MAX(emp_master.first_name), ' ', MAX(emp_master.middle_initial)) AS emp_name,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) <= 365 --YEAR(ig.pay_date) = cliYear1.year1
                                    AND isnull(payType.is_artist, 0) = 0
                                    AND payType.is_taxable = 1
                                    AND isnull(emp.is_corp_ind, 0) = 0
                                    AND NOT(isnull(payType.is_compable, 0) = 0
                                            AND isnull(payType.is_commissionable, 0) = 0
                                            AND isnull(payType.is_feesable, 0) = 0) THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS TaxableWages1Year,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) <= 365--YEAR(ig.pay_date) = cliYear1.year1
                                    AND isnull(payType.is_artist, 0) = 0
                                    AND payType.is_taxable = 1
                                    AND isnull(emp.is_corp_ind, 0) = 1
                                    AND NOT(isnull(payType.is_compable, 0) = 0
                                            AND isnull(payType.is_commissionable, 0) = 0
                                            AND isnull(payType.is_feesable, 0) = 0) THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS CorpWages1Year,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) <= 365--YEAR(ig.pay_date) = cliYear1.year1
                                    AND isnull(payType.is_artist, 0) = 1 THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS ArtistsPay1Year,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) > 365
                                    AND DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) < 730--YEAR(ig.pay_date) = (cliYear1.year1 + 1)
                                    AND isnull(payType.is_artist, 0) = 0
                                    AND payType.is_taxable = 1
                                    AND isnull(emp.is_corp_ind, 0) = 0
                                    AND NOT(isnull(payType.is_compable, 0) = 0
                                            AND isnull(payType.is_commissionable, 0) = 0
                                            AND isnull(payType.is_feesable, 0) = 0) THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS TaxableWages2Year,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) > 365
                                    AND DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) < 730--YEAR(ig.pay_date) = (cliYear1.year1 + 1)
                                    AND isnull(payType.is_artist, 0) = 0
                                    AND payType.is_taxable = 1
                                    AND isnull(emp.is_corp_ind, 0) = 1
                                    AND NOT(isnull(payType.is_compable, 0) = 0
                                            AND isnull(payType.is_commissionable, 0) = 0
                                            AND isnull(payType.is_feesable, 0) = 0) THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS CorpWages2Year,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) > 365
                                    AND DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) < 730--YEAR(ig.pay_date) = (cliYear1.year1 + 1)
                                    AND isnull(payType.is_artist, 0) = 1
                             --		AND	(IFNULL(payType.is_compable,0) = 0 AND IFNULL(payType.is_commissionable,0) = 0 AND IFNULL(payType.is_feesable,0) = 0)		
                             THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS ArtistsPay2Year,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) > 730--YEAR(ig.pay_date) > (cliYear1.year1 + 1)
                                    AND isnull(payType.is_artist, 0) = 0
                                    AND payType.is_taxable = 1
                                    AND isnull(emp.is_corp_ind, 0) = 0
                                    AND NOT(isnull(payType.is_compable, 0) = 0
                                            AND isnull(payType.is_commissionable, 0) = 0
                                            AND isnull(payType.is_feesable, 0) = 0) THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS TaxableWages3Year,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) > 730--YEAR(ig.pay_date) > (cliYear1.year1 + 1)
                                    AND isnull(payType.is_artist, 0) = 0
                                    AND payType.is_taxable = 1
                                    AND isnull(emp.is_corp_ind, 0) = 1
                                    AND NOT(isnull(payType.is_compable, 0) = 0
                                            AND isnull(payType.is_commissionable, 0) = 0
                                            AND isnull(payType.is_feesable, 0) = 0) THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS CorpWages3Year,
                 SUM(isnull((CASE
                               WHEN DATEDIFF(Day, cliYear1.first_invoice, ig.pay_date) > 730--YEAR(ig.pay_date) > (cliYear1.year1 + 1)
                                    AND isnull(payType.is_artist, 0) = 1
                             --		AND	(IFNULL(payType.is_compable,0) = 0 AND IFNULL(payType.is_commissionable,0) = 0 AND IFNULL(payType.is_feesable,0) = 0)		
                             THEN
                                 tcg.pay_amount
                               ELSE
                                 0
                             END), 0)) AS ArtistsPay3Year,
                 isnull(@Pyr1percent, 0.00) AS Yr1Comm,
                 isnull(@Pyr2percent, 0.00) AS Yr2Comm,
                 isnull(@Pyr3percent, 0.00) AS Yr3Comm
      INTO       #tworking
      FROM       #tmpkeys
      INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmpkeys.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND ig.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN (SELECT     tch.timecard_header_id,
                             tcg.work_state,
                             tcg.pay_type_id AS Pay_Type_Id,
                             tcg.g_gross AS pay_amount
                  FROM       Capspay.Tc_Timecard_Header tch (Nolock)
                  INNER JOIN Capspay.Tc_Timecard_Day tcd (Nolock) ON tcd.timecard_header_id = tch.timecard_header_id
                                                                     AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                       AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                       AND tcg.is_deleted = 0
                  UNION ALL
                  --Hour card expenses with no timecard day
                  SELECT     tch.timecard_header_id,
                             tcg.work_state,
                             tcg.pay_type_id AS Pay_Type_Id,
                             tcg.g_gross AS pay_amount
                  FROM       Capspay.Tc_Timecard_Header tch (Nolock)
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                       AND tcg.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND tcg.timecard_day_id IS NULL
                  --Expenses
                  UNION ALL
                  SELECT     tch.timecard_header_id,
                             loc.loc_state AS work_state,
                             tce.expense_amount AS pay_amount,
                             tce.pay_type_id
                  FROM       Capspay.Tc_Timecard_Header tch (Nolock)
                  INNER JOIN CapsPay.vw_tc_expense tce (Nolock) ON tce.timecard_header_id = tch.timecard_header_id
                                                                AND tce.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb (Nolock) ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj (Nolock) ON proj.project_id = pb.project_id
                                                                 AND proj.is_deleted = 0
                  LEFT JOIN  Capspay.Cl_Project_Location proj_loc (Nolock) ON proj_loc.project_location_id = tch.project_location_id
                                                                              AND proj_loc.is_deleted = 0
                  INNER JOIN Capspay.Su_Location loc (Nolock) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                 AND loc.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND isnull(tch.timecard_type_id, 0) != 5
                  --Other Pay
                  UNION ALL
                  SELECT     tch.timecard_header_id,
                             loc.loc_state AS work_state,
                             tco.other_pay_total_gross AS pay_amount,
                             tco.pay_type_id
                  FROM       Capspay.Tc_Timecard_Header tch (Nolock)
                  INNER JOIN CapsPay.vw_Tc_Other_Pay tco (Nolock) ON tco.timecard_header_id = tch.timecard_header_id
                                                                  AND tco.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb (Nolock) ON pb.batch_id = tch.batch_id
                                                             AND pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj (Nolock) ON proj.project_id = pb.project_id
                                                                 AND proj.is_deleted = 0
                  LEFT JOIN  Capspay.Cl_Project_Location proj_loc (Nolock) ON proj_loc.project_location_id = tch.project_location_id
                                                                              AND proj_loc.is_deleted = 0
                  INNER JOIN Capspay.Su_Location loc (Nolock) ON loc.location_id = proj_loc.location_id
                                                                 AND loc.is_deleted = 0
                  WHERE      tch.is_deleted = 0
                             AND isnull(tch.timecard_type_id, 0) != 5)tcg ON tch.timecard_header_id = tcg.timecard_header_id
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                         AND proj_emp.is_deleted = 0
      INNER JOIN Capspay.Em_Employee emp ON proj_emp.employee_id = emp.employee_id
                                            AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON emp.eor_employee_id = eor_emp.eor_employee_id
                                                    AND eor_emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
                                                AND payType.is_deleted = 0
      LEFT JOIN  (SELECT     ig.client_id,
                             MIN(ig.pay_date) AS first_invoice,
                             YEAR(MIN(ig.pay_date)) AS year1
                  FROM       #tmpkeys1
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmpkeys1.idclient = ig.client_id
                                                            AND ig.is_deleted = 0
                  WHERE      ig.is_sent_to_accounting = 1
                  GROUP      BY
                   ig.client_id) cliYear1 ON ig.client_id = cliYear1.client_id
      WHERE      (@Pworkstate IS NULL
                   OR (tcg.work_state = @Pworkstate))
                 AND (@Pstatelist IS NULL
                       OR (CHARINDEX (tcg.work_state, @Pstatelist) = 0))
      GROUP      BY
        #tmpkeys.am_customer_num,
        CASE
          WHEN @Paggregateby = 'Customer' THEN
            ''
          ELSE
            emp_master.ssn
        END

      ---	include clients with no activity
      INSERT #tworking
      -- #tmpKeys.corp_name,#tmpKeys.idClient, #tmpKeys.Client_Name, #tmpKeys.salesperson_code,  #tmpKeys.product_line, cliYear1.first_invoice
      SELECT    MAX(#tmpkeys.corp_name),
                MAX(#tmpkeys.idclient),
                #tmpkeys.am_customer_num,
                MAX(#tmpkeys.client_name),
                MAX(#tmpkeys.salesperson_code),
                MAX(#tmpkeys.product_line),
                MAX(cliYear1.first_invoice),
                NULL AS ssn,
                '' AS emp_name,
                0 AS TaxableWages1Year,
                0 AS CorpWages1Year,
                0 AS ArtistsPay1Year,
                0 AS TaxableWages2Year,
                0 AS CorpWages2Year,
                0 AS ArtistsPay2Year,
                0 AS TaxableWages3Year,
                0 AS CorpWages3Year,
                0 AS ArtistsPay3Year,
                isnull(@Pyr1percent, 0.00) AS Yr1Comm,
                isnull(@Pyr2percent, 0.00) AS Yr2Comm,
                isnull(@Pyr3percent, 0.00) AS Yr3Comm
      FROM      #tmpkeys
      LEFT JOIN(SELECT     ig.client_id,
                           MIN(ig.pay_date) AS first_invoice,
                           YEAR(MIN(ig.pay_date)) AS year1
                FROM       #tmpkeys1
                INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmpkeys1.idclient = ig.client_id
                                                          AND ig.is_deleted = 0
                GROUP      BY
                 ig.client_id) cliYear1 ON #tmpkeys.idclient = cliYear1.client_id
      WHERE     invoice_group_id = 0
      GROUP     BY
        #tmpkeys.am_customer_num

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --
      INSERT INTO #tresult
                  (eor_corp_name,
                   grpby,
                   ccustno,
                   ccompany,
                   cslpnno,
                   cprodline,
                   first_invoice,
                   cssn,
                   cempname,
                   taxablewages1year,
                   corpwages1year,
                   artistspay1year,
                   taxablewages2year,
                   corpwages2year,
                   artistspay2year,
                   taxablewages3year,
                   corpwages3year,
                   artistspay3year,
                   yr1comm,
                   yr2comm,
                   yr3comm,
                   -- additional columns for AM variables	
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   parameters)
      SELECT MAX(corp_name) AS eor_corp_name,
             CASE
               WHEN @Paggregateby = 'Customer' THEN
                 'T'
               ELSE
                 'D'
             END AS grpby,
             MAX(am_customer_num) AS ccustno,
             MAX(client_name) AS ccompany,
             MAX(salesperson_code) AS cslpnno,
             MAX(product_line) AS cprodline,
             MAX(first_invoice) AS first_invoice,
             CASE
               WHEN @Paggregateby = 'Customer' THEN
                 ''
               ELSE
                 ssn
             END AS cssn,
             CASE
               WHEN @Paggregateby = 'Customer' THEN
                 ''
               ELSE
                 MAX(emp_name)
             END AS cempname,
             SUM(taxablewages1year) AS TaxableWages1Year,
             SUM(corpwages1year) AS CorpWages1Year,
             SUM(artistspay1year) AS ArtistsPay1Year,
             SUM(taxablewages2year) AS TaxableWages2Year,
             SUM(corpwages2year) AS CorpWages2Year,
             SUM(artistspay2year) AS ArtistsPay2Year,
             SUM(taxablewages3year) AS TaxableWages3Year,
             SUM(corpwages3year) AS CorpWages3Year,
             SUM(artistspay3year) AS ArtistsPay3Year,
             MAX(yr1comm) AS Yr1Comm,
             MAX(yr2comm) AS Yr2Comm,
             MAX(yr3comm) AS Yr3Comm,
             -- additional columns for AM variables
             @V_User_Name,
             MAX(corp_name) AS AM_cCompany,
             @V_Report_Title AS AM_cTitle,
             CASE
               WHEN @Pprintparams = 1 THEN
                 @V_Paramstr
               ELSE
                 ''
             END AS paramStr
      FROM   #tworking
      GROUP  BY
        am_customer_num,
        CASE
          WHEN @Paggregateby = 'Customer' THEN
            ''
          ELSE
            ssn
        END

      --,@V_Report_Title
      --
      --	final sorted resultset
      SELECT eor_corp_name,
             grpby,
             ccustno,
             REPLACE(ccompany, 'Æ', '`') AS ccompany,
             cslpnno,
             cprodline,
             format(first_invoice, 'MM/dd/yyyy') AS first_invoice,
             cssn,
             cempname,
             taxablewages1year,
             corpwages1year,
             artistspay1year,
             taxablewages2year,
             corpwages2year,
             artistspay2year,
             taxablewages3year,
             corpwages3year,
             artistspay3year,
             yr1comm,
             yr2comm,
             yr3comm,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             parameters
      FROM   #tresult
      ORDER  BY
        eor_corp_name,
        cslpnno,
        ccustno,
        cssn

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeys1') IS NOT NULL
        DROP TABLE #tmpkeys1

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult
  ----------------------------------------------------------------------------------------------------
  END 
