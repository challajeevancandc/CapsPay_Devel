SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[rp_accounting_check_register_bank]
    @pProductLine_from VARCHAR(50),
    @pProductLine_to VARCHAR(50),
    @pClient_from VARCHAR(50),
    @pClient_to VARCHAR(50),
    @pInvoiceGroup_from VARCHAR(50),
    @pInvoiceGroup_to VARCHAR(50),
    @pInvoice_from VARCHAR(50),
    @pInvoice_to VARCHAR(50),
    @pSSN_from VARCHAR(50),
    @pSSN_to VARCHAR(50),
    @pCheckNumber_from VARCHAR(50),
    @pCheckNumber_to VARCHAR(50),
    @pBank_from VARCHAR(50),
    @pBank_to VARCHAR(50),
    @pInvoiceDate_from VARCHAR(50),
    @pInvoiceDate_to VARCHAR(50),
    @pCheckDate_from VARCHAR(50),
    @pCheckDate_to VARCHAR(50),
    @pCheckType VARCHAR(50),
    @pShowAdjustment SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
    @pAggregateBy VARCHAR(50),
    @pInvoiceState SMALLINT,-- 0 - sent to A/C; 1 - finalized only, but not sent to A/C; 2 - unfinalized
    @peor BIGINT,
    @pUserId BIGINT,
    @pPrintParams SMALLINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- Development
        DECLARE @V_Param_Str VARCHAR(8000);
        DECLARE @V_Username VARCHAR(100);
        DECLARE @V_Eor_Name VARCHAR(45);
        DECLARE @V_Logo_Path VARCHAR(200);
        DECLARE @SQL NVARCHAR(MAX);

        IF ISNULL(CONVERT(VARCHAR, @peor), '') = '57' -- running from dev IDE, not Application
            BEGIN
                SET @peor = '1'; -- set to 57 when finished Dev - used for faster 'Database Verify'    
                SET @pProductLine_from = NULL;
                SET @pClient_from = NULL;
                SET @pInvoiceGroup_from = NULL;
                SET @pInvoiceGroup_to = NULL;
                SET @pInvoice_from = NULL;
                SET @pInvoice_to = NULL;
                SET @pSSN_from = NULL;
                SET @pSSN_to = NULL;
                SET @pCheckNumber_from = NULL;
                SET @pCheckNumber_to = NULL;
                SET @pBank_from = NULL;
                SET @pBank_to = NULL;
                SET @pInvoiceDate_from = '2013-09-01';
                SET @pInvoiceDate_to = '2013-09-30';
                SET @pCheckDate_from = NULL;
                SET @pCheckDate_to = NULL;
                SET @pShowAdjustment = 1; -- include
                SET @pAggregateBy = 'Detail';
                SET @pInvoiceState = 1;
                SET @pUserId = 1799;
                SET @pPrintParams = 1;
            END;

		  --Handling empty string and zeoroes
            IF @pProductLine_from = ''
                SET @pProductLine_from = NULL;
            IF @pProductLine_to = ''
                SET @pProductLine_to = NULL;
            IF @pClient_from = ''
                SET @pClient_from = NULL;
            IF @pClient_to = ''
                SET @pClient_to = NULL;
            IF @pInvoiceGroup_from = ''
                SET @pInvoiceGroup_from = NULL;
            IF @pInvoiceGroup_to = ''
                SET @pInvoiceGroup_to = NULL;
            IF @pInvoice_from = ''
                SET @pInvoice_from = NULL;
            IF @pInvoice_to = ''
                SET @pInvoice_to = NULL;
            IF @pSSN_from = ''
                SET @pSSN_from = NULL;
            IF @pSSN_to = ''
                SET @pSSN_to = NULL;
            IF @pCheckNumber_from = ''
                SET @pCheckNumber_from = NULL;
            IF @pCheckNumber_to = ''
                SET @pCheckNumber_to = NULL;
            IF @pBank_from = ''
                SET @pBank_from = NULL;
            IF @pBank_to = ''
                SET @pBank_to = NULL;
            IF @pInvoiceDate_from = ''
                SET @pInvoiceDate_from = NULL;
            IF @pInvoiceDate_to = ''
                SET @pInvoiceDate_to = NULL;
            IF @pCheckDate_from = ''
                SET @pCheckDate_from = NULL;
            IF @pCheckDate_to = ''
                SET @pCheckDate_to = NULL;
            IF @pCheckType = ''
                SET @pCheckType = NULL;

	   --Handling empty to parameter
	   IF @pInvoiceGroup_to IS NULL SET @pInvoiceGroup_to=@pInvoiceGroup_from
	   IF @pInvoice_to IS NULL SET @pInvoice_to=@pInvoice_from
	   IF @pSSN_to IS NULL SET @pSSN_to=@pSSN_from
	   IF @pCheckNumber_to IS NULL SET @pCheckNumber_to=@pCheckNumber_from

      --  Variables/Temp tables 
      -- cleanup
        IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
            DROP TABLE #tmpkeys;

        IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
            DROP TABLE #tmpbatches;

        IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
            DROP TABLE #tmpscrchk;

        IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
            DROP TABLE #tresult;

        IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
            DROP TABLE #tmp_client_id;

        IF OBJECT_ID('tempdb..#tmp_product_line_id') IS NOT NULL
            DROP TABLE #tmp_product_line_id;

        SET @V_Username = ( SELECT  CONCAT(ISNULL(Usr.first_name, ''), ' ',
                                           ISNULL(Usr.last_name, ''))
                            FROM    Capspay.Sys_Security_User usr
                            WHERE   Usr.security_user_id = @pUserId
                          );
        SET @V_Eor_Name = ( SELECT  corp_name
                            FROM    Capspay.Aa_Eor
                            WHERE   eor_id = @peor
                                    AND is_deleted = 0
                          );
        SET @V_Logo_Path = ( SELECT ISNULL(RTRIM(LTRIM(logo_path)), '')
                             FROM   Capspay.Aa_Eor
                             WHERE  eor_id = @peor
                                    AND is_deleted = 0
                           );

        CREATE TABLE #tmp_client_id ( client_id INT );

        SET @Sql = 'INSERT INTO #tmp_client_id Select '
            + REPLACE(@pClient_from, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

        CREATE TABLE #tmp_product_line_id ( product_line_id INT );

        SET @Sql = 'INSERT INTO #tmp_product_line_id Select '
            + REPLACE(@pProductLine_from, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

        CREATE TABLE #tresult
            (
              bank_no VARCHAR(50),
              check_number VARCHAR(50),
              check_date DATE,
              check_count BIGINT,
              ssn VARCHAR(50),
              payee VARCHAR(150),
              product_line VARCHAR(4000),
              am_customer_num VARCHAR(4000),
              dd_amount DECIMAL(18, 2),
              check_amount DECIMAL(18, 2),
              payment_total DECIMAL(18, 2),
              bank_acct VARCHAR(50),
              bank_route VARCHAR(50),
              bank_name VARCHAR(50),
              acct_type VARCHAR(50),
              payment_type VARCHAR(50),
              payment_status VARCHAR(50),
              aggregate_by VARCHAR(50),
              aggregate_by_header VARCHAR(50),
              order_by_1 VARCHAR(50),
              eor_name VARCHAR(50),
              logo_path VARCHAR(550),
              username VARCHAR(50),
              parameters VARCHAR(1000)
            );

        IF @peor IS NULL -- Crystal Verify
            BEGIN
                SELECT  *
                FROM    #tresult;

                RETURN;
            END;

        CREATE TABLE #tmpkeys
            (
              pay_sheet_id VARCHAR(100),
              check_number VARCHAR(100),
              expense_check_number VARCHAR(100),
              is_sep_expense SMALLINT
        --PRIMARY KEY(pay_sheet_id)
            );

        IF @pShowAdjustment IS NULL
            SET @pShowAdjustment = 1; -- include
        IF @pAggregateBy IS NULL
            SET @pAggregateBy = 'Detail';

        IF @pInvoiceState IS NULL
            SET @pInvoiceState = 0; -- sent to AM
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
        SET @V_Param_Str = '';

        IF @pClient_from IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(@V_Param_Str, 'Client: ',
                                           (SELECT STUFF((SELECT DISTINCT
                                                                                                   concat(';', icl.am_customer_num)
                                                                                            FROM   Capspay.Cl_Client icl
                                                                                            JOIN   #tmp_client_id ON #tmp_client_id.client_id = icl.client_id
                                                                                            ORDER  BY
                                                                                             concat(';', icl.am_customer_num)
                                                                                            FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ');
            END;

        IF @pInvoiceGroup_from IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(@V_Param_Str, 'Invoice Group: ',
                                          CONVERT(VARCHAR, @pInvoiceGroup_from));

                IF @pInvoiceGroup_to IS NOT NULL
                    AND @pInvoiceGroup_to != @pInvoiceGroup_from
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
                                              CONVERT(VARCHAR, @pInvoiceGroup_to),
                                              ';    ');
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @pInvoice_from IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(@V_Param_Str, 'Invoice: ',
                                          CONVERT(VARCHAR, @pInvoice_from));

                IF @pInvoice_to IS NOT NULL
                    AND @pInvoice_to != @pInvoice_from
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
                                              CONVERT(VARCHAR, @pInvoice_to),
                                              ';    ');
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @pSSN_from IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(@V_Param_Str, 'SSN: ', @pSSN_from);

                IF @pSSN_to IS NOT NULL
                    AND @pSSN_to != @pSSN_from
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ', @pSSN_to,
                                              ';    ');
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @pCheckNumber_from IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(@V_Param_Str, 'Check Number: ',
                                          CONVERT(VARCHAR, @pCheckNumber_from));

                IF @pCheckNumber_to IS NOT NULL
                    AND @pCheckNumber_to != @pCheckNumber_from
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
                                              CONVERT(VARCHAR, @pCheckNumber_to));
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @pBank_from IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(@V_Param_Str, 'Bank: ',
                                          CONVERT(VARCHAR, @pBank_from));

                IF @pBank_to IS NOT NULL
                    AND @pBank_to != @pBank_from
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
                                              CONVERT(VARCHAR, @pBank_to),
                                              ';    ');
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @pInvoiceDate_from IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(@V_Param_Str, 'Invoice Date: ',
                                          CAST(FORMAT(CONVERT(DATE, @pInvoiceDate_from),
                                                      'MM/dd/yyyy') AS VARCHAR));

                IF @pInvoiceDate_to IS NOT NULL
                    AND @pInvoiceDate_to != @pInvoiceDate_from
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
                                              CAST(FORMAT(CONVERT(DATE, @pInvoiceDate_to),
                                                          'MM/dd/yyyy') AS VARCHAR),
                                              ';    ');
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

        IF @pCheckDate_from IS NOT NULL
            BEGIN
                SET @V_Param_Str = CONCAT(@V_Param_Str, 'Check Date: ',
                                          CAST(FORMAT(CONVERT(DATE, @pCheckDate_from),
                                                      'MM/dd/yyyy') AS VARCHAR));

                IF @pCheckDate_to IS NOT NULL
                    AND @pCheckDate_to != @pCheckDate_from
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ' to ',
                                              CAST(FORMAT(CONVERT(DATE, @pCheckDate_to),
                                                          'MM/dd/yyyy') AS VARCHAR),
                                              ';    ');
                ELSE
                    SET @V_Param_Str = CONCAT(@V_Param_Str, ';    ');
            END;

			      IF @pCheckType IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Check Type: ', @pCheckType, ';    ')

        IF @pShowAdjustment IS NOT NULL
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Adjustments: ',
                                      ( CASE @pShowAdjustment
                                          WHEN 0 THEN 'Exclude'
                                          WHEN 1 THEN 'Include'
                                          WHEN 2 THEN 'Adjustments only'
                                        END ), ';    ');

        IF @pAggregateBy IS NOT NULL
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Aggregate By: ',
                                      @pAggregateBy, ';    ');

        IF @pInvoiceState IS NOT NULL
            SET @V_Param_Str = CONCAT(@V_Param_Str, 'Invoice State: ',
                                      ( CASE @pInvoiceState
                                          WHEN 0 THEN 'Sent To Accounting'
                                          WHEN 1 THEN 'Finalized Only'
                                          WHEN 2 THEN 'Any State'
                                        END ), ';    ');

        SET @V_Username = ( SELECT  CONCAT(ISNULL(usr.first_name, ''), ' ',
                                           ISNULL(usr.last_name, ''))
                            FROM    CapsPay.Sys_Security_User usr
                            WHERE   usr.Security_User_Id = @pUserId
                          );
        SET @V_Eor_Name = ( SELECT  corp_name
                            FROM    CapsPay.Aa_Eor
                            WHERE   eor_id = @peor
                                    AND is_deleted = 0
                          );
        SET @V_Logo_Path = ( SELECT ISNULL(logo_path, '')
                             FROM   CapsPay.Aa_Eor
                             WHERE  Eor_Id = @peor
                                    AND is_deleted = 0
                           );

      --  ---------------------
      --  Grab the keys
      --  ---------------------
        INSERT  #tmpkeys
                SELECT  ps.Pay_sheet_id,
                        MAX(ps.Check_number) AS check_number,
                        MAX(ps.Expense_check_number) AS expense_check_number,
                        CASE WHEN MAX(ps.Check_number) = MAX(ps.Expense_check_number)
                             THEN 1
                             ELSE 0
                        END
                FROM    Capspay.Pr_Invoice_Group ig
                        INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                             AND inv.is_deleted = 0
                                                             AND ig.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                          AND pb.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                              AND proj.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                           AND cl.is_deleted = 0
                        LEFT JOIN Capspay.Ax_Product_Line prod_line ON cl.product_line_id = prod_line.product_line_id
                                                              AND prod_line.is_deleted = 0
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                              AND tch.is_deleted = 0
                        INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.Pay_sheet_id
                                                              AND ps.Is_deleted = 0
                        INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.Eor_employee_id = emp.Eor_employee_id
                        INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                              AND emp_m.Is_Deleted = 0
                        LEFT JOIN Capspay.Aa_Bank bank ON ig.bank_id = bank.bank_id
                                                          AND bank.is_deleted = 0
                WHERE   ig.Eor_Id = @peor
                        AND ( @pCheckDate_from IS NULL
                              OR ( ps.Pay_date >= @pCheckDate_from
                                   AND ps.Pay_date <= @pCheckDate_to
                                 )
                            )
                        AND ( @pSSN_from IS NULL
                              OR ( emp_m.Ssn >= @pSSN_from
                                   AND emp_m.Ssn <= @pSSN_to
                                 )
                            )
                        AND ( @pInvoiceDate_from IS NULL
                              OR ( ig.pay_date >= @pInvoiceDate_from
                                   AND ig.pay_date <= @pInvoiceDate_to
                                 )
                            )
                        AND ( @pInvoiceGroup_from IS NULL
                              OR ( ig.invoice_group_id >= @pInvoiceGroup_from
                                   AND ig.invoice_group_id <= @pInvoiceGroup_to
                                 )
                            )
                        AND ( @pInvoice_from IS NULL
                              OR ( inv.invoice_num >= @pInvoice_from
                                   AND inv.invoice_num <= @pInvoice_to
                                 )
                            )
                        AND ( @pClient_from IS NULL
                              OR ( cl.client_id IN ( SELECT client_id
                                                     FROM   #tmp_client_id ) )
                            )
                        AND ( @pBank_from IS NULL
                              OR ( bank.Bank_Id = @pBank_from )
                            )
                        AND ( @pProductLine_from IS NULL
                              OR ( prod_line.product_line_id IN (
                                   SELECT   product_line_id
                                   FROM     #tmp_product_line_id ) )
                            )
                        AND ( @pCheckNumber_from IS NULL
                              OR ( ps.Check_number >= @pCheckNumber_from
                                   AND ps.Check_number <= @pCheckNumber_to
                                 )
                            )
                        AND ( ( @pShowAdjustment = 0
                                AND ISNULL(pb.batch_type, '') != 'Adjustment'
                              ) -- exclude adjustments 
                              OR ( @pShowAdjustment = 2
                                   AND pb.batch_type = 'Adjustment'
                                 ) -- adjustments only
                              OR ( @pShowAdjustment = 1 )-- include (default)
                            )
                        AND ( ( @pInvoiceState = 0
                                AND ig.is_sent_to_accounting = 1
                              ) -- sent to A/C 
                              OR ( @pInvoiceState = 1
                                   AND ( ig.is_finalized = 1
                                         AND ig.is_sent_to_accounting = 0
                                       )
                                 ) -- finalized only
                              OR ( @pInvoiceState = 2
                                   AND ig.is_finalized = 0
                                 )-- unfinalized
                            )
                GROUP BY ps.Pay_sheet_id;

      --  Payments 
        SELECT  #tmpkeys.pay_sheet_id,
                payment.check_number,
                payment.bank_acct,
                payment.bank_route,
                payment.bank_name,
                MAX(payment.acct_type) AS acct_type,
                MAX(payment.payment_type) AS payment_type,
                MAX(payment.payment_status) AS payment_status,
                SUM(( CASE WHEN payment.payment_type = 'D' THEN payment.amount
                           ELSE 0
                      END )) AS dd_amount,
                SUM(( CASE WHEN payment.payment_type = 'C' THEN payment.amount
                           ELSE 0
                      END )) AS check_amount,
                SUM(payment.amount) AS payment_total,
                MAX(IIF(payment.is_sep_expense = 1, 1, 0)) AS is_sep_expense,
                MAX(payment.bank_id) AS bank_id
        INTO    #tmpscrchk
        FROM    #tmpkeys
                INNER JOIN Capspay.Ps_Payment payment ON #tmpkeys.pay_sheet_id = payment.pay_sheet_id
                                                         AND payment.is_deleted = 0
        GROUP BY #tmpkeys.pay_sheet_id,
                payment.check_number,
                payment.bank_acct,
                payment.bank_route,
                payment.bank_name;

      --	aggregated batches
        SELECT  ig.invoice_group_id,
                STUFF(( SELECT DISTINCT
                                CONCAT(',', cli.am_customer_num)
                        FROM    Capspay.Cl_Client cli
                        WHERE   MAX(proj.client_id) = cli.client_id
                        ORDER BY CONCAT(',', cli.am_customer_num)
                      FOR
                        XML PATH('')
                      ), 1, 1, '') AS customerNumbers,
                REPLACE(( STUFF(( SELECT DISTINCT
                                            CONCAT(',', cli1.client_name)
                                  FROM      Capspay.Cl_Client cli1
                                  WHERE     MAX(proj.client_id) = cli1.client_id
                                  ORDER BY  CONCAT(',', cli1.client_name)
                                FOR
                                  XML PATH('')
                                ), 1, 1, '') ), '&amp;', '&') AS clients,
                REPLACE(( STUFF(( SELECT DISTINCT
                                            CONCAT(',', proj1.proj_name)
                                  FROM      Capspay.Cl_Project proj1
                                  WHERE     MAX(pb.project_id) = proj1.project_id
                                  ORDER BY  CONCAT(',', proj1.proj_name)
                                FOR
                                  XML PATH('')
                                ), 1, 1, '') ), '&amp;', '&') AS projects,
                STUFF(( SELECT DISTINCT
                                CONCAT(',', iinv.invoice_num)
                        FROM    Capspay.Pr_Invoice iinv
                        WHERE   MAX(ig.invoice_group_id) = iinv.invoice_group_id
                                AND iinv.is_deleted = 0
                        ORDER BY CONCAT(',', iinv.invoice_num)
                      FOR
                        XML PATH('')
                      ), 1, 1, '') AS invoices,
                STUFF(( SELECT DISTINCT
                                CONCAT(',', batch.batch_id)
                        FROM    Capspay.Pa_Batch batch
                        WHERE   MAX(inv.invoice_id) = batch.invoice_id
                                AND batch.is_deleted = 0
                        ORDER BY CONCAT(',', batch.batch_id)
                      FOR
                        XML PATH('')
                      ), 1, 1, '') AS batches,
                STUFF(( SELECT DISTINCT
                                CONCAT(',', iprod_line.product_line)
                        FROM    Capspay.Ax_Product_Line iprod_line
                        WHERE   MAX(cl.product_line_id) = iprod_line.product_line_id
                        ORDER BY CONCAT(',', iprod_line.product_line)
                      FOR
                        XML PATH('')
                      ), 1, 1, '') AS productLines,
                MAX(ig.bank_id) AS bank_id
        INTO    #tmpbatches
        FROM    #tmpkeys
                INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.pay_sheet_id = ps.pay_sheet_id
                                                      AND ps.is_deleted = 0
                INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_deleted = 0
                INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                LEFT JOIN Capspay.Ax_Product_Line prod_line ON cl.product_line_id = prod_line.product_line_id
        WHERE   @pAggregateBy = 'Detail'
        GROUP BY ig.invoice_group_id;

      --  Final resultset
      --  aggregate keys based on level of detail
        INSERT  #tresult
                SELECT  bank.bank_no,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(chk.check_number)
                             ELSE ''
                        END AS check_number,
                        ps.pay_date AS check_date,
                        COUNT(DISTINCT chk.check_number) AS check_count,
                        CASE WHEN @pAggregateBy = 'Detail' THEN MAX(ps.ssn)
                             ELSE ''
                        END AS ssn,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN CONCAT(( ISNULL(CONCAT(MAX(ps.last_name),
                                                         ', '), '') ),
                                         ISNULL(MAX(ps.first_name), ''),
                                         ( ISNULL(CONCAT(' ',
                                                         MAX(ps.middle_initial)),
                                                  '') ))
                             ELSE ''
                        END AS payee,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(#tmpbatches.productlines)
                             ELSE ''
                        END AS product_line,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(#tmpbatches.customernumbers)
                             ELSE ''
                        END AS am_customer_num,
                        SUM(chk.dd_amount) AS dd_amount,
                        SUM(chk.check_amount) AS check_amount,
                        SUM(chk.payment_total) AS payment_total,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(chk.bank_acct)
                             ELSE ''
                        END AS bank_acct,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(chk.bank_route)
                             ELSE ''
                        END AS bank_route,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(chk.bank_name)
                             ELSE ''
                        END AS bank_name,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(chk.acct_type)
                             ELSE ''
                        END AS acct_type,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(chk.payment_type)
                             ELSE ''
                        END AS payment_type,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN MAX(chk.payment_status)
                             ELSE ''
                        END AS payment_status,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN CONVERT(VARCHAR, MAX(chk.check_number))
                             WHEN @pAggregateBy = 'SubTotal'
                             THEN ISNULL(CONVERT(VARCHAR, bank.bank_no), '')
                             ELSE CONVERT(VARCHAR, MAX(chk.check_number))
                        END AS aggregate_by,
                        ISNULL(@pAggregateBy, 'Detail') AS aggregate_by_header,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN CONVERT(VARCHAR, MAX(chk.check_number))
                             WHEN @pAggregateBy = 'SubTotal'
                             THEN ISNULL(CONVERT(VARCHAR, bank.bank_no), '')
                             ELSE CONVERT(VARCHAR, MAX(chk.check_number))
                        END AS order_by_1,
                        @V_Eor_Name AS eor_name,
                        @V_Logo_Path AS logo_path,
                        @V_Username AS UserName,
                        CASE WHEN @pPrintParams = 1 THEN @V_Param_Str
                             ELSE ''
                        END AS parameters
                FROM    #tmpkeys
                        INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.pay_sheet_id = ps.pay_sheet_id
                                                              AND ps.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                              AND ig.is_deleted = 0
                        LEFT JOIN #tmpbatches ON ig.invoice_group_id = #tmpbatches.invoice_group_id
                        INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
                        LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                        LEFT JOIN #tmpscrchk chk ON ps.pay_sheet_id = chk.pay_sheet_id
                        LEFT JOIN Capspay.Aa_Bank bank ON COALESCE(ig.bank_id,
                                                              chk.bank_id) = bank.bank_id
                GROUP BY bank.bank_no,
                        ps.pay_date,
                        CASE WHEN @pAggregateBy = 'Detail'
                             THEN chk.check_number
                             ELSE ''
                        END,
                        CASE WHEN @pAggregateBy = 'Detail' THEN chk.bank_acct
                             ELSE ''
                        END,
                        CASE WHEN @pAggregateBy = 'Detail' THEN chk.bank_route
                             ELSE ''
                        END,
                        CASE WHEN @pAggregateBy = 'Detail' THEN chk.bank_name
                             ELSE ''
                        END;

        SELECT  bank_no,
                check_number,
                FORMAT(check_date, 'M/d/yy') AS check_date,
                check_count,
                ssn,
                payee,
                product_line,
                am_customer_num,
                dd_amount,
                check_amount,
                payment_total,
                bank_acct,
                bank_route,
                bank_name,
                acct_type,
                payment_type,
                payment_status,
                aggregate_by,
                aggregate_by_header,
                order_by_1,
                eor_name,
                logo_path,
                username,
                parameters
        FROM    #tresult
        ORDER BY bank_no,
                #tresult.check_date,
                order_by_1,
                check_number,
                payee;

        IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
            DROP TABLE #tmpkeys;

        IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
            DROP TABLE #tmpbatches;

        IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
            DROP TABLE #tmpscrchk;

        IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
            DROP TABLE #tresult;
    END;

GO 
