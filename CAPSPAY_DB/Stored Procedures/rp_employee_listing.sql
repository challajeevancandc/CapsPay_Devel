SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE CapsPay.[rp_employee_listing]@P_Work_State        VARCHAR(MAX),
                                            @P_Res_State         VARCHAR(MAX),
                                            @P_Office_Id           VARCHAR(MAX),
                                            @P_Client_Id      VARCHAR(MAX),
                                            @P_Project_Id     VARCHAR(MAX),
                                            @P_CPJob_From       VARCHAR(50),
                                            @P_CPJob_To         VARCHAR(50),
                                            @P_Invoice_Date_From VARCHAR(50),
                                            @P_Invoice_Date_To   VARCHAR(50),
                                            @P_Check_Date_From   VARCHAR(50),
                                            @P_Check_Date_To     VARCHAR(50),
                                            @P_Work_Date_From    VARCHAR(50),
                                            @P_Work_Date_To      VARCHAR(50),
                                            @P_L_Print_Days       SMALLINT,
                                            @P_L_Print_Hours      SMALLINT,
                                            @P_L_Print_YTD        SMALLINT,
                                            @P_Aggregate_By      VARCHAR(50),
                                            @P_Order_By          VARCHAR(50),
                                            @P_Print_Params      SMALLINT,
                                            @P_Eor              BIGINT,
                                            @P_User_Id           BIGINT
