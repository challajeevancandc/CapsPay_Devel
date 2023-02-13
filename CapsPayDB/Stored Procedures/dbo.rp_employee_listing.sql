SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[rp_employee_listing]@pWorkState        VARCHAR(50),
                                            @pResState         VARCHAR(50),
                                            @pOffice           VARCHAR(50),
                                            @pClient_from      VARCHAR(50),
								    @pClient_to        VARCHAR(50),
                                            @pProject_from     VARCHAR(50),
								    @pProject_to       VARCHAR(50),
                                            @pCPJob_from       VARCHAR(50),
                                            @pCPJob_to         VARCHAR(50),
                                            @pInvoiceDate_from VARCHAR(50),
                                            @pInvoiceDate_to   VARCHAR(50),
                                            @pCheckDate_from   VARCHAR(50),
                                            @pCheckDate_to     VARCHAR(50),
                                            @pWorkDate_from    VARCHAR(50),
                                            @pWorkDate_to      VARCHAR(50),
                                            @plprintDays       SMALLINT,
                                            @plprintHours      SMALLINT,
                                            @plprintYTD        SMALLINT,
                                            @pAggregateBy      VARCHAR(50),
                                            @pOrderBy          VARCHAR(50),
                                            @pPrintParams      SMALLINT,
                                            @peor              BIGINT,
                                            @pUserId           BIGINT
