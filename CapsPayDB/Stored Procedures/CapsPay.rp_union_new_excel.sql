SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_union_new_excel] @P_Office              TINYINT,
                                                @P_Client_Id           VARCHAR(MAX),
                                                @P_Project_Id          VARCHAR(MAX),
                                                @P_Invoice_From        BIGINT,
                                                @P_Invoice_To          BIGINT,
                                                @P_Batch_From          BIGINT,
                                                @P_Batch_To            BIGINT,
                                                @P_Union_Local_Id_From VARCHAR(Max),
                                                @P_Contract_Id_From    VARCHAR(Max),
                                                @P_Ssn_From            VARCHAR(12),
                                                @P_Ssn_To              VARCHAR(12),
                                                @P_Work_State_From     VARCHAR(Max),
                                                @P_Rate_Group_From     VARCHAR(Max),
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
                                                @P_Rpt_Format          VARCHAR(20),
                                                @P_User_Id             INT,
                                                @P_Eor_Id              TINYINT
AS
    BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Param_String VARCHAR(8000)
      DECLARE @V_Office_From VARCHAR(100)
      DECLARE @V_User_Name VARCHAR(200)
      DECLARE @V_Logo_Path VARCHAR(8000)
      DECLARE @V_Corp_Name VARCHAR(200)
      DECLARE @V_Report_Title VARCHAR(200)
      DECLARE @V_Pay_Sheets INT
      DECLARE @V_Min_Work_Date DATE
      DECLARE @V_Max_Work_Date DATE
      DECLARE @V_Date_Diff INT
      DECLARE @I INT=0
      DECLARE @J INT=0
      DECLARE @Sql NVARCHAR(Max)
      DECLARE @V_Delimiter VARCHAR(10)=','

      --Disabled running report only with rate groups
      IF (@P_Office IS NULL
          AND @P_Client_Id IS NULL
          AND @P_Project_Id IS NULL
          AND @P_Invoice_From IS NULL
          AND @P_Invoice_To IS NULL
          AND @P_Batch_From IS NULL
          AND @P_Batch_To IS NULL
          AND @P_Union_Local_Id_From IS NULL
          AND @P_Contract_Id_From IS NULL
          AND @P_Work_State_From IS NULL
          AND @P_Rate_Group_From IS NOT NULL
          AND @P_Invoice_Date_From IS NULL
          AND @P_Invoice_Date_To IS NULL
          AND @P_Check_Date_From IS NULL
          AND @P_Check_Date_To IS NULL
          AND @P_Work_Date_From IS NULL
          AND @P_Work_Date_To IS NULL)
        BEGIN
            RETURN;
        END

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application (or DB verify)
        BEGIN
            SET @P_Eor_Id = '57'
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = '87420'
            SET @P_Batch_To = '87420'
            SET @P_Union_Local_Id_From = NULL
            SET @P_Contract_Id_From = NULL
            SET @P_Work_State_From = NULL
            SET @P_Rate_Group_From = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Sort_By = 'SSN'
            SET @P_Show_Adjustment = 1
            SET @P_Aggregate_By = 'Invoice'
            SET @P_User_Id =(SELECT security_user_id
                             FROM   Capspay.Sys_Security_User
                             WHERE  user_id = 'manusd'
                                    AND is_deleted = 0)
        END

      --Handling empty string and zeoroes
      IF @P_Office = ''
        SET @P_Office = NULL;

      IF @P_Client_Id = ''
        SET @P_Client_Id = NULL;

      IF @P_Project_Id = ''
        SET @P_Project_Id = NULL;

      IF @P_Ssn_From = ''
        SET @P_Ssn_From = NULL;

      IF @P_Ssn_To = ''
        SET @P_Ssn_To = NULL;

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

      IF @P_Contract_Id_From = ''
        SET @P_Contract_Id_From = NULL;

      IF @P_Work_State_From = ''
        SET @P_Work_State_From = NULL;

      IF @P_Rate_Group_From = ''
        SET @P_Rate_Group_From = NULL;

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
      IF @P_Ssn_To IS NULL
        SET @P_Ssn_To=@P_Ssn_From

      IF @P_Invoice_To IS NULL
        SET @P_Invoice_To=@P_Invoice_From

      IF @P_Batch_To IS NULL
        SET @P_Batch_To=@P_Batch_From

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      IF @P_Sort_By IS NULL
        SET @P_Sort_By = 'SSN'

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice'

      IF @P_Show_Adjustment IS NULL
        SET @P_Show_Adjustment = 0 -- include

      -- Temp tables
      --	tables created in called SP
      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_tch_keys') IS NOT NULL
        DROP TABLE #tmp_tch_keys

      IF OBJECT_ID('tempdb..#tmp_fringes') IS NOT NULL
        DROP TABLE #tmp_fringes

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      IF OBJECT_ID('tempdb..#tmp_work_dates') IS NOT NULL
        DROP TABLE #tmp_work_dates

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id

      IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
        DROP TABLE #tmp_rate_group_id

      IF OBJECT_ID('tempdb..#tmp_fringe_effective_date') IS NOT NULL
        DROP TABLE #tmp_fringe_effective_date

      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      IF OBJECT_ID('tempdb..#tmp_ded') IS NOT NULL
        DROP TABLE #tmp_ded

      IF OBJECT_ID('tempdb..#tmp_inv_batches') IS NOT NULL
        DROP TABLE #tmp_inv_batches

      IF OBJECT_ID('tempdb..#tmp_rownum_unc_max_effective_rg') IS NOT NULL
        DROP TABLE #tmp_rownum_unc_max_effective_rg

      IF OBJECT_ID('tempdb..#tmp_max_union_effective_date') IS NOT NULL
        DROP TABLE #tmp_max_union_effective_date

      IF OBJECT_ID('tempdb..#tmp_max_fringe_effective_date') IS NOT NULL
        DROP TABLE #tmp_max_fringe_effective_date

      IF OBJECT_ID('tempdb..#tmp_fringe_pension_hours') IS NOT NULL
        DROP TABLE #tmp_fringe_pension_hours

      IF OBJECT_ID('tempdb..#tmp_gross_results') IS NOT NULL
        DROP TABLE #tmp_gross_results

      IF OBJECT_ID('tempdb..#tmp_fringe_results') IS NOT NULL
        DROP TABLE #tmp_fringe_results

      IF OBJECT_ID('tempdb..#tmp_fringe_types') IS NOT NULL
        DROP TABLE #tmp_fringe_types

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        )

      SET @Sql='INSERT INTO #tmp_union_local_id Select '
               + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        )

      SET @Sql='INSERT INTO #tmp_contract_id Select '
               + REPLACE(@P_Contract_Id_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_work_state_id
        (
           work_state_id VARCHAR(20)
        )

      SET @Sql='INSERT INTO #tmp_work_state_id Select '
               + ''''
               + REPLACE(@P_Work_State_From, ',', ''' UNION ALL SELECT ''')
               + ''''

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_rate_group_id
        (
           rate_group_id CHAR(20)
        )

      SET @Sql='INSERT INTO #tmp_rate_group_id Select '
               + ''''
               + REPLACE(@P_Rate_Group_From, ',', ''' UNION ALL SELECT ''')
               + ''''

      EXEC sp_executesql
        @Sql

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_String = ''

      IF @P_Office IS NOT NULL
        BEGIN
            SELECT @V_Office_From = process_center_name
            FROM   Capspay.Ax_Office
            WHERE  office_id = @P_Office;

            SET @V_Param_String = concat(@V_Param_String, 'Office: ', CONVERT(VARCHAR(Max), @V_Office_From))
            SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            concat(';', icl.am_customer_num)
                                                                                     FROM   Capspay.Cl_Client icl
                                                                                     JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                     ORDER  BY
                                                                                      concat(';', icl.am_customer_num)
                                                                                     FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Project: ', (SELECT DISTINCT
                                                                               STUFF((SELECT DISTINCT
                                                                                             concat(';', icl.proj_name)
                                                                                      FROM   Capspay.Cl_Project icl
                                                                                      JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                      ORDER  BY
                                                                                       concat(';', icl.proj_name)
                                                                                      FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice: ', CONVERT(VARCHAR(Max), @P_Invoice_From))

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(Max), @P_Invoice_To), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Batch: ', CONVERT(VARCHAR(Max), @P_Batch_From))

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(Max), @P_Batch_To), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Union_Local_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Union: ', (SELECT STUFF((SELECT DISTINCT
                                                                                           concat(';', ulc.union_id)
                                                                                    FROM   Capspay.Ax_Union_Local ulc
                                                                                    JOIN   #tmp_union_local_id tu ON tu.union_local_id = ulc.union_local_id
                                                                                    ORDER  BY
                                                                                     concat(';', ulc.union_id)
                                                                                    FOR Xml Path ('')), 1, 1, '') AS union_id), ';    ')
        END

      IF @P_Contract_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Contract: ', CONVERT(VARCHAR(Max), @P_Contract_Id_From))
        END

      IF @P_Work_State_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Work State: ', @P_Work_State_From)
        END

      IF @P_Rate_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Rate Group: ', @P_Rate_Group_From)
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Check Date: ', format(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Work Date: ', format(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @V_Param_String = concat(@V_Param_String, ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Show_Adjustment IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                          WHEN 0 THEN
                                                                            'Exclude'
                                                                          WHEN 1 THEN
                                                                            'Include'
                                                                          WHEN 2 THEN
                                                                            'Adjustments only'
                                                                        END), ';    ')

      --	---------------------------
      -- 	Temporary tables/globals
      --	---------------------------
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Logo_Path = (SELECT logo_path
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0)
      SET @V_Corp_Name = (SELECT corp_name
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0)
      SET @V_Report_Title = 'Monthly Union Report'

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmp_gross_lines
        (
           invoice_num            BIGINT,
           batch_id               BIGINT,
           --job_number             VARCHAR(20),
           --contract_type          VARCHAR(30),
           union_local_id         INT,
           description            VARCHAR(255),--union_description
           union_id               VARCHAR(20),
           contract_id            INT,
           contract_name          VARCHAR(128),
           --corp_name              VARCHAR(45),
           client_name            VARCHAR(100),
           proj_name              VARCHAR(45),
           pay_date               DATE,
           --process_center_name    VARCHAR(45),
           --fein_number            VARCHAR(10),
           eor_employee_id        INT,
           ssn                    VARCHAR(10),
           employee_name          VARCHAR(120),
           schedule_occupation_id INT,
           job_desc               VARCHAR(255),
           g_hours                DECIMAL(9, 2),
           g_gross                DECIMAL(20, 6),
		   Pensionalable_wages	  DECIMAL(20,6),
           --fed_id                 VARCHAR(11),
           --loan_out_corp_name     VARCHAR(45),
           work_start_date        DATE,
           work_end_date          DATE,
           --is_dga_vacation        BIT,
           timecard_header_id     BIGINT,
           hrc_range_work_days    INT,
           non_range_work_days    DATE,
           is_fringeable          BIT,
           is_union_ded           BIT,
           rate_group             VARCHAR(20),
           --benefit_group          VARCHAR(10),
           is_negative_adjustment BIT,
           --fringe_effective_date  DATE,
		   Location_Id			  VARCHAR(50),
		   Week_ending_date       DATE,
           row_num                INT
        )

      IF(@P_Rate_Group_From IS NOT NULL)
        BEGIN
            CREATE TABLE #tmp_rate_group_tch_id
              (
                 timecard_header_id BIGINT PRIMARY KEY
              )

            INSERT INTO #tmp_rate_group_tch_id
            SELECT DISTINCT
                   tch.timecard_header_id
            FROM   Capspay.Hg_Union_Contract_Benefit_Group bg
            JOIN   Capspay.Hg_Union_Contract uncont ON uncont.union_contract_id = bg.union_contract_id
                                                       AND uncont.is_deleted = 0
            JOIN   CapsPay.tc_timecard_gross tcg ON tcg.contract_id = uncont.contract_id
                                                    AND tcg.union_local_id = uncont.union_local_id
                                                    AND tcg.is_deleted = 0
            JOIN   Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                     AND tch.is_deleted = 0
            JOIN   #tmp_rate_group_id rg ON rg.rate_group_id = bg.rate_group
            WHERE  bg.is_deleted = 0
                   AND tch.timecard_header_id IS NOT NULL

            INSERT INTO #tmp_gross_lines
            SELECT *,
                   row_number()
                     OVER(
                       ORDER BY a.timecard_header_id) AS row_num
            FROM   (
                   --Gross 
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              cl.client_name,
                              proj.proj_name,
                              ps.pay_date,
							  ps.Eor_Employee_Id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              isnull(tcg.g_pension_hours, tcg.g_hours) AS g_hours,
                              tcg.g_gross,
							  IIF(tcg.Is_Pensionable=1,tcg.G_Gross,0) AS Pensionalable_wages,
                              tcg.work_start_date,
                              tcg.work_end_date,
                              tch.timecard_header_id,
                              iif(tt.timecard_type = 'HRC'
                                  AND tcg.work_end_date != tcg.work_start_date, DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                                                                                + 1, 0) AS hrc_range_work_days,
                              iif(((tt.timecard_type = 'HRC'
                                    AND tcg.work_end_date = tcg.work_start_date)
                                    OR tt.timecard_type != 'HRC'), tcg.work_start_date, NULL) AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              isnull(tcha.is_negative_adjustment, 0) AS is_negative_adjustment,
							  su_loc.loc_code AS  Location_Id,
							  IIF(tt.Timecard_Type='HRC',IIF(DATEPART(Dw, tcg.Work_End_Date) = 7, tcg.Work_End_Date, DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)),tcg.Work_End_Date)),DATEADD(DAY, 6, tch.Start_Of_Week)) AS Week_ending_date
                   FROM       #tmp_rate_group_tch_id
                   INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Rate_Group_Tch_Id.timecard_header_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                             AND tcd.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                               AND tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
				   INNER JOIN CapsPay.Su_Location su_loc ON tcg.Location_Id=su_loc.Location_Id
														AND su_loc.Is_Deleted=0
				   INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
																	  AND proj_loc.Is_Deleted=0
                   INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = COALESCE(tcg.contract_id, tch.contract_id)
                                                          AND cont.is_deleted = 0
                   INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = COALESCE(tcg.union_local_id, tch.union_local_id)
                                                           AND un.is_deleted = 0
                   LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                           AND occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE      ig.eor_id = @P_Eor_Id
                              --AND tcg.is_pensionable = 1
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT #tmp_Client_Id.client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT #tmp_Project_Id.project_id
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
                              AND (@P_Ssn_From IS NULL
                                    OR (ps.ssn >= @P_Ssn_From
                                        AND ps.ssn <= @P_Ssn_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT #tmp_Union_Local_Id.union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT #tmp_Work_State_Id.work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT #tmp_Contract_Id.contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
                   --Gross with timecard day null
                   UNION ALL
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              cl.client_name,
                              proj.proj_name,
                              ps.pay_date,
							  ps.Eor_Employee_Id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              isnull(tcg.g_pension_hours, tcg.g_hours) AS g_hours,
                              tcg.g_gross,
							  IIF(tcg.Is_Pensionable=1,tcg.G_Gross,0) AS Pensionalable_wages,
                              tcg.work_start_date,
                              tcg.work_end_date,
                              tch.timecard_header_id,
                              iif(tt.timecard_type = 'HRC'
                                  AND tcg.work_end_date != tcg.work_start_date, DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                                                                                + 1, 0) AS hrc_range_work_days,
                              iif(((tt.timecard_type = 'HRC'
                                    AND tcg.work_end_date = tcg.work_start_date)
                                    OR tt.timecard_type != 'HRC'), tcg.work_start_date, NULL) AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              isnull(tcha.is_negative_adjustment, 0),
							  su_loc.loc_code AS  Location_Id,
							  IIF(tt.Timecard_Type='HRC',IIF(DATEPART(Dw, tcg.Work_End_Date) = 7, tcg.Work_End_Date, DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)),tcg.Work_End_Date)),DATEADD(DAY, 6, tch.Start_Of_Week)) AS week_ending_date
                   FROM       #tmp_rate_group_tch_id
                   INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Rate_Group_Tch_Id.timecard_header_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
				   INNER JOIN CapsPay.Su_Location su_loc ON tcg.Location_Id=su_loc.Location_Id
														AND su_loc.Is_Deleted=0
				   INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
																	  AND proj_loc.Is_Deleted=0
                   INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = COALESCE(tcg.contract_id, tch.contract_id)
                                                          AND cont.is_deleted = 0
                   INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = COALESCE(tcg.union_local_id, tch.union_local_id)
                                                           AND un.is_deleted = 0
                   LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                           AND occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE      tcg.timecard_day_id IS NULL
                              --AND tcg.is_pensionable = 1
                              AND ig.eor_id = @P_Eor_Id
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT #tmp_Client_Id.client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT #tmp_Project_Id.project_id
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
                              AND (@P_Ssn_From IS NULL
                                    OR (ps.ssn >= @P_Ssn_From
                                        AND ps.ssn <= @P_Ssn_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT #tmp_Union_Local_Id.union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT #tmp_Work_State_Id.work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT #tmp_Contract_Id.contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
                   --Expenses
                   UNION ALL
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              cl.client_name,
                              proj.proj_name,
                              ps.pay_date,
							  ps.Eor_Employee_Id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              tcg.expense_quantity AS g_hours,
                              tcg.expense_amount,
							  0 AS Pensionalable_wages,
                              tcg.expense_date,
                              tcg.expense_date,
                              tch.timecard_header_id,
                              0 AS hrc_range_work_days,
                              tcg.expense_date AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              isnull(tcha.is_negative_adjustment, 0),
							  su_loc.loc_code AS  Location_Id,
							  '' AS week_ending_date
                   FROM       #tmp_rate_group_tch_id
                   INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Rate_Group_Tch_Id.timecard_header_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                             AND ig.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                        AND tcg.is_deleted = 0
				   INNER JOIN CapsPay.Su_Location su_loc ON tcg.Location_Id=su_loc.Location_Id
														AND su_loc.Is_Deleted=0
				   INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
																	  AND proj_loc.Is_Deleted=0
                   INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                          AND cont.is_deleted = 0
                   INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                           AND un.is_deleted = 0
                   LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                           AND occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE      ig.eor_id = @P_Eor_Id
                              AND tcg.is_fringeable = 1
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT #tmp_Client_Id.client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT #tmp_Project_Id.project_id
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
                              AND (@P_Ssn_From IS NULL
                                    OR (ps.ssn >= @P_Ssn_From
                                        AND ps.ssn <= @P_Ssn_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT #tmp_Union_Local_Id.union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT #tmp_Work_State_Id.work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT #tmp_Contract_Id.contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
                    --Other Pay
                    UNION ALL
                    SELECT     inv.invoice_num,
                               pb.batch_id,
                               un.union_local_id,
                               un.description,
                               un.union_id,
                               cont.contract_id,
                               cont.contract_name,
                               cl.client_name,
                               proj.proj_name,
                               ps.pay_date,
							   ps.Eor_Employee_Id,
                               emp_m.ssn,
                               concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                               sched_occ.schedule_occupation_id,
                               sched_occ.description AS job_desc,
                               tcg.other_pay_quantity AS g_hours,
                               tcg.other_pay_total_gross,
							   0 AS Pensionalable_wages,
                               tcg.other_pay_date,
                               tcg.other_pay_date,
                               tch.timecard_header_id,
                               0 AS hrc_range_work_days,
                               tcg.other_pay_date AS non_range_work_days,
                               pt.is_fringeable,
                               0 is_union_ded,
                               CONVERT(VARCHAR(100), NULL) AS rate_group,
                               isnull(tcha.is_negative_adjustment, 0),
							  '' AS  Location_Id,
							  '' AS week_ending_date
                    FROM       #tmp_rate_group_tch_id
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Rate_Group_Tch_Id.timecard_header_id
                                                                 AND tch.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                      AND pb.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                              AND ig.is_deleted = 0
                    INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                           AND tcg.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                       AND cl.is_deleted = 0
                    INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                           AND cont.is_deleted = 0
                    INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                            AND un.is_deleted = 0
                    LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                     AND cont_type.is_deleted = 0
                    INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                     AND eor.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                        AND ofc.is_deleted = 0
                    INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                              AND emp.is_deleted = 0
                    INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                       AND emp_m.is_deleted = 0
                    INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                            AND occ.is_deleted = 0
                    INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                           AND sched_occ.is_deleted = 0
                    INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                            AND sched.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                          AND ps.is_deleted = 0
                    LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                   AND loc.is_deleted = 0
                    INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                         AND pt.is_deleted = 0
                    LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                              AND tt.is_deleted = 0
                    LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                             AND tcha.is_deleted = 0
                    WHERE      ig.eor_id = @P_Eor_Id
                               AND tcg.is_fringeable = 1
                               AND (@P_Invoice_From IS NULL
                                     OR (inv.invoice_num >= @P_Invoice_From
                                         AND inv.invoice_num <= @P_Invoice_To))
                               AND (@P_Batch_To IS NULL
                                     OR (pb.batch_id >= @P_Batch_To
                                         AND pb.batch_id <= @P_Batch_To))
                               AND (@P_Office IS NULL
                                     OR (ofc.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (cl.client_id IN (SELECT #tmp_Client_Id.client_id
                                                          FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (proj.project_id IN (SELECT #tmp_Project_Id.project_id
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
                               AND (@P_Ssn_From IS NULL
                                     OR (ps.ssn >= @P_Ssn_From
                                         AND ps.ssn <= @P_Ssn_To))
                               AND (@P_Union_Local_Id_From IS NULL
                                     OR (un.union_local_id IN (SELECT #tmp_Union_Local_Id.union_local_id
                                                               FROM   #tmp_union_local_id)))
                               AND (@P_Work_State_From IS NULL
                                     OR (tcg.work_state IN (SELECT #tmp_Work_State_Id.work_state_id
                                                            FROM   #tmp_work_state_id)))
                               AND (@P_Contract_Id_From IS NULL
                                     OR (cont.contract_id IN (SELECT #tmp_Contract_Id.contract_id
                                                              FROM   #tmp_contract_id)))
                               AND ((@P_Show_Adjustment = 0
                                     AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                     OR (@P_Show_Adjustment = 2
                                         AND pb.batch_type = 'Adjustment') -- adjustments only
                                     OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                   )
                               AND (ig.is_sent_to_accounting = 1
                                     OR ((@P_Invoice_From IS NOT NULL
                                          AND @P_Invoice_From = @P_Invoice_To)
                                          OR (@P_Batch_To IS NOT NULL
                                              AND @P_Batch_To = @P_Batch_To)))) AS a
        END
      ELSE
        BEGIN
            INSERT INTO #tmp_gross_lines
            SELECT *,
                   row_number()
                     OVER(
                       ORDER BY a.timecard_header_id) AS row_num
            FROM   (
                   --Gross 
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              cl.client_name,
                              proj.proj_name,
                              ps.pay_date,
							  ps.Eor_Employee_Id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              isnull(tcg.g_pension_hours, tcg.g_hours) AS g_hours,
                              tcg.g_gross,
							  IIF(tcg.Is_Pensionable=1,tcg.G_Gross,0) AS Pensionalable_wages,
                              tcg.work_start_date,
                              tcg.work_end_date,
                              tch.timecard_header_id,
                              iif(tt.timecard_type = 'HRC'
                                  AND tcg.work_end_date != tcg.work_start_date, DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                                                                                + 1, 0) AS hrc_range_work_days,
                              iif(((tt.timecard_type = 'HRC'
                                    AND tcg.work_end_date = tcg.work_start_date)
                                    OR tt.timecard_type != 'HRC'), tcg.work_start_date, NULL) AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              isnull(tcha.is_negative_adjustment, 0) AS is_negative_adjustment,
							  su_loc.loc_code AS  Location_Id,
							  IIF(tt.Timecard_Type='HRC',IIF(DATEPART(Dw, tcg.Work_End_Date) = 7, tcg.Work_End_Date, DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)),tcg.Work_End_Date)),DATEADD(DAY, 6, tch.Start_Of_Week)) AS Week_ending_date
                   FROM       Capspay.Pr_Invoice_Group ig
                   INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                             AND tcd.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                               AND tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
				   INNER JOIN CapsPay.Su_Location su_loc ON tcg.Location_Id=su_loc.Location_Id
														AND su_loc.Is_Deleted=0
				   INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
																	  AND proj_loc.Is_Deleted=0
                   INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = COALESCE(tcg.contract_id, tch.contract_id)
                                                          AND cont.is_deleted = 0
                   INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = COALESCE(tcg.union_local_id, tch.union_local_id)
                                                           AND un.is_deleted = 0
                   LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                           AND occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE      ig.eor_id = @P_Eor_Id
                              --AND tcg.is_pensionable = 1
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT #tmp_Client_Id.client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT #tmp_Project_Id.project_id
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
                              AND (@P_Ssn_From IS NULL
                                    OR (ps.ssn >= @P_Ssn_From
                                        AND ps.ssn <= @P_Ssn_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT #tmp_Union_Local_Id.union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT #tmp_Work_State_Id.work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT #tmp_Contract_Id.contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
                   --Gross with timecard day null
                   UNION ALL
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              cl.client_name,
                              proj.proj_name,
                              ps.pay_date,
							  ps.Eor_Employee_Id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              isnull(tcg.g_pension_hours, tcg.g_hours) AS g_hours,
                              tcg.g_gross,
							  IIF(tcg.Is_Pensionable=1,tcg.G_Gross,0) AS Pensionalable_wages,
                              tcg.work_start_date,
                              tcg.work_end_date,
                              tch.timecard_header_id,
                              iif(tt.timecard_type = 'HRC'
                                  AND tcg.work_end_date != tcg.work_start_date, DATEDIFF(Day, tcg.work_start_date, tcg.work_end_date)
                                                                                + 1, 0) AS hrc_range_work_days,
                              iif(((tt.timecard_type = 'HRC'
                                    AND tcg.work_end_date = tcg.work_start_date)
                                    OR tt.timecard_type != 'HRC'), tcg.work_start_date, NULL) AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              isnull(tcha.is_negative_adjustment, 0),
							  su_loc.loc_code AS  Location_Id,
							  IIF(tt.Timecard_Type='HRC',IIF(DATEPART(Dw, tcg.Work_End_Date) = 7, tcg.Work_End_Date, DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)),tcg.Work_End_Date)),DATEADD(DAY, 6, tch.Start_Of_Week)) AS Week_ending_date
                   FROM       Capspay.Pr_Invoice_Group ig
                   INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
				   INNER JOIN CapsPay.Su_Location su_loc ON tcg.Location_Id=su_loc.Location_Id
														AND su_loc.Is_Deleted=0
				   INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
																	  AND proj_loc.Is_Deleted=0
                   INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = COALESCE(tcg.contract_id, tch.contract_id)
                                                          AND cont.is_deleted = 0
                   INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = COALESCE(tcg.union_local_id, tch.union_local_id)
                                                           AND un.is_deleted = 0
                   LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                                           AND occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE      tcg.timecard_day_id IS NULL
                              --AND tcg.is_pensionable = 1
                              AND ig.eor_id = @P_Eor_Id
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT #tmp_Client_Id.client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT #tmp_Project_Id.project_id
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
                              AND (@P_Ssn_From IS NULL
                                    OR (ps.ssn >= @P_Ssn_From
                                        AND ps.ssn <= @P_Ssn_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT #tmp_Union_Local_Id.union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT #tmp_Work_State_Id.work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT #tmp_Contract_Id.contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
                   --Expenses
                   UNION ALL
                   SELECT     inv.invoice_num,
                              pb.batch_id,
                              un.union_local_id,
                              un.description,
                              un.union_id,
                              cont.contract_id,
                              cont.contract_name,
                              cl.client_name,
                              proj.proj_name,
                              ps.pay_date,
							  ps.Eor_Employee_Id,
                              emp_m.ssn,
                              concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                              sched_occ.schedule_occupation_id,
                              sched_occ.description AS job_desc,
                              tcg.expense_quantity AS g_hours,
                              tcg.expense_amount,
							  0 AS Pensionalable_wages,
                              tcg.expense_date,
                              tcg.expense_date,
                              tch.timecard_header_id,
                              0 AS hrc_range_work_days,
                              tcg.expense_date AS non_range_work_days,
                              pt.is_fringeable,
                              0 is_union_ded,
                              CONVERT(VARCHAR(100), NULL) AS rate_group,
                              isnull(tcha.is_negative_adjustment, 0),
							  su_loc.loc_code AS  Location_Id,
							  '' AS Week_ending_date
                   FROM       Capspay.Pr_Invoice_Group ig
                   INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                   INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.vw_tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                        AND tcg.is_deleted = 0
				   INNER JOIN CapsPay.Su_Location su_loc ON tcg.Location_Id=su_loc.Location_Id
														AND su_loc.Is_Deleted=0
				   INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
																	  AND proj_loc.Is_Deleted=0
                   INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                   INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                          AND cont.is_deleted = 0
                   INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                           AND un.is_deleted = 0
                   LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
                   INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                    AND eor.is_deleted = 0
                   INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                       AND ofc.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                           AND occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                          AND sched_occ.is_deleted = 0
                   INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                           AND sched.is_deleted = 0
                   INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
                   LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                  AND loc.is_deleted = 0
                   INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                        AND pt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                             AND tt.is_deleted = 0
                   LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                   WHERE      ig.eor_id = @P_Eor_Id
                              AND tcg.is_fringeable = 1
                              AND (@P_Invoice_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_From
                                        AND inv.invoice_num <= @P_Invoice_To))
                              AND (@P_Batch_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_To
                                        AND pb.batch_id <= @P_Batch_To))
                              AND (@P_Office IS NULL
                                    OR (ofc.office_id = @P_Office))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT #tmp_Client_Id.client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT #tmp_Project_Id.project_id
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
                              AND (@P_Ssn_From IS NULL
                                    OR (ps.ssn >= @P_Ssn_From
                                        AND ps.ssn <= @P_Ssn_To))
                              AND (@P_Union_Local_Id_From IS NULL
                                    OR (un.union_local_id IN (SELECT #tmp_Union_Local_Id.union_local_id
                                                              FROM   #tmp_union_local_id)))
                              AND (@P_Work_State_From IS NULL
                                    OR (tcg.work_state IN (SELECT #tmp_Work_State_Id.work_state_id
                                                           FROM   #tmp_work_state_id)))
                              AND (@P_Contract_Id_From IS NULL
                                    OR (cont.contract_id IN (SELECT #tmp_Contract_Id.contract_id
                                                             FROM   #tmp_contract_id)))
                              AND ((@P_Show_Adjustment = 0
                                    AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                    OR (@P_Show_Adjustment = 2
                                        AND pb.batch_type = 'Adjustment') -- adjustments only
                                    OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                  )
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_From IS NOT NULL
                                         AND @P_Invoice_From = @P_Invoice_To)
                                         OR (@P_Batch_To IS NOT NULL
                                             AND @P_Batch_To = @P_Batch_To)))
                    --Other Pay
                    UNION ALL
                    SELECT     inv.invoice_num,
                               pb.batch_id,
                               un.union_local_id,
                               un.description,
                               un.union_id,
                               cont.contract_id,
                               cont.contract_name,
                               cl.client_name,
                               proj.proj_name,
                               ps.pay_date,
							   ps.Eor_Employee_Id,
                               emp_m.ssn,
                               concat(emp_m.last_name, iif(emp_m.last_name IS NULL, '', ', '), emp_m.first_name, iif(emp_m.middle_initial IS NULL, '', ' ' + emp_m.middle_initial)) AS employee_name,
                               sched_occ.schedule_occupation_id,
                               sched_occ.description AS job_desc,
                               tcg.other_pay_quantity AS g_hours,
                               tcg.other_pay_total_gross,
							   0 AS Pensionalable_wages,
                               tcg.other_pay_date,
                               tcg.other_pay_date,
                               tch.timecard_header_id,
                               0 AS hrc_range_work_days,
                               tcg.other_pay_date AS non_range_work_days,
                               pt.is_fringeable,
                               0 is_union_ded,
                               CONVERT(VARCHAR(100), NULL) AS rate_group,
                               isnull(tcha.is_negative_adjustment, 0),
							  '' AS  Location_Id,
							  '' AS Week_ending_date
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                      AND pb.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                 AND tch.is_deleted = 0
                    INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                           AND tcg.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                       AND cl.is_deleted = 0
                    INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                           AND cont.is_deleted = 0
                    INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                            AND un.is_deleted = 0
                    LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                     AND cont_type.is_deleted = 0
                    INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                                     AND eor.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                                        AND ofc.is_deleted = 0
                    INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                              AND emp.is_deleted = 0
                    INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                       AND emp_m.is_deleted = 0
                    INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                            AND occ.is_deleted = 0
                    INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, occ.schedule_occupation_id)
                                                                           AND sched_occ.is_deleted = 0
                    INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                            AND sched.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                          AND ps.is_deleted = 0
                    LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                   AND loc.is_deleted = 0
                    INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                         AND pt.is_deleted = 0
                    LEFT JOIN  Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                              AND tt.is_deleted = 0
                    LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                             AND tcha.is_deleted = 0
                    WHERE      ig.eor_id = @P_Eor_Id
                               AND tcg.is_fringeable = 1
                               AND (@P_Invoice_From IS NULL
                                     OR (inv.invoice_num >= @P_Invoice_From
                                         AND inv.invoice_num <= @P_Invoice_To))
                               AND (@P_Batch_To IS NULL
                                     OR (pb.batch_id >= @P_Batch_To
                                         AND pb.batch_id <= @P_Batch_To))
                               AND (@P_Office IS NULL
                                     OR (ofc.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (cl.client_id IN (SELECT #tmp_Client_Id.client_id
                                                          FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (proj.project_id IN (SELECT #tmp_Project_Id.project_id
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
                               AND (@P_Ssn_From IS NULL
                                     OR (ps.ssn >= @P_Ssn_From
                                         AND ps.ssn <= @P_Ssn_To))
                               AND (@P_Union_Local_Id_From IS NULL
                                     OR (un.union_local_id IN (SELECT #tmp_Union_Local_Id.union_local_id
                                                               FROM   #tmp_union_local_id)))
                               AND (@P_Work_State_From IS NULL
                                     OR (tcg.work_state IN (SELECT #tmp_Work_State_Id.work_state_id
                                                            FROM   #tmp_work_state_id)))
                               AND (@P_Contract_Id_From IS NULL
                                     OR (cont.contract_id IN (SELECT #tmp_Contract_Id.contract_id
                                                              FROM   #tmp_contract_id)))
                               AND ((@P_Show_Adjustment = 0
                                     AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                                     OR (@P_Show_Adjustment = 2
                                         AND pb.batch_type = 'Adjustment') -- adjustments only
                                     OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                                   )
                               AND (ig.is_sent_to_accounting = 1
                                     OR ((@P_Invoice_From IS NOT NULL
                                          AND @P_Invoice_From = @P_Invoice_To)
                                          OR (@P_Batch_To IS NOT NULL
                                              AND @P_Batch_To = @P_Batch_To)))) AS a
        END

      CREATE INDEX Ix_#tmp_gross_lines
        ON #tmp_gross_lines(row_num, timecard_header_id, work_start_date, contract_id, union_local_id)

      CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines(timecard_header_id)

      SELECT     tcg.row_num,
                 un_cont.union_contract_id,
                 MAX(rg.effective_date) AS max_effective_date
      INTO       #tmp_rownum_unc_max_effective_rg
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.contract_id = tcg.contract_id
                                                      AND un_cont.union_local_id = tcg.union_local_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = un_cont.union_contract_id
                                                               AND rg.is_deleted = 0
      INNER JOIN Capspay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                                AND bg.is_deleted = 0
      WHERE      tcg.work_start_date >= rg.effective_date
      GROUP      BY
        tcg.row_num,
        un_cont.union_contract_id

      CREATE INDEX Ix_#tmp_rownum_unc_max_effective_rg
        ON #tmp_rownum_unc_max_effective_rg(row_num, union_contract_id, max_effective_date)

      --rate group and benefit group mapping
      UPDATE Tcg
      SET    Tcg.rate_group = rg.rate_group
      FROM   #tmp_gross_lines tcg
             INNER JOIN #tmp_rownum_unc_max_effective_rg max_effective_date_rg ON max_effective_date_rg.row_num = tcg.row_num
             INNER JOIN Capspay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = max_effective_date_rg.union_contract_id
                                                                      AND rg.is_deleted = 0
             INNER JOIN Capspay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                                       AND bg.is_deleted = 0
      WHERE  max_effective_date_rg.max_effective_date = rg.effective_date

      --tch keys	 
      SELECT DISTINCT
             #tmp_Gross_Lines.timecard_header_id
      INTO   #tmp_tch_keys
      FROM   #tmp_gross_lines

      CREATE INDEX Ix_#tmp_tch_keys_timecard_header_id
        ON #tmp_tch_keys(timecard_header_id)

      CREATE INDEX Ix_#tmp_gross_lines_invoice_num
        ON #tmp_gross_lines(invoice_num)
        Include(Batch_id)

      SELECT DISTINCT
             t.invoice_num,
             STUFF((SELECT DISTINCT
                           concat(',', i.batch_id)
                    FROM   #tmp_gross_lines i
                    WHERE  i.invoice_num = t.invoice_num
                    FOR Xml Path('')), 1, 1, '') AS batch_id
      INTO   #tmp_inv_batches
      FROM   #tmp_gross_lines t

      SELECT     tcf.tc_fringe_id,
                 un_cont.union_contract_id,
                 MAX(rg.effective_date) AS max_effective_date
      INTO       #tmp_max_union_effective_date
      FROM       #tmp_tch_keys tchk
      INNER JOIN Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tchk.timecard_header_id
                                          AND tcf.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                AND tcd.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = un_cont.union_contract_id
                                                               AND rg.is_deleted = 0
      WHERE      tcd.g_date >= rg.effective_date
      GROUP      BY
        tcf.tc_fringe_id,
        un_cont.union_contract_id

      CREATE INDEX Ix_#tmp_max_union_effective_date
        ON #tmp_max_union_effective_date(tc_fringe_id, union_contract_id, max_effective_date)

      SELECT     tcf.timecard_header_id,
                 tcd.timecard_day_id,
                 MAX(COALESCE(frld.effective_date, tcd.g_date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
      INTO       #tmp_max_fringe_effective_date
      FROM       #tmp_tch_keys tchk
      INNER JOIN Capspay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                          AND tcf.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                AND tcd.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
      WHERE      tcd.g_date >= frld.effective_date
      GROUP      BY
        tcf.timecard_header_id,
        tcd.timecard_day_id

      CREATE INDEX Ix_#tmp_max_fringe_effective_date
        ON #tmp_max_fringe_effective_date(timecard_header_id, timecard_day_id)

      SELECT     inv.invoice_num AS invoice_num,
                 invb.batch_id AS batch_id,
                 un.union_local_id,
                 cont.contract_id,
                 ps.ssn AS ssn,
                 tcf.schedule_occupation_id AS Schedule_Occupation_Id,
                 SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', tcf.fringe_quantity, NULL)) AS pension_hours,
                 rg.rate_group AS rate_group,
                 isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment
      INTO       #tmp_fringe_pension_hours
      FROM       #tmp_tch_keys tchk
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tchk.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                AND tcd.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                          AND tcf.timecard_day_id = tcd.timecard_day_id
                                          AND tcf.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
                                               --AND frl.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                   AND fr_type.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                          AND lkp.lookup_name = 'RATE_TYPE'
                                          AND lkp.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = COALESCE(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                             AND cont.is_deleted = 0
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                              AND un.is_deleted = 0
      LEFT JOIN  #tmp_max_union_effective_date max_rg ON max_rg.tc_fringe_id = tcf.tc_fringe_id
      LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = max_rg.union_contract_id
                                                               AND rg.is_deleted = 0
                                                               AND rg.effective_date = max_rg.max_effective_date
      LEFT JOIN  Capspay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                                AND bg.is_deleted = 0
      LEFT JOIN  #tmp_inv_batches invb ON invb.invoice_num = inv.invoice_num
      LEFT JOIN  #tmp_max_fringe_effective_date AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tcf.timecard_header_id
                                                                                AND max_fringe_effective_date.timecard_day_id = tcf.timecard_day_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      (frl.is_pay_to_employee = 0
                   OR (fr_type.fringe_type = 'LEGEDUC'
                       AND frl.is_pay_to_employee = 1))
                 AND (fr_type.is_holiday = 0
                      AND fr_type.is_vacation = 0)
      GROUP      BY
        inv.invoice_num,
        invb.batch_id,
        un.union_local_id,
        cont.contract_id,
        ps.ssn,
        tcf.schedule_occupation_id,
        rg.rate_group,
        --bg.benefit_group,
        isnull(tcha.is_negative_adjustment, 0),
        frl.fr_fringe_line_id

      ---------------------------------------------------------------------------------------
      CREATE TABLE #tmp_work_dates
        (
           rownum                 INT IDENTITY PRIMARY KEY,
           aggregate_by           VARCHAR(250),
           ssn                    VARCHAR(12),
           schedule_occupation_id BIGINT,
           min_work_date          DATE,
           max_work_date          DATE,
		   Week_ending_date       DATE,
		   Location_Id VARCHAR(500)
        )

      INSERT INTO #tmp_work_dates
      SELECT DISTINCT
             CASE @P_Aggregate_By
               WHEN 'Invoice' THEN
                 CONVERT(VARCHAR(255), #tmp_Gross_Lines.invoice_num)
               WHEN 'Project' THEN
                 #tmp_Gross_Lines.proj_name
               WHEN 'Rate Group' THEN
                 isnull(#tmp_Gross_Lines.rate_group, '')
               WHEN 'Employee' THEN
                 CONVERT(VARCHAR(255), #tmp_Gross_Lines.invoice_num)
               ELSE
                 CONVERT(VARCHAR(255), #tmp_Gross_Lines.invoice_num)
             END AS aggregate_by,
             CASE
               WHEN LEN(#tmp_Gross_Lines.ssn) > 8 THEN
                 STUFF((STUFF(#tmp_Gross_Lines.ssn, 4, 0, '-')), 7, 0, '-')
               ELSE
                 #tmp_Gross_Lines.ssn
             END AS ssn,
             #tmp_Gross_Lines.schedule_occupation_id,
             #tmp_Gross_Lines.work_start_date AS min_work_date,
             #tmp_Gross_Lines.work_end_date AS max_work_date,
			 #tmp_Gross_Lines.Week_ending_date,
			 Location_Id
      FROM   #tmp_gross_lines

      CREATE TABLE #generic_gross_dates_stuff
        (
           aggregate_by           VARCHAR(300),
           ssn                    VARCHAR(12),
           schedule_occupation_id INT,
           work_start_date        DATE,
           work_end_date          DATE,
           dt                     INT,
           dm                     INT,
           dy                     INT,
		   Week_ending_date       DATE,
		   location_id VARCHAR(500)
        )

      SET @V_Pay_Sheets=(SELECT COUNT(*)
                         FROM   #tmp_work_dates)

      WHILE @J <= @V_Pay_Sheets
        BEGIN
            SELECT @V_Min_Work_Date = #tmp_Work_Dates.min_work_date,
                   @V_Max_Work_Date = #tmp_Work_Dates.max_work_date
            FROM   #tmp_work_dates
            WHERE  #tmp_Work_Dates.rownum = @J

            SET @V_Date_Diff= DATEDIFF(Day, @V_Min_Work_Date, @V_Max_Work_Date)

            WHILE @I <= @V_Date_Diff
              BEGIN
                  INSERT INTO #generic_gross_dates_stuff
                  SELECT DISTINCT
                         #tmp_Work_Dates.aggregate_by,
                         #tmp_Work_Dates.ssn,
                         #tmp_Work_Dates.schedule_occupation_id,
                         DATEADD(Day, @I, @V_Min_Work_Date),
                         DATEADD(Day, @I, @V_Max_Work_Date),
                         DATENAME(Day, DATEADD(Day, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(Day, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(Day, @I, @V_Min_Work_Date)) AS dy,
						 Week_ending_date,
						 Location_Id
                  FROM   #tmp_work_dates
                  WHERE  #tmp_Work_Dates.rownum = @J

                  SET @I=@I + 1
              END

            SET @I=0
            SET @J=@J + 1
        END

      SELECT DISTINCT
             *
      INTO   #generic_dates_stuff
      FROM   #generic_gross_dates_stuff

      CREATE INDEX Ix_#generic_dates_stuff
        ON #generic_dates_stuff(aggregate_by, ssn, schedule_occupation_id, dy, dm)
        Include(Dt)

      SELECT DISTINCT
             t2.aggregate_by,
             t2.ssn,
             t2.schedule_occupation_id,t2.location_id,
             dense_rank()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,			
             concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.aggregate_by = t2.aggregate_by
                                                AND t1.ssn = t2.ssn
                                                AND t1.schedule_occupation_id = t2.schedule_occupation_id
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
												AND t1.Week_ending_date=t2.Week_ending_date
												AND t1.location_id=t2.location_id
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR Xml Path('')), 1, 1, '')) AS returnval,
		   t2.Week_ending_date
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2

      CREATE INDEX Ix_#generic_dates_stuff2
        ON #generic_dates_stuff2(aggregate_by, ssn, schedule_occupation_id, dy)
        Include(Returnval)

      SELECT DISTINCT
             t2.aggregate_by,
             t2.ssn,
             t2.schedule_occupation_id,t2.location_id,
             dense_rank()
               OVER(
                 ORDER BY t2.dy) AS rk,
             concat(STUFF((SELECT concat(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.aggregate_by = t2.aggregate_by
                                  AND t1.ssn = t2.ssn
                                  AND t1.schedule_occupation_id = t2.schedule_occupation_id
                                  AND t1.dy = t2.dy
								  AND t1.Week_ending_date=t2.Week_ending_date
								  AND t1.location_id=t2.location_id
                           ORDER  BY
                            t1.rk
                           FOR Xml Path('')), 1, 1, ''), '/', t2.dy) AS returnval,
              t2.Week_ending_date
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2

      CREATE INDEX Ix_#generic_dates_stuff3
        ON #generic_dates_stuff3(aggregate_by, ssn, schedule_occupation_id)
        Include(Returnval)

      SELECT DISTINCT
             t2.aggregate_by,
             t2.ssn,
             t2.schedule_occupation_id,t2.location_id,
             STUFF((SELECT concat(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.aggregate_by = t2.aggregate_by
                           AND t1.ssn = t2.ssn
                           AND t1.schedule_occupation_id = t2.schedule_occupation_id
						   AND t1.Week_ending_date=t2.Week_ending_date
						   AND t1.location_id=t2.location_id
                    ORDER  BY
                     t1.rk
                    FOR Xml Path('')), 1, 1, '') AS returnval,
			 t2.Week_ending_date  
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2

      CREATE INDEX Ix_#generic_dates_stuff4
        ON #generic_dates_stuff4(aggregate_by, ssn, schedule_occupation_id,location_id)
        Include(Returnval)

      ---------------------------------------------------------------------------------------
      --fringes and deductions
      SELECT a.invoice_num,
             a.batch_id,
			 a.Eor_Employee_Id,
             a.ssn,
             a.schedule_occupation_id,
             CONVERT(DECIMAL(18, 2), SUM(a.union_dues)) AS union_dues,
             CONVERT(DECIMAL(18, 2), SUM(a.[401k])) AS [401k],
             CONVERT(DECIMAL(18, 2), SUM(a.iap_amount)) AS iap_amount,
             is_negative_adjustment,
             CONVERT(DECIMAL(18, 2), SUM(a.leg_edu)) AS leg_edu,
			 contractId,
		     unionId,
			 a.Timecard_Header_Id
      INTO   #tmp_ded
      FROM   (--fringes
             SELECT     inv.invoice_num,
                        pb.batch_id,
						ps.Eor_Employee_Id,
                        CASE
                          WHEN LEN(ps.ssn) > 8 THEN
                            STUFF((STUFF(ps.ssn, 4, 0, '-')), 7, 0, '-')
                          ELSE
                            ps.ssn
                        END AS ssn,
                        isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id) AS Schedule_Occupation_Id,
                        0.00 AS union_dues,
                        iif(fr_type.is_401k = 1, tcf.fringe_amount, 0.00) AS [401k],
                        iif(fr_type.fringe_sub_type LIKE '%IAP%', tcf.fringe_amount, 0.00) AS iap_amount,
                        isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                        0 AS leg_edu,
						ucon.Contract_Id AS contractId,
						ucon.Union_Local_Id AS unionId,
						tch.Timecard_Header_Id
             FROM       Capspay.Pr_Invoice inv
             INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                               AND pb.is_deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                          AND tch.is_deleted = 0
             INNER JOIN #tmp_tch_keys tchk ON tchk.timecard_header_id = tch.timecard_header_id
                                              AND tch.is_deleted = 0
             INNER JOIN Capspay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                                 AND tcf.is_deleted = 0
		     INNER JOIN CapsPay.Hg_Schedule_Occupation scdocc ON scdocc.Schedule_Occupation_Id = tcf.Schedule_Occupation_Id AND scdocc.Is_Deleted = 0
			 INNER JOIN CapsPay.Hg_Schedule sch ON sch.Schedule_Id = scdocc.Schedule_Id
			 INNER JOIN CapsPay.Hg_Union_Contract ucon ON ucon.Union_Contract_Id = sch.Union_Contract_Id
             INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
                                                      --AND frl.is_deleted = 0
             INNER JOIN Capspay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                          AND fr_type.is_deleted = 0
             LEFT JOIN  Capspay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                                 AND lkp.lookup_name = 'RATE_TYPE'
                                                 AND lkp.is_deleted = 0
             INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                       AND tcd.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                      AND tcha.is_deleted = 0
             LEFT JOIN  (SELECT     tcf.timecard_header_id,
                                    tcd.timecard_day_id,
                                    MAX(COALESCE(frld.effective_date, tcd.g_date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
                         FROM       #tmp_tch_keys tchk
                         INNER JOIN Capspay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                             AND tcf.is_deleted = 0
                         INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                                   AND tcd.is_deleted = 0
                         INNER JOIN Capspay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                         WHERE      tcd.g_date >= frld.effective_date
                         GROUP      BY
                          tcf.timecard_header_id,
                          tcd.timecard_day_id) AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tcf.timecard_header_id
                                                                               AND max_fringe_effective_date.timecard_day_id = tcf.timecard_day_id
             WHERE      (frl.is_pay_to_employee = 0
                          OR (fr_type.fringe_type = 'LEGEDUC'
                              AND frl.is_pay_to_employee = 1))
                        AND (fr_type.is_holiday = 0
                             AND fr_type.is_vacation = 0)
              UNION ALL
              --deductions
              SELECT     inv.invoice_num,
                         pb.batch_id,
						 ps.Eor_Employee_Id,
                         CASE
                           WHEN LEN(ps.ssn) > 8 THEN
                             STUFF((STUFF(ps.ssn, 4, 0, '-')), 7, 0, '-')
                           ELSE
                             ps.ssn
                         END AS ssn,
                         sched_occ.schedule_occupation_id,
                         iif(((UPPER(ded_class.description) LIKE '%UNION DUES%'
                                OR ded_type.description LIKE '%UNION DUES%')
                              AND isnull(ded_type.deduction_type, '') NOT LIKE '%LEGEDUC%'), isnull(tc_ded.amount, 0.00), 0.00) AS union_dues,
                         iif(((UPPER(ded_class.description) LIKE '%401K%'
                               OR ded_type.description LIKE '%401k%') AND ded_type.Is_Billable_Deduction=0), isnull(tc_ded.amount, 0.00), 0.00) AS [401k],
                         0.00 AS iap_amount,
                         isnull(tcha.is_negative_adjustment, 0),
                         iif(isnull(ded_type.deduction_type, '') LIKE '%LEGEDUC%', isnull(tc_ded.amount, 0.00), 0.00) AS leg_edu,
						 isnull(ucon.Contract_Id, max_tcg_sched_occ.contract_id) AS contractId,
                         isnull(ucon.Union_Local_Id, max_tcg_sched_occ.union_local_id) AS unionId,
						 tch.Timecard_Header_Id
              FROM       #tmp_tch_keys tchk
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tchk.timecard_header_id = tch.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tchk.timecard_header_id = tc_ded.timecard_header_id
                                                                 AND tc_ded.is_deleted = 0
                                                                 AND tc_ded.is_not_taken = 0
                                                                 AND (tc_ded.union_contract_deduction_id IS NOT NULL
                                                                       OR tc_ded.eor_employee_deduction_id IS NOT NULL
                                                                       OR tc_ded.is_one_time_deduction = 1)
			  LEFT JOIN CapsPay.Hg_Union_Contract_Deduction uconded ON uconded.Union_Contract_Deduction_Id = tc_ded.Union_Contract_Deduction_Id 
			                                                            AND uconded.Is_Deleted = 0
			  LEFT JOIN CapsPay.Hg_Union_Contract ucon ON ucon.Union_Contract_Id = uconded.Union_Contract_Id AND ucon.Is_Deleted=0
              INNER JOIN Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
              INNER JOIN Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
			  INNER JOIN (SELECT tcg.timecard_header_id,cont.Contract_Id,un.Union_Local_Id,
                                 MAX(tcg.schedule_occupation_id) AS Schedule_Occupation_Id								 
                          FROM  #tmp_tch_keys tchk
                          JOIN  CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tchk.timecard_header_id
                                                       AND tcg.is_deleted = 0
						  JOIN CapsPay.Hg_Contract cont ON cont.Contract_Id = tcg.Contract_Id AND cont.Is_Deleted=0
						  JOIN CapsPay.Ax_Union_Local un ON un.Union_Local_Id = tcg.Union_Local_Id AND un.Is_Deleted=0
                          GROUP  BY
                           tcg.timecard_header_id,cont.Contract_Id,un.Union_Local_Id) max_tcg_sched_occ ON max_tcg_sched_occ.timecard_header_id = tc_ded.timecard_header_id
						   AND max_tcg_sched_occ.contract_id = isnull(ucon.contract_id, max_tcg_sched_occ.contract_id)
                                                                   AND max_tcg_sched_occ.Union_Local_Id = isnull(ucon.Union_Local_Id, max_tcg_sched_occ.Union_Local_Id)
              LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON max_tcg_sched_occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                                                                     AND sched_occ.is_deleted = 0
              LEFT JOIN  Capspay.Hg_Schedule sched ON sched.Union_Contract_Id = ucon.Union_Contract_Id
                                                      AND sched_occ.Schedule_Id = sched.Schedule_Id
                                                      AND sched.is_deleted = 0		  
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                       AND tcha.is_deleted = 0
              LEFT JOIN  (SELECT     tcf.timecard_header_id,
									 ISNULL(un_cont.Contract_Id, tcg.Contract_Id) AS contract_id,
                                     isnull(un_cont.union_local_id, tcg.union_local_id) AS union_local_id,
                                     MAX(COALESCE(frld.effective_date, tcd.g_date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
                          FROM       #tmp_tch_keys tchk
                          INNER JOIN Capspay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                              AND tcf.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                                    AND tcd.is_deleted = 0
                          INNER JOIN Capspay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
						  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                                 AND sched_occ.is_deleted = 0
                          INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tchk.timecard_header_id
                                                                      AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                      AND tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                          LEFT JOIN  Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                  AND sched.is_deleted = 0
                          LEFT JOIN  Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                          AND tcg.Contract_Id = un_cont.contract_id
                                                                          AND tcg.union_local_id = un_cont.union_local_id
                                                                          AND un_cont.is_deleted = 0
                          WHERE      tcd.g_date >= frld.effective_date
                          GROUP      BY
                           tcf.timecard_header_id,
                           isnull(un_cont.contract_id, tcg.contract_id),
                           isnull(un_cont.union_local_id, tcg.union_local_id)) AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tc_ded.timecard_header_id) AS a
      GROUP  BY
        a.invoice_num,
        a.batch_id,
		a.Eor_Employee_Id,
        a.ssn,
        a.schedule_occupation_id,
        is_negative_adjustment,
		contractId,
		unionId,
		a.Timecard_Header_Id
		DROP TABLE IF EXISTS #pensionablewages
		SELECT batch_id,timecard_header_id,eor_employee_id,invoice_num,is_negative_adjustment,
		SUM(Pensionalable_wages) AS Pensionalable_wages
		INTO #pensionablewages
		FROM #tmp_gross_lines
		GROUP BY batch_id,timecard_header_id,eor_employee_id,invoice_num,is_negative_adjustment
		
		--SELECT * FROM #tmp_gross_results
      SELECT     gross.*,
	  d.union_dues,d.[401k],d.leg_edu AS legd,gross.pension_gross AS pg,
				CONVERT(DECIMAL(20,2),IIF(ISNULL(pw.Pensionalable_wages,0.00)=0.00,0.00,(gross.pension_gross/pw.Pensionalable_wages)*d.union_dues)) AS dues,
				CONVERT(DECIMAL(20,2),IIF(ISNULL(pw.Pensionalable_wages,0.00)=0.00,0.00,(gross.pension_gross/pw.Pensionalable_wages)*d.[401k])) AS deductions_401k,
 				CONVERT(DECIMAL(20,2),IIF(ISNULL(pw.Pensionalable_wages,0.00)=0.00,0.00,(gross.pension_gross/pw.Pensionalable_wages)*d.iap_amount)) AS IAP,
				CONVERT(DECIMAL(20,2),IIF(ISNULL(pw.Pensionalable_wages,0.00)=0.00,0.00,(gross.pension_gross/pw.Pensionalable_wages)*d.leg_edu)) AS leg_edu
      INTO       #tmp_gross_results
      FROM       (SELECT '01-empdtl' AS record_type,
                         tcg.invoice_num AS invoice_num,
                         tcg.batch_id AS batch_id,
                         tcg.description AS union_name,
                         tcg.union_id,
                         tcg.contract_name,
                         tcg.client_name,
                         tcg.proj_name,
                         tcg.pay_date AS check_date,
						 tcg.eor_employee_id,
                         CASE
                           WHEN LEN(tcg.ssn) > 8 THEN
                             STUFF((STUFF(tcg.ssn, 4, 0, '-')), 7, 0, '-')
                           ELSE
                             tcg.ssn
                         END AS ssn,
                         tcg.employee_name,
                         tcg.schedule_occupation_id,
                         tcg.job_desc,
                         SUM(tcg.g_hours) AS pay_units,
                         SUM(tcg.g_gross) AS pay_amount,
                         CONVERT(VARCHAR(255), NULL) AS fringe_type_desc,
                         SUM(isnull(tcg.hrc_range_work_days, 0))
                         + COUNT(DISTINCT tcg.non_range_work_days) AS emp_days,
                         0 AS pension_days,
                         0 AS pension_hours,
                         SUM(ISNULL(tcg.Pensionalable_wages,0)) AS pension_gross,
                         0 AS fringe_quantity,
                         0.00 AS fringe_amount,
                         tcg.rate_group AS rate_group,
                         CONVERT(VARCHAR(8000), NULL) AS work_dates,
                         tcg.is_negative_adjustment,
                         tcg.contract_id,
                         tcg.union_local_id,
						 tcg.timecard_header_id,
						 tcg.Location_Id,
						 tcg.Week_ending_date
                  FROM   #tmp_gross_lines tcg
                  GROUP  BY
                   tcg.invoice_num,
                   tcg.batch_id,
                   tcg.description,
                   tcg.union_id,
                   tcg.contract_name,
                   tcg.client_name,
                   tcg.proj_name,
                   tcg.pay_date,
				   tcg.eor_employee_id,
                   CASE
                     WHEN LEN(tcg.ssn) > 8 THEN
                       STUFF((STUFF(tcg.ssn, 4, 0, '-')), 7, 0, '-')
                     ELSE
                       tcg.ssn
                   END,
                   tcg.employee_name,
                   tcg.schedule_occupation_id,
                   tcg.job_desc,
                   tcg.rate_group,
                   tcg.is_negative_adjustment,
                   tcg.contract_id,
                   tcg.union_local_id,
				   tcg.timecard_header_id,
				   tcg.Location_Id,
				   tcg.Week_ending_date
				   ) gross
				   
      INNER JOIN #tmp_ded d ON d.batch_id = gross.batch_id
							   AND d.Timecard_Header_Id = gross.timecard_header_id
	                           AND d.Eor_Employee_Id=gross.eor_employee_id
                               AND d.invoice_num = gross.invoice_num
                               AND d.schedule_occupation_id = gross.schedule_occupation_id
							   AND d.contractId = gross.contract_id
							   AND d.unionId = gross.union_local_id							   
                               AND d.is_negative_adjustment = gross.is_negative_adjustment
		INNER JOIN #pensionablewages pw ON pw.timecard_header_id=gross.timecard_header_id
		AND pw.is_negative_adjustment=gross.is_negative_adjustment

		

	      DROP TABLE IF EXISTS #tmp_Tc_Timecard_Gross
		  SELECT DISTINCT tcg.Timecard_Header_Id,tcg.Timecard_Day_Id,tcg.Work_End_Date,suloc.Loc_Code
		  INTO #tmp_Tc_Timecard_Gross
		  FROM #tmp_tch_keys tck
		  JOIN CapsPay.Tc_Timecard_Header tch 
		  ON tch.Timecard_Header_Id = tck.timecard_header_id
		  AND tch.Is_Deleted=0
		  JOIN  CapsPay.Tc_Timecard_Gross tcg 
		  ON tcg.Timecard_Header_Id = tch.timecard_header_id
		  AND tcg.Is_Deleted=0
		  JOIN CapsPay.Su_Location suloc
		  ON suloc.Location_Id = tcg.Location_Id
		  AND suloc.Is_Deleted=0





      SELECT   DISTINCT  '02-feedtot' AS record_type,
                 inv.invoice_num AS invoice_num,
                 invb.batch_id AS batch_id,
                 un.description AS union_name,
                 un.union_id,
                 cl.client_name,
                 proj.proj_name AS proj_name,
                 ps.pay_date AS pay_date,
                 CASE
                   WHEN LEN(ps.ssn) > 8 THEN
                     STUFF((STUFF(ps.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     ps.ssn
                 END AS ssn,
                 concat(ps.last_name, iif(ps.last_name IS NULL, '', ', '), ps.first_name, iif(ps.middle_initial IS NULL, '', ' ' + ps.middle_initial)) AS employee_name,
                 sched_occ.schedule_occupation_id AS Schedule_Occupation_Id,
                 sched_occ.description AS job_desc,
                 0 AS pay_units,
                 0 AS pay_amount,
                 isnull(REPLACE(fr_type.description,',',' '), '') AS fringe_type_desc,
                 0 AS emp_days,
                 SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Day', tcf.fringe_quantity, 0)) AS pension_days,
                 SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', tcf.fringe_quantity, 0)) AS pension_hours,
                 SUM(iif(isnull(lkp.description, tcf.calc_by) = '%', tcf.fringe_quantity, 0)) AS pension_gross,
                 SUM(tcf.fringe_quantity) AS Fringe_Quantity,
                 SUM(tcf.fringe_amount) AS fringe_amount,
                 rg.rate_group AS rate_group,
                 CONVERT(VARCHAR(8000), NULL) AS work_dates,
                 isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,/*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                 CONVERT(DECIMAL(18, 2), 0) AS dues,
                 CONVERT(DECIMAL(18, 2), 0) AS deductions_401k,
                 CONVERT(DECIMAL(18, 2), 0) AS IAP,
				 tcg.Loc_Code AS  Location_Id,
				IIF(tt.Timecard_Type='HRC',IIF(DATEPART(Dw, tcg.Work_End_Date) = 7, tcg.Work_End_Date, DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)),tcg.Work_End_Date)),DATEADD(DAY, 6, tch.Start_Of_Week)) AS Week_ending_date
      INTO       #tmp_fringe_results
      FROM       #tmp_tch_keys tchk
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tchk.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                AND tcd.is_deleted = 0
      INNER JOIN #tmp_Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
	                                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
									   --AND tcg.Is_Deleted=0    
      INNER JOIN Capspay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                          AND tcf.timecard_day_id = tcd.timecard_day_id
                                          AND tcf.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0

                                               --AND frl.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                   AND fr_type.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                          AND lkp.lookup_name = 'RATE_TYPE'
                                          AND lkp.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                              AND occ.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = COALESCE(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                      AND un_cont.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                             AND cont.is_deleted = 0
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                              AND un.is_deleted = 0
      INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                          AND ofc.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                       AND cont_type.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                     AND loc.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  (SELECT     tcf.tc_fringe_id,
                             un_cont.union_contract_id,
                             MAX(rg.effective_date) AS max_effective_date
                  FROM       #tmp_tch_keys tchk
                  INNER JOIN Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tchk.timecard_header_id
                                                      AND tcf.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                            AND tcd.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                         AND sched_occ.is_deleted = 0
                  INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                          AND sched.is_deleted = 0
                  INNER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                  AND un_cont.is_deleted = 0
                  INNER JOIN Capspay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = un_cont.union_contract_id
                                                                           AND rg.is_deleted = 0
                  WHERE      tcd.g_date >= rg.effective_date
                  GROUP      BY
                   tcf.tc_fringe_id,
                   un_cont.union_contract_id) max_rg ON max_rg.tc_fringe_id = tcf.tc_fringe_id
      LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = max_rg.union_contract_id
                                                               AND rg.is_deleted = 0
                                                               AND rg.effective_date = max_rg.max_effective_date
      LEFT JOIN  Capspay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                                AND bg.is_deleted = 0
      LEFT JOIN  #tmp_inv_batches invb ON invb.invoice_num = inv.invoice_num
      LEFT JOIN  (SELECT     tcf.timecard_header_id,
                             tcd.timecard_day_id,
                             MAX(COALESCE(frld.effective_date, tcd.g_date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
                  FROM       #tmp_tch_keys tchk
                  INNER JOIN Capspay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                      AND tcf.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                            AND tcd.is_deleted = 0
                  INNER JOIN Capspay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                  WHERE      tcd.g_date >= frld.effective_date
                  GROUP      BY
                   tcf.timecard_header_id,
                   tcd.timecard_day_id) AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tcf.timecard_header_id
                                                                        AND max_fringe_effective_date.timecard_day_id = tcf.timecard_day_id
      LEFT JOIN CapsPay.Tc_Timecard_Type tt ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
	        AND tt.Is_Deleted=0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      (frl.is_pay_to_employee = 0
                   OR (frl.is_pay_to_employee = 1
                       AND fr_type.fringe_type = 'LEGEDUC'))
                 AND (fr_type.is_holiday = 0
                      AND fr_type.is_vacation = 0)
      GROUP      BY
        inv.invoice_num,
        invb.batch_id,
        un.description,
        un.union_id,
        cont.contract_name,
        cl.client_name,
        proj.proj_name,
        ps.pay_date,
        fr_type.description,
        fr_type.is_401k,
        iif(fr_type.fringe_sub_type LIKE '%IAP%', 1, 0),
        rg.rate_group,
        sched_occ.schedule_occupation_id,
        CASE
          WHEN LEN(ps.ssn) > 8 THEN
            STUFF((STUFF(ps.ssn, 4, 0, '-')), 7, 0, '-')
          ELSE
            ps.ssn
        END,
        concat(ps.last_name, iif(ps.last_name IS NULL, '', ', '), ps.first_name, iif(ps.middle_initial IS NULL, '', ' ' + ps.middle_initial)),
        sched_occ.description,
        isnull(tcha.is_negative_adjustment, 0),
		tcg.Loc_Code,
		IIF(tt.Timecard_Type='HRC',IIF(DATEPART(Dw, tcg.Work_End_Date) = 7, tcg.Work_End_Date, DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)),tcg.Work_End_Date)),DATEADD(DAY, 6, tch.Start_Of_Week))

      SELECT *
      INTO   #tmp_results
      FROM   (
             --gross
             SELECT    tcg.record_type,
                       tcg.invoice_num AS invoice_num,
                       invb.batch_id AS batch_id,
                       tcg.union_name,
                       tcg.union_id,
                       tcg.client_name,
                       tcg.proj_name AS proj_name,
                       tcg.check_date AS check_date,
                       tcg.ssn,
                       tcg.employee_name,
                       tcg.schedule_occupation_id,
                       tcg.job_desc,
                       SUM(tcg.pay_units) AS pay_units,
                       SUM(tcg.pay_amount) AS pay_amount,
                       tcg.fringe_type_desc,
                       SUM(IIF(tcg.is_negative_adjustment = 1, -1 * emp_days, emp_days)) AS emp_days,
                       SUM(tcg.pension_days) AS pension_days,
                       SUM(tcg.pension_hours) AS pension_hours,
                       SUM(tcg.pension_gross) AS pension_gross,
                       SUM(tcg.fringe_quantity) AS fringe_quantity,
                       SUM(tcg.fringe_amount) AS fringe_amount,
                       tcg.rate_group,
                       tcg.work_dates,
                       tcg.is_negative_adjustment,
                       SUM(tcg.dues) AS dues,
                       SUM(tcg.deductions_401k) AS deductions_401k,
                       SUM(iap) AS IAP,
					   tcg.Location_Id,
					   tcg.Week_ending_date,
                       tcg.contract_id,
                       tcg.union_local_id
             FROM      #tmp_gross_results tcg
             LEFT JOIN #tmp_inv_batches invb ON invb.invoice_num = tcg.invoice_num
             GROUP     BY
               tcg.record_type,
               tcg.invoice_num,
               invb.batch_id,
               tcg.union_name,
               tcg.union_id,
               tcg.client_name,
               tcg.proj_name,
               tcg.check_date,
               tcg.ssn,
               tcg.employee_name,
               tcg.schedule_occupation_id,
               tcg.job_desc,
               tcg.fringe_type_desc,
               tcg.rate_group,
               tcg.work_dates,
               tcg.is_negative_adjustment,
               tcg.contract_id,
               tcg.union_local_id,
			   tcg.Location_Id,
			   tcg.Week_ending_date
              UNION ALL
              --fringes
              SELECT *,
                     NULL AS contract_id,
                     NULL AS union_local_id
              FROM   #tmp_fringe_results) AS a

      UPDATE #tmp_results
      SET    pay_units = tcfp.pension_hours
      FROM   #tmp_results tcg
             INNER JOIN #tmp_fringe_pension_hours tcfp ON tcfp.batch_id = tcg.batch_id
                                                          AND tcfp.ssn = tcg.ssn
                                                          AND tcfp.invoice_num = tcg.invoice_num
                                                          AND tcfp.is_negative_adjustment = tcg.is_negative_adjustment
                                                          AND tcfp.rate_group = tcg.rate_group
                                                          AND tcfp.schedule_occupation_id = tcg.schedule_occupation_id
                                                          AND tcfp.contract_id = tcg.contract_id
                                                          AND tcfp.union_local_id = tcg.union_local_id
      WHERE  tcfp.pension_hours IS NOT NULL

      --work dates mapping
      UPDATE #tmp_results
      SET    work_dates = wd.returnval
      FROM   #tmp_results t
             INNER JOIN #generic_dates_stuff4 wd ON wd.ssn = t.ssn
                                                    AND wd.schedule_occupation_id = t.schedule_occupation_id
													AND wd.Week_ending_date=t.Week_ending_date
													AND wd.location_id=t.Location_Id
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

      --Results Output
      IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpexport;

      CREATE TABLE #tmpexport
        (
           record_order  INT NOT NULL,
           output_sort   VARCHAR(100),
           output_record VARCHAR(Max) DEFAULT '' NOT NULL
        )

      SELECT DISTINCT
             REPLACE(fringe_type_desc,',',' ') AS fringe_type_desc
      INTO   #tmp_fringe_types
      FROM   #tmp_fringe_results

      INSERT #tmpexport
      SELECT 0,
             NULL,
             concat('Client', @V_Delimiter, 'Project', @V_Delimiter, 'Invoice', @V_Delimiter, 'Batch', @V_Delimiter, 'Union_Name', @V_Delimiter, 'Union_Id', @V_Delimiter, 'employee_name', @V_Delimiter
             ,
             'ssn',
             @V_Delimiter, 'Job Title', @V_Delimiter,'Work Location', @V_Delimiter, 'Check Date', @V_Delimiter,'Week Ending Date', @V_Delimiter, 'Work Dates', @V_Delimiter, 'Rate Group', @V_Delimiter, 'Hours', @V_Delimiter, 'Days', @V_Delimiter, 'Gross Wages',
              @V_Delimiter,'Pensionable Wages',@V_Delimiter,
             'Dues', @V_Delimiter, '[401k]', @V_Delimiter, (SELECT TOP(1) STUFF((SELECT 
             concat(#tmp_fringe_types.fringe_type_desc, @V_Delimiter)
             FROM   #tmp_fringe_types
             ORDER  BY
             #tmp_fringe_types.fringe_type_desc
             FOR Xml Path ('')), 1, 0, '')));

      INSERT #tmpexport
      SELECT    DISTINCT
                1,
                iif(@P_Sort_By = 'Invoice #', CONVERT(VARCHAR, #tmp_Results.invoice_num), iif(@P_Sort_By = 'Employee Name', #tmp_Results.employee_name, iif(@P_Sort_By = 'SSN', #tmp_Results.ssn,
                                                                                                                                                        CONVERT(VARCHAR, #tmp_Results.invoice_num)))) AS
                output_sort,
                concat(REPLACE(#tmp_Results.client_name, ',', ' '), @V_Delimiter, REPLACE(#tmp_Results.proj_name, ',', ' '), @V_Delimiter, REPLACE(#tmp_Results.invoice_num, ',', ' '), @V_Delimiter,
                REPLACE(
                #tmp_Results.batch_id, ',', ' '), @V_Delimiter, REPLACE(#tmp_Results.union_name, ',', ' '), @V_Delimiter, REPLACE(#tmp_Results.union_id, ',', ' '), @V_Delimiter,
                REPLACE(#tmp_Results.employee_name, ',', ' '), @V_Delimiter, REPLACE(#tmp_Results.ssn, ',', ' '), @V_Delimiter, REPLACE(#tmp_Results.job_desc, ',', ' '), 
                 @V_Delimiter,REPLACE(#tmp_results.Location_Id, ',', ' '),@V_Delimiter,#tmp_Results.check_date,@V_Delimiter,#tmp_Results.Week_ending_date,
                @V_Delimiter, REPLACE(#tmp_Results.work_dates, ',', ' '), @V_Delimiter, REPLACE(#tmp_Results.rate_group, ',', ' '), @V_Delimiter, #tmp_Results.pay_units, @V_Delimiter,
                #tmp_Results.emp_days,
                @V_Delimiter, #tmp_Results.pay_amount,@V_Delimiter,#tmp_Results.pension_gross, @V_Delimiter, #tmp_Results.dues, @V_Delimiter, #tmp_Results.deductions_401k, @V_Delimiter, (SELECT DISTINCT
                STUFF((SELECT concat(isnull(t2.amount, 0), @V_Delimiter)
                       FROM   (SELECT     t3.fringe_type_desc,
                                          t3.invoice_num,
                                          t3.union_id,
                                          t3.ssn,
                                          t3.schedule_occupation_id,
                                          t3.rate_group,
                                          COALESCE(t1.fringe_amount, 0) AS amount,
                                          t3.is_negative_adjustment,
										  t3.Week_ending_date,
										  t3.Location_Id
                               FROM       #tmp_fringe_results t1
                               RIGHT JOIN (SELECT     DISTINCT
                                                      ft.fringe_type_desc,
                                                      t1.invoice_num,
                                                      t1.union_id,
                                                      t1.ssn,
                                                      t1.schedule_occupation_id,
                                                      t1.rate_group,
                                                      t1.is_negative_adjustment,
													  t1.Week_ending_date,
													  t1.Location_Id
                                           FROM       #tmp_fringe_results t1
                                           CROSS JOIN #tmp_fringe_types ft) t3 ON t1.fringe_type_desc = t3.fringe_type_desc
                                                                                  AND t1.invoice_num = t3.invoice_num
                                                                                  AND t1.union_id = t3.union_id
                                                                                  AND t1.ssn = t3.ssn
                                                                                  AND t1.schedule_occupation_id = t3.schedule_occupation_id
                                                                                  AND isnull(t1.rate_group, '') = isnull(t3.rate_group, '')
                                                                                  AND t1.is_negative_adjustment = t3.is_negative_adjustment
																				  AND t1.Week_ending_date=t3.Week_ending_date
																				  AND ISNULL(t1.Location_Id,'')=ISNULL(t3.Location_Id,'')) t2
                       WHERE  t2.invoice_num = #tmp_Results.invoice_num
                              AND t2.union_id = #tmp_Results.union_id
                              AND t2.ssn = #tmp_Results.ssn
                              AND t2.schedule_occupation_id = #tmp_Results.schedule_occupation_id
                              AND isnull(t2.rate_group, '') = isnull(#tmp_Results.rate_group, '')
                              AND t2.is_negative_adjustment = #tmp_Results.is_negative_adjustment
							  AND t2.Week_ending_date=#tmp_results.Week_ending_date
							  AND ISNULL(t2.Location_Id,'')=ISNULL(#tmp_results.Location_Id,'')
							  
                       ORDER  BY
                        t2.fringe_type_desc
                       FOR Xml Path ('')), 1, 0, '')))
      FROM      #tmp_results
      LEFT JOIN #tmp_fringe_results ON #tmp_Fringe_Results.invoice_num = #tmp_Results.invoice_num
                                       AND #tmp_Fringe_Results.union_id = #tmp_Results.union_id
                                       AND #tmp_Fringe_Results.ssn = #tmp_Results.ssn
                                       AND #tmp_Fringe_Results.schedule_occupation_id = #tmp_Results.schedule_occupation_id
                                       AND isnull(#tmp_Fringe_Results.rate_group, '') = isnull(#tmp_Results.rate_group, '')
                                       AND #tmp_Fringe_Results.is_negative_adjustment = #tmp_Results.is_negative_adjustment
									   AND #tmp_fringe_results.Week_ending_date=#tmp_results.Week_ending_date
									   AND ISNULL(#tmp_fringe_results.Location_Id,'')=ISNULL(#tmp_results.Location_Id,'')
      WHERE     #tmp_Results.record_type = '01-empdtl'
      ORDER     BY
        1,
        2;
		
      SELECT REPLACE(#tmpexport.output_record,'&amp;','&')
      FROM   #tmpexport
      ORDER  BY
        #tmpexport.record_order,
        #tmpexport.output_sort


      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_tch_keys') IS NOT NULL
        DROP TABLE #tmp_tch_keys

      IF OBJECT_ID('tempdb..#tmp_fringes') IS NOT NULL
        DROP TABLE #tmp_fringes

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      IF OBJECT_ID('tempdb..#tmp_work_dates') IS NOT NULL
        DROP TABLE #tmp_work_dates

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id

      IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
        DROP TABLE #tmp_rate_group_id

      IF OBJECT_ID('tempdb..#tmp_fringe_effective_date') IS NOT NULL
        DROP TABLE #tmp_fringe_effective_date

      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      IF OBJECT_ID('tempdb..#tmp_ded') IS NOT NULL
        DROP TABLE #tmp_ded

      IF OBJECT_ID('tempdb..#tmp_inv_batches') IS NOT NULL
        DROP TABLE #tmp_inv_batches

      IF OBJECT_ID('tempdb..#tmp_rownum_unc_max_effective_rg') IS NOT NULL
        DROP TABLE #tmp_rownum_unc_max_effective_rg

      IF OBJECT_ID('tempdb..#tmp_max_union_effective_date') IS NOT NULL
        DROP TABLE #tmp_max_union_effective_date

      IF OBJECT_ID('tempdb..#tmp_max_fringe_effective_date') IS NOT NULL
        DROP TABLE #tmp_max_fringe_effective_date

      IF OBJECT_ID('tempdb..#tmp_fringe_pension_hours') IS NOT NULL
        DROP TABLE #tmp_fringe_pension_hours

      IF OBJECT_ID('tempdb..#tmp_gross_results') IS NOT NULL
        DROP TABLE #tmp_gross_results

      IF OBJECT_ID('tempdb..#tmp_fringe_results') IS NOT NULL
        DROP TABLE #tmp_fringe_results

      IF OBJECT_ID('tempdb..#tmp_fringe_types') IS NOT NULL
        DROP TABLE #tmp_fringe_types
  END