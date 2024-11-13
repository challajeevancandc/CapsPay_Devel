SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE OR ALTER PROCEDURE [CapsPay].[rp_invoice_ledger_condensed]
    @P_Client_Id VARCHAR(MAX),
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_User_Id BIGINT,
    @P_Eor BIGINT
AS

----EXEC [CapsPay].[rp_invoice_ledger_Condensed] 8289,'2024-01-03','2024-10-03',1,1

--DECLARE 
--        @P_Client_Id VARCHAR(MAX) = 8289,
--        @P_Invoice_Date_From DATE = '2024-01-01',
--        @P_Invoice_Date_To DATE = '2024-07-03',
--       --- @P_Rpt_Fmt VARCHAR(50) = 'csv',
--        @P_Eor BIGINT = 1,
--        @P_User_Id BIGINT;
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @ParamStr VARCHAR(8000);
    DECLARE @Username VARCHAR(8000);
    DECLARE @Sql NVARCHAR(MAX);


    IF (
           ISNULL(@P_Client_Id, '') = ''
           OR ISNULL(@P_Invoice_Date_From, '') = ''
       )
    BEGIN
        RETURN;
    END;

    DECLARE @DateDifference INT;

    SET @DateDifference = DATEDIFF(DAY, @P_Invoice_Date_From, @P_Invoice_Date_To);

    -- Check if the difference exceeds 366 days
    IF @DateDifference > 366
    BEGIN
        RETURN;
    END;


    --  -----------------------------------
    --  check for valid parameters
    --  -----------------------------------

    IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
        SET @P_Eor = '1';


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

    --IF @P_Corp IS NOT NULL
    --    SET @ParamStr = CONCAT(   @ParamStr,
    --                              'Corp: ',
    --                    (
    --                        SELECT Corp_Name FROM CapsPay.Aa_Eor WHERE Eor_Id = @P_Corp
    --                    ),
    --                              ','
    --                          );

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(   @ParamStr,
                                  'Client : ',
                        (
                            SELECT STUFF(
                                   (
                                       SELECT DISTINCT
                                              CONCAT(';', icl.Am_Customer_Num)
                                       FROM CapsPay.Cl_Client icl
                                           JOIN #tmp_client_id
                                               ON #tmp_client_id.client_id = icl.Client_Id
                                       ORDER BY CONCAT(';', icl.Am_Customer_Num)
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



    DROP TABLE IF EXISTS #tmpbilling;
    CREATE TABLE #tmpbilling
    (
        idtimecard_header BIGINT,
        idunionlocal BIGINT,
        billing_state VARCHAR(1000),
        tax_fica DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_medi DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_fui DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_sui DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_other DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_wcomp DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_phw DECIMAL(18, 2)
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
        idinvoice BIGINT,
        idbatch BIGINT,
        idclient_prod_job_num BIGINT,
        idtimecard_header BIGINT,
        idunionlocal BIGINT,
        --idScheduleOccupation  INT,
        min_work_date DATE,
        max_work_date DATE,
        idproject_employee BIGINT,
        ideor_employee BIGINT,
        ssn VARCHAR(20),
        payee VARCHAR(255),
        ideor_loan_out_corp BIGINT
    );

    CREATE INDEX ix_tmpKeys_idInvoice ON #tmpkeys (idinvoice);

    --  -----------------------------------
    --  Grab all the keys
    --  -----------------------------------

    DROP TABLE IF EXISTS #tmp_consolidated;
    SELECT cli.Client_Id AS idclient,
           inv.Invoice_Id AS idInvoice,
           batch.Batch_Id AS idbatch,
           tcHed.Timecard_Header_Id AS idtimecard_header,
           tcHed.Union_Local_Id AS idunionlocal,
           --gross.schedule_occupation_id AS idScheduleOccupation,
           tcHed.Project_Employee_Id AS idproject_employee,
           sheet.Eor_Employee_Id AS ideor_employee,
           sheet.Ssn AS SSN,
           CONCAT(
                     ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                     ISNULL(sheet.First_Name, ''),
                     ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                 ) AS payee,
           sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp,
           batch.Client_Prod_Job_Num_Id AS batch_Client_Prod_Job_Num_Id,
           proj.Client_Prod_Job_Num_Id AS project_Client_Prod_Job_Num_Id
    INTO #tmp_consolidated
    FROM CapsPay.Pr_Invoice_Group inv_grp
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch batch
            ON inv.Invoice_Id = batch.Invoice_Id
               AND batch.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cli
            ON proj.Client_Id = cli.Client_Id
               AND cli.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tcHed
            ON batch.Batch_Id = tcHed.Batch_Id
               AND tcHed.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Gross gross
            ON tcHed.Timecard_Header_Id = gross.Timecard_Header_Id
               AND gross.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet sheet
            ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
               AND sheet.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp
            ON sheet.Eor_Employee_Address_Res_Id = eor_emp.Eor_Employee_Address_Id
               AND eor_emp.Is_Deleted = 0
    WHERE inv_grp.Eor_Id = ISNULL(@P_Eor, inv_grp.Eor_Id)
          AND inv.Is_Deleted = 0
          AND batch.Is_Deleted = 0
          AND inv_grp.Is_Deleted = 0
          AND
          (
              @P_Client_Id IS NULL
              OR cli.Client_Id IN
                 (
                     SELECT client_id FROM #tmp_client_id
                 )
          )
          AND
          (
              @P_Invoice_Date_From IS NULL
              OR inv_grp.Pay_Date
          BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
          );

    INSERT #tmpkeys
    (
        idclient,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
        min_work_date,
        max_work_date,
        idproject_employee,
        ideor_employee,
        ssn,
        payee,
        ideor_loan_out_corp
    )
    SELECT tmp.idclient,
           tmp.idInvoice,
           tmp.idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           --gross.schedule_occupation_id AS idScheduleOccupation,
           MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, gross.Work_Start_Date)) AS min_work_date,
           MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, gross.Work_End_Date)) AS max_work_date,
           tmp.idproject_employee,
           tmp.ideor_employee,
           tmp.SSN,
           tmp.payee,
           tmp.ideor_loan_out_corp
    FROM #tmp_consolidated tmp
        INNER JOIN CapsPay.Tc_Timecard_Gross gross
            ON tmp.idtimecard_header = gross.Timecard_Header_Id
               AND gross.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
            ON tmp.idtimecard_header = tcAdjust.Timecard_Header_Id
               AND tcAdjust.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(
                           gross.Client_Prod_Job_Num_Id,
                           tmp.batch_Client_Prod_Job_Num_Id,
                           tmp.project_Client_Prod_Job_Num_Id,
                           0
                       ) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE gross.Is_Deleted = 0
    GROUP BY tmp.idclient,
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal,
             --gross.schedule_occupation_id AS idScheduleOccupation,
             tmp.idproject_employee,
             tmp.ideor_employee,
             tmp.SSN,
             tmp.payee,
             tmp.ideor_loan_out_corp;



    --Expenses
    INSERT #tmpkeys
    (
        idclient,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
        min_work_date,
        max_work_date,
        idproject_employee,
        ideor_employee,
        ssn,
        payee,
        ideor_loan_out_corp
    )
    SELECT tmp.idclient,
           tmp.idInvoice,
           tmp.idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           --expense.schedule_occupation_id AS idScheduleOccupation,
           MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, expense.Expense_Date)) AS min_work_date,
           MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, expense.Expense_Date)) AS max_work_date,
           tmp.idproject_employee,
           tmp.ideor_employee,
           tmp.SSN,
           tmp.payee,
           tmp.ideor_loan_out_corp
    FROM #tmp_consolidated tmp
        INNER JOIN CapsPay.Tc_Expense expense
            ON tmp.idtimecard_header = expense.Timecard_Header_Id
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
            ON tmp.idtimecard_header = tcAdjust.Timecard_Header_Id
               AND tcAdjust.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(
                           expense.Client_Prod_Job_Num_Id,
                           tmp.batch_Client_Prod_Job_Num_Id,
                           tmp.project_Client_Prod_Job_Num_Id,
                           0
                       ) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE expense.Is_Deleted = 0
    GROUP BY tmp.idclient,
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal,
             --expense.schedule_occupation_id,
             tmp.idproject_employee,
             tmp.ideor_employee,
             tmp.SSN,
             tmp.payee,
             tmp.ideor_loan_out_corp;



    --Other Pay

    INSERT #tmpkeys
    (
        idclient,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
        min_work_date,
        max_work_date,
        idproject_employee,
        ideor_employee,
        ssn,
        payee,
        ideor_loan_out_corp
    )
    SELECT tmp.idclient,
           tmp.idInvoice,
           tmp.idbatch,
           '' AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           --other.schedule_occupation_id AS idScheduleOccupation,
           MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, other.Other_Pay_Date)) AS min_work_date,
           MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, other.Other_Pay_Date)) AS max_work_date,
           tmp.idproject_employee,
           tmp.ideor_employee,
           tmp.SSN,
           tmp.payee,
           tmp.ideor_loan_out_corp
    FROM #tmp_consolidated tmp
        INNER JOIN CapsPay.Tc_Other_Pay other
            ON tmp.idtimecard_header = other.Timecard_Header_Id
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
            ON tmp.idtimecard_header = tcAdjust.Timecard_Header_Id
               AND tcAdjust.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(tmp.batch_Client_Prod_Job_Num_Id, tmp.project_Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE other.Is_Deleted = 0
    GROUP BY tmp.idclient,
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal,
             --other.schedule_occupation_id,
             tmp.idproject_employee,
             tmp.ideor_employee,
             tmp.SSN,
             tmp.payee,
             tmp.ideor_loan_out_corp;

    --fee only batches

    INSERT #tmpkeys
    (
        idclient,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
        min_work_date,
        max_work_date,
        idproject_employee,
        ideor_employee,
        ssn,
        payee,
        ideor_loan_out_corp
    )
    SELECT clc.Client_Id AS idclient,
           inv.Invoice_Id AS idInvoice,
           batch.Batch_Id AS idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           NULL AS idtimecard_header,
           NULL AS idunionlocal,
           --NULL AS idScheduleOccupation,
           NULL AS min_work_date,
           NULL AS max_work_date,
           NULL AS idproject_employee,
           NULL AS ideor_employee,
           NULL AS ssn,
           NULL AS payee,
           NULL AS ideor_loan_out_corp
    FROM CapsPay.Pr_Invoice_Group inv_grp
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch batch
            ON inv.Invoice_Id = batch.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client clc
            ON proj.Client_Id = clc.Client_Id
               AND clc.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = batch.Batch_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE (
              inv_grp.Eor_Id = ISNULL(@P_Eor, inv_grp.Eor_Id)
              AND
              (
                  @P_Client_Id IS NULL
                  OR (clc.Client_Id IN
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
                      inv_grp.Pay_Date >= @P_Invoice_Date_From
                      AND inv_grp.Pay_Date <= @P_Invoice_Date_To
                  )
              )
              AND inv_grp.Is_Deleted = 0
          );

    UPDATE tk
    SET tk.payee = CONCAT(tk.payee, '*', '')
    FROM #tmpkeys tk
        JOIN CapsPay.Eo_Eor_Employee emp
            ON tk.ideor_employee = emp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Payment pay
            ON pay.Eor_Employee_Id = emp.Eor_Employee_Id
               AND pay.Is_Deleted = 0
    WHERE ISNULL(emp.Is_Direct_Deposit, 0) = 1
          AND ISNULL(pay.Is_Paperless_Check_Stub, 0) = 1;



    -- ------------------------------------
    -- Work Dates
    -- ------------------------------------

    --INSERT #tmpGross
    --SELECT idinvoice,
    -- MIN(work_start_date) AS Work_Start_Date,
    -- MAX(Work_End_Date) AS Work_End_Date
    --FROM			 
    --(
    --SELECT #tmpKeys.idInvoice,
    --          MIN(tcGross.work_start_date) AS work_start_date,
    --          MAX(tcGross.work_end_date) AS work_end_date
    --   FROM   #tmpKeys
    --INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
    --								and batch.Is_Deleted = 0
    --INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
    --										and tcHed.Is_Deleted = 0
    --   INNER JOIN CapsPay.tc_timecard_gross tcGross	on tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
    --										AND tcGross.Is_Deleted = 0
    --GROUP BY #tmpKeys.idInvoice
    --UNION ALL 
    --SELECT #tmpKeys.idInvoice,
    --          MIN(Expense.Expense_Date) AS work_start_date,
    --          MAX(Expense.Expense_Date) AS work_end_date
    --   FROM   #tmpKeys
    --INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
    --								and batch.Is_Deleted = 0
    --INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
    --										and tcHed.Is_Deleted = 0
    --   INNER JOIN CapsPay.tc_expense Expense	on tcHed.Timecard_Header_Id = Expense.Timecard_Header_Id
    --										AND Expense.Is_Deleted = 0
    --GROUP BY #tmpKeys.idInvoice
    --UNION ALL 
    --SELECT #tmpKeys.idInvoice,
    --          MIN(Other.Other_Pay_Date) AS work_start_date,
    --          MAX(Other.Other_Pay_Date) AS work_end_date
    --   FROM   #tmpKeys
    --INNER JOIN CapsPay.Pa_Batch batch		on #tmpKeys.idinvoice = batch.Invoice_Id
    --								and batch.Is_Deleted = 0
    --INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id
    --										and tcHed.Is_Deleted = 0
    --   INNER JOIN CapsPay.Tc_Other_Pay Other	on tcHed.Timecard_Header_Id = Other.Timecard_Header_Id
    --										AND Other.Is_Deleted = 0
    --GROUP BY #tmpKeys.idInvoice)zz
    --GROUP BY idinvoice




    --  -----------------------------------
    --  Invoice Details
    --  -----------------------------------
    --
    -- -------------------------------------
    --  gross wages (excl misc)
    -- -------------------------------------

    DROP TABLE IF EXISTS #tmpgross;
    SELECT idinvoice,
           idtimecard_header,
           idclient_prod_job_num,
           idunionlocal,
           --idScheduleOccupation,
           min_work_date,
           max_work_date,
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
              ) AS total_gross
    INTO #tmpgross
    FROM
    (
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               COALESCE(tcgross.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               --tcgross.Schedule_Occupation_Id AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               payType.Is_Holiday,
               payType.Is_Vacation,
               payType.Is_Taxable,
               SUM(tcgross.G_Gross) pay_amount
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tched
                ON #tmpkeys.idtimecard_header = tched.Timecard_Header_Id
                   AND tched.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch batch
                ON batch.Batch_Id = tched.Batch_Id
                   AND batch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = batch.Project_Id
                   AND proj.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Timecard_Gross tcgross
                ON #tmpkeys.idtimecard_header = tcgross.Timecard_Header_Id
                   AND tcgross.Is_Deleted = 0
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = COALESCE(
                                                                               tcgross.Client_Prod_Job_Num_Id,
                                                                               batch.Client_Prod_Job_Num_Id,
                                                                               proj.Client_Prod_Job_Num_Id,
                                                                               0
                                                                           )
                   --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tcgross.Schedule_Occupation_Id,0)
                   AND tcgross.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Pay_Type payType
                ON tcgross.Pay_Type_Id = payType.Pay_Type_Id
        --WHERE (
        --          @P_Work_State IS NULL
        --          OR tcgross.Work_State IN
        --             (
        --                 SELECT * FROM #tmp_work_states
        --             )
        --      )
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 COALESCE(tcgross.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 --tcgross.Schedule_Occupation_Id,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 payType.Is_Holiday,
                 payType.Is_Vacation,
                 payType.Is_Taxable
        UNION ALL
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               ISNULL(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               --tce.Schedule_Occupation_Id AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tce.Is_Holiday,
               tce.Is_Vacation,
               tce.Is_Taxable,
               SUM(tce.Expense_Amount) pay_amount
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tched
                ON #tmpkeys.idtimecard_header = tched.Timecard_Header_Id
                   AND tched.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Expense tce
                ON #tmpkeys.idtimecard_header = tce.Timecard_Header_Id
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(tce.Client_Prod_Job_Num_Id, 0)
                   --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tce.Schedule_Occupation_Id,0)
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        --WHERE (
        --          @P_Work_State IS NULL
        --          OR tce.Work_State IN
        --             (
        --                 SELECT * FROM #tmp_work_states
        --             )
        --      )
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 ISNULL(#tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 --tce.Schedule_Occupation_Id,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 tce.Is_Holiday,
                 tce.Is_Vacation,
                 tce.Is_Taxable
        UNION ALL
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               ISNULL(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               --tco.Schedule_Occupation_Id AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tco.Is_Holiday,
               tco.Is_Vacation,
               tco.Is_Taxable,
               SUM(tco.Other_Pay_Total_Gross) pay_amount
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tched
                ON #tmpkeys.idtimecard_header = tched.Timecard_Header_Id
                   AND tched.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Other_Pay tco
                ON #tmpkeys.idtimecard_header = tco.Timecard_Header_Id
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(tched.Client_Prod_Job_Num_Id, 0)
                   --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tco.Schedule_Occupation_Id,0)
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 ISNULL(#tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 --tco.Schedule_Occupation_Id,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 tco.Is_Holiday,
                 tco.Is_Vacation,
                 tco.Is_Taxable
    ) tmp
    GROUP BY idinvoice,
             idtimecard_header,
             idclient_prod_job_num,
             idunionlocal,
             --idScheduleOccupation,
             min_work_date,
             max_work_date;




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
        tax_other,
        fee_wcomp,
        fee_phw,
        fee_vac,
        fee_adv,
        fee_other,
        fee_handling
    )
    SELECT #tmpkeys.idtimecard_header,
           --   COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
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
                      WHEN NOT (ISNULL(taxType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI' )) THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_OTHER,
           0 AS fee_wcomp,
           0 AS fee_phw,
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
    WHERE ISNULL(taxType.Overhead_Type, 'SDI') != 'SDI'
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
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
             END;


    -- -------------------------------------
    --  W/C
    -- -------------------------------------   

    INSERT #tmpbilling
    (
        idtimecard_header,
        --idclient_prod_job_num,
        idunionlocal,
        billing_state,
        fee_wcomp
    )
    SELECT #tmpkeys.idtimecard_header,
           --COALESCE(wc.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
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
        -- idclient_prod_job_num,
        idunionlocal,
        billing_state,
        fee_adv
    )
    SELECT #tmpkeys.idtimecard_header,
           -- COALESCE(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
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
        -- idclient_prod_job_num,
        idunionlocal,
        billing_state,
        tax_fica,
        tax_medi,
        tax_fui,
        tax_sui,
        tax_other,
        fee_wcomp,
        fee_phw,
        fee_vac,
        fee_adv,
        fee_other,
        fee_handling
    )
    SELECT #tmpkeys.idtimecard_header,
           --   COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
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
           0 AS tax_other,
           0 AS fee_wcomp,
           0 AS fee_phw,
           0 AS fee_vac,
           0 AS fee_adv,
           SUM(   CASE
                      WHEN NOT (ISNULL(OHType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI', 'WC', 'PW',
                                                                           'VAC', 'HAND'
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
    WHERE ISNULL(OHType.Overhead_Type, 'SDI') != 'SDI'
    GROUP BY #tmpkeys.idtimecard_header,
             --     COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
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
        --  idclient_prod_job_num,
        idunionlocal,
        billing_state,
        fee_phw,
        fee_vac
    )
    SELECT #tmpkeys.idtimecard_header,
           -- COALESCE(fringe.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
           #tmpkeys.idunionlocal,
           loc.Loc_State,
           SUM(   CASE
                      WHEN
                      (
                          frType.Is_Vacation = 0
                          AND frType.Is_Holiday = 0
                      ) THEN
                          ISNULL(fringe.Fringe_Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_phw,
           0 AS fee_vac
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Day tcDay
            ON #tmpkeys.idtimecard_header = tcDay.Timecard_Header_Id
        INNER JOIN CapsPay.Tc_Fringe fringe
            ON tcDay.Timecard_Header_Id = fringe.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = COALESCE(
                                                                fringe.Client_Prod_Job_Num_Id,
                                                                #tmpkeys.idclient_prod_job_num
                                                            )
               AND fringe.Timecard_Day_Id = tcDay.Timecard_Day_Id
               AND fringe.Is_Deleted = 0
        INNER JOIN CapsPay.Fr_Fringe_Line frLine
            ON fringe.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
               AND frLine.Is_Bill_To_Client = 1
               AND frLine.Is_Info_Only = 0
        INNER JOIN CapsPay.Fr_Fringe_Type frType
            ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
        INNER JOIN CapsPay.Tc_Timecard_Header tcHed
            ON #tmpkeys.idtimecard_header = tcHed.Timecard_Header_Id
               AND tcHed.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON ISNULL(tcDay.Location_Id, tcHed.Location_Id) = loc.Location_Id
               AND loc.Is_Deleted = 0
    GROUP BY #tmpkeys.idtimecard_header,
             -- COALESCE(fringe.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             loc.Loc_State;



    -- ORDER BY NULL
    -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
    -- -------------------------------------
    --  Batch Fees
    -- -------------------------------------


    DROP TABLE IF EXISTS #tmpkeysbatch;
    SELECT DISTINCT
           idbatch
    --idclient_prod_job_num
    INTO #tmpkeysbatch
    FROM #tmpkeys;

    DROP TABLE IF EXISTS #tmpbatchfees;
    SELECT proj.Client_Id AS idclient,
           batch.Invoice_Id AS idinvoice,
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
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'VAC' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_vac,
           0 AS fee_adv,
           SUM(   CASE
                      WHEN NOT (ISNULL(OHType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI', 'WC', 'PW',
                                                                           'VAC', 'HAND'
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
        INNER JOIN CapsPay.Pa_Batch batch
            ON #tmpkeysbatch.idbatch = batch.Batch_Id
               AND batch.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON batch.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
            ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
               AND inv_grp.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Pa_Batch_Billing batchfee
            ON batch.Batch_Id = batchfee.Batch_Id
               AND batchfee.Is_Deleted = 0
        INNER JOIN CapsPay.Cf_Fee_Type feeType
            ON batchfee.Fee_Type_Id = feeType.Fee_Type_Id
        INNER JOIN CapsPay.Cc_Overhead_Type OHType
            ON feeType.Overhead_Type_Id = OHType.Overhead_Type_Id
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE ISNULL(OHType.Overhead_Type, 'SDI') != 'SDI'
    GROUP BY proj.Client_Id,
             batch.Invoice_Id,
             feeType.Fee_Type,
             feeType.Description,
             inv.Invoice_Num;




    DROP TABLE IF EXISTS #fragg;
    SELECT cli.Client_Id,
           CASE
               WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                   clAddr.Production_Company
               ELSE
                   cli.Client_Name
           END AS Client_Name,
           ISNULL(cli.Am_Customer_Num, '') AS am_customer_num,
           CAST(inv.Invoice_Num AS VARCHAR(20)) AS Invoice_Num,
           STUFF(
           (
               SELECT DISTINCT
                      ',' + hType.Contract_Type
               FROM CapsPay.Cl_Project proj2
                   INNER JOIN CapsPay.Hg_Contract_Type hType
                       ON proj2.Contract_Type_Id = hType.Contract_Type_Id
               WHERE MAX(batch.Project_Id) = proj2.Project_Id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS client_type,
           '' AS Proj_Name,
           STUFF(
           (
               SELECT DISTINCT
                      ',' + Job_Number
               FROM CapsPay.Cl_Project proj2
               WHERE MAX(batch.Project_Id) = proj2.Project_Id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS job_number,
           CapsPay.fn_group_concat_invoices(MAX(inv_grp.Invoice_Group_Id)) AS invoice_numbers,
           CapsPay.fn_group_concat_batches(MAX(inv_grp.Invoice_Group_Id)) AS batches,
           MIN(#tmpkeys.min_work_date) AS min_work_date,
           MAX(#tmpkeys.max_work_date) AS max_work_date
    INTO #fragg
    FROM #tmpkeys
        INNER JOIN CapsPay.Pa_Batch batch
            ON #tmpkeys.idbatch = batch.Batch_Id
               AND batch.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Invoice inv
            ON batch.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Invoice_Group inv_grp
            ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
               AND inv_grp.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client cli
            ON proj.Client_Id = cli.Client_Id
        LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr
            ON cli.Client_Id = clAddr.Client_Id
               AND clAddr.Addr_Type = 'P'
               AND clAddr.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON #tmpkeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    GROUP BY cli.Client_Id,
             CASE
                 WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                     clAddr.Production_Company
                 ELSE
                     cli.Client_Name
             END,
             ISNULL(cli.Am_Customer_Num, ''),
             CAST(inv.Invoice_Num AS VARCHAR(20))
    ORDER BY CAST(inv.Invoice_Num AS VARCHAR(20));



    DROP TABLE IF EXISTS #temp_1;

    SELECT billing.idtimecard_header,
           billing.idunionlocal,
           NULL AS billing_states,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fica, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_medi, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fui, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_sui, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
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
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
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
        [Invoice_Num] VARCHAR(20),
        [process_center_name] VARCHAR(45),
        [Addr_Line_1] VARCHAR(30),
        [Addr_Line_2] VARCHAR(30),
        [Addr_City] VARCHAR(45),
        [Addr_State] VARCHAR(15),
        [Addr_Zip] VARCHAR(10),
        [Addr_Country] VARCHAR(25),
        [phone] VARCHAR(30),
        [Client_Id] INT,
        [am_customer_num] VARCHAR(15),
        [Client_Name] VARCHAR(100),
        [job_number] NVARCHAR(MAX),
        [batches] VARCHAR(MAX),
        [idInvoice_group] BIGINT,
        [pay_date] DATE,
        [invoice_numbers] VARCHAR(MAX),
        [taxable_gross] DECIMAL(38, 2),
        [nontaxable_gross] DECIMAL(38, 2),
        [corp_gross] DECIMAL(38, 2),
        [total_gross] DECIMAL(38, 2),
        [tax_FICA] DECIMAL(38, 2),
        [tax_MEDI] DECIMAL(38, 2),
        [tax_FUI] DECIMAL(38, 2),
        [tax_SUI] DECIMAL(38, 2),
        [fee_wcomp] DECIMAL(38, 2),
        [fee_phw] DECIMAL(38, 2),
        [fee_vac] DECIMAL(38, 2),
        [fee_adv] DECIMAL(38, 2),
        [fee_other] DECIMAL(38, 2),
        [tax_other] DECIMAL(38, 2),
        [fee_handling] DECIMAL(38, 2),
        [UserName] VARCHAR(8000),
        [order_by_1] VARCHAR(20),
        [eor_name] VARCHAR(45),
        [logo_path] VARCHAR(200)
    );



    INSERT #tresult
    SELECT #fragg.Invoice_Num,
           MAX(office.Process_Center_Name) AS process_center_name,
           MAX(ISNULL(CONVERT(VARCHAR, office.Addr_Line_1), '')) AS Addr_Line_1,
           MAX(ISNULL(CONVERT(VARCHAR, office.Addr_Line_2), '')) AS Addr_Line_2,
           MAX(ISNULL((office.Addr_City), '')) AS Addr_City,
           MAX(ISNULL(office.Addr_State, '')) AS Addr_State,
           MAX(ISNULL(office.Addr_Zip, '')) AS Addr_Zip,
           MAX(ISNULL(office.Addr_Country, '')) AS Addr_Country,
           MAX(ISNULL(CONVERT(VARCHAR, office.Phone), '')) AS phone,
           #fragg.Client_Id,
           #fragg.am_customer_num,
           #fragg.Client_Name,
           --ISNULL(projnames.Proj_Name, '') AS proj_name,
           #fragg.job_number,
           --#tmpkeys.ideor_employee,
           --#tmpkeys.ssn,
           --CONCAT('x-', SUBSTRING(#tmpkeys.ssn, 6, 4)) AS SSN_masked,
           --#tmpkeys.payee,
           --loan_out.Corp_Name,
           --loan_out.Fed_Id AS corp_number,
           #fragg.batches,
           MIN(inv_grp.Invoice_Group_Id) AS idInvoice_group,
           MIN(inv_grp.Pay_Date) AS pay_date,
           MAX(#fragg.invoice_numbers) AS invoice_numbers,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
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
        INNER JOIN CapsPay.Tc_Timecard_Header tcHed
            ON #tmpkeys.idtimecard_header = tcHed.Timecard_Header_Id
               AND tcHed.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch batch
            ON tcHed.Batch_Id = batch.Batch_Id
               AND batch.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON batch.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
            ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
               AND inv_grp.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client cli
            ON proj.Client_Id = cli.Client_Id
        INNER JOIN CapsPay.Ax_Office office
            ON ISNULL(inv_grp.Invoice_Office_Id, batch.Invoice_Office_Id) = office.Office_Id
        INNER JOIN CapsPay.Aa_Eor eor
            ON inv_grp.Eor_Id = eor.Eor_Id
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON #tmpkeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
        LEFT JOIN CapsPay.Ax_Union_Local unionlocal
            ON #tmpkeys.idunionlocal = unionlocal.Union_Local_Id
               AND unionlocal.Is_Deleted = 0
        LEFT JOIN #temp_1 billing
            ON #tmpkeys.idtimecard_header = billing.idtimecard_header
               --AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(billing.idclient_prod_job_num, 0)
               AND ISNULL(#tmpkeys.idunionlocal, 0) = ISNULL(billing.idunionlocal, 0)
        LEFT JOIN #temp_2 pcGross
            ON #tmpkeys.idtimecard_header = pcGross.idtimecard_header
               --AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(pcGross.idclient_prod_job_num, 0)
               AND ISNULL(#tmpkeys.idunionlocal, 0) = ISNULL(pcGross.idunionlocal, 0)
        --AND ISNULL(#tmpkeys.idScheduleOccupation,0) = ISNULL(pcGross.idScheduleOccupation,0)
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out
            ON #tmpkeys.ideor_loan_out_corp = loan_out.Eor_Loan_Out_Corp_Id
        INNER JOIN #tmpinvoice
            ON inv.Invoice_Id = #tmpinvoice.idinvoice
        LEFT JOIN #fragg
            ON proj.Client_Id = #fragg.Client_Id
               AND CAST(inv.Invoice_Num AS VARCHAR(20)) = #fragg.Invoice_Num
    GROUP BY #fragg.Invoice_Num,
             #fragg.Client_Id,
             #fragg.am_customer_num,
             #fragg.Client_Name,
             #fragg.client_type,
             --ISNULL(projnames.Proj_Name, ''),
             #fragg.job_number,
             #tmpkeys.ideor_employee,
             #tmpkeys.ssn,
             CONCAT('x-', SUBSTRING(#tmpkeys.ssn, 6, 4)),
             #tmpkeys.payee,
             loan_out.Corp_Name,
             loan_out.Fed_Id,
             #fragg.batches,
             --IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.Prod_Job_Num, ''), ''),
             --IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.Description, ''), ''),
             cli.Client_Id;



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
           #fragg.Client_Id,
           #fragg.am_customer_num,
           #fragg.Client_Name,
           --#fragg.client_type,
           --ISNULL(projnames.Proj_Name, '') AS proj_name,
           #fragg.job_number,
           --MIN(#fragg.min_work_date) AS inv_min_work_date,
           --MAX(#fragg.max_work_date) AS inv_max_work_date,
           --0 AS ideor_employee,
           --NULL AS SSN,
           --NULL AS SSN_masked,
           -- billing.fee_description,
           --NULL AS corp_name,
           --NULL AS corp_number,
           #fragg.batches,
           inv_grp.Invoice_Group_Id AS idInvoice_group,
           inv_grp.Pay_Date AS pay_date,
           #fragg.invoice_numbers,
           --NULL AS union_id,
           --MIN(#fragg.min_work_date) AS min_work_date,
           --MAX(#fragg.max_work_date) AS max_work_date,
           0 AS taxable_gross,
           0 AS nontaxable_gross,
           0 AS corp_gross,
           0 AS total_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0))) AS fee_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS tax_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling,
           @Username AS UserName,
           billing.Invoice_Num AS order_by_1,
           --  'ZZZZ' AS order_by_2,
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
        INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
            ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
               AND inv_grp.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Office office
            ON inv_grp.Invoice_Office_Id = office.Office_Id
        INNER JOIN CapsPay.Aa_Eor eor
            ON inv_grp.Eor_Id = eor.Eor_Id
        --LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
        --    ON billing.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
        --       AND cliProd.Is_Deleted = 0
        INNER JOIN #fragg
            ON inv_grp.Client_Id = #fragg.Client_Id
               AND billing.Invoice_Num = #fragg.Invoice_Num
    --LEFT JOIN #projnames projnames
    --    ON projnames.aggregate_by_value = #fragg.aggregate_by_value
    --       AND projnames.idclient = #fragg.idclient
    GROUP BY billing.Invoice_Num,
             office.Process_Center_Name,
             ISNULL(office.Addr_Line_1, ''),
             ISNULL(office.Addr_Line_2, ''),
             ISNULL(office.Addr_City, ''),
             ISNULL(office.Addr_State, ''),
             ISNULL(office.Addr_Zip, ''),
             ISNULL(office.Addr_Country, ''),
             ISNULL(office.Phone, ''),
             #fragg.Client_Id,
             #fragg.am_customer_num,
             #fragg.Client_Name,
             --#fragg.client_type,
             --ISNULL(projnames.Proj_Name, ''),
             #fragg.job_number,
             billing.fee_description,
             #fragg.batches,
             inv_grp.Invoice_Group_Id,
             inv_grp.Pay_Date,
             #fragg.invoice_numbers,
             --CASE
             --    WHEN @P_Aggregate_By = 'CPJN' THEN
             --        ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num), '')
             --    ELSE
             --        ''
             --END,
             --CASE
             --    WHEN @P_Aggregate_By = 'CPJN' THEN
             --        ISNULL(CONVERT(VARCHAR, cliProd.Description), '')
             --    ELSE
             --        ''
             --END,
             eor.Corp_Name,
             CASE
                 WHEN eor.Logo_Path IS NULL
                      OR eor.Logo_Path = '' THEN
                     ''
                 ELSE
                     eor.Logo_Path
             END;





    SELECT Invoice_Num,
           process_center_name,
           Addr_Line_1,
           Addr_Line_2,
           Addr_City,
           Addr_State,
           Addr_Zip,
           Addr_Country,
           phone,
           Client_Id,
           am_customer_num,
           Client_Name,
           job_number,
           batches,
           idInvoice_group,
           pay_date,
           invoice_numbers,
           SUM(ISNULL(taxable_gross, 0)) AS taxable_gross,
           SUM(ISNULL(nontaxable_gross, 0)) AS nontaxable_gross,
           SUM(ISNULL(corp_gross, 0)) AS corp_gross,
           SUM(ISNULL(total_gross, 0)) AS wages,
           SUM(ISNULL(tax_FICA, 0)) AS tax_FICA,
           SUM(ISNULL(tax_MEDI, 0)) AS tax_MEDI,
           SUM(ISNULL(tax_FUI, 0)) AS tax_FUI,
           SUM(ISNULL(tax_SUI, 0)) AS tax_SUI,
           SUM(ISNULL(tax_other, 0)) AS tax_other,
           SUM(ISNULL(fee_wcomp, 0)) AS fee_wcomp,
           SUM(ISNULL(fee_phw, 0)) AS fee_phw,
           SUM(ISNULL(fee_vac, 0)) AS fee_vac,
           SUM(ISNULL(fee_adv, 0)) AS fee_adv,
           SUM(ISNULL(fee_other, 0)) AS fee_other,
           SUM(ISNULL(fee_handling, 0)) AS fee_handling,
           SUM(ISNULL(total_gross, 0) + ISNULL(tax_FICA, 0) + ISNULL(tax_MEDI, 0) + ISNULL(tax_FUI, 0)
               + ISNULL(tax_SUI, 0) + ISNULL(tax_other, 0) + ISNULL(fee_wcomp, 0) + ISNULL(fee_phw, 0)
               + ISNULL(fee_vac, 0) + ISNULL(fee_adv, 0) + ISNULL(fee_other, 0) + ISNULL(fee_handling, 0)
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
             Client_Id,
             am_customer_num,
             Client_Name,
             job_number,
             batches,
             idInvoice_group,
             pay_date,
             invoice_numbers,
             UserName,
             order_by_1,
             eor_name,
             logo_path
    ORDER BY pay_date DESC,
             Invoice_Num DESC;
/*
----------------------------------------------------------------------------------------------------
---- Drop temporary tables if they exist
--DROP TABLE IF EXISTS #tmpKeys;
--DROP TABLE IF EXISTS #tmpTx;
--DROP TABLE IF EXISTS #tmpTxresult;
--DROP TABLE IF EXISTS #tmpExport;
--DROP TABLE IF EXISTS #tmp_client_id;
----------------------------------------------------------------------------------------------------
*/

END;


GO
