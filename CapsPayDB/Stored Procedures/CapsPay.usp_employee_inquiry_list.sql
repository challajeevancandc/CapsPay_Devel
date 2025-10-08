SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [CapsPay].[usp_employee_inquiry_list] (
														@P_Eor_Employee_Id INT,      
                                                        @P_Client_Id       INT,      
                                                        @P_Project_Id      INT,      
                                                        @P_Union_Local_Id  INT,      
                                                        @P_Occ_Code        VARCHAR(100),      
                                                        @P_Pay_Type        INT,      
                                                        @P_Batch_Id        BIGINT,      
                                                        @P_Voucher_Num     VARCHAR(100),      
                                                        @P_Check_Num       VARCHAR(100),      
                                                        @P_All_Work_Dates  BIT,      
                                                        @P_Work_Start_Date DATE,      
                                                        @P_Work_End_Date   DATE,      
                                                        @P_All_Ck_Dates    BIT,      
                                                        @P_Ck_From_Date    DATE,      
                                                        @P_Ck_End_Date     DATE,      
                                                        @P_Consolidated_By TINYINT,--0 None, 1 batch, 2 check      
                                                        @P_Payment_Status  TINYINT,--1 both, 2 paid, 3 unpaid      
                                                        @P_Order_By        VARCHAR(100),      
                                                        @P_Pageoffset      SMALLINT ,      
                                                        @P_Pagelimit       SMALLINT ,    
														@P_Batch_type VARCHAR(100),
														@P_Is_Taxable      BIT,
														@P_Is_Worked_Hours BIT)