AS
    SPROC:



  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    
	   IF ISNULL(@peor, '57') = '57' -- running from CR, not Application
        BEGIN
            SET @pWorkState = NULL
            SET @pResState = NULL
            SET @pOffice = NULL
            SET @pClient_from = 'AEG LIVE - LOS ANGELES'
            SET @pProject_from = NULL
            SET @pCPJob_from = '1'
            SET @pCPJob_to = '1'
            SET @pInvoiceDate_from = '2014-02-02'
            SET @pInvoiceDate_to = '2014-02-08'
            SET @pCheckDate_from = NULL
            SET @pCheckDate_to = NULL
            SET @pWorkDate_from = NULL
            SET @pWorkDate_to = NULL
            SET @plprintDays = NULL
            SET @plprintHours = NULL
            SET @plprintYTD = NULL
            SET @pAggregateBy = 'Project'
            SET @pOrderBy = 'SSN'
            SET @pPrintParams = 1
            SET @peor = 1
            SET @pUserId = 1779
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
	  IF @pWorkState IS NOT NULL     
	  
	  BEGIN
	  
	  INSERT INTO #tmp_state_code
		SELECT LTRIM(RTRIM(m.n.value('.[1]','varchar(8000)')))  AS state_code
				FROM
					(
						SELECT CAST('<XMLRoot><RowData>' + REPLACE(@pWorkState,',','</RowData><RowData>') + '</RowData></XMLRoot>' AS XML) AS x
					)t
			CROSS APPLY x.nodes('/XMLRoot/RowData')m(n)
	  
	  END

	  CREATE TABLE #tmp_res_code
	    (
	       res_code VARCHAR(2)
	    )	  
	  IF @pResState IS NOT NULL     
	  
	  BEGIN
	  
	  INSERT INTO #tmp_res_code
		SELECT LTRIM(RTRIM(m.n.value('.[1]','varchar(8000)')))  AS state_code
				FROM
					(
						SELECT CAST('<XMLRoot><RowData>' + REPLACE(@pResState,',','</RowData><RowData>') + '</RowData></XMLRoot>' AS XML) AS x
					)t
			CROSS APPLY x.nodes('/XMLRoot/RowData')m(n)
	  
	  END

	  CREATE TABLE #tmp_client_Id
	    (
	       client_id INT
	    )
	  IF @pClient_from IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_client_Id Select '
	           + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END

	  CREATE TABLE #tmp_office_id
	    (
	       office_id INT
	    )
	  IF @pOffice IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_office_id Select '
	           + REPLACE(@pOffice, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
	  END

	  CREATE TABLE #tmp_project_id
	    (
	       project_id INT
	    )
	  IF @pProject_from IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_project_id Select '
	           + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
	  END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @ParamStr = ''

      IF @pWorkState IS NOT NULL
        BEGIN
            SET @ParamStr = @ParamStr
                                 + 'Work State: '+@pWorkState
        END

      IF @pResState IS NOT NULL
        BEGIN
            SET @ParamStr = @ParamStr
                                 + 'Residence State: '+@pResState

        END

	  IF @pOffice IS NOT NULL
		SET @ParamStr = CONCAT(@ParamStr, 'Office: ', (SELECT     CONVERT(VARCHAR(MAX), office.Process_Center_Name) + ', '
                                     FROM      CapsPay.Ax_Office office
									 INNER JOIN #tmp_office_id	ON office.Office_Id = #tmp_office_id.office_id
                                     FOR XML PATH('')))
      ELSE
        SET @ParamStr = @ParamStr
                             + ';    '

	  IF @pClient_from IS NOT NULL
		SET @ParamStr = CONCAT(@ParamStr, 'Client #: ', (SELECT     CONVERT(VARCHAR(MAX), clc.am_customer_num) + ', '
                                     FROM      CapsPay.cl_client clc
									 INNER JOIN #tmp_Client_id	ON clc.Client_Id = #tmp_Client_id.Client_Id
                                     FOR XML PATH('')))

	  IF @pProject_from IS NOT NULL
		SET @ParamStr = CONCAT(@ParamStr, 'Project: ', (SELECT     CONVERT(VARCHAR(MAX), proj.Proj_Name) + ', '
                                     FROM      CapsPay.Cl_Project proj
									 INNER JOIN #tmp_project_id	ON proj.Project_Id = #tmp_project_id.Project_Id
                                     FOR XML PATH('')))

      IF @pCPJob_from IS NOT NULL
        BEGIN
            SET @ParamStr =CONCAT(@ParamStr
                                 ,'Client Production Job: ',@pCPJob_from)

            IF @pCPJob_to IS NOT NULL
               AND @pCPJob_to != @pCPJob_from
              SET @ParamStr = CONCAT(@ParamStr
                                   ,' to ',@pCPJob_to,';    ')
            ELSE
              SET @ParamStr =CONCAT(@ParamStr
                                   ,';    ')
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 , 'Invoice Date: ',FORMAT(CAST(@pInvoiceDate_from AS DATE), 'MM/dd/yyyy') )

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @ParamStr = CONCAT(@ParamStr,
                                   ' to ',FORMAT(CAST(@pInvoiceDate_to AS DATE), 'MM/dd/yyyy'),';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr,
                                    ';    ')
        END

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr,
                                 'Check Date: ',FORMAT(CAST(@pCheckDate_from AS DATE), 'MM/dd/yyyy') )

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              SET @ParamStr = CONCAT(@ParamStr
                                   ,' to ',FORMAT(CAST(@pCheckDate_to AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr
                                   ,';    ')
        END

      IF @pWorkDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr
                                 ,'Work Date: ',FORMAT(CAST(@pWorkDate_from AS DATE), 'MM/dd/yyyy') )

            IF @pWorkDate_to IS NOT NULL
               AND @pWorkDate_to != @pWorkDate_from
              SET @ParamStr = CONCAT(@ParamStr
                                   , ' to ',FORMAT(CAST(@pWorkDate_to AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr =CONCAT( @ParamStr
                                   ,';    ')
        END

      IF @plprintDays IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             ,'Include Days: ',(CASE @plprintDays WHEN 1 THEN 'Yes' ELSE 'No' END), ';    ')

      IF @plprintHours IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             ,'Include Hours: ',(CASE @plprintHours WHEN 1 THEN 'Yes' ELSE 'No' END), ';    ')

      IF @plprintYTD IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Include YTD Amount: ',(CASE @plprintYTD WHEN 1 THEN 'Yes' ELSE 'No' END), ';    ' )

      IF @pAggregateBy IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             , 'Aggregate By: ',@pAggregateBy, ';    ')

      IF @pOrderBy IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr
                             ,'Order By: ',@pOrderBy, ';    ')

      --  -----------------------------------
      --  Variables/Temp tables 
      --  -----------------------------------
      --
      --  variables 
      --
      IF(ISNULL((@pAggregateBy), '') = '')
        SET @pAggregateBy = 'Project'

      IF(ISNULL((@pAggregateBy), '') = '')
        SET @pAggregateBy = 'SSN'

      SET @UserName = (SELECT CONCAT(ISNULL(usr.first_Name, '')
                                        , ' '
                                        , ISNULL(usr.last_name, ''))
                                 FROM   CapsPay.Sys_Security_User usr
                                 WHERE  usr.Security_User_Id = @pUserId) 
      SET @Eor = (SELECT corp_name
                            FROM   CapsPay.Aa_Eor
                            WHERE  Eor_Id = @peor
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

      IF @peor IS NULL -- Crystal Verify
        BEGIN
            SELECT *
            FROM   #tResult

            RETURN
        END

      INSERT #tmpKeysTC
            SELECT MAX(Pay_Sheet_Id)									AS idPay_sheet,
             Timecard_Header_Id									AS idTimecard_header,
             ISNULL(MAX(Client_Prod_Job_Num_Id), 0)		AS idclient_prod_job_num,
             CASE
               WHEN MAX(timecard_type) = 'HRC'
                    AND MAX(work_end_date) != MAX(work_start_date) THEN
                 DATEDIFF(DAY, MAX(work_start_date), MAX(work_end_date))
                 + 1
               ELSE
                 COUNT(DISTINCT CASE
									WHEN ISNULL(Is_actual_work,0) != 0
										OR (rate_units = 'H'
                                            AND ISNULL(pay_units, 0) != 0) THEN
											work_start_date
                                  ELSE
                                    NULL
                                END)
				END												AS work_days,
             SUM(CASE
                   WHEN ISNULL(is_actual_work, 0) != 0 THEN
                     pay_units
                   ELSE
                     CASE
                       WHEN rate_units = 'H' THEN
                         ISNULL(pay_units, 0)
                       ELSE
                         0
                     END
                 END)											AS actual_work_hours,
             SUM(CASE
                   WHEN rate_units = 'H' THEN
                     ISNULL(pay_units, 0)
                   ELSE
                     0
                 END)											AS pay_units,
             SUM(ISNULL(pay_amount, 0))							AS gross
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
             INNER JOIN CapsPay.vw_tc_timecard_gross tcGross	ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
															AND tcGross.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet			ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
															AND sheet.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Type tType		ON tcHed.Timecard_Type_Id = tType.Timecard_Type_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tcGross.Client_Prod_Job_Num_Id, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
      WHERE  inv_grp.Eor_Id = @peor
             AND (@pClient_from IS NULL 
						  OR (clc.Client_Id IN (SELECT * FROM #tmp_client_Id)) )
             AND (@pInvoiceDate_from IS NULL
                   OR (inv_grp.pay_date >= @pInvoiceDate_from
                       AND inv_grp.pay_date <= @pInvoiceDate_to))
             AND (@pCheckDate_from IS NULL
                   OR (sheet.pay_date >= @pCheckDate_from
                       AND sheet.pay_date <= @pCheckDate_to))
             AND (@pProject_from IS NULL 
						  OR (proj.Project_Id IN (SELECT * FROM #tmp_project_id)) )
             AND (@pWorkDate_from IS NULL
                   OR (tcGross.work_start_date >= @pWorkDate_from
                       AND tcGross.work_end_date <= @pWorkDate_to))
             AND (@pCPJob_from IS NULL
                   OR (cliProd.prod_job_num >= @pCPJob_from
                       AND cliProd.prod_job_num <= @pCPJob_to))
             AND (@pWorkState IS NULL 
						  OR (tcGross.Work_State IN (SELECT * FROM #tmp_state_code)) )
             AND	(@pResState IS NULL 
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
             INNER JOIN CapsPay.vw_tc_expense expense			ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
															AND expense.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet			ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
															AND sheet.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Type tType		ON tcHed.Timecard_Type_Id = tType.Timecard_Type_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd		ON COALESCE(expense.Client_Prod_Job_Num_Id, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
      WHERE  inv_grp.Eor_Id = @peor
             AND (@pClient_from IS NULL 
						  OR (clc.Client_Id IN (SELECT * FROM #tmp_client_Id)) )
             AND (@pInvoiceDate_from IS NULL
                   OR (inv_grp.pay_date >= @pInvoiceDate_from
                       AND inv_grp.pay_date <= @pInvoiceDate_to))
             AND (@pCheckDate_from IS NULL
                   OR (sheet.pay_date >= @pCheckDate_from
                       AND sheet.pay_date <= @pCheckDate_to))
             AND (@pProject_from IS NULL 
						  OR (proj.Project_Id IN (SELECT * FROM #tmp_project_id)) )
             AND (@pWorkDate_from IS NULL
                   OR (expense.Expense_Date >= @pWorkDate_from
                       AND expense.Expense_Date <= @pWorkDate_to))
             AND (@pCPJob_from IS NULL
                   OR (cliProd.prod_job_num >= @pCPJob_from
                       AND cliProd.prod_job_num <= @pCPJob_to))
             AND (@pWorkState IS NULL 
						  OR (expense.Work_State IN (SELECT * FROM #tmp_state_code)) )
             AND	(@pResState IS NULL 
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
             INNER JOIN CapsPay.vw_Tc_Other_Pay other			ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
															AND other.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet			ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
															AND sheet.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Type tType		ON tcHed.Timecard_Type_Id = tType.Timecard_Type_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.cl_client_prod_job_num cliProd		ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
      WHERE  inv_grp.Eor_Id = @peor
             AND (@pClient_from IS NULL 
						  OR (clc.Client_Id IN (SELECT * FROM #tmp_client_Id)) )
             AND (@pInvoiceDate_from IS NULL
                   OR (inv_grp.pay_date >= @pInvoiceDate_from
                       AND inv_grp.pay_date <= @pInvoiceDate_to))
             AND (@pCheckDate_from IS NULL
                   OR (sheet.pay_date >= @pCheckDate_from
                       AND sheet.pay_date <= @pCheckDate_to))
             AND (@pProject_from IS NULL 
						  OR (proj.Project_Id IN (SELECT * FROM #tmp_project_id)) )
             AND (@pWorkDate_from IS NULL
                   OR (other.Other_Pay_Date >= @pWorkDate_from
                       AND other.Other_Pay_Date <= @pWorkDate_to))
             AND (@pCPJob_from IS NULL
                   OR (cliProd.prod_job_num >= @pCPJob_from
                       AND cliProd.prod_job_num <= @pCPJob_to))
             AND (@pWorkState IS NULL 
						  OR (other.Work_State IN (SELECT * FROM #tmp_state_code)) )
             AND	(@pResState IS NULL 
						  OR (eor_emp_addr.State IN (SELECT * FROM	#tmp_res_code)) )
             AND inv_grp.is_sent_to_accounting = 1
             AND inv_grp.Is_Deleted = 0)zz
      GROUP  BY
        Timecard_header_Id

      --
      INSERT #tmpKeys
      SELECT CASE
               WHEN @pAggregateBy = 'Employee' THEN
                 ''
               ELSE
                 cli.am_customer_num
             END											AS am_customer_num,
             CASE
               WHEN @pAggregateBy = 'Employee' THEN
                 ''
               ELSE
                 cli.client_name
             END											AS Client_Name,
             CASE
               WHEN @pAggregateBy = 'Employee'
                     OR @pAggregateBy = 'Client' THEN
                 ''
               ELSE
                 proj.proj_name
             END											AS Proj_Name,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0)		AS idclient_prod_job_num,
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
          WHEN @pAggregateBy = 'Employee' THEN
            ''
          ELSE
            cli.am_customer_num
        END,
        CASE
          WHEN @pAggregateBy = 'Employee' THEN
            ''
          ELSE
            cli.client_name
        END,
        CASE
          WHEN @pAggregateBy = 'Employee'
                OR @pAggregateBy = 'Client' THEN
            ''
          ELSE
            proj.proj_name
        END,
        ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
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
               WHEN @pAggregateBy = 'CPJN'
                     OR @pCPJob_from IS NOT NULL THEN
                 MAX(cliProd.prod_job_num)
               ELSE
                 ''
             END AS prod_job_num,
             CASE
               WHEN @pAggregateBy = 'CPJN'
                     OR @pCPJob_from IS NOT NULL THEN
                 MAX(cliProd.description)
               ELSE
                 ''
             END AS description,
             sheet.SSN,
            CONCAT( (ISNULL(CONCAT(MAX(sheet.last_name) , ', '), '')), ISNULL(MAX(sheet.first_name), '') , (ISNULL(CONCAT(' ' , MAX(sheet.middle_initial)), ''))) AS
             employee_name,
             MAX(mast.Gender),
             MAX(mast.Email),
             MAX(mast.Phone1),
             ISNULL(MAX(eor_emp_addr.Addr_Line_1), NULL),
             ISNULL(CONVERT(VARCHAR, MAX(eor_emp_addr.Addr_Line_2)), ''),
             ISNULL((MAX(eor_emp_addr.city)), ''),
             ISNULL((MAX(eor_emp_addr.state)), ''),
             ISNULL(CONVERT(VARCHAR, MAX(eor_emp_addr.zip)), ''),
             loan_out.fed_id,
             MAX(loan_out.corp_name) AS corp_name,
             #tmpKeys.Client_Name,
             CASE
               WHEN @pAggregateBy = 'CPJN' THEN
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
               WHEN @pPrintParams = 1 THEN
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
          WHEN @pAggregateBy = 'CPJN' THEN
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
          WHEN @pOrderBy = 'SSN' THEN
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













GO
