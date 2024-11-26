SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_payee_wage_breakdown]
    @P_Client_Id VARCHAR(MAX),
    @P_Invoice_Num_From VARCHAR(50),
    @P_Invoice_Num_To VARCHAR(50),
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Union_Local_Id VARCHAR(MAX),
    @P_Rpt_Fmt VARCHAR(50) = 'csv',
    @P_User_Id BIGINT,
    @P_Eor BIGINT
AS

----EXEC [CapsPay].[rp_payee_wage_breakdown] 8289,1001299177,1001299177,'2024-01-03','2024-10-03',null,'csv',1,1

--DECLARE @P_Client_Id VARCHAR(MAX) = 8289,
--        @P_Invoice_Num_From VARCHAR(50) = 1001299177,
--        @P_Invoice_Num_To VARCHAR(50) = 1001299177,
--        @P_Invoice_Date_From DATE = '2024-01-03',
--        @P_Invoice_Date_To DATE = '2024-10-03',
--        @P_Union_Local_Id VARCHAR(MAX),
--        @P_Rpt_Fmt VARCHAR(50) = 'csv',
--        @P_Eor BIGINT = 1,
--        @P_User_Id BIGINT;

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @ParamStr VARCHAR(8000);
    DECLARE @Username VARCHAR(8000);
    DECLARE @Sql NVARCHAR(MAX);

    --INSERT INTO ClientInvoices (Client_Id, Invoice_Date_From, Invoice_Date_To, Rpt_Fmt, User_Id, Eor)
    --VALUES (@P_Client_Id, @P_Invoice_Date_From, @P_Invoice_Date_To, @P_Rpt_Fmt, @P_User_Id, @P_Eor);


    IF (
           ISNULL(@P_Client_Id, '') = ''
           OR ISNULL(@P_Invoice_Date_From, '') = ''
       )
    BEGIN
        RETURN;
    END;

    DECLARE @DateDifference INT;

    SET @DateDifference = DATEDIFF(DAY, @P_Invoice_Date_From, @P_Invoice_Date_To);

    -- Check if the difference exceeds more than an year
    IF @DateDifference > 366
    BEGIN
        THROW 50000, 'The date range should not exceed more than an year', 1;
    END;


    --  -----------------------------------
    --  check for valid parameters
    --  -----------------------------------

    IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
        SET @P_Eor = '1';
    IF @P_Invoice_Num_From = ''
        SET @P_Invoice_Num_From = NULL;
    IF @P_Invoice_Num_To = ''
        SET @P_Invoice_Num_To = NULL;
    IF @P_Invoice_Num_To IS NULL
        SET @P_Invoice_Num_To = @P_Invoice_Num_From;


    ----------------------------------------------------------------------------------------------------
    -- Drop temporary tables if they exist
    DROP TABLE IF EXISTS #tmpKeys;
    DROP TABLE IF EXISTS #tmpTx;
    DROP TABLE IF EXISTS #tmpTxresult;
    DROP TABLE IF EXISTS #tmpExport;
    DROP TABLE IF EXISTS #tmp_client_id;

    ----------------------------------------------------------------------------------------------------

    -- --------------------------------------
    -- Find Clients 
    -- --------------------------------------
    CREATE TABLE #tmp_client_id
    (
        client_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    DROP TABLE IF EXISTS #tmp_union_local_id;
    CREATE TABLE #tmp_union_local_id
    (
        union_local_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_union_local_id Select ' + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

    --  -----------------------------------
    --  Parameter/criteria string
    --  -----------------------------------

    SET @Username =
    (
        SELECT CONCAT(ISNULL((usr.First_Name), ''), ' ', ISNULL((usr.Last_Name), ''))
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
    );

    SET @ParamStr = '';

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(   @ParamStr,
                                  'Client : ',
                        (
                            SELECT STUFF(
                                   (
                                       SELECT DISTINCT
                                              CONCAT(';', cl.Am_Customer_Num)
                                       FROM CapsPay.Cl_Client cl
                                           JOIN #tmp_client_id
                                               ON #tmp_client_id.client_id = cl.Client_Id
                                       ORDER BY CONCAT(';', cl.Am_Customer_Num)
                                       FOR XML PATH('')
                                   ),
                                   1,
                                   1,
                                   ''
                                        ) AS Client_name
                        ),
                                  ';    '
                              );
    END;



    IF @P_Invoice_Date_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr, 'Invoice Date: ', FORMAT(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'));

        IF @P_Invoice_Date_To IS NOT NULL
           AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', FORMAT(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ',');
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ',');
    END;


    IF @P_Invoice_Num_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr, 'Invoice Date: ', CONVERT(VARCHAR, @P_Invoice_Num_From));

        IF @P_Invoice_Num_To IS NOT NULL
           AND @P_Invoice_Num_To != @P_Invoice_Num_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', CONVERT(VARCHAR, @P_Invoice_Num_To));
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ',');
    END;


    DROP TABLE IF EXISTS #tmpbilling;
    CREATE TABLE #tmpbilling
    (
        idtimecard_header BIGINT,
        idunionlocal BIGINT,
        invoiceDate DATE,
        payDate DATE,
        checkNumber [INT] NULL,
        billing_state VARCHAR(1000),
        tax_fica DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_medi DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_fui DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_sui DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_sdi DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_other DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_wcomp DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_phw DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_pension DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_vac DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_adv DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_other DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_handling DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL
    );

    DROP TABLE IF EXISTS #tmpkeys;
    CREATE TABLE #tmpkeys
    (
        idclient BIGINT,
        project_id BIGINT,
        idinvoice BIGINT,
        idbatch BIGINT,
        idclient_prod_job_num BIGINT,
        idtimecard_header BIGINT,
        idunionlocal BIGINT,
        min_work_date DATE,
        max_work_date DATE,
        invoiceDate DATE,
        payDate DATE,
        checkNumber [INT] NULL,
        pay_sheet_id BIGINT,
        project_name VARCHAR(1000),
        payee VARCHAR(255),
        ideor_loan_out_corp BIGINT,
        Pay_Type_Id INT,
        residentState VARCHAR(20)
    );

    DROP TABLE IF EXISTS #tmp_keys_ps;
    CREATE TABLE #tmp_keys_ps
    (
        pay_sheet_id BIGINT
    );

    CREATE INDEX ix_tmpKeys_idInvoice ON #tmpkeys (idinvoice);

    --  -----------------------------------
    --  Grab all the keys
    --  -----------------------------------

    DROP TABLE IF EXISTS #tmp_consolidated;
    SELECT DISTINCT
           cl.Client_Id AS idclient,
           proj.Project_Id,
           inv.Invoice_Id AS idInvoice,
           pb.Batch_Id AS idbatch,
           tch.Timecard_Header_Id AS idtimecard_header,
           tch.Union_Local_Id AS idunionlocal,
           pb.Client_Prod_Job_Num_Id AS batch_Client_Prod_Job_Num_Id,
           proj.Client_Prod_Job_Num_Id AS project_Client_Prod_Job_Num_Id,
           ig.Pay_Date AS invoiceDate,
           ps.Pay_Date AS payDate,
           ps.Check_Number AS checkNumber,
           ps.Pay_Sheet_Id,
           proj.Proj_Name AS project_name,
           CONCAT(
                     ISNULL(CONCAT(ps.Last_Name, ', '), ''),
                     ISNULL(ps.First_Name, ''),
                     ISNULL(CONCAT(' ', ps.Middle_Initial), '')
                 ) AS payee,
           ps.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp,
           eor_emp_addr.State AS residentState
    INTO #tmp_consolidated
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON pb.Batch_Id = tch.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr
            ON ps.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
               AND eor_emp_addr.Is_Deleted = 0
    WHERE ig.Eor_Id = ISNULL(@P_Eor, ig.Eor_Id)
          AND inv.Is_Deleted = 0
          AND pb.Is_Deleted = 0
          AND ig.Is_Deleted = 0
          AND
          (
              @P_Union_Local_Id IS NULL
              OR (tcg.Union_Local_Id IN
                  (
                      SELECT union_local_id FROM #tmp_union_local_id
                  )
                 )
          )
          AND
          (
              @P_Client_Id IS NULL
              OR cl.Client_Id IN
                 (
                     SELECT client_id FROM #tmp_client_id
                 )
          )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
          )
          AND
          (
              @P_Invoice_Date_From IS NULL
              OR ig.Pay_Date
          BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
          )
          AND
          (
              ig.Is_Sent_To_Accounting = 1
              OR
              (
                  @P_Invoice_Num_From IS NOT NULL
                  AND @P_Invoice_Num_From = @P_Invoice_Num_To
              )
          );


    INSERT #tmpkeys
    (
        idclient,
        project_id,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
        min_work_date,
        max_work_date,
        invoiceDate,
        payDate,
        checkNumber,
        pay_sheet_id,
        project_name,
        payee,
        ideor_loan_out_corp,
        --   Pay_Type_Id,
        residentState
    )
    SELECT tmp.idclient,
           tmp.Project_Id,
           tmp.idInvoice,
           tmp.idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           MIN(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tcg.Work_Start_Date)) AS min_work_date,
           MAX(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tcg.Work_End_Date)) AS max_work_date,
           tmp.invoiceDate,
           tmp.payDate,
           tmp.checkNumber,
           tmp.Pay_Sheet_Id,
           tmp.project_name,
           tmp.payee,
           tmp.ideor_loan_out_corp,
           --     tcg.Pay_Type_Id,
           tmp.residentState
    FROM #tmp_consolidated tmp
        INNER JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tmp.idtimecard_header = tcg.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tmp.idtimecard_header = tcha.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(
                           tcg.Client_Prod_Job_Num_Id,
                           tmp.batch_Client_Prod_Job_Num_Id,
                           tmp.project_Client_Prod_Job_Num_Id,
                           0
                       ) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE tcg.Is_Deleted = 0
    GROUP BY tmp.idclient,
             tmp.Project_Id,
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal,
             tmp.invoiceDate,
             tmp.payDate,
             tmp.checkNumber,
             tmp.Pay_Sheet_Id,
             tmp.project_name,
             tmp.payee,
             tmp.ideor_loan_out_corp,
             -- tcg.Pay_Type_Id,
             tmp.residentState;




    --Expenses
    INSERT #tmpkeys
    (
        idclient,
        project_id,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
        min_work_date,
        max_work_date,
        invoiceDate,
        payDate,
        checkNumber,
        pay_sheet_id,
        project_name,
        payee,
        ideor_loan_out_corp,
        -- Pay_Type_Id,
        residentState
    )
    SELECT tmp.idclient,
           tmp.Project_Id,
           tmp.idInvoice,
           tmp.idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           MIN(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tce.Expense_Date)) AS min_work_date,
           MAX(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tce.Expense_Date)) AS max_work_date,
           tmp.invoiceDate,
           tmp.payDate,
           tmp.checkNumber,
           tmp.Pay_Sheet_Id,
           tmp.project_name,
           tmp.payee,
           tmp.ideor_loan_out_corp,
           --  tce.Pay_Type_Id,
           tmp.residentState
    FROM #tmp_consolidated tmp
        INNER JOIN CapsPay.Tc_Expense tce
            ON tmp.idtimecard_header = tce.Timecard_Header_Id
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tmp.idtimecard_header = tcha.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(
                           tce.Client_Prod_Job_Num_Id,
                           tmp.batch_Client_Prod_Job_Num_Id,
                           tmp.project_Client_Prod_Job_Num_Id,
                           0
                       ) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE tce.Is_Deleted = 0
    GROUP BY tmp.idclient,
             tmp.Project_Id,
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal,
             tmp.invoiceDate,
             tmp.payDate,
             tmp.checkNumber,
             tmp.Pay_Sheet_Id,
             tmp.project_name,
             tmp.payee,
             tmp.ideor_loan_out_corp,
             --tce.Pay_Type_Id,
             tmp.residentState;




    --Other Pay

    INSERT #tmpkeys
    (
        idclient,
        project_id,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
        min_work_date,
        max_work_date,
        invoiceDate,
        payDate,
        checkNumber,
        pay_sheet_id,
        project_name,
        payee,
        ideor_loan_out_corp,
        --  Pay_Type_Id,
        residentState
    )
    SELECT tmp.idclient,
           tmp.Project_Id,
           tmp.idInvoice,
           tmp.idbatch,
           '' AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           MIN(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tco.Other_Pay_Date)) AS min_work_date,
           MAX(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tco.Other_Pay_Date)) AS max_work_date,
           tmp.invoiceDate,
           tmp.payDate,
           tmp.checkNumber,
           tmp.Pay_Sheet_Id,
           tmp.project_name,
           tmp.payee,
           tmp.ideor_loan_out_corp,
           -- tco.Pay_Type_Id,
           tmp.residentState
    FROM #tmp_consolidated tmp
        INNER JOIN CapsPay.Tc_Other_Pay tco
            ON tmp.idtimecard_header = tco.Timecard_Header_Id
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tmp.idtimecard_header = tcha.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(tmp.batch_Client_Prod_Job_Num_Id, tmp.project_Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE tco.Is_Deleted = 0
    GROUP BY tmp.idclient,
             tmp.Project_Id,
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal,
             tmp.invoiceDate,
             tmp.payDate,
             tmp.checkNumber,
             tmp.Pay_Sheet_Id,
             tmp.project_name,
             tmp.payee,
             tmp.ideor_loan_out_corp,
             -- tco.Pay_Type_Id,
             tmp.residentState;


    --fee only batches

    INSERT #tmpkeys
    (
        idclient,
        project_id,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
        min_work_date,
        max_work_date,
        invoiceDate,
        payDate,
        checkNumber,
        pay_sheet_id,
        project_name,
        payee,
        ideor_loan_out_corp,
        -- Pay_Type_Id,
        residentState
    )
    SELECT cl.Client_Id AS idclient,
           proj.Project_Id,
           inv.Invoice_Id AS idInvoice,
           pb.Batch_Id AS idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           NULL AS idtimecard_header,
           NULL AS idunionlocal,
           NULL AS min_work_date,
           NULL AS max_work_date,
           NULL AS invoiceDate,
           NULL AS payDate,
           NULL AS checkNumber,
           NULL AS pay_sheet_id,
           proj.Proj_Name AS project_name,
           NULL AS payee,
           NULL AS ideor_loan_out_corp,
           --  NULL AS Pay_Type_Id,
           NULL AS residentState
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(pb.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE (
              ig.Eor_Id = ISNULL(@P_Eor, ig.Eor_Id)
              AND
              (
                  @P_Client_Id IS NULL
                  OR (cl.Client_Id IN
                      (
                          SELECT * FROM #tmp_client_id
                      )
                     )
              )
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR
                  (
                      ig.Pay_Date >= @P_Invoice_Date_From
                      AND ig.Pay_Date <= @P_Invoice_Date_To
                  )
              )
              AND ig.Is_Deleted = 0
              AND
              (
                  @P_Invoice_Num_From IS NULL
                  OR inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
              )
              AND
              (
                  ig.Is_Sent_To_Accounting = 1
                  OR
                  (
                      @P_Invoice_Num_From IS NOT NULL
                      AND @P_Invoice_Num_From = @P_Invoice_Num_To
                  )
              )
              AND tch.Timecard_Header_Id IS NULL
          );


    UPDATE tk
    SET tk.payee = CONCAT(tk.payee, '*', '')
    FROM #tmpkeys tk
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tk.pay_sheet_id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON ps.Eor_Employee_Id = emp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Payment pay
            ON pay.Eor_Employee_Id = emp.Eor_Employee_Id
               AND pay.Is_Deleted = 0
    WHERE ISNULL(emp.Is_Direct_Deposit, 0) = 1
          AND ISNULL(pay.Is_Paperless_Check_Stub, 0) = 1;



    -- -------------------------------------
    --  gross wages (excl misc)
    -- -------------------------------------



    DROP TABLE IF EXISTS #tmpgross;



    SELECT idinvoice,
           idtimecard_header,
           idclient_prod_job_num,
           idunionlocal,
           min_work_date,
           max_work_date,
           invoiceDate,
           payDate,
           checkNumber,
           tmp.pay_sheet_id,
           project_name,
           project_id,
           --  Pay_Type_Id,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(is_corp, 0) = 0
                                   AND ISNULL(Is_Taxable, 1) = 1
                                   AND NOT (
                                               ISNULL(Is_Holiday, 0) = 1
                                               OR ISNULL(Is_Vacation, 0) = 1
                                           ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS taxable_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(is_corp, 0) = 0
                                   AND ISNULL(Is_Taxable, 1) = 1
                                   AND ISNULL(tmp.Is_Expense, 1) = 1
                                   AND NOT (
                                               ISNULL(Is_Holiday, 0) = 1
                                               OR ISNULL(Is_Vacation, 0) = 1
                                           ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS taxable_reimbursements_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(Is_Taxable, 1) = 0
                                   AND NOT (
                                               ISNULL(Is_Holiday, 0) = 1
                                               OR ISNULL(Is_Vacation, 0) = 1
                                           ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS nontaxable_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(is_corp, 0) = 1
                                   AND ISNULL(Is_Taxable, 1) = 1
                                   AND NOT (
                                               ISNULL(Is_Holiday, 0) = 1
                                               OR ISNULL(Is_Vacation, 0) = 1
                                           ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS corp_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(Is_Holiday, 0) = 1
                                   OR ISNULL(Is_Vacation, 0) = 1 THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS vac_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN NOT (
                                           ISNULL(Is_Holiday, 0) = 1
                                           OR ISNULL(Is_Vacation, 0) = 1
                                       ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS total_gross,
           actual_work_hours
    INTO #tmpgross
    FROM
    (
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               COALESCE(tcg.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               #tmpkeys.invoiceDate,
               #tmpkeys.payDate,
               #tmpkeys.checkNumber,
               #tmpkeys.pay_sheet_id,
               #tmpkeys.project_name,
               #tmpkeys.project_id,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tcg.Pay_Type_Id,
               pt.Is_Holiday,
               pt.Is_Vacation,
               pt.Is_Taxable,
               pt.Is_Expense,
               SUM(tcg.G_Gross) pay_amount,
               SUM(   CASE
                          WHEN ISNULL(Is_Actual_Work, 0) != 0 THEN
                              Actual_Work_Hours
                          ELSE
                              CASE
                                  WHEN Rate_Units = 'H' THEN
                                      ISNULL(tcg.G_Hours, 0)
                                  ELSE
                                      0
                              END
                      END
                  ) AS actual_work_hours
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON #tmpkeys.idtimecard_header = tch.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON #tmpkeys.idtimecard_header = tcg.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = COALESCE(
                                                                               tcg.Client_Prod_Job_Num_Id,
                                                                               pb.Client_Prod_Job_Num_Id,
                                                                               proj.Client_Prod_Job_Num_Id,
                                                                               0
                                                                           )
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tch.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Pay_Type pt
                ON tcg.Pay_Type_Id = pt.Pay_Type_Id
                   AND pt.Is_Deleted = 0
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 COALESCE(tcg.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 #tmpkeys.invoiceDate,
                 #tmpkeys.payDate,
                 #tmpkeys.checkNumber,
                 #tmpkeys.pay_sheet_id,
                 #tmpkeys.project_name,
                 #tmpkeys.project_id,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 --#tmpkeys.Pay_Type_Id,
                 tcg.Pay_Type_Id,
                 pt.Is_Holiday,
                 pt.Is_Vacation,
                 pt.Is_Taxable,
                 pt.Is_Expense
        UNION ALL
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               ISNULL(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               #tmpkeys.invoiceDate,
               #tmpkeys.payDate,
               #tmpkeys.checkNumber,
               #tmpkeys.pay_sheet_id,
               #tmpkeys.project_name,
               project_id,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tce.Pay_Type_Id,
               tce.Is_Holiday,
               tce.Is_Vacation,
               tce.Is_Taxable,
               tce.Is_Expense,
               SUM(tce.Expense_Amount) pay_amount,
               0 AS actual_work_hours
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON #tmpkeys.idtimecard_header = tch.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Expense tce
                ON #tmpkeys.idtimecard_header = tce.Timecard_Header_Id
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(tce.Client_Prod_Job_Num_Id, 0)
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tch.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 ISNULL(#tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 #tmpkeys.invoiceDate,
                 #tmpkeys.payDate,
                 #tmpkeys.checkNumber,
                 #tmpkeys.pay_sheet_id,
                 #tmpkeys.project_name,
                 project_id,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 tce.Pay_Type_Id,
                 tce.Is_Holiday,
                 tce.Is_Vacation,
                 tce.Is_Taxable,
                 tce.Is_Expense
        UNION ALL
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               ISNULL(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               #tmpkeys.invoiceDate,
               #tmpkeys.payDate,
               #tmpkeys.checkNumber,
               #tmpkeys.pay_sheet_id,
               #tmpkeys.project_name,
               project_id,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tco.Pay_Type_Id,
               tco.Is_Holiday,
               tco.Is_Vacation,
               tco.Is_Taxable,
               tco.Is_Expense,
               SUM(tco.Other_Pay_Total_Gross) pay_amount,
               0 AS actual_work_hours
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON #tmpkeys.idtimecard_header = tch.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Other_Pay tco
                ON #tmpkeys.idtimecard_header = tco.Timecard_Header_Id
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(tch.Client_Prod_Job_Num_Id, 0)
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tch.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 ISNULL(#tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 #tmpkeys.invoiceDate,
                 #tmpkeys.payDate,
                 #tmpkeys.checkNumber,
                 #tmpkeys.pay_sheet_id,
                 #tmpkeys.project_name,
                 project_id,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 tco.Pay_Type_Id,
                 tco.Is_Holiday,
                 tco.Is_Vacation,
                 tco.Is_Taxable,
                 tco.Is_Expense
    ) tmp
    GROUP BY idinvoice,
             idtimecard_header,
             idclient_prod_job_num,
             idunionlocal,
             min_work_date,
             max_work_date,
             tmp.invoiceDate,
             tmp.payDate,
             tmp.checkNumber,
             tmp.pay_sheet_id,
             project_name,
             project_id,
             Pay_Type_Id,
             tmp.actual_work_hours;




    ---- -------------------------------------
    --  --  Taxes
    --  -- -------------------------------------

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,
        billing_state,
        tax_fica,
        tax_medi,
        tax_fui,
        tax_sui,
        tax_sdi,
        tax_other,
        fee_wcomp,
        fee_phw,
        fee_pension,
        fee_vac,
        fee_adv,
        fee_other,
        fee_handling
    )
    SELECT #tmpkeys.idtimecard_header,
           #tmpkeys.idunionlocal,
           CASE
               WHEN taxes.Tk_Work_State != '' THEN
                   taxes.Tk_Work_State
               ELSE
           (CASE
                WHEN taxes.Work_State != '' THEN
                    taxes.Work_State
                ELSE
                    taxes.State
            END
           )
           END AS billing_state,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'FICA' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_FICA,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'MED' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_MED,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'FUI' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_FUI,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'SUI' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_SUI,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'SDI' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_SDI,
           SUM(   CASE
                      WHEN NOT (ISNULL(taxType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI', 'SDI' )) THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_OTHER,
           0 AS fee_wcomp,
           0 AS fee_phw,
           0 AS fee_pension,
           0 AS fee_vac,
           0 AS fee_adv,
           0 AS fee_other,
           0 AS fee_handling
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Tax taxes
            ON #tmpkeys.idtimecard_header = taxes.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = ISNULL(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND taxes.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Type taxType
            ON taxes.Tax_Type_Id = taxType.Tax_Type_Id
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             #tmpkeys.Pay_Type_Id,
             #tmpkeys.min_work_date,
             #tmpkeys.max_work_date,
             CASE
                 WHEN taxes.Tk_Work_State != '' THEN
                     taxes.Tk_Work_State
                 ELSE
             (CASE
                  WHEN taxes.Work_State != '' THEN
                      taxes.Work_State
                  ELSE
                      taxes.State
              END
             )
             END;





    -- -------------------------------------
    --  W/C
    -- -------------------------------------   

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,
        billing_state,
        fee_wcomp
    )
    SELECT #tmpkeys.idtimecard_header,
           #tmpkeys.idunionlocal,
           CASE
               WHEN wc.Tk_Work_State != '' THEN
                   wc.Tk_Work_State
               ELSE
           (CASE
                WHEN wc.Work_State != '' THEN
                    wc.Work_State
                ELSE
                    wc.State
            END
           )
           END AS billing_state,
           SUM(ISNULL(wc.Amount, 0)) AS fee_wcomp
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
            ON #tmpkeys.idtimecard_header = wc.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = ISNULL(wc.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND wc.Is_Deleted = 0
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(wc.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             CASE
                 WHEN wc.Tk_Work_State != '' THEN
                     wc.Tk_Work_State
                 ELSE
             (CASE
                  WHEN wc.Work_State != '' THEN
                      wc.Work_State
                  ELSE
                      wc.State
              END
             )
             END;






    -- -------------------------------------
    --  Misc & Adv: billable deductions
    -- -------------------------------------

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,
        billing_state,
        fee_adv
    )
    SELECT #tmpkeys.idtimecard_header,
           #tmpkeys.idunionlocal AS idUnionLocal,
           CASE
               WHEN ded.Tk_Work_State != '' THEN
                   ded.Tk_Work_State
               ELSE
           (CASE
                WHEN ded.Work_State != '' THEN
                    ded.Work_State
                ELSE
                    ded.State
            END
           )
           END AS billing_state,
           SUM(ISNULL(ded.Amount, 0)) AS fee_adv
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded
            ON #tmpkeys.idtimecard_header = ded.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = ISNULL(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND ded.Is_Deleted = 0
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             CASE
                 WHEN ded.Tk_Work_State != '' THEN
                     ded.Tk_Work_State
                 ELSE
             (CASE
                  WHEN ded.Work_State != '' THEN
                      ded.Work_State
                  ELSE
                      ded.State
              END
             )
             END;


    -- -------------------------------------
    --  Handling Fees
    -- -------------------------------------

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,
        billing_state,
        tax_fica,
        tax_medi,
        tax_fui,
        tax_sui,
        tax_sdi,
        tax_other,
        fee_wcomp,
        fee_phw,
        fee_pension,
        fee_vac,
        fee_adv,
        fee_other,
        fee_handling
    )
    SELECT #tmpkeys.idtimecard_header,
           #tmpkeys.idunionlocal,
           CASE
               WHEN fee.Tk_Work_State != '' THEN
                   fee.Tk_Work_State
               ELSE
           (CASE
                WHEN fee.Work_State != '' THEN
                    fee.Work_State
                ELSE
                    fee.State
            END
           )
           END AS billing_state,
           0 AS tax_FICA,
           0 AS tax_MEDI,
           0 AS tax_FUI,
           0 AS tax_SUI,
           0 AS tax_SDI,
           0 AS tax_other,
           0 AS fee_wcomp,
           0 AS fee_phw,
           0 AS fee_pension,
           0 AS fee_vac,
           0 AS fee_adv,
           SUM(   CASE
                      WHEN NOT (ISNULL(OHType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI', 'WC', 'PW',
                                                                           'VAC', 'HAND', 'SDI'
                                                                         )
                               ) THEN
                          ISNULL(fee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_other,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'HAND' THEN
                          ISNULL(fee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_handling
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fee
            ON #tmpkeys.idtimecard_header = fee.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND fee.Is_Deleted = 0
        INNER JOIN CapsPay.Cf_Fee_Type feeType
            ON fee.Fee_Type_Id = feeType.Fee_Type_Id
        INNER JOIN CapsPay.Cc_Overhead_Type OHType
            ON feeType.Overhead_Type_Id = OHType.Overhead_Type_Id
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             CASE
                 WHEN fee.Tk_Work_State != '' THEN
                     fee.Tk_Work_State
                 ELSE
             (CASE
                  WHEN fee.Work_State != '' THEN
                      fee.Work_State
                  ELSE
                      fee.State
              END
             )
             END;


    -- -------------------------------------
    --  Union Fringes
    -- -------------------------------------

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,
        billing_state,
        fee_phw,
        fee_pension,
        fee_vac
    )
    SELECT #tmpkeys.idtimecard_header,
           #tmpkeys.idunionlocal,
           loc.Loc_State,
           ISNULL(SUM(   CASE
                             WHEN fty.Fringe_Sub_Type = 'CSATF'
                                  OR fty.Fringe_Sub_Type LIKE '%IAP%'
                                  OR fty.Fringe_Sub_Type LIKE '%AHP%'
                                  OR fty.Fringe_Sub_Type LIKE '%RHP%' THEN
                                 tcf.Fringe_Amount
                             ELSE
                                 0
                         END
                     ),
                  0
                 ) fee_phw,
           ISNULL(SUM(   CASE
                             WHEN fty.Fringe_Sub_Type <> 'CSATF'
                                  AND fty.Fringe_Sub_Type NOT LIKE '%IAP%'
                                  AND fty.Fringe_Sub_Type NOT LIKE '%AHP%'
                                  AND fty.Fringe_Sub_Type NOT LIKE '%RHP%' THEN
                                 tcf.Fringe_Amount
                             ELSE
                                 0
                         END
                     ),
                  0
                 ) fee_pension,
           0 AS fee_vac
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Day tcDay
            ON #tmpkeys.idtimecard_header = tcDay.Timecard_Header_Id
        INNER JOIN CapsPay.Tc_Fringe tcf
            ON tcDay.Timecard_Header_Id = tcf.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = COALESCE(tcf.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND tcf.Timecard_Day_Id = tcDay.Timecard_Day_Id
               AND tcf.Is_Deleted = 0
        INNER JOIN CapsPay.Fr_Fringe_Line frLine
            ON tcf.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
               AND frLine.Is_Bill_To_Client = 1
               AND frLine.Is_Info_Only = 0
        INNER JOIN CapsPay.Fr_Fringe_Type fty
            ON frLine.Fr_Fringe_Type_Id = fty.Fr_Fringe_Type_Id
        INNER JOIN CapsPay.Tc_Timecard_Header tcHed
            ON #tmpkeys.idtimecard_header = tcHed.Timecard_Header_Id
               AND tcHed.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON ISNULL(tcDay.Location_Id, tcHed.Location_Id) = loc.Location_Id
               AND loc.Is_Deleted = 0
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(tcf.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             loc.Loc_State;

    -- -------------------------------------
    --  Batch Fees
    -- -------------------------------------


    DROP TABLE IF EXISTS #tmpkeysbatch;
    SELECT DISTINCT
           idbatch
    INTO #tmpkeysbatch
    FROM #tmpkeys;

    DROP TABLE IF EXISTS #tmpbatchfees;
    SELECT proj.Client_Id AS idclient,
           pb.Invoice_Id AS idinvoice,
           inv.Invoice_Num,
           feeType.Fee_Type AS fee_type,
           feeType.Description AS fee_description,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'FICA' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_FICA,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'MED' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_MEDI,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'FUI' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_FUI,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'SUI' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_SUI,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'SDI' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_SDI,
           0 AS tax_other,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'WC' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_wcomp,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'PW' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_phw,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'PEN' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_pension,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'VAC' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_vac,
           0 AS fee_adv,
           SUM(   CASE
                      WHEN NOT (ISNULL(OHType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI', 'WC', 'PW',
                                                                           'VAC', 'HAND', 'SDI', 'PEN'
                                                                         )
                               ) THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_other,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'HAND' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_handling
    INTO #tmpbatchfees
    FROM #tmpkeysbatch
        INNER JOIN CapsPay.Pa_Batch pb
            ON #tmpkeysbatch.idbatch = pb.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON pb.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Pa_Batch_Billing batchfee
            ON pb.Batch_Id = batchfee.Batch_Id
               AND batchfee.Is_Deleted = 0
        INNER JOIN CapsPay.Cf_Fee_Type feeType
            ON batchfee.Fee_Type_Id = feeType.Fee_Type_Id
        INNER JOIN CapsPay.Cc_Overhead_Type OHType
            ON feeType.Overhead_Type_Id = OHType.Overhead_Type_Id
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(pb.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    GROUP BY proj.Client_Id,
             pb.Invoice_Id,
             feeType.Fee_Type,
             feeType.Description,
             inv.Invoice_Num;




    DROP TABLE IF EXISTS #fragg;

    SELECT cl.Client_Id,
           CASE
               WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                   clAddr.Production_Company
               ELSE
                   cl.Client_Name
           END AS Client_Name,
           ISNULL(cl.Am_Customer_Num, '') AS am_customer_num,
           CAST(inv.Invoice_Num AS VARCHAR(20)) AS Invoice_Num,
           '' AS Proj_Name,
           CapsPay.fn_group_concat_invoices(MAX(ig.Invoice_Group_Id)) AS invoice_numbers,
           CapsPay.fn_group_concat_batches(MAX(ig.Invoice_Group_Id)) AS batches,
           MIN(#tmpkeys.min_work_date) AS min_work_date,
           MAX(#tmpkeys.max_work_date) AS max_work_date,
           #tmpkeys.invoiceDate,
           #tmpkeys.payDate,
           #tmpkeys.checkNumber,
           pay_sheet_id,
           --Pt.[Description],
           project_name,
           #tmpkeys.project_id,
           proj.Job_Number,
           payee,
           residentState
    INTO #fragg
    FROM #tmpkeys
        INNER JOIN CapsPay.Pa_Batch pb
            ON #tmpkeys.idbatch = pb.Batch_Id
               AND pb.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Invoice inv
            ON pb.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Invoice_Group ig
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
        LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr
            ON cl.Client_Id = clAddr.Client_Id
               AND clAddr.Addr_Type = 'P'
               AND clAddr.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON #tmpkeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    GROUP BY cl.Client_Id,
             CASE
                 WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                     clAddr.Production_Company
                 ELSE
                     cl.Client_Name
             END,
             ISNULL(cl.Am_Customer_Num, ''),
             CAST(inv.Invoice_Num AS VARCHAR(20)),
             invoiceDate,
             payDate,
             checkNumber,
             pay_sheet_id,
             --Pt.[Description],
             project_name,
             #tmpkeys.project_id,
             proj.Job_Number,
             payee,
             residentState
    ORDER BY CAST(inv.Invoice_Num AS VARCHAR(20));



    DROP TABLE IF EXISTS #temp_1;

    SELECT billing.idtimecard_header,
           billing.idunionlocal,
           NULL AS billing_states,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fica, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_medi, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fui, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_sui, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_sdi, 0))) AS tax_SDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_pension, 0))) AS fee_pension,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0))) AS fee_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS tax_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling
    INTO #temp_1
    FROM #tmpbilling billing
    GROUP BY billing.idtimecard_header,
             billing.idunionlocal;





    DROP TABLE IF EXISTS #temp_2;

    SELECT pcGross.idtimecard_header,
           pcGross.idinvoice,
           pcGross.idunionlocal,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_reimbursements_gross, 0))) AS taxablereimbursements_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.vac_gross, 0))) AS vac_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross
    INTO #temp_2
    FROM #tmpgross pcGross
    GROUP BY pcGross.idtimecard_header,
             pcGross.idinvoice,
             pcGross.idunionlocal;




    DROP TABLE IF EXISTS #temp_3;


    SELECT billing.idinvoice,
           billing.fee_description,
           billing.Invoice_Num,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SDI, 0))) AS tax_SDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_pension, 0))) AS fee_pension,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0))) AS fee_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS tax_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling
    INTO #temp_3
    FROM #tmpbatchfees billing
    GROUP BY billing.idinvoice,
             billing.fee_description,
             billing.Invoice_Num;


    DROP TABLE IF EXISTS #tmpinvoice;
    SELECT idinvoice,
           MIN(min_work_date) AS inv_min_work_date,
           MAX(max_work_date) AS inv_max_work_date
    INTO #tmpinvoice
    FROM #tmpgross
    GROUP BY idinvoice;


    --  ------------------
    --  output table
    --  ------------------

    DROP TABLE IF EXISTS #tresult;
    CREATE TABLE #tresult
    (
        [Invoice_Num] VARCHAR(50),
        [process_center_name] VARCHAR(50),
        [Addr_Line_1] VARCHAR(50),
        [Addr_Line_2] VARCHAR(50),
        [Addr_City] VARCHAR(50),
        [Addr_State] VARCHAR(50),
        [Addr_Zip] VARCHAR(50),
        [Addr_Country] VARCHAR(50),
        [phone] VARCHAR(50),
        residentState VARCHAR(20),
        [Client_Id] BIGINT,
        [project_Id] BIGINT,
        [am_customer_num] VARCHAR(50),
        [Job_Number] VARCHAR(50),
        [Client_Name] VARCHAR(100),
        [batches] VARCHAR(3000),
        [idInvoice_group] BIGINT,
        min_work_date DATE,
        max_work_date DATE,
        payee VARCHAR(150),
        corp_name VARCHAR(150),
        corp_number VARCHAR(20),
        [invoiceDate] DATE,
        [pay_date] DATE,
        [checkNumber] [INT] NULL,
        pay_sheet_id BIGINT,
        --     pay_type_description VARCHAR(50),
        project_name VARCHAR(1000),
        [net_check ] DECIMAL(20, 2),
        [invoice_numbers] VARCHAR(3000),
        [taxable_gross] DECIMAL(18, 2),
        [nontaxable_gross] DECIMAL(18, 2),
        [taxablereimbursements_gross] DECIMAL(18, 2),
        [corp_gross] DECIMAL(18, 2),
        [total_gross] DECIMAL(18, 2),
        [tax_FICA] DECIMAL(18, 2),
        [tax_MEDI] DECIMAL(18, 2),
        [tax_FUI] DECIMAL(18, 2),
        [tax_SUI] DECIMAL(18, 2),
        [tax_SDI] DECIMAL(18, 2),
        [fee_wcomp] DECIMAL(18, 2),
        [fee_phw] DECIMAL(18, 2),
        [fee_pension] DECIMAL(18, 2),
        [fee_vac] DECIMAL(18, 2),
        [fee_adv] DECIMAL(18, 2),
        [fee_other] DECIMAL(18, 2),
        [tax_other] DECIMAL(18, 2),
        [fee_handling] DECIMAL(18, 2),
        [UserName] VARCHAR(150),
        [order_by_1] VARCHAR(150),
        [eor_name] VARCHAR(150),
        [logo_path] VARCHAR(8000)
    );

    INSERT #tmp_keys_ps
    SELECT DISTINCT
           pay_sheet_id
    FROM #tmpkeys;

    INSERT #tresult
    SELECT #fragg.Invoice_Num,
           MAX(office.Process_Center_Name) AS process_center_name,
           MAX(ISNULL(CONVERT(VARCHAR, office.Addr_Line_1), '')) AS Addr_Line_1,
           MAX(ISNULL(CONVERT(VARCHAR, office.Addr_Line_2), '')) AS Addr_Line_2,
           MAX(ISNULL(office.Addr_City, '')) AS Addr_City,
           MAX(ISNULL(office.Addr_State, '')) AS Addr_State,
           MAX(ISNULL(office.Addr_Zip, '')) AS Addr_Zip,
           MAX(ISNULL(office.Addr_Country, '')) AS Addr_Country,
           MAX(ISNULL(CONVERT(VARCHAR, office.Phone), '')) AS phone,
           MAX(ISNULL(#fragg.residentState, '')) AS residentState,
           #fragg.Client_Id,
           #fragg.project_id,
           #fragg.am_customer_num,
           #fragg.Job_Number,
           #fragg.Client_Name,
           #fragg.batches,
           MIN(ig.Invoice_Group_Id) AS idInvoice_group,
           MIN(#fragg.min_work_date) AS min_work_date,
           MAX(#fragg.max_work_date) AS max_work_date,
           #tmpkeys.payee,
           loan_out.Corp_Name,
           loan_out.Fed_Id AS corp_number,
           #fragg.invoiceDate,
           #fragg.payDate AS pay_date,
           #fragg.checkNumber,
           #fragg.pay_sheet_id,
           -- #fragg.Description,
           #fragg.project_name,
           ISNULL(pp.amount, 0) AS net_check,
           MAX(#fragg.invoice_numbers) AS invoice_numbers,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxablereimbursements_gross, 0))) AS taxablereimbursements_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SDI, 0))) AS tax_SDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_pension, 0))) AS fee_pension,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.vac_gross, 0)))
           + SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0))) AS fee_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS tax_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling,
           MAX(@Username) AS UserName,
           #fragg.Invoice_Num AS order_by_1,
           MAX(eor.Corp_Name) AS eor_name,
           CASE
               WHEN MAX(eor.Logo_Path) IS NULL
                    OR MAX(eor.Logo_Path) = '' THEN
                   ''
               ELSE
                   MAX(eor.Logo_Path)
           END AS logo_path
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON #tmpkeys.idtimecard_header = tch.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON tch.Batch_Id = pb.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON pb.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client cli
            ON proj.Client_Id = cli.Client_Id
        INNER JOIN CapsPay.Ax_Office office
            ON ISNULL(ig.Invoice_Office_Id, pb.Invoice_Office_Id) = office.Office_Id
        INNER JOIN CapsPay.Aa_Eor eor
            ON ig.Eor_Id = eor.Eor_Id
        --INNER JOIN CapsPay.Pr_Pay_Type Pt
        --    ON #tmpkeys.Pay_Type_Id = Pt.Pay_Type_Id
        --       AND Pt.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON #tmpkeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
        LEFT JOIN CapsPay.Ax_Union_Local un
            ON #tmpkeys.idunionlocal = un.Union_Local_Id
               AND un.Is_Deleted = 0
        LEFT JOIN #temp_1 billing
            ON #tmpkeys.idtimecard_header = billing.idtimecard_header
               AND ISNULL(#tmpkeys.idunionlocal, 0) = ISNULL(billing.idunionlocal, 0)
        LEFT JOIN #temp_2 pcGross
            ON #tmpkeys.idtimecard_header = pcGross.idtimecard_header
               AND ISNULL(#tmpkeys.idunionlocal, 0) = ISNULL(pcGross.idunionlocal, 0)
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out
            ON #tmpkeys.ideor_loan_out_corp = loan_out.Eor_Loan_Out_Corp_Id
        INNER JOIN #tmpinvoice
            ON inv.Invoice_Id = #tmpinvoice.idinvoice
        LEFT JOIN #fragg
            ON proj.Client_Id = #fragg.Client_Id
               AND CAST(inv.Invoice_Num AS VARCHAR(20)) = #fragg.Invoice_Num
        LEFT JOIN
        (
            SELECT ps.pay_sheet_id,
                   SUM(pp.Amount) AS amount
            FROM #tmp_keys_ps ps
                INNER JOIN CapsPay.Ps_Payment pp
                    ON ps.pay_sheet_id = pp.Pay_Sheet_Id
                       AND pp.Is_Deleted = 0
            GROUP BY ps.pay_sheet_id
        ) pp
            ON tch.Pay_Sheet_Id = pp.pay_sheet_id
    GROUP BY #fragg.Invoice_Num,
             #fragg.Client_Id,
             #fragg.project_id,
             #fragg.am_customer_num,
             #fragg.Job_Number,
             #fragg.Client_Name,
             #fragg.batches,
             cli.Client_Id,
             #fragg.invoiceDate,
             #fragg.payDate,
             #fragg.checkNumber,
             #fragg.pay_sheet_id,
             -- #fragg.Description,
             #fragg.project_name,
             ISNULL(pp.amount, 0),
             #tmpkeys.payee,
             loan_out.Corp_Name,
             loan_out.Fed_Id;




    INSERT #tresult
    SELECT billing.Invoice_Num,
           MAX(office.Process_Center_Name) AS process_center_name,
           MAX(ISNULL(office.Addr_Line_1, '')) AS Addr_Line_1,
           MAX(ISNULL(office.Addr_Line_2, '')) AS Addr_Line_2,
           MAX(ISNULL(office.Addr_City, '')) AS Addr_City,
           MAX(ISNULL(office.Addr_State, '')) AS Addr_State,
           MAX(ISNULL(office.Addr_Zip, '')) AS Addr_Zip,
           MAX(ISNULL(office.Addr_Country, '')) AS Addr_Country,
           MAX(ISNULL(office.Phone, '')) AS phone,
           MAX(ISNULL(#fragg.residentState, '')) AS residentState,
           #fragg.Client_Id,
           #fragg.project_id,
           #fragg.am_customer_num,
           #fragg.Job_Number,
           #fragg.Client_Name,
           #fragg.batches,
           ig.Invoice_Group_Id AS idInvoice_group,
           MIN(#fragg.min_work_date) AS min_work_date,
           MAX(#fragg.max_work_date) AS max_work_date,
           payee,
           NULL AS corp_name,
           NULL AS corp_number,
           #fragg.invoiceDate,
           #fragg.payDate AS pay_date,
           #fragg.checkNumber,
           #fragg.pay_sheet_id,
           --    #fragg.Description,
           #fragg.project_name,
           0 AS net_check,
           #fragg.invoice_numbers,
           0 AS taxable_gross,
           0 AS nontaxable_gross,
           0 AS taxablereimbursements_gross,
           0 AS corp_gross,
           0 AS total_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SDI, 0))) AS tax_SDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_pension, 0))) AS fee_pension,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0))) AS fee_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS tax_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling,
           NULL AS UserName,
           billing.Invoice_Num AS order_by_1,
           eor.Corp_Name AS eor_name,
           CASE
               WHEN eor.Logo_Path IS NULL
                    OR eor.Logo_Path = '' THEN
                   ''
               ELSE
                   eor.Logo_Path
           END AS logo_path
    FROM #temp_3 billing
        INNER JOIN CapsPay.Pr_Invoice inv
            ON billing.idinvoice = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Office office
            ON ig.Invoice_Office_Id = office.Office_Id
        INNER JOIN CapsPay.Aa_Eor eor
            ON ig.Eor_Id = eor.Eor_Id
        INNER JOIN #fragg
            ON ig.Client_Id = #fragg.Client_Id
               AND billing.Invoice_Num = #fragg.Invoice_Num
    GROUP BY billing.Invoice_Num,
             office.Process_Center_Name,
             --ISNULL(office.Addr_Line_1, ''),
             --ISNULL(office.Addr_Line_2, ''),
             --ISNULL(office.Addr_City, ''),
             --ISNULL(office.Addr_State, ''),
             --ISNULL(office.Addr_Zip, ''),
             --ISNULL(office.Addr_Country, ''),
             --ISNULL(office.Phone, ''),
             #fragg.Client_Id,
             #fragg.project_id,
             #fragg.am_customer_num,
             #fragg.Job_Number,
             #fragg.Client_Name,
             #fragg.batches,
             ig.Invoice_Group_Id,
             #fragg.invoiceDate,
             #fragg.payDate,
             #fragg.checkNumber,
             #fragg.pay_sheet_id,
             --  #fragg.Description,
             #fragg.project_name,
             #fragg.invoice_numbers,
             eor.Corp_Name,
             CASE
                 WHEN eor.Logo_Path IS NULL
                      OR eor.Logo_Path = '' THEN
                     ''
                 ELSE
                     eor.Logo_Path
             END,
             payee;





    SELECT Invoice_Num AS InvoiceNumber,
           invoiceDate,
           pay_date AS checkDate,
           checkNumber,
           net_check AS checkNetAmount,
           project_Id AS projectId,
           project_name AS projectName,
           Job_Number AS jobNumber,
           NULL AS payeeNumber,
           payee AS payeeName,
           corp_name AS fsoName,
           CASE
               WHEN ISNULL(corp_number, '') = '' THEN
                   ''
               ELSE
                   CONCAT('xxxxx', SUBSTRING(corp_number, 6, 4))
           END fsoNumber,
           NULL AS occupation,
           NULL AS PayType,
           residentState,
           min_work_date AS firstWorkDate,
           max_work_date AS lastWorkDate,
           SUM(ISNULL(taxable_gross, 0)) AS taxable_gross,
           SUM(ISNULL(corp_gross, 0)) AS corp_gross,
           SUM(ISNULL(taxablereimbursements_gross, 0)) AS taxablereimbursements_gross,
           SUM(ISNULL(tax_FICA, 0)) AS tax_FICA,
           SUM(ISNULL(tax_FUI, 0)) AS tax_FUI,
           SUM(ISNULL(tax_MEDI, 0)) AS tax_MEDI,
           SUM(ISNULL(tax_SUI, 0)) AS tax_SUI,
           SUM(ISNULL(tax_SDI, 0)) AS tax_SDI,
           SUM(ISNULL(tax_other, 0)) AS tax_other,
           SUM(ISNULL(fee_wcomp, 0)) AS fee_wcomp,
           SUM(ISNULL(tax_FICA, 0) + ISNULL(tax_MEDI, 0) + ISNULL(tax_FUI, 0) + ISNULL(tax_SUI, 0) + ISNULL(tax_SDI, 0)
               + ISNULL(tax_other, 0) + ISNULL(fee_wcomp, 0)
              ) AS totalTaxCharge,
           SUM(ISNULL(fee_pension, 0)) AS fee_pension,
           SUM(ISNULL(fee_phw, 0)) AS fee_phw,
           SUM(ISNULL(fee_handling, 0)) AS fee_handling,
           NULL AS deductionAmount,
           SUM(ISNULL(fee_vac, 0)) AS vacHolPay,
           SUM(ISNULL(nontaxable_gross, 0)) AS nontaxable_gross,
           process_center_name,
           Addr_Line_1,
           Addr_Line_2,
           Addr_City,
           Addr_State,
           Addr_Zip,
           Addr_Country,
           phone,
           Client_Id AS idclient,
           am_customer_num,
           Client_Name,
           batches,
           idInvoice_group,
           pay_sheet_id,
           --pay_type_description,r
           invoice_numbers,
           SUM(ISNULL(total_gross, 0)) AS wages,
           SUM(ISNULL(fee_adv, 0)) AS fee_adv,
           SUM(ISNULL(fee_other, 0)) AS fee_other,
           SUM(ISNULL(total_gross, 0) + ISNULL(tax_FICA, 0) + ISNULL(tax_MEDI, 0) + ISNULL(tax_FUI, 0)
               + ISNULL(tax_SUI, 0) + ISNULL(tax_SDI, 0) + ISNULL(tax_other, 0) + ISNULL(fee_wcomp, 0)
               + ISNULL(fee_phw, 0) + ISNULL(fee_pension, 0) + ISNULL(fee_vac, 0) + ISNULL(fee_adv, 0)
               + ISNULL(fee_other, 0) + ISNULL(fee_handling, 0)
              ) AS invoice_total,
           UserName,
           order_by_1,
           eor_name,
           logo_path,
           @ParamStr AS params
    FROM #tresult
    GROUP BY Invoice_Num,
             process_center_name,
             Addr_Line_1,
             Addr_Line_2,
             Addr_City,
             Addr_State,
             Addr_Zip,
             Addr_Country,
             phone,
             residentState,
             Client_Id,
             project_Id,
             am_customer_num,
             Job_Number,
             Client_Name,
             batches,
             idInvoice_group,
             min_work_date,
             max_work_date,
             invoiceDate,
             pay_date,
             checkNumber,
             pay_sheet_id,
             --pay_type_description,
             project_name,
             [net_check ],
             invoice_numbers,
             UserName,
             order_by_1,
             eor_name,
             logo_path,
             payee,
             corp_name,
             CASE
                 WHEN ISNULL(corp_number, '') = '' THEN
                     ''
                 ELSE
                     CONCAT('xxxxx', SUBSTRING(corp_number, 6, 4))
             END
    ORDER BY pay_date DESC,
             Invoice_Num DESC;



----------------------------------------------------------------------------------------------------
---- Drop temporary tables if they exist
--DROP TABLE IF EXISTS #tmpKeys;
--DROP TABLE IF EXISTS #tmpTx;
--DROP TABLE IF EXISTS #tmpTxresult;
--DROP TABLE IF EXISTS #tmpExport;
--DROP TABLE IF EXISTS #tmp_client_id;
----------------------------------------------------------------------------------------------------


END;


GO