AS
    SPROC:



  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    
	   IF isnull(@P_Eor, '57') = '57' -- running from CR, not Application
        BEGIN
            SET @P_Work_State = NULL
            SET @P_Res_State = NULL
            SET @P_Office_Id = NULL
            SET @P_Client_Id = 'AEG LIVE - LOS ANGELES'
            SET @P_Project_Id = NULL
            SET @P_CPJob_From = '1'
            SET @P_CPJob_To = '1'
            SET @P_Invoice_Date_From = '2014-02-02'
            SET @P_Invoice_Date_To = '2014-02-08'
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_L_Print_Days = NULL
            SET @P_L_Print_Hours = NULL
            SET @P_L_Print_YTD = NULL
            SET @P_Aggregate_By = 'Project'
            SET @P_Order_By = 'SSN'
            SET @P_Print_Params = 1
            SET @P_Eor = 1
            SET @P_User_Id = 1779
        END

      -- Development
      DECLARE @ParamStr VARCHAR(8000)
      DECLARE @UserName VARCHAR(200)
      DECLARE @Eor VARCHAR(8000)
      DECLARE @ReportTitle VARCHAR(8000)
	  DECLARE @Sql NVARCHAR(MAX)

	  	  --  -----------------------------------
	  --  Parameter Temp tables
	  --  -----------------------------------
	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id
	  
	  IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

	  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

	  IF OBJECT_ID('tempdb..#tmp_state_code') IS NOT NULL
        DROP TABLE #tmp_state_code
	  
	  IF OBJECT_ID('tempdb..#tmp_res_code') IS NOT NULL
        DROP TABLE #tmp_res_code



	  CREATE TABLE #tmp_state_code
	    (
	       state_code VARCHAR(2)
	    )	  
	  IF @P_Work_State IS NOT NULL     
	  
	  BEGIN
	  
	  INSERT into #tmp_state_code
		SELECT LTRIM(RTRIM(m.n.value('.[1]','varchar(8000)')))  AS state_code
				FROM
					(
						SELECT CAST('<XMLRoot><RowData>' + REPLACE(@P_Work_State,',','</RowData><RowData>') + '</RowData></XMLRoot>' AS XML) AS x
					)t
			CROSS APPLY x.nodes('/XMLRoot/RowData')m(n)
	  
	  END

	  CREATE TABLE #tmp_res_code
	    (
	       res_code VARCHAR(2)
	    )	  
	  IF @P_Res_State IS NOT NULL     
	  
	  BEGIN
	  
	  INSERT into #tmp_res_code
		SELECT LTRIM(RTRIM(m.n.value('.[1]','varchar(8000)')))  AS state_code
				FROM
					(
						SELECT CAST('<XMLRoot><RowData>' + REPLACE(@P_Res_State,',','</RowData><RowData>') + '</RowData></XMLRoot>' AS XML) AS x
					)t
			CROSS APPLY x.nodes('/XMLRoot/RowData')m(n)
	  
	  END

	  CREATE TABLE #tmp_client_Id
	    (
	       client_id INT
	    )
	  IF @P_Client_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_client_Id Select '
	           + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END

	  CREATE TABLE #tmp_office_id
	    (
	       office_id INT
	    )
	  IF @P_office_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_office_id Select '
	           + REPLACE(@P_Office_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
	  END

	  CREATE TABLE #tmp_project_id
	    (
	       project_id INT
	    )
	  IF @P_Project_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_project_id Select '
	           + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
	  END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @ParamStr = ''

      IF @P_Work_State IS NOT NULL
        BEGIN
            SET @ParamStr = @ParamStr
                                 + 'Work State: '+@P_Work_State
        END

      IF @P_Res_State IS NOT NULL
        BEGIN
            SET @ParamStr = @ParamStr
                                 + 'Residence State: '+@P_Res_State

        END

	  IF @P_Office_Id IS NOT NULL
		SET @ParamStr = concat(@ParamStr, 'Office: ', (SELECT     CONVERT(VARCHAR(Max), office.Process_Center_Name) + ', '
                                     FROM      CapsPay.Ax_Office office
									 INNER JOIN #tmp_office_id	on office.Office_Id = #tmp_office_id.office_id
                                     FOR Xml Path('')))
      ELSE
        SET @ParamStr = @ParamStr
                             + ';    '

	  IF @P_Client_Id IS NOT NULL
		SET @ParamStr = concat(@ParamStr, 'Client #: ', (SELECT     CONVERT(VARCHAR(Max), clc.am_customer_num) + ', '
                                     FROM      CapsPay.cl_client clc
									 INNER JOIN #tmp_Client_id	on clc.Client_Id = #tmp_Client_id.Client_Id
                                     FOR Xml Path('')))

	  IF @P_Project_Id IS NOT NULL
		SET @ParamStr = concat(@ParamStr, 'Project: ', (SELECT     CONVERT(VARCHAR(Max), proj.Proj_Name) + ', '
                                     FROM      CapsPay.Cl_Project proj
									 INNER JOIN #tmp_project_id	on proj.Project_Id = #tmp_project_id.Project_Id
                                     FOR Xml Path('')))

      IF @P_CPJob_From IS NOT NULL
        BEGIN
            SET @ParamStr =CONCAT(@ParamStr
                                 ,'Client Production Job: ',@P_CPJob_From)

            IF @P_CPJob_To IS NOT NULL
               AND @P_CPJob_To != @P_CPJob_From
              SET @ParamStr = CONCAT(@ParamStr
                                   ,' to ',@P_CPJob_To,';    ')
            ELSE
              SET @ParamStr =CONCAT(@ParamStr
                                   ,';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Invoice Date: ',FORMAT(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy') )

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @ParamStr = CONCAT(@ParamStr,
                                   ' to ',FORMAT(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'),';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr,
                                    ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr,
                                 'Check Date: ',FORMAT(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy') )

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @ParamStr = CONCAT(@ParamStr
                                   ,' to ',FORMAT(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   ,';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 ,'Work Date: ',FORMAT(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy') )

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',FORMAT(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr =CONCAT( @ParamStr
                                   ,';    ')
        END

      IF @P_L_Print_Days IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             ,'Include Days: ',(CASE @P_L_Print_Days WHEN 1 THEN 'Yes' ELSE 'No' END), ';    ')

      IF @P_L_Print_Hours IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             ,'Include Hours: ',(CASE @P_L_Print_Hours WHEN 1 THEN 'Yes' ELSE 'No' END), ';    ')

      IF @P_L_Print_YTD IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Include YTD Amount: ',(CASE @P_L_Print_YTD WHEN 1 THEN 'Yes' ELSE 'No' END), ';    ' )

      IF @P_Aggregate_By IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Aggregate By: ',@P_Aggregate_By, ';    ')

      IF @P_Order_By IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             ,'Order By: ',@P_Order_By, ';    ')

      --  -----------------------------------
      --  Variables/Temp tables 
      --  -----------------------------------
      --
      --  variables 
      --
      IF(isnull((@P_Aggregate_By), '') = '')
        SET @P_Aggregate_By = 'Project'

      IF(isnull((@P_Aggregate_By), '') = '')
        SET @P_Aggregate_By = 'SSN'

      SET @UserName = (SELECT CONCAT(isnull(usr.first_Name, '')
                                        , ' '
                                        , isnull(usr.last_name, ''))
                                 FROM   CapsPay.Sys_Security_User usr
                                 WHERE  usr.Security_User_Id = @P_User_Id) 
      SET @Eor = (SELECT corp_name
                            FROM   aa_eor
                            WHERE  Eor_Id = @P_Eor
                                   AND Is_Deleted = 0) 
      SET @ReportTitle = 'Customer Employee Listing' 

      --
      IF OBJECT_ID('tempdb..#tmpKeysTC') IS NOT NULL
        DROP TABLE #tmpKeysTC

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      --
      CREATE TABLE #tmpKeysTC
        (
           idPay_sheet           BIGINT,
           idTimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           work_days             DECIMAL(18, 0),
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           gross                 DECIMAL(18, 2)
        )

      CREATE TABLE #tmpKeys
        (
           am_customer_num       VARCHAR(50),
           Client_Name           VARCHAR(100),
           Proj_Name             VARCHAR(100),
           idclient_prod_job_num BIGINT,
           ideor_employee        BIGINT,
           ideor_loan_out_corp   BIGINT,
           idPay_sheet_max       BIGINT,
           pay_date_max          DATE,
           work_days             DECIMAL(18, 0),
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           gross                 DECIMAL(18, 2)
        )

      CREATE TABLE #tResult
        (
           ideor_employee BIGINT,
           ccustno        VARCHAR(50),
           ccustprdno     VARCHAR(50),
           cprddesc       VARCHAR(150),
           cssn           VARCHAR(15),
           cempname       VARCHAR(150),
           cgender        VARCHAR(1),
           cemail         VARCHAR(150),
           cphoneno       VARCHAR(12),
           caddr1         VARCHAR(150),
           caddr2         VARCHAR(150),
           ccity          VARCHAR(150),
           cstate         VARCHAR(150),
           czip           VARCHAR(150),
           cfedid         VARCHAR(50),
           cempyco        VARCHAR(100),
           ccompany       VARCHAR(150),
           cjobname       VARCHAR(150),
           nytdamt        DECIMAL(16, 2),
           ndays          DECIMAL(10, 0),
           nP001units     DECIMAL(16, 2),
           -- additional columns for AM variables
           AM_cReportUser VARCHAR(50),
           AM_cCompany    VARCHAR(100),
           AM_cTitle      VARCHAR(50),
           paramStr       VARCHAR(255)
        )

      IF @P_Eor IS NULL -- Crystal Verify
        BEGIN
            SELECT *
            FROM   #tResult

            RETURN
        END

      INSERT #tmpKeysTC
            SELECT MAX(Pay_Sheet_Id)									AS idPay_sheet,
             Timecard_Header_Id									AS idTimecard_header,
             isnull(MAX(Client_Prod_Job_Num_Id), 0)		AS idclient_prod_job_num,
             CASE
               WHEN MAX(timecard_type) = 'HRC'
                    AND MAX(work_end_date) != MAX(work_start_date) THEN
                 DATEDIFF(DAY, MAX(work_start_date), MAX(work_end_date))
                 + 1
               ELSE
                 COUNT(DISTINCT CASE
									WHEN ISNULL(Is_actual_work,0) != 0
										OR (rate_units = 'H'
                                            AND isnull(pay_units, 0) != 0) THEN
											work_start_date
                                  ELSE
                                    NULL
                                END)
				END												AS work_days,
             SUM(CASE
                   WHEN isnull(is_actual_work, 0) != 0 THEN
                     pay_units
                   ELSE
                     CASE
                       WHEN rate_units = 'H' THEN
                         isnull(pay_units, 0)
                       ELSE
                         0
                     END
                 END)											AS actual_work_hours,
             SUM(CASE
                   WHEN rate_units = 'H' THEN
                     isnull(pay_units, 0)
                   ELSE
                     0
                 END)											AS pay_units,
             SUM(isnull(pay_amount, 0))							AS gross
	  FROM
	  (
	  SELECT
			 tcHed.Pay_Sheet_Id
			 ,tcHed.Timecard_Header_Id
			 ,cliProd.Client_Prod_Job_Num_Id
			 ,tType.Timecard_Type
			 ,tcHed.Rate_Units
			 ,tcGross.work_start_date
			 ,tcGross.Work_End_Date
			 ,tcGross.Is_Actual_Work
			 ,tcGross.G_Hours					AS pay_units
			 ,tcGross.G_Gross					AS pay_amount
      FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Pr_Invoice inv ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                          AND inv.Is_Deleted = 0
                                          AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch ON inv.Invoice_Id = batch.Invoice_Id
                                          AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client clc			ON proj.Client_Id = clc.Client_Id
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON batch.Batch_Id = tcHed.Batch_Id
															AND	tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Gross tcGross	ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
															AND tcGross.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet			ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
															AND sheet.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Type tType		ON tcHed.Timecard_Type_Id = tType.Timecard_Type_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tcGross.Client_Prod_Job_Num_Id, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
      WHERE  inv_grp.Eor_Id = @P_Eor
             AND (@P_Client_Id IS NULL 
						  OR (clc.Client_Id IN (SELECT * FROM #tmp_client_Id)) )
             AND (@P_Invoice_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Invoice_Date_From
                       AND inv_grp.pay_date <= @P_Invoice_Date_To))
             AND (@P_Check_Date_From IS NULL
                   OR (sheet.pay_date >= @P_Check_Date_From
                       AND sheet.pay_date <= @P_Check_Date_To))
             AND (@P_Project_Id IS NULL 
						  OR (proj.Project_Id IN (SELECT * FROM #tmp_project_id)) )
             AND (@P_Work_Date_From IS NULL
                   OR (tcGross.work_start_date >= @P_Work_Date_From
                       AND tcGross.work_end_date <= @P_Work_Date_To))
             AND (@P_CPJob_From IS NULL
                   OR (cliProd.prod_job_num >= @P_CPJob_From
                       AND cliProd.prod_job_num <= @P_CPJob_To))
             AND (@P_Work_State IS NULL 
						  OR (tcGross.Work_State IN (SELECT * FROM #tmp_state_code)) )
             AND	(@P_Res_State IS NULL 
						  OR (eor_emp_addr.State IN (SELECT * FROM	#tmp_res_code)) )
             AND inv_grp.is_sent_to_accounting = 1
             AND inv_grp.Is_Deleted = 0
	  UNION ALL
	  SELECT
			 tcHed.Pay_Sheet_Id
			 ,tcHed.Timecard_Header_Id
			 ,cliProd.Client_Prod_Job_Num_Id
			 ,tType.Timecard_Type
			 ,tcHed.Rate_Units
			 ,expense.Expense_Date				AS work_start_date
			 ,expense.Expense_Date				AS work_end_date
			 ,0									AS Is_Actual_Work
			 ,expense.Expense_Quantity			AS pay_units
			 ,expense.Expense_Amount			AS pay_amount
      FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Pr_Invoice inv				ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
															AND inv.Is_Deleted = 0
															AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch				ON inv.Invoice_Id = batch.Invoice_Id
															AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj				ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client clc				ON proj.Client_Id = clc.Client_Id
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON batch.Batch_Id = tcHed.Batch_Id
															AND	tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Expense expense			ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
															AND expense.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet			ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
															AND sheet.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Type tType		ON tcHed.Timecard_Type_Id = tType.Timecard_Type_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd		ON COALESCE(expense.Client_Prod_Job_Num_Id, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
      WHERE  inv_grp.Eor_Id = @P_Eor
             AND (@P_Client_Id IS NULL 
						  OR (clc.Client_Id IN (SELECT * FROM #tmp_client_Id)) )
             AND (@P_Invoice_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Invoice_Date_From
                       AND inv_grp.pay_date <= @P_Invoice_Date_To))
             AND (@P_Check_Date_From IS NULL
                   OR (sheet.pay_date >= @P_Check_Date_From
                       AND sheet.pay_date <= @P_Check_Date_To))
             AND (@P_Project_Id IS NULL 
						  OR (proj.Project_Id IN (SELECT * FROM #tmp_project_id)) )
             AND (@P_Work_Date_From IS NULL
                   OR (expense.Expense_Date >= @P_Work_Date_From
                       AND expense.Expense_Date <= @P_Work_Date_To))
             AND (@P_CPJob_From IS NULL
                   OR (cliProd.prod_job_num >= @P_CPJob_From
                       AND cliProd.prod_job_num <= @P_CPJob_To))
             AND (@P_Work_State IS NULL 
						  OR (expense.Work_State IN (SELECT * FROM #tmp_state_code)) )
             AND	(@P_Res_State IS NULL 
						  OR (eor_emp_addr.State IN (SELECT * FROM	#tmp_res_code)) )
             AND inv_grp.is_sent_to_accounting = 1
             AND inv_grp.Is_Deleted = 0
	  UNION ALL
	  SELECT
			 tcHed.Pay_Sheet_Id
			 ,tcHed.Timecard_Header_Id
			 ,cliProd.Client_Prod_Job_Num_Id
			 ,tType.Timecard_Type
			 ,tcHed.Rate_Units
			 ,other.Other_Pay_Date				AS work_start_date
			 ,other.Other_Pay_Date				AS work_end_date
			 ,0									AS Is_Actual_Work
			 ,other.Other_Pay_Quantity			AS pay_units
			 ,other.Other_Pay_Total_Gross		AS pay_amount
      FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Pr_Invoice inv				ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
															AND inv.Is_Deleted = 0
															AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch				ON inv.Invoice_Id = batch.Invoice_Id
															AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj				ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client clc				ON proj.Client_Id = clc.Client_Id
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON batch.Batch_Id = tcHed.Batch_Id
															AND	tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Other_Pay other			ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
															AND other.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet			ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
															AND sheet.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Type tType		ON tcHed.Timecard_Type_Id = tType.Timecard_Type_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.cl_client_prod_job_num cliProd		ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
      WHERE  inv_grp.Eor_Id = @P_Eor
             AND (@P_Client_Id IS NULL 
						  OR (clc.Client_Id IN (SELECT * FROM #tmp_client_Id)) )
             AND (@P_Invoice_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Invoice_Date_From
                       AND inv_grp.pay_date <= @P_Invoice_Date_To))
             AND (@P_Check_Date_From IS NULL
                   OR (sheet.pay_date >= @P_Check_Date_From
                       AND sheet.pay_date <= @P_Check_Date_To))
             AND (@P_Project_Id IS NULL 
						  OR (proj.Project_Id IN (SELECT * FROM #tmp_project_id)) )
             AND (@P_Work_Date_From IS NULL
                   OR (other.Other_Pay_Date >= @P_Work_Date_From
                       AND other.Other_Pay_Date <= @P_Work_Date_To))
             AND (@P_CPJob_From IS NULL
                   OR (cliProd.prod_job_num >= @P_CPJob_From
                       AND cliProd.prod_job_num <= @P_CPJob_To))
             AND (@P_Work_State IS NULL 
						  OR (other.Work_State IN (SELECT * FROM #tmp_state_code)) )
             AND	(@P_Res_State IS NULL 
						  OR (eor_emp_addr.State IN (SELECT * FROM	#tmp_res_code)) )
             AND inv_grp.is_sent_to_accounting = 1
             AND inv_grp.Is_Deleted = 0)zz
      GROUP  BY
        Timecard_header_Id

      --
      INSERT #tmpKeys
      SELECT CASE
               WHEN @P_Aggregate_By = 'Employee' THEN
                 ''
               ELSE
                 cli.am_customer_num
             END											AS am_customer_num,
             CASE
               WHEN @P_Aggregate_By = 'Employee' THEN
                 ''
               ELSE
                 cli.client_name
             END											AS Client_Name,
             CASE
               WHEN @P_Aggregate_By = 'Employee'
                     OR @P_Aggregate_By = 'Client' THEN
                 ''
               ELSE
                 proj.proj_name
             END											AS Proj_Name,
             isnull(cliProd.Client_Prod_Job_Num_Id, 0)		AS idclient_prod_job_num,
             sheet.Eor_Employee_Id							AS ideor_employee,
             sheet.Eor_Loan_Out_Corp_Id						AS ideor_loan_out_corp,
             MAX(sheet.Pay_Sheet_Id)						AS idPay_sheet_max,-- most recent pay_sheet
             MAX(inv_grp.pay_date)							AS pay_date_max,-- last pay date
             SUM(#tmpKeysTC.work_days)						AS work_days,
             SUM(#tmpKeysTC.actual_work_hours)				AS actual_work_hours,
             SUM(#tmpKeysTC.pay_units)						AS pay_units,
             SUM(#tmpKeysTC.gross)							AS gross
      FROM   #tmpKeysTC
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeysTC.idTimecard_header = tcHeader.Timecard_Header_Id
															AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet			ON tcHeader.Pay_Sheet_Id = sheet.Pay_Sheet_Id
															AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch				ON tcHeader.Batch_Id = batch.Batch_Id
															AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice inv				ON batch.Invoice_Id = inv.Invoice_Id
															AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp	ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
															AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj				ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client cli				ON proj.Client_Id = cli.Client_Id
             INNER JOIN CapsPay.Ax_Office office			ON inv_grp.Office_Id = office.Office_Id
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp		ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd ON #tmpKeysTC.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
      GROUP  BY
        CASE
          WHEN @P_Aggregate_By = 'Employee' THEN
            ''
          ELSE
            cli.am_customer_num
        END,
        CASE
          WHEN @P_Aggregate_By = 'Employee' THEN
            ''
          ELSE
            cli.client_name
        END,
        CASE
          WHEN @P_Aggregate_By = 'Employee'
                OR @P_Aggregate_By = 'Client' THEN
            ''
          ELSE
            proj.proj_name
        END,
        isnull(cliProd.Client_Prod_Job_Num_Id, 0),
        sheet.Eor_Employee_Id,
        sheet.Eor_Loan_Out_Corp_Id


      --  -----------------------------------
      --  output table 
      --  -----------------------------------
      INSERT #tResult
             (ideor_employee,
              ccustno,
              ccustprdno,
              cprddesc,
              cssn,
              cempname,
              cgender,
              cemail,
              cphoneno,
              caddr1,
              caddr2,
              ccity,
              cstate,
              czip,
              cfedid,
              cempyco,
              ccompany,
              cjobname,
              nytdamt,
              ndays,
              nP001units,
              AM_cReportUser,
              AM_cCompany,
              AM_cTitle,
              paramStr)
      SELECT MAX(#tmpKeys.ideor_employee) AS ideor_employee,
             MAX(#tmpKeys.am_customer_num) AS am_customer_num,
             CASE
               WHEN @P_Aggregate_By = 'CPJN'
                     OR @P_CPJob_From IS NOT NULL THEN
                 MAX(cliProd.prod_job_num)
               ELSE
                 ''
             END AS prod_job_num,
             CASE
               WHEN @P_Aggregate_By = 'CPJN'
                     OR @P_CPJob_From IS NOT NULL THEN
                 MAX(cliProd.description)
               ELSE
                 ''
             END AS description,
             sheet.SSN,
            CONCAT( (isnull(CONCAT(MAX(sheet.last_name) , ', '), '')), isnull(MAX(sheet.first_name), '') , (isnull(CONCAT(' ' , MAX(sheet.middle_initial)), ''))) AS
             employee_name,
             MAX(mast.Gender),
             MAX(mast.Email),
             MAX(mast.Phone1),
             isnull(MAX(eor_emp_addr.Addr_Line_1), NULL),
             isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.Addr_Line_2)), ''),
             isnull((MAX(eor_emp_addr.city)), ''),
             isnull((MAX(eor_emp_addr.state)), ''),
             isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.zip)), ''),
             loan_out.fed_id,
             MAX(loan_out.corp_name) AS corp_name,
             #tmpKeys.Client_Name,
             CASE
               WHEN @P_Aggregate_By = 'CPJN' THEN
                 ''
               ELSE
                 #tmpKeys.Proj_Name
             END AS Proj_Name,
             SUM(#tmpKeys.gross) AS gross,
             SUM(#tmpKeys.work_days) AS work_days,
             SUM(CASE
                   WHEN #tmpKeys.actual_work_hours = 0 THEN
                     pay_units
                   ELSE
                     actual_work_hours
                 END) AS work_hours,
             @UserName AS AM_cReportUser,
             @Eor AS AM_cCompany,
             @ReportTitle AS AM_cTitle,
             CASE
               WHEN @P_Print_Params = 1 THEN
                 @ParamStr
               ELSE
                 ''
             END
      FROM   #tmpKeys
             LEFT JOIN CapsPay.Ps_Pay_Sheet sheet						ON #tmpKeys.idPay_sheet_max = sheet.Pay_Sheet_Id
																		AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp					ON #tmpKeys.ideor_employee = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast				ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out			ON #tmpKeys.ideor_loan_out_corp = loan_out.Eor_Loan_Out_Corp_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr		ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd			ON #tmpKeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
      GROUP  BY
        #tmpKeys.Client_Name,
        CASE
          WHEN @P_Aggregate_By = 'CPJN' THEN
            ''
          ELSE
            #tmpKeys.Proj_Name
        END,
        sheet.SSN,
        loan_out.fed_id
		

      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT *
      FROM   #tResult
      ORDER  BY
        ccompany,
        cjobname,
        ccustprdno,
        cprddesc,
        CASE
          WHEN @P_Order_By = 'SSN' THEN
            cssn
          ELSE
            cempname
        END,
        cempname,
        cfedid

      IF OBJECT_ID('tempdb..#tmpKeysTC') IS NOT NULL
        DROP TABLE #tmpKeysTC

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id
	  
	  IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

	  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

	  IF OBJECT_ID('tempdb..#tmp_state_code') IS NOT NULL
        DROP TABLE #tmp_state_code
	  
	  IF OBJECT_ID('tempdb..#tmp_res_code') IS NOT NULL
        DROP TABLE #tmp_res_code
  END 













