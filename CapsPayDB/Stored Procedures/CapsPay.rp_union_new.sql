SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_union_new]  @P_Office              INT,
                                         @P_Client_Id           VARCHAR(MAX),
                                         @P_Project_Id          VARCHAR(MAX),
                                         @P_Invoice_Group_From  BIGINT,
                                         @P_Invoice_Group_To    BIGINT,
                                         @P_Invoice_From        BIGINT,
                                         @P_Invoice_To          BIGINT,
                                         @P_Batch_From          BIGINT,
                                         @P_Batch_To            BIGINT,
                                         @P_Union_Local_Id_From VARCHAR(MAX),
                                         @P_Union_Local_Id_To   VARCHAR(MAX),
                                         @P_Contract_Id_From    VARCHAR(MAX),
                                         @P_Contract_Id_To      VARCHAR(MAX),
                                         @P_Work_State_From     VARCHAR(MAX),
                                         @P_Work_State_To       VARCHAR(MAX),
                                         @P_Rate_Group_From     VARCHAR(MAX),
                                         @P_Rate_Group_To       VARCHAR(MAX),
                                         @P_Invoice_Date_From   DATE,
                                         @P_Invoice_Date_To     DATE,
                                         @P_Check_Date_From     DATE,
                                         @P_Check_Date_To       DATE,
                                         @P_Work_Date_From      DATE,
                                         @P_Work_Date_To        DATE,
                                         @P_Sort_By             VARCHAR(50),
                                         @P_Aggregate_By        VARCHAR(50),
                                         @P_Show_Adjustment     SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                         @P_Print_Params        VARCHAR(1),
                                         @P_Eor_Id              TINYINT,
                                         @P_User_Id             INT,
										 @P_Is_Gtn       BIT


 WITH RECOMPILE										 
