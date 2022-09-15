CREATE PROCEDURE [CapsPay].[rp_worker_comp] @P_Office_Id                 VARCHAR(50),
                                            @P_Client_Id              VARCHAR(MAX),
                                            @P_Project_Id             VARCHAR(MAX),
                                            @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                            @P_Invoice_Group_Id_From  VARCHAR(50),
                                            @P_Invoice_Group_Id_To    VARCHAR(50),
                                            @P_Invoice_Num_From       VARCHAR(50),
                                            @P_Invoice_Num_To         VARCHAR(50),
                                            @P_Batch_From             VARCHAR(20),
                                            @P_Batch_To               VARCHAR(20),
                                            @P_Invoice_Date_From      VARCHAR(30),
                                            @P_Invoice_Date_To        VARCHAR(30),
                                            @P_Work_Date_From         VARCHAR(30),
                                            @P_Work_Date_To           VARCHAR(30),
                                            @P_Ssn_From               VARCHAR(50),
                                            @P_Ssn_To                 VARCHAR(50),
                                            @P_Work_State             VARCHAR(50),
                                            @P_Res_State              VARCHAR(50),
                                            @P_Aggregate_By           VARCHAR(50),
                                            @P_Eor                    BIGINT,
                                            @P_User_Id                BIGINT														
