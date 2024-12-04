SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE  PROCEDURE [CapsPay].[rp_nfl_extended_payment_breakdown]
    @P_Office VARCHAR(45),
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
    @P_Invoice_Group_From BIGINT,
    @P_Invoice_Group_To BIGINT,
    @P_Invoice_From BIGINT,
    @P_Invoice_To BIGINT,
    @P_Batch_From BIGINT,
    @P_Batch_To BIGINT,
    @P_Ssn_From VARCHAR(10),
    @P_Ssn_To VARCHAR(10),
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Work_Date_From DATE,
    @P_Work_Date_To DATE,
    @P_Check_Date_From DATE,
    @P_Check_Date_To DATE,
    @P_Aggregate_By VARCHAR(50),
    @P_Order_By VARCHAR(50),
    @P_Eor TINYINT,
    @P_User_Id INT,
    @P_Is_Gtn_Process BIT,
    @P_Union_Local_Id VARCHAR(MAX),
    @P_Contract_Id VARCHAR(MAX)

/*
exec [CapsPay].[rp_nfl_extended_payment_breakdown] null,null,null,null,1242037,1242037,null,null,null,null,null,null
,null,null,null,null,null,null,null,null,1,10347,1,null,null
exec [CapsPay].[rp_register] null,null,null,null,1242037,1242037,null,null,null,null,null,null
,null,null,null,null,null,null,null,null,1,10347,1,null,null
*/

AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    DECLARE @V_User_Name VARCHAR(250);
    DECLARE @V_Eor VARCHAR(45);
    DECLARE @V_Pay_Sheets INT;
    DECLARE @V_Min_Work_Date DATE;
    DECLARE @V_Max_Work_Date DATE;
    DECLARE @V_Date_Diff INT;
    DECLARE @I INT = 0;
    DECLARE @J INT = 0;
    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @V_Param_String VARCHAR(8000);

    SET @V_Param_String = '';


    IF @P_Client_Prod_Job_Num_Id = ''
        SET @P_Client_Prod_Job_Num_Id = NULL;

    IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
    BEGIN
        SET @P_Office = NULL;
        SET @P_Client_Id = NULL;
        SET @P_Project_Id = NULL;
        SET @P_Client_Prod_Job_Num_Id = NULL;
        SET @P_Invoice_Group_From = NULL;
        SET @P_Invoice_Group_To = NULL;
        SET @P_Invoice_From = NULL;
        SET @P_Invoice_To = NULL;
        SET @P_Batch_From = 58808;
        SET @P_Batch_To = 58808;
        SET @P_Ssn_From = NULL;
        SET @P_Ssn_To = NULL;
        SET @P_Invoice_Date_From = NULL;
        SET @P_Invoice_Date_To = NULL;
        SET @P_Work_Date_From = NULL;
        SET @P_Work_Date_To = NULL;
        SET @P_Check_Date_From = NULL;
        SET @P_Check_Date_To = NULL;
        SET @P_Aggregate_By = 'Invoice';
        SET @P_Order_By = 'Check';
        SET @P_Eor = '1';
        SET @P_User_Id = 1799;
    END;

    --  temp tables and variables
    IF ISNULL(@P_Client_Prod_Job_Num_Id, '') != ''
        SET @P_Aggregate_By = 'CPJN';

    IF ISNULL(@P_Aggregate_By, '') = ''
        SET @P_Aggregate_By = 'Invoice';


    IF @P_Office IS NOT NULL
        SET @V_Param_String = CONCAT(   @V_Param_String,
                                        'Office: ',
                              (
                                  SELECT Process_Center_Name
                                  FROM CapsPay.Ax_Office
                                  WHERE Office_Id = @P_Office
                              ),
                                        ';    '
                                    );


    SET @V_User_Name =
    (
        SELECT CONCAT(ISNULL(usr.First_Name, ''), ' ', ISNULL(usr.Last_Name, ''))
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
    );
    SET @V_Eor =
    (
        SELECT Corp_Name
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor
              AND Is_Deleted = 0
    );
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

    CREATE TABLE #tmp_project_id
    (
        project_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_project_id Select ' + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_client_prod_job_num_id
    (
        client_prod_job_num_id VARCHAR(15)
    );

    SET @Sql
        = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
          + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    DROP TABLE IF EXISTS #tmp_union_local_id;
    CREATE TABLE #tmp_union_local_id
    (
        union_local_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_union_local_id Select ' + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    DROP TABLE IF EXISTS #tmp_contract_id;
    CREATE TABLE #tmp_contract_id
    (
        contract_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_contract_id Select ' + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;


    DROP TABLE IF EXISTS #tmpbilling;
    CREATE TABLE #tmpbilling
    (
        idtimecard_header BIGINT,
        idunionlocal BIGINT,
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
        min_work_date DATE,
        max_work_date DATE
    );


    CREATE INDEX ix_tmpKeys_idInvoice ON #tmpkeys (idinvoice);

    --  -----------------------------------
    --  Grab all the keys
    --  -----------------------------------

    DROP TABLE IF EXISTS #tmp_consolidated;
    SELECT cl.Client_Id AS idclient,
           inv.Invoice_Id AS idInvoice,
           pb.Batch_Id AS idbatch,
           tch.Timecard_Header_Id AS idtimecard_header,
           tch.Union_Local_Id AS idunionlocal,
           pb.Client_Prod_Job_Num_Id AS batch_Client_Prod_Job_Num_Id,
           proj.Client_Prod_Job_Num_Id AS project_Client_Prod_Job_Num_Id
    INTO #tmp_consolidated
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Office ofc
            ON pb.Office_Id = ofc.Office_Id
               AND ofc.Is_Deleted = 0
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
WHERE ig.Is_Deleted = 0
          AND inv.Is_Deleted = 0
          AND pb.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
              )
          )
          AND
          (
              @P_Invoice_From IS NULL
              OR
              (
                  inv.Invoice_Num >= @P_Invoice_From
                  AND inv.Invoice_Num <= @P_Invoice_To
              )
          )
          AND
          (
              @P_Batch_From IS NULL
              OR
              (
                  pb.Batch_Id >= @P_Batch_From
                  AND pb.Batch_Id <= @P_Batch_To
              )
          )
          AND
          (
              @P_Ssn_From IS NULL
              OR
              (
                  ps.Ssn >= @P_Ssn_From
                  AND ps.Ssn <= @P_Ssn_To
              )
          )
          AND
          (
              @P_Office IS NULL
              OR (ofc.Office_Id = @P_Office)
          )
          AND
          (
              @P_Client_Id IS NULL
              OR (cl.Client_Id IN
                  (
                      SELECT client_id FROM #tmp_client_id
                  )
                 )
          )
          AND
          (
              @P_Project_Id IS NULL
              OR (proj.Project_Id IN
                  (
                      SELECT project_id FROM #tmp_project_id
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
          AND
          (
              @P_Check_Date_From IS NULL
              OR
              (
                  ps.Pay_Date >= @P_Check_Date_From
                  AND ps.Pay_Date <= @P_Check_Date_To
              )
          )
          AND
          (
              ig.Is_Sent_To_Accounting = 1
              OR
              (
                  (
                      @P_Invoice_Group_From IS NOT NULL
                      AND @P_Invoice_Group_From = @P_Invoice_Group_To
                  )
                  OR
                  (
                      @P_Invoice_From IS NOT NULL
                      AND @P_Invoice_From = @P_Invoice_To
                  )
                  OR
                  (
                      @P_Batch_From IS NOT NULL
                      AND @P_Batch_From = @P_Batch_To
                  )
              )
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
        max_work_date
    )
    SELECT tmp.idclient,
           tmp.idInvoice,
           tmp.idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           MIN(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tcg.Work_Start_Date)) AS min_work_date,
           MAX(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tcg.Work_End_Date)) AS max_work_date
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
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal;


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
        max_work_date
    )
    SELECT tmp.idclient,
           tmp.idInvoice,
           tmp.idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           MIN(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tce.Expense_Date)) AS min_work_date,
           MAX(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tce.Expense_Date)) AS max_work_date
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
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal;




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
        max_work_date
    )
    SELECT tmp.idclient,
           tmp.idInvoice,
           tmp.idbatch,
           '' AS idclient_prod_job_num,
           tmp.idtimecard_header,
           tmp.idunionlocal,
           MIN(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tco.Other_Pay_Date)) AS min_work_date,
           MAX(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tco.Other_Pay_Date)) AS max_work_date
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
             tmp.idInvoice,
             tmp.idbatch,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             tmp.idtimecard_header,
             tmp.idunionlocal;


    --fee only batches

    --INSERT #tmpkeys
    --(
    --    idclient,
    --    idinvoice,
    --    idbatch,
    --    idclient_prod_job_num,
    --    idtimecard_header,
    --    idunionlocal,
    --    min_work_date,
    --    max_work_date
    --)
    --SELECT cl.Client_Id AS idclient,
    --       inv.Invoice_Id AS idInvoice,
    --       pb.Batch_Id AS idbatch,
    --       ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
    --       NULL AS idtimecard_header,
    --       NULL AS idunionlocal,
    --       NULL AS min_work_date,
    --       NULL AS max_work_date
    --FROM CapsPay.Pr_Invoice_Group ig

    --    INNER JOIN CapsPay.Pr_Invoice inv
    --        ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
    --           AND inv.Is_Deleted = 0
			 --  INNER JOIN capspay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id=ig.Invoice_Group_Id
			 --  AND ps.is_deleted=0
    --    INNER JOIN CapsPay.Pa_Batch pb
    --        ON inv.Invoice_Id = pb.Invoice_Id
    --           AND inv.Is_Deleted = 0
			 --   INNER JOIN CapsPay.Ax_Office ofc
    --            ON pb.Office_Id = ofc.Office_Id
    --               AND ofc.Is_Deleted = 0
    --    INNER JOIN CapsPay.Cl_Project proj
    --        ON pb.Project_Id = proj.Project_Id
    --           AND proj.Is_Deleted = 0
    --    INNER JOIN CapsPay.Cl_Client cl
    --        ON proj.Client_Id = cl.Client_Id
    --           AND cl.Is_Deleted = 0
    --    LEFT JOIN CapsPay.Tc_Timecard_Header tch
    --        ON tch.Batch_Id = pb.Batch_Id
    --           AND tch.Is_Deleted = 0
    --    LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
    --        ON COALESCE(pb.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
    --           AND cliProd.Is_Deleted = 0
    --WHERE ig.Is_Deleted = 0
    --      AND inv.Is_Deleted = 0
    --      AND pb.Is_Deleted = 0
    --      AND ig.Eor_Id = @P_Eor
    --      AND
    --      (
    --          @P_Invoice_Group_From IS NULL
    --          OR
    --          (
    --              ig.Invoice_Group_Id >= @P_Invoice_Group_From
    --              AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
    --          )
    --      )
    --      AND
    --      (
    --          @P_Invoice_From IS NULL
    --          OR
    --          (
    --              inv.Invoice_Num >= @P_Invoice_From
    --              AND inv.Invoice_Num <= @P_Invoice_To
    --          )
    --      )
    --      AND
    --      (
    --          @P_Batch_From IS NULL
    --          OR
    --          (
    --              pb.Batch_Id >= @P_Batch_From
    --              AND pb.Batch_Id <= @P_Batch_To
    --          )
    --      )
    --      AND
    --      (
    --          @P_Ssn_From IS NULL
    --          OR
    --          (
    --              ps.Ssn >= @P_Ssn_From
    --              AND ps.Ssn <= @P_Ssn_To
    --          )
    --      )
    --      AND
    --      (
    --          @P_Office IS NULL
    --          OR (ofc.Office_Id = @P_Office)
    --      )
    --      AND
    --      (
    --          @P_Client_Id IS NULL
    --          OR (cl.Client_Id IN
    --              (
    --                  SELECT client_id FROM #tmp_client_id
    --              )
    --             )
    --      )
    --      AND
    --      (
    --          @P_Project_Id IS NULL
    --          OR (proj.Project_Id IN
    --              (
    --                  SELECT project_id FROM #tmp_project_id
    --              )
    --             )
    --      )
    --      AND
    --      (
    --          @P_Invoice_Date_From IS NULL
    --          OR
    --          (
    --              ig.Pay_Date >= @P_Invoice_Date_From
    --              AND ig.Pay_Date <= @P_Invoice_Date_To
    --          )
    --      )
    --      AND
    --      (
    --          @P_Check_Date_From IS NULL
    --          OR
    --          (
    --              ps.Pay_Date >= @P_Check_Date_From
    --              AND ps.Pay_Date <= @P_Check_Date_To
    --          )
    --      )
    --      AND
    --      (
    --          ig.Is_Sent_To_Accounting = 1
    --          OR
    --          (
    --              (
    --                  @P_Invoice_Group_From IS NOT NULL
    --                  AND @P_Invoice_Group_From = @P_Invoice_Group_To
    --              )
    --              OR
    --              (
    --                  @P_Invoice_From IS NOT NULL
    --                  AND @P_Invoice_From = @P_Invoice_To
    --              )
    --              OR
    --              (
    --                  @P_Batch_From IS NOT NULL
    --                  AND @P_Batch_From = @P_Batch_To
    --              )
    --          )
    --      );



    -- -------------------------------------
    --  gross wages 
    -- -------------------------------------

    DROP TABLE IF EXISTS #tmpgross;

    SELECT idinvoice,
           idtimecard_header,
           idclient_prod_job_num,
           idunionlocal,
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
           Description AS pay_type,
		   SUM(hours) AS hours,
           Ssn,
           EmployeeName,
           Schedule_Occupation_Id
    INTO #tmpgross
    FROM
    (
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               COALESCE(tcg.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               pt.Is_Holiday,
               pt.Is_Vacation,
               pt.Is_Taxable,
               SUM(tcg.G_Gross) pay_amount,
               pt.Description,
               SUM(tcg.G_Hours) hours,
               empm.SSN,
               CONCAT(empm.Last_Name, '-', empm.First_Name) EmployeeName,
               tcg.Schedule_Occupation_Id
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
            INNER JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id
                   AND empm.Is_Deleted = 0
            JOIN CapsPay.Pr_Pay_Type pt
                ON tcg.Pay_Type_Id = pt.Pay_Type_Id
            LEFT JOIN CapsPay.Hg_Schedule_Occupation hgso
                ON hgso.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
                   AND hgso.Is_Deleted = 0
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 COALESCE(tcg.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 pt.Is_Holiday,
                 pt.Is_Vacation,
                 pt.Is_Taxable,
                 pt.Description,
                 empm.SSN,
                 CONCAT(empm.Last_Name, '-', empm.First_Name),
                 tcg.Schedule_Occupation_Id
        UNION ALL
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               ISNULL(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tce.Is_Holiday,
               tce.Is_Vacation,
               tce.Is_Taxable,
               SUM(tce.Expense_Amount) pay_amount,
               pt.Description,
               0 hours,
               empm.SSN,
               CONCAT(empm.Last_Name, '-', empm.First_Name) EmployeeName,
               tce.Schedule_Occupation_Id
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
            INNER JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id
                   AND empm.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Pay_Type pt
                ON tce.Pay_Type_Id = pt.Pay_Type_Id
                   AND pt.Is_Deleted = 0
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 ISNULL(#tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 tce.Is_Holiday,
                 tce.Is_Vacation,
                 tce.Is_Taxable,
                 pt.Description,
                 empm.SSN,
                 CONCAT(empm.Last_Name, '-', empm.First_Name),
                 tce.Schedule_Occupation_Id
        UNION ALL
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               ISNULL(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tco.Is_Holiday,
               tco.Is_Vacation,
               tco.Is_Taxable,
               SUM(tco.Other_Pay_Total_Gross) pay_amount,
               pt.Description,
               0 hours,
               empm.SSN,
               CONCAT(empm.Last_Name, '-', empm.First_Name) EmployeeName,
               tco.Schedule_Occupation_Id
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
            INNER JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id
                   AND empm.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Pay_Type pt
                ON tco.Pay_Type_Id = pt.Pay_Type_Id
                   AND pt.Is_Deleted = 0
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 ISNULL(#tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 tco.Is_Holiday,
                 tco.Is_Vacation,
                 tco.Is_Taxable,
                 pt.Description,
                 empm.SSN,
                 CONCAT(empm.Last_Name, '-', empm.First_Name),
                 tco.Schedule_Occupation_Id
    ) tmp
    GROUP BY idinvoice,
             idtimecard_header,
             idclient_prod_job_num,
             idunionlocal,
             min_work_date,
             max_work_date,
		    Description,
           Ssn,
          EmployeeName,
           Schedule_Occupation_Id




    ---- -------------------------------------
    --  --  Taxes
    --  -- -------------------------------------

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,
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
           #tmpkeys.idunionlocal,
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
             #tmpkeys.idunionlocal
            
            


    -- -------------------------------------
    --  W/C
    -- -------------------------------------   

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,
        fee_wcomp
    )
    SELECT #tmpkeys.idtimecard_header,
           #tmpkeys.idunionlocal,
           SUM(ISNULL(wc.Amount, 0)) AS fee_wcomp
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
            ON #tmpkeys.idtimecard_header = wc.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = ISNULL(wc.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND wc.Is_Deleted = 0
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(wc.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal





    -- -------------------------------------
    --  Misc & Adv: billable deductions
    -- -------------------------------------

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,
       fee_adv
    )
    SELECT #tmpkeys.idtimecard_header,
           #tmpkeys.idunionlocal AS idUnionLocal,
         
           SUM(ISNULL(ded.Amount, 0)) AS fee_adv
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded
            ON #tmpkeys.idtimecard_header = ded.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = ISNULL(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND ded.Is_Deleted = 0
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal

    -- -------------------------------------
    --  Handling Fees
    -- -------------------------------------

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,        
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
           #tmpkeys.idunionlocal,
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
             COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal
            


    -- -------------------------------------
    --  Union Fringes
    -- -------------------------------------

    INSERT #tmpbilling
    (
        idtimecard_header,
        idunionlocal,        
		fee_phw,
        fee_vac
    )
    SELECT #tmpkeys.idtimecard_header,
           #tmpkeys.idunionlocal,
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
             COALESCE(fringe.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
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
    WHERE ISNULL(OHType.Overhead_Type, 'SDI') != 'SDI'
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
           proj.Proj_Name AS Proj_Name,
           proj.Project_Id,
           CapsPay.fn_group_concat_invoices(MAX(ig.Invoice_Group_Id)) AS invoice_numbers,
           CapsPay.fn_group_concat_batches(MAX(ig.Invoice_Group_Id)) AS batches,
           MIN(#tmpkeys.min_work_date) AS min_work_date,
           MAX(#tmpkeys.max_work_date) AS max_work_date,
		   cliProd.Client_Prod_Job_Num_Id,
		   cliProd.Description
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
             proj.Proj_Name,
			  proj.Project_Id,
             CASE
                 WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                     clAddr.Production_Company
                 ELSE
                     cl.Client_Name
             END,
			 cliProd.Client_Prod_Job_Num_Id,
		   cliProd.Description,
             ISNULL(cl.Am_Customer_Num, ''),
             CAST(inv.Invoice_Num AS VARCHAR(20))
    ORDER BY CAST(inv.Invoice_Num AS VARCHAR(20));




    DROP TABLE IF EXISTS #temp_1;

    SELECT billing.idtimecard_header,
           billing.idunionlocal,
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
           pcgross.pay_type,
		   SUM(pcgross.hours)hours,
           pcgross.Ssn,
           pcgross.EmployeeName,
           pcgross.Schedule_Occupation_Id,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.vac_gross, 0))) AS vac_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross
           
    INTO #temp_2
    FROM #tmpgross pcGross
    GROUP BY pcGross.idtimecard_header,
             pcGross.idinvoice,
             pcGross.idunionlocal,
			   pcgross.pay_type,
		  
           pcgross.Ssn,
           pcgross.EmployeeName,
           pcgross.Schedule_Occupation_Id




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
        [Invoice_Num] VARCHAR(50),
        [process_center_name] VARCHAR(50),
        [Addr_Line_1] VARCHAR(50),
        [Addr_Line_2] VARCHAR(50),
        [Addr_City] VARCHAR(50),
        [Addr_State] VARCHAR(50),
        [Addr_Zip] VARCHAR(50),
        [Addr_Country] VARCHAR(50),
        [phone] VARCHAR(50),
        [Client_Id] BIGINT,
        [am_customer_num] VARCHAR(50),
        [Client_Name] VARCHAR(100),
        [Proj_Name] VARCHAR(100),
        [batches] VARCHAR(3000),
        [idInvoice_group] BIGINT,
        [pay_date] DATE,
        [invoice_numbers] VARCHAR(3000),
        [pay_type] VARCHAR(300),
        [Hours] INT,
		[SSN]VARCHAR(9),
		--ssn_masked VARCHAR(11),
		[employee_name]VARCHAR(500),
        [Occupation] VARCHAR(300),
		[CPJN_Id] BIGINT,
        [CPJN_Description] VARCHAR(500),
        [taxable_gross] DECIMAL(18, 2),
        [nontaxable_gross] DECIMAL(18, 2),
        [corp_gross] DECIMAL(18, 2),
        [total_gross] DECIMAL(18, 2),
		[work_start_date]DATE,
		[work_end_date] DATE,
        [tax_FICA] DECIMAL(18, 2),
        [tax_MEDI] DECIMAL(18, 2),
        [tax_FUI] DECIMAL(18, 2),
        [tax_SUI] DECIMAL(18, 2),
        [fee_wcomp] DECIMAL(18, 2),
        [fee_phw] DECIMAL(18, 2),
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
           #fragg.Client_Id,
           #fragg.am_customer_num,
           #fragg.Client_Name,
           proj.Proj_Name,
           #fragg.batches,
           MIN(ig.Invoice_Group_Id) AS idInvoice_group,
           MIN(ig.Pay_Date) AS pay_date,
           MAX(#fragg.invoice_numbers) AS invoice_numbers,
           pcGross.pay_type,
           SUM(ISNULL(pcGross.Hours, 0)) Hours,
		   pcgross.ssn,
		   pcgross.EmployeeName,
           hgso.Description occupation,
		   #fragg.Client_Prod_Job_Num_Id,
		   #fragg.Description,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross,
		   #fragg.min_work_date,
		   #fragg.max_work_date,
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
           MAX(@V_User_Name) AS UserName,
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
        INNER JOIN #tmpinvoice
            ON inv.Invoice_Id = #tmpinvoice.idinvoice
        LEFT JOIN #fragg
            ON proj.Client_Id = #fragg.Client_Id
               AND CAST(inv.Invoice_Num AS VARCHAR(20)) = #fragg.Invoice_Num
        LEFT JOIN CapsPay.Hg_Schedule_Occupation hgso
            ON hgso.Schedule_Occupation_Id = pcGross.Schedule_Occupation_Id
               AND hgso.Is_Deleted = 0
    GROUP BY #fragg.Invoice_Num,
             #fragg.Client_Id,
             #fragg.am_customer_num,
             #fragg.Client_Name,
             #fragg.batches,
             cli.Client_Id,
             proj.Proj_Name,
             pcGross.pay_type,
             hgso.Description,
			 pcgross.ssn,
		   pcgross.EmployeeName,
		   #fragg.Client_Prod_Job_Num_Id,
		   #fragg.Description,
		   #fragg.min_work_date,
		   #fragg.max_work_date;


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
           #fragg.Proj_Name,
           #fragg.batches,
           ig.Invoice_Group_Id AS idInvoice_group,
           ig.Pay_Date AS pay_date,
           #fragg.invoice_numbers,
           '' AS Pay_type,
           0 AS Hours,
		   '' AS ssn,
		   '' AS employee_name,
           '' AS occupation,
		   #fragg.Client_Prod_Job_Num_Id,
		   #fragg.Description,
           0 AS taxable_gross,
           0 AS nontaxable_gross,
           0 AS corp_gross,
           0 AS total_gross,
		   #fragg.min_work_date,
		   #fragg.max_work_date,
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
           @V_User_Name AS UserName,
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
             #fragg.Proj_Name,
             #fragg.batches,
             ig.Invoice_Group_Id,
             ig.Pay_Date,
             #fragg.invoice_numbers,
             eor.Corp_Name,
			 #fragg.min_work_date,
		   #fragg.max_work_date,
             CASE
                 WHEN eor.Logo_Path IS NULL
                      OR eor.Logo_Path = '' THEN
                     ''
                 ELSE
                     eor.Logo_Path
             END,
			   #fragg.Client_Prod_Job_Num_Id,
		   #fragg.Description;





    SELECT Invoice_Num,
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
           Proj_Name,
           batches,
           idInvoice_group,
           pay_date,
           invoice_numbers,
           pay_type,
           SUM(ISNULL(Hours, 0)) Hours,
		   ssn,
		   employee_name,
           Occupation,
		  CPJN_Id,
		  CPJN_Description,
           SUM(ISNULL(taxable_gross, 0)) AS taxable_gross,
           SUM(ISNULL(nontaxable_gross, 0)) AS nontaxable_gross,
           SUM(ISNULL(corp_gross, 0)) AS corp_gross,
           SUM(ISNULL(total_gross, 0)) AS wages,
		   work_start_date,
		   work_end_date,
           SUM(ISNULL(tax_FICA, 0)) AS tax_FICA,
           SUM(ISNULL(tax_MEDI, 0)) AS tax_MEDI,
           SUM(ISNULL(tax_FUI, 0)) AS tax_FUI,
           SUM(ISNULL(tax_SUI, 0)) AS tax_SUI,
           SUM(ISNULL(tax_other, 0)) AS tax_other,
           SUM(ISNULL(tax_FICA, 0) + ISNULL(tax_MEDI, 0) + ISNULL(tax_FUI, 0) + ISNULL(tax_SUI, 0)
               + ISNULL(tax_other, 0)
              ) AS Total_Taxes,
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
           logo_path
    -- @ParamStr AS params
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
             Proj_Name,
             batches,
             idInvoice_group,
             pay_date,
             invoice_numbers,
             UserName,
             order_by_1,
             eor_name,
             logo_path,
			 pay_type,
			   ssn,
		   employee_name,
             Occupation,
			  CPJN_Id,
			    work_start_date,
		   work_end_date,
		  CPJN_Description
    ORDER BY pay_date DESC,
             Invoice_Num DESC;


END;


GO


