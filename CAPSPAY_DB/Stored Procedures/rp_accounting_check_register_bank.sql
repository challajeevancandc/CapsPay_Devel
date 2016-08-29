SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_accounting_check_register_bank] @P_Product_Line_Id       VARCHAR(Max),
                                                               @P_Client_Id             VARCHAR(Max),
                                                               @P_Invoice_Group_Id_From BIGINT,
                                                               @P_Invoice_Group_Id_To   BIGINT,
                                                               @P_Invoice_Num_From      BIGINT,
                                                               @P_Invoice_Num_To        BIGINT,
                                                               @P_Ssn_From              VARCHAR(10),
                                                               @P_Ssn_To                VARCHAR(10),
                                                               @P_Check_Num_From        BIGINT,
                                                               @P_Check_Num_To          BIGINT,
                                                               @P_Bank_Id_From          TINYINT,
                                                               @P_Bank_Id_To            TINYINT,
                                                               @P_Invoice_Date_From     DATE,
                                                               @P_Invoice_Date_To       DATE,
                                                               @P_Check_Date_From       DATE,
                                                               @P_Check_Date_To         DATE,
                                                               @P_Show_Adjustment       TINYINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                                               @P_Aggregate_By          VARCHAR(50),
                                                               @P_Invoice_State         SMALLINT,-- 0 - sent to A/C; 1 - finalized only, but not sent to A/C; 2 - unfinalized
                                                               @P_Eor_Id                TINYINT,
                                                               @P_User_Id               INT,
                                                               @P_Print_Params          BIT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- Development
      DECLARE @V_Param_Str VARCHAR(8000)
      DECLARE @V_Username VARCHAR(100)
      DECLARE @V_Eor_Name VARCHAR(45)
      DECLARE @V_Logo_Path VARCHAR(200)
	 DECLARE @SQL NVARCHAR(MAX)

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from dev IDE, not Application
        BEGIN
            SET @P_Eor_Id = '1' -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @P_Product_Line_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Invoice_Group_Id_From = NULL
            SET @P_Invoice_Group_Id_To = NULL
            SET @P_Invoice_Num_From = NULL
            SET @P_Invoice_Num_To = NULL
            SET @P_Ssn_From = NULL
            SET @P_Ssn_To = NULL
            SET @P_Check_Num_From = NULL
            SET @P_Check_Num_To = NULL
            SET @P_Bank_Id_From = NULL
            SET @P_Bank_Id_To = NULL
            SET @P_Invoice_Date_From = '2013-09-01'
            SET @P_Invoice_Date_To = '2013-09-30'
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Show_Adjustment = 1 -- include
            SET @P_Aggregate_By = 'Detail'
            SET @P_Invoice_State = 1
            SET @P_User_Id = 1799
            SET @P_Print_Params = 1
        END

      --  Variables/Temp tables 
      -- cleanup
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
        DROP TABLE #tmpbatches

      IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
        DROP TABLE #tmpscrchk

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_product_line_id') IS NOT NULL
        DROP TABLE #tmp_product_line_id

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

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_product_line_id
        (
           product_line_id INT
        )

      SET @Sql='INSERT INTO #tmp_product_line_id Select '
               + REPLACE(@P_Product_Line_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tresult
        (
           bank_no             VARCHAR(50),
           check_number        VARCHAR(50),
           check_date          DATE,
           check_count         BIGINT,
           ssn                 VARCHAR(50),
           payee               VARCHAR(150),
           product_line        VARCHAR(4000),
           am_customer_num     VARCHAR(4000),
           dd_amount           DECIMAL(18, 2),
           check_amount        DECIMAL(18, 2),
           payment_total       DECIMAL(18, 2),
           bank_acct           VARCHAR(50),
           bank_route          VARCHAR(50),
           bank_name           VARCHAR(50),
           acct_type           VARCHAR(50),
           payment_type        VARCHAR(50),
           payment_status      VARCHAR(50),
           aggregate_by        VARCHAR(50),
           aggregate_by_header VARCHAR(50),
           order_by_1          VARCHAR(50),
           eor_name            VARCHAR(50),
           logo_path           VARCHAR(550),
           username            VARCHAR(50),
           parameters          VARCHAR(1000)
        )

      IF @P_Eor_Id IS NULL -- Crystal Verify
        BEGIN
            SELECT *
            FROM   #tresult

            RETURN
        END

      CREATE TABLE #tmpkeys
        (
           pay_sheet_id         VARCHAR(100),
           check_number         VARCHAR(100),
           expense_check_number VARCHAR(100),
           is_sep_expense       SMALLINT
        --PRIMARY KEY(pay_sheet_id)
        )

      IF @P_Show_Adjustment IS NULL
        SET @P_Show_Adjustment = 1 -- include
      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Detail'

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 -- sent to AM
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_Str = ''

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', @P_Client_Id)
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Group: ', CONVERT(VARCHAR,@P_Invoice_Group_Id_From))

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CONVERT(VARCHAR,@P_Invoice_Group_Id_To), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice: ', CONVERT(VARCHAR,@P_Invoice_Num_From))

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CONVERT(VARCHAR,@P_Invoice_Num_To), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'SSN: ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Ssn_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Check_Num_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Check Number: ', CONVERT(VARCHAR,@P_Check_Num_From))

            IF @P_Check_Num_To IS NOT NULL
               AND @P_Check_Num_To != @P_Check_Num_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CONVERT(VARCHAR,@P_Check_Num_To))
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Bank_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Bank: ', CONVERT(VARCHAR,@P_Bank_Id_From))

            IF @P_Bank_Id_To IS NOT NULL
               AND @P_Bank_Id_To != @P_Bank_Id_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CONVERT(VARCHAR,@P_Bank_Id_To), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', CAST(format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy') AS VARCHAR))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CAST(format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy')AS VARCHAR), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Check Date: ', CAST(format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy')AS VARCHAR))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CAST(format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy')AS VARCHAR), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Show_Adjustment IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                    WHEN 0 THEN
                                                                      'Exclude'
                                                                    WHEN 1 THEN
                                                                      'Include'
                                                                    WHEN 2 THEN
                                                                      'Adjustments only'
                                                                  END), ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Invoice_State IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Invoice State: ', (CASE @P_Invoice_State
                                                                      WHEN 0 THEN
                                                                        'Sent To Accounting'
                                                                      WHEN 1 THEN
                                                                        'Finalized Only'
                                                                      WHEN 2 THEN
                                                                        'Any State'
                                                                    END), ';    ')

      SET @V_Username = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                         FROM   CapsPay.Sys_Security_User usr
                         WHERE  usr.Security_User_Id = @P_User_Id)
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   CapsPay.Aa_Eor
                         WHERE  eor_id = @P_Eor_Id
                                AND is_deleted = 0)
      SET @V_Logo_Path = (SELECT isnull(logo_path, '')
                          FROM   CapsPay.Aa_Eor
                          WHERE  Eor_Id = @P_Eor_Id
                                 AND is_deleted = 0)

      --  ---------------------
      --  Grab the keys
      --  ---------------------
      INSERT #tmpkeys
      SELECT     ps.Pay_sheet_id,
                 MAX(ps.Check_number) AS check_number,
                 MAX(ps.Expense_check_number) AS expense_check_number,
                 CASE
                   WHEN MAX(ps.Check_number) = MAX(ps.Expense_check_number) THEN
                     1
                   ELSE
                     0
                 END
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND ig.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Product_Line prod_line ON cl.product_line_id = prod_line.product_line_id
                                                      AND prod_line.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.Pay_sheet_id
                                               AND ps.Is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.Eor_employee_id = emp.Eor_employee_id
	 INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND emp_m.Is_Deleted=0
      LEFT JOIN  Capspay.Aa_Bank bank ON ig.bank_id = bank.bank_id
                                         AND bank.is_deleted = 0
      WHERE      ig.Eor_Id = @P_Eor_Id
                 AND (@P_Check_Date_From IS NULL
                       OR (ps.Pay_date >= @P_Check_Date_From
                           AND ps.Pay_date <= @P_Check_Date_To))
                 AND (@P_Ssn_From IS NULL
                       OR (emp_m.Ssn >= @P_Ssn_From
                           AND emp_m.Ssn <= @P_Ssn_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Num_From
                           AND inv.invoice_num <= @P_Invoice_Num_To))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT client_id
                                            FROM   #tmp_client_id)))
                 AND (@P_Bank_Id_From IS NULL
                       OR (bank.Bank_Id = @P_Bank_Id_From))
                 AND (@P_Product_Line_Id IS NULL
                       OR (prod_line.product_line_id IN (SELECT product_line_id
                                                         FROM   #tmp_product_line_id)))
                 AND (@P_Check_Num_From IS NULL
                       OR (ps.Check_number >= @P_Check_Num_From
                           AND ps.Check_number <= @P_Check_Num_To))
                 AND ((@P_Show_Adjustment = 0
                       AND isnull(pb.batch_type, '') != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND pb.batch_type = 'Adjustment') -- adjustments only
                       OR (@P_Show_Adjustment = 1)-- include (default)
                     )
                 AND ((@P_Invoice_State = 0
                       AND ig.is_sent_to_accounting = 1) -- sent to A/C 
                       OR (@P_Invoice_State = 1
                           AND (ig.is_finalized = 1
                                AND ig.is_sent_to_accounting = 0)) -- finalized only
                       OR (@P_Invoice_State = 2
                           AND ig.is_finalized = 0)-- unfinalized
                     )
      GROUP      BY
        ps.Pay_sheet_id

      --  Payments 
      SELECT     #tmpkeys.pay_sheet_id,
                 payment.check_number,
                 payment.bank_acct,
                 payment.bank_route,
                 payment.bank_name,
                 MAX(payment.acct_type) AS acct_type,
                 MAX(payment.payment_type) AS payment_type,
                 MAX(payment.payment_status) AS payment_status,
                 SUM((CASE
                        WHEN payment.payment_type = 'D' THEN
                          payment.amount
                        ELSE
                          0
                      END)) AS dd_amount,
                 SUM((CASE
                        WHEN payment.payment_type = 'C' THEN
                          payment.amount
                        ELSE
                          0
                      END)) AS check_amount,
                 SUM(payment.amount) AS payment_total,
                 MAX(IIF(payment.is_sep_expense=1,1,0)) AS is_sep_expense,
                 MAX(payment.bank_id) AS bank_id
      INTO       #tmpscrchk
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Payment payment ON #tmpkeys.pay_sheet_id = payment.pay_sheet_id
                                               AND payment.is_deleted = 0
      GROUP      BY
        #tmpkeys.pay_sheet_id,
        payment.check_number,
        payment.bank_acct,
        payment.bank_route,
        payment.bank_name

      --	aggregated batches
      SELECT     ig.invoice_group_id,
                 STUFF((SELECT DISTINCT
                               concat(',', cli.am_customer_num)
                        FROM   Capspay.Cl_Client cli
                        WHERE  MAX(proj.client_id) = cli.client_id
                        ORDER  BY
                         concat(',', cli.am_customer_num)
                        FOR Xml Path ('')), 1, 1, '') AS customerNumbers,
                 REPLACE((STUFF((SELECT DISTINCT
                                        concat(',', cli1.client_name)
                                 FROM   Capspay.Cl_Client cli1
                                 WHERE  MAX(proj.client_id) = cli1.client_id
                                 ORDER  BY
                                  concat(',', cli1.client_name)
                                 FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS clients,
                 REPLACE((STUFF((SELECT DISTINCT
                                        concat(',', proj1.proj_name)
                                 FROM   Capspay.Cl_Project proj1
                                 WHERE  MAX(pb.project_id) = proj1.project_id
                                 ORDER  BY
                                  concat(',', proj1.proj_name)
                                 FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS projects,
                 STUFF((SELECT DISTINCT
                               concat(',', iinv.invoice_num)
                        FROM   Capspay.Pr_Invoice iinv
                        WHERE  MAX(ig.invoice_group_id) = iinv.invoice_group_id
                               AND iinv.is_deleted = 0
                        ORDER  BY
                         concat(',', iinv.invoice_num)
                        FOR Xml Path ('')), 1, 1, '') AS invoices,
                 STUFF((SELECT DISTINCT
                               concat(',', batch.batch_id)
                        FROM   Capspay.Pa_Batch batch
                        WHERE  MAX(inv.invoice_id) = batch.invoice_id
                               AND batch.is_deleted = 0
                        ORDER  BY
                         concat(',', batch.batch_id)
                        FOR Xml Path ('')), 1, 1, '') AS batches,
                 STUFF((SELECT DISTINCT
                               concat(',', iprod_line.product_line)
                        FROM   Capspay.Ax_Product_Line iprod_line
                        WHERE  MAX(cl.product_line_id) = iprod_line.product_line_id
                        ORDER  BY
                         concat(',', iprod_line.product_line)
                        FOR Xml Path ('')), 1, 1, '') AS productLines,
                 MAX(ig.bank_id) AS bank_id
      INTO       #tmpbatches
      FROM       #tmpkeys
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
      LEFT JOIN  Capspay.Ax_Product_Line prod_line ON cl.product_line_id = prod_line.product_line_id
      WHERE      @P_Aggregate_By = 'Detail'
      GROUP      BY
        ig.invoice_group_id

      --  Final resultset
      --  aggregate keys based on level of detail
      INSERT #tresult
      SELECT     bank.bank_no,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(chk.check_number)
                   ELSE
                     ''
                 END AS check_number,
                 ps.pay_date AS check_date,
                 COUNT(DISTINCT chk.check_number) AS check_count,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(ps.ssn)
                   ELSE
                     ''
                 END AS ssn,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     concat((isnull(concat(MAX(ps.last_name), ', '), '')), isnull(MAX(ps.first_name), ''), (isnull(concat(' ', MAX(ps.middle_initial)), '')))
                   ELSE
                     ''
                 END AS payee,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(#tmpbatches.productlines)
                   ELSE
                     ''
                 END AS product_line,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(#tmpbatches.customernumbers)
                   ELSE
                     ''
                 END AS am_customer_num,
                 SUM(chk.dd_amount) AS dd_amount,
                 SUM(chk.check_amount) AS check_amount,
                 SUM(chk.payment_total) AS payment_total,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(chk.bank_acct)
                   ELSE
                     ''
                 END AS bank_acct,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(chk.bank_route)
                   ELSE
                     ''
                 END AS bank_route,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(chk.bank_name)
                   ELSE
                     ''
                 END AS bank_name,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(chk.acct_type)
                   ELSE
                     ''
                 END AS acct_type,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(chk.payment_type)
                   ELSE
                     ''
                 END AS payment_type,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     MAX(chk.payment_status)
                   ELSE
                     ''
                 END AS payment_status,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     CONVERT(VARCHAR, MAX(chk.check_number))
                   WHEN @P_Aggregate_By = 'SubTotal' THEN
                     isnull(CONVERT(VARCHAR, bank.bank_no), '')
                   ELSE
                     CONVERT(VARCHAR, MAX(chk.check_number))
                 END AS aggregate_by,
                 isnull(@P_Aggregate_By, 'Detail') AS aggregate_by_header,
                 CASE
                   WHEN @P_Aggregate_By = 'Detail' THEN
                     CONVERT(VARCHAR, MAX(chk.check_number))
                   WHEN @P_Aggregate_By = 'SubTotal' THEN
                     isnull(CONVERT(VARCHAR, bank.bank_no), '')
                   ELSE
                     CONVERT(VARCHAR, MAX(chk.check_number))
                 END AS order_by_1,
                 @V_Eor_Name AS eor_name,
                 @V_Logo_Path AS logo_path,
                 @V_Username AS UserName,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @V_Param_Str
                   ELSE
                     ''
                 END AS parameters
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  #tmpbatches ON ig.invoice_group_id = #tmpbatches.invoice_group_id
      INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
      LEFT JOIN  #tmpscrchk chk ON ps.pay_sheet_id = chk.pay_sheet_id
      LEFT JOIN  Capspay.Aa_Bank bank ON COALESCE(ig.bank_id, chk.bank_id) = bank.bank_id
      GROUP      BY
        bank.bank_no,
        ps.pay_date,
        CASE
          WHEN @P_Aggregate_By = 'Detail' THEN
            chk.check_number
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Detail' THEN
            chk.bank_acct
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Detail' THEN
            chk.bank_route
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Detail' THEN
            chk.bank_name
          ELSE
            ''
        END

      SELECT bank_no,
             check_number,
             format(check_date, 'M/d/yy') AS check_date,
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
      FROM   #tresult
      ORDER  BY
        bank_no,
        #tresult.check_date,
        order_by_1,
        check_number,
        payee

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
        DROP TABLE #tmpbatches

      IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
        DROP TABLE #tmpscrchk

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult
  END

Go 
