SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_union_new_excel]
    @P_Office              TINYINT,
    @P_Client_Id           VARCHAR(MAX),
    @P_Project_Id          VARCHAR(MAX),
    @P_Invoice_From        BIGINT,
    @P_Invoice_To          BIGINT,
    @P_Batch_From          BIGINT,
    @P_Batch_To            BIGINT,
    @P_Union_Local_Id_From VARCHAR(MAX),
    @P_Contract_Id_From    VARCHAR(MAX),
    @P_Ssn_From            VARCHAR(12),
    @P_Ssn_To              VARCHAR(12),
    @P_Work_State_From     VARCHAR(MAX),
    @P_Rate_Group_From     VARCHAR(MAX),
    @P_Invoice_Date_From   DATE,
    @P_Invoice_Date_To     DATE,
    @P_Check_Date_From     DATE,
    @P_Check_Date_To       DATE,
    @P_Work_Date_From      DATE,
    @P_Work_Date_To        DATE,
    @P_Sort_By             VARCHAR(50),
    @P_Aggregate_By        VARCHAR(50),
    @P_Show_Adjustment     SMALLINT, -- 0 - exclude, 1 - include (default), 2 - adjustments only
    @P_Print_Params        VARCHAR(1),
    @P_Rpt_Format          VARCHAR(20),
    @P_User_Id             INT,
    @P_Eor_Id              TINYINT