AS

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    SET NOCOUNT ON;

    --DECLARE @P_Office_Id VARCHAR(8000) --VARBINARY(8000)
    DECLARE @Username VARCHAR(8000); --VARBINARY(8000)
    DECLARE @Eor VARCHAR(8000); --VARBINARY(8000)
    DECLARE @Logo_Path VARCHAR(8000); --VARBINARY(8000)
    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @V_Param_String VARCHAR(MAX);

    IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
    BEGIN
        SET @P_Office_Id = NULL;
        SET @P_Client_Id = NULL;
        SET @P_Project_Id = NULL;
        SET @P_Client_Prod_Job_Num_Id = NULL;
        SET @P_Invoice_Group_Id_From = NULL;
        SET @P_Invoice_Group_Id_To = NULL;
        SET @P_Invoice_Num_From = NULL;
        SET @P_Invoice_Num_To = NULL;
        SET @P_Batch_From = 80515;
        SET @P_Batch_To = 80515;
        SET @P_Ssn_From = NULL;
        SET @P_Ssn_To = NULL;
        SET @P_Invoice_Date_From = NULL;
        SET @P_Invoice_Date_To = NULL;
        SET @P_Work_Date_From = NULL;
        SET @P_Work_Date_To = NULL;
        SET @P_Aggregate_By = 'Invoice';
        SET @P_Eor = '1';
        SET @P_User_Id = 1799;
    END;

    --Handling empty string and zeoroes
    IF @P_Office_Id = ''
        SET @P_Office_Id = NULL;
    IF @P_Client_Id = ''
        SET @P_Client_Id = NULL;
    IF @P_Project_Id = ''
        SET @P_Project_Id = NULL;
    IF @P_Client_Prod_Job_Num_Id = ''
        SET @P_Client_Prod_Job_Num_Id = NULL;
    IF @P_Invoice_Group_Id_From = ''
        SET @P_Invoice_Group_Id_From = NULL;
    IF @P_Invoice_Group_Id_To = ''
        SET @P_Invoice_Group_Id_To = NULL;
    IF @P_Invoice_Num_From = ''
        SET @P_Invoice_Num_From = NULL;
    IF @P_Invoice_Num_To = ''
        SET @P_Invoice_Num_To = NULL;
    IF @P_Batch_From = ''
        SET @P_Batch_From = NULL;
    IF @P_Batch_To = ''
        SET @P_Batch_To = NULL;
    IF @P_Invoice_Date_From = ''
        SET @P_Invoice_Date_From = NULL;
    IF @P_Invoice_Date_To = ''
        SET @P_Invoice_Date_To = NULL;
    IF @P_Work_Date_From = ''
        SET @P_Work_Date_From = NULL;
    IF @P_Work_Date_To = ''
        SET @P_Work_Date_To = NULL;
    IF @P_Ssn_From = ''
        SET @P_Ssn_From = NULL;
    IF @P_Ssn_To = ''
        SET @P_Ssn_To = NULL;
    IF @P_Work_State = ''
        SET @P_Work_State = NULL;
    IF @P_Res_State = ''
        SET @P_Res_State = NULL;
    IF @P_Aggregate_By = ''
        SET @P_Aggregate_By = NULL;
    IF @P_Eor = ''
        SET @P_Eor = NULL;
    IF @P_User_Id = ''
        SET @P_User_Id = NULL;

    --Handling empty to parameter
    IF @P_Invoice_Group_Id_To IS NULL
        SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;
    IF @P_Invoice_Num_To IS NULL
        SET @P_Invoice_Num_To = @P_Invoice_Num_From;
    IF @P_Batch_To IS NULL
        SET @P_Batch_To = @P_Batch_From;
    IF @P_Ssn_To IS NULL
        SET @P_Ssn_To = @P_Ssn_From;

    --  ---------------------------
    --  check parameters
    --  ---------------------------
    IF ISNULL((@P_Aggregate_By), '') = ''
        SET @P_Aggregate_By = 'Invoice';

    IF ISNULL((@P_Client_Prod_Job_Num_Id), '') != ''
        SET @P_Aggregate_By = 'CPJN';

    --
    --  Variables
    ----
    --SET @P_Office_Id =(SELECT office_id
    --                FROM   Capspay.Ax_Office
    --                WHERE  process_center_name = @P_Office_Id
    --                       AND is_deleted = 0)
    SET @Username =
    (
        SELECT CONCAT(ISNULL((usr.First_Name), ''), ' ', ISNULL((usr.Last_Name), ''))
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
    );
    SET @Eor =
    (
        SELECT Corp_Name
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor
              AND Is_Deleted = 0
    );

    --  ---------------------------
    --  Temp tables
    --  ---------------------------
    DROP TABLE IF EXISTS #tmpkeys;
    DROP TABLE IF EXISTS #fragg;
    DROP TABLE IF EXISTS #tmpinvoice;
    DROP TABLE IF EXISTS #tmpgross;
    DROP TABLE IF EXISTS #tmpbatchfees;
    DROP TABLE IF EXISTS #tmpkeysbatch;
    DROP TABLE IF EXISTS #tmptcdef;
    DROP TABLE IF EXISTS #tresult;
    DROP TABLE IF EXISTS #tmp_client_id;
    DROP TABLE IF EXISTS #tmp_project_id;
    DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
    DROP TABLE IF EXISTS #tmp_work_states;
    DROP TABLE IF EXISTS #tmpbilling;

    CREATE TABLE #tmpkeys
    (
        cl_idclient BIGINT,
        Clientname VARCHAR(100),
        cl_Addr_Line_1 VARCHAR(50),
        cl_Addr_Line_2 VARCHAR(50),
        cl_City VARCHAR(50),
		Cl_state VARCHAR(50),
        cl_Zip VARCHAR(10),
        cl_Phone1 VARCHAR(20),
        cl_Phone2 VARCHAR(20),
        ATTN VARCHAR(20),
        idInvoice BIGINT,
        invoicenum BIGINT,
        idbatch BIGINT,
        projectnum BIGINT,
        invoicegroupId BIGINT,
        invoicedate DATE,
        payenddate DATE,
        idtimecard_header BIGINT,
        min_work_date DATE,
        max_work_date DATE,
        idproject_employee INT,
        ideor_employee INT,
        SSN VARCHAR(20),
        employeename VARCHAR(255),
        fedid BIGINT,
        gross DECIMAL(20, 6),
        total_hours DECIMAL(20, 6),
        Pay_Rate DECIMAL(20, 6),
        G_Gross DECIMAL(20, 2),
        ideor_loan_out_corp BIGINT
    );
    CREATE TABLE #tmpbilling
    (
        idtimecard_header BIGINT,
        projectnum BIGINT,
        billing_state VARCHAR(1000),
		sub_amount DECIMAL(18,2),
        sub_hours DECIMAL(18,2),
        fee_wcomp DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        Wc_Rate DECIMAL(16, 2),
        Category VARCHAR(40),
        wcceiling DECIMAL(16, 4)

    );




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


    --  WorkState can be comma-separated list
    --  Convert to temp table
    CREATE TABLE #tmp_work_states
    (
        paramvalue VARCHAR(50)
    );

    IF @P_Work_State IS NOT NULL
    BEGIN
        SET @Sql
            = N'INSERT INTO #tmp_Work_States Select ' + N'''' + REPLACE(@P_Work_State, ',', ''' UNION ALL SELECT ''')
              + N'''';

        EXECUTE (@Sql);
    END;
    IF @P_Office_Id IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(   @V_Param_String,
                                        'Office: ',
                              (
                                  SELECT Process_Center_Name
                                  FROM CapsPay.Ax_Office
                                  WHERE Office_Id = @P_Office_Id
                              ),
                                        ';    '
                                    );
    END;

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(   @V_Param_String,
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

    IF @P_Project_Id IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(
                        @V_Param_String,
                        'Project : ',
                        REPLACE(
                        (
                            SELECT DISTINCT
                                   STUFF(
                                   (
                                       SELECT DISTINCT
                                              CONCAT(';', icl.Proj_Name)
                                       FROM CapsPay.Cl_Project icl
                                           JOIN #tmp_project_id
                                               ON #tmp_project_id.project_id = icl.Project_Id
                                       ORDER BY CONCAT(';', icl.Proj_Name)
                                       FOR XML PATH('')
                                   ),
                                   1,
                                   1,
                                   ''
                                        ) AS Proj_Name
                        ),
                        '&amp;',
                        '&'
                               ),
                        ';    '
                    );
    END;

    IF @P_Client_Prod_Job_Num_Id IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(   @V_Param_String,
                        'Job : ',
              (
                  SELECT DISTINCT
                         STUFF(
                         (
                             SELECT DISTINCT
                                    CONCAT(';', icl.Prod_Job_Num)
                             FROM CapsPay.Cl_Client_Prod_Job_Num icl
                                 JOIN #tmp_client_prod_job_num_id
                                     ON #tmp_client_prod_job_num_id.client_prod_job_num_id = icl.Prod_Job_Num
                             ORDER BY CONCAT(';', icl.Prod_Job_Num)
                             FOR XML PATH('')
                         ),
                         1,
                         1,
                         ''
                              ) AS Prod_Job_Num
              ),
                        ';    '
                    );
    END;

    IF @P_Invoice_Group_Id_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Group : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From));

        IF @P_Invoice_Group_Id_To IS NOT NULL
           AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To));
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Invoice_Num_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From));

        IF @P_Invoice_Num_To IS NOT NULL
           AND @P_Invoice_Num_To != @P_Invoice_Num_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Invoice_Num_To));
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Batch_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Batch : ', CONVERT(VARCHAR, @P_Batch_From));

        IF @P_Batch_From IS NOT NULL
           AND @P_Batch_From != @P_Batch_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Batch_From));
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Ssn_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'SSN : ', @P_Ssn_From);

        IF @P_Ssn_To IS NOT NULL
           AND @P_Ssn_To != @P_Ssn_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Ssn_To);
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Invoice_Date_From IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(@V_Param_String, 'Invoice Date : ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

        IF @P_Invoice_Date_To IS NOT NULL
           AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @V_Param_String
                = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Work_Date_From IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(@V_Param_String, 'Work Date : ', FORMAT(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'));

        IF @P_Work_Date_To IS NOT NULL
           AND @P_Work_Date_To != @P_Work_Date_From
            SET @V_Param_String
                = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ');

    IF @P_Work_State IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Work State : ', @P_Work_State, ';    ');

    IF @P_Res_State IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Res State : ', @P_Res_State, ';    ');

 DROP TABLE IF EXISTS #eor_maintance
    SELECT ing.Eor_Id,tch.Timecard_Header_Id,
           eor.Corp_Code AS cli_Corp_Code,
           eor.Corp_Name AS cli_Corp_Name,
           eor.Addr_Line_1 AS cli_Addr_Line_1,
           eor.Addr_Line_2 AS cli_Addr_Line_2,
           eor.City AS cli_City,
           eor.State AS cli_State,
           eor.Zip AS cli_Zip
		   INTO #eor_maintance
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice_Group ing
            ON ing.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ing.Is_Deleted = 0
        JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = ing.Eor_Id
               AND eor.Is_Deleted = 0
    WHERE tch.Timecard_Header_Id = 8689354;


    --
    -- Keys
    --
    INSERT #tmpkeys
    SELECT cl_idclient,
           cl_Clientname,
           cl_Addr_Line_1,
           cl_Addr_Line_2,
           cl_City,
		   cl_State,
           cl_Zip,
           cl_Phone1,
           cl_Phone2,
           ATTN,
           idInvoice,
           invoicenum,
           idbatch,
           projectnum,
           invoicegroupId,
           invoicedate,
           payenddate,
           idtimecard_header,
           MIN(min_work_date) min_work_date,
           MAX(max_work_date) max_work_date,
           idproject_employee,
           ideor_employee,
           SSN,
           employeename,
           fedid,
           gross,
           total_hours,
           Pay_Rate,
           G_Gross,
           ideor_loan_out_corp
    FROM
    (
        SELECT cli.Client_Id AS cl_idclient,
               cli.Client_Name AS cl_Clientname,
               clb.Addr_Line_1 AS cl_Addr_Line_1,
               clb.Addr_Line_2 AS cl_Addr_Line_2,
               clb.City AS cl_City,
			   clb.State AS cl_State,
               clb.Zip AS cl_Zip,
               clb.Phone1 AS cl_Phone1,
               clb.Phone2 AS cl_Phone2,
               CONCAT(clb.Contact_Last_Name, ', ', clb.Contact_First_Name) AS ATTN,
               inv.Invoice_Id AS idInvoice,
               inv.Invoice_Num AS invoicenum,
               batch.Batch_Id AS idbatch,
               ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS projectnum,
               ing.Invoice_Group_Id AS invoicegroupId,
               sheet.Pay_Date AS invoicedate,
               '' AS payenddate,
               tcHed.Timecard_Header_Id AS idtimecard_header,
               MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, gross.Work_Start_Date)) AS min_work_date,
               MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, gross.Work_End_Date)) AS max_work_date,
               tcHed.Project_Employee_Id AS idproject_employee,
               sheet.Eor_Employee_Id AS ideor_employee,
               (CASE
                    WHEN LEN(sheet.Ssn) = 9 THEN
                        RIGHT(sheet.Ssn, 4)
                    ELSE
                        sheet.Ssn
                END
               ) AS SSN,
               CONCAT(
                         ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                         ISNULL(sheet.First_Name, ''),
                         ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                     ) AS employeename,
               sheet.Eor_Employee_W4_Fed_Id AS fedid,
               tcHed.Total_Gross AS gross,
               gross.G_Hours AS total_hours,
               0 AS Pay_Rate,
               gross.G_Gross,
               sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp
        FROM CapsPay.Pr_Invoice_Group inv_grp
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice_Group ing
                ON ing.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND ing.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch batch
                ON inv.Invoice_Id = batch.Invoice_Id
                   AND batch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON batch.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli
                ON proj.Client_Id = cli.Client_Id
            INNER JOIN CapsPay.Cl_Client_Billing_Contact clb
                ON clb.Client_Id = cli.Client_Id
                   AND clb.Is_Deleted = 0 AND clb.Addr_Type='P'
            INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                ON batch.Batch_Id = tcHed.Batch_Id
                   AND tcHed.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Gross gross
                ON tcHed.Timecard_Header_Id = gross.Timecard_Header_Id
                   AND gross.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Id
                   AND tcAdjust.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                   AND sheet.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                ON COALESCE(gross.Client_Prod_Job_Num_Id, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
        WHERE (
                  inv_grp.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_Id_From IS NULL
                      OR
                      (
                          inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                          AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Num_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_Num_From
                          AND inv.Invoice_Num <= @P_Invoice_Num_To
                      )
                  )
                  AND
                  (
                      @P_Office_Id IS NULL
                      OR (batch.Office_Id = @P_Office_Id)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cli.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR
                      (
                          @P_Project_Id IS NULL
                          OR (proj.Project_Id IN
                              (
                                  SELECT * FROM #tmp_project_id
                              )
                             )
                      )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR (cliProd.Prod_Job_Num IN
                          (
                              SELECT * FROM #tmp_client_prod_job_num_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          batch.Batch_Id >= @P_Batch_From
                          AND batch.Batch_Id <= @P_Batch_To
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
                  AND
                  (
                      @P_Work_Date_From IS NULL
                      OR
                      (
                          gross.Work_Start_Date >= @P_Work_Date_From
                          AND gross.Work_Start_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          sheet.Ssn >= @P_Ssn_From
                          AND sheet.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Work_State IS NULL
                      OR (gross.Work_State IN
                          (
                              SELECT * FROM #tmp_work_states
                          )
                         )
                  )
                  --AND (@P_Res_State IS NULL
                  --      OR (eor_emp.state = @P_Res_State))
                  AND
                  (
                      inv_grp.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_Id_From IS NOT NULL
                              AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                          )
                          OR
                          (
                              @P_Invoice_Num_From IS NOT NULL
                              AND @P_Invoice_Num_From = @P_Invoice_Num_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND inv_grp.Is_Deleted = 0
              )
        GROUP BY cli.Client_Id,
                 cli.Client_Name,
                 clb.Addr_Line_1,
                 clb.Addr_Line_2,
                 clb.Contact_Last_Name,
                 clb.Contact_First_Name,
                 clb.City,
				 clb.State,
                 clb.Zip,
                 clb.Phone1,
                 clb.Phone2,
                 inv.Invoice_Id,
                 inv.Invoice_Num,
                 ing.Invoice_Group_Id,
                 sheet.Pay_Date,
                 sheet.Eor_Employee_W4_Fed_Id,
                 tcHed.Total_Gross,
                 gross.G_Hours,
                 gross.G_Gross,
                 batch.Batch_Id,
                 ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
                 tcHed.Timecard_Header_Id,
                 tcHed.Project_Employee_Id,
                 sheet.Eor_Employee_Id,
                 sheet.Ssn,
                 CONCAT(
                           ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                           ISNULL(sheet.First_Name, ''),
                           ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                       ),
                 sheet.Eor_Loan_Out_Corp_Id
        UNION ALL
        SELECT cli.Client_Id AS cl_idclient,
               cli.Client_Name AS cl_Clientname,
               clb.Addr_Line_1 AS cl_Addr_Line_1,
               clb.Addr_Line_2 AS cl_Addr_Line_2,
               clb.City AS cl_City,
			   clb.State AS cl_State,
               clb.Zip AS cl_Zip,
               clb.Phone1 AS cl_Phone1,
               clb.Phone2 AS cl_Phone2,
               CONCAT(clb.Contact_Last_Name, ', ', clb.Contact_First_Name) AS ATTN,
               inv.Invoice_Id AS idInvoice,
               inv.Invoice_Num AS invoicenum,
               batch.Batch_Id AS idbatch,
               ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS projectnum,
               ing.Invoice_Group_Id AS invoicegroupId,
               sheet.Pay_Date AS invoicedate,
               '' AS payenddate,
               tcHed.Timecard_Header_Id AS idtimecard_header,
               MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, expense.Expense_Date)) AS min_work_date,
               MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, expense.Expense_Date)) AS max_work_date,
               tcHed.Project_Employee_Id AS idproject_employee,
               sheet.Eor_Employee_Id AS ideor_employee,
               (CASE
                    WHEN LEN(sheet.Ssn) = 9 THEN
                        RIGHT(sheet.Ssn, 4)
                    ELSE
                        sheet.Ssn
                END
               ) AS SSN,
               CONCAT(
                         ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                         ISNULL(sheet.First_Name, ''),
                         ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                     ) AS employeename,
               sheet.Eor_Employee_W4_Fed_Id AS fedid,
               tcHed.Total_Gross AS gross,
               expense.Expense_Rate AS total_hours,
               0 AS Pay_Rate,
               0 AS G_Gross,
               sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp
        FROM CapsPay.Pr_Invoice_Group inv_grp
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice_Group ing
                ON ing.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND ing.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch batch
                ON inv.Invoice_Id = batch.Invoice_Id
                   AND batch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON batch.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli
                ON proj.Client_Id = cli.Client_Id
            INNER JOIN CapsPay.Cl_Client_Billing_Contact clb
                ON clb.Client_Id = cli.Client_Id
                   AND clb.Is_Deleted = 0 AND clb.Addr_Type='P'
            INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                ON batch.Batch_Id = tcHed.Batch_Id
                   AND tcHed.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Expense expense
                ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
                   AND expense.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Id
                   AND tcAdjust.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                   AND sheet.Is_Deleted = 0
            LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp
                ON sheet.Eor_Employee_Address_Res_Id = eor_emp.Eor_Employee_Address_Id
            LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                ON COALESCE(
                               expense.Client_Prod_Job_Num_Id,
                               batch.Client_Prod_Job_Num_Id,
                               proj.Client_Prod_Job_Num_Id,
                               0
                           ) = cliProd.Client_Prod_Job_Num_Id
        WHERE (
                  inv_grp.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_Id_From IS NULL
                      OR
                      (
                          inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                          AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Num_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_Num_From
                          AND inv.Invoice_Num <= @P_Invoice_Num_To
                      )
                  )
                  AND
                  (
                      @P_Office_Id IS NULL
                      OR (batch.Office_Id = @P_Office_Id)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cli.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR (proj.Project_Id IN
                          (
                              SELECT * FROM #tmp_project_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR (cliProd.Prod_Job_Num IN
                          (
                              SELECT * FROM #tmp_client_prod_job_num_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          batch.Batch_Id >= @P_Batch_From
                          AND batch.Batch_Id <= @P_Batch_To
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
                  AND
                  (
                      @P_Work_Date_From IS NULL
                      OR
                      (
                          expense.Expense_Date >= @P_Work_Date_From
                          AND expense.Expense_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          sheet.Ssn >= @P_Ssn_From
                          AND sheet.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Work_State IS NULL
                      OR (expense.Work_State IN
                          (
                              SELECT * FROM #tmp_work_states
                          )
                         )
                  )
                  AND
                  (
                      @P_Res_State IS NULL
                      OR (eor_emp.[State] = @P_Res_State)
                  )
                  AND
                  (
                      inv_grp.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_Id_From IS NOT NULL
                              AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                          )
                          OR
                          (
                              @P_Invoice_Num_From IS NOT NULL
                              AND @P_Invoice_Num_From = @P_Invoice_Num_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND inv_grp.Is_Deleted = 0
              )
        GROUP BY cli.Client_Id,
                 cli.Client_Name,
                 clb.Addr_Line_1,
                 clb.Addr_Line_2,
                 clb.City,
				  clb.State,
                 clb.Zip,
                 clb.Contact_Last_Name,
                 clb.Contact_First_Name,
                 clb.Phone1,
                 clb.Phone2,
                 inv.Invoice_Id,
                 inv.Invoice_Num,
                 ing.Invoice_Group_Id,
                 sheet.Pay_Date,
                 sheet.Eor_Employee_W4_Fed_Id,
                 tcHed.Total_Gross,
                 expense.Expense_Rate,
                 batch.Batch_Id,
                 ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
                 tcHed.Timecard_Header_Id,
                 tcHed.Project_Employee_Id,
                 sheet.Eor_Employee_Id,
                 sheet.Ssn,
                 CONCAT(
                           ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                           ISNULL(sheet.First_Name, ''),
                           ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                       ),
                 sheet.Eor_Loan_Out_Corp_Id
        UNION ALL
        SELECT cli.Client_Id AS cl_idclient,
               cli.Client_Name AS cl_Clientname,
               clb.Addr_Line_1 AS cl_Addr_Line_1,
               clb.Addr_Line_2 AS cl_Addr_Line_2,
               clb.City AS cl_City,
			   clb.State AS cl_State,
               clb.Zip AS cl_Zip,
               clb.Phone1 AS cl_Phone1,
               clb.Phone2 AS cl_Phone2,
               CONCAT(clb.Contact_Last_Name, ', ', clb.Contact_First_Name) AS ATTN,
               inv.Invoice_Id AS idInvoice,
               inv.Invoice_Num AS invoicenum,
               batch.Batch_Id AS idbatch,
               '' AS projectnum,
               ing.Invoice_Group_Id AS invoicegroupId,
               sheet.Pay_Date AS invoicedate,
               '' AS payenddate,
               tcHed.Timecard_Header_Id AS idtimecard_header,
               MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, other.Other_Pay_Date)) AS min_work_date,
               MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, other.Other_Pay_Date)) AS max_work_date,
               tcHed.Project_Employee_Id AS idproject_employee,
               sheet.Eor_Employee_Id AS ideor_employee,
               (CASE
                    WHEN LEN(sheet.Ssn) = 9 THEN
                        RIGHT(sheet.Ssn, 4)
                    ELSE
                        sheet.Ssn
                END
               ) AS SSN,
               CONCAT(
                         ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                         ISNULL(sheet.First_Name, ''),
                         ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                     ) AS employeename,
               sheet.Eor_Employee_W4_Fed_Id AS fedid,
               tcHed.Total_Gross AS gross,
               0 AS total_hours,
               0 AS Pay_Rate,
               0 AS G_Gross,
               sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp
        FROM CapsPay.Pr_Invoice_Group inv_grp
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice_Group ing
                ON ing.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND ing.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch batch
                ON inv.Invoice_Id = batch.Invoice_Id
                   AND batch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON batch.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli
                ON proj.Client_Id = cli.Client_Id
            INNER JOIN CapsPay.Cl_Client_Billing_Contact clb
                ON clb.Client_Id = cli.Client_Id
                   AND clb.Is_Deleted = 0  AND clb.Addr_Type='P'
            INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                ON batch.Batch_Id = tcHed.Batch_Id
                   AND tcHed.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Other_Pay other
                ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
                   AND other.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Id
                   AND tcAdjust.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                   AND sheet.Is_Deleted = 0
            LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp
                ON sheet.Eor_Employee_Address_Res_Id = eor_emp.Eor_Employee_Address_Id
            LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
        WHERE (
                  inv_grp.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_Id_From IS NULL
                      OR
                      (
                          inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                          AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Num_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_Num_From
                          AND inv.Invoice_Num <= @P_Invoice_Num_To
                      )
                  )
                  AND
                  (
                      @P_Office_Id IS NULL
                      OR (batch.Office_Id = @P_Office_Id)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cli.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR (proj.Project_Id IN
                          (
                              SELECT * FROM #tmp_project_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR (cliProd.Prod_Job_Num >= @P_Client_Prod_Job_Num_Id)
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          batch.Batch_Id >= @P_Batch_From
                          AND batch.Batch_Id <= @P_Batch_To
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
                  AND
                  (
                      @P_Work_Date_From IS NULL
                      OR
                      (
                          other.Other_Pay_Date >= @P_Work_Date_From
                          AND other.Other_Pay_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          sheet.Ssn >= @P_Ssn_From
                          AND sheet.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Work_State IS NULL
                      OR (other.Work_State IN
                          (
                              SELECT * FROM #tmp_work_states
                          )
                         )
                  )
                  AND
                  (
                      @P_Res_State IS NULL
                      OR (eor_emp.State = @P_Res_State)
                  )
                  AND
                  (
                      inv_grp.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_Id_From IS NOT NULL
                              AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                          )
                          OR
                          (
                              @P_Invoice_Num_From IS NOT NULL
                              AND @P_Invoice_Num_From = @P_Invoice_Num_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND inv_grp.Is_Deleted = 0
              )
        GROUP BY cli.Client_Id,
                 cli.Client_Name,
                 clb.Addr_Line_1,
                 clb.Addr_Line_2,
                 clb.City,
				  clb.State,
                 clb.Zip,
                 clb.Phone1,
                 clb.Contact_Last_Name,
                 clb.Contact_First_Name,
                 clb.Phone2,
                 inv.Invoice_Id,
                 inv.Invoice_Num,
                 ing.Invoice_Group_Id,
                 sheet.Pay_Date,
                 sheet.Eor_Employee_W4_Fed_Id,
                 tcHed.Total_Gross,
                 batch.Batch_Id,
                 tcHed.Timecard_Header_Id,
                 tcHed.Project_Employee_Id,
                 sheet.Eor_Employee_Id,
                 sheet.Ssn,
                 CONCAT(
                           ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                           ISNULL(sheet.First_Name, ''),
                           ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                       ),
                 sheet.Eor_Loan_Out_Corp_Id
    ) zz
    GROUP BY cl_idclient,
             cl_Clientname,
             cl_Addr_Line_1,
             cl_Addr_Line_2,
             cl_City,
			 zz.cl_State,
             cl_Zip,
             cl_Phone1,
             cl_Phone2,
             ATTN,
             idInvoice,
             invoicenum,
             idbatch,
             projectnum,
             invoicegroupId,
             payenddate,min_work_date,max_work_date,
             idtimecard_header,
             idproject_employee,
             ideor_employee,
             SSN,
             employeename,
             gross,
             zz.total_hours,
             invoicedate,
             fedid,
             G_Gross,
             Pay_Rate,
             ideor_loan_out_corp
    UNION ALL
    --fee only batches
    SELECT clc.Client_Id AS cl_idclient,
           clc.Client_Name AS cl_Clientname,
           clb.Addr_Line_1 AS cl_Addr_Line_1,
           clb.Addr_Line_2 AS cl_Addr_Line_2,
           clb.City AS cl_City,
		   clb.State AS cl_State,
           clb.Zip AS cl_Zip,
           clb.Phone1 AS cl_Phone1,
           clb.Phone2 AS cl_Phone2,
           CONCAT(clb.Contact_Last_Name, ', ', clb.Contact_First_Name) AS ATTN,
           inv.Invoice_Id AS idInvoice,
           inv.Invoice_Num AS invoicenum,
           batch.Batch_Id AS idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS projectnum,
           inv.Invoice_Group_Id AS invoicegroupId,
           '' AS invoicedate,
           '' AS payenddate,
           NULL AS idtimecard_header,
           NULL AS min_work_date,
           NULL AS max_work_date,
           NULL AS idproject_employee,
           NULL AS ideor_employee,
           NULL AS ssn,
           NULL AS employeename,
           '' AS fedid,
           0 AS gross,
           0 AS total_hours,
           0 AS Pay_Rate,
           0 AS G_Gross,
           NULL AS ideor_loan_out_corp
    FROM CapsPay.Pr_Invoice_Group inv_grp
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch batch
            ON inv.Invoice_Id = batch.Invoice_Id
               AND batch.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client clc
            ON proj.Client_Id = clc.Client_Id
        INNER JOIN CapsPay.Cl_Client_Billing_Contact clb
            ON clb.Client_Id = clc.Client_Id
               AND clb.Is_Deleted = 0 AND clb.Addr_Type='P'
        LEFT JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = batch.Batch_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
    WHERE (
              inv_grp.Eor_Id = @P_Eor
              AND
              (
                  @P_Invoice_Group_Id_From IS NULL
                  OR
                  (
                      inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                      AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                  )
              )
              AND
              (
                  @P_Invoice_Num_From IS NULL
                  OR
                  (
                      inv.Invoice_Num >= @P_Invoice_Num_From
                      AND inv.Invoice_Num <= @P_Invoice_Num_To
                  )
              )
              AND
              (
                  @P_Office_Id IS NULL
                  OR (batch.Office_Id = @P_Office_Id)
              )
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
                  @P_Project_Id IS NULL
                  OR (proj.Project_Id IN
                      (
                          SELECT * FROM #tmp_project_id
                      )
                     )
              )
              AND
              (
                  @P_Client_Prod_Job_Num_Id IS NULL
                  OR (cliProd.Prod_Job_Num IN
                      (
                          SELECT * FROM #tmp_client_prod_job_num_id
                      )
                     )
              )
              AND
              (
                  @P_Batch_From IS NULL
                  OR
                  (
                      batch.Batch_Id >= @P_Batch_From
                      AND batch.Batch_Id <= @P_Batch_To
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
              AND
              (
                  inv_grp.Is_Sent_To_Accounting = 1
                  OR
                  (
                      (
                          @P_Invoice_Group_Id_From IS NOT NULL
                          AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                      )
                      OR
                      (
                          @P_Invoice_Num_From IS NOT NULL
                          AND @P_Invoice_Num_From = @P_Invoice_Num_To
                      )
                      OR
                      (
                          @P_Batch_From IS NOT NULL
                          AND @P_Batch_From = @P_Batch_To
                      )
                  )
              )
              AND tch.Timecard_Header_Id IS NULL
              AND
              (
                  @P_Ssn_From IS NULL
                  AND @P_Work_State IS NULL
                  AND @P_Res_State IS NULL
              )
              AND inv_grp.Is_Deleted = 0
          );


    --UPDATE tk
    --SET tk.employeename = CONCAT(tk.employeename, '*', '')
    --FROM #tmpkeys tk
    --    JOIN CapsPay.Eo_Eor_Employee emp
    --        ON tk.ideor_employee = emp.Eor_Employee_Id
    --           AND emp.Is_Deleted = 0
    --    JOIN CapsPay.Eo_Eor_Employee_Payment pay
    --        ON pay.Eor_Employee_Id = emp.Eor_Employee_Id
    --           AND pay.Is_Deleted = 0
    --WHERE ISNULL(emp.Is_Direct_Deposit, 0) = 1
    --      AND ISNULL(pay.Is_Paperless_Check_Stub, 0) = 1;

    INSERT #tmpbilling
    (
        idtimecard_header,
        projectnum,
        billing_state,
        sub_amount,
        sub_hours,
        fee_wcomp,
        Wc_Rate,
        Category,
        wcceiling
    )
    SELECT #tmpkeys.idtimecard_header,
           COALESCE(wc.Client_Prod_Job_Num_Id, #tmpkeys.projectnum, 0) AS projectnum,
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
           wc.Amount_Billed_On AS sub_amount,
           CASE
               WHEN wcst.Is_Based_On_Hours = 1 THEN
                   wc.Amount
               ELSE
                   0
           END AS sub_hours,
           ISNULL(wc.Amount, 0) AS fee_wcomp,
           wcst.Rate AS wc_Rate,
           wcc.Description AS Category,
           wcst.Limit AS wcceiling
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
            ON #tmpkeys.idtimecard_header = wc.Timecard_Header_Id
               AND #tmpkeys.projectnum = ISNULL(wc.Client_Prod_Job_Num_Id, #tmpkeys.projectnum)
               AND wc.Is_Deleted = 0
        INNER JOIN CapsPay.Cf_Wc_State wcst
            ON wcst.Wc_State_Id = wc.Wc_State_Id
               AND wcst.Is_Deleted = 0
        INNER JOIN CapsPay.Cf_Wc_Code wcc
            ON wcc.Wc_Code_Id = wc.Wc_Code_Id
               AND wc.Is_Deleted = 0
    WHERE (
              @P_Work_State IS NULL
              OR CASE
                     WHEN ISNULL(wc.Tk_Work_State, '') != '' THEN
                         wc.Tk_Work_State
                     ELSE
              (CASE
                   WHEN ISNULL(wc.Work_State, '') != '' THEN
                       wc.Work_State
                   ELSE
                       wc.State
               END
              )
                 END IN
                 (
                     SELECT * FROM #tmp_work_states
                 )
          );

	SELECT * FROM #tmpkeys AS tmpkeys
		  JOIN #tmpbilling AS billing ON billing.idtimecard_header = tmpkeys.idtimecard_header
		 LEFT  JOIN #eor_maintance eor ON eor.Timecard_Header_Id=billing.idtimecard_header
END;