AS      
    SET NOCOUNT ON;      
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;      
      
  BEGIN    
  
  BEGIN TRY

      DECLARE @Sql NVARCHAR(4000);      
      
      --IF @P_Eor_Employee_Id IS NULL      
      --RETURN;      
          
      DROP TABLE IF EXISTS #tmp_result;      
      
      
      DROP TABLE IF EXISTS #tmp_pre_result;  

	  DROP TABLE IF EXISTS #tmp_pre_result_data
       
	  DROP TABLE IF EXISTS #tmp_Batch_Type;

      CREATE TABLE #tmp_Batch_Type
      (
           Batch_Type NVARCHAR(20)
      );

      INSERT INTO #tmp_Batch_Type (Batch_Type)
	  SELECT value AS Batch_Type FROM STRING_SPLIT(@P_Batch_type,',')

	  
      
      DROP TABLE IF EXISTS #temp_tch
      CREATE TABLE #temp_tch      
        (      
           timecard_header_id BIGINT      
        )      
      
	  DECLARE @sql_tch NVARCHAR(1000)
	  SET @sql_tch = ''
	  SET @P_Voucher_Num      = CASE WHEN @P_Voucher_Num IS NULL OR @P_Voucher_Num = '' THEN 'NA' ELSE @P_Voucher_Num END
	  SET @P_Batch_Id         = CASE WHEN @P_Batch_Id IS NULL OR @P_Batch_Id = '' THEN -1 ELSE @P_Batch_Id END 
	  SET @P_Batch_type       = CASE WHEN @P_Batch_type IS NULL OR @P_Batch_type = '' THEN 'NA' ELSE @P_Batch_type END

	
		
	  SET @sql_tch = '
      INSERT INTO #temp_tch (timecard_header_id)      
      SELECT DISTINCT tch.timecard_header_id
      FROM   Capspay.Tc_Timecard_Header tch   
	   INNER JOIN Capspay.Pa_Batch Pb ON Tch.batch_id = Pb.batch_id AND Pb.is_deleted = 0  
												AND	 (ISNULL( '''+CONVERT(VARCHAR,@P_Batch_type)+''','''')=''NA'' Or 
													  EXISTS (SELECT Batch_Type FROM #tmp_Batch_Type t WHERE t.Batch_Type = pb.Batch_Type ))
      WHERE  tch.eor_employee_id = '+CONVERT(VARCHAR,@P_Eor_Employee_Id) +'     
             AND tch.is_deleted = 0
			 AND ('''+CONVERT(VARCHAR,@P_Voucher_Num)+''' = ''NA'' OR Tch.voucher_number = '''+CONVERT(VARCHAR,@P_Voucher_Num)+''')
			 AND ('+CONVERT(VARCHAR,@P_Batch_Id)+'  = -1  OR Pb.batch_id = '+CONVERT(VARCHAR,@P_Batch_Id)+')  '
         
      
	  EXEC sp_executesql @sql_tch;


      CREATE NONCLUSTERED INDEX Ix_#temp_tch_headerid      
      ON #temp_tch(timecard_header_id) 
	   
      
      CREATE TABLE #tmp_pre_result      
        (      
           ssn                    VARCHAR(20),      
           employeename           VARCHAR(1000),      
           projectname            VARCHAR(1000),      
           batchid                BIGINT,      
           workstartdate          DATE,      
           workenddate            DATE,      
           locationcode           VARCHAR(20),      
           clientname             VARCHAR(1000),      
           occupationcode         VARCHAR(100),      
           paycode                VARCHAR(100),      
           payunits               DECIMAL(9, 2),      
           payamount              DECIMAL(20, 6),      
           hourlyscalerate        DECIMAL(16, 6),      
           payrate                DECIMAL(16, 6),      
           unionid                VARCHAR(20),      
           contracttype           VARCHAR(100),      
           agentnumber            VARCHAR(500),      
           invoicenumber          BIGINT,      
           checknumber            BIGINT,      
           checkdate              DATE,      
           revmaskcorp            VARCHAR(30),      
           expmaskcorp            VARCHAR(30),      
           vouchernumber          VARCHAR(15),      
           jobnumber              VARCHAR(100),      
           customernumber         VARCHAR(100),      
           pensionhours           DECIMAL(20, 6),
		   pensionAmount           DECIMAL(20, 6),      
           paidamount             DECIMAL(20, 6),      
           paymentstatus          VARCHAR(100),      
           ischecknumbersassigned BIT,      
           isadjustment           BIT,      
           consolidatedby         BIT ,    
           batchtype              VARCHAR (100),
		   isTaxable              BIT,
           isWorkedHours          BIT,
           payTypeDescription     VARCHAR (100)
         
        )  



		DROP TABLE IF EXISTS #tmp_pre_result_data
		CREATE TABLE #tmp_pre_result_data      
        (      
           ssn                    VARCHAR(20),      
           emp_name				  VARCHAR(1000), 
		   proj_name			  VARCHAR(1000),      
           batch_id               BIGINT,      
           work_start_date        DATE,      
           work_end_date          DATE,      
           location               VARCHAR(20),      
           client_name            VARCHAR(1000),      
           occ_code               VARCHAR(100),      
           pay_type               VARCHAR(100),      
           g_hours                DECIMAL(9, 2),      
           g_gross                DECIMAL(20, 6),      
           pay_rate               DECIMAL(16, 6),
		   Hourly_scale_rate        DECIMAL(16, 6),      
           union_id               VARCHAR(20),      
           contract_type          VARCHAR(100),      
           agent                  VARCHAR(500),      
           invoice_num            BIGINT,      
           check_number           BIGINT,      
           check_date             DATE,      
           rev_mask               VARCHAR(30),      
           exp_mask               VARCHAR(30),      
           voucher_number         VARCHAR(15),      
           job_number             VARCHAR(100),      
           am_customer_num        VARCHAR(100),      
           g_pension_hours        DECIMAL(20, 6),
		   pension_Amount         DECIMAL(20, 6),      
           payment_status         VARCHAR(100),      
           ischecknumbersassigned BIT,      
           isadjustment           BIT,      
           timecard_day_id        BIGINT ,    
           batchtype              VARCHAR (100),
		   isTaxable              BIT,
           isWorkedHours          BIT,
           payTypeDescription     VARCHAR (100)
        ) 


		
		DROP TABLE IF EXISTS #tmp_client_id
		CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

		INSERT INTO #tmp_client_id (client_id)
		SELECT @P_Client_Id

      

		DROP TABLE IF EXISTS #tmp_project_id
		CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

		INSERT INTO #tmp_project_id (project_id)
		SELECT @P_Project_Id

      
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


	    DROP TABLE IF EXISTS #tmp_unionlocal_id
        CREATE TABLE #tmp_unionlocal_id
        (
           union_local_id INT
        );

        INSERT INTO #tmp_unionlocal_id (union_local_id)
	    SELECT @P_Union_Local_Id


	 	DROP TABLE IF EXISTS #tmp_sched_occ
        CREATE TABLE #tmp_sched_occ
        (
           occ_code VARCHAR(50)
        );

        INSERT INTO #tmp_sched_occ (occ_code)
	    SELECT @P_Occ_Code



		SET @P_Pay_Type         = CASE WHEN @P_Pay_Type IS NULL OR @P_Pay_Type = '' THEN -1 ELSE @P_Pay_Type END
		SET @P_Check_Num        = CASE WHEN @P_Check_Num IS NULL OR @P_Check_Num = '' THEN -1 ELSE @P_Check_Num END
		SET @P_Work_Start_Date	= CASE WHEN @P_Work_Start_Date IS NULL OR @P_Work_Start_Date = '' THEN '1900-01-01' ELSE @P_Work_Start_Date END
	    SET @P_Work_End_Date    = CASE WHEN @P_Work_End_Date IS NULL OR @P_Work_End_Date = '' THEN @P_Work_Start_Date ELSE @P_Work_End_Date END
		SET @P_Ck_From_Date	    = CASE WHEN @P_Ck_From_Date IS NULL OR @P_Ck_From_Date = '' THEN '1900-01-01' ELSE @P_Ck_From_Date END
	    SET @P_Ck_End_Date		= CASE WHEN @P_Ck_End_Date IS NULL OR @P_Ck_End_Date = '' THEN @P_Ck_From_Date ELSE @P_Ck_End_Date END 



		
		DROP TABLE IF EXISTS #temp_keys      
		CREATE TABLE #temp_keys      
		(      
		Tkey_Id BIGINT,      
		Line_Type VARCHAR(10)      
		)     
		 
		DECLARE @sqltext NVARCHAR(MAX)      
		DECLARE @where NVARCHAR(MAX)

		--1.Day card gross details  
		DECLARE @sqlcrew NVARCHAR(max)  
		SET @sqlcrew = ''  

		SET @sqlcrew = '
		INSERT INTO #temp_keys(Tkey_Id,Line_Type)
		SELECT DISTINCT tcg.Timecard_Gross_Id, ''D'' AS line_type  
		FROM #temp_tch temptch      
        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = temptch.timecard_header_id AND tch.is_deleted = 0      
        INNER JOIN Capspay.Tc_Timecard_Day Tcd ON Tcd.timecard_header_id = Tch.timecard_header_id AND Tcd.is_deleted = 0      
        INNER JOIN CapsPay.Tc_timecard_gross Tcg ON Tcg.timecard_header_id = tch.timecard_header_id AND Tcg.timecard_day_id = Tcd.timecard_day_id AND Tcg.is_deleted = 0      
        INNER JOIN Capspay.Pa_Batch Pb ON Pb.batch_id = Tch.batch_id AND Pb.is_deleted = 0 
        LEFT JOIN Capspay.Ps_Pay_Sheet Ps  ON Ps.pay_sheet_id = Tch.pay_sheet_id AND Ps.eor_employee_id = tch.eor_employee_id AND Ps.is_deleted = 0      
        LEFT JOIN Capspay.Pr_Invoice Inv ON Inv.invoice_id = Pb.invoice_id  AND Inv.is_deleted = 0      
        LEFT JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id AND Ig.is_deleted = 0      
        LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = temptch.timecard_header_id AND Tcha.is_deleted = 0   '
		
		  
		--2.Hour card gross details  [vw_Tc_Timecard_Gross]
		DECLARE @sqlhr NVARCHAR(max)  
		SET @sqlhr = ''  
		  
		SET @sqlhr = '  
		INSERT INTO #temp_keys(Tkey_Id,Line_Type)
		SELECT DISTINCT tcg.Timecard_Gross_Id, ''H'' AS line_type  
		FROM #temp_tch temptch      
        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = temptch.timecard_header_id AND tch.is_deleted = 0      
        INNER JOIN CapsPay.Tc_timecard_gross Tcg ON Tcg.timecard_header_id = tch.timecard_header_id AND Tcg.is_deleted = 0 AND tcg.timecard_day_id IS NULL       
        INNER JOIN Capspay.Pa_Batch Pb ON Pb.batch_id = Tch.batch_id AND Pb.is_deleted = 0      
		LEFT JOIN Capspay.Ps_Pay_Sheet Ps ON Ps.pay_sheet_id = Tch.pay_sheet_id AND Ps.is_deleted = 0      
        LEFT JOIN Capspay.Pr_Invoice Inv ON Inv.invoice_id = Pb.invoice_id AND Inv.is_deleted = 0      
        LEFT JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id AND Ig.is_deleted = 0      
        LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = temptch.timecard_header_id AND Tcha.is_deleted = 0 '



		--3.Tc_Expense details  
	    DECLARE @sqlexp NVARCHAR(MAX)  
	    SET @sqlexp = ''  

		SET @sqlexp = '  
	    INSERT INTO #temp_keys(Tkey_Id,Line_Type)
	    SELECT DISTINCT tcg.Timecard_Expense_Id, ''E'' AS line_type  
	    FROM #temp_tch temptch      
        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = temptch.timecard_header_id AND tch.is_deleted = 0      
        INNER JOIN CapsPay.tc_expense tcg ON tcg.timecard_header_id = Tch.timecard_header_id AND tcg.is_deleted = 0 AND tch.timecard_type_id != 5      
		INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id AND Pb.is_deleted = 0             
		LEFT JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id AND Ps.is_deleted = 0      
        LEFT JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id AND Inv.is_deleted = 0      
        LEFT JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id AND Ig.is_deleted = 0      
        LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = temptch.timecard_header_id AND Tcha.is_deleted = 0 '

		
		--4.Tc_Other_Pay details  
		DECLARE @sqlother NVARCHAR(MAX)  
		SET @sqlother = ''  
		  
		SET @sqlother = ' 
		INSERT INTO #temp_keys(Tkey_Id,Line_Type)
		SELECT DISTINCT tcg.Timecard_Other_Pay_Id, ''O'' AS line_type  
		FROM #temp_tch temptch      
        INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = temptch.timecard_header_id AND tch.is_deleted = 0      
        INNER JOIN CapsPay.Tc_Other_Pay tcg ON tcg.timecard_header_id = Tch.timecard_header_id AND tcg.is_deleted = 0 AND tch.timecard_type_id != 5      
		INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id AND Pb.is_deleted = 0
        LEFT JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id AND Ps.is_deleted = 0      
        LEFT JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id AND Inv.is_deleted = 0      
        LEFT JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id AND Ig.is_deleted = 0      
        LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = temptch.timecard_header_id AND Tcha.is_deleted = 0  '


		--5.client ,project tables
		DECLARE @sqlcliproj NVARCHAR(MAX)
		SET @sqlcliproj = ''

		IF((@P_Client_Id IS NOT NULL AND @P_Client_Id != '') or (@P_Project_Id IS NOT NULL AND @P_Project_Id != ''))
		BEGIN
		SET @sqlcliproj = '
		INNER JOIN #tmp_project_id p on p.project_id= pb.project_id 
		INNER JOIN Capspay.Cl_Project Proj ON Proj.project_id = Pb.project_id AND Proj.is_deleted = 0    
        INNER JOIN Capspay.Cl_Client Cl ON Cl.client_id = Proj.client_id AND Cl.is_deleted = 0 '
		END
		


		--6.union table
		DECLARE @sqlunion_crew_hr NVARCHAR(max)
		SET @sqlunion_crew_hr = ''

		DECLARE @sqlunion_exp_other NVARCHAR(max)
		SET @sqlunion_exp_other = ''

		IF (@P_Union_Local_Id IS NOT NULL AND @P_Union_Local_Id != '')
		BEGIN
		
		SET @sqlunion_crew_hr = '
		INNER JOIN #tmp_unionlocal_id tu on ISNULL(tcg.union_local_id, Tch.union_local_id) = tu.union_local_id
		INNER JOIN Capspay.Ax_Union_Local un ON tu.union_local_id = Un.union_local_id AND Un.is_deleted = 0 '
		SET @sqlunion_exp_other = '
		INNER JOIN #tmp_unionlocal_id tu on Tch.union_local_id = tu.union_local_id
		INNER JOIN Capspay.Ax_Union_Local un ON tu.union_local_id = Un.union_local_id AND Un.is_deleted = 0'
		
		END
		
		
		
		--7.occupation table
		DECLARE @sqlocc_crew NVARCHAR(MAX)
		SET @sqlocc_crew = ''

		DECLARE @sqlocc_hour NVARCHAR(MAX)
		SET @sqlocc_hour = ''

		DECLARE @sqlocc_exp_other NVARCHAR(MAX)
		SET @sqlocc_exp_other = ''

		IF(@P_Occ_Code IS NOT NULL AND @P_Occ_Code != '')
		BEGIN

        SET @sqlocc_crew = '
		INNER JOIN Capspay.Em_Occupation Occ ON Occ.occupation_id = COALESCE(tcg.occupation_id, Tcd.occupation_id, tch.occupation_id)      
        INNER JOIN Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0 
		INNER JOIN #tmp_sched_occ tso on Sched_occ.occ_code = tso.occ_code'
		
		SET @sqlocc_hour = '
		INNER JOIN Capspay.Em_Occupation Occ ON Occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)      
        INNER JOIN Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0 
		INNER JOIN #tmp_sched_occ tso on Sched_occ.occ_code = tso.occ_code'
		
		SET @sqlocc_exp_other = '
		INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id      
        INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0 
		INNER JOIN #tmp_sched_occ tso on Sched_occ.occ_code = tso.occ_code'

		END

		      
        

		--8.where clause
		SET @where = ''

		SET @where = '
		WHERE ('+CONVERT(VARCHAR,@P_Pay_Type)+'  = -1      
             OR Tcg.pay_type_id = '+CONVERT(VARCHAR,@P_Pay_Type)+')      
        AND ('+CONVERT(VARCHAR,@P_Check_Num)+'  = -1       
             OR Ps.check_number = '+CONVERT(VARCHAR,@P_Check_Num)+')      
        AND ('+CONVERT(VARCHAR,@P_All_Ck_Dates)+' = 1      
             OR ('''+CONVERT(VARCHAR,@P_Ck_From_Date)+''' = ''1900-01-01''      
             OR (Ps.pay_date BETWEEN '''+CONVERT(VARCHAR,@P_Ck_From_Date)+''' AND '''+CONVERT(VARCHAR, @P_Ck_End_Date)+''')))      
        AND ('+CONVERT(VARCHAR,@P_Payment_Status)+' = 1      
             OR ('+CONVERT(VARCHAR,@P_Payment_Status)+' = 3      
                 AND (Ps.check_number IS NULL  AND ig.Is_Checks_Printed = 0     
                      OR Ig.is_sent_to_accounting = 0))      
             OR ('+CONVERT(VARCHAR,@P_Payment_Status)+' = 2      
                 AND ((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed = 1     
                       OR Tcha.is_negative_adjustment = 1)      
                       AND Ig.is_sent_to_accounting = 1)))
		 AND ('+CONVERT(VARCHAR,@P_Is_Taxable)+' = 0       
                                    OR Tcg.Is_Taxable = '+CONVERT(VARCHAR,@P_Is_Taxable)+')
		 AND ('+CONVERT(VARCHAR,@P_Is_Worked_Hours)+' = 0      
                                    OR Tcg.is_worked_hours = '+CONVERT(VARCHAR,@P_Is_Worked_Hours)+')'

		
		--9.where clause for work dates
		DECLARE @where_crew NVARCHAR(MAX)
		SET @where_crew = ''

		SET @where_crew = '
		AND ('+CONVERT(VARCHAR,@P_All_Work_Dates)+' = 1      
              OR (('''+CONVERT(VARCHAR,@P_Work_Start_Date)+'''  = ''1900-01-01''      
                   OR ISNULL(Tcg.work_start_date, tcd.g_date) >= '''+CONVERT(VARCHAR,@P_Work_Start_Date)+''')      
              AND ('''+CONVERT(VARCHAR,@P_Work_End_Date)+'''  = ''1900-01-01''      
                    OR ISNULL(Tcg.work_end_date, tcd.g_date) <= '''+CONVERT(VARCHAR,@P_Work_End_Date)+'''))) '

		
		DECLARE @where_hour NVARCHAR(MAX)
		SET @where_hour = ''

		SET @where_hour = '
		AND ('+CONVERT(VARCHAR,@P_All_Work_Dates)+' = 1      
             OR (('''+CONVERT(VARCHAR,@P_Work_Start_Date)+''' = ''1900-01-01''       
                  OR Tcg.work_start_date >= '''+CONVERT(VARCHAR,@P_Work_Start_Date)+''')      
             AND ('''+CONVERT(VARCHAR,@P_Work_End_Date)+''' = ''1900-01-01''      
                  OR Tcg.work_end_date <= '''+CONVERT(VARCHAR,@P_Work_End_Date)+'''))) '


		DECLARE @where_exp NVARCHAR(MAX)
		SET @where_exp = ''

		SET @where_exp = '
		AND ('+CONVERT(VARCHAR,@P_All_Work_Dates)+' = 1      
             OR ('''+CONVERT(VARCHAR,@P_Work_Start_Date)+''' = ''1900-01-01''      
                 OR Tcg.expense_date BETWEEN '''+CONVERT(VARCHAR,@P_Work_Start_Date)+''' AND '''+CONVERT(VARCHAR,@P_Work_End_Date)+''')) '


		DECLARE @where_other NVARCHAR(MAX)
		SET @where_other = ''

		SET @where_other = '
		AND ('+CONVERT(VARCHAR,@P_All_Work_Dates)+' = 1      
             OR ('''+CONVERT(VARCHAR,@P_Work_Start_Date)+''' = ''1900-01-01''      
                 OR Tcg.other_pay_date BETWEEN '''+CONVERT(VARCHAR,@P_Work_Start_Date)+''' AND '''+CONVERT(VARCHAR,@P_Work_End_Date)+''')) '



				
		SET @sqltext = ''
		SET @sqltext = @sqlcrew +@sqlcliproj +@sqlunion_crew_hr +@sqlocc_crew +@where +@where_crew
		EXEC sp_executesql @sqltext

		SET @sqltext = ''
		SET @sqltext = @sqlhr +@sqlcliproj  +@sqlunion_crew_hr +@sqlocc_hour +@where +@where_hour
		EXEC sp_executesql @sqltext

		SET @sqltext = ''
		SET @sqltext = @sqlexp +@sqlcliproj +@sqlunion_exp_other +@sqlocc_exp_other +@where +@where_exp
		EXEC sp_executesql @sqltext

		SET @sqltext = ''
		SET @sqltext = @sqlother +@sqlcliproj +@sqlunion_exp_other +@sqlocc_exp_other  +@where +@where_other
		EXEC sp_executesql @sqltext
			
			
		CREATE INDEX ix_temp_keys ON #temp_keys(Tkey_Id)
	    CREATE NONCLUSTERED INDEX ix_temp_keys_line_type ON #temp_keys(Tkey_Id,Line_Type)
		
		

		INSERT INTO #tmp_pre_result_data      
        (      
           ssn                     
           ,emp_name				  
		   ,proj_name			     
           ,batch_id               
           ,work_start_date        
           ,work_end_date          
           ,location                
           ,client_name               
           ,occ_code                 
           ,pay_type                 
           ,g_hours                   
           ,g_gross                    
           ,pay_rate               
		   ,Hourly_scale_rate            
           ,union_id                
           ,contract_type            
           ,agent                    
           ,invoice_num            
           ,check_number           
           ,check_date             
           ,rev_mask                
           ,exp_mask                
           ,voucher_number          
           ,job_number               
           ,am_customer_num          
           ,g_pension_hours        
		   ,pension_Amount             
           ,payment_status           
           ,ischecknumbersassigned 
           ,isadjustment           
           ,timecard_day_id        
           ,batchtype
		   ,isTaxable
           ,isWorkedHours
           ,payTypeDescription
        )     
		SELECT          emp_m.ssn AS Ssn,      
                              CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,      
                              Proj.proj_name,      
                              Pb.batch_id,      
                              ISNULL(Tcg.work_start_date, tcd.g_date) AS Work_start_date,      
                              ISNULL(Tcg.work_end_date, tcd.g_date) AS Work_end_date,      
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,      
                              Cl.client_name,      
                              Sched_occ.occ_code,      
                              Tcg.pay_type,      
                              Tcg.g_hours AS G_hours,      
                              Tcg.g_gross AS G_gross,      
                              ISNULL(Tcg.pay_rate, tcd.pay_rate) AS Pay_rate,      
                              Tcg.g_calc_pay_rate AS Hourly_scale_rate,      
                              un.union_id,      
                              Cont.[contract_name] AS contract_type,      
                              Agent.agent_num AS Agent,      
                              Inv.invoice_num,      
                              Ps.check_number,      
                              Ps.pay_date AS Check_date,      
                              Tcg.rev_mask AS Rev_mask,      
                              Tcg.exp_mask AS Exp_mask,      
                              Tch.voucher_number,      
                              Job_num.prod_job_num AS Job_number,      
                              Cl.am_customer_num,      
                              Tcg.g_pension_hours,
							  Tcg.pension_Amount,      
							IIF((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed =1      
							        OR Tcha.is_negative_adjustment = 1)      
							      AND Ig.is_sent_to_accounting = 1, 'PAID', 'UNPAID') AS Payment_status,     
							  IIF(Ps.check_number IS NOT NULL, 1, IIF(pb.Batch_Description LIKE '%NY IAS RETRO BILLING%' AND ig.Is_Check_Numbers_Assigned=1,1,0)) AS IsCheckNumbersAssigned,      
							  IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,      
							  Tcd.timecard_day_id,    
							  Pb.Batch_Type AS batchType,
							  Tcg.Is_Taxable AS isTaxable,
                              Tcg.is_worked_hours AS isWorkedHours,
							  pt.Description AS payTypeDescription
			  FROM  #temp_keys  tkey
			  INNER JOIN CapsPay.vw_tc_timecard_gross Tcg ON tkey.Tkey_Id = Tcg.Timecard_Gross_Id AND Tcg.is_deleted = 0 
			  INNER JOIN Capspay.Tc_Timecard_Day Tcd ON Tcg.timecard_day_id = Tcd.timecard_day_id AND Tcd.is_deleted = 0 
			  INNER JOIN Capspay.Tc_Timecard_Header tch ON  Tcd.timecard_header_id = Tch.timecard_header_id AND Tcg.timecard_header_id = tch.timecard_header_id AND tch.is_deleted = 0
			  INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id AND emp.is_deleted = 0      
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id AND emp_m.is_deleted = 0      
              INNER JOIN Capspay.Pa_Batch Pb ON Pb.batch_id = Tch.batch_id AND Pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project Proj ON Proj.project_id = Pb.project_id AND Proj.is_deleted = 0      
              INNER JOIN Capspay.Cl_Client Cl ON Cl.client_id = Proj.client_id AND Cl.is_deleted = 0      
              LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id) AND proj_loc.is_deleted = 0      
              INNER JOIN Capspay.Su_Location Loc ON Loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id) AND Loc.is_deleted = 0 
			  LEFT JOIN  Capspay.pr_pay_type pt ON pt.pay_type_id = Tcg.pay_type_id      
              AND pt.is_deleted = 0  
              INNER JOIN Capspay.Em_Occupation Occ ON Occ.occupation_id = COALESCE(tcg.occupation_id, Tcd.occupation_id, tch.occupation_id)      
              -- AND Occ.is_deleted = 0      
              INNER JOIN      Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet Ps  ON Ps.pay_sheet_id = Tch.pay_sheet_id AND Ps.eor_employee_id = tch.eor_employee_id AND Ps.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice Inv ON Inv.invoice_id = Pb.invoice_id AND Inv.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id AND Ig.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = tch.timecard_header_id AND Tcha.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Hg_Contract Cont ON Cont.contract_id = ISNULL(tcg.contract_id, Tch.contract_id) AND Cont.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Job_num ON ISNULL(tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id) = Job_num.client_prod_job_num_id AND Job_num.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Agent Agent ON Agent.agent_id = Ps.agent_id AND Agent.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON ISNULL(tcg.union_local_id, Tch.union_local_id) = Un.union_local_id AND Un.is_deleted = 0  
			  WHERE tkey.Line_Type = 'D'														   
              
                   
              --Hour card expenses and fringe lines(for all gross lines which has timecard day id is null)
	          INSERT INTO #tmp_pre_result_data      
              (      
                 ssn                     
                 ,emp_name				  
		         ,proj_name			     
                 ,batch_id               
                 ,work_start_date        
                 ,work_end_date          
                 ,location                
                 ,client_name               
                 ,occ_code                 
                 ,pay_type                 
                 ,g_hours                   
                 ,g_gross                    
                 ,pay_rate               
		         ,Hourly_scale_rate            
                 ,union_id                
                 ,contract_type            
                 ,agent                    
                 ,invoice_num            
                 ,check_number           
                 ,check_date             
                 ,rev_mask                
                 ,exp_mask                
                 ,voucher_number          
                 ,job_number               
                 ,am_customer_num          
                 ,g_pension_hours        
		         ,pension_Amount             
                 ,payment_status           
                 ,ischecknumbersassigned 
                 ,isadjustment           
                 ,timecard_day_id        
                 ,batchtype
				 ,isTaxable
				 ,isWorkedHours
				 ,payTypeDescription
              )
              SELECT          emp_m.ssn AS Ssn,      
                            CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,      
                              Proj.proj_name,      
                              Pb.batch_id,      
                              Tcg.work_start_date AS Work_start_date,      
                              Tcg.work_end_date AS Work_end_date,      
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,      
                              Cl.client_name,      
                              Sched_occ.occ_code,      
                              Tcg.pay_type,      
                              Tcg.g_hours AS G_hours,      
                              Tcg.g_gross AS G_gross,      
                              Tcg.pay_rate AS Pay_rate,      
                              Tcg.g_calc_pay_rate AS Hourly_scale_rate,      
                              un.union_id,      
                              Cont.[contract_name] AS contract_type,      
                              Agent.agent_num AS Agent,      
                              Inv.invoice_num,      
                              Ps.check_number,      
                              Ps.pay_date AS Check_date,      
                              Tcg.rev_mask AS Rev_mask,      
                              Tcg.exp_mask AS Exp_mask,      
                              Tch.voucher_number,      
                              Job_num.prod_job_num AS Job_number,      
                              Cl.am_customer_num,      
                              Tcg.g_pension_hours, 
							  Tcg.pension_Amount,     
                              IIF((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed =1      
                                    OR Tcha.is_negative_adjustment = 1)      
                                  AND Ig.is_sent_to_accounting = 1, 'PAID', 'UNPAID') AS Payment_status,      
                              IIF(Ps.check_number IS NOT NULL, 1, IIF(pb.Batch_Description LIKE '%NY IAS RETRO BILLING%' AND ig.Is_Check_Numbers_Assigned=1,1,0)) AS IsCheckNumbersAssigned,      
                              IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,      
                              NULL AS timecard_day_id ,    
                              Pb.Batch_Type AS batchType,
							  Tcg.Is_Taxable AS isTaxable,
                              Tcg.is_worked_hours AS isWorkedHours,
							  pt.Description AS payTypeDescription
			  --INTO #tmp_pre_result_data				  
              FROM #temp_keys  tkey  
			  INNER JOIN CapsPay.vw_tc_timecard_gross Tcg ON tkey.Tkey_Id = Tcg.Timecard_Gross_Id AND tcg.timecard_day_id IS NULL AND Tcg.is_deleted = 0 
			  INNER JOIN Capspay.Tc_Timecard_Header tch ON Tcg.timecard_header_id = tch.timecard_header_id AND tch.is_deleted = 0
			  INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id AND emp.is_deleted = 0      
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id AND emp_m.is_deleted = 0      
              INNER JOIN Capspay.Pa_Batch Pb ON Pb.batch_id = Tch.batch_id AND Pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project Proj ON Proj.project_id = Pb.project_id AND Proj.is_deleted = 0      
              INNER JOIN Capspay.Cl_Client Cl ON Cl.client_id = Proj.client_id AND Cl.is_deleted = 0      
              LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tcg.project_location_id, tch.project_location_id) AND proj_loc.is_deleted = 0      
              INNER JOIN Capspay.Su_Location Loc ON Loc.Location_Id = proj_loc.Location_Id AND Loc.is_deleted = 0      
              INNER JOIN Capspay.Em_Occupation Occ ON Occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)      
              -- AND Occ.is_deleted = 0      
              INNER JOIN Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0
			  LEFT JOIN  Capspay.pr_pay_type pt ON pt.pay_type_id = Tcg.pay_type_id      
              AND pt.is_deleted = 0  
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet Ps ON Ps.pay_sheet_id = Tch.pay_sheet_id AND Ps.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice Inv ON Inv.invoice_id = Pb.invoice_id AND Inv.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id AND Ig.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = tch.timecard_header_id AND Tcha.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Hg_Contract Cont ON Cont.contract_id = ISNULL(tcg.contract_id, Tch.contract_id) AND Cont.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Job_num ON ISNULL(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) = Job_num.client_prod_job_num_id AND Job_num.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Agent Agent ON Agent.agent_id = Ps.agent_id AND Agent.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON ISNULL(tcg.union_local_id, Tch.union_local_id) = Un.union_local_id AND Un.is_deleted = 0      
              WHERE tkey.Line_Type = 'H'
			  
                    
              --Expenses      
              INSERT INTO #tmp_pre_result_data      
              (      
                 ssn                     
                 ,emp_name				  
		         ,proj_name			     
                 ,batch_id               
                 ,work_start_date        
                 ,work_end_date          
                 ,location                
                 ,client_name               
                 ,occ_code                 
                 ,pay_type                 
                 ,g_hours                   
                 ,g_gross                    
                 ,pay_rate               
		         ,Hourly_scale_rate            
                 ,union_id                
                 ,contract_type            
                 ,agent                    
                 ,invoice_num            
                 ,check_number           
                 ,check_date             
                 ,rev_mask                
                 ,exp_mask                
                 ,voucher_number          
                 ,job_number               
                 ,am_customer_num          
                 ,g_pension_hours        
		         ,pension_Amount             
                 ,payment_status           
                 ,ischecknumbersassigned 
                 ,isadjustment           
                 ,timecard_day_id        
                 ,batchtype
				 ,isTaxable
				 ,isWorkedHours
				 ,payTypeDescription
              )
			  SELECT          emp_m.ssn AS Ssn,      
                              CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,      
                              Proj.proj_name,      
                              Pb.batch_id,      
                              Tce.expense_date AS Work_start_date,      
                              Tce.expense_date AS Work_end_date,      
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,      
                              Cl.client_name,      
                              Sched_occ.occ_code,      
                              Exp_def.am_pay_code,      
                              Tce.expense_quantity AS G_hours,      
                              Tce.expense_amount AS G_gross,      
                              ISNULL(tch.pay_rate, Tce.expense_rate) AS Pay_rate,      
                              Tce.expense_rate AS Hourly_scale_rate,      
                              Un.union_id,      
                              Cont.[contract_name] AS contract_type,      
                              Agent.agent_num AS Agent,      
                              Inv.invoice_num,      
                              Ps.check_number,      
                              Ps.pay_date AS Check_date,      
                              NULL AS Rev_mask,      
                              NULL AS Exp_mask,      
                              Tch.voucher_number,      
                              Job_num.prod_job_num AS Job_number,      
                              Cl.am_customer_num,      
                              0 AS G_pension_hours,
 							  0 AS pension_Amount,      
                                IIF((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed =1      
                                    OR Tcha.is_negative_adjustment = 1)      
                                  AND Ig.is_sent_to_accounting = 1, 'PAID', 'UNPAID') AS Payment_status,      
                              IIF(Ps.check_number IS NOT NULL, 1, IIF(pb.Batch_Description LIKE '%NY IAS RETRO BILLING%' AND ig.Is_Check_Numbers_Assigned=1,1,0)) AS IsCheckNumbersAssigned,      
                              IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,      
                              Tce.timecard_expense_id ,    
                              Pb.Batch_Type AS batchType,
							  Tce.Is_Taxable AS isTaxable,
                              Tce.is_worked_hours AS isWorkedHours,
							  pt.Description AS payTypeDescription
              FROM #temp_keys  tkey 
			  INNER JOIN CapsPay.vw_tc_expense tce ON tkey.Tkey_Id = tce.Timecard_Expense_Id AND Tce.is_deleted = 0      
              INNER JOIN Capspay.Tc_Timecard_Header tch ON Tce.timecard_header_id = Tch.timecard_header_id AND tch.is_deleted = 0 AND tch.timecard_type_id != 5 
			  INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id AND Pb.is_deleted = 0             
			  INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id AND emp.is_deleted = 0      
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id AND emp_m.is_deleted = 0      
              INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id AND Proj.is_deleted = 0      
              INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id AND Cl.is_deleted = 0      
              LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)  AND proj_loc.is_deleted = 0      
              INNER JOIN Capspay.Su_Location loc ON Loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id) AND Loc.is_deleted = 0      
              INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id      
              --AND Occ.is_deleted = 0      
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0
			  LEFT JOIN  Capspay.pr_pay_type pt ON pt.pay_type_id = Tce.pay_type_id      
              AND pt.is_deleted = 0  
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id AND Ps.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id AND Inv.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id AND Ig.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = tch.timecard_header_id AND Tcha.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Tch.contract_id AND Cont.is_deleted = 0      
              --LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Cont.contract_type_id      
              --                                                      AND Cont_type.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num job_num ON Tch.client_prod_job_num_id = Job_num.client_prod_job_num_id AND Job_num.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Agent agent ON Agent.agent_id = Ps.agent_id AND Agent.is_deleted = 0      
              LEFT OUTER JOIN Capspay.As_Expense_Definition exp_def ON Exp_def.expense_definition_id = Tce.expense_definition_id AND Exp_def.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Tch.union_local_id = Un.union_local_id AND Un.is_deleted = 0      
              WHERE tkey.Line_Type = 'E'
			  
			        
              --Other Pay      
              INSERT INTO #tmp_pre_result_data      
              (      
                 ssn                     
                 ,emp_name				  
		         ,proj_name			     
                 ,batch_id               
                 ,work_start_date        
                 ,work_end_date          
                 ,location                
                 ,client_name               
                 ,occ_code                 
                 ,pay_type                 
                 ,g_hours                   
                 ,g_gross                    
                 ,pay_rate               
		         ,Hourly_scale_rate            
                 ,union_id                
                 ,contract_type            
                 ,agent                    
                 ,invoice_num            
                 ,check_number           
                 ,check_date             
                 ,rev_mask                
                 ,exp_mask                
                 ,voucher_number          
                 ,job_number               
                 ,am_customer_num          
                 ,g_pension_hours        
		         ,pension_Amount             
                 ,payment_status           
                 ,ischecknumbersassigned 
                 ,isadjustment           
                 ,timecard_day_id        
                 ,batchtype
				 ,isTaxable
				 ,isWorkedHours
				 ,payTypeDescription
              )
			  SELECT          emp_m.ssn AS Ssn,      
                              CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,      
                              Proj.proj_name,      
                              Pb.batch_id,      
                              Tco.other_pay_date AS Work_start_date,      
                              Tco.other_pay_date AS Work_end_date,      
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,      
                              Cl.client_name,      
                              Sched_occ.occ_code,      
                              Other_pay_def.am_pay_code,      
                              Tco.other_pay_quantity AS G_hours,      
                              Tco.other_pay_total_gross AS G_gross,      
                              ISNULL(tch.pay_rate, Tco.other_pay_rate) AS Pay_rate,      
                              Tco.other_pay_rate AS Hourly_scale_rate,      
                              Un.union_id,      
                              Cont.[contract_name] AS contract_type,      
                              Agent.agent_num AS Agent,      
                              Inv.invoice_num,      
                              Ps.check_number,      
                              Ps.pay_date AS Check_date,      
                              NULL AS Rev_mask,      
                              NULL AS Exp_mask,      
                              Tch.voucher_number,      
                              Job_num.prod_job_num AS Job_number,      
                              Cl.am_customer_num,      
                              0 AS G_pension_hours,
                              0 AS pension_Amount,      
                             IIF((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed =1      
                                    OR Tcha.is_negative_adjustment = 1)      
                                  AND Ig.is_sent_to_accounting = 1, 'PAID', 'UNPAID') AS Payment_status,      
                             IIF(Ps.check_number IS NOT NULL, 1, IIF(pb.Batch_Description LIKE '%NY IAS RETRO BILLING%' AND ig.Is_Check_Numbers_Assigned=1,1,0)) AS IsCheckNumbersAssigned,      
                             IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,      
                             Tco.timecard_other_pay_id  ,    
                             Pb.Batch_Type AS batchType,
							 Tco.Is_Taxable AS isTaxable,
                             Tco.is_worked_hours AS isWorkedHours,
							 pt.Description AS payTypeDescription
							 
              FROM  #temp_keys  tkey  
			  INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tkey.Tkey_Id = tco.Timecard_Other_Pay_Id AND Tco.is_deleted = 0      
              INNER JOIN Capspay.Tc_Timecard_Header tch ON Tco.timecard_header_id = Tch.timecard_header_id AND tch.is_deleted = 0 AND tch.timecard_type_id != 5
			  INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id AND Pb.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id  AND emp.is_deleted = 0      
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id AND emp_m.is_deleted = 0      
              INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id AND Proj.is_deleted = 0      
              INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id AND Cl.is_deleted = 0      
              LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id AND proj_loc.is_deleted = 0      
              INNER JOIN Capspay.Su_Location loc ON loc.Location_Id = proj_loc.Location_Id AND Loc.is_deleted = 0      
              INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id      
              --AND Occ.is_deleted = 0      
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0
			  LEFT JOIN  Capspay.pr_pay_type pt ON pt.pay_type_id = Tco.pay_type_id      
              AND pt.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id AND Ps.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id AND Inv.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id AND Ig.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = tch.timecard_header_id AND Tcha.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Tch.contract_id AND Cont.is_deleted = 0      
              --LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Cont.contract_type_id      
              --                                                      AND Cont_type.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num job_num ON Tch.client_prod_job_num_id = Job_num.client_prod_job_num_id AND Job_num.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Agent agent ON Agent.agent_id = Ps.agent_id AND Agent.is_deleted = 0      
              LEFT OUTER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON Other_pay_def.other_pay_definition_id = Tco.other_pay_definition_id AND Other_pay_def.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Tch.union_local_id = Un.union_local_id AND Un.is_deleted = 0      
              WHERE tkey.Line_Type = 'O'


      INSERT INTO #tmp_pre_result      
      SELECT ssn AS ssn,      
             emp_name AS employeeName,      
             proj_name AS projectName,      
             batch_id AS batchId,      
             MIN(work_start_date) AS workStartDate,      
             MAX(work_end_date) AS workEndDate,      
             location AS locationCode,      
             client_name AS clientName,      
             occ_code AS occupationCode,      
             pay_type AS PayCode,      
             SUM(IIF(batchtype ='PensionOnly',0, g_hours)) AS payUnits,      
             SUM(IIF(batchtype ='PensionOnly',0, g_gross)) AS payAmount,      
             hourly_scale_rate AS hourlyScaleRate,      
             pay_rate AS payRate,      
             union_id AS unionId,      
             contract_type AS contractType,      
             agent AS agentNumber,      
             invoice_num AS invoiceNumber,      
             check_number AS checkNumber,      
             check_date AS checkDate,      
             rev_mask AS revMaskCorp,      
             exp_mask AS expMaskCorp,      
             voucher_number AS voucherNumber,      
             job_number AS jobNumber,      
             am_customer_num AS customerNumber,      
             --SUM(IIF(batchtype !='PensionOnly',0, g_pension_hours)) AS pensionHours,
             SUM(g_pension_hours) AS pensionHours,
			 SUM(pension_Amount) AS pensionAmount,	     
             SUM(IIF(payment_status = 'PAID'      
                     AND @P_Payment_Status IN (1, 2), g_gross, 0)) AS paidAmount,      
             payment_status AS paymentStatus,      
             ischecknumbersassigned AS IsCheckNumbersAssigned,      
             isadjustment AS IsAdjustment,      
             IIF(@P_Consolidated_By = 0, timecard_day_id, @P_Consolidated_By) AS consolidatedBy,    
             batchtype AS batchType,
			 isTaxable AS isTaxable,
             isWorkedHours AS isWorkedHours,
			 payTypeDescription AS payTypeDescription
      FROM  #tmp_pre_result_data    
      GROUP  BY      
        ssn,      
        emp_name,      
        proj_name,      
        batch_id,      
        location,      
        client_name,      
        occ_code,      
        pay_type,      
        hourly_scale_rate,      
        pay_rate,      
        union_id,      
        contract_type,      
        agent,      
        invoice_num,      
        check_number,      
        check_date,      
        rev_mask,      
        exp_mask,      
        voucher_number,      
        job_number,      
        am_customer_num,      
        payment_status,      
        ischecknumbersassigned,      
        isadjustment,      
        IIF(@P_Consolidated_By = 0, timecard_day_id, @P_Consolidated_By),    
		batchType,
		isTaxable,
        isWorkedHours,
		payTypeDescription
  
      
      SELECT TOP 0 *,      
                   NULL AS offsetRecordsCount,      
                   '01-details' AS Detail_type      
      INTO   #tmp_result      
      FROM   #tmp_pre_result      
      
      ALTER TABLE #tmp_result      
        ADD id INT IDENTITY      
      
      SET @P_Order_By = ISNULL(@P_Order_By, 'checkDate')      
      SET @Sql = 'Insert Into #tmp_result Select *, null as offsetRecordsCount,''01-details'' AS detail_type From #tmp_pre_result ORDER BY '      
                 + @P_Order_By + ' OFFSET '      
                 + CONVERT(VARCHAR, @P_Pageoffset)      
                 + ' ROWS FETCH NEXT '      
                 + CONVERT(VARCHAR, @P_Pagelimit)      
                 + ' ROWS ONLY'      
      
      EXEC sp_executesql      
        @Sql      
      
      INSERT INTO #tmp_result      
      SELECT '' AS Ssn,      
             '' AS Emp_name,      
             '' AS Proj_name,      
             0 AS Batch_id,      
             '' AS Work_start_date,      
             '' AS Work_end_date,      
             '' AS Location,      
             '' AS Client_name,      
             '' AS Occ_code,      
             '' AS Pay_type,      
             SUM(payunits) AS G_hours,      
             SUM(payamount) AS G_gross,      
             0 AS Hourly_scale_rate,      
             0 AS G_calc_pay_rate,      
             '' AS Union_id,      
             '' AS Contract_type,      
             '' AS Agent,      
             0 AS Invoice_num,      
             0 AS Check_number,      
             '' AS Check_date,      
             '' AS Rev_mask,      
             '' AS Exp_mask,      
             '' AS Voucher_number,      
             '' AS Job_number,      
             '' AS Am_customer_num,      
             SUM(pensionhours) AS G_pension_hours,
             SUM(pensionAmount) AS pension_Amount,      
             SUM(paidamount) AS paidAmount,      
             '' AS Payment_status,      
             0 AS IsCheckNumbersAssigned,      
             0 AS IsAdjustment,      
             '' AS Consolidated_by,    
			 '' AS batchType,
			 '' AS isTaxable,
			 '' AS isWorkedHours,
			 '' AS payTypeDescription,
             COUNT(*) AS offsetRecordsCount,      
             '02-Totals' AS Detail_type  
      FROM   #tmp_pre_result      
      
      SELECT *      
      FROM   #tmp_result      
      ORDER  BY      
        id      
      
          
        DROP TABLE IF EXISTS #tmp_result;      
      
           
        DROP TABLE IF EXISTS #tmp_pre_result;  
		
		END TRY

      BEGIN CATCH

			SELECT ERROR_NUMBER() AS ErrorNumber,
                 ERROR_SEVERITY() AS ErrorSeverity,
                 ERROR_STATE() AS ErrorState,
                 ERROR_PROCEDURE() AS ErrorProcedure,
                 ERROR_LINE() AS ErrorLine,
                 ERROR_MESSAGE() AS ErrorMessage;

		  
      END CATCH

  END;