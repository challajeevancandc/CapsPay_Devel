SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[rp_worker_comp]
    @P_Office_Id VARCHAR(50),
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
    @P_Invoice_Group_Id_From VARCHAR(50),
    @P_Invoice_Group_Id_To VARCHAR(50),
    @P_Invoice_Num_From VARCHAR(50),
    @P_Invoice_Num_To VARCHAR(50),
    @P_Batch_From VARCHAR(20),
    @P_Batch_To VARCHAR(20),
    @P_Invoice_Date_From VARCHAR(30),
    @P_Invoice_Date_To VARCHAR(30),
    @P_Work_Date_From VARCHAR(30),
    @P_Work_Date_To VARCHAR(30),
    @P_Ssn_From VARCHAR(50),
    @P_Ssn_To VARCHAR(50),
    @P_Work_State VARCHAR(50),
    @P_Res_State VARCHAR(50),
    @P_Aggregate_By VARCHAR(50),
    @P_Eor BIGINT,
    @P_User_Id BIGINT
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
	DROP TABLE IF EXISTS #projectbatch;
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
    DROP TABLE IF EXISTS #Distinctbatch;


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
        ATTN VARCHAR(100),
        idInvoice BIGINT,
        invoicenum BIGINT,
        idbatch NVARCHAR(300),
        projectnum NVARCHAR(300),
        invoicegroupId BIGINT,
        invoicedate DATE,
        idtimecard_header BIGINT,
        idproject_employee INT,
        ideor_employee INT,
        SSN VARCHAR(20),
        employeename VARCHAR(255),
        total_hours DECIMAL(20, 6),
        G_Gross DECIMAL(20, 2),
        ideor_loan_out_corp BIGINT
    );

	CREATE TABLE #projectbatch
	( aggregatedBy VARCHAR(100),
	  projectnum NVARCHAR(max),
	  idbatch NVARCHAR(max),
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

    DROP TABLE IF EXISTS #tmptimecardheader;
    SELECT DISTINCT
           cli.Client_Id AS cl_idclient,
           ISNULL(cli.Client_Name, '') AS Clientname,
           ISNULL(clb.Addr_Line_1, '') AS cl_Addr_Line_1,
           ISNULL(clb.Addr_Line_2, '') AS cl_Addr_Line_2,
           ISNULL(clb.City, '') AS cl_City,
           ISNULL(clb.State, '') AS cl_State,
           ISNULL(clb.Zip, '') AS cl_Zip,
           ISNULL(clb.Phone1, '') AS cl_Phone1,
           ISNULL(clb.Phone2, '') AS cl_Phone2,
           CONCAT(
                     ISNULL(clb.Contact_Last_Name, ''),
                     IIF(ISNULL(clb.Contact_Last_Name, '') != '', CONCAT(', ', ISNULL(clb.Contact_First_Name, '')), '')
                 ) AS ATTN,
           inv.Invoice_Id AS idInvoice,
           inv.Invoice_Num AS invoicenum,
           batch.Batch_Id AS idbatch,
           inv_grp.Invoice_Group_Id AS invoicegroupId,
           sheet.Pay_Date AS invoicedate,
           tcHed.Timecard_Header_Id AS idtimecard_header,
           tcHed.Project_Employee_Id AS idproject_employee,
           sheet.Eor_Employee_Id AS ideor_employee,
            CASE
                   WHEN Eor.logo_path IS NULL
                         OR Eor.logo_path = '' THEN
                     ''
                   ELSE
                     Eor.logo_path
                 END AS cli_Corp_Code,
           eor.Corp_Name AS cli_Corp_Name,
           eor.Addr_Line_1 AS cli_Addr_Line_1,
           eor.Addr_Line_2 AS cli_Addr_Line_2,
           eor.City AS cli_City,
           eor.State AS cli_State,
           eor.Zip AS cli_Zip,
           IIF(corp.Eor_Loan_Out_Corp_Id IS NOT NULL,
               CONCAT(   CASE
                             WHEN LEN(sheet.Ssn) = 9 THEN
                                 RIGHT(sheet.Ssn, 4)
                             ELSE
                                 sheet.Ssn
                         END,
                         '/',
                         corp.Fed_Id
                     ),
               CASE
                   WHEN LEN(sheet.Ssn) = 9 THEN
                       RIGHT(sheet.Ssn, 4)
                   ELSE
                       sheet.Ssn
               END) AS SSN,
           CONCAT(
                     ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                     ISNULL(sheet.First_Name, ''),
                     ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                 ) AS employeename,
           0 AS Pay_Rate,
           sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp,
           cli.Client_Id,
           cli.Client_Name,
		   --IIF(proj.Description IS NULL,proj.Job_Number,
		 CASE WHEN proj.Proj_Name=''
		  THEN ''
		  ELSE
		  proj.Proj_Name END  AS  job_num,
		  CASE WHEN @P_Aggregate_By='Invoice'
		  THEN inv.Invoice_Num
		  WHEN @P_Aggregate_By='CPJN'
		  THEN  ISNULL(tcHed.Client_Prod_Job_Num_Id,inv.Invoice_Num)
		  --THEN tcHed.Client_Prod_Job_Num_Id

		  WHEN @P_Aggregate_By='Project'
		  THEN batch.Project_Id
		  WHEN @P_Aggregate_By='Employee'
		  THEN sheet.Ssn ELSE ' ' END AS aggregatedBy 
    INTO #tmptimecardheader
    FROM CapsPay.Pr_Invoice_Group inv_grp
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch batch
            ON inv.Invoice_Id = batch.Invoice_Id
               AND batch.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client cli
            ON proj.Client_Id = cli.Client_Id
        LEFT JOIN CapsPay.Cl_Client_Billing_Contact clb
            ON clb.Client_Id = cli.Client_Id
               AND clb.Is_Deleted = 0
               AND clb.Addr_Type = 'P'
        INNER JOIN CapsPay.Tc_Timecard_Header tcHed
            ON batch.Batch_Id = tcHed.Batch_Id
               AND tcHed.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet sheet
            ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
               AND sheet.Is_Deleted = 0
        JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = inv_grp.Eor_Id
               AND eor.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Address eor_emp
            ON sheet.Eor_Employee_Address_Res_Id = eor_emp.Eor_Employee_Address_Id
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = eor_emp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp
            ON corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
               AND corp.Is_Deleted = 0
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
                  @P_Ssn_From IS NULL
                  OR
                  (
                      sheet.Ssn >= @P_Ssn_From
                      AND sheet.Ssn <= @P_Ssn_To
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
          );

    DROP TABLE IF EXISTS #tmpbilling_details;
    SELECT CASE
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
           END AS wcstate,
           tch.idtimecard_header,
           tch.job_num AS projectnum,
           SUM(   CASE
                      WHEN wcst.Is_Based_On_Hours = 1 THEN
                          0
                      ELSE
                          wc.Amount_Billed_On
                  END
              ) AS sub_amount,
           SUM(   CASE
                      WHEN wcst.Is_Based_On_Hours = 1 THEN
                          wc.Amount_Billed_On
                      ELSE
                          0
                  END
              ) AS sub_hours,
           SUM(ISNULL(wc.Amount, 0)) AS fee_wcomp,
           wcst.Rate AS wc_Rate,
           ISNULL(occ.Wcomp_Type_Code,'') AS Category,
          IIF(wcst.Limit=0, '',CONCAT('$',wcst.Limit)) AS wcceiling
    INTO #tmpbilling_details
    FROM #tmptimecardheader tch
        JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
            ON tch.idtimecard_header = wc.Timecard_Header_Id
               AND wc.Is_Deleted = 0
		INNER JOIN CapsPay.Hg_Schedule_Occupation occ ON occ.Schedule_Occupation_Id = wc.Schedule_Occupation_Id AND occ.Is_Deleted=0
        INNER JOIN CapsPay.Cf_Wc_State wcst
            ON wcst.Wc_State_Id = wc.Wc_State_Id
               AND wcst.Is_Deleted = 0
    GROUP BY wc.Work_State,
             tch.idtimecard_header,
             wc.State,
             wc.Tk_Work_State,
             tch.job_num,
             wcst.Rate,
             ISNULL(occ.Wcomp_Type_Code,''),
             wcst.Limit;
			
			  DROP TABLE IF EXISTS #tmpgross
			 CREATE TABLE #tmpgross
			 ( idtimecard_header BIGINT,
			 idInvoice BIGINT,
             pay_amount decimal(20,6),
			 total_hours decimal(9,6),
			 Work_State varchar(20),
			 Client_Prod_Job_Num_Id int,
			Is_Negative_Adjustment bit,
			is_corp int,
			Is_Holiday bit,
			Is_Vacation bit,
			Is_Taxable bit,
		    min_work_date date,
		    max_work_date date
			 ) 

	INSERT INTO #tmpgross
	(
	    idtimecard_header,
		idInvoice,
	    pay_amount,
	    total_hours,
	    Work_State,
	    Client_Prod_Job_Num_Id,
	    Is_Negative_Adjustment,
	    is_corp,
	    Is_Holiday,
	    Is_Vacation,
	    Is_Taxable,
		min_work_date,
		max_work_date
	)
        SELECT DISTINCT tch. idtimecard_header AS idtimecard_header,
		tch.idInvoice AS idInvoice,
               SUM(tcg.G_Gross) pay_amount,
               SUM(tcg.G_Hours) AS total_hours,
               tcg.Work_State,
               tcg.Client_Prod_Job_Num_Id,
               tcadjust.Is_Negative_Adjustment,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               payType.Is_Holiday,
               payType.Is_Vacation,
               payType.Is_Taxable,
               MIN(IIF(tcAdjust.is_negative_adjustment = 1, NULL, tcg.work_start_date)) AS min_work_date,
               MAX(IIF(tcAdjust.is_negative_adjustment = 1, NULL, tcg.work_end_date)) AS max_work_date
        FROM #tmptimecardheader tch
            INNER JOIN CapsPay.vw_tc_timecard_gross tcg
                ON tcg.Timecard_Header_Id = tch.idtimecard_header
                   AND tcg.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadjust
                ON tcadjust.Timecard_Header_Id = tch.idtimecard_header
                   AND tcadjust.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tch.ideor_employee = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Pay_Type payType
                ON tcg.Pay_Type_Id = payType.Pay_Type_Id
        WHERE (
                  @P_Work_Date_From IS NULL
                  OR
                  (
                      tcg.Work_Start_Date >= @P_Work_Date_From
                      AND tcg.Work_Start_Date <= @P_Work_Date_To
                  )
              )
              AND
              (
                  @P_Work_State IS NULL
                  OR (tcg.Work_State IN
                      (
                          SELECT * FROM #tmp_work_states
                      )
                     )
              )
        GROUP BY tch.idtimecard_header,
				 tch.idInvoice,
                 tcg.Work_State,
                 tcg.Client_Prod_Job_Num_Id,
                 tcadjust.Is_Negative_Adjustment,
                 eor.Employee_Type_Id,
                 payType.Is_Holiday,
                 payType.Is_Vacation,
                 payType.Is_Taxable


         INSERT INTO #tmpgross
       (
           idtimecard_header,
		   idInvoice,
           pay_amount,
           total_hours,
           Work_State,
           Client_Prod_Job_Num_Id,
           Is_Negative_Adjustment,
           is_corp,
           Is_Holiday,
           Is_Vacation,
           Is_Taxable,
		   min_work_date,
		   max_work_date
       )
        SELECT DISTINCT tch.idtimecard_header AS idtimecard_header,
			   tch.idInvoice AS idInvoice,
               SUM(expense.Expense_Amount) pay_amount,
               expense.Expense_Quantity AS total_hours,
               expense.Work_State,
               expense.Client_Prod_Job_Num_Id,
               tcadjust.Is_Negative_Adjustment,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               expense.Is_Holiday,
               expense.Is_Vacation,
               expense.Is_Taxable,
			   MIN(IIF(tcAdjust.is_negative_adjustment = 1, NULL, expense.expense_date)) AS min_work_date,
               MAX(IIF(tcAdjust.is_negative_adjustment = 1, NULL, expense.expense_date)) AS max_work_date
        FROM #tmptimecardheader tch
            INNER JOIN CapsPay.vw_tc_expense expense
                ON expense.Timecard_Header_Id = tch.idtimecard_header
                   AND expense.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadjust
                ON tcadjust.Timecard_Header_Id = tch.idtimecard_header
                   AND tcadjust.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tch.ideor_employee = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        WHERE 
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
                  @P_Work_State IS NULL
                  OR (expense.Work_State IN
                      (
                          SELECT * FROM #tmp_work_states
                      )
                     )
              )
        GROUP BY tch.idtimecard_header,
				 tch.idInvoice,
                 expense.Expense_Quantity,
                 expense.Work_State,
                 expense.Client_Prod_Job_Num_Id,
                 tcadjust.Is_Negative_Adjustment,
                 eor.Employee_Type_Id,
                 expense.Is_Holiday,
                 expense.Is_Vacation,
                 expense.Is_Taxable

       INSERT INTO #tmpgross
    (
        idtimecard_header,
		idInvoice,
        pay_amount,
        total_hours,
        Work_State,
        Client_Prod_Job_Num_Id,
        Is_Negative_Adjustment,
        is_corp,
        Is_Holiday,
        Is_Vacation,
        Is_Taxable,
		min_work_date,
		max_work_date
    )
        SELECT DISTINCT tch.idtimecard_header,
			   tch.idInvoice,
               SUM(other.Other_Pay_Total_Gross) pay_amount,
               other.other_pay_quantity AS total_hours,
               other.Work_State,
               0 AS Client_Prod_Job_Num_Id,
               tcAdjust.Is_Negative_Adjustment,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               other.Is_Holiday,
               other.Is_Vacation,
               other.Is_Taxable,
			   MIN(IIF(tcAdjust.is_negative_adjustment = 1, NULL, other.other_pay_date)) AS min_work_date,
               MAX(IIF(tcAdjust.is_negative_adjustment = 1, NULL, other.other_pay_date)) AS max_work_date
        FROM #tmptimecardheader tch
            INNER JOIN CapsPay.vw_Tc_Other_Pay other
                ON other.Timecard_Header_Id = tch.idtimecard_header
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                ON tch.idtimecard_header = tcAdjust.Timecard_Header_Id
                   AND tcAdjust.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tch.ideor_employee = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
				   WHERE (
                  @P_Work_Date_From IS NULL
                  OR
                  (
                      OTHER.Other_Pay_Date >= @P_Work_Date_From
                      AND OTHER.Other_Pay_Date <= @P_Work_Date_To
                  )
              )
              AND
              (
                  @P_Work_State IS NULL
                  OR (OTHER.Work_State IN
                      (
                          SELECT * FROM #tmp_work_states
                      )
                     )
              )
        GROUP BY tch.idtimecard_header,
				 tch.idInvoice,
                 other.Work_State,
				 other.Other_Pay_Rate,
                 other.other_pay_quantity,
                 tcAdjust.Is_Negative_Adjustment,
                 eor.Employee_Type_Id,
                 other.Is_Holiday,
                 other.Is_Vacation,
                 other.Is_Taxable 

	  SELECT idInvoice,
             FORMAT(MIN(min_work_date),'MM/dd/yyyy') AS inv_min_work_date,
             FORMAT(MAX(max_work_date),'MM/dd/yyyy') AS inv_max_work_date
      INTO   #tmpinvoice
      FROM   #tmpgross
      GROUP  BY idInvoice

	  	 SELECT DISTINCT
       result.aggregatedBy,
       result.job_num,
       result.idbatch
		INTO #Distinctbatch
	FROM #tmptimecardheader result WITH (NOLOCK);

	   INSERT INTO #projectbatch
	   (
	       aggregatedBy,
	       projectnum,
	       idbatch
	   )
	
	( SELECT  result.aggregatedBy,
	  STUFF(
			   (
				   SELECT DISTINCT
						  CONCAT(',', i.job_num)
				   FROM #Distinctbatch i
				   WHERE result.aggregatedBy = i.aggregatedBy
				   FOR XML PATH('')
			   ),
			   1,
			   1,
			   ''
					) AS projectnum,
					STUFF(
			   (
				   SELECT DISTINCT
						  CONCAT(',', i.idbatch)
				   FROM #Distinctbatch i
				   WHERE result.aggregatedBy = i.aggregatedBy
				   FOR XML PATH('')
			   ),
			   1,
			   1,
			   ''
					) AS idbatch
	FROM #Distinctbatch result WITH (NOLOCK)
	GROUP BY result.aggregatedBy )

	SELECT tch.aggregatedBy,tch.idtimecard_header, tch.cli_Corp_Name,tch.cli_Corp_Code,
           tch.cli_Addr_Line_1,
           tch.cli_Addr_Line_2,
           tch.cli_City,
           tch.cli_State,
           tch.cli_Zip,
           tch.Clientname,
           tch.cl_Addr_Line_1,
           tch.cl_Addr_Line_2,
           tch.cl_City,
           tch.cl_State,
           tch.cl_Zip,
           tch.invoicenum,tch.invoicegroupId,
           tch.invoicedate,
           CONCAT(inv.inv_min_work_date,' - ',inv.inv_max_work_date)AS payenddate,
           --details.projectnum,
           projectbatch.projectnum AS projectnum,


           tch.cl_Phone1,tch.cl_Phone2,
           tch.ATTN,
           --tch.idbatch,
		   projectbatch.idbatch AS idbatch,
           tch.employeename,
           tch.SSN,
           CONVERT(DECIMAL(20,2),SUM(gross.pay_amount)) AS G_Gross,
           SUM(gross.total_hours) AS total_hours,
		   gross.Work_State
		   INTO #tresult

    FROM #tmptimecardheader tch
        JOIN #tmpgross gross
            ON gross.idtimecard_header = tch.idtimecard_header
		JOIN #tmpinvoice inv 
			ON inv.idInvoice = gross.idInvoice
			LEFT JOIN #projectbatch projectbatch
			ON projectbatch.aggregatedBy = tch.aggregatedBy

	
			 
    GROUP BY tch.aggregatedBy,tch.cli_Corp_Name,tch.cli_Corp_Code,tch.idtimecard_header,
             tch.cli_Addr_Line_1,
             tch.cli_Addr_Line_2,
             tch.cli_City,
             tch.cli_State,
             tch.cli_Zip,inv.inv_min_work_date,inv.inv_max_work_date,
             tch.Clientname,
             tch.cl_Addr_Line_1,
             tch.cl_Addr_Line_2,
             tch.cl_City,
             tch.cl_State,
             tch.cl_Zip,
             tch.invoicenum,tch.invoicegroupId,
             tch.invoicedate,
             CONCAT(inv.inv_min_work_date,' - ',inv.inv_max_work_date),
           projectbatch.projectnum,

             tch.cl_Phone1,tch.cl_Phone2,
             tch.ATTN,
             --tch.idbatch,
		   projectbatch.idbatch,


             tch.employeename,
             tch.SSN,
			 gross.Work_State
    ORDER BY gross.Work_State;

SELECT result.aggregatedBy,result.cli_Corp_Name,result.cli_Corp_Code,
           UPPER(result.cli_Addr_Line_1) AS cli_Addr_Line_1,
           UPPER(result.cli_Addr_Line_2) AS cli_Addr_Line_2,
           UPPER(result.cli_City) AS cli_City,
           UPPER(result.cli_State) AS cli_State,
           result.cli_Zip,
           result.Clientname,
		   CONCAT(result.cl_Addr_Line_1,IIF(ISNULL(result.cl_Addr_Line_2,'')!='',','+result.cl_Addr_Line_2,'')) AS cl_Addr_Line_1,
           '' AS cl_Addr_Line_2,
           result.cl_City,
           result.cl_State,
           result.cl_Zip,
           result.invoicenum,result.invoicegroupId,
           result.invoicedate,
           result.payenddate,
           --STRING_AGG(details.projectnum,','),
		  result.projectnum AS projectnum,

           result.cl_Phone1,result.cl_Phone2,
           result.ATTN,
           --STRING_AGG(result.idbatch,','),
		   result.idbatch AS idbatch,
           result.employeename,
           result.SSN,
           SUM(result.G_Gross) AS G_Gross,
           details.Category,
           SUM(result.total_hours) AS total_hours,
           SUM(details.sub_amount) AS sub_amount,
           SUM(sub_hours) AS sub_hours,
           wc_Rate AS wc_Rate,
           SUM(fee_wcomp) AS fee_wcomp,
           wcceiling AS wcceiling,
           wcstate 
		   FROM #tresult result
	JOIN #tmpbilling_details details 
			ON details.idtimecard_header = result.idtimecard_header
				AND details.wcstate=result.Work_State
				
			
	GROUP BY result.aggregatedBy,result.cli_Corp_Name,result.cli_Corp_Code,
           result.cli_Addr_Line_1,
           result.cli_Addr_Line_2,
           result.cli_City,
           result.cli_State,details.wcceiling,
           result.cli_Zip,
           result.Clientname,
           result.cl_Addr_Line_1,
           result.cl_Addr_Line_2,
           result.cl_City,
           result.cl_State,
           result.cl_Zip,
           result.invoicenum,result.invoicegroupId,
           result.invoicedate,
           result.payenddate,
           --details.projectnum,
		   result.projectnum,

           result.cl_Phone1,result.cl_Phone2,
           result.ATTN,
           --result.idbatch,
		   result.idbatch,

           result.employeename,
           result.SSN,
           details.Category,
           wc_Rate,
           wcstate 
		   ORDER BY result.aggregatedBy,details.wcstate,result.employeename
	
	DROP TABLE IF EXISTS #projectbatch;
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
    DROP TABLE IF EXISTS #Distinctbatch;	   
END;
GO