AS
    BEGIN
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
        DECLARE @V_Delimiter VARCHAR(10) = ',';

        --Disabled running report only with rate groups
        IF (
               @P_Office IS NULL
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
               AND @P_Work_Date_To IS NULL
           )
            BEGIN
                RETURN;
            END;

        IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application (or DB verify)
            BEGIN
                SET @P_Eor_Id = '57';
                SET @P_Office = NULL;
                SET @P_Client_Id = NULL;
                SET @P_Project_Id = NULL;
                SET @P_Invoice_From = NULL;
                SET @P_Invoice_To = NULL;
                SET @P_Batch_From = '87420';
                SET @P_Batch_To = '87420';
                SET @P_Union_Local_Id_From = NULL;
                SET @P_Contract_Id_From = NULL;
                SET @P_Work_State_From = NULL;
                SET @P_Rate_Group_From = NULL;
                SET @P_Invoice_Date_From = NULL;
                SET @P_Invoice_Date_To = NULL;
                SET @P_Check_Date_From = NULL;
                SET @P_Check_Date_To = NULL;
                SET @P_Work_Date_From = NULL;
                SET @P_Work_Date_To = NULL;
                SET @P_Sort_By = 'SSN';
                SET @P_Show_Adjustment = 1;
                SET @P_Aggregate_By = 'Invoice';
                SET @P_User_Id =
                    (
                        SELECT
                            Security_User_Id
                        FROM
                            CapsPay.Sys_Security_User
                        WHERE
                            User_Id = 'manusd'
                            AND Is_Deleted = 0
                    );
            END;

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
            SET @P_Ssn_To = @P_Ssn_From;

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

        IF OBJECT_ID('tempdb..#tmp_tch_keys') IS NOT NULL
            DROP TABLE #tmp_tch_keys;

        IF OBJECT_ID('tempdb..#tmp_fringes') IS NOT NULL
            DROP TABLE #tmp_fringes;

        IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
            DROP TABLE #tmp_results;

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

        IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
            DROP TABLE #tmp_work_state_id;

        IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
            DROP TABLE #tmp_rate_group_id;

        IF OBJECT_ID('tempdb..#tmp_fringe_effective_date') IS NOT NULL
            DROP TABLE #tmp_fringe_effective_date;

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

        IF OBJECT_ID('tempdb..#tmp_inv_batches') IS NOT NULL
            DROP TABLE #tmp_inv_batches;

        IF OBJECT_ID('tempdb..#tmp_rownum_unc_max_effective_rg') IS NOT NULL
            DROP TABLE #tmp_rownum_unc_max_effective_rg;

        IF OBJECT_ID('tempdb..#tmp_max_union_effective_date') IS NOT NULL
            DROP TABLE #tmp_max_union_effective_date;

        IF OBJECT_ID('tempdb..#tmp_max_fringe_effective_date') IS NOT NULL
            DROP TABLE #tmp_max_fringe_effective_date;

        IF OBJECT_ID('tempdb..#tmp_fringe_pension_hours') IS NOT NULL
            DROP TABLE #tmp_fringe_pension_hours;

        IF OBJECT_ID('tempdb..#tmp_gross_results') IS NOT NULL
            DROP TABLE #tmp_gross_results;

        IF OBJECT_ID('tempdb..#tmp_fringe_results') IS NOT NULL
            DROP TABLE #tmp_fringe_results;

        IF OBJECT_ID('tempdb..#tmp_fringe_types') IS NOT NULL
            DROP TABLE #tmp_fringe_types;

        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        CREATE TABLE #tmp_project_id
            (
                project_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_project_id Select ' + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        CREATE TABLE #tmp_union_local_id
            (
                union_local_id INT
            );

        SET @Sql
            = N'INSERT INTO #tmp_union_local_id Select ' + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        CREATE TABLE #tmp_contract_id
            (
                contract_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_contract_id Select ' + REPLACE(@P_Contract_Id_From, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        CREATE TABLE #tmp_work_state_id
            (
                work_state_id VARCHAR(20)
            );

        SET @Sql
            = N'INSERT INTO #tmp_work_state_id Select ' + N''''
              + REPLACE(@P_Work_State_From, ',', ''' UNION ALL SELECT ''') + N'''';

        EXEC sp_executesql
            @Sql;

        CREATE TABLE #tmp_rate_group_id
            (
                rate_group_id CHAR(20)
            );

        SET @Sql
            = N'INSERT INTO #tmp_rate_group_id Select ' + N''''
              + REPLACE(@P_Rate_Group_From, ',', ''' UNION ALL SELECT ''') + N'''';

        EXEC sp_executesql
            @Sql;

        --  -----------------------------------
        --  Parameter/criteria string
        --  -----------------------------------
        SET @V_Param_String = '';

        IF @P_Office IS NOT NULL
            BEGIN
                SELECT
                    @V_Office_From = Process_Center_Name
                FROM
                    CapsPay.Ax_Office
                WHERE
                    Office_Id = @P_Office;

                SET @V_Param_String = CONCAT(@V_Param_String, 'Office: ', CONVERT(VARCHAR(MAX), @V_Office_From));
                SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
            END;

        IF @P_Client_Id IS NOT NULL
            BEGIN
                SET @V_Param_String = CONCAT(   @V_Param_String, 'Client: ',
                                          (
                                              SELECT
                                                  STUFF(
                                                      (
                                                          SELECT  DISTINCT
                                                                  CONCAT(';', icl.Am_Customer_Num)
                                                          FROM
                                                                  CapsPay.Cl_Client icl
                                                              JOIN
                                                                  #tmp_client_id
                                                                      ON #tmp_client_id.client_id = icl.Client_Id
                                                          ORDER BY
                                                                  CONCAT(';', icl.Am_Customer_Num)
                                                          FOR XML PATH('')
                                                      ), 1, 1, ''
                                                       ) AS Client_name
                                          ),    ';    '
                                            );
            END;

        IF @P_Project_Id IS NOT NULL
            BEGIN
                SET @V_Param_String = CONCAT(   @V_Param_String, 'Project: ',
                                          (
                                              SELECT DISTINCT
                                                     STUFF(
                                                         (
                                                             SELECT  DISTINCT
                                                                     CONCAT(';', icl.Proj_Name)
                                                             FROM
                                                                     CapsPay.Cl_Project icl
                                                                 JOIN
                                                                     #tmp_project_id
                                                                         ON #tmp_project_id.project_id = icl.Project_Id
                                                             ORDER BY
                                                                     CONCAT(';', icl.Proj_Name)
                                                             FOR XML PATH('')
                                                         ), 1, 1, ''
                                                          ) AS Proj_Name
                                          ),    ';    '
                                            );
            END;

        IF @P_Invoice_From IS NOT NULL
            BEGIN
                SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice: ', CONVERT(VARCHAR(MAX), @P_Invoice_From));

                IF @P_Invoice_To IS NOT NULL
                   AND @P_Invoice_To != @P_Invoice_From
                    SET @V_Param_String
                        = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Invoice_To), ';    ');
                ELSE
                    SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
            END;

        IF @P_Batch_From IS NOT NULL
            BEGIN
                SET @V_Param_String = CONCAT(@V_Param_String, 'Batch: ', CONVERT(VARCHAR(MAX), @P_Batch_From));

                IF @P_Batch_To IS NOT NULL
                   AND @P_Batch_To != @P_Batch_From
                    SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Batch_To), ';    ');
                ELSE
                    SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
            END;

        IF @P_Union_Local_Id_From IS NOT NULL
            BEGIN
                SET @V_Param_String = CONCAT(   @V_Param_String, 'Union: ',
                                          (
                                              SELECT
                                                  STUFF(
                                                      (
                                                          SELECT  DISTINCT
                                                                  CONCAT(';', ulc.Union_Id)
                                                          FROM
                                                                  CapsPay.Ax_Union_Local ulc
                                                              JOIN
                                                                  #tmp_union_local_id    tu
                                                                      ON tu.union_local_id = ulc.Union_Local_Id
                                                          ORDER BY
                                                                  CONCAT(';', ulc.Union_Id)
                                                          FOR XML PATH('')
                                                      ), 1, 1, ''
                                                       ) AS union_id
                                          ),    ';    '
                                            );
            END;

        IF @P_Contract_Id_From IS NOT NULL
            BEGIN
                SET @V_Param_String
                    = CONCAT(@V_Param_String, 'Contract: ', CONVERT(VARCHAR(MAX), @P_Contract_Id_From));
            END;

        IF @P_Work_State_From IS NOT NULL
            BEGIN
                SET @V_Param_String = CONCAT(@V_Param_String, 'Work State: ', @P_Work_State_From);
            END;

        IF @P_Rate_Group_From IS NOT NULL
            BEGIN
                SET @V_Param_String = CONCAT(@V_Param_String, 'Rate Group: ', @P_Rate_Group_From);
            END;

        IF @P_Invoice_Date_From IS NOT NULL
            BEGIN
                SET @V_Param_String
                    = CONCAT(
                                @V_Param_String, 'Invoice Date: ',
                                FORMAT(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy')
                            );

                IF @P_Invoice_Date_To IS NOT NULL
                   AND @P_Invoice_Date_To != @P_Invoice_Date_From
                    SET @V_Param_String
                        = CONCAT(
                                    @V_Param_String, ' to ', FORMAT(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'),
                                    ';    '
                                );
                ELSE
                    SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
            END;

        IF @P_Check_Date_From IS NOT NULL
            BEGIN
                SET @V_Param_String
                    = CONCAT(@V_Param_String, 'Check Date: ', FORMAT(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'));

                IF @P_Check_Date_To IS NOT NULL
                   AND @P_Check_Date_To != @P_Check_Date_From
                    SET @V_Param_String
                        = CONCAT(@V_Param_String, ' to ', FORMAT(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ');
                ELSE
                    SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
            END;

        IF @P_Work_Date_From IS NOT NULL
            BEGIN
                SET @V_Param_String
                    = CONCAT(@V_Param_String, 'Work Date: ', FORMAT(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'));

                IF @P_Work_Date_To IS NOT NULL
                   AND @P_Work_Date_To != @P_Work_Date_From
                    SET @V_Param_String
                        = CONCAT(@V_Param_String, ' to ', FORMAT(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ');
                ELSE
                    SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
            END;

        IF @P_Sort_By IS NOT NULL
            SET @V_Param_String = CONCAT(@V_Param_String, 'Sort By: ', @P_Sort_By);
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');

        IF @P_Aggregate_By IS NOT NULL
            SET @V_Param_String = CONCAT(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ');

        IF @P_Show_Adjustment IS NOT NULL
            SET @V_Param_String = CONCAT(   @V_Param_String, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                                   WHEN 0
                                                                                       THEN
                                                                                       'Exclude'
                                                                                   WHEN 1
                                                                                       THEN
                                                                                       'Include'
                                                                                   WHEN 2
                                                                                       THEN
                                                                                       'Adjustments only'
                                                                               END
                                                                              ), ';    '
                                        );

        --	---------------------------
        -- 	Temporary tables/globals
        --	---------------------------
        SET @V_User_Name =
            (
                SELECT
                    CONCAT(ISNULL(usr.First_Name, ''), ' ', ISNULL(usr.Last_Name, ''))
                FROM
                    CapsPay.Sys_Security_User usr
                WHERE
                    usr.Security_User_Id = @P_User_Id
            );
        SET @V_Logo_Path =
            (
                SELECT
                    Logo_Path
                FROM
                    CapsPay.Aa_Eor
                WHERE
                    Eor_Id = @P_Eor_Id
                    AND Is_Deleted = 0
            );
        SET @V_Corp_Name =
            (
                SELECT
                    Corp_Name
                FROM
                    CapsPay.Aa_Eor
                WHERE
                    Eor_Id = @P_Eor_Id
                    AND Is_Deleted = 0
            );
        SET @V_Report_Title = 'Monthly Union Report';

        ----------------------------------------------------------------------------------------------------
        CREATE TABLE #tmp_gross_lines
            (
                invoice_num            BIGINT,
                batch_id               BIGINT,
                                                     --job_number             VARCHAR(20),
                                                     --contract_type          VARCHAR(30),
                union_local_id         INT,
                description            VARCHAR(255), --union_description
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
                Pensionalable_wages    DECIMAL(20, 6),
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
                Location_Id            VARCHAR(50),
                Week_ending_date       DATE,
                row_num                INT
            );

        IF (@P_Rate_Group_From IS NOT NULL)
            BEGIN
                CREATE TABLE #tmp_rate_group_tch_id
                    (
                        timecard_header_id BIGINT PRIMARY KEY
                    );

                INSERT INTO #tmp_rate_group_tch_id
                            SELECT  DISTINCT
                                    tch.Timecard_Header_Id
                            FROM
                                    CapsPay.Hg_Union_Contract_Benefit_Group bg
                                JOIN
                                    CapsPay.Hg_Union_Contract               uncont
                                        ON uncont.Union_Contract_Id = bg.Union_Contract_Id
                                           AND uncont.Is_Deleted = 0
                                JOIN
                                    CapsPay.Tc_Timecard_Gross               tcg
                                        ON tcg.Contract_Id = uncont.Contract_Id
                                           AND tcg.Union_Local_Id = uncont.Union_Local_Id
                                           AND tcg.Is_Deleted = 0
                                JOIN
                                    CapsPay.Tc_Timecard_Header              tch
                                        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                           AND tch.Is_Deleted = 0
                                JOIN
                                    #tmp_rate_group_id                      rg
                                        ON rg.rate_group_id = bg.Rate_Group
                            WHERE
                                    bg.Is_Deleted = 0
                                    AND tch.Timecard_Header_Id IS NOT NULL;

                INSERT INTO #tmp_gross_lines
                            SELECT
                                *,
                                ROW_NUMBER() OVER (ORDER BY
                                                       a.Timecard_Header_Id
                                                  ) AS row_num
                            FROM
                                (
                                    --Gross 
                                    SELECT
                                            inv.Invoice_Num,
                                            pb.Batch_Id,
                                            un.Union_Local_Id,
                                            un.Description,
                                            un.Union_Id,
                                            cont.Contract_Id,
                                            cont.Contract_Name,
                                            cl.Client_Name,
                                            proj.Proj_Name,
                                            ps.Pay_Date,
                                            ps.Eor_Employee_Id,
                                            emp_m.SSN,
                                            CONCAT(
                                                      emp_m.Last_Name, IIF(emp_m.Last_Name IS NULL, '', ', '),
                                                      emp_m.First_Name,
                                                      IIF(emp_m.Middle_Initial IS NULL, '', ' ' + emp_m.Middle_Initial)
                                                  )                                     AS employee_name,
                                            sched_occ.Schedule_Occupation_Id,
                                            sched_occ.Description                       AS job_desc,
                                            ISNULL(tcg.G_Pension_Hours, tcg.G_Hours)    AS g_hours,
                                            tcg.G_Gross,
                                            IIF(tcg.Is_Pensionable = 1, tcg.G_Gross, 0) AS Pensionalable_wages,
                                            tcg.Work_Start_Date,
                                            tcg.Work_End_Date,
                                            tch.Timecard_Header_Id,
                                            IIF(
                                                tt.Timecard_Type = 'HRC'
                                                AND tcg.Work_End_Date != tcg.Work_Start_Date,
                                                DATEDIFF(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) + 1,
                                                0)                                      AS hrc_range_work_days,
                                            IIF(
                                                (
                                                    (
                                                        tt.Timecard_Type = 'HRC'
                                                        AND tcg.Work_End_Date = tcg.Work_Start_Date
                                                    )
                                                    OR tt.Timecard_Type != 'HRC'
                                                ),
                                                tcg.Work_Start_Date,
                                                NULL)                                   AS non_range_work_days,
                                            pt.Is_Fringeable,
                                            0                                           is_union_ded,
                                            CONVERT(VARCHAR(100), NULL)                 AS rate_group,
                                            ISNULL(tcha.Is_Negative_Adjustment, 0)      AS is_negative_adjustment,
                                            su_loc.Loc_Code                             AS Location_Id,
                                            IIF(tt.Timecard_Type = 'HRC',
                                                IIF(DATEPART(Dw, tcg.Work_End_Date) = 7,
                                                    tcg.Work_End_Date,
                                                    DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)), tcg.Work_End_Date)),
                                                DATEADD(DAY, 6, tch.Start_Of_Week))     AS Week_ending_date
                                    FROM
                                            #tmp_rate_group_tch_id
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Header            tch
                                                ON tch.Timecard_Header_Id = #tmp_rate_group_tch_id.timecard_header_id
                                                   AND tch.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pa_Batch                      pb
                                                ON tch.Batch_Id = pb.Batch_Id
                                                   AND pb.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Invoice                    inv
                                                ON pb.Invoice_Id = inv.Invoice_Id
                                                   AND inv.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Invoice_Group              ig
                                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                   AND ig.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Day               tcd
                                                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcd.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.vw_Tc_Timecard_Gross          tcg
                                                ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                                   AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Su_Location                   su_loc
                                                ON tcg.Location_Id = su_loc.Location_Id
                                                   AND su_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project_Location           proj_loc
                                                ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                                                   AND proj_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project                    proj
                                                ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Client                     cl
                                                ON cl.Client_Id = proj.Client_Id
                                                   AND cl.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Contract                   cont
                                                ON cont.Contract_Id = COALESCE(tcg.Contract_Id, tch.Contract_Id)
                                                   AND cont.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Union_Local                un
                                                ON un.Union_Local_Id = COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id)
                                                   AND un.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Hg_Contract_Type              cont_type
                                                ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                                                   AND cont_type.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Aa_Eor                        eor
                                                ON eor.Eor_Id = ig.Eor_Id
                                                   AND eor.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Office                     ofc
                                                ON ofc.Office_Id = ig.Office_Id
                                                   AND ofc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee               emp
                                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                   AND emp.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                                ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                   AND emp_m.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Em_Occupation                 occ
                                                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                                   AND occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule_Occupation        sched_occ
                                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                tcg.Schedule_Occupation_Id,
                                                                                                occ.Schedule_Occupation_Id
                                                                                            )
                                                   AND sched_occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule                   sched
                                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ps_Pay_Sheet                  ps
                                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND ps.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Eo_Eor_Loan_Out_Corp          loc
                                                ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                   AND loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Pay_Type                   pt
                                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                   AND pt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Type              tt
                                                ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                   AND tt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcha.Is_Deleted = 0
                                    WHERE
                                            ig.Eor_Id = @P_Eor_Id
                                            --AND tcg.is_pensionable = 1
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
                                                    @P_Batch_To IS NULL
                                                    OR
                                                        (
                                                            pb.Batch_Id >= @P_Batch_To
                                                            AND pb.Batch_Id <= @P_Batch_To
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
                                                                SELECT
                                                                    #tmp_client_id.client_id
                                                                FROM
                                                                    #tmp_client_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Project_Id IS NULL
                                                    OR (proj.Project_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_project_id.project_id
                                                                FROM
                                                                    #tmp_project_id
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
                                                    @P_Work_Date_From IS NULL
                                                    OR
                                                        (
                                                            tcg.Work_Start_Date >= @P_Work_Date_From
                                                            AND tcg.Work_Start_Date <= @P_Work_Date_To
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
                                                    @P_Ssn_From IS NULL
                                                    OR
                                                        (
                                                            ps.Ssn >= @P_Ssn_From
                                                            AND ps.Ssn <= @P_Ssn_To
                                                        )
                                                )
                                            AND
                                                (
                                                    @P_Union_Local_Id_From IS NULL
                                                    OR (un.Union_Local_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_union_local_id.union_local_id
                                                                FROM
                                                                    #tmp_union_local_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Work_State_From IS NULL
                                                    OR (tcg.Work_State IN
                                                            (
                                                                SELECT
                                                                    #tmp_work_state_id.work_state_id
                                                                FROM
                                                                    #tmp_work_state_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Contract_Id_From IS NULL
                                                    OR (cont.Contract_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_contract_id.contract_id
                                                                FROM
                                                                    #tmp_contract_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    (
                                                        @P_Show_Adjustment = 0
                                                        AND pb.Batch_Type != 'Adjustment'
                                                    ) -- exclude adjustments 
                                                    OR
                                                        (
                                                            @P_Show_Adjustment = 2
                                                            AND pb.Batch_Type = 'Adjustment'
                                                        ) -- adjustments only
                                                    OR (ISNULL(@P_Show_Adjustment, 1) = 1) -- include (default)
                                                )
                                            AND
                                                (
                                                    ig.Is_Sent_To_Accounting = 1
                                                    OR
                                                        (
                                                            (
                                                                @P_Invoice_From IS NOT NULL
                                                                AND @P_Invoice_From = @P_Invoice_To
                                                            )
                                                            OR
                                                                (
                                                                    @P_Batch_To IS NOT NULL
                                                                    AND @P_Batch_To = @P_Batch_To
                                                                )
                                                        )
                                                )
                                    --Gross with timecard day null
                                    UNION ALL
                                    SELECT
                                            inv.Invoice_Num,
                                            pb.Batch_Id,
                                            un.Union_Local_Id,
                                            un.Description,
                                            un.Union_Id,
                                            cont.Contract_Id,
                                            cont.Contract_Name,
                                            cl.Client_Name,
                                            proj.Proj_Name,
                                            ps.Pay_Date,
                                            ps.Eor_Employee_Id,
                                            emp_m.SSN,
                                            CONCAT(
                                                      emp_m.Last_Name, IIF(emp_m.Last_Name IS NULL, '', ', '),
                                                      emp_m.First_Name,
                                                      IIF(emp_m.Middle_Initial IS NULL, '', ' ' + emp_m.Middle_Initial)
                                                  )                                     AS employee_name,
                                            sched_occ.Schedule_Occupation_Id,
                                            sched_occ.Description                       AS job_desc,
                                            ISNULL(tcg.G_Pension_Hours, tcg.G_Hours)    AS g_hours,
                                            tcg.G_Gross,
                                            IIF(tcg.Is_Pensionable = 1, tcg.G_Gross, 0) AS Pensionalable_wages,
                                            tcg.Work_Start_Date,
                                            tcg.Work_End_Date,
                                            tch.Timecard_Header_Id,
                                            IIF(
                                                tt.Timecard_Type = 'HRC'
                                                AND tcg.Work_End_Date != tcg.Work_Start_Date,
                                                DATEDIFF(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) + 1,
                                                0)                                      AS hrc_range_work_days,
                                            IIF(
                                                (
                                                    (
                                                        tt.Timecard_Type = 'HRC'
                                                        AND tcg.Work_End_Date = tcg.Work_Start_Date
                                                    )
                                                    OR tt.Timecard_Type != 'HRC'
                                                ),
                                                tcg.Work_Start_Date,
                                                NULL)                                   AS non_range_work_days,
                                            pt.Is_Fringeable,
                                            0                                           is_union_ded,
                                            CONVERT(VARCHAR(100), NULL)                 AS rate_group,
                                            ISNULL(tcha.Is_Negative_Adjustment, 0),
                                            su_loc.Loc_Code                             AS Location_Id,
                                            IIF(tt.Timecard_Type = 'HRC',
                                                IIF(DATEPART(Dw, tcg.Work_End_Date) = 7,
                                                    tcg.Work_End_Date,
                                                    DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)), tcg.Work_End_Date)),
                                                DATEADD(DAY, 6, tch.Start_Of_Week))     AS week_ending_date
                                    FROM
                                            #tmp_rate_group_tch_id
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Header            tch
                                                ON tch.Timecard_Header_Id = #tmp_rate_group_tch_id.timecard_header_id
                                                   AND tch.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pa_Batch                      pb
                                                ON tch.Batch_Id = pb.Batch_Id
                                                   AND pb.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Invoice                    inv
                                                ON pb.Invoice_Id = inv.Invoice_Id
                                                   AND inv.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Invoice_Group              ig
                                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                   AND ig.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.vw_Tc_Timecard_Gross          tcg
                                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Su_Location                   su_loc
                                                ON tcg.Location_Id = su_loc.Location_Id
                                                   AND su_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project_Location           proj_loc
                                                ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                                                   AND proj_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project                    proj
                                                ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Client                     cl
                                                ON cl.Client_Id = proj.Client_Id
                                                   AND cl.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Contract                   cont
                                                ON cont.Contract_Id = COALESCE(tcg.Contract_Id, tch.Contract_Id)
                                                   AND cont.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Union_Local                un
                                                ON un.Union_Local_Id = COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id)
                                                   AND un.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Hg_Contract_Type              cont_type
                                                ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                                                   AND cont_type.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Aa_Eor                        eor
                                                ON eor.Eor_Id = ig.Eor_Id
                                                   AND eor.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Office                     ofc
                                                ON ofc.Office_Id = ig.Office_Id
                                                   AND ofc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee               emp
                                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                   AND emp.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                                ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                   AND emp_m.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Em_Occupation                 occ
                                                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                                   AND occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule_Occupation        sched_occ
                                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                tcg.Schedule_Occupation_Id,
                                                                                                occ.Schedule_Occupation_Id
                                                                                            )
                                                   AND sched_occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule                   sched
                                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ps_Pay_Sheet                  ps
                                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND ps.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Eo_Eor_Loan_Out_Corp          loc
                                                ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                   AND loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Pay_Type                   pt
                                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                   AND pt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Type              tt
                                                ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                   AND tt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcha.Is_Deleted = 0
                                    WHERE
                                            tcg.Timecard_Day_Id IS NULL
                                            --AND tcg.is_pensionable = 1
                                            AND ig.Eor_Id = @P_Eor_Id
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
                                                    @P_Batch_To IS NULL
                                                    OR
                                                        (
                                                            pb.Batch_Id >= @P_Batch_To
                                                            AND pb.Batch_Id <= @P_Batch_To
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
                                                                SELECT
                                                                    #tmp_client_id.client_id
                                                                FROM
                                                                    #tmp_client_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Project_Id IS NULL
                                                    OR (proj.Project_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_project_id.project_id
                                                                FROM
                                                                    #tmp_project_id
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
                                                    @P_Work_Date_From IS NULL
                                                    OR
                                                        (
                                                            tcg.Work_Start_Date >= @P_Work_Date_From
                                                            AND tcg.Work_Start_Date <= @P_Work_Date_To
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
                                                    @P_Ssn_From IS NULL
                                                    OR
                                                        (
                                                            ps.Ssn >= @P_Ssn_From
                                                            AND ps.Ssn <= @P_Ssn_To
                                                        )
                                                )
                                            AND
                                                (
                                                    @P_Union_Local_Id_From IS NULL
                                                    OR (un.Union_Local_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_union_local_id.union_local_id
                                                                FROM
                                                                    #tmp_union_local_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Work_State_From IS NULL
                                                    OR (tcg.Work_State IN
                                                            (
                                                                SELECT
                                                                    #tmp_work_state_id.work_state_id
                                                                FROM
                                                                    #tmp_work_state_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Contract_Id_From IS NULL
                                                    OR (cont.Contract_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_contract_id.contract_id
                                                                FROM
                                                                    #tmp_contract_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    (
                                                        @P_Show_Adjustment = 0
                                                        AND pb.Batch_Type != 'Adjustment'
                                                    ) -- exclude adjustments 
                                                    OR
                                                        (
                                                            @P_Show_Adjustment = 2
                                                            AND pb.Batch_Type = 'Adjustment'
                                                        ) -- adjustments only
                                                    OR (ISNULL(@P_Show_Adjustment, 1) = 1) -- include (default)
                                                )
                                            AND
                                                (
                                                    ig.Is_Sent_To_Accounting = 1
                                                    OR
                                                        (
                                                            (
                                                                @P_Invoice_From IS NOT NULL
                                                                AND @P_Invoice_From = @P_Invoice_To
                                                            )
                                                            OR
                                                                (
                                                                    @P_Batch_To IS NOT NULL
                                                                    AND @P_Batch_To = @P_Batch_To
                                                                )
                                                        )
                                                )
                                    --Expenses
                                    UNION ALL
                                    SELECT
                                            inv.Invoice_Num,
                                            pb.Batch_Id,
                                            un.Union_Local_Id,
                                            un.Description,
                                            un.Union_Id,
                                            cont.Contract_Id,
                                            cont.Contract_Name,
                                            cl.Client_Name,
                                            proj.Proj_Name,
                                            ps.Pay_Date,
                                            ps.Eor_Employee_Id,
                                            emp_m.SSN,
                                            CONCAT(
                                                      emp_m.Last_Name, IIF(emp_m.Last_Name IS NULL, '', ', '),
                                                      emp_m.First_Name,
                                                      IIF(emp_m.Middle_Initial IS NULL, '', ' ' + emp_m.Middle_Initial)
                                                  )                     AS employee_name,
                                            sched_occ.Schedule_Occupation_Id,
                                            sched_occ.Description       AS job_desc,
                                            tcg.Expense_Quantity        AS g_hours,
                                            tcg.Expense_Amount,
                                            0                           AS Pensionalable_wages,
                                            tcg.Expense_Date,
                                            tcg.Expense_Date,
                                            tch.Timecard_Header_Id,
                                            0                           AS hrc_range_work_days,
                                            tcg.Expense_Date            AS non_range_work_days,
                                            pt.Is_Fringeable,
                                            0                           is_union_ded,
                                            CONVERT(VARCHAR(100), NULL) AS rate_group,
                                            ISNULL(tcha.Is_Negative_Adjustment, 0),
                                            su_loc.Loc_Code             AS Location_Id,
                                            ''                          AS week_ending_date
                                    FROM
                                            #tmp_rate_group_tch_id
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Header            tch
                                                ON tch.Timecard_Header_Id = #tmp_rate_group_tch_id.timecard_header_id
                                                   AND tch.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pa_Batch                      pb
                                                ON tch.Batch_Id = pb.Batch_Id
                                                   AND pb.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Invoice                    inv
                                                ON pb.Invoice_Id = inv.Invoice_Id
                                                   AND inv.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Invoice_Group              ig
                                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                   AND ig.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.vw_Tc_Expense                 tcg
                                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Su_Location                   su_loc
                                                ON tcg.Location_Id = su_loc.Location_Id
                                                   AND su_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project_Location           proj_loc
                                                ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                                                   AND proj_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project                    proj
                                                ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Client                     cl
                                                ON cl.Client_Id = proj.Client_Id
                                                   AND cl.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Contract                   cont
                                                ON cont.Contract_Id = tch.Contract_Id
                                                   AND cont.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Union_Local                un
                                                ON un.Union_Local_Id = tch.Union_Local_Id
                                                   AND un.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Hg_Contract_Type              cont_type
                                                ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                                                   AND cont_type.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Aa_Eor                        eor
                                                ON eor.Eor_Id = ig.Eor_Id
                                                   AND eor.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Office                     ofc
                                                ON ofc.Office_Id = ig.Office_Id
                                                   AND ofc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee               emp
                                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                   AND emp.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                                ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                   AND emp_m.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Em_Occupation                 occ
                                                ON occ.Occupation_Id = tch.Occupation_Id
                                                   AND occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule_Occupation        sched_occ
                                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                tcg.Schedule_Occupation_Id,
                                                                                                occ.Schedule_Occupation_Id
                                                                                            )
                                                   AND sched_occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule                   sched
                                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ps_Pay_Sheet                  ps
                                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND ps.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Eo_Eor_Loan_Out_Corp          loc
                                                ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                   AND loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Pay_Type                   pt
                                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                   AND pt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Type              tt
                                                ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                   AND tt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcha.Is_Deleted = 0
                                    WHERE
                                            ig.Eor_Id = @P_Eor_Id
                                            AND tcg.Is_Fringeable = 1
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
                                                    @P_Batch_To IS NULL
                                                    OR
                                                        (
                                                            pb.Batch_Id >= @P_Batch_To
                                                            AND pb.Batch_Id <= @P_Batch_To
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
                                                                SELECT
                                                                    #tmp_client_id.client_id
                                                                FROM
                                                                    #tmp_client_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Project_Id IS NULL
                                                    OR (proj.Project_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_project_id.project_id
                                                                FROM
                                                                    #tmp_project_id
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
                                                    @P_Work_Date_From IS NULL
                                                    OR
                                                        (
                                                            tcg.Expense_Date >= @P_Work_Date_From
                                                            AND tcg.Expense_Date <= @P_Work_Date_To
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
                                                    @P_Ssn_From IS NULL
                                                    OR
                                                        (
                                                            ps.Ssn >= @P_Ssn_From
                                                            AND ps.Ssn <= @P_Ssn_To
                                                        )
                                                )
                                            AND
                                                (
                                                    @P_Union_Local_Id_From IS NULL
                                                    OR (un.Union_Local_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_union_local_id.union_local_id
                                                                FROM
                                                                    #tmp_union_local_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Work_State_From IS NULL
                                                    OR (tcg.Work_State IN
                                                            (
                                                                SELECT
                                                                    #tmp_work_state_id.work_state_id
                                                                FROM
                                                                    #tmp_work_state_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Contract_Id_From IS NULL
                                                    OR (cont.Contract_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_contract_id.contract_id
                                                                FROM
                                                                    #tmp_contract_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    (
                                                        @P_Show_Adjustment = 0
                                                        AND pb.Batch_Type != 'Adjustment'
                                                    ) -- exclude adjustments 
                                                    OR
                                                        (
                                                            @P_Show_Adjustment = 2
                                                            AND pb.Batch_Type = 'Adjustment'
                                                        ) -- adjustments only
                                                    OR (ISNULL(@P_Show_Adjustment, 1) = 1) -- include (default)
                                                )
                                            AND
                                                (
                                                    ig.Is_Sent_To_Accounting = 1
                                                    OR
                                                        (
                                                            (
                                                                @P_Invoice_From IS NOT NULL
                                                                AND @P_Invoice_From = @P_Invoice_To
                                                            )
                                                            OR
                                                                (
                                                                    @P_Batch_To IS NOT NULL
                                                                    AND @P_Batch_To = @P_Batch_To
                                                                )
                                                        )
                                                )
                                    --Other Pay
                                    UNION ALL
                                    SELECT
                                            inv.Invoice_Num,
                                            pb.Batch_Id,
                                            un.Union_Local_Id,
                                            un.Description,
                                            un.Union_Id,
                                            cont.Contract_Id,
                                            cont.Contract_Name,
                                            cl.Client_Name,
                                            proj.Proj_Name,
                                            ps.Pay_Date,
                                            ps.Eor_Employee_Id,
                                            emp_m.SSN,
                                            CONCAT(
                                                      emp_m.Last_Name, IIF(emp_m.Last_Name IS NULL, '', ', '),
                                                      emp_m.First_Name,
                                                      IIF(emp_m.Middle_Initial IS NULL, '', ' ' + emp_m.Middle_Initial)
                                                  )                     AS employee_name,
                                            sched_occ.Schedule_Occupation_Id,
                                            sched_occ.Description       AS job_desc,
                                            tcg.Other_Pay_Quantity      AS g_hours,
                                            tcg.Other_Pay_Total_Gross,
                                            0                           AS Pensionalable_wages,
                                            tcg.Other_Pay_Date,
                                            tcg.Other_Pay_Date,
                                            tch.Timecard_Header_Id,
                                            0                           AS hrc_range_work_days,
                                            tcg.Other_Pay_Date          AS non_range_work_days,
                                            pt.Is_Fringeable,
                                            0                           is_union_ded,
                                            CONVERT(VARCHAR(100), NULL) AS rate_group,
                                            ISNULL(tcha.Is_Negative_Adjustment, 0),
                                            ''                          AS Location_Id,
                                            ''                          AS week_ending_date
                                    FROM
                                            #tmp_rate_group_tch_id
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Header            tch
                                                ON tch.Timecard_Header_Id = #tmp_rate_group_tch_id.timecard_header_id
                                                   AND tch.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pa_Batch                      pb
                                                ON tch.Batch_Id = pb.Batch_Id
                                                   AND pb.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Invoice                    inv
                                                ON pb.Invoice_Id = inv.Invoice_Id
                                                   AND inv.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Invoice_Group              ig
                                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                   AND ig.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.vw_Tc_Other_Pay               tcg
                                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project                    proj
                                                ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Client                     cl
                                                ON cl.Client_Id = proj.Client_Id
                                                   AND cl.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Contract                   cont
                                                ON cont.Contract_Id = tch.Contract_Id
                                                   AND cont.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Union_Local                un
                                                ON un.Union_Local_Id = tch.Union_Local_Id
                                                   AND un.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Hg_Contract_Type              cont_type
                                                ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                                                   AND cont_type.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Aa_Eor                        eor
                                                ON eor.Eor_Id = ig.Eor_Id
                                                   AND eor.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Office                     ofc
                                                ON ofc.Office_Id = ig.Office_Id
                                                   AND ofc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee               emp
                                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                   AND emp.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                                ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                   AND emp_m.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Em_Occupation                 occ
                                                ON occ.Occupation_Id = tch.Occupation_Id
                                                   AND occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule_Occupation        sched_occ
                                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                tcg.Schedule_Occupation_Id,
                                                                                                occ.Schedule_Occupation_Id
                                                                                            )
                                                   AND sched_occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule                   sched
                                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ps_Pay_Sheet                  ps
                                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND ps.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Eo_Eor_Loan_Out_Corp          loc
                                                ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                   AND loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Pay_Type                   pt
                                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                   AND pt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Type              tt
                                                ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                   AND tt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcha.Is_Deleted = 0
                                    WHERE
                                            ig.Eor_Id = @P_Eor_Id
                                            AND tcg.Is_Fringeable = 1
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
                                                    @P_Batch_To IS NULL
                                                    OR
                                                        (
                                                            pb.Batch_Id >= @P_Batch_To
                                                            AND pb.Batch_Id <= @P_Batch_To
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
                                                                SELECT
                                                                    #tmp_client_id.client_id
                                                                FROM
                                                                    #tmp_client_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Project_Id IS NULL
                                                    OR (proj.Project_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_project_id.project_id
                                                                FROM
                                                                    #tmp_project_id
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
                                                    @P_Work_Date_From IS NULL
                                                    OR
                                                        (
                                                            tcg.Other_Pay_Date >= @P_Work_Date_From
                                                            AND tcg.Other_Pay_Date <= @P_Work_Date_To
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
                                                    @P_Ssn_From IS NULL
                                                    OR
                                                        (
                                                            ps.Ssn >= @P_Ssn_From
                                                            AND ps.Ssn <= @P_Ssn_To
                                                        )
                                                )
                                            AND
                                                (
                                                    @P_Union_Local_Id_From IS NULL
                                                    OR (un.Union_Local_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_union_local_id.union_local_id
                                                                FROM
                                                                    #tmp_union_local_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Work_State_From IS NULL
                                                    OR (tcg.Work_State IN
                                                            (
                                                                SELECT
                                                                    #tmp_work_state_id.work_state_id
                                                                FROM
                                                                    #tmp_work_state_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Contract_Id_From IS NULL
                                                    OR (cont.Contract_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_contract_id.contract_id
                                                                FROM
                                                                    #tmp_contract_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    (
                                                        @P_Show_Adjustment = 0
                                                        AND pb.Batch_Type != 'Adjustment'
                                                    ) -- exclude adjustments 
                                                    OR
                                                        (
                                                            @P_Show_Adjustment = 2
                                                            AND pb.Batch_Type = 'Adjustment'
                                                        ) -- adjustments only
                                                    OR (ISNULL(@P_Show_Adjustment, 1) = 1) -- include (default)
                                                )
                                            AND
                                                (
                                                    ig.Is_Sent_To_Accounting = 1
                                                    OR
                                                        (
                                                            (
                                                                @P_Invoice_From IS NOT NULL
                                                                AND @P_Invoice_From = @P_Invoice_To
                                                            )
                                                            OR
                                                                (
                                                                    @P_Batch_To IS NOT NULL
                                                                    AND @P_Batch_To = @P_Batch_To
                                                                )
                                                        )
                                                )
                                ) AS a;
            END;
        ELSE
            BEGIN
                INSERT INTO #tmp_gross_lines
                            SELECT
                                *,
                                ROW_NUMBER() OVER (ORDER BY
                                                       a.Timecard_Header_Id
                                                  ) AS row_num
                            FROM
                                (
                                    --Gross 
                                    SELECT
                                            inv.Invoice_Num,
                                            pb.Batch_Id,
                                            un.Union_Local_Id,
                                            un.Description,
                                            un.Union_Id,
                                            cont.Contract_Id,
                                            cont.Contract_Name,
                                            cl.Client_Name,
                                            proj.Proj_Name,
                                            ps.Pay_Date,
                                            ps.Eor_Employee_Id,
                                            emp_m.SSN,
                                            CONCAT(
                                                      emp_m.Last_Name, IIF(emp_m.Last_Name IS NULL, '', ', '),
                                                      emp_m.First_Name,
                                                      IIF(emp_m.Middle_Initial IS NULL, '', ' ' + emp_m.Middle_Initial)
                                                  )                                     AS employee_name,
                                            sched_occ.Schedule_Occupation_Id,
                                            sched_occ.Description                       AS job_desc,
                                            ISNULL(tcg.G_Pension_Hours, tcg.G_Hours)    AS g_hours,
                                            tcg.G_Gross,
                                            IIF(tcg.Is_Pensionable = 1, tcg.G_Gross, 0) AS Pensionalable_wages,
                                            tcg.Work_Start_Date,
                                            tcg.Work_End_Date,
                                            tch.Timecard_Header_Id,
                                            IIF(
                                                tt.Timecard_Type = 'HRC'
                                                AND tcg.Work_End_Date != tcg.Work_Start_Date,
                                                DATEDIFF(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) + 1,
                                                0)                                      AS hrc_range_work_days,
                                            IIF(
                                                (
                                                    (
                                                        tt.Timecard_Type = 'HRC'
                                                        AND tcg.Work_End_Date = tcg.Work_Start_Date
                                                    )
                                                    OR tt.Timecard_Type != 'HRC'
                                                ),
                                                tcg.Work_Start_Date,
                                                NULL)                                   AS non_range_work_days,
                                            pt.Is_Fringeable,
                                            0                                           is_union_ded,
                                            CONVERT(VARCHAR(100), NULL)                 AS rate_group,
                                            ISNULL(tcha.Is_Negative_Adjustment, 0)      AS is_negative_adjustment,
                                            su_loc.Loc_Code                             AS Location_Id,
                                            IIF(tt.Timecard_Type = 'HRC',
                                                IIF(DATEPART(Dw, tcg.Work_End_Date) = 7,
                                                    tcg.Work_End_Date,
                                                    DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)), tcg.Work_End_Date)),
                                                DATEADD(DAY, 6, tch.Start_Of_Week))     AS Week_ending_date
                                    FROM
                                            CapsPay.Pr_Invoice_Group              ig
                                        INNER JOIN
                                            CapsPay.Pr_Invoice                    inv
                                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                   AND inv.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pa_Batch                      pb
                                                ON pb.Invoice_Id = inv.Invoice_Id
                                                   AND pb.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Header            tch
                                                ON tch.Batch_Id = pb.Batch_Id
                                                   AND tch.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Day               tcd
                                                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcd.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.vw_Tc_Timecard_Gross          tcg
                                                ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                                   AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Su_Location                   su_loc
                                                ON tcg.Location_Id = su_loc.Location_Id
                                                   AND su_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project_Location           proj_loc
                                                ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                                                   AND proj_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project                    proj
                                                ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Client                     cl
                                                ON cl.Client_Id = proj.Client_Id
                                                   AND cl.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Contract                   cont
                                                ON cont.Contract_Id = COALESCE(tcg.Contract_Id, tch.Contract_Id)
                                                   AND cont.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Union_Local                un
                                                ON un.Union_Local_Id = COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id)
                                                   AND un.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Hg_Contract_Type              cont_type
                                                ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                                                   AND cont_type.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Aa_Eor                        eor
                                                ON eor.Eor_Id = ig.Eor_Id
                                                   AND eor.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Office                     ofc
                                                ON ofc.Office_Id = ig.Office_Id
                                                   AND ofc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee               emp
                                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                   AND emp.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                                ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                   AND emp_m.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Em_Occupation                 occ
                                                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                                   AND occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule_Occupation        sched_occ
                                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                tcg.Schedule_Occupation_Id,
                                                                                                occ.Schedule_Occupation_Id
                                                                                            )
                                                   AND sched_occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule                   sched
                                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ps_Pay_Sheet                  ps
                                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND ps.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Eo_Eor_Loan_Out_Corp          loc
                                                ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                   AND loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Pay_Type                   pt
                                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                   AND pt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Type              tt
                                                ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                   AND tt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcha.Is_Deleted = 0
                                    WHERE
                                            ig.Eor_Id = @P_Eor_Id
                                            --AND tcg.is_pensionable = 1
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
                                                    @P_Batch_To IS NULL
                                                    OR
                                                        (
                                                            pb.Batch_Id >= @P_Batch_To
                                                            AND pb.Batch_Id <= @P_Batch_To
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
                                                                SELECT
                                                                    #tmp_client_id.client_id
                                                                FROM
                                                                    #tmp_client_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Project_Id IS NULL
                                                    OR (proj.Project_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_project_id.project_id
                                                                FROM
                                                                    #tmp_project_id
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
                                                    @P_Work_Date_From IS NULL
                                                    OR
                                                        (
                                                            tcg.Work_Start_Date >= @P_Work_Date_From
                                                            AND tcg.Work_Start_Date <= @P_Work_Date_To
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
                                                    @P_Ssn_From IS NULL
                                                    OR
                                                        (
                                                            ps.Ssn >= @P_Ssn_From
                                                            AND ps.Ssn <= @P_Ssn_To
                                                        )
                                                )
                                            AND
                                                (
                                                    @P_Union_Local_Id_From IS NULL
                                                    OR (un.Union_Local_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_union_local_id.union_local_id
                                                                FROM
                                                                    #tmp_union_local_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Work_State_From IS NULL
                                                    OR (tcg.Work_State IN
                                                            (
                                                                SELECT
                                                                    #tmp_work_state_id.work_state_id
                                                                FROM
                                                                    #tmp_work_state_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Contract_Id_From IS NULL
                                                    OR (cont.Contract_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_contract_id.contract_id
                                                                FROM
                                                                    #tmp_contract_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    (
                                                        @P_Show_Adjustment = 0
                                                        AND pb.Batch_Type != 'Adjustment'
                                                    ) -- exclude adjustments 
                                                    OR
                                                        (
                                                            @P_Show_Adjustment = 2
                                                            AND pb.Batch_Type = 'Adjustment'
                                                        ) -- adjustments only
                                                    OR (ISNULL(@P_Show_Adjustment, 1) = 1) -- include (default)
                                                )
                                            AND
                                                (
                                                    ig.Is_Sent_To_Accounting = 1
                                                    OR
                                                        (
                                                            (
                                                                @P_Invoice_From IS NOT NULL
                                                                AND @P_Invoice_From = @P_Invoice_To
                                                            )
                                                            OR
                                                                (
                                                                    @P_Batch_To IS NOT NULL
                                                                    AND @P_Batch_To = @P_Batch_To
                                                                )
                                                        )
                                                )
                                    --Gross with timecard day null
                                    UNION ALL
                                    SELECT
                                            inv.Invoice_Num,
                                            pb.Batch_Id,
                                            un.Union_Local_Id,
                                            un.Description,
                                            un.Union_Id,
                                            cont.Contract_Id,
                                            cont.Contract_Name,
                                            cl.Client_Name,
                                            proj.Proj_Name,
                                            ps.Pay_Date,
                                            ps.Eor_Employee_Id,
                                            emp_m.SSN,
                                            CONCAT(
                                                      emp_m.Last_Name, IIF(emp_m.Last_Name IS NULL, '', ', '),
                                                      emp_m.First_Name,
                                                      IIF(emp_m.Middle_Initial IS NULL, '', ' ' + emp_m.Middle_Initial)
                                                  )                                     AS employee_name,
                                            sched_occ.Schedule_Occupation_Id,
                                            sched_occ.Description                       AS job_desc,
                                            ISNULL(tcg.G_Pension_Hours, tcg.G_Hours)    AS g_hours,
                                            tcg.G_Gross,
                                            IIF(tcg.Is_Pensionable = 1, tcg.G_Gross, 0) AS Pensionalable_wages,
                                            tcg.Work_Start_Date,
                                            tcg.Work_End_Date,
                                            tch.Timecard_Header_Id,
                                            IIF(
                                                tt.Timecard_Type = 'HRC'
                                                AND tcg.Work_End_Date != tcg.Work_Start_Date,
                                                DATEDIFF(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) + 1,
                                                0)                                      AS hrc_range_work_days,
                                            IIF(
                                                (
                                                    (
                                                        tt.Timecard_Type = 'HRC'
                                                        AND tcg.Work_End_Date = tcg.Work_Start_Date
                                                    )
                                                    OR tt.Timecard_Type != 'HRC'
                                                ),
                                                tcg.Work_Start_Date,
                                                NULL)                                   AS non_range_work_days,
                                            pt.Is_Fringeable,
                                            0                                           is_union_ded,
                                            CONVERT(VARCHAR(100), NULL)                 AS rate_group,
                                            ISNULL(tcha.Is_Negative_Adjustment, 0),
                                            su_loc.Loc_Code                             AS Location_Id,
                                            IIF(tt.Timecard_Type = 'HRC',
                                                IIF(DATEPART(Dw, tcg.Work_End_Date) = 7,
                                                    tcg.Work_End_Date,
                                                    DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)), tcg.Work_End_Date)),
                                                DATEADD(DAY, 6, tch.Start_Of_Week))     AS Week_ending_date
                                    FROM
                                            CapsPay.Pr_Invoice_Group              ig
                                        INNER JOIN
                                            CapsPay.Pr_Invoice                    inv
                                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                   AND inv.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pa_Batch                      pb
                                                ON pb.Invoice_Id = inv.Invoice_Id
                                                   AND pb.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Header            tch
                                                ON tch.Batch_Id = pb.Batch_Id
                                                   AND tch.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.vw_Tc_Timecard_Gross          tcg
                                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Su_Location                   su_loc
                                                ON tcg.Location_Id = su_loc.Location_Id
                                                   AND su_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project_Location           proj_loc
                                                ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                                                   AND proj_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project                    proj
                                                ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Client                     cl
                                                ON cl.Client_Id = proj.Client_Id
                                                   AND cl.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Contract                   cont
                                                ON cont.Contract_Id = COALESCE(tcg.Contract_Id, tch.Contract_Id)
                                                   AND cont.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Union_Local                un
                                                ON un.Union_Local_Id = COALESCE(tcg.Union_Local_Id, tch.Union_Local_Id)
                                                   AND un.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Hg_Contract_Type              cont_type
                                                ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                                                   AND cont_type.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Aa_Eor                        eor
                                                ON eor.Eor_Id = ig.Eor_Id
                                                   AND eor.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Office                     ofc
                                                ON ofc.Office_Id = ig.Office_Id
                                                   AND ofc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee               emp
                                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                   AND emp.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                                ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                   AND emp_m.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Em_Occupation                 occ
                                                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                                   AND occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule_Occupation        sched_occ
                                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                tcg.Schedule_Occupation_Id,
                                                                                                occ.Schedule_Occupation_Id
                                                                                            )
                                                   AND sched_occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule                   sched
                                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ps_Pay_Sheet                  ps
                                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND ps.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Eo_Eor_Loan_Out_Corp          loc
                                                ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                   AND loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Pay_Type                   pt
                                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                   AND pt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Type              tt
                                                ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                   AND tt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcha.Is_Deleted = 0
                                    WHERE
                                            tcg.Timecard_Day_Id IS NULL
                                            --AND tcg.is_pensionable = 1
                                            AND ig.Eor_Id = @P_Eor_Id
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
                                                    @P_Batch_To IS NULL
                                                    OR
                                                        (
                                                            pb.Batch_Id >= @P_Batch_To
                                                            AND pb.Batch_Id <= @P_Batch_To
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
                                                                SELECT
                                                                    #tmp_client_id.client_id
                                                                FROM
                                                                    #tmp_client_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Project_Id IS NULL
                                                    OR (proj.Project_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_project_id.project_id
                                                                FROM
                                                                    #tmp_project_id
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
                                                    @P_Work_Date_From IS NULL
                                                    OR
                                                        (
                                                            tcg.Work_Start_Date >= @P_Work_Date_From
                                                            AND tcg.Work_Start_Date <= @P_Work_Date_To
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
                                                    @P_Ssn_From IS NULL
                                                    OR
                                                        (
                                                            ps.Ssn >= @P_Ssn_From
                                                            AND ps.Ssn <= @P_Ssn_To
                                                        )
                                                )
                                            AND
                                                (
                                                    @P_Union_Local_Id_From IS NULL
                                                    OR (un.Union_Local_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_union_local_id.union_local_id
                                                                FROM
                                                                    #tmp_union_local_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Work_State_From IS NULL
                                                    OR (tcg.Work_State IN
                                                            (
                                                                SELECT
                                                                    #tmp_work_state_id.work_state_id
                                                                FROM
                                                                    #tmp_work_state_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Contract_Id_From IS NULL
                                                    OR (cont.Contract_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_contract_id.contract_id
                                                                FROM
                                                                    #tmp_contract_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    (
                                                        @P_Show_Adjustment = 0
                                                        AND pb.Batch_Type != 'Adjustment'
                                                    ) -- exclude adjustments 
                                                    OR
                                                        (
                                                            @P_Show_Adjustment = 2
                                                            AND pb.Batch_Type = 'Adjustment'
                                                        ) -- adjustments only
                                                    OR (ISNULL(@P_Show_Adjustment, 1) = 1) -- include (default)
                                                )
                                            AND
                                                (
                                                    ig.Is_Sent_To_Accounting = 1
                                                    OR
                                                        (
                                                            (
                                                                @P_Invoice_From IS NOT NULL
                                                                AND @P_Invoice_From = @P_Invoice_To
                                                            )
                                                            OR
                                                                (
                                                                    @P_Batch_To IS NOT NULL
                                                                    AND @P_Batch_To = @P_Batch_To
                                                                )
                                                        )
                                                )
                                    --Expenses
                                    UNION ALL
                                    SELECT
                                            inv.Invoice_Num,
                                            pb.Batch_Id,
                                            un.Union_Local_Id,
                                            un.Description,
                                            un.Union_Id,
                                            cont.Contract_Id,
                                            cont.Contract_Name,
                                            cl.Client_Name,
                                            proj.Proj_Name,
                                            ps.Pay_Date,
                                            ps.Eor_Employee_Id,
                                            emp_m.SSN,
                                            CONCAT(
                                                      emp_m.Last_Name, IIF(emp_m.Last_Name IS NULL, '', ', '),
                                                      emp_m.First_Name,
                                                      IIF(emp_m.Middle_Initial IS NULL, '', ' ' + emp_m.Middle_Initial)
                                                  )                     AS employee_name,
                                            sched_occ.Schedule_Occupation_Id,
                                            sched_occ.Description       AS job_desc,
                                            tcg.Expense_Quantity        AS g_hours,
                                            tcg.Expense_Amount,
                                            0                           AS Pensionalable_wages,
                                            tcg.Expense_Date,
                                            tcg.Expense_Date,
                                            tch.Timecard_Header_Id,
                                            0                           AS hrc_range_work_days,
                                            tcg.Expense_Date            AS non_range_work_days,
                                            pt.Is_Fringeable,
                                            0                           is_union_ded,
                                            CONVERT(VARCHAR(100), NULL) AS rate_group,
                                            ISNULL(tcha.Is_Negative_Adjustment, 0),
                                            su_loc.Loc_Code             AS Location_Id,
                                            ''                          AS Week_ending_date
                                    FROM
                                            CapsPay.Pr_Invoice_Group              ig
                                        INNER JOIN
                                            CapsPay.Pr_Invoice                    inv
                                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                   AND inv.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pa_Batch                      pb
                                                ON pb.Invoice_Id = inv.Invoice_Id
                                                   AND pb.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Header            tch
                                                ON tch.Batch_Id = pb.Batch_Id
                                                   AND tch.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.vw_Tc_Expense                 tcg
                                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Su_Location                   su_loc
                                                ON tcg.Location_Id = su_loc.Location_Id
                                                   AND su_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project_Location           proj_loc
                                                ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                                                   AND proj_loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project                    proj
                                                ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Client                     cl
                                                ON cl.Client_Id = proj.Client_Id
                                                   AND cl.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Contract                   cont
                                                ON cont.Contract_Id = tch.Contract_Id
                                                   AND cont.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Union_Local                un
                                                ON un.Union_Local_Id = tch.Union_Local_Id
                                                   AND un.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Hg_Contract_Type              cont_type
                                                ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                                                   AND cont_type.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Aa_Eor                        eor
                                                ON eor.Eor_Id = ig.Eor_Id
                                                   AND eor.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Office                     ofc
                                                ON ofc.Office_Id = ig.Office_Id
                                                   AND ofc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee               emp
                                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                   AND emp.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                                ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                   AND emp_m.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Em_Occupation                 occ
                                                ON occ.Occupation_Id = tch.Occupation_Id
                                                   AND occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule_Occupation        sched_occ
                                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                tcg.Schedule_Occupation_Id,
                                                                                                occ.Schedule_Occupation_Id
                                                                                            )
                                                   AND sched_occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule                   sched
                                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ps_Pay_Sheet                  ps
                                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND ps.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Eo_Eor_Loan_Out_Corp          loc
                                                ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                   AND loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Pay_Type                   pt
                                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                   AND pt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Type              tt
                                                ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                   AND tt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcha.Is_Deleted = 0
                                    WHERE
                                            ig.Eor_Id = @P_Eor_Id
                                            AND tcg.Is_Fringeable = 1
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
                                                    @P_Batch_To IS NULL
                                                    OR
                                                        (
                                                            pb.Batch_Id >= @P_Batch_To
                                                            AND pb.Batch_Id <= @P_Batch_To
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
                                                                SELECT
                                                                    #tmp_client_id.client_id
                                                                FROM
                                                                    #tmp_client_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Project_Id IS NULL
                                                    OR (proj.Project_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_project_id.project_id
                                                                FROM
                                                                    #tmp_project_id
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
                                                    @P_Work_Date_From IS NULL
                                                    OR
                                                        (
                                                            tcg.Expense_Date >= @P_Work_Date_From
                                                            AND tcg.Expense_Date <= @P_Work_Date_To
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
                                                    @P_Ssn_From IS NULL
                                                    OR
                                                        (
                                                            ps.Ssn >= @P_Ssn_From
                                                            AND ps.Ssn <= @P_Ssn_To
                                                        )
                                                )
                                            AND
                                                (
                                                    @P_Union_Local_Id_From IS NULL
                                                    OR (un.Union_Local_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_union_local_id.union_local_id
                                                                FROM
                                                                    #tmp_union_local_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Work_State_From IS NULL
                                                    OR (tcg.Work_State IN
                                                            (
                                                                SELECT
                                                                    #tmp_work_state_id.work_state_id
                                                                FROM
                                                                    #tmp_work_state_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Contract_Id_From IS NULL
                                                    OR (cont.Contract_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_contract_id.contract_id
                                                                FROM
                                                                    #tmp_contract_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    (
                                                        @P_Show_Adjustment = 0
                                                        AND pb.Batch_Type != 'Adjustment'
                                                    ) -- exclude adjustments 
                                                    OR
                                                        (
                                                            @P_Show_Adjustment = 2
                                                            AND pb.Batch_Type = 'Adjustment'
                                                        ) -- adjustments only
                                                    OR (ISNULL(@P_Show_Adjustment, 1) = 1) -- include (default)
                                                )
                                            AND
                                                (
                                                    ig.Is_Sent_To_Accounting = 1
                                                    OR
                                                        (
                                                            (
                                                                @P_Invoice_From IS NOT NULL
                                                                AND @P_Invoice_From = @P_Invoice_To
                                                            )
                                                            OR
                                                                (
                                                                    @P_Batch_To IS NOT NULL
                                                                    AND @P_Batch_To = @P_Batch_To
                                                                )
                                                        )
                                                )
                                    --Other Pay
                                    UNION ALL
                                    SELECT
                                            inv.Invoice_Num,
                                            pb.Batch_Id,
                                            un.Union_Local_Id,
                                            un.Description,
                                            un.Union_Id,
                                            cont.Contract_Id,
                                            cont.Contract_Name,
                                            cl.Client_Name,
                                            proj.Proj_Name,
                                            ps.Pay_Date,
                                            ps.Eor_Employee_Id,
                                            emp_m.SSN,
                                            CONCAT(
                                                      emp_m.Last_Name, IIF(emp_m.Last_Name IS NULL, '', ', '),
                                                      emp_m.First_Name,
                                                      IIF(emp_m.Middle_Initial IS NULL, '', ' ' + emp_m.Middle_Initial)
                                                  )                     AS employee_name,
                                            sched_occ.Schedule_Occupation_Id,
                                            sched_occ.Description       AS job_desc,
                                            tcg.Other_Pay_Quantity      AS g_hours,
                                            tcg.Other_Pay_Total_Gross,
                                            0                           AS Pensionalable_wages,
                                            tcg.Other_Pay_Date,
                                            tcg.Other_Pay_Date,
                                            tch.Timecard_Header_Id,
                                            0                           AS hrc_range_work_days,
                                            tcg.Other_Pay_Date          AS non_range_work_days,
                                            pt.Is_Fringeable,
                                            0                           is_union_ded,
                                            CONVERT(VARCHAR(100), NULL) AS rate_group,
                                            ISNULL(tcha.Is_Negative_Adjustment, 0),
                                            ''                          AS Location_Id,
                                            ''                          AS Week_ending_date
                                    FROM
                                            CapsPay.Pr_Invoice_Group              ig
                                        INNER JOIN
                                            CapsPay.Pr_Invoice                    inv
                                                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                   AND inv.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pa_Batch                      pb
                                                ON pb.Invoice_Id = inv.Invoice_Id
                                                   AND pb.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Tc_Timecard_Header            tch
                                                ON tch.Batch_Id = pb.Batch_Id
                                                   AND tch.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.vw_Tc_Other_Pay               tcg
                                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Project                    proj
                                                ON proj.Project_Id = pb.Project_Id
                                                   AND proj.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Cl_Client                     cl
                                                ON cl.Client_Id = proj.Client_Id
                                                   AND cl.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Contract                   cont
                                                ON cont.Contract_Id = tch.Contract_Id
                                                   AND cont.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Union_Local                un
                                                ON un.Union_Local_Id = tch.Union_Local_Id
                                                   AND un.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Hg_Contract_Type              cont_type
                                                ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                                                   AND cont_type.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Aa_Eor                        eor
                                                ON eor.Eor_Id = ig.Eor_Id
                                                   AND eor.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ax_Office                     ofc
                                                ON ofc.Office_Id = ig.Office_Id
                                                   AND ofc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee               emp
                                                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                   AND emp.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Eo_Eor_Employee_Master        emp_m
                                                ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                   AND emp_m.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Em_Occupation                 occ
                                                ON occ.Occupation_Id = tch.Occupation_Id
                                                   AND occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule_Occupation        sched_occ
                                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                tcg.Schedule_Occupation_Id,
                                                                                                occ.Schedule_Occupation_Id
                                                                                            )
                                                   AND sched_occ.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Hg_Schedule                   sched
                                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                                   AND sched.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Ps_Pay_Sheet                  ps
                                                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND ps.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Eo_Eor_Loan_Out_Corp          loc
                                                ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                                   AND loc.Is_Deleted = 0
                                        INNER JOIN
                                            CapsPay.Pr_Pay_Type                   pt
                                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                   AND pt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Type              tt
                                                ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                                                   AND tt.Is_Deleted = 0
                                        LEFT JOIN
                                            CapsPay.Tc_Timecard_Header_Adjustment tcha
                                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcha.Is_Deleted = 0
                                    WHERE
                                            ig.Eor_Id = @P_Eor_Id
                                            AND tcg.Is_Fringeable = 1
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
                                                    @P_Batch_To IS NULL
                                                    OR
                                                        (
                                                            pb.Batch_Id >= @P_Batch_To
                                                            AND pb.Batch_Id <= @P_Batch_To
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
                                                                SELECT
                                                                    #tmp_client_id.client_id
                                                                FROM
                                                                    #tmp_client_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Project_Id IS NULL
                                                    OR (proj.Project_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_project_id.project_id
                                                                FROM
                                                                    #tmp_project_id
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
                                                    @P_Work_Date_From IS NULL
                                                    OR
                                                        (
                                                            tcg.Other_Pay_Date >= @P_Work_Date_From
                                                            AND tcg.Other_Pay_Date <= @P_Work_Date_To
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
                                                    @P_Ssn_From IS NULL
                                                    OR
                                                        (
                                                            ps.Ssn >= @P_Ssn_From
                                                            AND ps.Ssn <= @P_Ssn_To
                                                        )
                                                )
                                            AND
                                                (
                                                    @P_Union_Local_Id_From IS NULL
                                                    OR (un.Union_Local_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_union_local_id.union_local_id
                                                                FROM
                                                                    #tmp_union_local_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Work_State_From IS NULL
                                                    OR (tcg.Work_State IN
                                                            (
                                                                SELECT
                                                                    #tmp_work_state_id.work_state_id
                                                                FROM
                                                                    #tmp_work_state_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    @P_Contract_Id_From IS NULL
                                                    OR (cont.Contract_Id IN
                                                            (
                                                                SELECT
                                                                    #tmp_contract_id.contract_id
                                                                FROM
                                                                    #tmp_contract_id
                                                            )
                                                       )
                                                )
                                            AND
                                                (
                                                    (
                                                        @P_Show_Adjustment = 0
                                                        AND pb.Batch_Type != 'Adjustment'
                                                    ) -- exclude adjustments 
                                                    OR
                                                        (
                                                            @P_Show_Adjustment = 2
                                                            AND pb.Batch_Type = 'Adjustment'
                                                        ) -- adjustments only
                                                    OR (ISNULL(@P_Show_Adjustment, 1) = 1) -- include (default)
                                                )
                                            AND
                                                (
                                                    ig.Is_Sent_To_Accounting = 1
                                                    OR
                                                        (
                                                            (
                                                                @P_Invoice_From IS NOT NULL
                                                                AND @P_Invoice_From = @P_Invoice_To
                                                            )
                                                            OR
                                                                (
                                                                    @P_Batch_To IS NOT NULL
                                                                    AND @P_Batch_To = @P_Batch_To
                                                                )
                                                        )
                                                )
                                ) AS a;
            END;

        CREATE INDEX Ix_#tmp_gross_lines
            ON #tmp_gross_lines (row_num, timecard_header_id, work_start_date, contract_id, union_local_id);

        CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines (timecard_header_id);

        SELECT
                tcg.row_num,
                un_cont.Union_Contract_Id,
                MAX(rg.Effective_Date) AS max_effective_date
        INTO    #tmp_rownum_unc_max_effective_rg
        FROM
                #tmp_gross_lines                        tcg
            INNER JOIN
                CapsPay.Hg_Union_Contract               un_cont
                    ON un_cont.Contract_Id = tcg.contract_id
                       AND un_cont.Union_Local_Id = tcg.union_local_id
                       AND un_cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Union_Contract_Benefit_Group rg
                    ON rg.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND rg.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cc_Benefit_Group                bg
                    ON bg.Benefit_Group_Id = rg.Benefit_Group_Id
                       AND bg.Is_Deleted = 0
        WHERE
                tcg.work_start_date >= rg.Effective_Date
        GROUP BY
                tcg.row_num,
                un_cont.Union_Contract_Id;

        CREATE INDEX Ix_#tmp_rownum_unc_max_effective_rg
            ON #tmp_rownum_unc_max_effective_rg (row_num, Union_Contract_Id, max_effective_date);

        --rate group and benefit group mapping
        UPDATE
                tcg
        SET
                tcg.rate_group = rg.Rate_Group
        FROM
                #tmp_gross_lines                        tcg
            INNER JOIN
                #tmp_rownum_unc_max_effective_rg        max_effective_date_rg
                    ON max_effective_date_rg.row_num = tcg.row_num
            INNER JOIN
                CapsPay.Hg_Union_Contract_Benefit_Group rg
                    ON rg.Union_Contract_Id = max_effective_date_rg.Union_Contract_Id
                       AND rg.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cc_Benefit_Group                bg
                    ON bg.Benefit_Group_Id = rg.Benefit_Group_Id
                       AND bg.Is_Deleted = 0
        WHERE
                max_effective_date_rg.max_effective_date = rg.Effective_Date;

        --tch keys	 
        SELECT DISTINCT
               #tmp_gross_lines.timecard_header_id
        INTO   #tmp_tch_keys
        FROM
               #tmp_gross_lines;

        CREATE INDEX Ix_#tmp_tch_keys_timecard_header_id
            ON #tmp_tch_keys (timecard_header_id);

        CREATE INDEX Ix_#tmp_gross_lines_invoice_num
            ON #tmp_gross_lines (invoice_num)
            INCLUDE (batch_id);

        SELECT DISTINCT
               t.invoice_num,
               STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', i.batch_id)
                       FROM
                              #tmp_gross_lines i
                       WHERE
                              i.invoice_num = t.invoice_num
                       FOR XML PATH('')
                   ), 1, 1, ''
                    ) AS batch_id
        INTO   #tmp_inv_batches
        FROM
               #tmp_gross_lines t;

        SELECT
                tcf.Tc_Fringe_Id,
                un_cont.Union_Contract_Id,
                MAX(rg.Effective_Date) AS max_effective_date
        INTO    #tmp_max_union_effective_date
        FROM
                #tmp_tch_keys                           tchk
            INNER JOIN
                CapsPay.Tc_Fringe                       tcf
                    ON tcf.Timecard_Header_Id = tchk.timecard_header_id
                       AND tcf.Is_Deleted = 0
            INNER JOIN
                CapsPay.Tc_Timecard_Day                 tcd
                    ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                       AND tcd.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation          sched_occ
                    ON sched_occ.Schedule_Occupation_Id = ISNULL(tcf.Schedule_Occupation_Id, tcd.Schedule_Occupation_Id)
                       AND sched_occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule                     sched
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Union_Contract               un_cont
                    ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Union_Contract_Benefit_Group rg
                    ON rg.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND rg.Is_Deleted = 0
        WHERE
                tcd.G_Date >= rg.Effective_Date
        GROUP BY
                tcf.Tc_Fringe_Id,
                un_cont.Union_Contract_Id;

        CREATE INDEX Ix_#tmp_max_union_effective_date
            ON #tmp_max_union_effective_date (Tc_Fringe_Id, Union_Contract_Id, max_effective_date);

        SELECT
                tcf.Timecard_Header_Id,
                tcd.Timecard_Day_Id,
                MAX(COALESCE(frld.Effective_Date, tcd.G_Date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
        INTO    #tmp_max_fringe_effective_date
        FROM
                #tmp_tch_keys                 tchk
            INNER JOIN
                CapsPay.Tc_Fringe             tcf
                    ON tchk.timecard_header_id = tcf.Timecard_Header_Id
                       AND tcf.Is_Deleted = 0
            INNER JOIN
                CapsPay.Tc_Timecard_Day       tcd
                    ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                       AND tcd.Is_Deleted = 0
            INNER JOIN
                CapsPay.Fr_Fringe_Line_Detail frld
                    ON frld.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
        WHERE
                tcd.G_Date >= frld.Effective_Date
        GROUP BY
                tcf.Timecard_Header_Id,
                tcd.Timecard_Day_Id;

        CREATE INDEX Ix_#tmp_max_fringe_effective_date
            ON #tmp_max_fringe_effective_date (Timecard_Header_Id, Timecard_Day_Id);

        SELECT
                inv.Invoice_Num                                                                        AS invoice_num,
                invb.batch_id                                                                          AS batch_id,
                un.Union_Local_Id,
                cont.Contract_Id,
                ps.Ssn                                                                                 AS ssn,
                tcf.Schedule_Occupation_Id                                                             AS Schedule_Occupation_Id,
                SUM(IIF(ISNULL(lkp.Description, tcf.Calc_By) = 'Per Hour', tcf.Fringe_Quantity, NULL)) AS pension_hours,
                rg.Rate_Group                                                                          AS rate_group,
                ISNULL(tcha.Is_Negative_Adjustment, 0)                                                 AS Is_Negative_Adjustment
        INTO    #tmp_fringe_pension_hours
        FROM
                #tmp_tch_keys                           tchk
            INNER JOIN
                CapsPay.Tc_Timecard_Header              tch
                    ON tch.Timecard_Header_Id = tchk.timecard_header_id
                       AND tch.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pa_Batch                        pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pr_Invoice                      inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pr_Invoice_Group                ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
            INNER JOIN
                CapsPay.Tc_Timecard_Day                 tcd
                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
            INNER JOIN
                CapsPay.Tc_Fringe                       tcf
                    ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
                       AND tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
                       AND tcf.Is_Deleted = 0
            INNER JOIN
                CapsPay.Fr_Fringe_Line                  frl
                    ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                       AND frl.Is_Info_Only = 0
            --AND frl.is_deleted = 0
            INNER JOIN
                CapsPay.Fr_Fringe_Type                  fr_type
                    ON fr_type.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
                       AND fr_type.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Su_Lookup                       lkp
                    ON lkp.Value = tcf.Calc_By
                       AND lkp.Lookup_Name = 'RATE_TYPE'
                       AND lkp.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ps_Pay_Sheet                    ps
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation          sched_occ
                    ON sched_occ.Schedule_Occupation_Id = COALESCE(
                                                                      tcf.Schedule_Occupation_Id,
                                                                      tcd.Schedule_Occupation_Id
                                                                  )
                       AND sched_occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule                     sched
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Union_Contract               un_cont
                    ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Contract                     cont
                    ON cont.Contract_Id = un_cont.Contract_Id
                       AND cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ax_Union_Local                  un
                    ON un.Union_Local_Id = un_cont.Union_Local_Id
                       AND un.Is_Deleted = 0
            LEFT JOIN
                #tmp_max_union_effective_date           max_rg
                    ON max_rg.Tc_Fringe_Id = tcf.Tc_Fringe_Id
            LEFT JOIN
                CapsPay.Hg_Union_Contract_Benefit_Group rg
                    ON rg.Union_Contract_Id = max_rg.Union_Contract_Id
                       AND rg.Is_Deleted = 0
                       AND rg.Effective_Date = max_rg.max_effective_date
            LEFT JOIN
                CapsPay.Cc_Benefit_Group                bg
                    ON bg.Benefit_Group_Id = rg.Benefit_Group_Id
                       AND bg.Is_Deleted = 0
            LEFT JOIN
                #tmp_inv_batches                        invb
                    ON invb.invoice_num = inv.Invoice_Num
            LEFT JOIN
                #tmp_max_fringe_effective_date          AS max_fringe_effective_date
                    ON max_fringe_effective_date.Timecard_Header_Id = tcf.Timecard_Header_Id
                       AND max_fringe_effective_date.Timecard_Day_Id = tcf.Timecard_Day_Id
            LEFT JOIN
                CapsPay.Tc_Timecard_Header_Adjustment   tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcha.Is_Deleted = 0
        WHERE
                (
                    frl.Is_Pay_To_Employee = 0
                    OR
                        (
                            fr_type.Fringe_Type = 'LEGEDUC'
                            AND frl.Is_Pay_To_Employee = 1
                        )
                )
                AND
                    (
                        fr_type.Is_Holiday = 0
                        AND fr_type.Is_Vacation = 0
                    )
        GROUP BY
                inv.Invoice_Num,
                invb.batch_id,
                un.Union_Local_Id,
                cont.Contract_Id,
                ps.Ssn,
                tcf.Schedule_Occupation_Id,
                rg.Rate_Group,
                --bg.benefit_group,
                ISNULL(tcha.Is_Negative_Adjustment, 0),
                frl.Fr_Fringe_Line_Id;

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
                Location_Id            VARCHAR(500)
            );

        INSERT INTO #tmp_work_dates
                    SELECT DISTINCT
                           CASE @P_Aggregate_By
                               WHEN 'Invoice'
                                   THEN
                                   CONVERT(VARCHAR(255), #tmp_gross_lines.invoice_num)
                               WHEN 'Project'
                                   THEN
                                   #tmp_gross_lines.proj_name
                               WHEN 'Rate Group'
                                   THEN
                                   ISNULL(#tmp_gross_lines.rate_group, '')
                               WHEN 'Employee'
                                   THEN
                                   CONVERT(VARCHAR(255), #tmp_gross_lines.invoice_num)
                               ELSE
                                   CONVERT(VARCHAR(255), #tmp_gross_lines.invoice_num)
                           END                              AS aggregate_by,
                           CASE
                               WHEN LEN(#tmp_gross_lines.ssn) > 8
                                   THEN
                                   STUFF((STUFF(#tmp_gross_lines.ssn, 4, 0, '-')), 7, 0, '-')
                               ELSE
                                   #tmp_gross_lines.ssn
                           END                              AS ssn,
                           #tmp_gross_lines.schedule_occupation_id,
                           #tmp_gross_lines.work_start_date AS min_work_date,
                           #tmp_gross_lines.work_end_date   AS max_work_date,
                           #tmp_gross_lines.Week_ending_date,
                           Location_Id
                    FROM
                           #tmp_gross_lines;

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
                location_id            VARCHAR(500)
            );

        SET @V_Pay_Sheets =
            (
                SELECT
                    COUNT(*)
                FROM
                    #tmp_work_dates
            );

        WHILE @J <= @V_Pay_Sheets
            BEGIN
                SELECT
                    @V_Min_Work_Date = #tmp_work_dates.min_work_date,
                    @V_Max_Work_Date = #tmp_work_dates.max_work_date
                FROM
                    #tmp_work_dates
                WHERE
                    #tmp_work_dates.rownum = @J;

                SET @V_Date_Diff = DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date);

                WHILE @I <= @V_Date_Diff
                    BEGIN
                        INSERT INTO #generic_gross_dates_stuff
                                    SELECT DISTINCT
                                           #tmp_work_dates.aggregate_by,
                                           #tmp_work_dates.ssn,
                                           #tmp_work_dates.schedule_occupation_id,
                                           DATEADD(DAY, @I, @V_Min_Work_Date),
                                           DATEADD(DAY, @I, @V_Max_Work_Date),
                                           DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
                                           MONTH(DATEADD(DAY, @I, @V_Min_Work_Date))         AS dm,
                                           YEAR(DATEADD(DAY, @I, @V_Min_Work_Date))          AS dy,
                                           Week_ending_date,
                                           Location_Id
                                    FROM
                                           #tmp_work_dates
                                    WHERE
                                           #tmp_work_dates.rownum = @J;

                        SET @I = @I + 1;
                    END;

                SET @I = 0;
                SET @J = @J + 1;
            END;

        SELECT DISTINCT
               *
        INTO   #generic_dates_stuff
        FROM
               #generic_gross_dates_stuff;

        CREATE INDEX Ix_#generic_dates_stuff
            ON #generic_dates_stuff (aggregate_by, ssn, schedule_occupation_id, dy, dm)
            INCLUDE (dt);

        SELECT DISTINCT
               t2.aggregate_by,
               t2.ssn,
               t2.schedule_occupation_id,
               t2.location_id,
               DENSE_RANK() OVER (ORDER BY
                                      dy,
                                      dm
                                 ) AS rk,
               dy,
               CONCAT(' ', dm, '/', STUFF(
                                        (
                                            SELECT
                                                CONCAT(', ', dt)
                                            FROM
                                                #generic_dates_stuff AS t1
                                            WHERE
                                                t1.aggregate_by = t2.aggregate_by
                                                AND t1.ssn = t2.ssn
                                                AND t1.schedule_occupation_id = t2.schedule_occupation_id
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                                AND t1.Week_ending_date = t2.Week_ending_date
                                                AND t1.location_id = t2.location_id
                                            GROUP BY
                                                dt
                                            ORDER BY
                                                CONVERT(INT, dt)
                                            FOR XML PATH('')
                                        ), 1, 1, ''
                                         )
                     )             AS returnval,
               t2.Week_ending_date
        INTO   #generic_dates_stuff2
        FROM
               #generic_dates_stuff AS t2;

        CREATE INDEX Ix_#generic_dates_stuff2
            ON #generic_dates_stuff2 (aggregate_by, ssn, schedule_occupation_id, dy)
            INCLUDE (returnval);

        SELECT DISTINCT
               t2.aggregate_by,
               t2.ssn,
               t2.schedule_occupation_id,
               t2.location_id,
               DENSE_RANK() OVER (ORDER BY
                                      t2.dy
                                 ) AS rk,
               CONCAT(STUFF(
                          (
                              SELECT
                                  CONCAT(',', t1.returnval)
                              FROM
                                  #generic_dates_stuff2 t1
                              WHERE
                                  t1.aggregate_by = t2.aggregate_by
                                  AND t1.ssn = t2.ssn
                                  AND t1.schedule_occupation_id = t2.schedule_occupation_id
                                  AND t1.dy = t2.dy
                                  AND t1.Week_ending_date = t2.Week_ending_date
                                  AND t1.location_id = t2.location_id
                              ORDER BY
                                  t1.rk
                              FOR XML PATH('')
                          ), 1, 1, ''
                           ), '/', t2.dy
                     )             AS returnval,
               t2.Week_ending_date
        INTO   #generic_dates_stuff3
        FROM
               #generic_dates_stuff2 t2;

        CREATE INDEX Ix_#generic_dates_stuff3
            ON #generic_dates_stuff3 (aggregate_by, ssn, schedule_occupation_id)
            INCLUDE (returnval);

        SELECT DISTINCT
               t2.aggregate_by,
               t2.ssn,
               t2.schedule_occupation_id,
               t2.location_id,
               STUFF(
                   (
                       SELECT
                           CONCAT(',', t1.returnval)
                       FROM
                           #generic_dates_stuff3 t1
                       WHERE
                           t1.aggregate_by = t2.aggregate_by
                           AND t1.ssn = t2.ssn
                           AND t1.schedule_occupation_id = t2.schedule_occupation_id
                           AND t1.Week_ending_date = t2.Week_ending_date
                           AND t1.location_id = t2.location_id
                       ORDER BY
                           t1.rk
                       FOR XML PATH('')
                   ), 1, 1, ''
                    ) AS returnval,
               t2.Week_ending_date
        INTO   #generic_dates_stuff4
        FROM
               #generic_dates_stuff3 t2;

        CREATE INDEX Ix_#generic_dates_stuff4
            ON #generic_dates_stuff4 (aggregate_by, ssn, schedule_occupation_id, location_id)
            INCLUDE (returnval);

        ---------------------------------------------------------------------------------------
        --fringes and deductions
        SELECT
             a.Invoice_Num,
             a.Batch_Id,
             a.Eor_Employee_Id,
             a.ssn,
             a.Schedule_Occupation_Id,
             CONVERT(DECIMAL(18, 2), SUM(a.union_dues)) AS union_dues,
             CONVERT(DECIMAL(18, 2), SUM(a.[401k]))     AS [401k],
             CONVERT(DECIMAL(18, 2), SUM(a.iap_amount)) AS iap_amount,
             Is_Negative_Adjustment,
             CONVERT(DECIMAL(18, 2), SUM(a.leg_edu))    AS leg_edu,
             contractId,
             unionId,
             a.Timecard_Header_Id
        INTO #tmp_ded
        FROM
             ( --fringes
                 SELECT
                         inv.Invoice_Num,
                         pb.Batch_Id,
                         ps.Eor_Employee_Id,
                         CASE
                             WHEN LEN(ps.Ssn) > 8
                                 THEN
                                 STUFF((STUFF(ps.Ssn, 4, 0, '-')), 7, 0, '-')
                             ELSE
                                 ps.Ssn
                         END                                                                AS ssn,
                         ISNULL(tcf.Schedule_Occupation_Id, tcd.Schedule_Occupation_Id)     AS Schedule_Occupation_Id,
                         0.00                                                               AS union_dues,
                         IIF(fr_type.Is_401K = 1, tcf.Fringe_Amount, 0.00)                  AS [401k],
                         IIF(fr_type.Fringe_Sub_Type LIKE '%IAP%', tcf.Fringe_Amount, 0.00) AS iap_amount,
                         ISNULL(tcha.Is_Negative_Adjustment, 0)                             AS Is_Negative_Adjustment,
                         0                                                                  AS leg_edu,
                         ucon.Contract_Id                                                   AS contractId,
                         ucon.Union_Local_Id                                                AS unionId,
                         tch.Timecard_Header_Id
                 FROM
                         CapsPay.Pr_Invoice                    inv
                     INNER JOIN
                         CapsPay.Pa_Batch                      pb
                             ON inv.Invoice_Id = pb.Invoice_Id
                                AND pb.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Tc_Timecard_Header            tch
                             ON pb.Batch_Id = tch.Batch_Id
                                AND tch.Is_Deleted = 0
                     INNER JOIN
                         #tmp_tch_keys                         tchk
                             ON tchk.timecard_header_id = tch.Timecard_Header_Id
                                AND tch.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Tc_Fringe                     tcf
                             ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
                                AND tcf.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Hg_Schedule_Occupation        scdocc
                             ON scdocc.Schedule_Occupation_Id = tcf.Schedule_Occupation_Id
                                AND scdocc.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Hg_Schedule                   sch
                             ON sch.Schedule_Id = scdocc.Schedule_Id
                     INNER JOIN
                         CapsPay.Hg_Union_Contract             ucon
                             ON ucon.Union_Contract_Id = sch.Union_Contract_Id
                     INNER JOIN
                         CapsPay.Fr_Fringe_Line                frl
                             ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                                AND frl.Is_Info_Only = 0
                     --AND frl.is_deleted = 0
                     INNER JOIN
                         CapsPay.Fr_Fringe_Type                fr_type
                             ON fr_type.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
                                AND fr_type.Is_Deleted = 0
                     LEFT JOIN
                         CapsPay.Su_Lookup                     lkp
                             ON lkp.Value = tcf.Calc_By
                                AND lkp.Lookup_Name = 'RATE_TYPE'
                                AND lkp.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Ps_Pay_Sheet                  ps
                             ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                AND ps.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Tc_Timecard_Day               tcd
                             ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                                AND tcd.Is_Deleted = 0
                     LEFT JOIN
                         CapsPay.Tc_Timecard_Header_Adjustment tcha
                             ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                AND tcha.Is_Deleted = 0
                     LEFT JOIN
                         (
                             SELECT
                                     tcf.Timecard_Header_Id,
                                     tcd.Timecard_Day_Id,
                                     MAX(COALESCE(frld.Effective_Date, tcd.G_Date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
                             FROM
                                     #tmp_tch_keys                 tchk
                                 INNER JOIN
                                     CapsPay.Tc_Fringe             tcf
                                         ON tchk.timecard_header_id = tcf.Timecard_Header_Id
                                            AND tcf.Is_Deleted = 0
                                 INNER JOIN
                                     CapsPay.Tc_Timecard_Day       tcd
                                         ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                                            AND tcd.Is_Deleted = 0
                                 INNER JOIN
                                     CapsPay.Fr_Fringe_Line_Detail frld
                                         ON frld.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                             WHERE
                                     tcd.G_Date >= frld.Effective_Date
                             GROUP BY
                                     tcf.Timecard_Header_Id,
                                     tcd.Timecard_Day_Id
                         )                                     AS max_fringe_effective_date
                             ON max_fringe_effective_date.Timecard_Header_Id = tcf.Timecard_Header_Id
                                AND max_fringe_effective_date.Timecard_Day_Id = tcf.Timecard_Day_Id
                 WHERE
                         (
                             frl.Is_Pay_To_Employee = 0
                             OR
                                 (
                                     fr_type.Fringe_Type = 'LEGEDUC'
                                     AND frl.Is_Pay_To_Employee = 1
                                 )
                         )
                         AND
                             (
                                 fr_type.Is_Holiday = 0
                                 AND fr_type.Is_Vacation = 0
                             )
                 UNION ALL
                 --deductions
                 SELECT
                         inv.Invoice_Num,
                         pb.Batch_Id,
                         ps.Eor_Employee_Id,
                         CASE
                             WHEN LEN(ps.Ssn) > 8
                                 THEN
                                 STUFF((STUFF(ps.Ssn, 4, 0, '-')), 7, 0, '-')
                             ELSE
                                 ps.Ssn
                         END                                                                                          AS ssn,
                         sched_occ.Schedule_Occupation_Id,
                         IIF(
                             (
                                 (
                                     UPPER(ded_class.Description) LIKE '%UNION DUES%'
                                     OR ded_type.Description LIKE '%UNION DUES%'
                                 )
                                 AND ISNULL(ded_type.Deduction_Type, '')NOT LIKE '%LEGEDUC%'
                             ),
                             ISNULL(tc_ded.Amount, 0.00),
                             0.00)                                                                                    AS union_dues,
                         IIF(
                             (
                                 (
                                     UPPER(ded_class.Description) LIKE '%401K%'
                                     OR ded_type.Description LIKE '%401k%'
                                 )
                                 AND ded_type.Is_Billable_Deduction = 0
                             ),
                             ISNULL(tc_ded.Amount, 0.00),
                             0.00)                                                                                    AS [401k],
                         0.00                                                                                         AS iap_amount,
                         ISNULL(tcha.Is_Negative_Adjustment, 0),
                         IIF(ISNULL(ded_type.Deduction_Type, '') LIKE '%LEGEDUC%', ISNULL(tc_ded.Amount, 0.00), 0.00) AS leg_edu,
                         ISNULL(ucon.Contract_Id, max_tcg_sched_occ.Contract_Id)                                      AS contractId,
                         ISNULL(ucon.Union_Local_Id, max_tcg_sched_occ.Union_Local_Id)                                AS unionId,
                         tch.Timecard_Header_Id
                 FROM
                         #tmp_tch_keys                         tchk
                     INNER JOIN
                         CapsPay.Tc_Timecard_Header            tch
                             ON tchk.timecard_header_id = tch.Timecard_Header_Id
                                AND tch.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Tc_Timecard_Deduction         tc_ded
                             ON tchk.timecard_header_id = tc_ded.Timecard_Header_Id
                                AND tc_ded.Is_Deleted = 0
                                AND tc_ded.Is_Not_Taken = 0
                                AND
                                    (
                                        tc_ded.Union_Contract_Deduction_Id IS NOT NULL
                                        OR tc_ded.Eor_Employee_Deduction_Id IS NOT NULL
                                        OR tc_ded.Is_One_Time_Deduction = 1
                                    )
                     LEFT JOIN
                         CapsPay.Hg_Union_Contract_Deduction   uconded
                             ON uconded.Union_Contract_Deduction_Id = tc_ded.Union_Contract_Deduction_Id
                                AND uconded.Is_Deleted = 0
                     LEFT JOIN
                         CapsPay.Hg_Union_Contract             ucon
                             ON ucon.Union_Contract_Id = uconded.Union_Contract_Id
                                AND ucon.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Pr_Deduction_Type             ded_type
                             ON tc_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                     INNER JOIN
                         CapsPay.Pr_Deduction_Class            ded_class
                             ON ded_type.Deduction_Class_Id = ded_class.Deduction_Class_Id
                     INNER JOIN
                         (
                             SELECT
                                     tcg.Timecard_Header_Id,
                                     cont.Contract_Id,
                                     un.Union_Local_Id,
                                     MAX(tcg.Schedule_Occupation_Id) AS Schedule_Occupation_Id
                             FROM
                                     #tmp_tch_keys             tchk
                                 JOIN
                                     CapsPay.Tc_Timecard_Gross tcg
                                         ON tcg.Timecard_Header_Id = tchk.timecard_header_id
                                            AND tcg.Is_Deleted = 0
                                 JOIN
                                     CapsPay.Hg_Contract       cont
                                         ON cont.Contract_Id = tcg.Contract_Id
                                            AND cont.Is_Deleted = 0
                                 JOIN
                                     CapsPay.Ax_Union_Local    un
                                         ON un.Union_Local_Id = tcg.Union_Local_Id
                                            AND un.Is_Deleted = 0
                             GROUP BY
                                     tcg.Timecard_Header_Id,
                                     cont.Contract_Id,
                                     un.Union_Local_Id
                         )                                     max_tcg_sched_occ
                             ON max_tcg_sched_occ.Timecard_Header_Id = tc_ded.Timecard_Header_Id
                                AND max_tcg_sched_occ.Contract_Id = ISNULL(
                                                                              ucon.Contract_Id,
                                                                              max_tcg_sched_occ.Contract_Id
                                                                          )
                                AND max_tcg_sched_occ.Union_Local_Id = ISNULL(
                                                                                 ucon.Union_Local_Id,
                                                                                 max_tcg_sched_occ.Union_Local_Id
                                                                             )
                     LEFT JOIN
                         CapsPay.Hg_Schedule_Occupation        sched_occ
                             ON max_tcg_sched_occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                                AND sched_occ.Is_Deleted = 0
                     LEFT JOIN
                         CapsPay.Hg_Schedule                   sched
                             ON sched.Union_Contract_Id = ucon.Union_Contract_Id
                                AND sched_occ.Schedule_Id = sched.Schedule_Id
                                AND sched.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Pa_Batch                      pb
                             ON pb.Batch_Id = tch.Batch_Id
                                AND pb.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Pr_Invoice                    inv
                             ON inv.Invoice_Id = pb.Invoice_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN
                         CapsPay.Ps_Pay_Sheet                  ps
                             ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                AND ps.Is_Deleted = 0
                     LEFT JOIN
                         CapsPay.Tc_Timecard_Header_Adjustment tcha
                             ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                AND tcha.Is_Deleted = 0
                     LEFT JOIN
                         (
                             SELECT
                                     tcf.Timecard_Header_Id,
                                     ISNULL(un_cont.Contract_Id, tcg.Contract_Id)                             AS contract_id,
                                     ISNULL(un_cont.Union_Local_Id, tcg.Union_Local_Id)                       AS union_local_id,
                                     MAX(COALESCE(frld.Effective_Date, tcd.G_Date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
                             FROM
                                     #tmp_tch_keys                  tchk
                                 INNER JOIN
                                     CapsPay.Tc_Fringe              tcf
                                         ON tchk.timecard_header_id = tcf.Timecard_Header_Id
                                            AND tcf.Is_Deleted = 0
                                 INNER JOIN
                                     CapsPay.Tc_Timecard_Day        tcd
                                         ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                                            AND tcd.Is_Deleted = 0
                                 INNER JOIN
                                     CapsPay.Fr_Fringe_Line_Detail  frld
                                         ON frld.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                                 INNER JOIN
                                     CapsPay.Hg_Schedule_Occupation sched_occ
                                         ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                         tcf.Schedule_Occupation_Id,
                                                                                         tcd.Schedule_Occupation_Id
                                                                                     )
                                            AND sched_occ.Is_Deleted = 0
                                 INNER JOIN
                                     CapsPay.Tc_Timecard_Gross      tcg
                                         ON tcg.Timecard_Header_Id = tchk.timecard_header_id
                                            AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                                            AND tcg.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                                 LEFT JOIN
                                     CapsPay.Hg_Schedule            sched
                                         ON sched.Schedule_Id = sched_occ.Schedule_Id
                                            AND sched.Is_Deleted = 0
                                 LEFT JOIN
                                     CapsPay.Hg_Union_Contract      un_cont
                                         ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                                            AND tcg.Contract_Id = un_cont.Contract_Id
                                            AND tcg.Union_Local_Id = un_cont.Union_Local_Id
                                            AND un_cont.Is_Deleted = 0
                             WHERE
                                     tcd.G_Date >= frld.Effective_Date
                             GROUP BY
                                     tcf.Timecard_Header_Id,
                                     ISNULL(un_cont.Contract_Id, tcg.Contract_Id),
                                     ISNULL(un_cont.Union_Local_Id, tcg.Union_Local_Id)
                         )                                     AS max_fringe_effective_date
                             ON max_fringe_effective_date.Timecard_Header_Id = tc_ded.Timecard_Header_Id
             ) AS a
        GROUP BY
             a.Invoice_Num,
             a.Batch_Id,
             a.Eor_Employee_Id,
             a.ssn,
             a.Schedule_Occupation_Id,
             Is_Negative_Adjustment,
             contractId,
             unionId,
             a.Timecard_Header_Id;
        DROP TABLE IF EXISTS #pensionablewages;
        SELECT
             batch_id,
             timecard_header_id,
             eor_employee_id,
             invoice_num,
             is_negative_adjustment,
             SUM(Pensionalable_wages) AS Pensionalable_wages
        INTO #pensionablewages
        FROM
             #tmp_gross_lines
        GROUP BY
             batch_id,
             timecard_header_id,
             eor_employee_id,
             invoice_num,
             is_negative_adjustment;

        --SELECT * FROM #tmp_gross_results
        SELECT
                gross.*,
                d.union_dues,
                d.[401k],
                d.leg_edu           AS legd,
                gross.pension_gross AS pg,
                CONVERT(
                           DECIMAL(20, 2),
                           IIF(ISNULL(pw.Pensionalable_wages, 0.00) = 0.00,
                           0.00,
                           (gross.pension_gross / pw.Pensionalable_wages) * d.union_dues)
                       )            AS dues,
                CONVERT(
                           DECIMAL(20, 2),
                           IIF(ISNULL(pw.Pensionalable_wages, 0.00) = 0.00,
                           0.00,
                           (gross.pension_gross / pw.Pensionalable_wages) * d.[401k])
                       )            AS deductions_401k,
                CONVERT(
                           DECIMAL(20, 2),
                           IIF(ISNULL(pw.Pensionalable_wages, 0.00) = 0.00,
                           0.00,
                           (gross.pension_gross / pw.Pensionalable_wages) * d.iap_amount)
                       )            AS IAP,
                CONVERT(
                           DECIMAL(20, 2),
                           IIF(ISNULL(pw.Pensionalable_wages, 0.00) = 0.00,
                           0.00,
                           (gross.pension_gross / pw.Pensionalable_wages) * d.leg_edu)
                       )            AS leg_edu
        INTO    #tmp_gross_results
        FROM
                (
                    SELECT
                        '01-empdtl'                                                                       AS record_type,
                        tcg.invoice_num                                                                   AS invoice_num,
                        tcg.batch_id                                                                      AS batch_id,
                        tcg.description                                                                   AS union_name,
                        tcg.union_id,
                        tcg.contract_name,
                        tcg.client_name,
                        tcg.proj_name,
                        tcg.pay_date                                                                      AS check_date,
                        tcg.eor_employee_id,
                        CASE
                            WHEN LEN(tcg.ssn) > 8
                                THEN
                                STUFF((STUFF(tcg.ssn, 4, 0, '-')), 7, 0, '-')
                            ELSE
                                tcg.ssn
                        END                                                                               AS ssn,
                        tcg.employee_name,
                        tcg.schedule_occupation_id,
                        tcg.job_desc,
                        SUM(tcg.g_hours)                                                                  AS pay_units,
                        SUM(tcg.g_gross)                                                                  AS pay_amount,
                        CONVERT(VARCHAR(255), NULL)                                                       AS fringe_type_desc,
                        SUM(ISNULL(tcg.hrc_range_work_days, 0)) + COUNT(DISTINCT tcg.non_range_work_days) AS emp_days,
                        0                                                                                 AS pension_days,
                        0                                                                                 AS pension_hours,
                        SUM(ISNULL(tcg.Pensionalable_wages, 0))                                           AS pension_gross,
                        0                                                                                 AS fringe_quantity,
                        0.00                                                                              AS fringe_amount,
                        tcg.rate_group                                                                    AS rate_group,
                        CONVERT(VARCHAR(8000), NULL)                                                      AS work_dates,
                        tcg.is_negative_adjustment,
                        tcg.contract_id,
                        tcg.union_local_id,
                        tcg.timecard_header_id,
                        tcg.Location_Id,
                        tcg.Week_ending_date
                    FROM
                        #tmp_gross_lines tcg
                    GROUP BY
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
                            WHEN LEN(tcg.ssn) > 8
                                THEN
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
                )                 gross
            INNER JOIN
                #tmp_ded          d
                    ON d.Batch_Id = gross.batch_id
                       AND d.Timecard_Header_Id = gross.timecard_header_id
                       AND d.Eor_Employee_Id = gross.eor_employee_id
                       AND d.Invoice_Num = gross.invoice_num
                       AND d.Schedule_Occupation_Id = gross.schedule_occupation_id
                       AND d.contractId = gross.contract_id
                       AND d.unionId = gross.union_local_id
                       AND d.Is_Negative_Adjustment = gross.is_negative_adjustment
            INNER JOIN
                #pensionablewages pw
                    ON pw.timecard_header_id = gross.timecard_header_id
                       AND pw.is_negative_adjustment = gross.is_negative_adjustment;



        DROP TABLE IF EXISTS #tmp_Tc_Timecard_Gross;
        SELECT  DISTINCT
                tcg.Timecard_Header_Id,
                tcg.Timecard_Day_Id,
                tcg.Work_End_Date,
                suloc.Loc_Code
        INTO    #tmp_Tc_Timecard_Gross
        FROM
                #tmp_tch_keys              tck
            JOIN
                CapsPay.Tc_Timecard_Header tch
                    ON tch.Timecard_Header_Id = tck.timecard_header_id
                       AND tch.Is_Deleted = 0
            JOIN
                CapsPay.Tc_Timecard_Gross  tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
            JOIN
                CapsPay.Su_Location        suloc
                    ON suloc.Location_Id = tcg.Location_Id
                       AND suloc.Is_Deleted = 0;





        SELECT  DISTINCT
                '02-feedtot'                                                                        AS record_type,
                inv.Invoice_Num                                                                     AS invoice_num,
                invb.batch_id                                                                       AS batch_id,
                un.Description                                                                      AS union_name,
                un.Union_Id,
                cl.Client_Name,
                proj.Proj_Name                                                                      AS proj_name,
                ps.Pay_Date                                                                         AS pay_date,
                CASE
                    WHEN LEN(ps.Ssn) > 8
                        THEN
                        STUFF((STUFF(ps.Ssn, 4, 0, '-')), 7, 0, '-')
                    ELSE
                        ps.Ssn
                END                                                                                 AS ssn,
                CONCAT(
                          ps.Last_Name, IIF(ps.Last_Name IS NULL, '', ', '), ps.First_Name,
                          IIF(ps.Middle_Initial IS NULL, '', ' ' + ps.Middle_Initial)
                      )                                                                             AS employee_name,
                sched_occ.Schedule_Occupation_Id                                                    AS Schedule_Occupation_Id,
                sched_occ.Description                                                               AS job_desc,
                0                                                                                   AS pay_units,
                0                                                                                   AS pay_amount,
                ISNULL(REPLACE(fr_type.Description, ',', ' '), '')                                  AS fringe_type_desc,
                0                                                                                   AS emp_days,
                SUM(IIF(ISNULL(lkp.Description, tcf.Calc_By) = 'Per Day', tcf.Fringe_Quantity, 0))  AS pension_days,
                SUM(IIF(ISNULL(lkp.Description, tcf.Calc_By) = 'Per Hour', tcf.Fringe_Quantity, 0)) AS pension_hours,
                SUM(IIF(ISNULL(lkp.Description, tcf.Calc_By) = '%', tcf.Fringe_Quantity, 0))        AS pension_gross,
                SUM(tcf.Fringe_Quantity)                                                            AS Fringe_Quantity,
                SUM(tcf.Fringe_Amount)                                                              AS fringe_amount,
                rg.Rate_Group                                                                       AS rate_group,
                CONVERT(VARCHAR(8000), NULL)                                                        AS work_dates,
                ISNULL(tcha.Is_Negative_Adjustment, 0)                                              AS Is_Negative_Adjustment, /*for fringes, need not show positive and negative amouts. hardcoded to zero*/
                CONVERT(DECIMAL(18, 2), 0)                                                          AS dues,
                CONVERT(DECIMAL(18, 2), 0)                                                          AS deductions_401k,
                CONVERT(DECIMAL(18, 2), 0)                                                          AS IAP,
                tcg.Loc_Code                                                                        AS Location_Id,
                IIF(tt.Timecard_Type = 'HRC',
                    IIF(DATEPART(Dw, tcg.Work_End_Date) = 7,
                        tcg.Work_End_Date,
                        DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)), tcg.Work_End_Date)),
                    DATEADD(DAY, 6, tch.Start_Of_Week))                                             AS Week_ending_date
        INTO    #tmp_fringe_results
        FROM
                #tmp_tch_keys                           tchk
            INNER JOIN
                CapsPay.Tc_Timecard_Header              tch
                    ON tch.Timecard_Header_Id = tchk.timecard_header_id
                       AND tch.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pa_Batch                        pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pr_Invoice                      inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
            INNER JOIN
                CapsPay.Pr_Invoice_Group                ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
            INNER JOIN
                CapsPay.Tc_Timecard_Day                 tcd
                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
            INNER JOIN
                #tmp_Tc_Timecard_Gross                  tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
            --AND tcg.Is_Deleted=0    
            INNER JOIN
                CapsPay.Tc_Fringe                       tcf
                    ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
                       AND tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
                       AND tcf.Is_Deleted = 0
            INNER JOIN
                CapsPay.Fr_Fringe_Line                  frl
                    ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                       AND frl.Is_Info_Only = 0

            --AND frl.is_deleted = 0
            INNER JOIN
                CapsPay.Fr_Fringe_Type                  fr_type
                    ON fr_type.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
                       AND fr_type.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Su_Lookup                       lkp
                    ON lkp.Value = tcf.Calc_By
                       AND lkp.Lookup_Name = 'RATE_TYPE'
                       AND lkp.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ps_Pay_Sheet                    ps
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
            INNER JOIN
                CapsPay.Em_Occupation                   occ
                    ON occ.Occupation_Id = tch.Occupation_Id
                       AND occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Project                      proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client                       cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation          sched_occ
                    ON sched_occ.Schedule_Occupation_Id = COALESCE(
                                                                      tcf.Schedule_Occupation_Id,
                                                                      tcd.Schedule_Occupation_Id
                                                                  )
                       AND sched_occ.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Schedule                     sched
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Union_Contract               un_cont
                    ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                       AND un_cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Contract                     cont
                    ON cont.Contract_Id = un_cont.Contract_Id
                       AND cont.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ax_Union_Local                  un
                    ON un.Union_Local_Id = un_cont.Union_Local_Id
                       AND un.Is_Deleted = 0
            INNER JOIN
                CapsPay.Ax_Office                       ofc
                    ON ofc.Office_Id = ig.Office_Id
                       AND ofc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Eo_Eor_Employee                 emp
                    ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
                       AND emp.Is_Deleted = 0
            INNER JOIN
                CapsPay.Eo_Eor_Employee_Master          emp_m
                    ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                       AND emp_m.Is_Deleted = 0
            INNER JOIN
                CapsPay.Hg_Contract_Type                cont_type
                    ON cont_type.Contract_Type_Id = cont.Contract_Type_Id
                       AND cont_type.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Eo_Eor_Loan_Out_Corp            loc
                    ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                       AND loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Aa_Eor                          eor
                    ON eor.Eor_Id = ig.Eor_Id
                       AND eor.Is_Deleted = 0
            LEFT JOIN
                (
                    SELECT
                            tcf.Tc_Fringe_Id,
                            un_cont.Union_Contract_Id,
                            MAX(rg.Effective_Date) AS max_effective_date
                    FROM
                            #tmp_tch_keys                           tchk
                        INNER JOIN
                            CapsPay.Tc_Fringe                       tcf
                                ON tcf.Timecard_Header_Id = tchk.timecard_header_id
                                   AND tcf.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Tc_Timecard_Day                 tcd
                                ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                                   AND tcd.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule_Occupation          sched_occ
                                ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                tcf.Schedule_Occupation_Id,
                                                                                tcd.Schedule_Occupation_Id
                                                                            )
                                   AND sched_occ.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule                     sched
                                ON sched.Schedule_Id = sched_occ.Schedule_Id
                                   AND sched.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Union_Contract               un_cont
                                ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                                   AND un_cont.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Union_Contract_Benefit_Group rg
                                ON rg.Union_Contract_Id = un_cont.Union_Contract_Id
                                   AND rg.Is_Deleted = 0
                    WHERE
                            tcd.G_Date >= rg.Effective_Date
                    GROUP BY
                            tcf.Tc_Fringe_Id,
                            un_cont.Union_Contract_Id
                )                                       max_rg
                    ON max_rg.Tc_Fringe_Id = tcf.Tc_Fringe_Id
            LEFT JOIN
                CapsPay.Hg_Union_Contract_Benefit_Group rg
                    ON rg.Union_Contract_Id = max_rg.Union_Contract_Id
                       AND rg.Is_Deleted = 0
                       AND rg.Effective_Date = max_rg.max_effective_date
            LEFT JOIN
                CapsPay.Cc_Benefit_Group                bg
                    ON bg.Benefit_Group_Id = rg.Benefit_Group_Id
                       AND bg.Is_Deleted = 0
            LEFT JOIN
                #tmp_inv_batches                        invb
                    ON invb.invoice_num = inv.Invoice_Num
            LEFT JOIN
                (
                    SELECT
                            tcf.Timecard_Header_Id,
                            tcd.Timecard_Day_Id,
                            MAX(COALESCE(frld.Effective_Date, tcd.G_Date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
                    FROM
                            #tmp_tch_keys                 tchk
                        INNER JOIN
                            CapsPay.Tc_Fringe             tcf
                                ON tchk.timecard_header_id = tcf.Timecard_Header_Id
                                   AND tcf.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Tc_Timecard_Day       tcd
                                ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                                   AND tcd.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Fr_Fringe_Line_Detail frld
                                ON frld.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                    WHERE
                            tcd.G_Date >= frld.Effective_Date
                    GROUP BY
                            tcf.Timecard_Header_Id,
                            tcd.Timecard_Day_Id
                )                                       AS max_fringe_effective_date
                    ON max_fringe_effective_date.Timecard_Header_Id = tcf.Timecard_Header_Id
                       AND max_fringe_effective_date.Timecard_Day_Id = tcf.Timecard_Day_Id
            LEFT JOIN
                CapsPay.Tc_Timecard_Type                tt
                    ON tt.Timecard_Type_Id = tch.Timecard_Type_Id
                       AND tt.Is_Deleted = 0
            LEFT JOIN
                CapsPay.Tc_Timecard_Header_Adjustment   tcha
                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcha.Is_Deleted = 0
        WHERE
                (
                    frl.Is_Pay_To_Employee = 0
                    OR
                        (
                            frl.Is_Pay_To_Employee = 1
                            AND fr_type.Fringe_Type = 'LEGEDUC'
                        )
                )
                AND
                    (
                        fr_type.Is_Holiday = 0
                        AND fr_type.Is_Vacation = 0
                    )
        GROUP BY
                inv.Invoice_Num,
                invb.batch_id,
                un.Description,
                un.Union_Id,
                cont.Contract_Name,
                cl.Client_Name,
                proj.Proj_Name,
                ps.Pay_Date,
                fr_type.Description,
                fr_type.Is_401K,
                IIF(fr_type.Fringe_Sub_Type LIKE '%IAP%', 1, 0),
                rg.Rate_Group,
                sched_occ.Schedule_Occupation_Id,
                CASE
                    WHEN LEN(ps.Ssn) > 8
                        THEN
                        STUFF((STUFF(ps.Ssn, 4, 0, '-')), 7, 0, '-')
                    ELSE
                        ps.Ssn
                END,
                CONCAT(
                          ps.Last_Name, IIF(ps.Last_Name IS NULL, '', ', '), ps.First_Name,
                          IIF(ps.Middle_Initial IS NULL, '', ' ' + ps.Middle_Initial)
                      ),
                sched_occ.Description,
                ISNULL(tcha.Is_Negative_Adjustment, 0),
                tcg.Loc_Code,
                IIF(tt.Timecard_Type = 'HRC',
                    IIF(DATEPART(Dw, tcg.Work_End_Date) = 7,
                        tcg.Work_End_Date,
                        DATEADD(Dd, 7 - (DATEPART(Dw, tcg.Work_End_Date)), tcg.Work_End_Date)),
                    DATEADD(DAY, 6, tch.Start_Of_Week));

        SELECT
             *
        INTO #tmp_results
        FROM
             (
                 --gross
                 SELECT
                         tcg.record_type,
                         tcg.invoice_num                                                   AS invoice_num,
                         invb.batch_id                                                     AS batch_id,
                         tcg.union_name,
                         tcg.union_id,
                         tcg.client_name,
                         tcg.proj_name                                                     AS proj_name,
                         tcg.check_date                                                    AS check_date,
                         tcg.ssn,
                         tcg.employee_name,
                         tcg.schedule_occupation_id,
                         tcg.job_desc,
                         SUM(tcg.pay_units)                                                AS pay_units,
                         SUM(tcg.pay_amount)                                               AS pay_amount,
                         tcg.fringe_type_desc,
                         SUM(IIF(tcg.is_negative_adjustment = 1, -1 * emp_days, emp_days)) AS emp_days,
                         SUM(tcg.pension_days)                                             AS pension_days,
                         SUM(tcg.pension_hours)                                            AS pension_hours,
                         SUM(tcg.pension_gross)                                            AS pension_gross,
                         SUM(tcg.fringe_quantity)                                          AS fringe_quantity,
                         SUM(tcg.fringe_amount)                                            AS fringe_amount,
                         tcg.rate_group,
                         tcg.work_dates,
                         tcg.is_negative_adjustment,
                         SUM(tcg.dues)                                                     AS dues,
                         SUM(tcg.deductions_401k)                                          AS deductions_401k,
                         SUM(IAP)                                                          AS IAP,
                         tcg.Location_Id,
                         tcg.Week_ending_date,
                         tcg.contract_id,
                         tcg.union_local_id
                 FROM
                         #tmp_gross_results tcg
                     LEFT JOIN
                         #tmp_inv_batches   invb
                             ON invb.invoice_num = tcg.invoice_num
                 GROUP BY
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
                 SELECT
                     *,
                     NULL AS contract_id,
                     NULL AS union_local_id
                 FROM
                     #tmp_fringe_results
             ) AS a;

        UPDATE
                #tmp_results
        SET
                pay_units = tcfp.pension_hours
        FROM
                #tmp_results              tcg
            INNER JOIN
                #tmp_fringe_pension_hours tcfp
                    ON tcfp.batch_id = tcg.batch_id
                       AND tcfp.ssn = tcg.ssn
                       AND tcfp.invoice_num = tcg.invoice_num
                       AND tcfp.Is_Negative_Adjustment = tcg.is_negative_adjustment
                       AND tcfp.rate_group = tcg.rate_group
                       AND tcfp.Schedule_Occupation_Id = tcg.schedule_occupation_id
                       AND tcfp.Contract_Id = tcg.contract_id
                       AND tcfp.Union_Local_Id = tcg.union_local_id
        WHERE
                tcfp.pension_hours IS NOT NULL;

        --work dates mapping
        UPDATE
                #tmp_results
        SET
                work_dates = wd.returnval
        FROM
                #tmp_results          t
            INNER JOIN
                #generic_dates_stuff4 wd
                    ON wd.ssn = t.ssn
                       AND wd.schedule_occupation_id = t.schedule_occupation_id
                       AND wd.Week_ending_date = t.Week_ending_date
                       AND wd.location_id = t.Location_Id
                       AND ISNULL(wd.aggregate_by, '') = CASE @P_Aggregate_By
                                                             WHEN 'Invoice'
                                                                 THEN
                                                                 CONVERT(VARCHAR(255), t.invoice_num)
                                                             WHEN 'Project'
                                                                 THEN
                                                                 t.proj_name
                                                             WHEN 'Rate Group'
                                                                 THEN
                                                                 ISNULL(t.rate_group, '')
                                                             WHEN 'Employee'
                                                                 THEN
                                                                 CONVERT(VARCHAR(255), t.invoice_num)
                                                             ELSE
                                                                 CONVERT(VARCHAR(255), t.invoice_num)
                                                         END;

        --Results Output
        IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
            DROP TABLE #tmpexport;

        CREATE TABLE #tmpexport
            (
                record_order  INT         NOT NULL,
                output_sort   VARCHAR(100),
                output_record VARCHAR(MAX)
                    DEFAULT '' NOT NULL
            );

        SELECT DISTINCT
               REPLACE(fringe_type_desc, ',', ' ') AS fringe_type_desc
        INTO   #tmp_fringe_types
        FROM
               #tmp_fringe_results;

        INSERT #tmpexport
               SELECT
                   0,
                   NULL,
                   CONCAT(
                             'Client', @V_Delimiter, 'Project', @V_Delimiter, 'Invoice', @V_Delimiter, 'Batch',
                             @V_Delimiter, 'Union_Name', @V_Delimiter, 'Union_Id', @V_Delimiter, 'employee_name',
                             @V_Delimiter, 'ssn', @V_Delimiter, 'Job Title', @V_Delimiter, 'Work Location',
                             @V_Delimiter, 'Check Date', @V_Delimiter, 'Week Ending Date', @V_Delimiter, 'Work Dates',
                             @V_Delimiter, 'Rate Group', @V_Delimiter, 'Hours', @V_Delimiter, 'Days', @V_Delimiter,
                             'Gross Wages', @V_Delimiter, 'Pensionable Wages', @V_Delimiter, 'Dues', @V_Delimiter,
                             '[401k]', @V_Delimiter,
                       (
                           SELECT TOP (1)
                                  STUFF(
                                      (
                                          SELECT
                                              CONCAT(#tmp_fringe_types.fringe_type_desc, @V_Delimiter)
                                          FROM
                                              #tmp_fringe_types
                                          ORDER BY
                                              #tmp_fringe_types.fringe_type_desc
                                          FOR XML PATH('')
                                      ), 1, 0, ''
                                       )
                       )
                         );

        INSERT #tmpexport
               SELECT  DISTINCT
                       1,
                       IIF(@P_Sort_By = 'Invoice #',
                           CONVERT(VARCHAR, #tmp_results.invoice_num),
                           IIF(@P_Sort_By = 'Employee Name',
                               #tmp_results.employee_name,
                               IIF(@P_Sort_By = 'SSN', #tmp_results.ssn, CONVERT(VARCHAR, #tmp_results.invoice_num)))) AS output_sort,
                       CONCAT(
                                 REPLACE(#tmp_results.client_name, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.proj_name, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.invoice_num, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.batch_id, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.union_name, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.union_id, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.employee_name, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.ssn, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.job_desc, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.Location_Id, ',', ' '), @V_Delimiter, #tmp_results.check_date,
                                 @V_Delimiter, #tmp_results.Week_ending_date, @V_Delimiter,
                                 REPLACE(#tmp_results.work_dates, ',', ' '), @V_Delimiter,
                                 REPLACE(#tmp_results.rate_group, ',', ' '), @V_Delimiter, #tmp_results.pay_units,
                                 @V_Delimiter, #tmp_results.emp_days, @V_Delimiter, #tmp_results.pay_amount, @V_Delimiter,
                                 #tmp_results.pension_gross, @V_Delimiter, #tmp_results.dues, @V_Delimiter,
                                 #tmp_results.deductions_401k, @V_Delimiter,
                           (
                               SELECT DISTINCT
                                      STUFF(
                                          (
                                              SELECT
                                                  CONCAT(ISNULL(t2.amount, 0), @V_Delimiter)
                                              FROM
                                                  (
                                                      SELECT
                                                              t3.fringe_type_desc,
                                                              t3.invoice_num,
                                                              t3.Union_Id,
                                                              t3.ssn,
                                                              t3.Schedule_Occupation_Id,
                                                              t3.rate_group,
                                                              COALESCE(t1.fringe_amount, 0) AS amount,
                                                              t3.Is_Negative_Adjustment,
                                                              t3.Week_ending_date,
                                                              t3.Location_Id
                                                      FROM
                                                              #tmp_fringe_results t1
                                                          RIGHT JOIN
                                                              (
                                                                  SELECT         DISTINCT
                                                                                 ft.fringe_type_desc,
                                                                                 t1.invoice_num,
                                                                                 t1.Union_Id,
                                                                                 t1.ssn,
                                                                                 t1.Schedule_Occupation_Id,
                                                                                 t1.rate_group,
                                                                                 t1.Is_Negative_Adjustment,
                                                                                 t1.Week_ending_date,
                                                                                 t1.Location_Id
                                                                  FROM
                                                                                 #tmp_fringe_results t1
                                                                      CROSS JOIN #tmp_fringe_types   ft
                                                              )                   t3
                                                                  ON t1.fringe_type_desc = t3.fringe_type_desc
                                                                     AND t1.invoice_num = t3.invoice_num
                                                                     AND t1.Union_Id = t3.Union_Id
                                                                     AND t1.ssn = t3.ssn
                                                                     AND t1.Schedule_Occupation_Id = t3.Schedule_Occupation_Id
                                                                     AND ISNULL(t1.rate_group, '') = ISNULL(t3.rate_group, '')
                                                                     AND t1.Is_Negative_Adjustment = t3.Is_Negative_Adjustment
                                                                     AND t1.Week_ending_date = t3.Week_ending_date
                                                                     AND ISNULL(t1.Location_Id, '') = ISNULL(
                                                                                                                t3.Location_Id,
                                                                                                                ''
                                                                                                            )
                                                  ) t2
                                              WHERE
                                                  t2.invoice_num = #tmp_results.invoice_num
                                                  AND t2.Union_Id = #tmp_results.union_id
                                                  AND t2.ssn = #tmp_results.ssn
                                                  AND t2.Schedule_Occupation_Id = #tmp_results.schedule_occupation_id
                                                  AND ISNULL(t2.rate_group, '') = ISNULL(#tmp_results.rate_group, '')
                                                  AND t2.Is_Negative_Adjustment = #tmp_results.is_negative_adjustment
                                                  AND t2.Week_ending_date = #tmp_results.Week_ending_date
                                                  AND ISNULL(t2.Location_Id, '') = ISNULL(#tmp_results.Location_Id, '')
                                              ORDER BY
                                                  t2.fringe_type_desc
                                              FOR XML PATH('')
                                          ), 1, 0, ''
                                           )
                           )
                             )
               FROM
                       #tmp_results
                   LEFT JOIN
                       #tmp_fringe_results
                           ON #tmp_fringe_results.invoice_num = #tmp_results.invoice_num
                              AND #tmp_fringe_results.Union_Id = #tmp_results.union_id
                              AND #tmp_fringe_results.ssn = #tmp_results.ssn
                              AND #tmp_fringe_results.Schedule_Occupation_Id = #tmp_results.schedule_occupation_id
                              AND ISNULL(#tmp_fringe_results.rate_group, '') = ISNULL(#tmp_results.rate_group, '')
                              AND #tmp_fringe_results.Is_Negative_Adjustment = #tmp_results.is_negative_adjustment
                              AND #tmp_fringe_results.Week_ending_date = #tmp_results.Week_ending_date
                              AND ISNULL(#tmp_fringe_results.Location_Id, '') = ISNULL(#tmp_results.Location_Id, '')
               WHERE
                       #tmp_results.record_type = '01-empdtl'
               ORDER BY
                       1,
                       2;

        SELECT
            REPLACE(#tmpexport.output_record, '&amp;', '&')
        FROM
            #tmpexport
        ORDER BY
            #tmpexport.record_order,
            #tmpexport.output_sort;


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

        IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
            DROP TABLE #tmp_client_id;

        IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
            DROP TABLE #tmp_project_id;

        IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
            DROP TABLE #tmp_union_local_id;

        IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
            DROP TABLE #tmp_contract_id;

        IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
            DROP TABLE #tmp_work_state_id;

        IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
            DROP TABLE #tmp_rate_group_id;

        IF OBJECT_ID('tempdb..#tmp_fringe_effective_date') IS NOT NULL
            DROP TABLE #tmp_fringe_effective_date;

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

        IF OBJECT_ID('tempdb..#tmp_inv_batches') IS NOT NULL
            DROP TABLE #tmp_inv_batches;

        IF OBJECT_ID('tempdb..#tmp_rownum_unc_max_effective_rg') IS NOT NULL
            DROP TABLE #tmp_rownum_unc_max_effective_rg;

        IF OBJECT_ID('tempdb..#tmp_max_union_effective_date') IS NOT NULL
            DROP TABLE #tmp_max_union_effective_date;

        IF OBJECT_ID('tempdb..#tmp_max_fringe_effective_date') IS NOT NULL
            DROP TABLE #tmp_max_fringe_effective_date;

        IF OBJECT_ID('tempdb..#tmp_fringe_pension_hours') IS NOT NULL
            DROP TABLE #tmp_fringe_pension_hours;

        IF OBJECT_ID('tempdb..#tmp_gross_results') IS NOT NULL
            DROP TABLE #tmp_gross_results;

        IF OBJECT_ID('tempdb..#tmp_fringe_results') IS NOT NULL
            DROP TABLE #tmp_fringe_results;

        IF OBJECT_ID('tempdb..#tmp_fringe_types') IS NOT NULL
            DROP TABLE #tmp_fringe_types;
    END;