SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [CapsPay].[rp_union_new] @P_Office              TINYINT,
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
AS
  BEGIN
INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    1, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

	--EXEC sp_refreshview 'capspay.vw_Tc_Timecard_Gross_2 WITH (NOLOCK)';

      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Param_String VARCHAR(8000);
      DECLARE @V_Office_From VARCHAR(100);
      DECLARE @V_User_Name VARCHAR(200);
      DECLARE @V_Logo_Path VARCHAR(8000);
      DECLARE @V_Corp_Name VARCHAR(200);
      DECLARE @V_Report_Title VARCHAR(200);
      DECLARE @V_Pay_Sheets INT;
      DECLARE @V_Min_Work_Date DATE;
      DECLARE @V_Max_Work_Date DATE;
      DECLARE @V_Date_Diff INT;
      DECLARE @I INT = 0;
      DECLARE @J INT = 0;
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

      --Handling empty string and zeoroes
      IF @P_Office = ''
        SET @P_Office = NULL;

      IF @P_Client_Id = ''
        SET @P_Client_Id = NULL;

      IF @P_Project_Id = ''
        SET @P_Project_Id = NULL;

      IF @P_Invoice_Group_From = ''
        SET @P_Invoice_Group_From = NULL;

      IF @P_Invoice_Group_To = ''
        SET @P_Invoice_Group_To = NULL;

      IF @P_Invoice_From = ''
        SET @P_Invoice_From = NULL;

      IF @P_Invoice_To = ''
        SET @P_Invoice_To = NULL;

      IF @P_Batch_From = ''
        SET @P_Batch_From = NULL;

      IF @P_Batch_To = ''
        SET @P_Batch_To = NULL;

      IF @P_Union_Local_Id_From = ''
        SET @P_Union_Local_Id_From = NULL;

      IF @P_Union_Local_Id_To = ''
        SET @P_Union_Local_Id_To = NULL;

      IF @P_Contract_Id_From = ''
        SET @P_Contract_Id_From = NULL;

      IF @P_Contract_Id_To = ''
        SET @P_Contract_Id_To = NULL;

      IF @P_Work_State_From = ''
        SET @P_Work_State_From = NULL;

      IF @P_Work_State_To = ''
        SET @P_Work_State_To = NULL;

      IF @P_Rate_Group_From = ''
        SET @P_Rate_Group_From = NULL;

      IF @P_Rate_Group_To = ''
        SET @P_Rate_Group_To = NULL;

      IF @P_Invoice_Date_From = ''
        SET @P_Invoice_Date_From = NULL;

      IF @P_Invoice_Date_To = ''
        SET @P_Invoice_Date_To = NULL;

      IF @P_Check_Date_From = ''
        SET @P_Check_Date_From = NULL;

      IF @P_Check_Date_To = ''
        SET @P_Check_Date_To = NULL;

      IF @P_Work_Date_From = ''
        SET @P_Work_Date_From = NULL;

      IF @P_Work_Date_To = ''
        SET @P_Work_Date_To = NULL;

      --Handling empty to parameter
      IF @P_Invoice_Group_To IS NULL
        SET @P_Invoice_Group_To = @P_Invoice_Group_From;

      IF @P_Invoice_To IS NULL
        SET @P_Invoice_To = @P_Invoice_From;

      IF @P_Batch_To IS NULL
        SET @P_Batch_To = @P_Batch_From;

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
      --	tables created in called SP
      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

      IF OBJECT_ID('tempdb..#tmp_inv_rg') IS NOT NULL
        DROP TABLE #tmp_inv_rg;

      IF OBJECT_ID('tempdb..#tmp_tch_keys') IS NOT NULL
        DROP TABLE #tmp_tch_keys;

      IF OBJECT_ID('tempdb..#tmp_fringes') IS NOT NULL
        DROP TABLE #tmp_fringes;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#tmp_work_dates') IS NOT NULL
        DROP TABLE #tmp_work_dates;

      IF OBJECT_ID('tempdb..#tmp_work_dates') IS NOT NULL
        DROP TABLE #tmp_work_dates;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_rownum_unc_max_effective_rg') IS NOT NULL
        DROP TABLE #tmp_rownum_unc_max_effective_rg;

      IF OBJECT_ID('tempdb..#tmp_max_union_effective_date') IS NOT NULL
        DROP TABLE #tmp_max_union_effective_date;

      IF OBJECT_ID('tempdb..#tmp_max_fringe_effective_date') IS NOT NULL
        DROP TABLE #tmp_max_fringe_effective_date;

      IF OBJECT_ID('tempdb..#tmp_fringe_pension_hours') IS NOT NULL
        DROP TABLE #tmp_fringe_pension_hours;

      IF OBJECT_ID('tempdb..#tmp_fringe_pension_gross') IS NOT NULL
        DROP TABLE #tmp_fringe_pension_gross;

      IF OBJECT_ID('tempdb..#tmp_gross_results') IS NOT NULL
        DROP TABLE #tmp_gross_results;

      IF OBJECT_ID('tempdb..#tmp_fringe_results') IS NOT NULL
        DROP TABLE #tmp_fringe_results;

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id;

      IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
        DROP TABLE #tmp_rate_group_id;

      IF OBJECT_ID('tempdb..#tmp_fringe_effective_date') IS NOT NULL
        DROP TABLE #tmp_fringe_effective_date;

      IF OBJECT_ID('tempdb..#tmp_inv_batches') IS NOT NULL
        DROP TABLE #tmp_inv_batches;

      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff;

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff;

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2;

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3;

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4;

      IF OBJECT_ID('tempdb..#tmp_ded') IS NOT NULL
        DROP TABLE #tmp_ded;

      IF OBJECT_ID('tempdb..#tmp_fr_quantity') IS NOT NULL
        DROP TABLE #tmp_fr_quantity;

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_union_local_id Select '
                 + REPLACE( @P_Union_Local_Id_From, ',', ' UNION ALL Select ' );

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                 + REPLACE(@P_Contract_Id_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_work_state_id
        (
           work_state_id VARCHAR(20)
        );

      SET @Sql = 'INSERT INTO #tmp_work_state_id Select '
                 + ''''
                 + REPLACE( @P_Work_State_From, ',', ''' UNION ALL SELECT ''' )
                 + '''';

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_rate_group_id
        (
           rate_group_id CHAR(20)
        );

      SET @Sql = 'INSERT INTO #tmp_rate_group_id Select '
                 + ''''
                 + REPLACE( @P_Rate_Group_From, ',', ''' UNION ALL SELECT ''' )
                 + '''';

      EXEC sp_executesql
        @Sql;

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
            SET @V_Param_String = concat(@V_Param_String, ';    ');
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
              SET @V_Param_String = concat(@V_Param_String, ';    ');
        END;

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice: ', CONVERT(VARCHAR(MAX), @P_Invoice_From));

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Invoice_To), ';    ');
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ');
        END;

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Batch: ', CONVERT(VARCHAR(MAX), @P_Batch_From));

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Batch_To), ';    ');
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ');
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
              SET @V_Param_String = concat(@V_Param_String, ';    ');
        END;

      IF @P_Work_State_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Work State: ', @P_Work_State_From);

            IF @P_Work_State_To IS NOT NULL
               AND @P_Work_State_To != @P_Work_State_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Work_State_To, ';    ');
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ');
        END;

      IF @P_Rate_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Rate Group: ', @P_Rate_Group_From);

            IF @P_Rate_Group_To IS NOT NULL
               AND @P_Rate_Group_To != @P_Rate_Group_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Rate_Group_To, ';    ');
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ');
        END;

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'));

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ');
        END;

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Check Date: ', format(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'));

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ');
        END;

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Work Date: ', format(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'));

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ');
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ');
        END;

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Sort By: ', @P_Sort_By);
      ELSE
        SET @V_Param_String = concat(@V_Param_String, ';    ');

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

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmp_gross_lines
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
           benefit_group          VARCHAR(10),
           is_negative_adjustment BIT,
           fringe_effective_date  DATE,
           row_num                INT,
		   invoice_group_id BIGINT,
		   pay_sheet_id BIGINT,
		   office_id INT,
		   --pay_date DATE,
		   eor_id TINYINT,
		   Eor_Loan_Out_Corp_Id int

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
           benefit_group          VARCHAR(10),
           is_negative_adjustment BIT,
           fringe_effective_date  DATE,
		   invoice_group_id BIGINT,
		   pay_sheet_id BIGINT,
		   office_id INT,
		   --pay_date DATE,
		   eor_id TINYINT,
		   Eor_Loan_Out_Corp_Id int

        );

      IF (@P_Rate_Group_From IS NOT NULL)
        BEGIN
            CREATE TABLE #tmp_rate_group_tch_id
              (
                 timecard_header_id BIGINT PRIMARY KEY
              );

            INSERT INTO #tmp_rate_group_tch_id
            SELECT DISTINCT
                   tch.timecard_header_id
            FROM   CapsPay.Hg_Union_Contract_Benefit_Group bg
            JOIN   CapsPay.Hg_Union_Contract uncont ON uncont.union_contract_id = bg.union_contract_id
                                                       AND uncont.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Gross tcg ON tcg.contract_id = uncont.contract_id
                                                    AND tcg.union_local_id = uncont.union_local_id
                                                    AND tcg.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                     AND tch.is_deleted = 0
            JOIN   #tmp_rate_group_id rg ON rg.rate_group_id = bg.rate_group
            WHERE  bg.is_deleted = 0
                   AND tch.timecard_header_id IS NOT NULL;



            INSERT INTO #tmp_gross_lines_details
                   --Gross 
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
                   FROM       #tmp_rate_group_tch_id
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Rate_Group_Tch_Id.timecard_header_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                             AND tcd.is_deleted = 0
                   INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg WITH (NOEXPAND)  ON tcg.timecard_day_id = tcd.timecard_day_id
                                                               AND tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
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
                   WHERE      ig.eor_id = @P_Eor_Id
                              AND (tcg.is_pensionable = 1
                                    OR (pt.is_vacation = 0
                                         OR isnull(tcg.pay_type_code, '') = 'FR-VAC'))
                              AND (isnull(tcd.work_status, '') NOT IN ('SICK', 'SICK PAY', 'VACATION')
                                    OR tcg.pay_type NOT IN ('SICK', '383', '201'))
                              AND (@P_Invoice_Group_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_To))
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT project_id
                                                            FROM   #tmp_project_id)))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (@P_Work_Date_From IS NULL
                                    OR (tcg.work_start_date >= @P_Work_Date_From
                                        AND tcg.work_start_date <= @P_Work_Date_To))
                              AND (@P_Check_Date_From IS NULL
                                    OR (ps.pay_date >= @P_Check_Date_From
                                        AND ps.pay_date <= @P_Check_Date_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_From IS NOT NULL
                                         AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                         OR (@P_Invoice_From IS NOT NULL
                                             AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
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
                   FROM       #tmp_rate_group_tch_id
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Rate_Group_Tch_Id.timecard_header_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg WITH (NOEXPAND)  ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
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
                   WHERE      tcg.timecard_day_id IS NULL
                              AND ig.eor_id = @P_Eor_Id
                              AND (@P_Invoice_Group_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_To))
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT project_id
                                                            FROM   #tmp_project_id)))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (@P_Work_Date_From IS NULL
                                    OR (tcg.work_start_date >= @P_Work_Date_From
                                        AND tcg.work_start_date <= @P_Work_Date_To))
                              AND (@P_Check_Date_From IS NULL
                                    OR (ps.pay_date >= @P_Check_Date_From
                                        AND ps.pay_date <= @P_Check_Date_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_From IS NOT NULL
                                         AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                         OR (@P_Invoice_From IS NOT NULL
                                             AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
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
                   FROM       #tmp_rate_group_tch_id
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Rate_Group_Tch_Id.timecard_header_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                        AND tcg.is_deleted = 0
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
                   WHERE      ig.eor_id = @P_Eor_Id
                              --AND tcg.Is_Vacation = 0 
                              AND (tcg.is_fringeable = 1)
                              AND (@P_Invoice_Group_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_To))
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT project_id
                                                            FROM   #tmp_project_id)))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (@P_Work_Date_From IS NULL
                                    OR (tcg.expense_date >= @P_Work_Date_From
                                        AND tcg.expense_date <= @P_Work_Date_To))
                              AND (@P_Check_Date_From IS NULL
                                    OR (ps.pay_date >= @P_Check_Date_From
                                        AND ps.pay_date <= @P_Check_Date_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_From IS NOT NULL
                                         AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                         OR (@P_Invoice_From IS NOT NULL
                                             AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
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
                    FROM       #tmp_rate_group_tch_id
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Rate_Group_Tch_Id.timecard_header_id
                                                                 AND tch.is_deleted = 0
                    INNER JOIN CapsPay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                      AND pb.is_deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                              AND ig.is_deleted = 0
                    INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                           AND tcg.is_deleted = 0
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
                    WHERE      ig.eor_id = @P_Eor_Id
                               --AND tcg.Is_Vacation = 0
                               AND (@P_Invoice_Group_From IS NULL
                                     OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                         AND ig.invoice_group_id <= @P_Invoice_Group_To))
                               AND (@P_Invoice_From IS NULL
                                     OR (inv.invoice_num >= @P_Invoice_From
                                         AND inv.invoice_num <= @P_Invoice_To))
                               AND (@P_Batch_To IS NULL
                                     OR (pb.batch_id >= @P_Batch_To
                                         AND pb.batch_id <= @P_Batch_To))
                               AND (@P_Office IS NULL
                                     OR (ofc.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (cl.client_id IN (SELECT client_id
                                                          FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (proj.project_id IN (SELECT project_id
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (ig.pay_date >= @P_Invoice_Date_From
                                         AND ig.pay_date <= @P_Invoice_Date_To))
                               AND (@P_Work_Date_From IS NULL
                                     OR (tcg.other_pay_date >= @P_Work_Date_From
                                         AND tcg.other_pay_date <= @P_Work_Date_To))
                               AND (@P_Check_Date_From IS NULL
                                     OR (ps.pay_date >= @P_Check_Date_From
                                         AND ps.pay_date <= @P_Check_Date_To))
                               AND (@P_Union_Local_Id_From IS NULL
                                     OR (un.union_local_id IN (SELECT union_local_id
                                                               FROM   #tmp_union_local_id)))
                               AND (@P_Work_State_From IS NULL
                                     OR (tcg.work_state IN (SELECT work_state_id
                                                            FROM   #tmp_work_state_id)))
                               AND (@P_Contract_Id_From IS NULL
                                     OR (cont.contract_id IN (SELECT contract_id
                                                              FROM   #tmp_contract_id)))
                               AND ((@P_Show_Adjustment = 0
                                     AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                     OR (@P_Show_Adjustment = 2
                                         AND pb.batch_type = 'Adjustment') -- adjustments only
                                     OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                   )
                               AND (ig.is_sent_to_accounting = 1
                                     OR ((@P_Invoice_Group_From IS NOT NULL
                                          AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                          OR (@P_Invoice_From IS NOT NULL
                                              AND @P_Invoice_From = @P_Invoice_To)
                                          OR (@P_Batch_To IS NOT NULL
                                              AND @P_Batch_To = @P_Batch_To)))
        END;
	  ELSE IF(@P_Is_Gtn=1)
		BEGIN			 
            INSERT INTO #tmp_gross_lines_details            
                   --Gross 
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
                   FROM       CapsPay.Pr_Invoice_Group ig
                   INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                             AND tcd.is_deleted = 0
                   INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg WITH (NOEXPAND)  ON tcg.timecard_day_id = tcd.timecard_day_id
                                                               AND tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                          AND cont.is_deleted = 0
                   INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                           AND un.is_deleted = 0
                   INNER JOIN  CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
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
                   INNER JOIN  CapsPay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE       (tcg.is_pensionable = 1
                                    OR (pt.is_vacation = 0
                                         OR isnull(tcg.pay_type_code, '') = 'FR-VAC'))
                              AND (isnull(tcd.work_status, '') NOT IN ('SICK', 'SICK PAY', 'VACATION')
                                    OR tcg.pay_type NOT IN ('SICK', '383', '201'))
                              AND ig.invoice_group_id = @P_Invoice_Group_From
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
                   FROM       CapsPay.Pr_Invoice_Group ig
                   INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                        AND tcg.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                          AND cont.is_deleted = 0
                   INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                           AND un.is_deleted = 0
                   INNER JOIN  CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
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
                   INNER JOIN  CapsPay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE      (tcg.is_fringeable = 1)
                              AND ig.invoice_group_id = @P_Invoice_Group_From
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
                    FROM       CapsPay.Pr_Invoice_Group ig
                    INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                      AND pb.is_deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                 AND tch.is_deleted = 0
                    INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                           AND tcg.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                       AND cl.is_deleted = 0
                    INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                           AND cont.is_deleted = 0
                    INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                            AND un.is_deleted = 0
                    INNER JOIN  CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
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
                    INNER JOIN  CapsPay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                              AND tt.is_deleted = 0
                    LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                             AND tcha.is_deleted = 0
                    WHERE      ig.invoice_group_id = @P_Invoice_Group_From
	  END
      ELSE
        BEGIN
						 
            INSERT INTO #tmp_gross_lines_details
                   --Gross 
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
                   FROM       CapsPay.Pr_Invoice_Group ig
                   INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                             AND tcd.is_deleted = 0
                   INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg  WITH (NOEXPAND) ON tcg.timecard_day_id = tcd.timecard_day_id
                                                               AND tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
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
                   WHERE      ig.eor_id = @P_Eor_Id
                              AND (tcg.is_pensionable = 1
                                    OR (pt.is_vacation = 0
                                         OR isnull(tcg.pay_type_code, '') = 'FR-VAC'))
                              AND (isnull(tcd.work_status, '') NOT IN ('SICK', 'SICK PAY', 'VACATION')
                                    OR tcg.pay_type NOT IN ('SICK', '383', '201'))
                              AND (@P_Invoice_Group_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_To))
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT project_id
                                                            FROM   #tmp_project_id)))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (@P_Work_Date_From IS NULL
                                    OR (tcg.work_start_date >= @P_Work_Date_From
                                        AND tcg.work_start_date <= @P_Work_Date_To))
                              AND (@P_Check_Date_From IS NULL
                                    OR (ps.pay_date >= @P_Check_Date_From
                                        AND ps.pay_date <= @P_Check_Date_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_From IS NOT NULL
                                         AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                         OR (@P_Invoice_From IS NOT NULL
                                             AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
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
                   FROM       CapsPay.Pr_Invoice_Group ig
                   INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg  WITH (NOEXPAND) ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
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
                   WHERE      tcg.timecard_day_id IS NULL
                              --AND tcg.Is_Vacationable = 0
                              AND ig.eor_id = @P_Eor_Id
                              AND (@P_Invoice_Group_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_To))
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT project_id
                                                            FROM   #tmp_project_id)))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (@P_Work_Date_From IS NULL
                                    OR (tcg.work_start_date >= @P_Work_Date_From
                                        AND tcg.work_start_date <= @P_Work_Date_To))
                              AND (@P_Check_Date_From IS NULL
                                    OR (ps.pay_date >= @P_Check_Date_From
                                        AND ps.pay_date <= @P_Check_Date_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_From IS NOT NULL
                                         AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                         OR (@P_Invoice_From IS NOT NULL
                                             AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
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
                   FROM       CapsPay.Pr_Invoice_Group ig
                   INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                        AND tcg.is_deleted = 0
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
                   WHERE      ig.eor_id = @P_Eor_Id
                              --AND tcg.Is_Vacation = 0
                              AND (tcg.is_fringeable = 1)
                              AND (@P_Invoice_Group_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_To))
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT project_id
                                                            FROM   #tmp_project_id)))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (@P_Work_Date_From IS NULL
                                    OR (tcg.expense_date >= @P_Work_Date_From
                                        AND tcg.expense_date <= @P_Work_Date_To))
                              AND (@P_Check_Date_From IS NULL
                                    OR (ps.pay_date >= @P_Check_Date_From
                                        AND ps.pay_date <= @P_Check_Date_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_From IS NOT NULL
                                         AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                         OR (@P_Invoice_From IS NOT NULL
                                             AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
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
                    FROM       CapsPay.Pr_Invoice_Group ig
                    INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                      AND pb.is_deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                 AND tch.is_deleted = 0
                    INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                           AND tcg.is_deleted = 0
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
                    WHERE      ig.eor_id = @P_Eor_Id
                               --AND tcg.Is_Vacation = 0
                               AND pt.is_fringeable = 1
                               AND (@P_Invoice_Group_From IS NULL
                                     OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                         AND ig.invoice_group_id <= @P_Invoice_Group_To))
                               AND (@P_Invoice_From IS NULL
                                     OR (inv.invoice_num >= @P_Invoice_From
                                         AND inv.invoice_num <= @P_Invoice_To))
                               AND (@P_Batch_To IS NULL
                                     OR (pb.batch_id >= @P_Batch_To
                                         AND pb.batch_id <= @P_Batch_To))
                               AND (@P_Office IS NULL
                                     OR (ofc.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (cl.client_id IN (SELECT client_id
                                                          FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (proj.project_id IN (SELECT project_id
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (ig.pay_date >= @P_Invoice_Date_From
                                         AND ig.pay_date <= @P_Invoice_Date_To))
                               AND (@P_Work_Date_From IS NULL
                                     OR (tcg.other_pay_date >= @P_Work_Date_From
                                         AND tcg.other_pay_date <= @P_Work_Date_To))
                               AND (@P_Check_Date_From IS NULL
                                     OR (ps.pay_date >= @P_Check_Date_From
                                         AND ps.pay_date <= @P_Check_Date_To))
                               AND (@P_Union_Local_Id_From IS NULL
                                     OR (un.union_local_id IN (SELECT union_local_id
                                                               FROM   #tmp_union_local_id)))
                               AND (@P_Work_State_From IS NULL
                                     OR (tcg.work_state IN (SELECT work_state_id
                                                            FROM   #tmp_work_state_id)))
                               AND (@P_Contract_Id_From IS NULL
                                     OR (cont.contract_id IN (SELECT contract_id
                                                              FROM   #tmp_contract_id)))
                               AND ((@P_Show_Adjustment = 0
                                     AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                     OR (@P_Show_Adjustment = 2
                                         AND pb.batch_type = 'Adjustment') -- adjustments only
                                     OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                   )
                               AND (ig.is_sent_to_accounting = 1
                                     OR ((@P_Invoice_Group_From IS NOT NULL
                                          AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                          OR (@P_Invoice_From IS NOT NULL
                                              AND @P_Invoice_From = @P_Invoice_To)
                                          OR (@P_Batch_To IS NOT NULL
                                              AND @P_Batch_To = @P_Batch_To)))
		
        END;

		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    2, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
		IF NOT EXISTS(SELECT 1 FROM #tmp_gross_lines_details)
		RETURN;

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
		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    3, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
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
				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    4, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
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
				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    5, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
      SELECT DISTINCT
             t.invoice_num,
             STUFF((SELECT DISTINCT
                           concat(',', i.batch_id)
                    FROM   #tmp_gross_lines i
                    WHERE  i.invoice_num = t.invoice_num
                    FOR XML PATH('')), 1, 1, '') AS batch_id
      INTO   #tmp_inv_batches
      FROM   #tmp_gross_lines t;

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

				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    6, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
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

				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    7, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
      CREATE INDEX Ix_#tmp_max_fringe_effective_date
        ON #tmp_max_fringe_effective_date ( timecard_header_id, timecard_day_id );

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
      INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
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

				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    7.1, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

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


				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    7.2, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
      SELECT     invoice_num,
                 batch_id,
                 union_local_id,
                 contract_id,
                 eor_employee_id,
                 Schedule_Occupation_Id,
                 is_dga,
                 SUM(pension_hours) AS pension_hours,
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

				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    8, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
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
	  				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    8.1, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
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

      SET @V_Pay_Sheets = (SELECT COUNT(*)
                           FROM   #tmp_work_dates);

      WHILE @J <= @V_Pay_Sheets
        BEGIN
            SELECT @V_Min_Work_Date = min_work_date,
                   @V_Max_Work_Date = max_work_date
            FROM   #tmp_work_dates
            WHERE  rownum = @J;

            SET @V_Date_Diff = DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date);

            WHILE @I <= @V_Date_Diff
              BEGIN
                  INSERT INTO #generic_gross_dates_stuff
                  SELECT DISTINCT
                         aggregate_by,
                         eor_employee_id,
                         schedule_occupation_id,
                         fringe_effective_date,
                         DATEADD(DAY, @I, @V_Min_Work_Date),
                         DATEADD(DAY, @I, @V_Max_Work_Date),
                         DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
                  FROM   #tmp_work_dates
                  WHERE  rownum = @J;

                  SET @I = @I + 1;
              END;

            SET @I = 0;
            SET @J = @J + 1;
        END;
						INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    8.2, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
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

				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    9, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
      ---------------------------------------------------------------------------------------
	  --DECLARE @sql NVARCHAR(max)
DECLARE @sql1 NVARCHAR(max)
DECLARE @sql2 NVARCHAR(max)
DECLARE @sql3 NVARCHAR(max)
DECLARE @sql4 NVARCHAR(max)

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

				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    9.1, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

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

						  		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    10, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
      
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

						  		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    10.1, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
	 --fringes and deductions
     SET @sql=N'with cte as( 
             SELECT     tchk.timecard_header_id,
                        tchk.invoice_num,
                        tchk.batch_id,
                        tchk.eor_employee_id,
                        tcf.schedule_occupation_id as Schedule_Occupation_Id,
                        0.00 AS union_dues,
                        iif(fr_type.is_401k = 1, tcf.fringe_amount, 0.00) AS [401k],
                        iif(fr_type.fringe_sub_type LIKE ''%IAP%'', tcf.fringe_amount, 0.00) AS iap_amount,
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
                                                 AND lkp.lookup_name = ''RATE_TYPE''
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
                          OR (fr_type.fringe_type = ''LEGEDUC''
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
                         iif(((UPPER(ded_class.description) LIKE ''%UNION DUES%''
                                OR ded_type.description LIKE ''%UNION DUES%'')
                              AND isnull(ded_type.deduction_type, '''') NOT LIKE ''%LEGEDUC%''), isnull(tc_ded.amount, 0.00), 0.00) AS union_dues,
                         iif((UPPER(ded_class.description) LIKE ''%401K%''
                               OR ded_type.description LIKE ''%401k%''), isnull(tc_ded.amount, 0.00), 0.00) AS [401k],
                         0.00 AS iap_amount,
                         isnull(tcha.is_negative_adjustment, 0),
                         0 AS is_dga,
                         max_fringe_effective_date.fringe_effective_date,
                         iif(isnull(ded_type.deduction_type, '''') LIKE ''%LEGEDUC%'', isnull(tc_ded.amount, 0.00), 0.00) AS leg_edu,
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
                           AND max_fringe_effective_date.contract_id = isnull(ucon.contract_id,
                                                                       max_tcg_sched_occ.contract_id)
                           AND max_fringe_effective_date.union_local_id = isnull(ucon.union_local_id,
                                                                          max_tcg_sched_occ.union_local_id)) insert INTO #tmp_ded
			 SELECT timecard_header_id,
             invoice_num,
             batch_id,
             eor_employee_id,
             schedule_occupation_id,
             SUM(union_dues) AS union_dues,
             SUM([401k]) AS [401k],
             SUM(iap_amount) AS iap_amount,
             is_negative_adjustment,
             is_dga,
             fringe_effective_date,
             SUM(leg_edu) AS leg_edu,
             contractid,
             unionid from cte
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
        unionid'

			 --SET @sql4=@sql+@sql1+@sql2+@sql3

 EXECUTE sp_executesql @sql 

 		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    11, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

      SELECT     gross.*,
                 d.union_dues AS dues,
                 [d].[401k] AS deductions_401k,
                 iap_amount AS IAP,
                 d.leg_edu AS leg_edu
      INTO       #tmp_gross_results
      FROM       (SELECT '01-empdtl' AS record_type,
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
                         SUM(g_hours) AS pay_units,
                         SUM(g_gross) AS pay_amount,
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
                         + COUNT(DISTINCT non_range_work_days) AS emp_days,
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
                   tcg.union_local_id) gross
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


		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    12, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
      /*      SELECT timecard_header_id,
                   schedule_occupation_id,
                   is_dga,
                   MAX(other_fringe_quantity) AS Other_fringe_quantity
            INTO   #tmp_fr_quantity_Other
            FROM   (SELECT     tcf.timecard_header_id,
                               tcf.schedule_occupation_id,
                               --tcd.Timecard_Day_Id ,
                               iif((frl.is_incl_vacation = 1
                                    AND frl.is_incl_holiday = 0
                                    AND frl.is_incl_gross = 0), 1, 0) AS is_dga,
                               SUM(tcf.fringe_quantity) AS Other_fringe_quantity
                    FROM       CapsPay.Tc_Fringe tcf
                    JOIN       (SELECT DISTINCT
                                       timecard_header_id
                                FROM   #tmp_gross_results) tcg ON tcg.timecard_header_id = tcf.timecard_header_id
                    JOIN       CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tcf.timecard_header_id
                                                              AND tcd.timecard_day_id = tcf.timecard_day_id
                                                              AND tcd.is_deleted = 0
                    INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                             AND frl.is_deleted = 0
                    INNER JOIN CapsPay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
                                                             AND frt.is_deleted = 0
                    INNER JOIN CapsPay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = frl.fr_fringe_rule_id
                                                            AND fr.is_deleted = 0
                    WHERE      tcf.is_deleted = 0
                               AND tcf.multiplier_code != 'SCHWG'
                               AND (tcf.multiplier_code NOT LIKE 'GROSS%'
                                     OR tcf.multiplier_code LIKE 'GROSSPEN%')
                    --AND tcf.Calc_By NOT LIKE 'FLAT%'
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
                     tcf.timecard_header_id,
                     iif((frl.is_incl_vacation = 1
                          AND frl.is_incl_holiday = 0
                          AND frl.is_incl_gross = 0), 1, 0)) AS a
            GROUP  BY
              timecard_header_id,
              schedule_occupation_id,
              is_dga;
      
            SELECT timecard_header_id,
                   schedule_occupation_id,
                   is_dga,
                   MAX(schwg_fringe_quantity) AS SCHWG_fringe_quantity
            INTO   #tmp_fr_quantity_SCHWG
            FROM   (SELECT     tcf.timecard_header_id,
                               tcf.schedule_occupation_id,
                               --tcd.Timecard_Day_Id ,
                               iif((frl.is_incl_vacation = 1
                                    AND frl.is_incl_holiday = 0
                                    AND frl.is_incl_gross = 0), 1, 0) AS is_dga,
                               SUM(tcf.fringe_quantity) AS SCHWG_fringe_quantity
                    FROM       CapsPay.Tc_Fringe tcf
                    JOIN       (SELECT DISTINCT
                                       timecard_header_id
                                FROM   #tmp_gross_results) tcg ON tcg.timecard_header_id = tcf.timecard_header_id
                    JOIN       CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tcf.timecard_header_id
                                                              AND tcd.timecard_day_id = tcf.timecard_day_id
                                                              AND tcd.is_deleted = 0
                    INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                             AND frl.is_deleted = 0
                    INNER JOIN CapsPay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
                                                             AND frt.is_deleted = 0
                    INNER JOIN CapsPay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = frl.fr_fringe_rule_id
                                                            AND fr.is_deleted = 0
                    WHERE      tcf.is_deleted = 0
                               AND tcf.multiplier_code = 'SCHWG'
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
                     tcf.timecard_header_id,
                     iif((frl.is_incl_vacation = 1
                          AND frl.is_incl_holiday = 0
                          AND frl.is_incl_gross = 0), 1, 0)) AS a
            GROUP  BY
              timecard_header_id,
              schedule_occupation_id,
              is_dga;*/
      SELECT timecard_header_id,
             schedule_occupation_id,
             is_dga,
             MAX(gross_fringe_quantity) AS GROSS_fringe_quantity
      INTO   #tmp_fr_quantity_GROSS
      FROM   (SELECT     tcf.timecard_header_id,
                         tcf.schedule_occupation_id,
                         --tcd.Timecard_Day_Id ,
                         iif((frl.is_incl_vacation = 1
                              AND frl.is_incl_holiday = 0
                              AND frl.is_incl_gross = 0), 1, 0) AS is_dga,
                         SUM(tcf.fringe_quantity) AS GROSS_fringe_quantity
              FROM       CapsPay.Tc_Fringe tcf
              JOIN       (SELECT DISTINCT
                                 timecard_header_id
                          FROM   #tmp_gross_results) tcg ON tcg.timecard_header_id = tcf.timecard_header_id
              JOIN       CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tcf.timecard_header_id
                                                        AND tcd.timecard_day_id = tcf.timecard_day_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                       --AND frl.is_deleted = 0
              INNER JOIN CapsPay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
                                                       AND frt.is_deleted = 0
              INNER JOIN CapsPay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = frl.fr_fringe_rule_id
                                                      AND fr.is_deleted = 0
              WHERE      tcf.is_deleted = 0
              AND tcf.multiplier_code IN('GROSS','SCHWG','GROSSPEN')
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
               tcf.timecard_header_id,
               iif((frl.is_incl_vacation = 1
                    AND frl.is_incl_holiday = 0
                    AND frl.is_incl_gross = 0), 1, 0)) AS a
      GROUP  BY
        timecard_header_id,
        schedule_occupation_id,
        is_dga;

				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    13, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

      /*      UPDATE Tcg
            SET    pay_amount = isnull(other_fringe_quantity, Tcg.pay_amount)
            FROM   #tmp_gross_results tcg
                   INNER JOIN (SELECT timecard_header_id,
                                      schedule_occupation_id,
                                      SUM(other_fringe_quantity) AS other_fringe_quantity
                               FROM   #tmp_fr_quantity_Other
                               WHERE  is_dga = 0
                               GROUP  BY
                                timecard_header_id,
                                schedule_occupation_id) tf ON tf.timecard_header_id = tcg.timecard_header_id
                                                              AND tf.schedule_occupation_id = tcg.schedule_occupation_id;*/
      UPDATE Tcg
      SET    pay_amount = iif(isnull(tf.gross_fringe_quantity, 0) != 0, tf.gross_fringe_quantity, Tcg.pay_amount)
      FROM   #tmp_gross_results tcg
             INNER JOIN (SELECT timecard_header_id,
                                schedule_occupation_id,
                                MAX(gross_fringe_quantity) AS gross_fringe_quantity
                         FROM   #tmp_fr_quantity_GROSS
                         WHERE  is_dga = 0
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
                         WHERE  is_dga = 0
                         GROUP  BY
                           timecard_header_id,
                           schedule_occupation_id
                         HAVING
                           MAX(gross_fringe_quantity) < 0) tf ON tf.timecard_header_id = tcg.timecard_header_id
                                                                 AND tf.schedule_occupation_id = tcg.schedule_occupation_id;

	
      /*      UPDATE Tcg
            SET    pay_amount = iif(isnull(tf.schwg_fringe_quantity, 0) != 0, tf.schwg_fringe_quantity, Tcg.pay_amount)
            FROM   #tmp_gross_results tcg
                   INNER JOIN (SELECT timecard_header_id,
                                      schedule_occupation_id,
                                      SUM(schwg_fringe_quantity) AS schwg_fringe_quantity
                               FROM   #tmp_fr_quantity_SCHWG
                               WHERE  is_dga = 0
                               GROUP  BY
                                timecard_header_id,
                                schedule_occupation_id) tf ON tf.timecard_header_id = tcg.timecard_header_id
                                                              AND tf.schedule_occupation_id = tcg.schedule_occupation_id;*/
      
	  		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    14, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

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
			   		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    15, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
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
		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    16, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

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
                 iif(tcf.calc_by = '%', tcf.fringe_rate * 100, tcf.fringe_rate) AS display_rate,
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
				 pb.Batch_Id AS batchid
				 INTO #tmp_fringe_results_details_sub1				 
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

		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    16.1, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    10347  -- Created_By - varchar(50)
    )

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
                 tchtk.display_rate,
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
                 max_fringe_effective_date.fringe_effective_date AS fringe_effective_date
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

		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    16.2, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    10347  -- Created_By - varchar(50)
    )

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
                 SUM(pension_days) AS pension_days,
                 SUM(pension_hours) AS pension_hours,
                 SUM(pension_gross) AS pension_gross,
                 SUM(Fringe_Quantity) AS Fringe_Quantity,
                 SUM(fringe_amount) AS fringe_amount,
                 rate_group,
                 benefit_group,
                 work_dates,
                 Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 dues,
                 deductions_401k,
                 IAP,
                 fringe_effective_date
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
                 IAP,
                 fringe_effective_date
				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    17, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )
      SELECT *
      INTO   #tmp_results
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
                       SUM(pay_units) AS pay_units,
                       SUM(pay_amount) AS pay_amount,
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
                       SUM(pension_days) AS pension_days,
                       SUM(pension_hours) AS pension_hours,
                       SUM(pension_gross) AS pension_gross,
                       SUM(fringe_quantity) AS fringe_quantity,
                       SUM(fringe_amount) AS fringe_amount,
                       rate_group,
                       benefit_group,
                       work_dates,
                       is_negative_adjustment,
                       SUM(dues) AS dues,
                       SUM(deductions_401k) AS deductions_401k,
                       SUM(iap) AS IAP,
                       tcg.fringe_effective_date,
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
               tcg.fringe_effective_date,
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
      WHERE  tcfp.pension_hours IS NOT NULL;

	  		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    18, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

  /*	  
  UPDATE #tmp_results
  SET    pay_amount = tcfp.pension_gross
  FROM   #tmp_results tcg
       INNER JOIN #tmp_fringe_pension_gross tcfp ON tcfp.batch_id = tcg.batch_id
                                                    AND tcfp.eor_employee_id = tcg.eor_employee_id
                                                    AND tcfp.invoice_num = tcg.invoice_num
                                                    AND tcfp.is_negative_adjustment = tcg.is_negative_adjustment
                                                    AND tcfp.schedule_occupation_id = tcg.schedule_occupation_id
                                                    AND tcfp.contract_id = tcg.contract_id
                                                    AND tcfp.union_local_id = tcg.union_local_id
  WHERE  ISNULL(tcfp.pension_gross,0)!=0 AND ISNULL(tcg.pay_amount,0)!=0
  AND ISNULL(tcfp.pension_gross,0)!=ISNULL(tcg.pay_amount,0)
  AND record_type = '01-empdtl'*/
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

 		INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    18.1, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

      SET @V_Fring_Count = (SELECT COUNT(invoice_num)
                            FROM   #tmp_results
                            WHERE  record_type = '02-feedtot');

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
        benefit_group,
        rate_group,
        aggregate_by,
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
        fringe_type_desc;

				INSERT INTO CapsPay.API_Log
(
    Method_Name,
    Step,
    Msg,
    Created_On,
    Created_By
)
VALUES
(   'rp_union_new_2', -- Method_Name - varchar(1000)
    1, -- Step - varchar(1000)
    19, -- Msg - varchar(max)
    GETDATE(), -- Created_On - datetime
    @P_User_Id  -- Created_By - varchar(50)
    )

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

      IF OBJECT_ID('tempdb..#tmp_tch_keys') IS NOT NULL
        DROP TABLE #tmp_tch_keys;

      IF OBJECT_ID('tempdb..#tmp_fringes') IS NOT NULL
        DROP TABLE #tmp_fringes;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      IF OBJECT_ID('tempdb..#tmp_work_dates') IS NOT NULL
        DROP TABLE #tmp_work_dates;

      IF OBJECT_ID('tempdb..#tmp_work_dates') IS NOT NULL
        DROP TABLE #tmp_work_dates;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_rownum_unc_max_effective_rg') IS NOT NULL
        DROP TABLE #tmp_rownum_unc_max_effective_rg;

      IF OBJECT_ID('tempdb..#tmp_max_union_effective_date') IS NOT NULL
        DROP TABLE #tmp_max_union_effective_date;

      IF OBJECT_ID('tempdb..#tmp_max_fringe_effective_date') IS NOT NULL
        DROP TABLE #tmp_max_fringe_effective_date;

      IF OBJECT_ID('tempdb..#tmp_fringe_pension_hours') IS NOT NULL
        DROP TABLE #tmp_fringe_pension_hours;

      IF OBJECT_ID('tempdb..#tmp_fringe_pension_gross') IS NOT NULL
        DROP TABLE #tmp_fringe_pension_gross;

      IF OBJECT_ID('tempdb..#tmp_gross_results') IS NOT NULL
        DROP TABLE #tmp_gross_results;

      IF OBJECT_ID('tempdb..#tmp_fringe_results') IS NOT NULL
        DROP TABLE #tmp_fringe_results;

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id;

      IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
        DROP TABLE #tmp_rate_group_id;

      IF OBJECT_ID('tempdb..#tmp_fringe_effective_date') IS NOT NULL
        DROP TABLE #tmp_fringe_effective_date;

      IF OBJECT_ID('tempdb..#tmp_inv_batches') IS NOT NULL
        DROP TABLE #tmp_inv_batches;

      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff;

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff;

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2;

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3;

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4;

      IF OBJECT_ID('tempdb..#tmp_ded') IS NOT NULL
        DROP TABLE #tmp_ded;
	
	IF OBJECT_ID('tempdb..#tmp_fr_quantity_GROSS') IS NOT NULL
	drop table #tmp_fr_quantity_GROSS
	IF OBJECT_ID('tempdb..#sql_1') IS NOT NULL
	drop table #sql_1
	IF OBJECT_ID('tempdb..#sql_2') IS NOT NULL
	drop table #sql_2
	IF OBJECT_ID('tempdb..#sql_3') IS NOT NULL
	drop table #sql_3
	
  END;