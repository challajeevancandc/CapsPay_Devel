CREATE PROCEDURE [CapsPay].[rp_employee_listing]@P_Work_State             VARCHAR(Max),
                                                @P_Res_State              VARCHAR(5),
                                                @P_Office_Id              TINYINT,
                                                @P_Client_Id              VARCHAR(Max),
                                                @P_Project_Id             VARCHAR(Max),
                                                @P_Client_Prod_Job_Num_Id VARCHAR(Max),
                                                @P_Invoice_Date_From      DATE,
                                                @P_Invoice_Date_To        DATE,
                                                @P_Check_Date_From        DATE,
                                                @P_Check_Date_To          DATE,
                                                @P_Work_Date_From         DATE,
                                                @P_Work_Date_To           DATE,
                                                @P_Print_Days             SMALLINT,
                                                @P_Print_Hours            SMALLINT,
                                                @P_Print_Ytd              SMALLINT,
                                                @P_Aggregate_By           VARCHAR(50),
                                                @P_Order_By               VARCHAR(50),
                                                @P_Printparams            SMALLINT,
                                                @P_Eor_Id                 TINYINT,
                                                @P_User_Id                BIGINT,
												@P_Show_Pii BIT
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	  BEGIN TRY

      IF isnull(@P_Eor_Id, '57') = '57' -- running from CR, not Application
        BEGIN
            SET @P_Work_State = NULL
            SET @P_Res_State = NULL
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = '1'
            SET @P_Invoice_Date_From = '2014-02-02'
            SET @P_Invoice_Date_To = '2014-02-08'
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Print_Days = NULL
            SET @P_Print_Hours = NULL
            SET @P_Print_Ytd = NULL
            SET @P_Aggregate_By = 'Project'
            SET @P_Order_By = 'SSN'
            SET @P_Printparams = 1
            SET @P_Eor_Id = 1
            SET @P_User_Id = 1779
        END

      -- Development
      DECLARE @Paramstr VARCHAR(8000);
      DECLARE @Username VARCHAR(200);
      DECLARE @Eor VARCHAR(8000);
      DECLARE @Reporttitle VARCHAR(8000);
      DECLARE @Sql NVARCHAR(Max);

      --  -----------------------------------
      --  Parameter Temp tables
      --  -----------------------------------
      
        DROP TABLE IF EXISTS #tmp_client_id

      
        DROP TABLE IF EXISTS #tmp_office_id

      
        DROP TABLE IF EXISTS #tmp_project_id

      
        DROP TABLE IF EXISTS #tmp_state_code

      
        DROP TABLE IF EXISTS #tmp_res_code


      CREATE TABLE #tmp_state_code
        (
           state_code VARCHAR(2)
        )

      IF @P_Work_State IS NOT NULL
        BEGIN
            INSERT INTO #tmp_state_code
            SELECT      LTRIM(RTRIM(M.N.value('.[1]', 'varchar(8000)'))) AS state_code
            FROM        (SELECT CAST('<XMLRoot><RowData>'
                                     + REPLACE(@P_Work_State, ',', '</RowData><RowData>')
                                     + '</RowData></XMLRoot>' AS XML) AS x)t
            CROSS Apply X.nodes('/XMLRoot/RowData')m(N)
        END

      CREATE TABLE #tmp_res_code
        (
           res_code VARCHAR(2)
        )

      IF @P_Res_State IS NOT NULL
        BEGIN
            INSERT INTO #tmp_res_code
            SELECT      LTRIM(RTRIM(M.N.value('.[1]', 'varchar(8000)'))) AS state_code
            FROM        (SELECT CAST('<XMLRoot><RowData>'
                                     + REPLACE(@P_Res_State, ',', '</RowData><RowData>')
                                     + '</RowData></XMLRoot>' AS XML) AS x)t
            CROSS Apply X.nodes('/XMLRoot/RowData')m(N)
        END

      CREATE TABLE #tmp_client_id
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

      --CREATE TABLE #tmp_office_id
      --  (
      --     office_id INT
      --  )
      --IF @P_Office_Id IS NOT NULL
      --  BEGIN
      --      SET @Sql='INSERT INTO #tmp_office_id Select '
      --               + REPLACE(@P_Office_Id, ',', ' UNION ALL Select ')
      --      EXEC sp_executesql
      --        @Sql
      --  END

	  DROP TABLE IF EXISTS #tmp_client_prod_job_num_id
      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )
	  
	  IF (@P_Client_Prod_Job_Num_Id IS NOT NULL)
	  BEGIN
      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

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

		IF(@P_Client_Id IS NOT NULL AND @P_Project_Id IS NULL)      
				BEGIN      
					INSERT INTO #tmp_project_id      
						(      
							project_id      
						)      
					SELECT proj.Project_Id      
					FROM #tmp_client_id cl      
					JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.client_id AND proj.Is_Deleted=0      
				END 

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Paramstr = ''

      IF @P_Work_State IS NOT NULL
        BEGIN
            SET @Paramstr = @Paramstr + 'Work State: ' + @P_Work_State
        END

      IF @P_Res_State IS NOT NULL
        BEGIN
            SET @Paramstr = @Paramstr + 'Residence State: ' + @P_Res_State
        END

      IF @P_Office_Id IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Office: ', (SELECT process_center_name
                                                       FROM   Capspay.Ax_Office
                                                       WHERE  office_id = @P_Office_Id), ';  ')
      ELSE
        SET @Paramstr = @Paramstr + ';    '

      IF @P_Client_Id IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Client #: ', (SELECT     CONVERT(VARCHAR(Max), clc.am_customer_num)
                                                                    + ', '
                                                         FROM       Capspay.Cl_Client clc
                                                         INNER JOIN #tmp_client_id ON clc.client_id = #tmp_Client_Id.client_id
                                                         FOR Xml Path('')))

      IF @P_Project_Id IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Project: ', (SELECT     CONVERT(VARCHAR(Max), proj.proj_name) + ', '
                                                        FROM       Capspay.Cl_Project proj
                                                        INNER JOIN #tmp_project_id ON proj.project_id = #tmp_Project_Id.project_id
                                                        FOR Xml Path('')))

      IF @P_Client_Prod_Job_Num_Id IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Job : ', (SELECT DISTINCT
                                                                STUFF((SELECT DISTINCT
                                                                              concat(';', icl.prod_job_num)
                                                                       FROM   Capspay.Cl_Client_Prod_Job_Num icl
                                                                       JOIN   #tmp_client_prod_job_num_id ON #tmp_Client_Prod_Job_Num_Id.client_prod_job_num_id = icl.prod_job_num
                                                                       ORDER  BY
                                                                        concat(';', icl.prod_job_num)
                                                                       FOR Xml Path ('')), 1, 1, '') AS Prod_Job_Num), ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Check Date: ', format(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Work Date: ', format(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr =concat(@Paramstr, ';    ')
        END

      IF @P_Print_Days IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Include Days: ', (CASE @P_Print_Days
                                                               WHEN 1 THEN
                                                                 'Yes'
                                                               ELSE
                                                                 'No'
                                                             END), ';    ')

      IF @P_Print_Hours IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Include Hours: ', (CASE @P_Print_Hours
                                                                WHEN 1 THEN
                                                                  'Yes'
                                                                ELSE
                                                                  'No'
                                                              END), ';    ')

      IF @P_Print_Ytd IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Include YTD Amount: ', (CASE @P_Print_Ytd
                                                                     WHEN 1 THEN
                                                                       'Yes'
                                                                     ELSE
                                                                       'No'
                                                                   END), ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Order_By IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Order By: ', @P_Order_By, ';    ')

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

      SET @Username = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                       FROM   Capspay.Sys_Security_User usr
                       WHERE  usr.security_user_id = @P_User_Id)
      SET @Eor = (SELECT corp_name
                  FROM   Capspay.Aa_Eor
                  WHERE  eor_id = @P_Eor_Id
                         AND is_deleted = 0)
      SET @Reporttitle = 'Customer Employee Listing'

      --
      
        DROP TABLE IF EXISTS #tmpkeystc

      
        DROP TABLE  IF EXISTS #tmpkeys

      
        DROP TABLE  IF EXISTS #tresult

      --
	  --setting null parameters
	  SET @P_Invoice_Date_From = ISNULL(@P_Invoice_Date_From,'1900-01-01')      
	  SET @P_Invoice_Date_To   = ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From) 
	  SET @P_Check_Date_From   = ISNULL(@P_Check_Date_From,'1900-01-01')      
	  SET @P_Check_Date_To	   = ISNULL(@P_Check_Date_To,@P_Check_Date_From) 
	  SET @P_Work_Date_From    = ISNULL(@P_Work_Date_From,'1900-01-01')      
	  SET @P_Work_Date_To	   = ISNULL(@P_Work_Date_To,@P_Work_Date_From) 
      


      CREATE TABLE #tmpkeystc
        (
           idpay_sheet           BIGINT,
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           work_days             DECIMAL(18, 0),
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           gross                 DECIMAL(18, 2)
        )

      CREATE TABLE #tmpkeys
        (
           am_customer_num       VARCHAR(50),
           client_name           VARCHAR(100),
           proj_name             VARCHAR(100),
           idclient_prod_job_num BIGINT,
           ideor_employee        BIGINT,
           ideor_loan_out_corp   BIGINT,
           idpay_sheet_max       BIGINT,
           pay_date_max          DATE,
           work_days             DECIMAL(18, 0),
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           gross                 DECIMAL(18, 2)
        )

      CREATE TABLE #tresult
        (
           ideor_employee BIGINT,
           ccustno        VARCHAR(50),
           ccustprdno     VARCHAR(50),
           cprddesc       VARCHAR(150),
           cssn           VARCHAR(15),
           cempname       VARCHAR(150),
           cgender        VARCHAR(1),
           cemail         VARCHAR(150),
           cphoneno       VARCHAR(20),  --#17045: match phone number field to table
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
           np001units     DECIMAL(16, 2),
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      IF @P_Eor_Id IS NULL -- Crystal Verify
        BEGIN
            SELECT *
            FROM   #tresult

            RETURN
        END

		

		DROP TABLE IF EXISTS #temp_unionkeys      
		CREATE TABLE #temp_unionkeys      
		(      
		Tunionkey_Id BIGINT,      
		Line_Type VARCHAR(10)      
		)     
		 
		DECLARE @sqltext NVARCHAR(MAX)      
		DECLARE @where NVARCHAR(MAX)

		--1.gross details  [vw_Tc_Timecard_Gross]
			DECLARE @sqlgross NVARCHAR(max)  
			SET @sqlgross = ''  
			  
			SET @sqlgross = '
			INSERT INTO #temp_unionkeys (Tunionkey_Id,Line_Type)
			SELECT tcg.Timecard_Gross_Id, ''G'' AS line_type  
			FROM [CapsPay].Pr_Invoice_Group ig    
			INNER JOIN [CapsPay].Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id AND inv.is_deleted = 0 AND ig.is_deleted = 0
			INNER JOIN [CapsPay].Pa_Batch pb ON inv.Invoice_Id = pb.Invoice_Id AND pb.Is_Deleted=0   
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
			INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tch.timecard_header_id = tcg.timecard_header_id AND Tcg.is_deleted = 0  
			INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND ps.Is_Deleted=0 
			INNER JOIN [Capspay].Tc_Timecard_Type tType ON tch.timecard_type_id = tType.timecard_type_id
			LEFT JOIN [CapsPay].Su_Location loc ON tcg.Location_Id = loc.Location_Id AND loc.Is_Deleted=0'  
	    
	    
		--2.vw_Tc_Expense details  
			DECLARE @sqlexpense NVARCHAR(MAX)  
			SET @sqlexpense = ''  
			  
			SET @sqlexpense = ' 
			INSERT INTO #temp_unionkeys (Tunionkey_Id,Line_Type)
			SELECT tcg.Timecard_Expense_Id, ''E'' AS line_type  
			FROM [CapsPay].Pr_Invoice_Group ig    
			INNER JOIN [CapsPay].Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id AND inv.is_deleted = 0 AND ig.is_deleted = 0 
			INNER JOIN [CapsPay].Pa_Batch pb ON inv.Invoice_Id = pb.Invoice_Id AND pb.Is_Deleted=0   
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
			INNER JOIN [Capspay].vw_Tc_Expense tcg ON tch.timecard_header_id = tcg.timecard_header_id AND tcg.is_deleted = 0 
			INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND ps.Is_Deleted=0
			INNER JOIN [Capspay].Tc_Timecard_Type tType ON tch.timecard_type_id = tType.timecard_type_id
			LEFT JOIN [CapsPay].Su_Location loc ON tcg.Location_Id = loc.Location_Id AND loc.Is_Deleted=0'  
	    
	    
		--3.vw_Tc_Other_Pay details  
			DECLARE @sqlother NVARCHAR(MAX)  
			SET @sqlother = ''  
			  
			SET @sqlother = ' 
			INSERT INTO #temp_unionkeys (Tunionkey_Id,Line_Type)
			SELECT tcg.Timecard_Other_Pay_Id, ''O'' AS line_type  
			FROM [CapsPay].Pr_Invoice_Group ig    
			INNER JOIN [CapsPay].Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id AND inv.is_deleted = 0 AND ig.is_deleted = 0  
			INNER JOIN [CapsPay].Pa_Batch pb ON inv.Invoice_Id = pb.Invoice_Id AND pb.Is_Deleted=0   
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
			INNER JOIN [Capspay].vw_Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id AND tcg.is_deleted = 0  
			INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND ps.Is_Deleted=0    
			INNER JOIN Capspay.Tc_Timecard_Type tType ON tch.timecard_type_id = tType.timecard_type_id
			LEFT JOIN [CapsPay].Su_Location loc ON loc.Location_Id = tch.Location_Id AND loc.Is_Deleted=0' 

		--4.client and project table  
			DECLARE @sqlproj NVARCHAR(MAX)  
			SET @sqlproj = ''  
			  
			IF(@P_Project_Id IS NOT NULL OR @P_Client_Id IS NOT NULL)    
			BEGIN    
			SET @sqlproj = '  
			INNER JOIN #tmp_project_id p on p.project_id= pb.project_id     
			INNER JOIN Capspay.Cl_Project proj ON p.project_id = proj.project_id AND proj.Is_Deleted=0    
			INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id AND cl.Is_Deleted=0'      
			END 

		--5.work state
			DECLARE @sqlworkstate NVARCHAR(MAX)
			SET @sqlworkstate = ''

			DECLARE @sqlworkstate_expense NVARCHAR(MAX)
			SET @sqlworkstate_expense = ''

			IF(@P_Work_State IS NOT NULL)
			BEGIN

			SET @sqlworkstate = '
			INNER JOIN #tmp_state_code tsc ON tsc.state_code = ISNULL(tcg.work_state,loc.Loc_State)'

			SET @sqlworkstate_expense = '
			INNER JOIN #tmp_state_code tsc ON tsc.state_code = ISNULL(loc.Loc_State,tcg.work_state)'

			END

		--6.residential state
			DECLARE @sqlresstate NVARCHAR(MAX)
			SET @sqlresstate = ''

			IF(@P_Res_State IS NOT NULL)
			BEGIN
			SET @sqlresstate = '
			LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
			INNER JOIN #tmp_res_code trc ON trc.res_code = eor_emp_addr.state'
			END

		--7.where clause
			SET @where = '
			WHERE ig.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+'
                         AND ('''+CONVERT(VARCHAR,@P_Invoice_Date_From)+''' = ''1900-01-01''
                               OR (ig.pay_date >= '''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''
                                   AND ig.pay_date <= '''+CONVERT(VARCHAR,@P_Invoice_Date_To)+'''))
                         AND ('''+CONVERT(VARCHAR,@P_Check_Date_From)+''' = ''1900-01-01''
                               OR (ps.pay_date >= '''+CONVERT(VARCHAR,@P_Check_Date_From)+'''
                                   AND ps.pay_date <= '''+CONVERT(VARCHAR,@P_Check_Date_To)+'''))
                         AND ig.is_sent_to_accounting = 1
                         AND ig.is_deleted = 0'

			DECLARE @where_gross NVARCHAR(MAX)
			SET @where_gross = ''

			SET @where_gross = '
			AND ('''+CONVERT(VARCHAR,@P_Work_Date_From)+''' = ''1900-01-01''
                               OR (tcg.work_start_date >= '''+CONVERT(VARCHAR,@P_Work_Date_From)+'''
                                   AND tcg.work_end_date <= '''+CONVERT(VARCHAR,@P_Work_Date_To)+'''))'

			DECLARE @where_exp NVARCHAR(MAX)
			SET @where_exp = ''

			SET @where_exp = '
			AND ('''+CONVERT(VARCHAR,@P_Work_Date_From)+''' = ''1900-01-01''
                               OR (tcg.expense_date >= '''+CONVERT(VARCHAR,@P_Work_Date_From)+'''
                                   AND tcg.expense_date <= '''+CONVERT(VARCHAR,@P_Work_Date_To)+'''))'

			DECLARE @where_other NVARCHAR(MAX)
			SET @where_other = ''

			SET @where_other = '
			AND ('''+CONVERT(VARCHAR,@P_Work_Date_From)+''' = ''1900-01-01''
                               OR (tcg.other_pay_date >= '''+CONVERT(VARCHAR,@P_Work_Date_From)+'''
                                   AND tcg.other_pay_date <= '''+CONVERT(VARCHAR,@P_Work_Date_To)+'''))'

			SET @sqltext = ''
			SET @sqltext =  @sqlgross +@sqlproj +@sqlworkstate +@sqlresstate +@where +@where_gross 
			EXEC sp_executesql @sqltext

			SET @sqltext = ''
			SET @sqltext =  @sqlexpense +@sqlproj +@sqlworkstate_expense +@sqlresstate +@where +@where_exp 
			EXEC sp_executesql @sqltext

			SET @sqltext = ''
			SET @sqltext =  @sqlother +@sqlproj +@sqlworkstate +@sqlresstate +@where +@where_other 
			EXEC sp_executesql @sqltext
			
  
			CREATE INDEX Tunionkeyid_Idx    
			ON #temp_unionkeys(Tunionkey_Id)

			SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         tcGross.work_start_date,
                         tcGross.work_end_date,
                         tcGross.is_actual_work,
                         tcGross.g_hours AS pay_units,
                         tcGross.actual_work_hours AS Actual_Work_Hours,
                         tcGross.g_gross AS pay_amount
			  INTO #temp_keys_data
              FROM  #temp_unionkeys ukey 
			  INNER JOIN CapsPay.vw_tc_timecard_gross tcGross ON ukey.Tunionkey_Id = tcGross.Timecard_Gross_Id AND tcGross.is_deleted = 0
			  INNER JOIN Capspay.Tc_Timecard_Header tcHed ON tcGross.timecard_header_id = tcHed.timecard_header_id AND tcHed.is_deleted = 0
			  INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id AND batch.is_deleted = 0
			  INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id AND inv.is_deleted = 0
			  INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Type tType ON tcHed.timecard_type_id = tType.timecard_type_id
			  LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tcGross.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
			  LEFT JOIN CapsPay.Su_Location loc ON loc.Location_Id = tcGross.Location_Id AND loc.Is_Deleted=0
              WHERE ukey.Line_Type = 'G' 
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR (cliProd.prod_job_num IN (SELECT * FROM #tmp_client_prod_job_num_id)))
                         
              UNION ALL

              SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         expense.expense_date AS work_start_date,
                         expense.expense_date AS work_end_date,
                         0 AS Is_Actual_Work,
                         expense.expense_quantity AS pay_units,
                         0 AS Actual_Work_Hours,
                         expense.expense_amount AS pay_amount
              FROM  #temp_unionkeys ukey  
			  INNER JOIN CapsPay.vw_tc_expense expense ON ukey.Tunionkey_Id = expense.Timecard_Expense_Id AND expense.is_deleted = 0 
			  INNER JOIN Capspay.Tc_Timecard_Header tcHed ON expense.timecard_header_id = tcHed.timecard_header_id AND tcHed.is_deleted = 0
			  INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id AND batch.is_deleted = 0
			  INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id AND inv.is_deleted = 0
			  INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv_grp.is_deleted = 0
			  INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Type tType ON tcHed.timecard_type_id = tType.timecard_type_id
			  LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(expense.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
			  LEFT JOIN CapsPay.Su_Location loc ON loc.Location_Id = expense.Location_Id AND loc.Is_Deleted=0
		      WHERE ukey.Line_Type = 'E'
			  AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR (cliProd.prod_job_num IN (SELECT *
                                                            FROM   #tmp_client_prod_job_num_id)))
                         
              UNION ALL
              SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         other.other_pay_date AS work_start_date,
                         other.other_pay_date AS work_end_date,
                         0 AS Is_Actual_Work,
                         other.other_pay_quantity AS pay_units,
                         0 AS Actual_Work_Hours,
                         other.other_pay_total_gross AS pay_amount
              FROM #temp_unionkeys ukey
			  INNER JOIN CapsPay.vw_Tc_Other_Pay other ON ukey.Tunionkey_Id = other.Timecard_Other_Pay_Id AND other.is_deleted = 0 
			  INNER JOIN Capspay.Tc_Timecard_Header tcHed ON other.timecard_header_id = tcHed.timecard_header_id AND tcHed.is_deleted = 0
			  INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id AND batch.is_deleted = 0
			  INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id AND inv.is_deleted = 0
			  INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv_grp.is_deleted = 0
			  INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Type tType ON tcHed.timecard_type_id = tType.timecard_type_id
			  LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
			  LEFT JOIN CapsPay.Su_Location loc ON loc.Location_Id = tcHed.Location_Id AND loc.Is_Deleted=0
              WHERE ukey.Line_Type = 'O' 
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR (cliProd.prod_job_num IN (SELECT *
                                                            FROM   #tmp_client_prod_job_num_id)))
                         

	

      INSERT #tmpkeystc
      SELECT MAX(pay_sheet_id) AS idPay_sheet,
             timecard_header_id AS idTimecard_header,
             ISNULL(MAX(client_prod_job_num_id), 0) AS idclient_prod_job_num,
             CASE
               WHEN MAX(timecard_type) = 'HRC'
                    AND MAX(work_end_date) != MAX(work_start_date) THEN
                 DATEDIFF(DAY, MAX(work_start_date), MAX(work_end_date))
                 + 1
               ELSE
                 COUNT(DISTINCT CASE
                                  WHEN ISNULL(is_actual_work, 0) != 0
                                        OR (rate_units = 'H'
                                            AND ISNULL(pay_units, 0) != 0) THEN
                                    work_start_date
                                  ELSE
                                    NULL
                                END)
             END AS work_days,
             SUM(CASE
                   WHEN ISNULL(is_actual_work, 0) != 0 THEN
                     actual_work_hours
                   ELSE
                     CASE
                       WHEN rate_units = 'H' THEN
                         ISNULL(pay_units, 0)
                       ELSE
                         0
                     END
                 END) AS actual_work_hours,
             SUM(CASE
                   WHEN rate_units = 'H' THEN
                     ISNULL(pay_units, 0)
                   ELSE
                     0
                 END) AS pay_units,
             SUM(ISNULL(pay_amount, 0)) AS gross
      FROM   #temp_keys_data zz
      GROUP  BY
        timecard_header_id

      --
      INSERT #tmpkeys
      SELECT     CASE
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     ''
                   ELSE
                     cli.am_customer_num
                 END AS am_customer_num,
                 CASE
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     ''
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 CASE
                   WHEN @P_Aggregate_By = 'Employee'
                         OR @P_Aggregate_By = 'Client' THEN
                     ''
                   ELSE
                     proj.proj_name
                 END AS Proj_Name,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 sheet.eor_employee_id AS ideor_employee,
                 sheet.eor_loan_out_corp_id AS ideor_loan_out_corp,
                 MAX(sheet.pay_sheet_id) AS idPay_sheet_max,-- most recent pay_sheet
                 MAX(inv_grp.pay_date) AS pay_date_max,-- last pay date
                 SUM(#tmpkeystc.work_days) AS work_days,
                 SUM(#tmpkeystc.actual_work_hours) AS actual_work_hours,
                 SUM(#tmpkeystc.pay_units) AS pay_units,
                 SUM(#tmpkeystc.gross) AS gross
      FROM       #tmpkeystc
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeystc.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON tcHeader.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpkeystc.idclient_prod_job_num = cliProd.client_prod_job_num_id
      GROUP      BY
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
        isnull(cliProd.client_prod_job_num_id, 0),
        sheet.eor_employee_id,
        sheet.eor_loan_out_corp_id

      --  -----------------------------------
      --  output table 
      --  -----------------------------------
      INSERT #tresult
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
              np001units,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     MAX(#tmpkeys.ideor_employee) AS ideor_employee,
                 MAX(#tmpkeys.am_customer_num) AS am_customer_num,
                 CASE
                   WHEN @P_Aggregate_By = 'CPJN'
                         OR @P_Client_Prod_Job_Num_Id IS NOT NULL THEN
                     MAX(cliProd.prod_job_num)
                   ELSE
                     ''
                 END AS prod_job_num,
                 CASE
                   WHEN @P_Aggregate_By = 'CPJN'
                         OR @P_Client_Prod_Job_Num_Id IS NOT NULL THEN
                     MAX(cliProd.description)
                   ELSE
                     ''
                 END AS description,
                 CASE WHEN ISNULL(@P_Show_Pii, 0) = 0
                             THEN 'xxx-xx-'
                                  + CONVERT(VARCHAR(4), RIGHT(sheet.SSN,
                                                              4))
                             ELSE sheet.SSN
                        END AS cssn, 
				-- concat('xxx-xx-',RIGHT(sheet.ssn,4)),
                 concat((isnull(concat(MAX(sheet.last_name), ', '), '')), isnull(MAX(sheet.first_name), ''), (isnull(concat(' ', MAX(sheet.middle_initial)), ''))) AS employee_name,
                 MAX(mast.gender),
                 MAX(mast.email),
                 MAX(mast.phone1),
                 isnull(MAX(eor_emp_addr.addr_line_1), NULL),
                 isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.addr_line_2)), ''),
                 isnull((MAX(eor_emp_addr.city)), ''),
                 isnull((MAX(eor_emp_addr.state)), ''),
                 isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.zip)), ''),
                 loan_out.fed_id,
                 MAX(loan_out.corp_name) AS corp_name,
                 #tmpkeys.client_name,
                 CASE
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     ''
                   ELSE
                     #tmpkeys.proj_name
                 END AS Proj_Name,
                 SUM(#tmpkeys.gross) AS gross,
                 SUM(#tmpkeys.work_days) AS work_days,
                 SUM(CASE
                       WHEN #tmpkeys.actual_work_hours = 0 THEN
                         pay_units
                       ELSE
                         actual_work_hours
                     END) AS work_hours,
                 @Username AS AM_cReportUser,
                 @Eor AS AM_cCompany,
                 @Reporttitle AS AM_cTitle,
                 CASE
                   WHEN @P_Printparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END
      FROM       #tmpkeys
      LEFT JOIN  Capspay.Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet_max = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON #tmpkeys.ideor_employee = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON #tmpkeys.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpkeys.idclient_prod_job_num = cliProd.client_prod_job_num_id
      GROUP      BY
        #tmpkeys.client_name,
        CASE
          WHEN @P_Aggregate_By = 'CPJN' THEN
            ''
          ELSE
            #tmpkeys.proj_name
        END,
        --concat('xxx-xx-',RIGHT(sheet.ssn,4)),
		CASE WHEN ISNULL(@P_Show_Pii, 0) = 0
                             THEN 'xxx-xx-'
                                  + CONVERT(VARCHAR(4), RIGHT(sheet.SSN,
                                                              4))
                             ELSE sheet.SSN
                        END ,
        loan_out.fed_id

      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT *
      FROM   #tresult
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

      
      DROP TABLE IF EXISTS #tmpkeystc

      
      DROP TABLE IF EXISTS #tmpkeys

      
      DROP TABLE IF EXISTS #tresult

      
      DROP TABLE IF EXISTS #tmp_client_id

      
      DROP TABLE IF EXISTS #tmp_office_id

      
      DROP TABLE IF EXISTS #tmp_project_id

      
      DROP TABLE IF EXISTS #tmp_state_code

      
      DROP TABLE IF EXISTS #tmp_res_code

	  END TRY

      BEGIN CATCH
          SELECT ERROR_NUMBER() AS ErrorNumber,
                 ERROR_SEVERITY() AS ErrorSeverity,
                 ERROR_STATE() AS ErrorState,
                 ERROR_PROCEDURE() AS ErrorProcedure,
                 ERROR_LINE() AS ErrorLine,
                 ERROR_MESSAGE() AS ErrorMessage;
      END CATCH

  END 