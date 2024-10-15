SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_hi_cal_on_invoice_amount
    @P_Invoice_Group_Id BIGINT,
    @P_User_Id BIGINT
AS
/*
DECLARE @P_Invoice_Group_Id VARCHAR(50) = 1127162,
        @P_User_Id BIGINT = 10347;
		*/
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    SET NOCOUNT ON;

    IF @P_Invoice_Group_Id IS NULL
        RETURN;

    IF @P_User_Id IS NULL
        SELECT @P_User_Id =
        (
            SELECT Updated_By
            FROM CapsPay.Pr_Invoice_Group
            WHERE Invoice_Group_Id = @P_Invoice_Group_Id
                  AND Is_Deleted = 0
        );



    --  ---------------------------
    --  Temp tables
    --  ---------------------------


    DROP TABLE IF EXISTS #temp_1;
    DROP TABLE IF EXISTS #temp_2;
    DROP TABLE IF EXISTS #temp_3;
    DROP TABLE IF EXISTS #FRAgg;
    DROP TABLE IF EXISTS #tmpInvoice;
    DROP TABLE IF EXISTS #tmpkeys;
    DROP TABLE IF EXISTS #tmpBilling;
    DROP TABLE IF EXISTS #tmpGross;
    DROP TABLE IF EXISTS #tmpBatchFees;
    DROP TABLE IF EXISTS #tmpKeysBatch;
    DROP TABLE IF EXISTS #tmpTCDef;
    DROP TABLE IF EXISTS #tResult;
    DROP TABLE IF EXISTS #tmp_Client_Id;
    DROP TABLE IF EXISTS #tmp_project_Id;
    DROP TABLE IF EXISTS #tmp_Client_Prod_Job_Num_Id;
    DROP TABLE IF EXISTS #tmp_Work_States;
    DROP TABLE IF EXISTS #tmpDeleteRerunningRecords;
    DROP TABLE IF EXISTS #tmp_result;
    DROP TABLE IF EXISTS #consolidated;



    CREATE TABLE #tmpkeys
    (
        idclient_prod_job_num BIGINT,
        idtimecard_header BIGINT,
        idScheduleOccupation INT,
        min_work_date DATE,
        max_work_date DATE,
        Location_Id INT,
        Work_State VARCHAR(50),
        country VARCHAR(50),
        state VARCHAR(50),
        Tk1_Val VARCHAR(20),
        Tk2_Val VARCHAR(20),
        Tk3_Val VARCHAR(20),
        Tk4_Val VARCHAR(20),
        Tk5_Val VARCHAR(20),
        Tk6_Val VARCHAR(20),
        Tk7_Val VARCHAR(20),
        Tk8_Val VARCHAR(20),
        Tk9_Val VARCHAR(20),
        Tk10_Val VARCHAR(20)
    );


    CREATE TABLE #tmptcdef
    (
        idtimecard_header BIGINT,
        idclient_prod_job_num BIGINT
    );

    CREATE TABLE #tmpbilling
    (
        idtimecard_header BIGINT,
        idclient_prod_job_num BIGINT,
        idScheduleOccupation BIGINT,
        min_work_date DATE,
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
            DEFAULT '0.00' NOT NULL,
        Tk1_Val VARCHAR(20),
        Tk2_Val VARCHAR(20),
        Tk3_Val VARCHAR(20),
        Tk4_Val VARCHAR(20),
        Tk5_Val VARCHAR(20),
        Tk6_Val VARCHAR(20),
        Tk7_Val VARCHAR(20),
        Tk8_Val VARCHAR(20),
        Tk9_Val VARCHAR(20),
        Tk10_Val VARCHAR(20)
    );


    CREATE TABLE #fragg
    (
        idclient BIGINT,
        client_name VARCHAR(100),
        am_customer_num VARCHAR(50),
        client_type VARCHAR(8000),
        aggregate_by VARCHAR(50),
        aggregate_by_value VARCHAR(100),
        min_work_date DATE,
        max_work_date DATE,
        proj_name VARCHAR(8000),
        job_number VARCHAR(8000),
        invoice_numbers VARCHAR(8000),
        batches VARCHAR(8000)
    );


    --
    -- Keys
    --
    DROP TABLE IF EXISTS #tmp_consolidated;
    SELECT cli.Client_Id AS idclient,
           inv.Invoice_Id AS idInvoice,
           batch.Batch_Id AS idbatch,
           tcHed.Timecard_Header_Id AS idtimecard_header,
           --tcHed.Union_Local_Id AS idunionlocal,
           gross.Schedule_Occupation_Id AS idScheduleOccupation,
           sheet.Eor_Employee_Id AS ideor_employee,
           sheet.Ssn AS SSN,
           CONCAT(
                     ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                     ISNULL(sheet.First_Name, ''),
                     ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                 ) AS payee,
           sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp,
           batch.Client_Prod_Job_Num_Id AS batch_Client_Prod_Job_Num_Id,
           proj.Client_Prod_Job_Num_Id AS project_Client_Prod_Job_Num_Id,
           ISNULL(gross.Location_Id, tcHed.Location_Id) AS Location_Id,
           eor_emp.State,
           eor_emp.Country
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
    WHERE inv_grp.Invoice_Group_Id = @P_Invoice_Group_Id
          AND inv_grp.Is_Deleted = 0;


    INSERT #tmpkeys
    (
        idclient_prod_job_num,
        idtimecard_header,
        idScheduleOccupation,
        min_work_date,
        max_work_date,
        Location_Id,
        Work_State,
        country,
        state,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val
    )
    SELECT gross.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
           gross.Timecard_Header_Id AS idtimecard_header,
           gross.Schedule_Occupation_Id AS idScheduleOccupation,
           gross.Work_Start_Date AS min_work_date,
           gross.Work_End_Date AS max_work_date,
           gross.Location_Id,
           gross.Work_State,
           tmp.Country,
           tmp.State,
           ISNULL(gross.Tk1_Val, ''),
           ISNULL(gross.Tk2_Val, ''),
           ISNULL(gross.Tk3_Val, ''),
           ISNULL(gross.Tk4_Val, ''),
           ISNULL(gross.Tk5_Val, ''),
           ISNULL(gross.Tk6_Val, ''),
           ISNULL(gross.Tk7_Val, ''),
           ISNULL(gross.Tk8_Val, ''),
           ISNULL(gross.Tk9_Val, ''),
           ISNULL(gross.Tk10_Val, '')
    FROM #tmp_consolidated tmp
        INNER JOIN CapsPay.Tc_Timecard_Gross gross
            ON tmp.idtimecard_header = gross.Timecard_Header_Id
               AND gross.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = tmp.ideor_employee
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
    GROUP BY gross.Client_Prod_Job_Num_Id,
             gross.Timecard_Header_Id,
             gross.Schedule_Occupation_Id,
             gross.Work_Start_Date,
             gross.Work_End_Date,
             gross.Location_Id,
             gross.Work_State,
             tmp.Country,
             tmp.State,
             ISNULL(gross.Tk1_Val, ''),
             ISNULL(gross.Tk2_Val, ''),
             ISNULL(gross.Tk3_Val, ''),
             ISNULL(gross.Tk4_Val, ''),
             ISNULL(gross.Tk5_Val, ''),
             ISNULL(gross.Tk6_Val, ''),
             ISNULL(gross.Tk7_Val, ''),
             ISNULL(gross.Tk8_Val, ''),
             ISNULL(gross.Tk9_Val, ''),
             ISNULL(gross.Tk10_Val, '');




    --Expenses
    INSERT #tmpkeys
    (
        idclient_prod_job_num,
        idtimecard_header,
        idScheduleOccupation,
        min_work_date,
        max_work_date,
        Location_Id,
        Work_State,
        country,
        state,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val
    )
    SELECT cliProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
           tmp.idtimecard_header,
           expense.Schedule_Occupation_Id AS idScheduleOccupation,
           expense.Expense_Date AS min_work_date,
           expense.Expense_Date AS max_work_date,
           expense.Location_Id,
           expense.Work_State,
           tmp.Country,
           tmp.State,
           ISNULL(expense.Tk1_Val, ''),
           ISNULL(expense.Tk2_Val, ''),
           ISNULL(expense.Tk3_Val, ''),
           ISNULL(expense.Tk4_Val, ''),
           ISNULL(expense.Tk5_Val, ''),
           ISNULL(expense.Tk6_Val, ''),
           ISNULL(expense.Tk7_Val, ''),
           ISNULL(expense.Tk8_Val, ''),
           ISNULL(expense.Tk9_Val, ''),
           ISNULL(expense.Tk10_Val, '')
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
    GROUP BY ISNULL(expense.Tk1_Val, ''),
             ISNULL(expense.Tk2_Val, ''),
             ISNULL(expense.Tk3_Val, ''),
             ISNULL(expense.Tk4_Val, ''),
             ISNULL(expense.Tk5_Val, ''),
             ISNULL(expense.Tk6_Val, ''),
             ISNULL(expense.Tk7_Val, ''),
             ISNULL(expense.Tk8_Val, ''),
             ISNULL(expense.Tk9_Val, ''),
             ISNULL(expense.Tk10_Val, ''),
             cliProd.Client_Prod_Job_Num_Id,
             tmp.idtimecard_header,
             expense.Schedule_Occupation_Id,
             expense.Expense_Date,
             expense.Expense_Date,
             expense.Location_Id,
             expense.Work_State,
             tmp.Country,
             tmp.State;


    --Other Pay


    INSERT #tmpkeys
    (
        idclient_prod_job_num,
        idtimecard_header,
        idScheduleOccupation,
        min_work_date,
        max_work_date,
        Location_Id,
        Work_State,
        country,
        state,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val
    )
    SELECT '' AS idclient_prod_job_num,
           tmp.idtimecard_header,
           other.Schedule_Occupation_Id AS idScheduleOccupation,
           other.Other_Pay_Date AS min_work_date,
           other.Other_Pay_Date AS max_work_date,
           tmp.Location_Id,
           other.Work_State,
           tmp.Country,
           tmp.State,
           ISNULL(other.Tk1_Val, ''),
           ISNULL(other.Tk2_Val, ''),
           ISNULL(other.Tk3_Val, ''),
           ISNULL(other.Tk4_Val, ''),
           ISNULL(other.Tk5_Val, ''),
           ISNULL(other.Tk6_Val, ''),
           ISNULL(other.Tk7_Val, ''),
           ISNULL(other.Tk8_Val, ''),
           ISNULL(other.Tk9_Val, ''),
           ISNULL(other.Tk10_Val, '')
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
    GROUP BY tmp.idtimecard_header,
             other.Schedule_Occupation_Id,
             other.Other_Pay_Date,
             other.Other_Pay_Date,
             tmp.Location_Id,
             other.Work_State,
             tmp.Country,
             tmp.State,
             ISNULL(other.Tk1_Val, ''),
             ISNULL(other.Tk2_Val, ''),
             ISNULL(other.Tk3_Val, ''),
             ISNULL(other.Tk4_Val, ''),
             ISNULL(other.Tk5_Val, ''),
             ISNULL(other.Tk6_Val, ''),
             ISNULL(other.Tk7_Val, ''),
             ISNULL(other.Tk8_Val, ''),
             ISNULL(other.Tk9_Val, ''),
             ISNULL(other.Tk10_Val, '');

    --;





    ----fee only batches

    INSERT #tmpkeys
    (
        idclient_prod_job_num,
        idtimecard_header,
        idScheduleOccupation,
        min_work_date,
        max_work_date,
        Location_Id,
        Work_State,
        country,
        state,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val
    )
    SELECT cliProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
           NULL AS idtimecard_header,
           NULL AS idScheduleOccupation,
           NULL AS min_work_date,
           NULL AS max_work_date,
           tch.Location_Id,
           NULL AS Work_State,
           NULL AS country,
           NULL AS state,
           NULL AS Tk1_Val,
           NULL AS Tk2_Val,
           NULL AS Tk3_Val,
           NULL AS Tk4_Val,
           NULL AS Tk5_Val,
           NULL AS Tk6_Val,
           NULL AS Tk7_Val,
           NULL AS Tk8_Val,
           NULL AS Tk9_Val,
           NULL AS Tk10_Val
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
    WHERE inv_grp.Invoice_Group_Id = @P_Invoice_Group_Id
          AND inv_grp.Is_Deleted = 0
          AND tch.Timecard_Header_Id IS NULL;


    --
    -- Earnings
    --
    -- Gross
    --
    SELECT idtimecard_header,
           idclient_prod_job_num,
           idScheduleOccupation,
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
              ) AS total_gross,
           tmp.Tk1_Val,
           tmp.Tk2_Val,
           tmp.Tk3_Val,
           tmp.Tk4_Val,
           tmp.Tk5_Val,
           tmp.Tk6_Val,
           tmp.Tk7_Val,
           tmp.Tk8_Val,
           tmp.Tk9_Val,
           tmp.Tk10_Val,
           Location_Id
    INTO #tmpgross
    FROM
    (
        SELECT DISTINCT
               tcgross.Timecard_Gross_Id,
               #tmpkeys.idtimecard_header,
               COALESCE(tcgross.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num) AS idclient_prod_job_num,
               ISNULL(tcgross.Schedule_Occupation_Id, idScheduleOccupation) AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               payType.Is_Holiday,
               payType.Is_Vacation,
               payType.Is_Taxable,
               SUM(ISNULL(tcgross.G_Gross, 0)) AS pay_amount,
               ISNULL(tcgross.Tk1_Val, #tmpkeys.Tk1_Val) AS Tk1_Val,
               ISNULL(tcgross.Tk2_Val, #tmpkeys.Tk2_Val) AS Tk2_Val,
               ISNULL(tcgross.Tk3_Val, #tmpkeys.Tk3_Val) AS Tk3_Val,
               ISNULL(tcgross.Tk4_Val, #tmpkeys.Tk4_Val) AS Tk4_Val,
               ISNULL(tcgross.Tk5_Val, #tmpkeys.Tk5_Val) AS Tk5_Val,
               ISNULL(tcgross.Tk6_Val, #tmpkeys.Tk6_Val) AS Tk6_Val,
               ISNULL(tcgross.Tk7_Val, #tmpkeys.Tk7_Val) AS Tk7_Val,
               ISNULL(tcgross.Tk8_Val, #tmpkeys.Tk8_Val) AS Tk8_Val,
               ISNULL(tcgross.Tk9_Val, #tmpkeys.Tk9_Val) AS Tk9_Val,
               ISNULL(tcgross.Tk10_Val, #tmpkeys.Tk10_Val) AS Tk10_Val,
               ISNULL(tcgross.Location_Id, #tmpkeys.Location_Id) AS Location_Id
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
                   AND ISNULL(#tmpkeys.idScheduleOccupation, 0) = ISNULL(tcgross.Schedule_Occupation_Id, 0)
                   AND ISNULL(tcgross.Work_Start_Date, '') = ISNULL(#tmpkeys.min_work_date, '')
                   AND ISNULL(tcgross.Work_End_Date, '') = ISNULL(#tmpkeys.max_work_date, '')
                   AND ISNULL(tcgross.Tk1_Val, '') = ISNULL(#tmpkeys.Tk1_Val, '')
                   AND ISNULL(tcgross.Tk2_Val, '') = ISNULL(#tmpkeys.Tk2_Val, '')
                   AND ISNULL(tcgross.Tk3_Val, '') = ISNULL(#tmpkeys.Tk3_Val, '')
                   AND ISNULL(tcgross.Tk4_Val, '') = ISNULL(#tmpkeys.Tk4_Val, '')
                   AND ISNULL(tcgross.Tk5_Val, '') = ISNULL(#tmpkeys.Tk5_Val, '')
                   AND ISNULL(tcgross.Tk6_Val, '') = ISNULL(#tmpkeys.Tk6_Val, '')
                   AND ISNULL(tcgross.Tk7_Val, '') = ISNULL(#tmpkeys.Tk7_Val, '')
                   AND ISNULL(tcgross.Tk8_Val, '') = ISNULL(#tmpkeys.Tk8_Val, '')
                   AND ISNULL(tcgross.Tk9_Val, '') = ISNULL(#tmpkeys.Tk9_Val, '')
                   AND ISNULL(tcgross.Tk10_Val, '') = ISNULL(#tmpkeys.Tk10_Val, '')
                   AND ISNULL(tcgross.Location_Id, 0) = ISNULL(#tmpkeys.Location_Id, 0)
                   AND tcgross.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Pay_Type payType
                ON tcgross.Pay_Type_Id = payType.Pay_Type_Id
        GROUP BY COALESCE(tcgross.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num),
                 ISNULL(tcgross.Schedule_Occupation_Id, idScheduleOccupation),
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 ISNULL(tcgross.Tk1_Val, #tmpkeys.Tk1_Val),
                 ISNULL(tcgross.Tk2_Val, #tmpkeys.Tk2_Val),
                 ISNULL(tcgross.Tk3_Val, #tmpkeys.Tk3_Val),
                 ISNULL(tcgross.Tk4_Val, #tmpkeys.Tk4_Val),
                 ISNULL(tcgross.Tk5_Val, #tmpkeys.Tk5_Val),
                 ISNULL(tcgross.Tk6_Val, #tmpkeys.Tk6_Val),
                 ISNULL(tcgross.Tk7_Val, #tmpkeys.Tk7_Val),
                 ISNULL(tcgross.Tk8_Val, #tmpkeys.Tk8_Val),
                 ISNULL(tcgross.Tk9_Val, #tmpkeys.Tk9_Val),
                 ISNULL(tcgross.Tk10_Val, #tmpkeys.Tk10_Val),
                 tcgross.Timecard_Gross_Id,
                 idtimecard_header,
                 min_work_date,
                 max_work_date,
                 payType.Is_Holiday,
                 payType.Is_Vacation,
                 payType.Is_Taxable,
                 ISNULL(tcgross.Location_Id, #tmpkeys.Location_Id)
        UNION ALL
        SELECT DISTINCT
               tce.Timecard_Expense_Id,
               #tmpkeys.idtimecard_header,
               COALESCE(tce.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num) AS idclient_prod_job_num,
               ISNULL(tce.Schedule_Occupation_Id, #tmpkeys.idScheduleOccupation) AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tce.Is_Holiday,
               tce.Is_Vacation,
               tce.Is_Taxable,
               SUM(ISNULL(tce.Expense_Amount, 0)) pay_amount,
               ISNULL(tce.Tk1_Val, #tmpkeys.Tk1_Val) AS Tk1_Val,
               ISNULL(tce.Tk2_Val, #tmpkeys.Tk2_Val) AS Tk2_Val,
               ISNULL(tce.Tk3_Val, #tmpkeys.Tk3_Val) AS Tk3_Val,
               ISNULL(tce.Tk4_Val, #tmpkeys.Tk4_Val) AS Tk4_Val,
               ISNULL(tce.Tk5_Val, #tmpkeys.Tk5_Val) AS Tk5_Val,
               ISNULL(tce.Tk6_Val, #tmpkeys.Tk6_Val) AS Tk6_Val,
               ISNULL(tce.Tk7_Val, #tmpkeys.Tk7_Val) AS Tk7_Val,
               ISNULL(tce.Tk8_Val, #tmpkeys.Tk8_Val) AS Tk8_Val,
               ISNULL(tce.Tk9_Val, #tmpkeys.Tk9_Val) AS Tk9_Val,
               ISNULL(tce.Tk10_Val, #tmpkeys.Tk10_Val) AS Tk10_Val,
               ISNULL(tce.Location_Id, #tmpkeys.Location_Id) AS Location_Id
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tched
                ON #tmpkeys.idtimecard_header = tched.Timecard_Header_Id
                   AND tched.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation em
                ON em.Occupation_Id = tched.Occupation_Id
                   AND em.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Expense tce
                ON #tmpkeys.idtimecard_header = tce.Timecard_Header_Id
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(tce.Client_Prod_Job_Num_Id, 0)
                   AND ISNULL(#tmpkeys.idScheduleOccupation, 0) = COALESCE(
                                                                              tce.Schedule_Occupation_Id,
                                                                              em.Schedule_Occupation_Id,
                                                                              0
                                                                          )
                   AND ISNULL(#tmpkeys.min_work_date, '') = ISNULL(tce.Expense_Date, '')
                   AND ISNULL(tce.Tk1_Val, '') = ISNULL(#tmpkeys.Tk1_Val, '')
                   AND ISNULL(tce.Tk2_Val, '') = ISNULL(#tmpkeys.Tk2_Val, '')
                   AND ISNULL(tce.Tk3_Val, '') = ISNULL(#tmpkeys.Tk3_Val, '')
                   AND ISNULL(tce.Tk4_Val, '') = ISNULL(#tmpkeys.Tk4_Val, '')
                   AND ISNULL(tce.Tk5_Val, '') = ISNULL(#tmpkeys.Tk5_Val, '')
                   AND ISNULL(tce.Tk6_Val, '') = ISNULL(#tmpkeys.Tk6_Val, '')
                   AND ISNULL(tce.Tk7_Val, '') = ISNULL(#tmpkeys.Tk7_Val, '')
                   AND ISNULL(tce.Tk8_Val, '') = ISNULL(#tmpkeys.Tk8_Val, '')
                   AND ISNULL(tce.Tk9_Val, '') = ISNULL(#tmpkeys.Tk9_Val, '')
                   AND ISNULL(tce.Tk10_Val, '') = ISNULL(#tmpkeys.Tk10_Val, '')
                   AND ISNULL(tce.Location_Id, 0) = ISNULL(#tmpkeys.Location_Id, 0)
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        GROUP BY COALESCE(tce.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num),
                 ISNULL(tce.Schedule_Occupation_Id, #tmpkeys.idScheduleOccupation),
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 ISNULL(tce.Tk1_Val, #tmpkeys.Tk1_Val),
                 ISNULL(tce.Tk2_Val, #tmpkeys.Tk2_Val),
                 ISNULL(tce.Tk3_Val, #tmpkeys.Tk3_Val),
                 ISNULL(tce.Tk4_Val, #tmpkeys.Tk4_Val),
                 ISNULL(tce.Tk5_Val, #tmpkeys.Tk5_Val),
                 ISNULL(tce.Tk6_Val, #tmpkeys.Tk6_Val),
                 ISNULL(tce.Tk7_Val, #tmpkeys.Tk7_Val),
                 ISNULL(tce.Tk8_Val, #tmpkeys.Tk8_Val),
                 ISNULL(tce.Tk9_Val, #tmpkeys.Tk9_Val),
                 ISNULL(tce.Tk10_Val, #tmpkeys.Tk10_Val),
                 tce.Timecard_Expense_Id,
                 idtimecard_header,
                 min_work_date,
                 max_work_date,
                 tce.Is_Holiday,
                 tce.Is_Vacation,
                 tce.Is_Taxable,
                 ISNULL(tce.Location_Id, #tmpkeys.Location_Id)
        UNION ALL
        SELECT DISTINCT
               tco.Timecard_Other_Pay_Id,
               #tmpkeys.idtimecard_header,
               #tmpkeys.idclient_prod_job_num AS idclient_prod_job_num,
               ISNULL(tco.Schedule_Occupation_Id, #tmpkeys.idScheduleOccupation) AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tco.Is_Holiday,
               tco.Is_Vacation,
               tco.Is_Taxable,
               SUM(ISNULL(tco.Other_Pay_Total_Gross, 0)) pay_amount,
               ISNULL(tco.Tk1_Val, #tmpkeys.Tk1_Val) AS Tk1_Val,
               ISNULL(tco.Tk2_Val, #tmpkeys.Tk2_Val) AS Tk2_Val,
               ISNULL(tco.Tk3_Val, #tmpkeys.Tk3_Val) AS Tk3_Val,
               ISNULL(tco.Tk4_Val, #tmpkeys.Tk4_Val) AS Tk4_Val,
               ISNULL(tco.Tk5_Val, #tmpkeys.Tk5_Val) AS Tk5_Val,
               ISNULL(tco.Tk6_Val, #tmpkeys.Tk6_Val) AS Tk6_Val,
               ISNULL(tco.Tk7_Val, #tmpkeys.Tk7_Val) AS Tk7_Val,
               ISNULL(tco.Tk8_Val, #tmpkeys.Tk8_Val) AS Tk8_Val,
               ISNULL(tco.Tk9_Val, #tmpkeys.Tk9_Val) AS Tk9_Val,
               ISNULL(tco.Tk10_Val, #tmpkeys.Tk10_Val) AS Tk10_Val,
               #tmpkeys.Location_Id AS Location_Id
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tched
                ON #tmpkeys.idtimecard_header = tched.Timecard_Header_Id
                   AND tched.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Other_Pay tco
                ON #tmpkeys.idtimecard_header = tco.Timecard_Header_Id
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(tched.Client_Prod_Job_Num_Id, 0)
                   AND ISNULL(#tmpkeys.idScheduleOccupation, 0) = ISNULL(tco.Schedule_Occupation_Id, 0)
                   AND ISNULL(tco.Tk1_Val, '') = ISNULL(#tmpkeys.Tk1_Val, '')
                   AND ISNULL(tco.Tk2_Val, '') = ISNULL(#tmpkeys.Tk2_Val, '')
                   AND ISNULL(tco.Tk3_Val, '') = ISNULL(#tmpkeys.Tk3_Val, '')
                   AND ISNULL(tco.Tk4_Val, '') = ISNULL(#tmpkeys.Tk4_Val, '')
                   AND ISNULL(tco.Tk5_Val, '') = ISNULL(#tmpkeys.Tk5_Val, '')
                   AND ISNULL(tco.Tk6_Val, '') = ISNULL(#tmpkeys.Tk6_Val, '')
                   AND ISNULL(tco.Tk7_Val, '') = ISNULL(#tmpkeys.Tk7_Val, '')
                   AND ISNULL(tco.Tk8_Val, '') = ISNULL(#tmpkeys.Tk8_Val, '')
                   AND ISNULL(tco.Tk9_Val, '') = ISNULL(#tmpkeys.Tk9_Val, '')
                   AND ISNULL(tco.Tk10_Val, '') = ISNULL(#tmpkeys.Tk10_Val, '')
                   AND ISNULL(#tmpkeys.min_work_date, '') = ISNULL(tco.Other_Pay_Date, '')
                   --  AND ISNULL(tco.Location_Id,0) = ISNULL(#tmpkeys.Location_Id,0)
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        GROUP BY ISNULL(tco.Schedule_Occupation_Id, #tmpkeys.idScheduleOccupation),
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 ISNULL(tco.Tk1_Val, #tmpkeys.Tk1_Val),
                 ISNULL(tco.Tk2_Val, #tmpkeys.Tk2_Val),
                 ISNULL(tco.Tk3_Val, #tmpkeys.Tk3_Val),
                 ISNULL(tco.Tk4_Val, #tmpkeys.Tk4_Val),
                 ISNULL(tco.Tk5_Val, #tmpkeys.Tk5_Val),
                 ISNULL(tco.Tk6_Val, #tmpkeys.Tk6_Val),
                 ISNULL(tco.Tk7_Val, #tmpkeys.Tk7_Val),
                 ISNULL(tco.Tk8_Val, #tmpkeys.Tk8_Val),
                 ISNULL(tco.Tk9_Val, #tmpkeys.Tk9_Val),
                 ISNULL(tco.Tk10_Val, #tmpkeys.Tk10_Val),
                 tco.Timecard_Other_Pay_Id,
                 idtimecard_header,
                 idclient_prod_job_num,
                 min_work_date,
                 max_work_date,
                 tco.Is_Holiday,
                 tco.Is_Vacation,
                 tco.Is_Taxable,
                 #tmpkeys.Location_Id
    ) tmp
    GROUP BY tmp.idtimecard_header,
             tmp.idclient_prod_job_num,
             tmp.idScheduleOccupation,
             tmp.min_work_date,
             tmp.max_work_date,
             tmp.Tk1_Val,
             tmp.Tk2_Val,
             tmp.Tk3_Val,
             tmp.Tk4_Val,
             tmp.Tk5_Val,
             tmp.Tk6_Val,
             tmp.Tk7_Val,
             tmp.Tk8_Val,
             tmp.Tk9_Val,
             tmp.Tk10_Val,
             tmp.Location_Id;


    --
    -- billed taxes
    --
    INSERT #tmpbilling
    (
        idtimecard_header,
        idclient_prod_job_num,
        idScheduleOccupation,
        min_work_date,
        billing_state,
        tax_fica,
        tax_medi,
        tax_fui,
        tax_sui,
        tax_other,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val
    )
    SELECT #tmpkeys.idtimecard_header,
           COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num) AS idclient_prod_job_num,
           #tmpkeys.idScheduleOccupation,
           min_work_date,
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
           #tmpkeys.Tk1_Val,
           #tmpkeys.Tk2_Val,
           #tmpkeys.Tk3_Val,
           #tmpkeys.Tk4_Val,
           #tmpkeys.Tk5_Val,
           #tmpkeys.Tk6_Val,
           #tmpkeys.Tk7_Val,
           #tmpkeys.Tk8_Val,
           #tmpkeys.Tk9_Val,
           #tmpkeys.Tk10_Val
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Tax taxes
            ON #tmpkeys.idtimecard_header = taxes.Timecard_Header_Id
               AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(taxes.Client_Prod_Job_Num_Id, 0)
               AND ISNULL(#tmpkeys.idScheduleOccupation, 0) = ISNULL(taxes.Schedule_Occupation_Id, 0)
               AND #tmpkeys.min_work_date = taxes.Work_Date
               AND ISNULL(taxes.Tk1_Val, '') = ISNULL(#tmpkeys.Tk1_Val, '')
               AND ISNULL(taxes.Tk2_Val, '') = ISNULL(#tmpkeys.Tk2_Val, '')
               AND ISNULL(taxes.Tk3_Val, '') = ISNULL(#tmpkeys.Tk3_Val, '')
               AND ISNULL(taxes.Tk4_Val, '') = ISNULL(#tmpkeys.Tk4_Val, '')
               AND ISNULL(taxes.Tk5_Val, '') = ISNULL(#tmpkeys.Tk5_Val, '')
               AND ISNULL(taxes.Tk6_Val, '') = ISNULL(#tmpkeys.Tk6_Val, '')
               AND ISNULL(taxes.Tk7_Val, '') = ISNULL(#tmpkeys.Tk7_Val, '')
               AND ISNULL(taxes.Tk8_Val, '') = ISNULL(#tmpkeys.Tk8_Val, '')
               AND ISNULL(taxes.Tk9_Val, '') = ISNULL(#tmpkeys.Tk9_Val, '')
               AND ISNULL(taxes.Tk10_Val, '') = ISNULL(#tmpkeys.Tk10_Val, '')
               AND taxes.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Type taxType
            ON taxes.Tax_Type_Id = taxType.Tax_Type_Id
    GROUP BY COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num),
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
             END,
             idtimecard_header,
             idScheduleOccupation,
             #tmpkeys.Tk1_Val,
             #tmpkeys.Tk2_Val,
             #tmpkeys.Tk3_Val,
             #tmpkeys.Tk4_Val,
             #tmpkeys.Tk5_Val,
             #tmpkeys.Tk6_Val,
             #tmpkeys.Tk7_Val,
             #tmpkeys.Tk8_Val,
             #tmpkeys.Tk9_Val,
             #tmpkeys.Tk10_Val,
             min_work_date;


    --
    -- wc billing Deductions
    --

    MERGE INTO #tmpbilling AS tb
    USING
    (
        SELECT tk.idtimecard_header,
               COALESCE(wc.Client_Prod_Job_Num_Id, tk.idclient_prod_job_num) AS idclient_prod_job_num,
               tk.idScheduleOccupation,
               tk.min_work_date,
               CASE
                   WHEN wc.Tk_Work_State != '' THEN
                       wc.Tk_Work_State
                   ELSE
                       CASE
                           WHEN wc.Work_State != '' THEN
                               wc.Work_State
                           ELSE
                               wc.State
                       END
               END AS billing_state,
               tk.Tk1_Val,
               tk.Tk2_Val,
               tk.Tk3_Val,
               tk.Tk4_Val,
               tk.Tk5_Val,
               tk.Tk6_Val,
               tk.Tk7_Val,
               tk.Tk8_Val,
               tk.Tk9_Val,
               tk.Tk10_Val,
               SUM(ISNULL(wc.Amount, 0)) AS fee_wcomp
        FROM #tmpkeys tk
            INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
                ON tk.idtimecard_header = wc.Timecard_Header_Id
                   AND ISNULL(tk.idclient_prod_job_num, 0) = ISNULL(wc.Client_Prod_Job_Num_Id, 0)
                   AND ISNULL(wc.Schedule_Occupation_Id, 0) = ISNULL(tk.idScheduleOccupation, 0)
                   AND wc.Is_Deleted = 0
                   AND wc.Work_Date = tk.min_work_date
                   AND ISNULL(wc.Tk1_Val, '') = ISNULL(tk.Tk1_Val, '')
                   AND ISNULL(wc.Tk2_Val, '') = ISNULL(tk.Tk2_Val, '')
                   AND ISNULL(wc.Tk3_Val, '') = ISNULL(tk.Tk3_Val, '')
                   AND ISNULL(wc.Tk4_Val, '') = ISNULL(tk.Tk4_Val, '')
                   AND ISNULL(wc.Tk5_Val, '') = ISNULL(tk.Tk5_Val, '')
                   AND ISNULL(wc.Tk6_Val, '') = ISNULL(tk.Tk6_Val, '')
                   AND ISNULL(wc.Tk7_Val, '') = ISNULL(tk.Tk7_Val, '')
                   AND ISNULL(wc.Tk8_Val, '') = ISNULL(tk.Tk8_Val, '')
                   AND ISNULL(wc.Tk9_Val, '') = ISNULL(tk.Tk9_Val, '')
                   AND ISNULL(wc.Tk10_Val, '') = ISNULL(tk.Tk10_Val, '')
        GROUP BY tk.idtimecard_header,
                 COALESCE(wc.Client_Prod_Job_Num_Id, tk.idclient_prod_job_num),
                 tk.min_work_date,
                 tk.idScheduleOccupation,
                 tk.Tk1_Val,
                 tk.Tk2_Val,
                 tk.Tk3_Val,
                 tk.Tk4_Val,
                 tk.Tk5_Val,
                 tk.Tk6_Val,
                 tk.Tk7_Val,
                 tk.Tk8_Val,
                 tk.Tk9_Val,
                 tk.Tk10_Val,
                 CASE
                     WHEN wc.Tk_Work_State != '' THEN
                         wc.Tk_Work_State
                     ELSE
                         CASE
                             WHEN wc.Work_State != '' THEN
                                 wc.Work_State
                             ELSE
                                 wc.State
                         END
                 END
    ) AS CompFee_CTE
    ON tb.idtimecard_header = CompFee_CTE.idtimecard_header
       AND ISNULL(tb.idclient_prod_job_num, '') = ISNULL(CompFee_CTE.idclient_prod_job_num, '')
       AND tb.min_work_date = CompFee_CTE.min_work_date
       AND ISNULL(tb.idScheduleOccupation, '') = ISNULL(CompFee_CTE.idScheduleOccupation, '')
       AND ISNULL(tb.billing_state, '') = ISNULL(CompFee_CTE.billing_state, '')
       AND ISNULL(tb.Tk1_Val, '') = ISNULL(CompFee_CTE.Tk1_Val, '')
       AND ISNULL(tb.Tk2_Val, '') = ISNULL(CompFee_CTE.Tk2_Val, '')
       AND ISNULL(tb.Tk3_Val, '') = ISNULL(CompFee_CTE.Tk3_Val, '')
       AND ISNULL(tb.Tk4_Val, '') = ISNULL(CompFee_CTE.Tk4_Val, '')
       AND ISNULL(tb.Tk5_Val, '') = ISNULL(CompFee_CTE.Tk5_Val, '')
       AND ISNULL(tb.Tk6_Val, '') = ISNULL(CompFee_CTE.Tk6_Val, '')
       AND ISNULL(tb.Tk7_Val, '') = ISNULL(CompFee_CTE.Tk7_Val, '')
       AND ISNULL(tb.Tk8_Val, '') = ISNULL(CompFee_CTE.Tk8_Val, '')
       AND ISNULL(tb.Tk9_Val, '') = ISNULL(CompFee_CTE.Tk9_Val, '')
       AND ISNULL(tb.Tk10_Val, '') = ISNULL(CompFee_CTE.Tk10_Val, '')
    WHEN MATCHED THEN
        UPDATE SET tb.idclient_prod_job_num = CompFee_CTE.idclient_prod_job_num,
                   tb.idScheduleOccupation = CompFee_CTE.idScheduleOccupation,
                   tb.min_work_date = CompFee_CTE.min_work_date,
                   tb.billing_state = CompFee_CTE.billing_state,
                   tb.Tk1_Val = CompFee_CTE.Tk1_Val,
                   tb.Tk2_Val = CompFee_CTE.Tk2_Val,
                   tb.Tk3_Val = CompFee_CTE.Tk3_Val,
                   tb.Tk4_Val = CompFee_CTE.Tk4_Val,
                   tb.Tk5_Val = CompFee_CTE.Tk5_Val,
                   tb.Tk6_Val = CompFee_CTE.Tk6_Val,
                   tb.Tk7_Val = CompFee_CTE.Tk7_Val,
                   tb.Tk8_Val = CompFee_CTE.Tk8_Val,
                   tb.Tk9_Val = CompFee_CTE.Tk9_Val,
                   tb.Tk10_Val = CompFee_CTE.Tk10_Val,
                   tb.fee_wcomp = ISNULL(tb.fee_wcomp, 0) + CompFee_CTE.fee_wcomp
    WHEN NOT MATCHED THEN
        INSERT
        (
            idtimecard_header,
            idclient_prod_job_num,
            idScheduleOccupation,
            min_work_date,
            billing_state,
            fee_wcomp,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val
        )
        VALUES
        (CompFee_CTE.idtimecard_header, CompFee_CTE.idclient_prod_job_num, CompFee_CTE.idScheduleOccupation,
         CompFee_CTE.min_work_date, CompFee_CTE.billing_state, CompFee_CTE.fee_wcomp, CompFee_CTE.Tk1_Val,
         CompFee_CTE.Tk2_Val, CompFee_CTE.Tk3_Val, CompFee_CTE.Tk4_Val, CompFee_CTE.Tk5_Val, CompFee_CTE.Tk6_Val,
         CompFee_CTE.Tk7_Val, CompFee_CTE.Tk8_Val, CompFee_CTE.Tk9_Val, CompFee_CTE.Tk10_Val);




    --
    -- Billable Deductions
    --
    MERGE INTO #tmpbilling AS tb
    USING
    (
        SELECT tk.idtimecard_header,
               COALESCE(ded.Client_Prod_Job_Num_Id, tk.idclient_prod_job_num) AS idclient_prod_job_num,
               tk.idScheduleOccupation,
               tk.min_work_date,
               CASE
                   WHEN ded.Tk_Work_State != '' THEN
                       ded.Tk_Work_State
                   ELSE
                       CASE
                           WHEN ded.Work_State != '' THEN
                               ded.Work_State
                           ELSE
                               ISNULL(ded.State, 'HI')
                       END
               END AS billing_state,
               tk.Tk1_Val,
               tk.Tk2_Val,
               tk.Tk3_Val,
               tk.Tk4_Val,
               tk.Tk5_Val,
               tk.Tk6_Val,
               tk.Tk7_Val,
               tk.Tk8_Val,
               tk.Tk9_Val,
               tk.Tk10_Val,
               SUM(ISNULL(ded.Amount, 0)) AS fee_adv
        FROM #tmpkeys tk
            INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded
                ON tk.idtimecard_header = ded.Timecard_Header_Id
                   AND ISNULL(tk.idclient_prod_job_num, 0) = ISNULL(ded.Client_Prod_Job_Num_Id, 0)
                   AND ISNULL(ded.Schedule_Occupation_Id, '') = ISNULL(tk.idScheduleOccupation, '')
                   AND ded.Work_Date = tk.min_work_date
                   AND ISNULL(ded.Tk1_Val, '') = ISNULL(tk.Tk1_Val, '')
                   AND ISNULL(ded.Tk2_Val, '') = ISNULL(tk.Tk2_Val, '')
                   AND ISNULL(ded.Tk3_Val, '') = ISNULL(tk.Tk3_Val, '')
                   AND ISNULL(ded.Tk4_Val, '') = ISNULL(tk.Tk4_Val, '')
                   AND ISNULL(ded.Tk5_Val, '') = ISNULL(tk.Tk5_Val, '')
                   AND ISNULL(ded.Tk6_Val, '') = ISNULL(tk.Tk6_Val, '')
                   AND ISNULL(ded.Tk7_Val, '') = ISNULL(tk.Tk7_Val, '')
                   AND ISNULL(ded.Tk8_Val, '') = ISNULL(tk.Tk8_Val, '')
                   AND ISNULL(ded.Tk9_Val, '') = ISNULL(tk.Tk9_Val, '')
                   AND ISNULL(ded.Tk10_Val, '') = ISNULL(tk.Tk10_Val, '')
                   AND ded.Is_Deleted = 0
        GROUP BY tk.idtimecard_header,
                 COALESCE(ded.Client_Prod_Job_Num_Id, tk.idclient_prod_job_num),
                 tk.min_work_date,
                 tk.idScheduleOccupation,
                 tk.Tk1_Val,
                 tk.Tk2_Val,
                 tk.Tk3_Val,
                 tk.Tk4_Val,
                 tk.Tk5_Val,
                 tk.Tk6_Val,
                 tk.Tk7_Val,
                 tk.Tk8_Val,
                 tk.Tk9_Val,
                 tk.Tk10_Val,
                 CASE
                     WHEN ded.Tk_Work_State != '' THEN
                         ded.Tk_Work_State
                     ELSE
                         CASE
                             WHEN ded.Work_State != '' THEN
                                 ded.Work_State
                             ELSE
                                 ISNULL(ded.State, 'HI')
                         END
                 END
    ) AS AdvFee_CTE
    ON tb.idtimecard_header = AdvFee_CTE.idtimecard_header
       AND ISNULL(tb.idclient_prod_job_num, '') = ISNULL(AdvFee_CTE.idclient_prod_job_num, '')
       AND tb.min_work_date = AdvFee_CTE.min_work_date
       AND ISNULL(tb.idScheduleOccupation, '') = ISNULL(AdvFee_CTE.idScheduleOccupation, '')
       AND ISNULL(tb.billing_state, '') = ISNULL(AdvFee_CTE.billing_state, '')
       AND ISNULL(tb.Tk1_Val, '') = ISNULL(AdvFee_CTE.Tk1_Val, '')
       AND ISNULL(tb.Tk2_Val, '') = ISNULL(AdvFee_CTE.Tk2_Val, '')
       AND ISNULL(tb.Tk3_Val, '') = ISNULL(AdvFee_CTE.Tk3_Val, '')
       AND ISNULL(tb.Tk4_Val, '') = ISNULL(AdvFee_CTE.Tk4_Val, '')
       AND ISNULL(tb.Tk5_Val, '') = ISNULL(AdvFee_CTE.Tk5_Val, '')
       AND ISNULL(tb.Tk6_Val, '') = ISNULL(AdvFee_CTE.Tk6_Val, '')
       AND ISNULL(tb.Tk7_Val, '') = ISNULL(AdvFee_CTE.Tk7_Val, '')
       AND ISNULL(tb.Tk8_Val, '') = ISNULL(AdvFee_CTE.Tk8_Val, '')
       AND ISNULL(tb.Tk9_Val, '') = ISNULL(AdvFee_CTE.Tk9_Val, '')
       AND ISNULL(tb.Tk10_Val, '') = ISNULL(AdvFee_CTE.Tk10_Val, '')
    WHEN MATCHED THEN
        UPDATE SET tb.idclient_prod_job_num = AdvFee_CTE.idclient_prod_job_num,
                   tb.idScheduleOccupation = AdvFee_CTE.idScheduleOccupation,
                   tb.min_work_date = AdvFee_CTE.min_work_date,
                   tb.billing_state = AdvFee_CTE.billing_state,
                   tb.Tk1_Val = AdvFee_CTE.Tk1_Val,
                   tb.Tk2_Val = AdvFee_CTE.Tk2_Val,
                   tb.Tk3_Val = AdvFee_CTE.Tk3_Val,
                   tb.Tk4_Val = AdvFee_CTE.Tk4_Val,
                   tb.Tk5_Val = AdvFee_CTE.Tk5_Val,
                   tb.Tk6_Val = AdvFee_CTE.Tk6_Val,
                   tb.Tk7_Val = AdvFee_CTE.Tk7_Val,
                   tb.Tk8_Val = AdvFee_CTE.Tk8_Val,
                   tb.Tk9_Val = AdvFee_CTE.Tk9_Val,
                   tb.Tk10_Val = AdvFee_CTE.Tk10_Val,
                   tb.fee_adv = ISNULL(tb.fee_adv, 0) + AdvFee_CTE.fee_adv
    WHEN NOT MATCHED THEN
        INSERT
        (
            idtimecard_header,
            idclient_prod_job_num,
            idScheduleOccupation,
            min_work_date,
            billing_state,
            fee_adv,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val
        )
        VALUES
        (AdvFee_CTE.idtimecard_header, AdvFee_CTE.idclient_prod_job_num, AdvFee_CTE.idScheduleOccupation,
         AdvFee_CTE.min_work_date, AdvFee_CTE.billing_state, AdvFee_CTE.fee_adv, AdvFee_CTE.Tk1_Val,
         AdvFee_CTE.Tk2_Val, AdvFee_CTE.Tk3_Val, AdvFee_CTE.Tk4_Val, AdvFee_CTE.Tk5_Val, AdvFee_CTE.Tk6_Val,
         AdvFee_CTE.Tk7_Val, AdvFee_CTE.Tk8_Val, AdvFee_CTE.Tk9_Val, AdvFee_CTE.Tk10_Val);


    --
    -- FEES
    --


    MERGE INTO #tmpbilling AS tb
    USING
    (
        SELECT tk.idtimecard_header,
               COALESCE(fee.Client_Prod_Job_Num_Id, tk.idclient_prod_job_num) AS idclient_prod_job_num,
               tk.idScheduleOccupation,
               tk.min_work_date,
               CASE
                   WHEN fee.Tk_Work_State != '' THEN
                       fee.Tk_Work_State
                   ELSE
                       CASE
                           WHEN fee.Work_State != '' THEN
                               fee.Work_State
                           ELSE
                               fee.State
                       END
               END AS billing_state,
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
                          WHEN ISNULL(OHType.Overhead_Type, 'HAND') = 'HAND' THEN
                              ISNULL(fee.Amount, 0)
                          ELSE
                              0
                      END
                  ) AS fee_handling,
               tk.Tk1_Val,
               tk.Tk2_Val,
               tk.Tk3_Val,
               tk.Tk4_Val,
               tk.Tk5_Val,
               tk.Tk6_Val,
               tk.Tk7_Val,
               tk.Tk8_Val,
               tk.Tk9_Val,
               tk.Tk10_Val
        FROM #tmpkeys tk
            INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fee
                ON tk.idtimecard_header = fee.Timecard_Header_Id
                   AND ISNULL(tk.idclient_prod_job_num, 0) = COALESCE(fee.Client_Prod_Job_Num_Id, 0)
                   AND ISNULL(tk.idScheduleOccupation, 0) = ISNULL(fee.Schedule_Occupation_Id, 0)
                   AND ISNULL(tk.Tk1_Val, '') = ISNULL(fee.Tk1_Val, '')
                   AND ISNULL(tk.Tk2_Val, '') = ISNULL(fee.Tk2_Val, '')
                   AND ISNULL(tk.Tk3_Val, '') = ISNULL(fee.Tk3_Val, '')
                   AND ISNULL(tk.Tk4_Val, '') = ISNULL(fee.Tk4_Val, '')
                   AND ISNULL(tk.Tk5_Val, '') = ISNULL(fee.Tk5_Val, '')
                   AND ISNULL(tk.Tk6_Val, '') = ISNULL(fee.Tk6_Val, '')
                   AND ISNULL(tk.Tk7_Val, '') = ISNULL(fee.Tk7_Val, '')
                   AND ISNULL(tk.Tk8_Val, '') = ISNULL(fee.Tk8_Val, '')
                   AND ISNULL(tk.Tk9_Val, '') = ISNULL(fee.Tk9_Val, '')
                   AND ISNULL(tk.Tk10_Val, '') = ISNULL(fee.Tk10_Val, '')
                   AND fee.Is_Deleted = 0
                   AND fee.Work_Date = tk.min_work_date
            INNER JOIN CapsPay.Cf_Fee_Type feeType
                ON fee.Fee_Type_Id = feeType.Fee_Type_Id
            INNER JOIN CapsPay.Cc_Overhead_Type OHType
                ON feeType.Overhead_Type_Id = OHType.Overhead_Type_Id
        GROUP BY tk.idtimecard_header,
                 COALESCE(fee.Client_Prod_Job_Num_Id, tk.idclient_prod_job_num),
                 tk.idScheduleOccupation,
                 tk.min_work_date,
                 tk.Tk1_Val,
                 tk.Tk2_Val,
                 tk.Tk3_Val,
                 tk.Tk4_Val,
                 tk.Tk5_Val,
                 tk.Tk6_Val,
                 tk.Tk7_Val,
                 tk.Tk8_Val,
                 tk.Tk9_Val,
                 tk.Tk10_Val,
                 CASE
                     WHEN fee.Tk_Work_State != '' THEN
                         fee.Tk_Work_State
                     ELSE
                         CASE
                             WHEN fee.Work_State != '' THEN
                                 fee.Work_State
                             ELSE
                                 fee.State
                         END
                 END
    ) AS Fee_CTE
    ON tb.idtimecard_header = Fee_CTE.idtimecard_header
       AND ISNULL(tb.idclient_prod_job_num, '') = ISNULL(Fee_CTE.idclient_prod_job_num, '')
       AND tb.min_work_date = Fee_CTE.min_work_date
       AND ISNULL(tb.idScheduleOccupation, 0) = ISNULL(Fee_CTE.idScheduleOccupation, 0)
       AND ISNULL(tb.billing_state, '') = ISNULL(Fee_CTE.billing_state, '')
       AND ISNULL(tb.Tk1_Val, '') = ISNULL(Fee_CTE.Tk1_Val, '')
       AND ISNULL(tb.Tk2_Val, '') = ISNULL(Fee_CTE.Tk2_Val, '')
       AND ISNULL(tb.Tk3_Val, '') = ISNULL(Fee_CTE.Tk3_Val, '')
       AND ISNULL(tb.Tk4_Val, '') = ISNULL(Fee_CTE.Tk4_Val, '')
       AND ISNULL(tb.Tk5_Val, '') = ISNULL(Fee_CTE.Tk5_Val, '')
       AND ISNULL(tb.Tk6_Val, '') = ISNULL(Fee_CTE.Tk6_Val, '')
       AND ISNULL(tb.Tk7_Val, '') = ISNULL(Fee_CTE.Tk7_Val, '')
       AND ISNULL(tb.Tk8_Val, '') = ISNULL(Fee_CTE.Tk8_Val, '')
       AND ISNULL(tb.Tk9_Val, '') = ISNULL(Fee_CTE.Tk9_Val, '')
       AND ISNULL(tb.Tk10_Val, '') = ISNULL(Fee_CTE.Tk10_Val, '')
    WHEN MATCHED THEN
        UPDATE SET tb.idclient_prod_job_num = Fee_CTE.idclient_prod_job_num,
                   tb.idScheduleOccupation = Fee_CTE.idScheduleOccupation,
                   tb.min_work_date = Fee_CTE.min_work_date,
                   tb.billing_state = Fee_CTE.billing_state,
                   tb.Tk1_Val = Fee_CTE.Tk1_Val,
                   tb.Tk2_Val = Fee_CTE.Tk2_Val,
                   tb.Tk3_Val = Fee_CTE.Tk3_Val,
                   tb.Tk4_Val = Fee_CTE.Tk4_Val,
                   tb.Tk5_Val = Fee_CTE.Tk5_Val,
                   tb.Tk6_Val = Fee_CTE.Tk6_Val,
                   tb.Tk7_Val = Fee_CTE.Tk7_Val,
                   tb.Tk8_Val = Fee_CTE.Tk8_Val,
                   tb.Tk9_Val = Fee_CTE.Tk9_Val,
                   tb.Tk10_Val = Fee_CTE.Tk10_Val,
                   tb.fee_handling = ISNULL(tb.fee_handling, 0) + Fee_CTE.fee_handling,
                   tb.fee_other = ISNULL(tb.fee_other, 0) + Fee_CTE.fee_other
    WHEN NOT MATCHED THEN
        INSERT
        (
            idtimecard_header,
            idclient_prod_job_num,
            idScheduleOccupation,
            min_work_date,
            billing_state,
            fee_other,
            fee_handling,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val
        )
        VALUES
        (Fee_CTE.idtimecard_header, Fee_CTE.idclient_prod_job_num, Fee_CTE.idScheduleOccupation, Fee_CTE.min_work_date,
         Fee_CTE.billing_state, Fee_CTE.fee_other, Fee_CTE.fee_handling, Fee_CTE.Tk1_Val, Fee_CTE.Tk2_Val,
         Fee_CTE.Tk3_Val, Fee_CTE.Tk4_Val, Fee_CTE.Tk5_Val, Fee_CTE.Tk6_Val, Fee_CTE.Tk7_Val, Fee_CTE.Tk8_Val,
         Fee_CTE.Tk9_Val, Fee_CTE.Tk10_Val);


    -- UNION FRINGES
    MERGE INTO #tmpbilling AS tb
    USING
    (
        SELECT tk.idtimecard_header,
               COALESCE(fringe.Client_Prod_Job_Num_Id, tk.idclient_prod_job_num) AS idclient_prod_job_num,
               tk.idScheduleOccupation,
               tk.min_work_date,
               loc.Loc_State AS billing_state,
               SUM(   CASE
                          WHEN frType.Is_Vacation = 0
                               AND frType.Is_Holiday = 0 THEN
                              ISNULL(fringe.Fringe_Amount, 0)
                          ELSE
                              0
                      END
                  ) AS fee_phw,
               tk.Tk1_Val,
               tk.Tk2_Val,
               tk.Tk3_Val,
               tk.Tk4_Val,
               tk.Tk5_Val,
               tk.Tk6_Val,
               tk.Tk7_Val,
               tk.Tk8_Val,
               tk.Tk9_Val,
               tk.Tk10_Val
        FROM #tmpkeys tk
            INNER JOIN CapsPay.Tc_Timecard_Day tcDay
                ON tk.idtimecard_header = tcDay.Timecard_Header_Id
                   AND tk.min_work_date = tcDay.G_Date
            INNER JOIN CapsPay.Tc_Fringe fringe
                ON tcDay.Timecard_Header_Id = fringe.Timecard_Header_Id
                   AND ISNULL(tk.idclient_prod_job_num, 0) = COALESCE(fringe.Client_Prod_Job_Num_Id, 0)
                   AND ISNULL(tk.idScheduleOccupation, 0) = ISNULL(fringe.Schedule_Occupation_Id, 0)
                   AND ISNULL(tk.Tk1_Val, '') = ISNULL(fringe.Tk1_Val, '')
                   AND ISNULL(tk.Tk2_Val, '') = ISNULL(fringe.Tk2_Val, '')
                   AND ISNULL(tk.Tk3_Val, '') = ISNULL(fringe.Tk3_Val, '')
                   AND ISNULL(tk.Tk4_Val, '') = ISNULL(fringe.Tk4_Val, '')
                   AND ISNULL(tk.Tk5_Val, '') = ISNULL(fringe.Tk5_Val, '')
                   AND ISNULL(tk.Tk6_Val, '') = ISNULL(fringe.Tk6_Val, '')
                   AND ISNULL(tk.Tk7_Val, '') = ISNULL(fringe.Tk7_Val, '')
                   AND ISNULL(tk.Tk8_Val, '') = ISNULL(fringe.Tk8_Val, '')
                   AND ISNULL(tk.Tk9_Val, '') = ISNULL(fringe.Tk9_Val, '')
                   AND ISNULL(tk.Tk10_Val, '') = ISNULL(fringe.Tk10_Val, '')
                   AND fringe.Timecard_Day_Id = tcDay.Timecard_Day_Id
                   AND fringe.Is_Deleted = 0
            INNER JOIN CapsPay.Fr_Fringe_Line frLine
                ON fringe.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
                   AND frLine.Is_Bill_To_Client = 1
                   AND frLine.Is_Info_Only = 0
            INNER JOIN CapsPay.Fr_Fringe_Type frType
                ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
            INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                ON tk.idtimecard_header = tcHed.Timecard_Header_Id
                   AND tcHed.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON ISNULL(tcDay.Location_Id, tcHed.Location_Id) = loc.Location_Id
                   AND loc.Is_Deleted = 0
        GROUP BY COALESCE(fringe.Client_Prod_Job_Num_Id, tk.idclient_prod_job_num),
                 tk.idtimecard_header,
                 tk.idScheduleOccupation,
                 loc.Loc_State,
                 tk.min_work_date,
                 tk.Tk1_Val,
                 tk.Tk2_Val,
                 tk.Tk3_Val,
                 tk.Tk4_Val,
                 tk.Tk5_Val,
                 tk.Tk6_Val,
                 tk.Tk7_Val,
                 tk.Tk8_Val,
                 tk.Tk9_Val,
                 tk.Tk10_Val
    ) AS Fringe_CTE
    ON tb.idtimecard_header = Fringe_CTE.idtimecard_header
       AND ISNULL(tb.idclient_prod_job_num, '') = ISNULL(Fringe_CTE.idclient_prod_job_num, '')
       AND tb.min_work_date = Fringe_CTE.min_work_date
       AND ISNULL(tb.idScheduleOccupation, 0) = ISNULL(Fringe_CTE.idScheduleOccupation, 0)
       AND ISNULL(tb.billing_state, '') = ISNULL(Fringe_CTE.billing_state, '')
       AND ISNULL(tb.Tk1_Val, '') = ISNULL(Fringe_CTE.Tk1_Val, '')
       AND ISNULL(tb.Tk2_Val, '') = ISNULL(Fringe_CTE.Tk2_Val, '')
       AND ISNULL(tb.Tk3_Val, '') = ISNULL(Fringe_CTE.Tk3_Val, '')
       AND ISNULL(tb.Tk4_Val, '') = ISNULL(Fringe_CTE.Tk4_Val, '')
       AND ISNULL(tb.Tk5_Val, '') = ISNULL(Fringe_CTE.Tk5_Val, '')
       AND ISNULL(tb.Tk6_Val, '') = ISNULL(Fringe_CTE.Tk6_Val, '')
       AND ISNULL(tb.Tk7_Val, '') = ISNULL(Fringe_CTE.Tk7_Val, '')
       AND ISNULL(tb.Tk8_Val, '') = ISNULL(Fringe_CTE.Tk8_Val, '')
       AND ISNULL(tb.Tk9_Val, '') = ISNULL(Fringe_CTE.Tk9_Val, '')
       AND ISNULL(tb.Tk10_Val, '') = ISNULL(Fringe_CTE.Tk10_Val, '')
    WHEN MATCHED THEN
        UPDATE SET tb.idclient_prod_job_num = Fringe_CTE.idclient_prod_job_num,
                   tb.idScheduleOccupation = Fringe_CTE.idScheduleOccupation,
                   tb.min_work_date = Fringe_CTE.min_work_date,
                   tb.billing_state = Fringe_CTE.billing_state,
                   tb.fee_phw = ISNULL(tb.fee_phw, 0) + Fringe_CTE.fee_phw,
                   tb.Tk1_Val = Fringe_CTE.Tk1_Val,
                   tb.Tk2_Val = Fringe_CTE.Tk2_Val,
                   tb.Tk3_Val = Fringe_CTE.Tk3_Val,
                   tb.Tk4_Val = Fringe_CTE.Tk4_Val,
                   tb.Tk5_Val = Fringe_CTE.Tk5_Val,
                   tb.Tk6_Val = Fringe_CTE.Tk6_Val,
                   tb.Tk7_Val = Fringe_CTE.Tk7_Val,
                   tb.Tk8_Val = Fringe_CTE.Tk8_Val,
                   tb.Tk9_Val = Fringe_CTE.Tk9_Val,
                   tb.Tk10_Val = Fringe_CTE.Tk10_Val
    WHEN NOT MATCHED THEN
        INSERT
        (
            idtimecard_header,
            idclient_prod_job_num,
            idScheduleOccupation,
            min_work_date,
            billing_state,
            fee_phw,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val
        )
        VALUES
        (Fringe_CTE.idtimecard_header, Fringe_CTE.idclient_prod_job_num, Fringe_CTE.idScheduleOccupation,
         Fringe_CTE.min_work_date, Fringe_CTE.billing_state, Fringe_CTE.fee_phw, Fringe_CTE.Tk1_Val,
         Fringe_CTE.Tk2_Val, Fringe_CTE.Tk3_Val, Fringe_CTE.Tk4_Val, Fringe_CTE.Tk5_Val, Fringe_CTE.Tk6_Val,
         Fringe_CTE.Tk7_Val, Fringe_CTE.Tk8_Val, Fringe_CTE.Tk9_Val, Fringe_CTE.Tk10_Val);





    --
    --Batch Fees
    --
    SELECT DISTINCT
           tch.Batch_Id,
           tmp.idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idScheduleOccupation,
           tmp.min_work_date,
           tmp.Location_Id
    INTO #tmpkeysbatch
    FROM #tmpkeys tmp
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tmp.idtimecard_header = tch.Timecard_Header_Id
               AND tch.Is_Deleted = 0;

    SELECT tch.Timecard_Header_Id,
           proj.Client_Id AS idclient,
           batch.Invoice_Id AS idinvoice,
           cliProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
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
            ON #tmpkeysbatch.Batch_Id = batch.Batch_Id
               AND batch.Is_Deleted = 0
               AND batch.Location_Id = #tmpkeysbatch.Location_Id
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = batch.Batch_Id
               AND tch.Location_Id = batch.Location_Id
               AND tch.Is_Deleted = 0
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
    GROUP BY proj.Client_Id,
             batch.Invoice_Id,
             cliProd.Client_Prod_Job_Num_Id,
             feeType.Fee_Type,
             feeType.Description,
             tch.Timecard_Header_Id;









    -----------------------------------------------------------
    SELECT billing.idtimecard_header,
           billing.idclient_prod_job_num,
           billing.idScheduleOccupation,
           NULL AS billing_states,
           billing.min_work_date,
           billing.Tk1_Val,
           billing.Tk2_Val,
           billing.Tk3_Val,
           billing.Tk4_Val,
           billing.Tk5_Val,
           billing.Tk6_Val,
           billing.Tk7_Val,
           billing.Tk8_Val,
           billing.Tk9_Val,
           billing.Tk10_Val,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fica, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_medi, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fui, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_sui, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0)))
           + SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS fee_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling
    INTO #temp_1
    FROM #tmpbilling billing
    GROUP BY billing.idtimecard_header,
             billing.idclient_prod_job_num,
             billing.idScheduleOccupation,
             billing.min_work_date,
             billing.Tk1_Val,
             billing.Tk2_Val,
             billing.Tk3_Val,
             billing.Tk4_Val,
             billing.Tk5_Val,
             billing.Tk6_Val,
             billing.Tk7_Val,
             billing.Tk8_Val,
             billing.Tk9_Val,
             billing.Tk10_Val;








    -----------------------------------------------------------
    SELECT pcGross.idtimecard_header,
           pcGross.idclient_prod_job_num,
           pcGross.idScheduleOccupation,
           pcGross.min_work_date AS min_work_date,
           pcGross.Tk1_Val,
           pcGross.Tk2_Val,
           pcGross.Tk3_Val,
           pcGross.Tk4_Val,
           pcGross.Tk5_Val,
           pcGross.Tk6_Val,
           pcGross.Tk7_Val,
           pcGross.Tk8_Val,
           pcGross.Tk9_Val,
           pcGross.Tk10_Val,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.vac_gross, 0))) AS vac_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross
    INTO #temp_2
    FROM #tmpgross pcGross
    GROUP BY pcGross.idtimecard_header,
             pcGross.idclient_prod_job_num,
             pcGross.idScheduleOccupation,
             pcGross.min_work_date,
             pcGross.Tk1_Val,
             pcGross.Tk2_Val,
             pcGross.Tk3_Val,
             pcGross.Tk4_Val,
             pcGross.Tk5_Val,
             pcGross.Tk6_Val,
             pcGross.Tk7_Val,
             pcGross.Tk8_Val,
             pcGross.Tk9_Val,
             pcGross.Tk10_Val;





    ----------------------------------------------------------
    SELECT billing.idinvoice,
           billing.idclient_prod_job_num,
           billing.fee_description,
           billing.Timecard_Header_Id,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS batchtaxFICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS batchtaxMEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS batchtaxFUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS batchtaxSUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS batchWComp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS batchPHW,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS batchVAC,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS batchADV,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0)) + ISNULL(billing.tax_other, 0)) AS batchOther,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS batchHandling
    INTO #temp_3
    FROM #tmpbatchfees billing
    GROUP BY billing.idinvoice,
             billing.idclient_prod_job_num,
             billing.fee_description,
             billing.Timecard_Header_Id;






    DROP TABLE IF EXISTS #final_result;
    SELECT tmp.idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idScheduleOccupation,
           tmp.min_work_date,
           tmp.max_work_date,
           tmp.Location_Id,
           tmp.Work_State,
           tmp.country,
           tmp.state,
           tgross.taxable_gross,
           tgross.nontaxable_gross,
           tgross.corp_gross,
           tgross.vac_gross,
           tgross.total_gross,
           billing.tax_FICA,
           billing.tax_MEDI,
           billing.tax_FUI,
           billing.tax_SUI,
           billing.fee_wcomp,
           billing.fee_phw,
           billing.fee_vac,
           billing.fee_adv,
           billing.fee_other,
           billing.fee_handling,
           billing.Tk1_Val,
           billing.Tk2_Val,
           billing.Tk3_Val,
           billing.Tk4_Val,
           billing.Tk5_Val,
           billing.Tk6_Val,
           billing.Tk7_Val,
           billing.Tk8_Val,
           billing.Tk9_Val,
           billing.Tk10_Val
    INTO #final_result
    FROM #tmpkeys tmp
        JOIN #temp_2 tgross
            ON tgross.idtimecard_header = tmp.idtimecard_header
               AND ISNULL(tgross.idScheduleOccupation, 0) = ISNULL(tmp.idScheduleOccupation, 0)
               AND ISNULL(tgross.min_work_date, '') = ISNULL(tmp.min_work_date, '')
               AND ISNULL(tgross.idclient_prod_job_num, 0) = ISNULL(tmp.idclient_prod_job_num, 0)
               AND ISNULL(tgross.Tk1_Val, '') = ISNULL(tmp.Tk1_Val, '')
               AND ISNULL(tgross.Tk2_Val, '') = ISNULL(tmp.Tk2_Val, '')
               AND ISNULL(tgross.Tk3_Val, '') = ISNULL(tmp.Tk3_Val, '')
               AND ISNULL(tgross.Tk4_Val, '') = ISNULL(tmp.Tk4_Val, '')
               AND ISNULL(tgross.Tk5_Val, '') = ISNULL(tmp.Tk5_Val, '')
               AND ISNULL(tgross.Tk6_Val, '') = ISNULL(tmp.Tk6_Val, '')
               AND ISNULL(tgross.Tk7_Val, '') = ISNULL(tmp.Tk7_Val, '')
               AND ISNULL(tgross.Tk8_Val, '') = ISNULL(tmp.Tk8_Val, '')
               AND ISNULL(tgross.Tk9_Val, '') = ISNULL(tmp.Tk9_Val, '')
               AND ISNULL(tgross.Tk10_Val, '') = ISNULL(tmp.Tk10_Val, '')
        LEFT JOIN #temp_1 billing
            ON billing.idtimecard_header = tgross.idtimecard_header
               AND ISNULL(billing.idclient_prod_job_num, 0) = ISNULL(tgross.idclient_prod_job_num, 0)
               AND ISNULL(billing.idScheduleOccupation, 0) = ISNULL(tgross.idScheduleOccupation, 0)
               AND ISNULL(billing.min_work_date, '') = ISNULL(tgross.min_work_date, '')
               AND ISNULL(billing.Tk1_Val, '') = ISNULL(tgross.Tk1_Val, '')
               AND ISNULL(billing.Tk2_Val, '') = ISNULL(tgross.Tk2_Val, '')
               AND ISNULL(billing.Tk3_Val, '') = ISNULL(tgross.Tk3_Val, '')
               AND ISNULL(billing.Tk4_Val, '') = ISNULL(tgross.Tk4_Val, '')
               AND ISNULL(billing.Tk5_Val, '') = ISNULL(tgross.Tk5_Val, '')
               AND ISNULL(billing.Tk6_Val, '') = ISNULL(tgross.Tk6_Val, '')
               AND ISNULL(billing.Tk7_Val, '') = ISNULL(tgross.Tk7_Val, '')
               AND ISNULL(billing.Tk8_Val, '') = ISNULL(tgross.Tk8_Val, '')
               AND ISNULL(billing.Tk9_Val, '') = ISNULL(tgross.Tk9_Val, '')
               AND ISNULL(billing.Tk10_Val, '') = ISNULL(tgross.Tk10_Val, '');


    --  ------------------
    --  output table
    --  ------------------
    CREATE TABLE #tmp_result
    (
        [idclient_prod_job_num] BIGINT,
        [idtimecard_header] BIGINT,
        [idScheduleOccupation] INT,
        [min_work_date] DATE,
        [max_work_date] DATE,
        [Location_Id] INT,
        [Work_State] VARCHAR(50),
        [country] VARCHAR(50),
        [state] VARCHAR(50),
        [Tk1_Val] VARCHAR(20),
        [Tk2_Val] VARCHAR(20),
        [Tk3_Val] VARCHAR(20),
        [Tk4_Val] VARCHAR(20),
        [Tk5_Val] VARCHAR(20),
        [Tk6_Val] VARCHAR(20),
        [Tk7_Val] VARCHAR(20),
        [Tk8_Val] VARCHAR(20),
        [Tk9_Val] VARCHAR(20),
        [Tk10_Val] VARCHAR(20),
        [taxable_gross] DECIMAL(38, 2),
        [nontaxable_gross] DECIMAL(38, 2),
        [corp_gross] DECIMAL(38, 2),
        [vac_gross] DECIMAL(38, 2),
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
        [fee_handling] DECIMAL(38, 2),
        batchtaxFICA DECIMAL(38, 2)
            DEFAULT 0.00,
        batchtaxMEDI DECIMAL(38, 2)
            DEFAULT 0.00,
        batchtaxFUI DECIMAL(38, 2)
            DEFAULT 0.00,
        batchtaxSUI DECIMAL(38, 2)
            DEFAULT 0.00,
        batchWComp DECIMAL(38, 2)
            DEFAULT 0.00,
        batchPHW DECIMAL(38, 2)
            DEFAULT 0.00,
        batchVAC DECIMAL(38, 2)
            DEFAULT 0.00,
        batchADV DECIMAL(38, 2)
            DEFAULT 0.00,
        batchOther DECIMAL(38, 2)
            DEFAULT 0.00,
        batchHandling DECIMAL(38, 2)
            DEFAULT 0.00
    );




    INSERT INTO #tmp_result
    (
        idclient_prod_job_num,
        idtimecard_header,
        idScheduleOccupation,
        min_work_date,
        max_work_date,
        Location_Id,
        Work_State,
        country,
        state,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val,
        taxable_gross,
        nontaxable_gross,
        corp_gross,
        vac_gross,
        total_gross,
        tax_FICA,
        tax_MEDI,
        tax_FUI,
        tax_SUI,
        fee_wcomp,
        fee_phw,
        fee_vac,
        fee_adv,
        fee_other,
        fee_handling
    )
    SELECT idclient_prod_job_num,
           idtimecard_header,
           idScheduleOccupation,
           min_work_date,
           max_work_date,
           Location_Id,
           Work_State,
           country,
           state,
           Tk1_Val,
           Tk2_Val,
           Tk3_Val,
           Tk4_Val,
           Tk5_Val,
           Tk6_Val,
           Tk7_Val,
           Tk8_Val,
           Tk9_Val,
           Tk10_Val,
           SUM(ISNULL(taxable_gross, 0.00)) AS taxable_gross,
           SUM(ISNULL(nontaxable_gross, 0.00)) AS nontaxable_gross,
           SUM(ISNULL(corp_gross, 0.00)) AS corp_gross,
           SUM(ISNULL(vac_gross, 0.00)) AS vac_gross,
           SUM(ISNULL(total_gross, 0.00)) AS total_gross,
           SUM(ISNULL(tax_FICA, 0.00)) AS tax_FICA,
           SUM(ISNULL(tax_MEDI, 0.00)) AS tax_MEDI,
           SUM(ISNULL(tax_FUI, 0.00)) AS tax_FUI,
           SUM(ISNULL(tax_SUI, 0.00)) AS tax_SUI,
           SUM(ISNULL(fee_wcomp, 0.00)) AS fee_wcomp,
           SUM(ISNULL(fee_phw, 0.00)) AS fee_phw,
           SUM(ISNULL(fee_vac, 0.00)) AS fee_vac,
           SUM(ISNULL(fee_adv, 0.00)) AS fee_adv,
           SUM(ISNULL(fee_other, 0.00)) AS fee_other,
           SUM(ISNULL(fee_handling, 0.00)) AS fee_handling
    FROM #final_result
    GROUP BY idclient_prod_job_num,
             idtimecard_header,
             idScheduleOccupation,
             min_work_date,
             max_work_date,
             Location_Id,
             country,
             state,
             Work_State,
             Tk1_Val,
             Tk2_Val,
             Tk3_Val,
             Tk4_Val,
             Tk5_Val,
             Tk6_Val,
             Tk7_Val,
             Tk8_Val,
             Tk9_Val,
             Tk10_Val;

    ---update billing feees---
    UPDATE t
    SET t.batchtaxFICA = ISNULL(tt.batchtaxFICA, 0.00),
        t.batchtaxMEDI = ISNULL(tt.batchtaxMEDI, 0.00),
        t.batchtaxFUI = ISNULL(tt.batchtaxFUI, 0.00),
        t.batchtaxSUI = ISNULL(tt.batchtaxSUI, 0.00),
        t.batchWComp = ISNULL(tt.batchWComp, 0.00),
        t.batchPHW = ISNULL(tt.batchPHW, 0.00),
        t.batchVAC = ISNULL(tt.batchVAC, 0.00),
        t.batchADV = ISNULL(tt.batchADV, 0.00),
        t.batchOther = ISNULL(tt.batchOther, 0.00),
        t.batchHandling = ISNULL(tt.batchHandling, 0.00)
    FROM #tmp_result t
        JOIN #temp_3 tt
            ON t.idtimecard_header = tt.Timecard_Header_Id;

    DROP TABLE IF EXISTS #consolidated;
    SELECT idclient_prod_job_num,
           idtimecard_header,
           idScheduleOccupation,
           min_work_date,
           max_work_date,
           result.Location_Id,
           Work_State,
           result.Tk1_Val,
           result.Tk2_Val,
           result.Tk3_Val,
           result.Tk4_Val,
           result.Tk5_Val,
           result.Tk6_Val,
           result.Tk7_Val,
           result.Tk8_Val,
           result.Tk9_Val,
           result.Tk10_Val,
           taxable_gross,
           SUM(total_gross + tax_FICA + tax_MEDI + tax_FUI + tax_SUI + fee_wcomp + fee_phw + vac_gross + fee_vac
               + fee_adv + fee_other + fee_handling
              --+ batchtaxFICA + batchtaxMEDI + batchtaxFUI + batchtaxSUI + batchWComp
              --         + batchPHW + batchVAC + batchADV + batchOther + batchHandling
              ) AS amount_billed_on,
           result.country,
           result.state
    INTO #consolidated
    FROM #tmp_result result
    GROUP BY idclient_prod_job_num,
             idtimecard_header,
             idScheduleOccupation,
             min_work_date,
             max_work_date,
             Work_State,
             result.Location_Id,
             taxable_gross,
             result.country,
             result.state,
             result.Tk1_Val,
             result.Tk2_Val,
             result.Tk3_Val,
             result.Tk4_Val,
             result.Tk5_Val,
             result.Tk6_Val,
             result.Tk7_Val,
             result.Tk8_Val,
             result.Tk9_Val,
             result.Tk10_Val;



    DROP TABLE IF EXISTS #nonsymlistcalconinvoice;
    SELECT DISTINCT
           ptns.Tax_Type_Id,
           ptnsloc.Location_Id,
           pt.Description,
           pt.Tax_Type,
           ptns.Tax_Rate,
           ptns.Is_Tax_Relief,
           --   nonemp.Employee_Type_Id,
           pt.Country,
           ptns.Calc_By
    INTO #nonsymlistcalconinvoice
    FROM CapsPay.Pr_Tax_Non_Symmetry ptns
        LEFT JOIN CapsPay.Pr_Tax_Non_Symmetry_Location ptnsloc
            ON ptnsloc.Tax_Non_Symmetry_Id = ptns.Tax_Non_Symmetry_Id
               AND ptnsloc.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Type pt
            ON pt.Tax_Type_Id = ptns.Tax_Type_Id
               AND pt.Is_Deleted = 0
    --JOIN CapsPay.Pr_Tax_Non_Symmetry_Employee_Type nonemp
    --    ON nonemp.Tax_Non_Symmetry_Id = ptns.Tax_Non_Symmetry_Id
    --       AND nonemp.Is_Deleted = 0
    WHERE ptns.Is_Calc_On_Invoice_Amount = 1
          AND ptns.Is_Deleted = 0;

    SELECT DISTINCT
           Tax.Timecard_Billing_Tax_Id
    INTO #tmpDeleteRerunningRecords
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Billing_Tax Tax
            ON Tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND Tax.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Non_Symmetry PTNS
            ON Tax.Tax_Type_Id = PTNS.Tax_Type_Id
               AND PTNS.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Non_Symmetry_Location loc
            ON loc.Tax_Non_Symmetry_Id = PTNS.Tax_Non_Symmetry_Id
               AND loc.Is_Deleted = 0
    --         LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
    --             ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
    --                AND tcha.Is_Deleted = 0
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ps.Is_Deleted = 0
          AND PTNS.Is_Active = 1
          AND PTNS.Is_Calc_On_Invoice_Amount = 1;

    --    /* Mark as Deleted when rerunning invoice */
    --    UPDATE TAX
    --    SET TAX.Is_Deleted = 1
    --    FROM CapsPay.Tc_Timecard_Billing_Tax TAX
    --        INNER JOIN ##tmpDeleteRerunningRecords keys
    --            ON keys.Timecard_Billing_Tax_Id = TAX.Timecard_Billing_Tax_Id
    --and tax.Is_Deleted = 0;

    --INSERT INTO CapsPay.Tc_Timecard_Billing_Tax
    --(
    --    Timecard_Header_Id,
    --    Tax_Type_Id,
    --    Schedule_Occupation_Id,
    --    Work_Date,
    --    Work_State,
    --    Is_Flat,
    --    Amount_Billed_On,
    --    Taxable_Amount,
    --    Tax_Rate,
    --    Calc_By,
    --    Amount,
    --    Description,
    --    Country,
    --    State,
    --    Client_Prod_Job_Num_Id,
    --    Tk1_Val_Fringe,
    --    Tk1_Val,
    --    Tk2_Val,
    --    Tk3_Val,
    --    Tk4_Val,
    --    Tk5_Val,
    --    Tk6_Val,
    --    Tk7_Val,
    --    Tk8_Val,
    --    Tk9_Val,
    --    Tk10_Val,
    --    Tk_Work_State,
    --    Tax_Type,
    --    Is_Deleted,
    --    Update_Count,
    --    Created_On,
    --    Updated_On,
    --    Updated_By,
    --    Temp_Id,
    --    Is_Tax_Relief
    --)

    SELECT DISTINCT
           result.idtimecard_header AS Timecard_Header_Id,
           nsf.Tax_Type_Id,
           result.idScheduleOccupation AS Schedule_Occupation_Id,
           result.min_work_date AS Work_Date,
           result.Work_State AS Work_State,
           0 AS Is_Flat,
           ISNULL(result.amount_billed_on, 0.00) AS Amount_Billed_On,
           ISNULL(result.taxable_gross, 0.00) AS Taxable_Amount,
           nsf.Tax_Rate AS Tax_Rate,
           IIF(nsf.Calc_By LIKE 'p%', '%', nsf.Calc_By) AS Calc_By,
           ISNULL((result.amount_billed_on * nsf.Tax_Rate) / 100, 0.00) AS Amount,
           nsf.Description AS Description,
           result.country AS Country,
           result.state AS State,
           result.idclient_prod_job_num AS Client_Prod_Job_Num_Id,
           NULL AS Tk1_Val_Fringe,
           result.Tk1_Val,
           result.Tk2_Val,
           result.Tk3_Val,
           result.Tk4_Val,
           result.Tk5_Val,
           result.Tk6_Val,
           result.Tk7_Val,
           result.Tk8_Val,
           result.Tk9_Val,
           result.Tk10_Val,
           result.Work_State AS Tk_Work_State,
           nsf.Tax_Type AS Tax_Type,
           0 AS Is_Deleted,
           0 AS Update_Count,
           GETDATE() AS Created_On,
           GETDATE() AS Updated_On,
           @P_User_Id AS Updated_By,
           NULL AS Temp_Id,
           nsf.Is_Tax_Relief AS Is_Tax_Relief
    FROM #consolidated result
        LEFT JOIN #nonsymlistcalconinvoice nsf
            ON result.Location_Id = nsf.Location_Id;
END;