AS
  BEGIN

	--EXEC sp_refreshview 'capspay.vw_Tc_Timecard_Gross_2 WITH (NOLOCK)';

      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  BEGIN TRY

      DECLARE @V_Param_String VARCHAR(8000);
      DECLARE @V_Office_From VARCHAR(100);
      DECLARE @V_User_Name VARCHAR(200);
      DECLARE @V_Logo_Path VARCHAR(8000);
      DECLARE @V_Corp_Name VARCHAR(200);
      DECLARE @V_Report_Title VARCHAR(200);
	  DECLARE @Sql NVARCHAR(MAX);
      DECLARE @V_Fring_Count INT;

      --Disabled running report only with rate groups
      IF (@P_Office IS NULL
          AND @P_Client_Id IS NULL
          AND @P_Project_Id IS NULL
          AND @P_Invoice_Group_From IS NULL
          AND @P_Invoice_Group_To IS NULL
          AND @P_Invoice_From IS NULL
          AND @P_Invoice_To IS NULL
          AND @P_Batch_From IS NULL
          AND @P_Batch_To IS NULL
          AND @P_Union_Local_Id_From IS NULL
          AND @P_Union_Local_Id_To IS NULL
          AND @P_Contract_Id_From IS NULL
          AND @P_Contract_Id_To IS NULL
          AND @P_Work_State_From IS NULL
          AND @P_Work_State_To IS NULL
          AND @P_Rate_Group_From IS NOT NULL
          AND @P_Rate_Group_To IS NOT NULL
          AND @P_Invoice_Date_From IS NULL
          AND @P_Invoice_Date_To IS NULL
          AND @P_Check_Date_From IS NULL
          AND @P_Check_Date_To IS NULL
          AND @P_Work_Date_From IS NULL
          AND @P_Work_Date_To IS NULL)
        BEGIN
            RETURN;
        END;

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application (or DB verify)
        BEGIN
            SET @P_Eor_Id = '57';
            SET @P_Office = NULL;
            SET @P_Client_Id = NULL;
            SET @P_Project_Id = NULL;
            SET @P_Invoice_Group_From = NULL;
            SET @P_Invoice_Group_To = NULL;
            SET @P_Invoice_From = NULL;
            SET @P_Invoice_To = NULL;
            SET @P_Batch_From = '87420';
            SET @P_Batch_To = '87420';
            SET @P_Union_Local_Id_From = NULL;
            SET @P_Union_Local_Id_To = NULL;
            SET @P_Contract_Id_From = NULL;
            SET @P_Contract_Id_To = NULL;
            SET @P_Work_State_From = NULL;
            SET @P_Work_State_To = NULL;
            SET @P_Rate_Group_From = NULL;
            SET @P_Rate_Group_To = NULL;
            SET @P_Invoice_Date_From = NULL;
            SET @P_Invoice_Date_To = NULL;
            SET @P_Check_Date_From = NULL;
            SET @P_Check_Date_To = NULL;
            SET @P_Work_Date_From = NULL;
            SET @P_Work_Date_To = NULL;
            SET @P_Sort_By = 'SSN';
            SET @P_Show_Adjustment = 1;
            SET @P_Aggregate_By = 'Invoice';
            SET @P_User_Id = (SELECT security_user_id
                              FROM   CapsPay.Sys_Security_User
                              WHERE  user_id = 'manusd'
                                     AND is_deleted = 0);
        END;

     
      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      IF @P_Sort_By IS NULL
        SET @P_Sort_By = 'SSN';

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice';

      IF @P_Show_Adjustment IS NULL
        SET @P_Show_Adjustment = 0; -- include


      -- Temp tables
      -- tables created in called SP

      DROP TABLE IF EXISTS #tmp_gross_lines;

      DROP TABLE IF EXISTS #tmp_inv_rg;

      DROP TABLE IF EXISTS #tmp_tch_keys;

      DROP TABLE IF EXISTS #tmp_fringes;

      DROP TABLE IF EXISTS #tmp_results;

      DROP TABLE IF EXISTS #tmp_work_dates;

      DROP TABLE IF EXISTS #tmp_client_id;

      DROP TABLE IF EXISTS #tmp_project_id;

      DROP TABLE IF EXISTS #tmp_union_local_id;

      DROP TABLE IF EXISTS #tmp_contract_id;

      DROP TABLE IF EXISTS #tmp_rownum_unc_max_effective_rg;

      DROP TABLE IF EXISTS #tmp_max_union_effective_date;

      DROP TABLE IF EXISTS #tmp_max_fringe_effective_date;

      DROP TABLE IF EXISTS #tmp_fringe_pension_hours;

      DROP TABLE IF EXISTS #tmp_fringe_pension_gross;

      DROP TABLE IF EXISTS #tmp_gross_results;

      DROP TABLE IF EXISTS #tmp_fringe_results;

      DROP TABLE IF EXISTS #tmp_work_state_id;

      DROP TABLE IF EXISTS #tmp_rate_group_id;

      DROP TABLE IF EXISTS #tmp_fringe_effective_date;

      DROP TABLE IF EXISTS #tmp_inv_batches;

      DROP TABLE IF EXISTS #generic_gross_dates_stuff;

      DROP TABLE IF EXISTS #generic_dates_stuff;

      DROP TABLE IF EXISTS #generic_dates_stuff2;

      DROP TABLE IF EXISTS #generic_dates_stuff3;

      DROP TABLE IF EXISTS #generic_dates_stuff4;

      DROP TABLE IF EXISTS #tmp_ded;

      DROP TABLE IF EXISTS #tmp_fr_quantity;
		
	  DROP TABLE IF EXISTS #sql_1
	
	  DROP TABLE IF EXISTS #sql_2
	  
	  DROP TABLE IF EXISTS #sql_3
	
	  DROP TABLE IF EXISTS #tmp_fr_quantity_GROSS

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      INSERT INTO #tmp_client_id (client_id)
	  SELECT CAST(value AS INT) AS client_id FROM STRING_SPLIT(@P_Client_Id,',')

     
      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      INSERT INTO #tmp_project_id (project_id)
	  SELECT CAST(value AS INT) AS project_id FROM STRING_SPLIT(@P_Project_Id,',')

      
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


      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        );

      INSERT INTO #tmp_union_local_id (union_local_id)
	  SELECT CAST(value AS INT) AS union_local_id FROM STRING_SPLIT(@P_Union_Local_Id_From,',')

      
      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );

      INSERT INTO #tmp_contract_id (contract_id)
	  SELECT CAST(value AS INT) AS contract_id FROM STRING_SPLIT(@P_Contract_Id_From,',')

      
      CREATE TABLE #tmp_work_state_id
        (
           work_state_id VARCHAR(20)
        );

     INSERT INTO #tmp_work_state_id (work_state_id)
	 SELECT value AS work_state_id FROM STRING_SPLIT(@P_Work_State_From,',')

      

      CREATE TABLE #tmp_rate_group_id
        (
           rate_group_id CHAR(20)
        );

      INSERT INTO #tmp_rate_group_id (rate_group_id)
	  SELECT value AS rate_group_id FROM STRING_SPLIT(@P_Rate_Group_From,',')

      
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_String = '';

      IF @P_Office IS NOT NULL
        BEGIN
            SELECT @V_Office_From = process_center_name
            FROM   CapsPay.Ax_Office
            WHERE  office_id = @P_Office;

            SET @V_Param_String = concat(@V_Param_String, 'Office: ', CONVERT(VARCHAR(MAX), @V_Office_From));
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            concat(';', icl.am_customer_num)
                                                                                     FROM   CapsPay.Cl_Client icl
                                                                                     JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                     ORDER  BY
                                                                                      concat(';', icl.am_customer_num)
                                                                                     FOR XML PATH('')), 1, 1, '') AS Client_name), ';    ');
        END;

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Project: ', (SELECT DISTINCT
                                                                               STUFF((SELECT DISTINCT
                                                                                             concat(';', icl.proj_name)
                                                                                      FROM   CapsPay.Cl_Project icl
                                                                                      JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                      ORDER  BY
                                                                                       concat(';', icl.proj_name)
                                                                                      FOR XML PATH('')), 1, 1, '') AS Proj_Name), ';    ');
        END;

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Group: ', CONVERT(VARCHAR(MAX), @P_Invoice_Group_From));

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Invoice_Group_To), ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice: ', CONVERT(VARCHAR(MAX), @P_Invoice_From));

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Invoice_To), ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Batch: ', CONVERT(VARCHAR(MAX), @P_Batch_From));

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Batch_To), ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Union_Local_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Union: ', (SELECT STUFF((SELECT DISTINCT
                                                                                           concat(';', ulc.union_id)
                                                                                    FROM   CapsPay.Ax_Union_Local ulc
                                                                                    JOIN   #tmp_union_local_id tu ON tu.union_local_id = ulc.union_local_id
                                                                                    ORDER  BY
                                                                                     concat(';', ulc.union_id)
                                                                                    FOR XML PATH('')), 1, 1, '') AS union_id), ';    ');
        END;

      IF @P_Contract_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Contract: ', CONVERT(VARCHAR(MAX), @P_Contract_Id_From));

            IF @P_Contract_Id_To IS NOT NULL
               AND @P_Contract_Id_To != @P_Contract_Id_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Contract_Id_To), ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Work_State_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Work State: ', @P_Work_State_From);

            IF @P_Work_State_To IS NOT NULL
               AND @P_Work_State_To != @P_Work_State_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Work_State_To, ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Rate_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Rate Group: ', @P_Rate_Group_From);

            IF @P_Rate_Group_To IS NOT NULL
               AND @P_Rate_Group_To != @P_Rate_Group_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Rate_Group_To, ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'));

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Check Date: ', format(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'));

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Work Date: ', format(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'));

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
        END;

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Sort By: ', @P_Sort_By);
      ELSE
        SET @V_Param_String = CONCAT(@V_Param_String, ';    ');

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ');

      IF @P_Show_Adjustment IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                          WHEN 0 THEN
                                                                            'Exclude'
                                                                          WHEN 1 THEN
                                                                            'Include'
                                                                          WHEN 2 THEN
                                                                            'Adjustments only'
                                                                        END), ';    ');

      --	---------------------------
      -- 	Temporary tables/globals
      --	---------------------------
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   CapsPay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id);
      SET @V_Logo_Path = (SELECT logo_path
                          FROM   CapsPay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0);
      SET @V_Corp_Name = (SELECT corp_name
                          FROM   CapsPay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0);
      SET @V_Report_Title = 'Monthly Union Report';


	  --  -----------------------------------
	  --Handling empty string and zeoroes
	  --  -----------------------------------
	  SET @P_Office              = ISNULL(@P_Office,-1)
	  SET @P_Invoice_Group_From  = ISNULL(@P_Invoice_Group_From,-1)      
	  SET @P_Invoice_Group_To    = ISNULL(@P_Invoice_Group_To,@P_Invoice_Group_From) 
	  SET @P_Invoice_From        = ISNULL(@P_Invoice_From,-1)      
	  SET @P_Invoice_To          = ISNULL(@P_Invoice_To,@P_Invoice_From) 
	  SET @P_Batch_From          = ISNULL(@P_Batch_From,-1)      
	  SET @P_Batch_To            = ISNULL(@P_Batch_To,@P_Batch_From) 
	  SET @P_Invoice_Date_From   = ISNULL(@P_Invoice_Date_From,'1900-01-01')      
	  SET @P_Invoice_Date_To	 = ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From)      
	  SET @P_Check_Date_From	 = ISNULL(@P_Check_Date_From,'1900-01-01')      
	  SET @P_Check_Date_To		 = ISNULL(@P_Check_Date_To,@P_Check_Date_From)
	  SET @P_Work_Date_From		 = ISNULL(@P_Work_Date_From,'1900-01-01')      
	  SET @P_Work_Date_To		 = ISNULL(@P_Work_Date_To,@P_Work_Date_From)

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmp_gross_lines
        (
           invoice_num            BIGINT,
           batch_id              BIGINT,
           job_number             VARCHAR(20),
           contract_type          VARCHAR(30),
           union_local_id         INT,
           description            VARCHAR(255),--union_description
           union_id               VARCHAR(20),
           contract_id            INT,
           contract_name          VARCHAR(128),
           corp_name              VARCHAR(50),
           client_name            VARCHAR(100),
           proj_name              VARCHAR(45),
           pay_date               DATE,
           process_center_name    VARCHAR(45),
           fein_number            VARCHAR(10),
           eor_employee_id        INT,
           ssn                    VARCHAR(10),
           employee_name          VARCHAR(120),
           schedule_occupation_id INT,
           job_desc               VARCHAR(255),
           g_hours                DECIMAL(9, 2),
           g_gross                DECIMAL(20, 6),
           fed_id                 VARCHAR(11),
           loan_out_corp_name     VARCHAR(50),
           work_start_date        DATE,
           work_end_date          DATE,
           is_dga_vacation        BIT,
           timecard_header_id     BIGINT,
           hrc_range_work_days    INT,
           non_range_work_days    DATE,
           is_fringeable          BIT,
           is_union_ded           BIT,
           rate_group             VARCHAR(20),
           benefit_group          VARCHAR(100),
           is_negative_adjustment BIT,
           fringe_effective_date  DATE,           
		   invoice_group_id BIGINT,
		   pay_sheet_id BIGINT,
		   office_id INT,
		   --pay_date DATE,
		   eor_id TINYINT,
		   Eor_Loan_Out_Corp_Id INT,
           row_num             INT

        );

		DROP TABLE IF EXISTS #tmp_gross_lines_details
      CREATE TABLE #tmp_gross_lines_details
        (
           invoice_num            BIGINT,
           batch_id               BIGINT,
           job_number             VARCHAR(20),
           contract_type          VARCHAR(30),
           union_local_id         INT,
           description            VARCHAR(255),--union_description
           union_id               VARCHAR(20),
           contract_id            INT,
           contract_name          VARCHAR(128),
           corp_name              VARCHAR(50),
           client_name            VARCHAR(100),
           proj_name              VARCHAR(45),
           pay_date               DATE,
           process_center_name    VARCHAR(45),
           fein_number            VARCHAR(10),
           eor_employee_id        INT,
           ssn                    VARCHAR(10),
           employee_name          VARCHAR(120),
           schedule_occupation_id INT,
           job_desc               VARCHAR(255),
           g_hours                DECIMAL(9, 2),
           g_gross                DECIMAL(20, 6),
           fed_id                 VARCHAR(11),
           loan_out_corp_name     VARCHAR(50),
           work_start_date        DATE,
           work_end_date          DATE,
           is_dga_vacation        BIT,
           timecard_header_id     BIGINT,
           hrc_range_work_days    INT,
           non_range_work_days    DATE,
           is_fringeable          BIT,
           is_union_ded           BIT,
           rate_group             VARCHAR(20),
           benefit_group          VARCHAR(100),
           is_negative_adjustment BIT,
           fringe_effective_date  DATE,
		   invoice_group_id BIGINT,
		   pay_sheet_id BIGINT,
		   office_id INT,
		   --pay_date DATE,
		   eor_id TINYINT,
		   Eor_Loan_Out_Corp_Id INT

        );
        
		DROP TABLE IF EXISTS #tmp_results
         	CREATE TABLE [#tmp_results]
         (
           [record_type] VARCHAR(20),
           [invoice_num] BIGINT,
           [batch_id] VARCHAR(8000),
           [job_number] VARCHAR(20),
           [contract_type] VARCHAR(30),
           [union_name] VARCHAR(255),
           [union_id] VARCHAR(20),
           [contract_name] VARCHAR(128),
           [corp_name] VARCHAR(50),
           [client_name] VARCHAR(100),
           [proj_name] VARCHAR(45),
           [check_date] DATE,
           [process_center_name] VARCHAR(45),
           [fein_number] VARCHAR(10),
           [eor_employee_id] INT,
           [ssn] VARCHAR(20),
           [employee_name] VARCHAR(200),
           [schedule_occupation_id] INT,
           [job_desc] VARCHAR(255),
           [pay_units] DECIMAL(20,6),
           [pay_amount] DECIMAL(20, 6),
           [fed_id] VARCHAR(11),
           [loan_out_corp_name] VARCHAR(50),
           [work_start_date] DATE,
           [work_end_date]DATE,
           [is_dga_vacation] BIT,
           [fringe_sub_type] VARCHAR(100),
           [fringe_type_desc] VARCHAR(100),
           [display_rate] varchar(225) ,
           [display_rate_type] varchar(225),
           [emp_days] INT,
           [pension_days] [DECIMAL] (13, 4),
           [pension_hours]DECIMAL (13,6),
           [pension_gross]DECIMAL (13,6),
           [fringe_quantity]DECIMAL(13,6),
           [fringe_amount]DECIMAL(13,6),
           [rate_group] VARCHAR(20),
           [benefit_group] VARCHAR(100),
           [work_dates] VARCHAR(8000),
           [is_negative_adjustment] BIT,
           [dues] DECIMAL(18, 2),
           [deductions_401k] DECIMAL(18, 2),
           [IAP] DECIMAL(18, 2),
           [fringe_effective_date] DATETIME,
           [contract_id] INT,
           [union_local_id] INT

          );


		    DROP TABLE IF EXISTS #temp_unionkeys      
			CREATE TABLE #temp_unionkeys      
			(      
			Tunionkey_Id BIGINT,      
			Line_Type VARCHAR(10)      
			)     
			 
			DECLARE @sqltext NVARCHAR(MAX)      
			DECLARE @where NVARCHAR(MAX)


			--1.Day card gross details  
			DECLARE @sqlcrew NVARCHAR(max)  
			SET @sqlcrew = ''  
			  
			SET @sqlcrew = '
			INSERT INTO #temp_unionkeys(Tunionkey_Id,Line_Type)
			SELECT tcg.Timecard_Gross_Id, ''D'' AS line_type  
			FROM [CapsPay].Pr_Invoice_Group ig    
			INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
			INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
			INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
			INNER JOIN [Capspay].Tc_Timecard_Day tcd ON Tcd.timecard_header_id = tch.timecard_header_id AND Tcd.is_deleted = 0  
			INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id AND Tcg.timecard_day_id = Tcd.timecard_day_id AND Tcg.is_deleted = 0  
			INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id  
			INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
			INNER JOIN [CapsPay].Ax_Office ofc ON ofc.office_id = ig.Office_Id AND ofc.Is_Deleted = 0'  
	    
	    
			--2.Hour card gross details  [vw_Tc_Timecard_Gross]
			DECLARE @sqlhr NVARCHAR(max)  
			SET @sqlhr = ''  
			  
			SET @sqlhr = '  
			INSERT INTO #temp_unionkeys(Tunionkey_Id,Line_Type)
			SELECT tcg.Timecard_Gross_Id, ''H'' AS line_type  
			FROM [CapsPay].Pr_Invoice_Group ig    
			INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
			INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
			INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
			INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id AND  Tcg.is_deleted = 0 AND Tcg.timecard_day_id IS NULL  
			INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id  
			INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
			INNER JOIN [CapsPay].Ax_Office ofc ON ofc.office_id = ig.Office_Id AND ofc.Is_Deleted = 0'  
	    
	    
			--3.vw_Tc_Expense details  
			DECLARE @sqlexp NVARCHAR(MAX)  
			SET @sqlexp = ''  
			  
			SET @sqlexp = '  
			INSERT INTO #temp_unionkeys(Tunionkey_Id,Line_Type)
			SELECT tcg.Timecard_Expense_Id, ''E'' AS line_type  
			FROM [CapsPay].Pr_Invoice_Group ig    
			INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
			INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
			INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
			INNER JOIN [Capspay].Tc_Expense tcg ON tcg.timecard_header_id = Tch.timecard_header_id AND tcg.is_deleted = 0  
			INNER JOIN [CapsPay].Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id  
			INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
			INNER JOIN [CapsPay].Ax_Office ofc ON ofc.office_id = ig.Office_Id AND ofc.Is_Deleted = 0'  
	    
	    
			--4.vw_Tc_Other_Pay details  
			DECLARE @sqlother NVARCHAR(MAX)  
			SET @sqlother = ''  
			  
			SET @sqlother = ' 
			INSERT INTO #temp_unionkeys(Tunionkey_Id,Line_Type)
			SELECT tcg.Timecard_Other_Pay_Id, ''O'' AS line_type  
			FROM [CapsPay].Pr_Invoice_Group ig    
			INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
			INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
			INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
			INNER JOIN [Capspay].Tc_Other_Pay tcg ON tcg.timecard_header_id = Tch.timecard_header_id AND tcg.is_deleted = 0  
			INNER JOIN [CapsPay].Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id  
			INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
			INNER JOIN [CapsPay].Ax_Office ofc ON ofc.office_id = ig.Office_Id AND ofc.Is_Deleted = 0' 


			--5.client and project table  
			DECLARE @sqlproj NVARCHAR(MAX)  
			SET @sqlproj = ''  
			  
			IF(@P_Project_Id IS NOT NULL OR @P_Client_Id IS NOT NULL)    
			BEGIN    
			SET @sqlproj = '  
			INNER JOIN #tmp_project_id p on p.project_id= pb.project_id     
			INNER JOIN Capspay.Cl_Project proj ON p.project_id = proj.project_id AND proj.Is_Deleted=0    
			INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id AND cl.Is_Deleted=0'      
			END 

			
			--6.unionlocal table
			DECLARE @sqlunLoc_day_hr NVARCHAR(MAX)
			SET @sqlunLoc_day_hr = ''

			IF(@P_Union_Local_Id_From IS NOT NULL)
			BEGIN
			SET @sqlunLoc_day_hr = '
			INNER JOIN #tmp_union_local_id tu ON tu.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
			INNER JOIN CapsPay.Ax_Union_Local un ON tu.union_local_id = un.Union_Local_Id AND un.Is_Deleted = 0'
            END

			
			DECLARE @sqlunLoc_exp_other NVARCHAR(MAX)
			SET @sqlunLoc_exp_other = ''

			IF(@P_Union_Local_Id_From IS NOT NULL)
			BEGIN
			SET @sqlunLoc_exp_other = '
			INNER JOIN #tmp_union_local_id tu ON tu.union_local_id = tch.Union_Local_Id
			INNER JOIN CapsPay.Ax_Union_Local un ON tu.union_local_id = un.union_local_id AND un.Is_Deleted = 0'
            END

			
			--7.contractid table
			DECLARE @sqlcont_day_hr NVARCHAR(MAX)
			SET @sqlcont_day_hr = ''

			IF(@P_Contract_Id_From IS NOT NULL)
			BEGIN
			SET @sqlcont_day_hr = '
			INNER JOIN #tmp_contract_id tc ON tc.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
			INNER JOIN CapsPay.Hg_Contract cont ON tc.contract_id = cont.contract_id AND cont.Is_Deleted = 0'
			END


			DECLARE @sqlcont_exp_other NVARCHAR(MAX)
			SET @sqlcont_exp_other = ''

			IF(@P_Contract_Id_From IS NOT NULL)
			BEGIN
			SET @sqlcont_exp_other = '
			INNER JOIN #tmp_contract_id tc ON tc.contract_id = tch.Contract_Id
			INNER JOIN CapsPay.Hg_Contract cont ON tc.contract_id = cont.contract_id AND cont.Is_Deleted = 0 '
			END

			
			--8.workstate table
			DECLARE @sqlworkstate NVARCHAR(MAX)
			SET @sqlworkstate = ''

			IF (@P_Work_State_from IS NOT NULL)
			BEGIN
			SET @sqlworkstate = '
			INNER JOIN #tmp_work_state_id tws ON tws.work_state_id = tcg.Work_State'
            END

			
			--9.rategroup table
			DECLARE @sqlrategroup NVARCHAR(MAX)
			SET @sqlrategroup = ''
			
			IF (@P_Rate_Group_From IS NOT NULL)
            BEGIN
                
			DROP TABLE IF EXISTS #tmp_rate_group_tch_id
			CREATE TABLE #tmp_rate_group_tch_id
                (
                    timecard_header_id BIGINT PRIMARY KEY
                );

            INSERT INTO #tmp_rate_group_tch_id
            SELECT  DISTINCT tch.Timecard_Header_Id
            FROM #tmp_rate_group_id rg
			JOIN CapsPay.Hg_Union_Contract_Benefit_Group bg ON rg.rate_group_id = bg.Rate_Group
            JOIN CapsPay.Hg_Union_Contract uncont ON uncont.Union_Contract_Id = bg.Union_Contract_Id AND uncont.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Contract_Id = uncont.Contract_Id AND tcg.Union_Local_Id = uncont.Union_Local_Id
												  AND tcg.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted = 0
            WHERE bg.Is_Deleted = 0 AND tch.Timecard_Header_Id IS NOT NULL;

			SET @sqlrategroup = '
			INNER JOIN #tmp_rate_group_tch_id trg ON trg.Timecard_Header_Id = tch.Timecard_Header_Id'
				
			END

			--10.where clause
			SET @where = ''

			SET @where = '
			WHERE ig.Is_Deleted = 0
			AND ig.Eor_Id = '+CONVERT(VARCHAR,@P_Eor_Id)+'
			AND ('+CONVERT(VARCHAR,@P_Invoice_Group_From)+' = -1
                 OR (ig.invoice_group_id >= '+CONVERT(VARCHAR,@P_Invoice_Group_From)+' 
					 AND ig.invoice_group_id <= '+CONVERT(VARCHAR,@P_Invoice_Group_To)+' ))
			AND ('+CONVERT(VARCHAR,@P_Invoice_From)+' = -1
                 OR (inv.Invoice_Num >= '+CONVERT(VARCHAR,@P_Invoice_From)+' 
					 AND inv.Invoice_Num <= '+CONVERT(VARCHAR,@P_Invoice_To)+' ))
            AND ('+CONVERT(VARCHAR,@P_Batch_To)+' = -1
                 OR (pb.Batch_Id >= '+CONVERT(VARCHAR,@P_Batch_To)+' 
				     AND pb.Batch_Id <= '+CONVERT(VARCHAR,@P_Batch_To)+' ))
            AND ('+CONVERT(VARCHAR,@P_Office)+' = -1
			     OR (ofc.Office_Id = '+CONVERT(VARCHAR,@P_Office)+'))
            AND ('''+CONVERT(VARCHAR,@P_Invoice_Date_From)+''' = ''1900-01-01''
                 OR (ig.Pay_Date >= '''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''
				     AND ig.Pay_Date <= '''+CONVERT(VARCHAR,@P_Invoice_Date_To)+''' ))
            AND ('''+CONVERT(VARCHAR,@P_Check_Date_From)+''' = ''1900-01-01''
                 OR (ps.Pay_Date >= '''+CONVERT(VARCHAR,@P_Check_Date_From)+'''
                     AND ps.Pay_Date <= '''+CONVERT(VARCHAR,@P_Check_Date_To)+''' ))
            AND (('+CONVERT(VARCHAR,@P_Show_Adjustment)+' = 0 AND pb.Batch_Type != ''Adjustment'') -- exclude adjustments 
                 OR ('+CONVERT(VARCHAR,@P_Show_Adjustment)+' = 2 AND pb.Batch_Type = ''Adjustment'') -- adjustments only
                 OR (ISNULL('+CONVERT(VARCHAR,@P_Show_Adjustment)+', 1) = 1) -- include (default)
                )
            AND (ig.Is_Sent_To_Accounting = 1
                 OR (('+CONVERT(VARCHAR,@P_Invoice_Group_From)+' ! = -1
                     AND '+CONVERT(VARCHAR,@P_Invoice_Group_From)+' = '+CONVERT(VARCHAR,@P_Invoice_Group_To)+')
				 OR ('+CONVERT(VARCHAR,@P_Invoice_From)+' != -1
                    AND '+CONVERT(VARCHAR,@P_Invoice_From)+' = '+CONVERT(VARCHAR,@P_Invoice_To)+')
                 OR ('+CONVERT(VARCHAR,@P_Batch_To)+' != -1
                    AND '+CONVERT(VARCHAR,@P_Batch_To)+' = '+CONVERT(VARCHAR,@P_Batch_To)+')))'


			DECLARE @where_otherpay NVARCHAR(MAX)
			SET @where_otherpay = ''

			IF (@P_Rate_Group_From IS NULL)
            BEGIN

			SET @where_otherpay = '
			AND pt.is_fringeable = 1'

			END

			DECLARE @where_gross_workdate NVARCHAR(MAX)
			SET @where_gross_workdate = ''

			SET @where_gross_workdate = '
			AND ('''+CONVERT(VARCHAR,@P_Work_Date_From)+''' = ''1900-01-01''
                 OR (tcg.Work_Start_Date >= '''+CONVERT(VARCHAR,@P_Work_Date_From)+'''
                     AND tcg.Work_Start_Date <= '''+CONVERT(VARCHAR,@P_Work_Date_To)+'''))
			OPTION (RECOMPILE)'


			DECLARE @where_exp_workdate NVARCHAR(MAX)
			SET @where_exp_workdate = ''

			SET @where_exp_workdate = '
			AND ('''+CONVERT(VARCHAR,@P_Work_Date_From)+''' = ''1900-01-01''
                 OR (tcg.Expense_Date >= '''+CONVERT(VARCHAR,@P_Work_Date_From)+'''
                     AND tcg.Expense_Date <= '''+CONVERT(VARCHAR,@P_Work_Date_To)+'''))
			OPTION (RECOMPILE)'


			DECLARE @where_other_workdate NVARCHAR(MAX)
			SET @where_other_workdate = ''

			SET @where_other_workdate = '
			AND ('''+CONVERT(VARCHAR,@P_Work_Date_From)+''' = ''1900-01-01''
                 OR (tcg.Other_Pay_Date >= '''+CONVERT(VARCHAR,@P_Work_Date_From)+'''
                     AND tcg.Other_Pay_Date <= '''+CONVERT(VARCHAR,@P_Work_Date_To)+'''))
			OPTION (RECOMPILE)'

		
			SET @sqltext = ''
			SET @sqltext = @sqlcrew +@sqlrategroup +@sqlproj +@sqlunLoc_day_hr +@sqlcont_day_hr +@sqlworkstate +@where +@where_gross_workdate
			EXEC sp_executesql @sqltext

			SET @sqltext = ''
			SET @sqltext = @sqlhr +@sqlrategroup +@sqlproj +@sqlunLoc_day_hr +@sqlcont_day_hr +@sqlworkstate +@where +@where_gross_workdate 
			EXEC sp_executesql @sqltext

			SET @sqltext = ''
			SET @sqltext = @sqlexp +@sqlrategroup +@sqlproj +@sqlunLoc_exp_other +@sqlcont_exp_other +@sqlworkstate +@where +@where_exp_workdate 
			EXEC sp_executesql @sqltext

			SET @sqltext = ''
			SET @sqltext = @sqlother +@sqlrategroup +@sqlproj +@sqlunLoc_exp_other +@sqlcont_exp_other +@sqlworkstate +@where +@where_otherpay +@where_other_workdate
			EXEC sp_executesql @sqltext


			CREATE INDEX ix_tmpe_unionkeys ON #temp_unionkeys(Tunionkey_Id)
			CREATE NONCLUSTERED INDEX ix_tmp_unionkeys_line_type ON #temp_unionkeys(Tunionkey_Id,Line_Type)


		         
		  -- ----------------------------------------------
		  -- INSERT INTO #tmp_gross_lines_details
		  -- ----------------------------------------------

		  --Gross 
            INSERT INTO #tmp_gross_lines_details
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              proj.job_number,
                              cont_type.contract_type,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              eor.corp_name,
                              cl.client_name,
                              proj.proj_name,
                              ig.pay_date,
                              ofc.process_center_name,
                              cl.fein_number,
                              ps.eor_employee_id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              iif(isnull(tcg.pay_type_code, '') = 'FR-VAC', 0.00, isnull(tcg.g_pension_hours, tcg.g_hours)) AS g_hours,
                              iif(tcg.is_pensionable = 1, tcg.g_gross, 0.00) AS g_gross,
                              loc.fed_id,
                              loc.corp_name AS loan_out_corp_name,
                              tcg.work_start_date,
                              tcg.work_end_date,
                              iif(pt.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                              tch.timecard_header_id,
                              iif(tt.timecard_type = 'HRC'
                                  AND tcg.work_end_date != tcg.work_start_date, DATEDIFF( DAY, tcg.work_start_date, tcg.work_end_date )
                                                                                + 1, 0) AS hrc_range_work_days,
                              iif(((tt.timecard_type = 'HRC'
                                    AND tcg.work_end_date = tcg.work_start_date)
                                    OR tt.timecard_type != 'HRC'), tcg.work_start_date, NULL) AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              CONVERT(VARCHAR(100), NULL) AS benefit_group,
                              isnull(tcha.is_negative_adjustment, 0) AS is_negative_adjustment,
                              CONVERT(DATE, NULL) fringe_effective_date,
							  ig.Invoice_Group_Id,
							  ps.Pay_Sheet_Id,
							  ig.Office_Id,
							  --ig.Pay_Date,
							  ig.Eor_Id,
							  ps.Eor_Loan_Out_Corp_Id
                   FROM       #temp_unionkeys ukey
				   INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg ON ukey.Tunionkey_Id = tcg.Timecard_Gross_Id
																	AND tcg.is_deleted = 0
				   INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcg.timecard_day_id = tcd.timecard_day_id
															AND tcd.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
															AND tcg.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                          AND cont.is_deleted = 0
                   INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                           AND un.is_deleted = 0
                   LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN CapsPay.Em_Occupation occ ON occ.occupation_id = ISNULL(tcg.occupation_id, tch.occupation_id)
                                                           AND occ.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  CapsPay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE  ukey.Line_Type = 'D'
						  AND (tcg.is_pensionable = 1
                               OR (pt.is_vacation = 0
                               OR isnull(tcg.pay_type_code, '') = 'FR-VAC'))
                          AND (isnull(tcd.work_status, '') NOT IN ('SICK', 'SICK PAY', 'VACATION')
                                 OR tcg.pay_type NOT IN ('SICK', '383', '201'))
				  OPTION (RECOMPILE)
                              
                   --Gross with timecard day null
                   INSERT INTO #tmp_gross_lines_details
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              proj.job_number,
                              cont_type.contract_type,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              eor.corp_name,
                              cl.client_name,
                              proj.proj_name,
                              ig.pay_date,
                              ofc.process_center_name,
                              cl.fein_number,
                              ps.eor_employee_id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              isnull(tcg.g_pension_hours, tcg.g_hours) AS g_hours,
                              tcg.g_gross,
                              loc.fed_id,
                              loc.corp_name,
                              tcg.work_start_date,
                              tcg.work_end_date,
                              iif(pt.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                              tch.timecard_header_id,
                              iif(tt.timecard_type = 'HRC'
                                  AND tcg.work_end_date != tcg.work_start_date, DATEDIFF( DAY, tcg.work_start_date, tcg.work_end_date )
                                                                                + 1, 0) AS hrc_range_work_days,
                              iif(((tt.timecard_type = 'HRC'
                                    AND tcg.work_end_date = tcg.work_start_date)
                                    OR tt.timecard_type != 'HRC'), tcg.work_start_date, NULL) AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              CONVERT(VARCHAR(100), NULL) AS benefit_group,
                              isnull(tcha.is_negative_adjustment, 0),
                              CONVERT(DATE, NULL) fringe_effective_date,
							  ig.Invoice_Group_Id,
							  ps.Pay_Sheet_Id,
							  ig.Office_Id,
							  --ig.Pay_Date,
							  ig.Eor_Id,
							  ps.Eor_Loan_Out_Corp_Id
                   FROM       #temp_unionkeys ukey
				   INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg ON ukey.Tunionkey_Id = tcg.Timecard_Gross_Id
															   AND tcg.timecard_day_id IS NULL
                                                               AND tcg.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                          AND cont.is_deleted = 0
                   INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                           AND un.is_deleted = 0
                   LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN CapsPay.Em_Occupation occ ON occ.occupation_id = ISNULL(tcg.occupation_id, tch.occupation_id)
                                                           AND occ.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  CapsPay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE ukey.Line_Type = 'H'    
				   OPTION (RECOMPILE)
                              
                   
				   --Expenses
                   INSERT INTO #tmp_gross_lines_details
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              proj.job_number,
                              cont_type.contract_type,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              eor.corp_name,
                              cl.client_name,
                              proj.proj_name,
                              ig.pay_date,
                              ofc.process_center_name,
                              cl.fein_number,
                              ps.eor_employee_id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              tcg.expense_quantity AS g_hours,
                              tcg.expense_amount,
                              loc.fed_id,
                              loc.corp_name,
                              tcg.expense_date,
                              tcg.expense_date,
                              iif(pt.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                              tch.timecard_header_id,
                              0 AS hrc_range_work_days,
                              tcg.expense_date AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              CONVERT(VARCHAR(100), NULL) AS benefit_group,
                              isnull(tcha.is_negative_adjustment, 0),
                              CONVERT(DATE, NULL) fringe_effective_date,
							  ig.Invoice_Group_Id,
							  ps.Pay_Sheet_Id,
							  ig.Office_Id,
							  --ig.Pay_Date,
							  ig.Eor_Id,
							  ps.Eor_Loan_Out_Corp_Id
                   FROM       #temp_unionkeys ukey
				   INNER JOIN CapsPay.vw_tc_expense tcg ON ukey.Tunionkey_Id = tcg.Timecard_Expense_Id 
                                                        AND tcg.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   
                   INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                          AND cont.is_deleted = 0
                   INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                           AND un.is_deleted = 0
                   LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN CapsPay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                           AND occ.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  CapsPay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE  ukey.Line_Type = 'E'
						  AND tcg.is_fringeable = 1
				   OPTION (RECOMPILE)
                              
                    
					--Other Pay
                    INSERT INTO #tmp_gross_lines_details
                    SELECT     inv.invoice_num,
                               pb.batch_id,
                               proj.job_number,
                               cont_type.contract_type,
                               un.union_local_id,
                               un.description,
                               un.union_id,
                               cont.contract_id,
                               cont.contract_name,
                               eor.corp_name,
                               cl.client_name,
                               proj.proj_name,
                               ig.pay_date,
                               ofc.process_center_name,
                               cl.fein_number,
                               ps.eor_employee_id,
                               emp_m.ssn,
                               concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                               sched_occ.schedule_occupation_id,
                               sched_occ.description AS job_desc,
                               tcg.other_pay_quantity AS g_hours,
                               tcg.other_pay_total_gross,
                               loc.fed_id,
                               loc.corp_name,
                               tcg.other_pay_date,
                               tcg.other_pay_date,
                               iif(pt.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                               tch.timecard_header_id,
                               0 AS hrc_range_work_days,
                               tcg.other_pay_date AS non_range_work_days,
                               pt.is_fringeable,
                               0 is_union_ded,
                               CONVERT(VARCHAR(100), NULL) AS rate_group,
                               CONVERT(VARCHAR(100), NULL) AS benefit_group,
                               isnull(tcha.is_negative_adjustment, 0),
                               CONVERT(DATE, NULL) fringe_effective_date,
							  ig.Invoice_Group_Id,
							  ps.Pay_Sheet_Id,
							  ig.Office_Id,
							  --ig.Pay_Date,
							  ig.Eor_Id,
							  ps.Eor_Loan_Out_Corp_Id
                    FROM       #temp_unionkeys ukey
					INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON ukey.Tunionkey_Id = tcg.Timecard_Other_Pay_Id  
                                                           AND tcg.is_deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                 AND tch.is_deleted = 0
                    INNER JOIN CapsPay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                      AND pb.is_deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                              AND ig.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                       AND cl.is_deleted = 0
                    INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                           AND cont.is_deleted = 0
                    INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                            AND un.is_deleted = 0
                    LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                     AND cont_type.is_deleted = 0
                    INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                     AND eor.is_deleted = 0
                    INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                        AND ofc.is_deleted = 0
                    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                          AND ps.is_deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                              AND emp.is_deleted = 0
                    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                       AND emp_m.is_deleted = 0
                    INNER JOIN CapsPay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                            AND occ.is_deleted = 0
                    INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                           AND sched_occ.is_deleted = 0
                    INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                            AND sched.is_deleted = 0
                    LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                   AND loc.is_deleted = 0
                    INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                         AND pt.is_deleted = 0
                    LEFT JOIN  CapsPay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                              AND tt.is_deleted = 0
                    LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                             AND tcha.is_deleted = 0
                    WHERE  ukey.Line_Type = 'O'
					OPTION (RECOMPILE)
                               
                               
        
	  
											
		IF NOT EXISTS(SELECT 1 FROM #tmp_gross_lines_details)
		BEGIN

		SELECT * FROM #tmp_results
		RETURN
		END 
		ELSE 

		INSERT INTO #tmp_gross_lines
            SELECT *,
                   row_number()
                     OVER (
                       ORDER BY timecard_header_id ) AS row_num
            FROM   #tmp_gross_lines_details

      CREATE INDEX Ix_#tmp_gross_lines
        ON #tmp_gross_lines ( row_num, timecard_header_id, work_start_date, contract_id, union_local_id );

      CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines ( timecard_header_id );

      SELECT     tcg.invoice_num,
                 tcg.batch_id,
                 un_cont.union_contract_id,
                 un_cont.contract_id,
                 un_cont.union_local_id,
                 MAX(rg.effective_date) AS max_effective_date
      INTO       #tmp_rownum_unc_max_effective_rg
      FROM       #tmp_gross_lines tcg
      INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.contract_id = tcg.contract_id
                                                      AND un_cont.union_local_id = tcg.union_local_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN CapsPay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = un_cont.union_contract_id
                                                               AND rg.is_deleted = 0
      INNER JOIN CapsPay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                                AND bg.is_deleted = 0
      WHERE      tcg.work_start_date >= rg.effective_date
      GROUP      BY
        tcg.invoice_num,
        tcg.batch_id,
        un_cont.union_contract_id,
        un_cont.contract_id,
        un_cont.union_local_id;

      CREATE INDEX Ix_#tmp_rownum_unc_max_effective_rg
        ON #tmp_rownum_unc_max_effective_rg ( invoice_num, union_contract_id, max_effective_date );
		
      --rate group and benefit group mapping
      UPDATE Tcg
      SET    tcg.rate_group = rg.rate_group,
             tcg.benefit_group = bg.benefit_group
      FROM   #tmp_gross_lines tcg
             INNER JOIN #tmp_rownum_unc_max_effective_rg max_effective_date_rg ON max_effective_date_rg.invoice_num = tcg.invoice_num
                                                                                  AND max_effective_date_rg.batch_id = tcg.batch_id
             INNER JOIN CapsPay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = max_effective_date_rg.union_contract_id
                                                                      AND tcg.contract_id = max_effective_date_rg.contract_id
                                                                      AND tcg.union_local_id = max_effective_date_rg.union_local_id
                                                                      AND rg.is_deleted = 0
             INNER JOIN CapsPay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                                       AND bg.is_deleted = 0
      WHERE  max_effective_date_rg.max_effective_date = rg.effective_date;

      --Fringe Effective Date Mapping
      SELECT     tcg.row_num,
                 tcg.contract_id,
                 tcg.union_local_id,
                 MAX(COALESCE(frld.effective_date, tcg.work_start_date, CONVERT(DATE, GETDATE()))) AS Effective_Date
      INTO       #tmp_fringe_effective_date
      FROM       #tmp_gross_lines tcg
      INNER JOIN CapsPay.Tc_Fringe tcf ON tcf.timecard_header_id = tcg.timecard_header_id
                                          AND tcf.is_deleted = 0
      INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.contract_id = tcg.contract_id
                                                      AND un_cont.union_local_id = tcg.union_local_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                AND tcd.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
                                              AND sched.union_contract_id = un_cont.union_contract_id
      INNER JOIN CapsPay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                       AND frld.is_deleted = 0
      WHERE      tcg.work_start_date >= frld.effective_date
      GROUP      BY
        tcg.row_num,
        tcg.contract_id,
        tcg.union_local_id;
				
      UPDATE #tmp_gross_lines
      SET    fringe_effective_date = tcgf.effective_date
      FROM   #tmp_gross_lines tcg
             INNER JOIN #tmp_fringe_effective_date tcgf ON tcgf.row_num = tcg.row_num
                                                           AND tcgf.contract_id = tcg.contract_id
                                                           AND tcgf.union_local_id = tcg.union_local_id;

      --tch keys	 
      SELECT DISTINCT
             timecard_header_id,
			 pay_sheet_id,
			 invoice_group_id,
			 batch_id,
			 Eor_Loan_Out_Corp_Id,
			 office_id,
			 eor_id,
			 pay_date,
			 invoice_num,
			 eor_employee_id
      INTO   #tmp_tch_keys
      FROM   #tmp_gross_lines;

      CREATE INDEX Ix_#tmp_tch_keys_timecard_header_id
        ON #tmp_tch_keys ( timecard_header_id );

      CREATE INDEX Ix_#tmp_gross_lines_invoice_num
        ON #tmp_gross_lines ( invoice_num )
        INCLUDE ( batch_id );
				
        
		DROP TABLE IF EXISTS #temp_batches
		CREATE TABLE #temp_batches
		(
		invoice_num BIGINT,
		batch_id BIGINT
		)

		INSERT INTO #temp_batches
		(
		    invoice_num,
		    batch_id
		)
		SELECT DISTINCT invoice_num, batch_id
		FROM #tmp_gross_lines
		
		SELECT invoice_num,
        STRING_AGG(batch_id, ',') WITHIN GROUP(ORDER BY batch_id) AS batch_id
		INTO   #tmp_inv_batches
		FROM #temp_batches 
		GROUP BY invoice_num;

      SELECT     tcf.tc_fringe_id,
                 un_cont.union_contract_id,
                 MAX(rg.effective_date) AS max_effective_date
      INTO       #tmp_max_union_effective_date
      FROM       #tmp_tch_keys tchk
      INNER JOIN CapsPay.Tc_Fringe tcf ON tcf.timecard_header_id = tchk.timecard_header_id
                                          AND tcf.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                AND tcd.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN CapsPay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = un_cont.union_contract_id
                                                               AND rg.is_deleted = 0
      WHERE      tcd.g_date >= rg.effective_date
      GROUP      BY
        tcf.tc_fringe_id,
        un_cont.union_contract_id;

      CREATE INDEX Ix_#tmp_max_union_effective_date
        ON #tmp_max_union_effective_date ( tc_fringe_id, union_contract_id, max_effective_date );

				
      SELECT     tcf.timecard_header_id,
                 tcd.timecard_day_id,
                 MAX(COALESCE(frld.effective_date, tcd.g_date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
      INTO       #tmp_max_fringe_effective_date
      FROM       #tmp_tch_keys tchk
      INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                          AND tcf.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                AND tcd.is_deleted = 0
      INNER JOIN CapsPay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
      WHERE      tcd.g_date >= frld.effective_date
      GROUP      BY
        tcf.timecard_header_id,
        tcd.timecard_day_id;

				
      CREATE INDEX Ix_#tmp_max_fringe_effective_date
        ON #tmp_max_fringe_effective_date ( timecard_header_id, timecard_day_id );
		DROP TABLE IF EXISTS #tmp_fringe_pension_hours_details
      SELECT     CASE
                   WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                     tchk.invoice_num
                   ELSE
                     NULL
                 END AS invoice_num,
                 CASE
                   WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                     invb.batch_id
                   ELSE
                     NULL
                 END AS batch_id,
                 CONVERT(INT, NULL) AS union_local_id,
                 CONVERT(INT, NULL) AS contract_id,
                 tchk.eor_employee_id,
                 tcf.schedule_occupation_id AS Schedule_Occupation_Id,
                 iif((frl.is_incl_vacation = 1
                      AND frl.is_incl_holiday = 0
                      AND frl.is_incl_gross = 0), 1, 0) AS is_dga,
                 iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', tcf.fringe_quantity, NULL) AS pension_hours,
                 CONVERT(VARCHAR(20),null) AS rate_group,
                 CONVERT(VARCHAR(20),null)  AS benefit_group,
                 isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 max_fringe_effective_date.fringe_effective_date AS fringe_effective_date,
                 frl.fr_fringe_line_id,
				 max_rg.Union_Contract_Id,
				 max_rg.max_effective_date
      INTO       #tmp_fringe_pension_hours_details
      FROM       #tmp_tch_keys tchk
      --INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tchk.timecard_header_id
      --                                             AND tch.is_deleted = 0
      --INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
      --                                  AND pb.is_deleted = 0
      --INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
      --                                     AND inv.is_deleted = 0
      --INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
      --                                          AND ig.is_deleted = 0
      --INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
      --                                          AND tcd.is_deleted = 0
      INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                          --AND tcf.timecard_day_id = tcd.timecard_day_id
                                          AND tcf.is_deleted = 0
      INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
                                               --AND frl.is_deleted = 0
      INNER JOIN CapsPay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                   AND fr_type.is_deleted = 0
      LEFT JOIN  CapsPay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                          AND lkp.lookup_name = 'RATE_TYPE'
                                          AND lkp.is_deleted = 0
      --INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
      --                                      AND ps.is_deleted = 0
      --INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcf.Schedule_Occupation_Id --ISNULL(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
      --                                                       AND sched_occ.is_deleted = 0
      --INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
      --                                        AND sched.is_deleted = 0
      --INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
      --                                                AND un_cont.is_deleted = 0
      --INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
      --                                       AND cont.is_deleted = 0
      --INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
      --                                        AND un.is_deleted = 0
      LEFT JOIN  #tmp_max_union_effective_date max_rg ON max_rg.tc_fringe_id = tcf.tc_fringe_id
      --LEFT JOIN  CapsPay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = max_rg.union_contract_id
      --                                                         AND rg.is_deleted = 0
      --                                                         AND rg.effective_date = max_rg.max_effective_date
      --LEFT JOIN  CapsPay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
      --                                          AND bg.is_deleted = 0
      LEFT JOIN  #tmp_inv_batches invb ON invb.invoice_num = tchk.invoice_num
      LEFT JOIN  #tmp_max_fringe_effective_date AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tcf.timecard_header_id
                                                                                AND max_fringe_effective_date.timecard_day_id = tcf.timecard_day_id
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tchk.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      (frl.is_pay_to_employee = 0
                   OR (fr_type.fringe_type = 'LEGEDUC'
                       AND frl.is_pay_to_employee = 1))
                 AND (fr_type.is_holiday = 0
                      AND fr_type.is_vacation = 0)

				

	  UPDATE fphd SET fphd.rate_group=rg.Rate_Group,fphd.benefit_group=bg.Benefit_Group,fphd.union_local_id=un.Union_Local_Id,
	  fphd.contract_id=cont.Contract_Id
	  from #tmp_fringe_pension_hours_details fphd
	  INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = fphd.Schedule_Occupation_Id --ISNULL(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                          AND sched_occ.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                             AND cont.is_deleted = 0
      INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                              AND un.is_deleted = 0
      --LEFT JOIN  #tmp_max_union_effective_date max_rg ON max_rg.tc_fringe_id = tcf.tc_fringe_id
      LEFT JOIN  CapsPay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = fphd.Union_Contract_Id
                                                               AND rg.is_deleted = 0
                                                               AND rg.effective_date = fphd.max_effective_date
      LEFT JOIN  CapsPay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                                AND bg.is_deleted = 0


				
      SELECT     invoice_num,
                 batch_id,
                 union_local_id,
                 contract_id,
                 eor_employee_id,
                 Schedule_Occupation_Id,
                 is_dga,
                 SUM(ISNULL(pension_hours,0)) AS pension_hours,
                 rate_group,
                 benefit_group,
                 Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 fringe_effective_date,
                 fr_fringe_line_id
      INTO       #tmp_fringe_pension_hours
      FROM       #tmp_fringe_pension_hours_details
      GROUP      BY
        invoice_num,
                 batch_id,
                 union_local_id,
                 contract_id,
                 eor_employee_id,
                 Schedule_Occupation_Id,
                 is_dga,
                 rate_group,
                 benefit_group,
                 Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 fringe_effective_date,
                 fr_fringe_line_id
      ---------------------------------------------------------------------------------------
	

      CREATE TABLE #tmp_work_dates
        (
           rownum                 INT IDENTITY PRIMARY KEY,
           aggregate_by           VARCHAR(250),
           eor_employee_id        BIGINT,
           schedule_occupation_id BIGINT,
           min_work_date          DATE,
           max_work_date          DATE,
           fringe_effective_date  DATE
        );

      INSERT INTO #tmp_work_dates
      SELECT DISTINCT
             CASE @P_Aggregate_By
               WHEN 'Invoice' THEN
                 CONVERT(VARCHAR(255), invoice_num)
               WHEN 'Project' THEN
                 proj_name
               WHEN 'Rate Group' THEN
                 isnull(rate_group, '')
               WHEN 'Employee' THEN
                 CONVERT(VARCHAR(255), invoice_num)
               ELSE
                 CONVERT(VARCHAR(255), invoice_num)
             END AS aggregate_by,
             eor_employee_id,
             schedule_occupation_id,
             work_start_date AS min_work_date,
             work_end_date AS max_work_date,
             fringe_effective_date
      FROM   #tmp_gross_lines;
	  				
      CREATE TABLE #generic_gross_dates_stuff
        (
           aggregate_by           VARCHAR(300),
           eor_employee_id        BIGINT,
           schedule_occupation_id INT,
           fringe_effective_date  DATE,
           work_start_date        DATE,
           work_end_date          DATE,
           dt                     INT,
           dm                     INT,
           dy                     INT
        );


     DROP TABLE IF EXISTS #temp_numbers
     CREATE TABLE #temp_numbers ( [n] INT )
     
     INSERT INTO #temp_numbers ([n])
     VALUES
     ( 0 ), ( 1 ), ( 2 ), ( 3 ), ( 4 ), ( 5 ), ( 6 ), ( 7 ), ( 8 ), ( 9 ), ( 10 ), ( 11 ), ( 12 ), ( 13 ), ( 14 ), ( 15 ), ( 16 ), ( 17 ), ( 18 ), ( 19 ), ( 20 ), 
     ( 21 ), ( 22 ), ( 23 ), ( 24 ), ( 25 ), ( 26 ), ( 27 ), ( 28 ), ( 29 ), ( 30 ), ( 31 ), ( 32 ), ( 33 ), ( 34 ), ( 35 ), ( 36 ), ( 37 ), ( 38 ), ( 39 ), ( 40 ), 
     ( 41 ), ( 42 ), ( 43 ), ( 44 ), ( 45 ), ( 46 ), ( 47 ), ( 48 ), ( 49 ), ( 50 ), ( 51 ), ( 52 ), ( 53 ), ( 54 ), ( 55 ), ( 56 ), ( 57 ), ( 58 ), ( 59 ), ( 60 ), 
     ( 61 ), ( 62 ), ( 63 ), ( 64 ), ( 65 ), ( 66 ), ( 67 ), ( 68 ), ( 69 ), ( 70 ), ( 71 ), ( 72 ), ( 73 ), ( 74 ), ( 75 ), ( 76 ), ( 77 ), ( 78 ), ( 79 ), ( 80 ), 
     ( 81 ), ( 82 ), ( 83 ), ( 84 ), ( 85 ), ( 86 ), ( 87 ), ( 88 ), ( 89 ), ( 90 ), ( 91 ), ( 92 ), ( 93 ), ( 94 ), ( 95 ), ( 96 ), ( 97 ), ( 98 ), ( 99 ), ( 100 ), 
     ( 101 ), ( 102 ), ( 103 ), ( 104 ), ( 105 ), ( 106 ), ( 107 ), ( 108 ), ( 109 ), ( 110 ), ( 111 ), ( 112 ), ( 113 ), ( 114 ), ( 115 ), ( 116 ), ( 117 ), ( 118 ), 
     ( 119 ), ( 120 ), ( 121 ), ( 122 ), ( 123 ), ( 124 ), ( 125 ), ( 126 ), ( 127 ), ( 128 ), ( 129 ), ( 130 ), ( 131 ), ( 132 ), ( 133 ), ( 134 ), ( 135 ), ( 136 ), 
     ( 137 ), ( 138 ), ( 139 ), ( 140 ), ( 141 ), ( 142 ), ( 143 ), ( 144 ), ( 145 ), ( 146 ), ( 147 ), ( 148 ), ( 149 ), ( 150 ), ( 151 ), ( 152 ), ( 153 ), ( 154 ), 
     ( 155 ), ( 156 ), ( 157 ), ( 158 ), ( 159 ), ( 160 ), ( 161 ), ( 162 ), ( 163 ), ( 164 ), ( 165 ), ( 166 ), ( 167 ), ( 168 ), ( 169 ), ( 170 ), ( 171 ), ( 172 ), 
     ( 173 ), ( 174 ), ( 175 ), ( 176 ), ( 177 ), ( 178 ), ( 179 ), ( 180 ), ( 181 ), ( 182 ), ( 183 ), ( 184 ), ( 185 ), ( 186 ), ( 187 ), ( 188 ), ( 189 ), ( 190 ), 
     ( 191 ), ( 192 ), ( 193 ), ( 194 ), ( 195 ), ( 196 ), ( 197 ), ( 198 ), ( 199 ), ( 200 ), ( 201 ), ( 202 ), ( 203 ), ( 204 ), ( 205 ), ( 206 ), ( 207 ), ( 208 ), 
     ( 209 ), ( 210 ), ( 211 ), ( 212 ), ( 213 ), ( 214 ), ( 215 ), ( 216 ), ( 217 ), ( 218 ), ( 219 ), ( 220 ), ( 221 ), ( 222 ), ( 223 ), ( 224 ), ( 225 ), ( 226 ), 
     ( 227 ), ( 228 ), ( 229 ), ( 230 ), ( 231 ), ( 232 ), ( 233 ), ( 234 ), ( 235 ), ( 236 ), ( 237 ), ( 238 ), ( 239 ), ( 240 ), ( 241 ), ( 242 ), ( 243 ), ( 244 ), 
     ( 245 ), ( 246 ), ( 247 ), ( 248 ), ( 249 ), ( 250 ), ( 251 ), ( 252 ), ( 253 ), ( 254 ), ( 255 ), ( 256 ), ( 257 ), ( 258 ), ( 259 ), ( 260 ), ( 261 ), ( 262 ), 
     ( 263 ), ( 264 ), ( 265 ), ( 266 ), ( 267 ), ( 268 ), ( 269 ), ( 270 ), ( 271 ), ( 272 ), ( 273 ), ( 274 ), ( 275 ), ( 276 ), ( 277 ), ( 278 ), ( 279 ), ( 280 ), 
     ( 281 ), ( 282 ), ( 283 ), ( 284 ), ( 285 ), ( 286 ), ( 287 ), ( 288 ), ( 289 ), ( 290 ), ( 291 ), ( 292 ), ( 293 ), ( 294 ), ( 295 ), ( 296 ), ( 297 ), ( 298 ), 
     ( 299 ), ( 300 ), ( 301 ), ( 302 ), ( 303 ), ( 304 ), ( 305 ), ( 306 ), ( 307 ), ( 308 ), ( 309 ), ( 310 ), ( 311 ), ( 312 ), ( 313 ), ( 314 ), ( 315 ), ( 316 ), 
     ( 317 ), ( 318 ), ( 319 ), ( 320 ), ( 321 ), ( 322 ), ( 323 ), ( 324 ), ( 325 ), ( 326 ), ( 327 ), ( 328 ), ( 329 ), ( 330 ), ( 331 ), ( 332 ), ( 333 ), ( 334 ), 
     ( 335 ), ( 336 ), ( 337 ), ( 338 ), ( 339 ), ( 340 ), ( 341 ), ( 342 ), ( 343 ), ( 344 ), ( 345 ), ( 346 ), ( 347 ), ( 348 ), ( 349 ), ( 350 ), ( 351 ), ( 352 ), 
     ( 353 ), ( 354 ), ( 355 ), ( 356 ), ( 357 ), ( 358 ), ( 359 ), ( 360 ), ( 361 ), ( 362 ), ( 363 ), ( 364 ), ( 365 )

	INSERT INTO #generic_gross_dates_stuff
	SELECT DISTINCT
	       w.aggregate_by,
	       w.eor_employee_id,
	       w.schedule_occupation_id,
	       w.fringe_effective_date,
	       DATEADD(DAY, t.n, w.min_work_date),
	       DATEADD(DAY, t.n, w.max_work_date),
	       DATENAME(DAY, DATEADD(DAY, t.n, w.min_work_date)) AS dt,
	       MONTH(DATEADD(DAY, t.n, w.min_work_date)) AS dm,
	       YEAR(DATEADD(DAY, t.n, w.min_work_date)) AS dy
	FROM #tmp_work_dates w
	JOIN #temp_numbers t ON t.n <= DATEDIFF(DAY, w.min_work_date, w.max_work_date)
	ORDER BY aggregate_by, eor_employee_id, schedule_occupation_id, fringe_effective_date, dy, dm,dt
                  
						
      SELECT DISTINCT  
             *  
      INTO   #generic_dates_stuff  
      FROM   #generic_gross_dates_stuff;  
  
      CREATE INDEX Ix_#generic_dates_stuff  
        ON #generic_dates_stuff ( aggregate_by, eor_employee_id, schedule_occupation_id, fringe_effective_date, dy, dm )  
        INCLUDE ( dt );  
  
      SELECT DISTINCT  
             t2.aggregate_by,  
             t2.eor_employee_id,  
             t2.schedule_occupation_id,  
             t2.fringe_effective_date,  
             dense_rank()  
               OVER (  
                 ORDER BY dy, dm ) AS rk,  
             dy,  
             concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)  
                                         FROM   #generic_dates_stuff AS t1  
                                         WHERE  t1.aggregate_by = t2.aggregate_by  
                                                AND t1.eor_employee_id = t2.eor_employee_id  
                                                AND t1.schedule_occupation_id = t2.schedule_occupation_id  
                                                AND isnull(t1.fringe_effective_date, '') = isnull(t2.fringe_effective_date, '')  
                                                AND t1.dm = t2.dm  
                                                AND t1.dy = t2.dy  
                                         GROUP  BY  
                                          dt  
                                         ORDER  BY  
                                          CONVERT(INT, dt)  
                                         FOR XML PATH('')), 1, 1, '')) AS returnval  
      INTO   #generic_dates_stuff2  
      FROM   #generic_dates_stuff AS t2;  
  
      CREATE INDEX Ix_#generic_dates_stuff2  
        ON #generic_dates_stuff2 ( aggregate_by, eor_employee_id, schedule_occupation_id, fringe_effective_date, dy )  
        INCLUDE ( returnval );  
  
      SELECT DISTINCT  
             t2.aggregate_by,  
             t2.eor_employee_id,  
             t2.schedule_occupation_id,  
             t2.fringe_effective_date,  
             dense_rank()  
               OVER (  
                 ORDER BY dy ) AS rk,  
             concat(STUFF((SELECT concat(',', t1.returnval)  
                           FROM   #generic_dates_stuff2 t1  
                           WHERE  t1.aggregate_by = t2.aggregate_by  
                                  AND t1.eor_employee_id = t2.eor_employee_id  
                                  AND t1.schedule_occupation_id = t2.schedule_occupation_id  
                                  AND isnull(t1.fringe_effective_date, '') = isnull(t2.fringe_effective_date, '')  
                                  AND t1.dy = t2.dy  
                           ORDER  BY  
                            rk  
                           FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval  
      INTO   #generic_dates_stuff3  
      FROM   #generic_dates_stuff2 t2;  
  
      CREATE INDEX Ix_#generic_dates_stuff3  
        ON #generic_dates_stuff3 ( aggregate_by, eor_employee_id, schedule_occupation_id, fringe_effective_date )  
        INCLUDE ( returnval );  
  
      SELECT DISTINCT  
             t2.aggregate_by,  
             t2.eor_employee_id,  
             t2.schedule_occupation_id,  
         t2.fringe_effective_date,  
             STUFF((SELECT concat(',', t1.returnval)  
                    FROM   #generic_dates_stuff3 t1  
                    WHERE  t1.aggregate_by = t2.aggregate_by  
                           AND t1.eor_employee_id = t2.eor_employee_id  
                           AND t1.schedule_occupation_id = t2.schedule_occupation_id  
                           AND isnull(t1.fringe_effective_date, '') = isnull(t2.fringe_effective_date, '')  
                    ORDER  BY  
                     rk  
                    FOR XML PATH('')), 1, 1, '') AS returnval  
      INTO   #generic_dates_stuff4  
      FROM   #generic_dates_stuff3 t2;  
  
      CREATE INDEX Ix_#generic_dates_stuff4  
        ON #generic_dates_stuff4 ( aggregate_by, eor_employee_id, schedule_occupation_id, fringe_effective_date )  
        INCLUDE ( returnval );  

				
      ---------------------------------------------------------------------------------------


CREATE TABLE #tmp_ded(
timecard_header_id INT,
invoice_num INT,
batch_id INT,
eor_employee_id INT,
schedule_occupation_id INT,
union_dues DECIMAL(18,2),
[401k] decimal(18,2),
iap_amount decimal(18,2),
is_negative_adjustment int,
is_dga int,
fringe_effective_date datetime,
leg_edu decimal(18,2),
contractid int,
unionid int)



SELECT     tcf.timecard_header_id,
                                     isnull(un_cont.contract_id, tcg.contract_id) AS contract_id,
                                     isnull(un_cont.union_local_id, tcg.union_local_id) AS union_local_id,
                                     MAX(COALESCE(frld.effective_date, tcg.Work_Start_Date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date into #sql_2
                          FROM       #tmp_tch_keys tchk
                          INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                              AND tcf.is_deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcf.timecard_day_id
						  AND tcf.Timecard_Header_Id=tcg.Timecard_Header_Id
                                                                    AND tcg.is_deleted = 0
                          INNER JOIN CapsPay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                                           AND frld.is_deleted = 0
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = ISNULL(tcf.schedule_occupation_id, tcg.schedule_occupation_id)
                                                                                 AND sched_occ.is_deleted = 0
                          --INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tchk.timecard_header_id
                          --                                            AND tcd.timecard_day_id = tcg.timecard_day_id
                          --                                            AND tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                          LEFT JOIN  CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                  AND sched.is_deleted = 0
                          LEFT JOIN  CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                          AND tcg.contract_id = un_cont.contract_id
                                                                          AND tcg.union_local_id = un_cont.union_local_id
                                                                          AND un_cont.is_deleted = 0
                          WHERE      tcg.Work_Start_Date >= frld.effective_date
                          GROUP      BY
                           tcf.timecard_header_id,
                           isnull(un_cont.contract_id, tcg.contract_id),
                           isnull(un_cont.union_local_id, tcg.union_local_id)


	SELECT     tcf.timecard_header_id,
                                    un_cont.contract_id,
                                    un_cont.union_local_id,
                                    tcg.timecard_day_id,
                                    MAX(COALESCE(frld.effective_date, tcg.Work_Start_Date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date into #sql_3
                         FROM       #tmp_tch_keys tchk
                         INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                             AND tcf.is_deleted = 0
                         --INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                         --                                          AND tcd.is_deleted = 0
                         INNER JOIN CapsPay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                                          AND frld.is_deleted = 0
                         INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcf.Schedule_Occupation_Id--ISNULL(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                                AND sched_occ.is_deleted = 0
                         INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                 AND sched.is_deleted = 0
                         INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                         AND un_cont.is_deleted = 0
                         INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.contract_id = un_cont.contract_id
                                                                     AND tcg.union_local_id = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                                                                     AND tcg.timecard_header_id = tchk.timecard_header_id
                                                                     --AND tcd.timecard_day_id = tcg.timecard_day_id
                         WHERE      tcg.Work_Start_Date >= frld.effective_date
                         GROUP      BY
                          tcf.timecard_header_id,
                          un_cont.contract_id,
                          un_cont.union_local_id,
                          tcg.timecard_day_id

						  	      
	  DROP TABLE IF EXISTS #max_tcg_sched_occ;
	  SELECT tcg.timecard_header_id,
                                 tcg.contract_id,
                                 tcg.union_local_id,
                                 MAX(tcg.schedule_occupation_id) AS Schedule_Occupation_Id
								 INTO #max_tcg_sched_occ
                          FROM   #tmp_tch_keys tchk
                          JOIN   CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tchk.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                          --JOIN   CapsPay.Hg_Contract cont ON cont.contract_id = tcg.contract_id
                          --                                   AND cont.is_deleted = 0
                          --JOIN   CapsPay.Ax_Union_Local un ON un.union_local_id = tcg.union_local_id
                          --                                    AND un.is_deleted = 0
                          GROUP  BY
                           tcg.timecard_header_id,
                           tcg.contract_id,
                           tcg.union_local_id--) max_tcg_sched_occ

						  	
	 --fringes and deductions
;with temp_fringe_deduction as( 
             SELECT     tchk.timecard_header_id,
                        tchk.invoice_num,
                        tchk.batch_id,
                        tchk.eor_employee_id,
                        tcf.schedule_occupation_id as Schedule_Occupation_Id,
                        0.00 AS union_dues,
                        iif(fr_type.is_401k = 1, tcf.fringe_amount, 0.00) AS [401k],
                        iif(fr_type.fringe_sub_type LIKE '%IAP%', tcf.fringe_amount, 0.00) AS iap_amount,
                        isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                        iif((frl.is_incl_vacation = 1
                             AND frl.is_incl_holiday = 0
                             AND frl.is_incl_gross = 0), 1, 0) AS is_dga,
                        max_fringe_effective_date.fringe_effective_date,
                        0 AS leg_edu,
                        ucon.contract_id AS contractId,
                        ucon.union_local_id AS unionId
             FROM       #tmp_tch_keys tchk
			 --INNER JOIN CapsPay.Tc_Timecard_Header tch ON tchk.timecard_header_id = tch.timecard_header_id
    --                                          AND tch.is_deleted = 0
			 --INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
    --                                                      AND pb.is_deleted = 0
			 --INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
    --                                           AND inv.is_deleted = 0
             INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                 AND tcf.is_deleted = 0
             INNER JOIN CapsPay.Hg_Schedule_Occupation scdocc ON scdocc.schedule_occupation_id = tcf.schedule_occupation_id
                                                                 AND scdocc.is_deleted = 0
             INNER JOIN CapsPay.Hg_Schedule sch ON sch.schedule_id = scdocc.schedule_id
             INNER JOIN CapsPay.Hg_Union_Contract ucon ON ucon.union_contract_id = sch.union_contract_id
             INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                      --AND frl.is_deleted = 0
             INNER JOIN CapsPay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                          AND fr_type.is_deleted = 0
             LEFT JOIN  CapsPay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                                 AND lkp.lookup_name = 'RATE_TYPE'
                                                 AND lkp.is_deleted = 0
             --INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
             --                                      AND ps.is_deleted = 0
             --INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
             --                                          AND tcd.is_deleted = 0
             LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tchk.timecard_header_id
                                                                      AND tcha.is_deleted = 0
             LEFT JOIN  #sql_3 AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tcf.timecard_header_id
                                                                               AND max_fringe_effective_date.contract_id = ucon.contract_id
                                                                               AND max_fringe_effective_date.union_local_id = ucon.union_local_id
                                                                               AND max_fringe_effective_date.timecard_day_id = tcf.timecard_day_id
             WHERE      (frl.is_pay_to_employee = 0
                          OR (fr_type.fringe_type = 'LEGEDUC'
                              AND frl.is_pay_to_employee = 1))
                        AND (fr_type.is_holiday = 0
                             AND fr_type.is_vacation = 0)
              UNION ALL
              --deductions
              SELECT     tchk.timecard_header_id,
                         tchk.invoice_num,
                         tchk.batch_id,
                         tchk.eor_employee_id,
                         sched_occ.schedule_occupation_id,
                         iif(((UPPER(ded_class.description) LIKE '%UNION DUES%'
                                OR ded_type.description LIKE '%UNION DUES%')
                              AND isnull(ded_type.deduction_type, '') NOT LIKE '%LEGEDUC%'), isnull(tc_ded.amount, 0.00), 0.00) AS union_dues,
                         iif((UPPER(ded_class.description) LIKE '%401K%'
                               OR ded_type.description LIKE '%401k%'), isnull(tc_ded.amount, 0.00), 0.00) AS [401k],
                         0.00 AS iap_amount,
                         isnull(tcha.is_negative_adjustment, 0),
                         0 AS is_dga,
                         max_fringe_effective_date.fringe_effective_date,
                         iif(isnull(ded_type.deduction_type, '') LIKE '%LEGEDUC%', isnull(tc_ded.amount, 0.00), 0.00) AS leg_edu,
                         isnull(ucon.contract_id, max_tcg_sched_occ.contract_id) AS contractId,
                         isnull(ucon.union_local_id, max_tcg_sched_occ.union_local_id) AS unionId
              FROM       #tmp_tch_keys tchk
              --INNER JOIN CapsPay.Tc_Timecard_Header tch ON tchk.timecard_header_id = tch.timecard_header_id
              --                                             AND tch.is_deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON tchk.timecard_header_id = tc_ded.timecard_header_id
                                                                 AND tc_ded.is_deleted = 0
                                                                 AND tc_ded.is_not_taken = 0
                                                                 AND (tc_ded.union_contract_deduction_id IS NOT NULL
                                                                       OR tc_ded.eor_employee_deduction_id IS NOT NULL
                                                                       OR tc_ded.is_one_time_deduction = 1)
              LEFT JOIN  CapsPay.Hg_Union_Contract_Deduction uconded ON uconded.union_contract_deduction_id = tc_ded.union_contract_deduction_id
                                                                        AND uconded.is_deleted = 0
              LEFT JOIN  CapsPay.Hg_Union_Contract ucon ON ucon.union_contract_id = uconded.union_contract_id
                                                           AND ucon.is_deleted = 0
              INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
              INNER JOIN CapsPay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
              INNER JOIN #max_tcg_sched_occ max_tcg_sched_occ ON max_tcg_sched_occ.timecard_header_id = tc_ded.timecard_header_id
                                                                   AND max_tcg_sched_occ.contract_id = isnull(ucon.contract_id, max_tcg_sched_occ.contract_id)
                                                                   AND max_tcg_sched_occ.union_local_id = isnull(ucon.union_local_id, max_tcg_sched_occ.union_local_id)
              LEFT JOIN  CapsPay.Hg_Schedule_Occupation sched_occ ON max_tcg_sched_occ.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              LEFT JOIN  CapsPay.Hg_Schedule sched ON sched.union_contract_id = ucon.union_contract_id
                                                      AND sched_occ.schedule_id = sched.schedule_id
                                                      AND sched.is_deleted = 0
              --INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
              --                                  AND pb.is_deleted = 0
              --INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
              --                                     AND inv.is_deleted = 0
              --INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
              --                                      AND ps.is_deleted = 0
              LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tchk.timecard_header_id
                                                                       AND tcha.is_deleted = 0
              LEFT JOIN  #sql_2 AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tc_ded.timecard_header_id
                           AND max_fringe_effective_date.contract_id = isnull(ucon.contract_id,  max_tcg_sched_occ.contract_id)
                           AND max_fringe_effective_date.union_local_id = isnull(ucon.union_local_id, max_tcg_sched_occ.union_local_id)
		) 
																		  
			 INSERT INTO #tmp_ded
			 SELECT timecard_header_id,
             invoice_num,
             batch_id,
             eor_employee_id,
             schedule_occupation_id,
             SUM(ISNULL(union_dues,0)) AS union_dues,
             SUM(ISNULL([401k],0)) AS [401k],
             SUM(ISNULL(iap_amount,0)) AS iap_amount,
             is_negative_adjustment,
             is_dga,
             fringe_effective_date,
             SUM(ISNULL(leg_edu,0)) AS leg_edu,
             contractid,
             unionid 
			 FROM temp_fringe_deduction
			 GROUP  BY
        timecard_header_id,
        invoice_num,
        batch_id,
        eor_employee_id,
        schedule_occupation_id,
        is_negative_adjustment,
        is_dga,
        fringe_effective_date,
        contractid,
        unionid

		SELECT '01-empdtl' AS record_type,
                         timecard_header_id AS timecard_header_id,
                         invoice_num AS invoice_num,
                         batch_id AS batch_id,
                         job_number,
                         contract_type,
                         description AS union_name,
                         union_id,
                         contract_name,
                         corp_name,
                         client_name,
                         proj_name,
                         pay_date AS check_date,
                         process_center_name,
                         fein_number,
                         eor_employee_id,
                         CASE
                           WHEN LEN(ssn) > 8 THEN
                             STUFF((STUFF(ssn, 4, 0, '-')), 7, 0, '-')
                           ELSE
                             ssn
                         END AS ssn,
                         employee_name,
                         schedule_occupation_id,
                         job_desc,
                         SUM(ISNULL(g_hours,0)) AS pay_units,
                         SUM(ISNULL(g_gross,0)) AS pay_amount,
                         fed_id,
                         loan_out_corp_name,
                         MIN(work_start_date) AS Work_start_date,
                         MAX(work_end_date) AS Work_end_date,
                         is_dga_vacation,
                         CONVERT(VARCHAR(255), NULL) AS fringe_sub_type,
                         CONVERT(VARCHAR(255), NULL) AS fringe_type_desc,
                         CONVERT(VARCHAR(255), NULL) AS display_rate,
                         CONVERT(VARCHAR(255), NULL) AS display_rate_type,
                         SUM(isnull(hrc_range_work_days, 0))
                         + ISNULL(COUNT(DISTINCT non_range_work_days),0) AS emp_days,
                         0 AS pension_days,
                         0 AS pension_hours,
                         0.00 AS pension_gross,
                         0 AS fringe_quantity,
                         0.00 AS fringe_amount,
                         rate_group AS rate_group,
                         benefit_group AS benefit_group,
                         CONVERT(VARCHAR(8000), NULL) AS work_dates,
                         is_negative_adjustment,
                         tcg.fringe_effective_date,
                         tcg.contract_id,
                         tcg.union_local_id
				  INTO #gross
                  FROM   #tmp_gross_lines tcg
                  GROUP  BY
                   timecard_header_id,
                   invoice_num,
                   batch_id,
                   job_number,
                   contract_type,
                   description,
                   union_id,
                   contract_name,
                   corp_name,
                   client_name,
                   proj_name,
                   pay_date,
                   process_center_name,
                   fein_number,
                   eor_employee_id,
                   CASE
                     WHEN LEN(ssn) > 8 THEN
                       STUFF((STUFF(ssn, 4, 0, '-')), 7, 0, '-')
                     ELSE
                       ssn
                   END,
                   employee_name,
                   schedule_occupation_id,
                   job_desc,
                   fed_id,
                   loan_out_corp_name,
                   is_dga_vacation,
                   rate_group,
                   benefit_group,
                   is_negative_adjustment,
                   tcg.fringe_effective_date,
                   tcg.contract_id,
                   tcg.union_local_id

 		
      SELECT     gross.*,
                 d.union_dues AS dues,
                 [d].[401k] AS deductions_401k,
                 iap_amount AS IAP,
                 d.leg_edu AS leg_edu
      INTO       #tmp_gross_results
      FROM      #gross  gross
      INNER JOIN #tmp_ded d ON d.batch_id = gross.batch_id
                               AND d.timecard_header_id = gross.timecard_header_id
                               AND d.eor_employee_id = gross.eor_employee_id
                               AND d.invoice_num = gross.invoice_num
                               AND d.schedule_occupation_id = gross.schedule_occupation_id
                               AND d.contractid = gross.contract_id
                               AND d.unionid = gross.union_local_id
                               AND d.is_negative_adjustment = gross.is_negative_adjustment
                               AND d.is_dga = gross.is_dga_vacation
                               AND isnull(d.fringe_effective_date, '') = isnull(gross.fringe_effective_date, '');

							   DROP TABLE IF EXISTS #tmp_GROSS_fringe_quantity
							   CREATE TABLE #tmp_GROSS_fringe_quantity
							   (timecard_header_id BIGINT,
							   schedule_occupation_id BIGINT,
							   GROSS_fringe_quantity DECIMAL(20,6))


							   INSERT INTO #tmp_GROSS_fringe_quantity
							   (
							       timecard_header_id,
							       schedule_occupation_id,
							       GROSS_fringe_quantity
							   )							  
							   SELECT     tcf.timecard_header_id,
                         tcf.schedule_occupation_id,
                         --tcd.Timecard_Day_Id ,
                         SUM(ISNULL(tcf.fringe_quantity,0)) AS GROSS_fringe_quantity
						
              FROM       CapsPay.Tc_Fringe tcf
              JOIN       (SELECT DISTINCT
                                 timecard_header_id
                          FROM   #tmp_gross_results) tcg ON tcg.timecard_header_id = tcf.timecard_header_id
              JOIN       CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tcf.timecard_header_id
                                                        AND tcd.timecard_day_id = tcf.timecard_day_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                       --AND frl.is_deleted = 0 
													   AND frl.Is_Info_Only=0

              INNER JOIN CapsPay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
                                                       AND frt.is_deleted = 0
              INNER JOIN CapsPay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = frl.fr_fringe_rule_id
                                                      AND fr.is_deleted = 0
              WHERE      tcf.is_deleted = 0
              AND tcf.multiplier_code IN('GROSS','SCHWG','GROSSPEN')
			  AND   iif((frl.is_incl_vacation = 1
                              AND frl.is_incl_holiday = 0
                              AND frl.is_incl_gross = 0), 1, 0)=0
              GROUP      BY
               description,
               tcf.fr_fringe_line_id,
               fr.fringe_code,
               frt.fringe_type,
               frt.fringe_sub_type,
               frl.is_pay_to_employee,
               frl.is_bill_to_client,
               tcf.multiplier_code,
               tcf.fringe_rate,
               tcf.schedule_occupation_id,
               tcf.timecard_header_id

							   DROP TABLE IF EXISTS #tmp_fr_quantity_GROSS

			   CREATE TABLE #tmp_fr_quantity_GROSS
							   (timecard_header_id BIGINT,
							   schedule_occupation_id BIGINT,
							   GROSS_fringe_quantity DECIMAL(20,6))
INSERT INTO #tmp_fr_quantity_GROSS
(
    timecard_header_id,
    schedule_occupation_id,
    GROSS_fringe_quantity
)
SELECT  timecard_header_id,
             schedule_occupation_id,           
			 MAX(gross_fringe_quantity) AS GROSS_fringe_quantity 
			FROM  (
      SELECT timecard_header_id,
             schedule_occupation_id,           
			 gross_fringe_quantity AS GROSS_fringe_quantity    
      FROM   #tmp_GROSS_fringe_quantity 
	  WHERE gross_fringe_quantity>0) AS a
      GROUP  BY
        timecard_header_id,
        schedule_occupation_id

INSERT INTO #tmp_fr_quantity_GROSS
(
    timecard_header_id,
    schedule_occupation_id,
    GROSS_fringe_quantity
)
SELECT  timecard_header_id,
             schedule_occupation_id,           
			 MIN(gross_fringe_quantity) AS GROSS_fringe_quantity 
			FROM  (
      SELECT timecard_header_id,
             schedule_occupation_id,           
			 gross_fringe_quantity AS GROSS_fringe_quantity    
      FROM   #tmp_GROSS_fringe_quantity 
	  WHERE gross_fringe_quantity<=0) AS a
      GROUP  BY
        timecard_header_id,
        schedule_occupation_id		
      UPDATE Tcg
      SET    pay_amount = iif(isnull(tf.gross_fringe_quantity, 0) != 0, tf.gross_fringe_quantity, Tcg.pay_amount)
      FROM   #tmp_gross_results tcg
             INNER JOIN (SELECT timecard_header_id,
                                schedule_occupation_id,
                                MAX(gross_fringe_quantity) AS gross_fringe_quantity
                         FROM   #tmp_fr_quantity_GROSS
                         --WHERE  is_dga = 0
                         GROUP  BY
                           timecard_header_id,
                           schedule_occupation_id
                         HAVING
                           MAX(gross_fringe_quantity) > 0
                         UNION ALL
                         SELECT timecard_header_id,
                                schedule_occupation_id,
                                MIN(gross_fringe_quantity) AS gross_fringe_quantity
                         FROM   #tmp_fr_quantity_GROSS
                         --WHERE  is_dga = 0
                         GROUP  BY
                           timecard_header_id,
                           schedule_occupation_id
                         HAVING
                           MAX(gross_fringe_quantity) < 0) tf ON tf.timecard_header_id = tcg.timecard_header_id
                                                                 AND tf.schedule_occupation_id = tcg.schedule_occupation_id;


	DROP TABLE IF EXISTS #max_rg
	SELECT     pb.invoice_id,
                         pb.batch_id,
                         un_cont.union_contract_id,
                         un_cont.contract_id,
                         un_cont.union_local_id,
                         MAX(rg.effective_date) AS max_effective_date
						 INTO #max_rg
              FROM       #tmp_tch_keys tchk
              INNER JOIN CapsPay.Tc_Fringe tcf ON tcf.timecard_header_id = tchk.timecard_header_id
                                                  AND tcf.is_deleted = 0
              --INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
              --                                          AND tcd.is_deleted = 0
              INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcf.Schedule_Occupation_Id--ISNULL(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                      AND sched.is_deleted = 0
              INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                              AND un_cont.is_deleted = 0
              INNER JOIN CapsPay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = un_cont.union_contract_id
                                                                       AND rg.is_deleted = 0
              JOIN       CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tchk.timecard_header_id
                                                           AND tch.is_deleted = 0
			  JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
			  AND tcg.Is_Deleted=0
              JOIN       CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              WHERE      tcg.Work_Start_Date >= rg.effective_date
              GROUP      BY
               pb.invoice_id,
               pb.batch_id,
               un_cont.contract_id,
               un_cont.union_local_id,
               un_cont.union_contract_id
	  SELECT max_rg.invoice_id,
             max_rg.batch_id,
             max_rg.contract_id,
             max_rg.union_local_id,
             STUFF((SELECT concat(',', rg.rate_group)
                    FROM   CapsPay.Hg_Union_Contract_Benefit_Group rg
                    WHERE  rg.union_contract_id = max_rg.union_contract_id
                           AND rg.is_deleted = 0
                           AND rg.effective_date = max_rg.max_effective_date
                    FOR XML PATH('')), 1, 1, '') AS Rate_Group,
             STUFF((SELECT concat(',', bg.benefit_group)
                    FROM   CapsPay.Hg_Union_Contract_Benefit_Group rg
                    JOIN   CapsPay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                                          AND bg.is_deleted = 0
                    WHERE  rg.union_contract_id = max_rg.union_contract_id
                           AND rg.is_deleted = 0
                           AND rg.effective_date = max_rg.max_effective_date
                    FOR XML PATH('')), 1, 1, '') AS Benefit_Group
      INTO   #tmp_inv_rg
      FROM   #max_rg AS max_rg;
			   	
	SELECT     tcf.timecard_header_id,
                             un_cont.contract_id,
                             un_cont.union_local_id,
                             tcg.timecard_day_id,
                             MAX(COALESCE(frld.effective_date, tcg.Work_Start_Date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date into #sql_1
                  FROM       #tmp_tch_keys tchk
                  INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                      AND tcf.is_deleted = 0
                  --INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                  --                                          AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                  INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcf.Schedule_Occupation_Id--ISNULL(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                         AND sched_occ.is_deleted = 0
                  INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                          AND sched.is_deleted = 0
                  INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                  AND un_cont.is_deleted = 0
                  INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.contract_id = un_cont.contract_id
                                                              AND tcg.union_local_id = un_cont.union_local_id
                                                              AND un_cont.is_deleted = 0
                                                              AND tcg.timecard_header_id = tchk.timecard_header_id
                                                              --AND tcd.timecard_day_id = tcg.timecard_day_id
                  WHERE      tcg.Work_Start_Date >= frld.effective_date
                  GROUP      BY
                   tcf.timecard_header_id,
                   tcg.timecard_day_id,
                   un_cont.contract_id,
                   un_cont.union_local_id
		
DROP TABLE IF EXISTS #tmp_fringe_results_details_sub1
SELECT     '02-feedtot' AS record_type,
                 CASE
                   WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                     inv.invoice_num
                   ELSE
                     NULL
                 END AS invoice_num,
                 CASE
                   WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                     invb.batch_id
                   ELSE
                     NULL
                 END AS batch_id,
                 CASE
                   WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                     tchk.pay_date
                   ELSE
                     NULL
                 END AS pay_date,
                 ofc.process_center_name,
                 CONVERT(VARCHAR(20), NULL) AS ssn,
                 CONVERT(VARCHAR(200), NULL) AS employee_name,
                 CONVERT(VARCHAR(255), NULL) AS job_desc,
                 0 AS pay_units,
                 0 AS pay_amount,
                 NULL AS fed_id,
                 CONVERT(VARCHAR(200), NULL) AS loan_out_corp_name,
                 CONVERT(DATE, NULL) AS work_start_date,
                 CONVERT(DATE, NULL) AS work_end_date,
                 iif((frl.is_incl_vacation = 1
                      AND frl.is_incl_holiday = 0
                      AND frl.is_incl_gross = 0), 1, 0) AS is_dga,
                 fr_type.fringe_sub_type,
                 fr_type.description AS fringe_type_desc,
				 CONVERT(DECIMAL(16,4),iif(tcf.calc_by = '%',tcf.fringe_rate * 100,tcf.fringe_rate)) AS display_rate,
                 isnull(lkp.description, tcf.calc_by) AS display_rate_type,
                 0 AS emp_days,
                 iif(isnull(lkp.description, tcf.calc_by) = 'Per Day', tcf.fringe_quantity, 0) AS pension_days,
                 iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', tcf.fringe_quantity, 0) AS pension_hours,
                 iif(isnull(lkp.description, tcf.calc_by) = '%', tcf.fringe_quantity, 0) AS pension_gross,
                 tcf.fringe_quantity AS Fringe_Quantity,
                 tcf.fringe_amount AS fringe_amount,
                 CONVERT(VARCHAR(8000), NULL) AS work_dates,
                 0 AS Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 CONVERT(DECIMAL(18, 2), 0) AS dues,
                 CONVERT(DECIMAL(18, 2), 0) AS deductions_401k,
                 CONVERT(DECIMAL(18, 2), 0) AS IAP,
                 --max_fringe_effective_date.fringe_effective_date AS fringe_effective_date,
				 ps.Eor_Loan_Out_Corp_Id,
				 tch.Occupation_Id,
				 pb.Project_Id,
				 tcf.Schedule_Occupation_Id,
				 ps.Eor_Employee_Id,
				 tchk.Eor_Id,
				 inv.Invoice_Id,
				 tcf.Timecard_Header_Id,
				 tcf.Timecard_Day_Id,
				 pb.Batch_Id AS batchid,
				 CONVERT(DECIMAL(16,4),IIF(tcf.calc_by = '%',tcf.Er_Match_Max_Percent * 100, tcf.Er_Match_Max_Percent)) AS Er_Match_Max_Percent,
				 fr_type.Is_401K
				INTO  #tmp_fringe_results_details_sub1
FROM       #tmp_tch_keys tchk
      INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (INDEX (PK_Tc_Timecard_Header)) ON tch.timecard_header_id = tchk.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tchk.pay_sheet_id
                                            AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tchk.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                           AND inv.is_deleted = 0
      --INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
      --                                          AND ig.is_deleted = 0
      --INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
      --                                          AND tcd.is_deleted = 0
      INNER JOIN CapsPay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                          --AND tcf.timecard_day_id = tcd.timecard_day_id
                                          AND tcf.is_deleted = 0
	INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = tchk.office_id
                                          AND ofc.is_deleted = 0
	LEFT JOIN  #tmp_inv_batches invb ON invb.invoice_num = inv.invoice_num
      INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                               --AND frl.is_deleted = 0
											   AND frl.Is_Info_Only=0

      INNER JOIN CapsPay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                   AND fr_type.is_deleted = 0
      LEFT JOIN  CapsPay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                          AND lkp.lookup_name = 'RATE_TYPE'
                                          AND lkp.is_deleted = 0
      
      WHERE      (frl.is_pay_to_employee = 0
                   OR (frl.is_pay_to_employee = 1
                       AND fr_type.fringe_type = 'LEGEDUC'))
                 AND (fr_type.is_holiday = 0
                      AND fr_type.is_vacation = 0)

		
DROP TABLE IF EXISTS #tmp_fringe_results_details;
      SELECT     record_type,
                 invoice_num,
                 tchtk.batch_id,
                 proj.job_number,
                 cont_type.contract_type,
                 un.description AS union_name,
                 un.union_id,
                 cont.contract_name,
                 eor.corp_name,
                 cl.client_name,
                 '' AS proj_name,
                 pay_date,
                 tchtk.process_center_name,
                 cl.fein_number,
                 NULL AS eor_employee_id,
                 CONVERT(VARCHAR(20), NULL) AS ssn,
                 CONVERT(VARCHAR(200), NULL) AS employee_name,
                 NULL AS Schedule_Occupation_Id,
                 CONVERT(VARCHAR(255), NULL) AS job_desc,
                 0 AS pay_units,
                 0 AS pay_amount,
                 NULL AS fed_id,
                 CONVERT(VARCHAR(200), NULL) AS loan_out_corp_name,
                 CONVERT(DATE, NULL) AS work_start_date,
                 CONVERT(DATE, NULL) AS work_end_date,
                 tchtk.is_dga,
                 tchtk.fringe_sub_type,
                 tchtk.fringe_type_desc,
                 CONVERT(VARCHAR(255),tchtk.display_rate) AS display_rate,
                 tchtk.display_rate_type,
                 0 AS emp_days,
                 tchtk.pension_days,
                 tchtk.pension_hours,
                 tchtk.pension_gross,
                 tchtk.Fringe_Quantity,
                 tchtk.fringe_amount,
                 max_rg.rate_group AS rate_group,
                 max_rg.benefit_group AS benefit_group,
                 tchtk.work_dates,
                 tchtk.Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 tchtk.dues,
                 tchtk.deductions_401k,
                 tchtk.IAP,
                 max_fringe_effective_date.fringe_effective_date AS fringe_effective_date,
				 tchtk.Er_Match_Max_Percent AS Er_Match_Max_Percent,
				 tchtk.Is_401K
				 INTO #tmp_fringe_results_details
      FROM       #tmp_fringe_results_details_sub1 tchtk
      INNER JOIN CapsPay.Em_Occupation occ ON occ.occupation_id = tchtk.occupation_id
                                              AND occ.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = tchtk.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tchtk.Schedule_Occupation_Id--ISNULL(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                             AND cont.is_deleted = 0
      INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                              AND un.is_deleted = 0
      --INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = ig.office_id
      --                                    AND ofc.is_deleted = 0
      INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = tchtk.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      INNER JOIN CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                       AND cont_type.is_deleted = 0
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = tchtk.eor_loan_out_corp_id
                                                     AND loc.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = tchtk.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  #tmp_inv_rg max_rg ON max_rg.invoice_id = tchtk.invoice_id
                                       AND max_rg.batch_id = tchtk.batchid
                                       AND max_rg.contract_id = cont.contract_id
                                       AND max_rg.union_local_id = un.union_local_id
      --LEFT JOIN  #tmp_inv_batches invb ON invb.invoice_num = inv.invoice_num
      LEFT JOIN  #sql_1 AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tchtk.timecard_header_id
                                                                           AND max_fringe_effective_date.timecard_day_id = tchtk.timecard_day_id
                                                                           AND max_fringe_effective_date.contract_id = cont.contract_id
                                                                           AND max_fringe_effective_date.union_local_id = un.union_local_id

    
     UPDATE t_result
     SET t_result.display_rate ='',t_result.display_rate_type='401k'
     FROM #tmp_fringe_results_details t_result
     WHERE t_result.Er_Match_Max_Percent >0.00
       AND t_result.Is_401K = 1;
     	
      SELECT     record_type,
                 invoice_num,
                 batch_id,
                 job_number,
                 contract_type,
                 union_name,
                 union_id,
                 contract_name,
                 corp_name,
                 client_name,
                 proj_name,
                 pay_date,
                 process_center_name,
                 fein_number,
                 eor_employee_id,
                 ssn,
                 employee_name,
                 Schedule_Occupation_Id,
                 job_desc,
                 pay_units,
                 pay_amount,
                 fed_id,
                 loan_out_corp_name,
                 work_start_date,
                 work_end_date,
                 is_dga,
                 fringe_sub_type,
                 fringe_type_desc,
                 display_rate,
                 display_rate_type,
                 emp_days,
                 SUM(ISNULL(pension_days,0)) AS pension_days,
                 SUM(ISNULL(pension_hours,0)) AS pension_hours,
                 SUM(ISNULL(pension_gross,0)) AS pension_gross,
                 SUM(ISNULL(Fringe_Quantity,0)) AS Fringe_Quantity,
                 SUM(ISNULL(fringe_amount,0)) AS fringe_amount,
                 rate_group,
                 benefit_group,
                 work_dates,
                 Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 dues,
                 deductions_401k,
                 IAP,
                 --fringe_effective_date
				 NULL AS fringe_effective_date
				 INTO #tmp_fringe_results
      FROM       #tmp_fringe_results_details
      GROUP      BY
        record_type,
                 invoice_num,
                 batch_id,
                 job_number,
                 contract_type,
                 union_name,
                 union_id,
                 contract_name,
                 corp_name,
                 client_name,
                 proj_name,
                 pay_date,
                 process_center_name,
                 fein_number,
                 eor_employee_id,
                 ssn,
                 employee_name,
                 Schedule_Occupation_Id,
                 job_desc,
                 pay_units,
                 pay_amount,
                 fed_id,
                 loan_out_corp_name,
                 work_start_date,
                 work_end_date,
                 is_dga,
                 fringe_sub_type,
                 fringe_type_desc,
                 display_rate,
                 display_rate_type,
                 emp_days,
                 rate_group,
                 benefit_group,
                 work_dates,
                 Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 dues,
                 deductions_401k,
                 IAP
				 --,fringe_effective_date
		 

		INSERT INTO #tmp_results
      SELECT *
      FROM   (
             --gross
             SELECT    record_type,
                       CASE
                         WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                           tcg.invoice_num
                         ELSE
                           NULL
                       END AS invoice_num,
                       CASE
                         WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                           invb.batch_id
                         ELSE
                           NULL
                       END AS batch_id,
                       job_number,
                       contract_type,
                       union_name,
                       union_id,
                       contract_name,
                       corp_name,
                       client_name,
                       proj_name AS proj_name,
                       CASE
                         WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                           check_date
                         ELSE
                           NULL
                       END AS check_date,
                       process_center_name,
                       fein_number,
                       eor_employee_id,
                       ssn,
                       employee_name,
                       schedule_occupation_id,
                       job_desc,
                       SUM(ISNULL(pay_units,0)) AS pay_units,
                       SUM(ISNULL(pay_amount,0)) AS pay_amount,
                       fed_id,
                       loan_out_corp_name,
                       MIN(work_start_date) AS work_start_date,
                       MAX(work_end_date) AS work_end_date,
                       is_dga_vacation,
                       fringe_sub_type,
                       fringe_type_desc,
                       display_rate,
                       display_rate_type,
                       SUM(iif(is_negative_adjustment = 1, -1 * emp_days, emp_days)) AS emp_days,
                       SUM(ISNULL(pension_days,0)) AS pension_days,
                       SUM(ISNULL(pension_hours,0)) AS pension_hours,
                       SUM(ISNULL(pension_gross,0)) AS pension_gross,
                       SUM(ISNULL(fringe_quantity,0)) AS fringe_quantity,
                       SUM(ISNULL(fringe_amount,0)) AS fringe_amount,
                       rate_group,
                       benefit_group,
                       work_dates,
                       is_negative_adjustment,
                       SUM(ISNULL(dues,0)) AS dues,
                       SUM(ISNULL(deductions_401k,0)) AS deductions_401k,
                       SUM(ISNULL(iap ,0)) AS IAP,
                       --tcg.fringe_effective_date,
					   NULL AS fringe_effective_date,
                       tcg.contract_id,
                       tcg.union_local_id
             FROM      #tmp_gross_results tcg
             LEFT JOIN #tmp_inv_batches invb ON invb.invoice_num = tcg.invoice_num
             GROUP     BY
               record_type,
               CASE
                 WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                   tcg.invoice_num
                 ELSE
                   NULL
               END,
               CASE
                 WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                   invb.batch_id
                 ELSE
                   NULL
               END,
               job_number,
               contract_type,
               union_name,
               union_id,
               contract_name,
               corp_name,
               client_name,
               proj_name,
               CASE
                 WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                   check_date
                 ELSE
                   NULL
               END,
               process_center_name,
               fein_number,
               eor_employee_id,
               ssn,
               employee_name,
               schedule_occupation_id,
               job_desc,
               fed_id,
               loan_out_corp_name,
               is_dga_vacation,
               fringe_sub_type,
               fringe_type_desc,
               display_rate,
               display_rate_type,
               rate_group,
               benefit_group,
               work_dates,
               is_negative_adjustment,
               --tcg.fringe_effective_date,
               tcg.contract_id,
               tcg.union_local_id
              UNION ALL
              --fringes
              SELECT record_type,
                     invoice_num,
                     batch_id,
                     job_number,
                     contract_type,
                     union_name,
                     union_id,
                     contract_name,
                     corp_name,
                     client_name,
                     proj_name,
                     pay_date,
                     process_center_name,
                     fein_number,
                     eor_employee_id,
                     ssn,
                     employee_name,
                     schedule_occupation_id,
                     job_desc,
                     pay_units,
                     pay_amount,
                     fed_id,
                     loan_out_corp_name,
                     work_start_date,
                     work_end_date,
                     is_dga,
                     fringe_sub_type,
                     fringe_type_desc,
                     display_rate,
                     display_rate_type,
                     emp_days,
                     pension_days,
                     pension_hours,
                     pension_gross,
                     fringe_quantity,
                     fringe_amount,
                     rate_group,
                     benefit_group,
                     work_dates,
                     is_negative_adjustment,
                     dues,
                     deductions_401k,
                     iap,
                     fringe_effective_date,
                     NULL AS contract_id,
                     NULL AS union_local_id
              FROM   #tmp_fringe_results) AS a;

      UPDATE #tmp_results
      SET    pay_units = tcfp.pension_hours
      FROM   #tmp_results tcg
             INNER JOIN #tmp_fringe_pension_hours tcfp ON tcfp.batch_id = tcg.batch_id
                                                          AND tcfp.benefit_group = tcg.benefit_group
                                                          AND tcfp.eor_employee_id = tcg.eor_employee_id
                                                          AND isnull(tcfp.fringe_effective_date, '') = isnull(tcg.fringe_effective_date, '')
                                                          AND tcfp.invoice_num = tcg.invoice_num
                                                          AND tcfp.is_negative_adjustment = tcg.is_negative_adjustment
                                                          AND tcfp.rate_group = tcg.rate_group
                                                          AND tcfp.schedule_occupation_id = tcg.schedule_occupation_id
                                                          AND tcfp.contract_id = tcg.contract_id
                                                          AND tcfp.union_local_id = tcg.union_local_id
      WHERE  ISNULL(tcfp.pension_hours,0)!=0;

	  	

      --work dates mapping
      UPDATE #tmp_results
      SET    work_dates = wd.returnval,
             emp_days = (LEN(wd.returnval) - LEN(REPLACE(wd.returnval, ',', '')) + 1)
      FROM   #tmp_results t
             INNER JOIN #generic_dates_stuff4 wd ON wd.eor_employee_id = t.eor_employee_id
                                                    AND wd.schedule_occupation_id = t.schedule_occupation_id
                                                    AND isnull(wd.aggregate_by, '') = CASE @P_Aggregate_By
                                                                                        WHEN 'Invoice' THEN
                                                                                          CONVERT(VARCHAR(255), t.invoice_num)
                                                                                        WHEN 'Project' THEN
                                                                                          t.proj_name
                                                                                        WHEN 'Rate Group' THEN
                                                                                          isnull(t.rate_group, '')
                                                                                        WHEN 'Employee' THEN
                                                                                          CONVERT(VARCHAR(255), t.invoice_num)
                                                                                        ELSE
                                                                                          CONVERT(VARCHAR(255), t.invoice_num)
                                                                                      END
                                                    AND isnull(wd.fringe_effective_date, '') = isnull(t.fringe_effective_date, '')
      WHERE  record_type = '01-empdtl';


      SET @V_Fring_Count = (SELECT COUNT(invoice_num)
                            FROM   #tmp_results
                            WHERE  record_type = '02-feedtot');

	  CREATE NONCLUSTERED INDEX IX_tmp_results_rate_group ON #tmp_results(rate_group);
	  
	  

      --Results Output
      SELECT CASE @P_Aggregate_By
               WHEN 'Invoice' THEN
                 CONVERT(VARCHAR(255), invoice_num)
               WHEN 'Project' THEN
                 proj_name
               WHEN 'Rate Group' THEN
                 rate_group
               WHEN 'Employee' THEN
                 CONVERT(VARCHAR(255), invoice_num)
               ELSE
                 CONVERT(VARCHAR(255), invoice_num)
             END AS aggregate_by,
             record_type,
             invoice_num AS invoice_number,
             CASE @P_Aggregate_By
               WHEN 'Invoice' THEN
                 batch_id
               ELSE
                 NULL
             END AS batch,
             job_number,
             contract_type,
             union_name,
             union_id,
             contract_name,
             corp_name AS eor_corp_name,
             client_name,
             proj_name,
             CASE @P_Aggregate_By
               WHEN 'Invoice' THEN
                 check_date
               ELSE
                 NULL
             END AS pay_date,
             CASE @P_Aggregate_By
               WHEN 'Invoice' THEN
                 process_center_name
               ELSE
                 NULL
             END AS process_center_name,
             CASE @P_Aggregate_By
               WHEN 'Invoice' THEN
                 fein_number
               ELSE
                 NULL
             END AS fein_number,
             iif(record_type = 'fringe', NULL, eor_employee_id) AS employee_number,
             iif(record_type = 'fringe', NULL, ssn) AS ssn,
             iif(record_type = 'fringe', NULL, employee_name) AS employee_name,
             iif(record_type = 'fringe', NULL, job_desc) AS occ_description,
             iif(record_type = 'fringe', NULL, pay_units) AS emp_hours,
             iif(record_type = 'fringe', NULL, pay_amount) AS emp_gross,
             iif(record_type = 'fringe', NULL, fed_id) AS fed_id,
             iif(record_type = 'fringe', NULL, loan_out_corp_name) AS corp_name,
             iif(record_type = 'fringe', NULL, work_start_date) AS Work_start_date,
             iif(record_type = 'fringe', NULL, work_end_date) AS Work_end_date,
             is_dga_vacation,
             fringe_sub_type,
             fringe_type_desc AS fringe_description,
             display_rate,
             display_rate_type,
             emp_days,
             pension_days,
             pension_hours,
             pension_gross,
             fringe_amount,
             dues AS union_dues,
             deductions_401k [401k],
             iap AS iap_amount,
             rate_group,
             benefit_group,
             iif(record_type = 'fringe', NULL, work_dates) AS work_dates,
             fringe_effective_date,
             @V_Param_String AS parameters
      FROM   #tmp_results
      WHERE  (@P_Rate_Group_From IS NULL
               OR rate_group IN (SELECT rate_group_id
                                 FROM   #tmp_rate_group_id))
             AND ((@V_Fring_Count = 0
                   AND (dues != 0.00
                         OR deductions_401k != 0.00
                         OR iap != 0.00))
                   OR @V_Fring_Count != 0)
      ORDER  BY
        aggregate_by,
		benefit_group,
        rate_group,
        union_id,
        contract_type,
        contract_name,
        is_dga_vacation,
        fringe_effective_date,
        record_type,
        ssn,
        work_dates,
        job_desc,
        is_negative_adjustment DESC,
        fringe_type_desc
		OPTION (RECOMPILE)

			

       DROP TABLE IF EXISTS #tmp_gross_lines;

       DROP TABLE IF EXISTS #tmp_tch_keys;

       DROP TABLE IF EXISTS #tmp_fringes;

       DROP TABLE IF EXISTS #tmp_results;

       DROP TABLE IF EXISTS #tmp_work_dates;

       DROP TABLE IF EXISTS #tmp_client_id;

       DROP TABLE IF EXISTS #tmp_project_id;

       DROP TABLE IF EXISTS #tmp_union_local_id;

       DROP TABLE IF EXISTS #tmp_contract_id;

       DROP TABLE IF EXISTS #tmp_rownum_unc_max_effective_rg;

       DROP TABLE IF EXISTS #tmp_max_union_effective_date;

       DROP TABLE IF EXISTS #tmp_max_fringe_effective_date;

       DROP TABLE IF EXISTS #tmp_fringe_pension_hours;

       DROP TABLE IF EXISTS #tmp_fringe_pension_gross;

       DROP TABLE IF EXISTS #tmp_gross_results;

       DROP TABLE IF EXISTS #tmp_fringe_results;

       DROP TABLE IF EXISTS #tmp_work_state_id;

       DROP TABLE IF EXISTS #tmp_rate_group_id;

       DROP TABLE IF EXISTS #tmp_fringe_effective_date;

       DROP TABLE IF EXISTS #tmp_inv_batches;

       DROP TABLE IF EXISTS #generic_gross_dates_stuff;

       DROP TABLE IF EXISTS #generic_dates_stuff;

       DROP TABLE IF EXISTS #generic_dates_stuff2;

       DROP TABLE IF EXISTS #generic_dates_stuff3;

       DROP TABLE IF EXISTS #generic_dates_stuff4;

       DROP TABLE IF EXISTS #tmp_ded;
	
	   DROP TABLE IF EXISTS #tmp_fr_quantity_GROSS

	   DROP TABLE IF EXISTS #sql_1

	   DROP TABLE IF EXISTS #sql_2

	   DROP TABLE IF EXISTS #sql_3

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