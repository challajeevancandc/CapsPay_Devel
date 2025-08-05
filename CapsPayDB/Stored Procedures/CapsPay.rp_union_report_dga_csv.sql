SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_union_report_dga_csv]( 
	@P_Office_Id				TINYINT,
    @P_Client_Id				VARCHAR(Max),
    @P_Project_Id				VARCHAR(Max),
    @P_Invoice_Group_Id_From	BIGINT,
    @P_Invoice_Group_Id_To		BIGINT,
    @P_Invoice_Id_From			BIGINT,
    @P_Invoice_Id_To			BIGINT,
    @P_Batch_Id_From			BIGINT,
    @P_Batch_Id_To				BIGINT,
    @P_Union_Id					VARCHAR(MAX),
    @P_Contract_Id				VARCHAR(Max),
    @P_Invoice_Date_From		DATE,
    @P_Invoice_Date_To			DATE,
    @P_Check_Date_From			DATE,
    @P_Check_Date_To			DATE,
	@P_Liquidated_damages		VARCHAR(50),
    @P_Deposit_Check_Number		VARCHAR(50),
	@P_Prepared_By				VARCHAR(50),
    @P_Sort_By					VARCHAR(50),
    @P_Aggregate_By				VARCHAR(50),
	@P_ShowSSN					VARCHAR(50),
    @P_Print_Params				VARCHAR(1),
	@P_Rptfmt					VARCHAR(50),
	@P_User_Id					INT,
    @P_Eor_Id					TINYINT)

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
    DECLARE @V_Fring_Count INT;
    --Disabled running report only with rate groups
    IF (@P_Office_Id IS NULL
        AND @P_Client_Id IS NULL
        AND @P_Project_Id IS NULL
        AND @P_Invoice_Group_Id_From IS NULL
        AND @P_Invoice_Group_Id_To IS NULL
        AND @P_Invoice_Id_From IS NULL
        AND @P_Invoice_Id_To IS NULL
        AND @P_Batch_Id_From IS NULL
        AND @P_Batch_Id_To IS NULL
        AND @P_Union_Id IS NULL
        AND @P_Contract_Id IS NULL
        AND @P_Invoice_Date_From IS NULL
        AND @P_Invoice_Date_To IS NULL
        AND @P_Check_Date_From IS NULL
        AND @P_Check_Date_To IS NULL)
    BEGIN
        RETURN;
    END;

    IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application (or DB verify)
    BEGIN
        SET @P_Eor_Id = '57';
        SET @P_Office_Id = NULL;
        SET @P_Client_Id = NULL;
        SET @P_Project_Id = NULL;
        SET @P_Invoice_Group_Id_From = NULL;
        SET @P_Invoice_Group_Id_To = NULL;
        SET @P_Invoice_Id_From = NULL;
        SET @P_Invoice_Id_To = NULL;
        SET @P_Batch_Id_From = '87420';
        SET @P_Batch_Id_To = '87420';
        SET @P_Union_Id = NULL;
        SET @P_Contract_Id = NULL;
        SET @P_Invoice_Date_From = NULL;
        SET @P_Invoice_Date_To = NULL;
        SET @P_Check_Date_From = NULL;
        SET @P_Check_Date_To = NULL;
        SET @P_Sort_By = 'SSN';
        SET @P_Aggregate_By = 'Invoice';
        SET @P_User_Id = (SELECT security_user_id
                            FROM   CapsPay.Sys_Security_User
                            WHERE  user_id = 'manusd'
                                    AND is_deleted = 0);
    END;

    --Handling empty string and zeoroes
    IF @P_Office_Id = ''
    SET @P_Office_Id = NULL;

    IF @P_Client_Id = ''
    SET @P_Client_Id = NULL;

    IF @P_Project_Id = ''
    SET @P_Project_Id = NULL;

    IF @P_Invoice_Group_Id_From = ''
    SET @P_Invoice_Group_Id_From = NULL;

    IF @P_Invoice_Group_Id_To = ''
    SET @P_Invoice_Group_Id_To = NULL;

    IF @P_Invoice_Id_From = ''
    SET @P_Invoice_Id_From = NULL;

    IF @P_Invoice_Id_To = ''
    SET @P_Invoice_Id_To = NULL;

    IF @P_Batch_Id_From = ''
    SET @P_Batch_Id_From = NULL;

    IF @P_Batch_Id_To = ''
    SET @P_Batch_Id_To = NULL;

    IF @P_Union_Id = ''
    SET @P_Union_Id = NULL;

    
    IF @P_Contract_Id = ''
    SET @P_Contract_Id = NULL;

    IF @P_Invoice_Date_From = ''
    SET @P_Invoice_Date_From = NULL;

    IF @P_Invoice_Date_To = ''
    SET @P_Invoice_Date_To = NULL;

    IF @P_Check_Date_From = ''
    SET @P_Check_Date_From = NULL;

    IF @P_Check_Date_To = ''
    SET @P_Check_Date_To = NULL;

    --Handling empty to parameter
    IF @P_Invoice_Group_Id_To IS NULL
    SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;

    IF @P_Invoice_Id_To IS NULL
    SET @P_Invoice_Id_To = @P_Invoice_Id_From;

    IF @P_Batch_Id_To IS NULL
    SET @P_Batch_Id_To = @P_Batch_Id_From;

    --  -----------------------------------
    --  check for valid parameters/set defaults
    --  -----------------------------------
    IF @P_Sort_By IS NULL
    SET @P_Sort_By = 'SSN';

    IF @P_Aggregate_By IS NULL
    SET @P_Aggregate_By = 'Invoice';

    -- Temp tables
        --need to remove after
        IF OBJECT_ID('tempdb..#temp_sq') IS NOT NULL
    DROP TABLE #temp_sq;
            IF OBJECT_ID('tempdb..#temp_sq1') IS NOT NULL
    DROP TABLE #temp_sq1;

            IF OBJECT_ID('tempdb..#temp_sq2') IS NOT NULL
    DROP TABLE #temp_sq2;

	            IF OBJECT_ID('tempdb..#temp_sq3') IS NOT NULL
    DROP TABLE #temp_sq3;

             
            IF OBJECT_ID('tempdb..#tmp_fr_quantity_GROSS') IS NOT NULL
    DROP TABLE #tmp_fr_quantity_GROSS;



    --      tables created in called SP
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

    IF OBJECT_ID('tempdb..#tResult2') IS NOT NULL
    DROP TABLE #tResult2

    IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
    DROP TABLE #tmpExport;

        IF OBJECT_ID('tempdb..#columnNames') IS NOT NULL
    DROP TABLE #columnNames;

        IF OBJECT_ID('tempdb..#includecolumnNames') IS NOT NULL
    DROP TABLE #includecolumnNames;

            CREATE TABLE #tmpExport
    (
        record_order INT NOT NULL ,
        ouput_sort VARCHAR(100) ,
        output_record VARCHAR(MAX)
            DEFAULT '' NOT NULL
    );


    CREATE TABLE #tmp_client_id
    (
        client_id INT
    );

    CREATE TABLE #tResult2
    (
            "Payroll Co"                       VARCHAR(100),
            "Prod Num"                         VARCHAR(10),
            "Part SSN"                         VARCHAR(100),
            "Last Name"                        VARCHAR(50),
            "First Name"                       VARCHAR(50),
            "Mid Name"                         VARCHAR(50),
            "Cat Code"                         VARCHAR(50),
            "Project Name"                     VARCHAR(50),
            "Project ID"                       VARCHAR(50),
            "Episode Name"                     VARCHAR(50),
            "Episode ID"                       VARCHAR(50),
            "LOP Code"                         VARCHAR(50),
            "Earnings Code"                    VARCHAR(50),
            "Res Type Code"                    VARCHAR(50),
            "Res Run Code"                     VARCHAR(50),
            "Work From"                        VARCHAR(50),
            "Work To"                          VARCHAR(50),
            "Days Worked"                      INT,
            "Salary"                           DECIMAL(20, 2),
            "EE Pension 2.5%"                  DECIMAL(16, 2),
            "ER Pension"                       DECIMAL(16, 2),
            "Training Plan"                    DECIMAL(16, 2),
            "Training City"                    VARCHAR(50),
            "Qual-List"                        DECIMAL(16, 2),
            "Q-L City"                         VARCHAR(50),
             Health                            DECIMAL(16, 2), 
			 "Paid Parental Leave"               DECIMAL(16, 2), 
            "Agree Code"                       VARCHAR(128),
            "Loan Out Name"                    VARCHAR(45),
            "Loan Out Tax ID"                  VARCHAR(11),
            "Health Rate"                      DECIMAL(16, 2),
			"Paid Parental Leave Rate"          DECIMAL(16, 2), 
            "Original Work Start Date"         VARCHAR(50),
            "ER Pension Rate"                  DECIMAL(16, 2),
            "CIAF"                             DECIMAL(16, 2),
            "Invoice Date"                     VARCHAR(50),
             Invoice                            VARCHAR(10),
             Batch                              VARCHAR(Max)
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
                + REPLACE( @P_Union_Id, ',', ' UNION ALL Select ' );

    EXEC sp_executesql
    @Sql;

    CREATE TABLE #tmp_contract_id
    (
        contract_id INT
    );

    SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql
    @Sql;

    
    --  -----------------------------------
    --  Parameter/criteria string
    --  -----------------------------------
    SET @V_Param_String = '';

    IF @P_Office_Id IS NOT NULL
    BEGIN
        SELECT @V_Office_From = process_center_name
        FROM   CapsPay.Ax_Office
        WHERE  office_id = @P_Office_Id;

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

    IF @P_Invoice_Group_Id_From IS NOT NULL
    BEGIN
        SET @V_Param_String = concat(@V_Param_String, 'Invoice Group: ', CONVERT(VARCHAR(MAX), @P_Invoice_Group_Id_From));

        IF @P_Invoice_Group_Id_To IS NOT NULL
            AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
            SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Invoice_Group_Id_To), ';    ');
        ELSE
            SET @V_Param_String = concat(@V_Param_String, ';    ');
    END;

    IF @P_Invoice_Id_From IS NOT NULL
    BEGIN
        SET @V_Param_String = concat(@V_Param_String, 'Invoice: ', CONVERT(VARCHAR(MAX), @P_Invoice_Id_From));

        IF @P_Invoice_Id_To IS NOT NULL
            AND @P_Invoice_Id_To != @P_Invoice_Id_From
            SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Invoice_Id_To), ';    ');
        ELSE
            SET @V_Param_String = concat(@V_Param_String, ';    ');
    END;

    IF @P_Batch_Id_From IS NOT NULL
    BEGIN
        SET @V_Param_String = concat(@V_Param_String, 'Batch: ', CONVERT(VARCHAR(MAX), @P_Batch_Id_From));

        IF @P_Batch_Id_To IS NOT NULL
            AND @P_Batch_Id_To != @P_Batch_Id_From
            SET @V_Param_String = concat(@V_Param_String, ' to ', CONVERT(VARCHAR(MAX), @P_Batch_Id_To), ';    ');
        ELSE
            SET @V_Param_String = concat(@V_Param_String, ';    ');
    END;

    IF @P_Union_Id IS NOT NULL
    BEGIN
        SET @V_Param_String = concat(@V_Param_String, 'Union: ', (SELECT STUFF((SELECT DISTINCT
                                                                                        concat(';', ulc.union_id)
                                                                                FROM   CapsPay.Ax_Union_Local ulc
                                                                                JOIN   #tmp_union_local_id tu ON tu.union_local_id = ulc.union_local_id
                                                                                ORDER  BY
                                                                                    concat(';', ulc.union_id)
                                                                                FOR XML PATH('')), 1, 1, '') AS union_id), ';    ');
    END;

    IF @P_Contract_Id IS NOT NULL
    BEGIN
        SET @V_Param_String = concat(@V_Param_String, 'Contract: ', CONVERT(VARCHAR(MAX), @P_Contract_Id));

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

    IF @P_Sort_By IS NOT NULL
    SET @V_Param_String = concat(@V_Param_String, 'Sort By: ', @P_Sort_By);
    ELSE
    SET @V_Param_String = concat(@V_Param_String, ';    ');

    IF @P_Aggregate_By IS NOT NULL
    SET @V_Param_String = concat(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ');


    --      ---------------------------
    --      Temporary tables/globals
    --      ---------------------------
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
        client_id              INT,
        signatory_number        VARCHAR(10),
		employee_last_name     VARCHAR(50),
		employee_first_name    VARCHAR(50),
		employee_mid_name      VARCHAR(2),
		occ_code               VARCHAR(20),
		dga_agree_code         VARCHAR(128),
		completion_of_assignment INT,
        row_num                INT              
    );


                                        
        INSERT INTO #tmp_gross_lines
        SELECT *,
                row_number()
                    OVER (
                    ORDER BY timecard_header_id ) AS row_num
        FROM   (
                --Gross : All earnings with paycode 173-DGA Completion of Assignment needs to be coded ‘C’ as Earnings Code under column M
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
                            ps.pay_date,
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
                            cl.Client_Id,
                            '' AS signatory_number,         
							emp_m.Last_Name  AS						employee_last_name, 
							emp_m.First_Name AS   					employee_first_name,
							ISNULL(emp_m.Middle_Initial,'') AS		employee_mid_name,  
							ISNULL(sched_occ.union_occ_code,'')		AS 			occ_code,           
							ISNULL(CONVERT(VARCHAR(200),iif(ISNULL(cont.DGA_Agreement_Code,'') = '', NULL, cont.DGA_Agreement_Code)),cont.Contract_Name) AS   dga_agree_code,
							case when pt.pay_type='173' then 1 else 0 end as completion_of_assignment
                FROM       CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                    AND inv.is_deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                -- INNER JOIN CapsPay.vw_gross_lines tcg ON tcg.timecard_day_id = tcd.timecard_day_id
				INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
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
                            AND (@P_Invoice_Group_Id_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                            AND (@P_Invoice_Id_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Id_From
                                    AND inv.invoice_num <= @P_Invoice_Id_To))
                            AND (@P_Batch_Id_To IS NULL
                                OR (pb.batch_id >= @P_Batch_Id_To
                                    AND pb.batch_id <= @P_Batch_Id_To))
                            AND (@P_Office_Id IS NULL
                                OR (ofc.office_id = @P_Office_Id))
                            AND (@P_Client_Id IS NULL
                                OR (cl.client_id IN (SELECT client_id
                                                        FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                OR (proj.project_id IN (SELECT project_id
                                                        FROM   #tmp_project_id)))
                            AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                            AND (@P_Check_Date_From IS NULL
                                OR (ps.pay_date >= @P_Check_Date_From
                                    AND ps.pay_date <= @P_Check_Date_To))
                            AND (@P_Union_Id IS NULL
                                OR (un.union_local_id IN (SELECT union_local_id
                                                            FROM   #tmp_union_local_id)))
                            AND (@P_Contract_Id IS NULL
                                OR (cont.contract_id IN (SELECT contract_id
                                                            FROM   #tmp_contract_id)))
                            AND (ig.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                        AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                        OR (@P_Invoice_Id_From IS NOT NULL
                                            AND @P_Invoice_Id_From = @P_Invoice_Id_To)
                                        OR (@P_Batch_Id_To IS NOT NULL
                                            AND @P_Batch_Id_To = @P_Batch_Id_To)))
                --Gross with timecard day null
                UNION ALL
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
                            ps.pay_date,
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
                                                cl.Client_Id,
                                                '' AS signatory_number,
                            emp_m.Last_Name  AS						employee_last_name, 
							emp_m.First_Name AS   					employee_first_name,
							ISNULL(emp_m.Middle_Initial,'') AS		employee_mid_name,  
							ISNULL(sched_occ.union_occ_code,'')			AS 			occ_code,           
							ISNULL(CONVERT(VARCHAR(200),iif(ISNULL(cont.DGA_Agreement_Code,'') = '', NULL, cont.DGA_Agreement_Code)),cont.Contract_Name) AS   dga_agree_code,
   						    case when pt.pay_type='173' then 1 else 0 end as completion_of_assignment
                FROM       CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                    AND inv.is_deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
				-- INNER JOIN CapsPay.vw_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
                INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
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
                            AND (@P_Invoice_Group_Id_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                            AND (@P_Invoice_Id_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Id_From
                                    AND inv.invoice_num <= @P_Invoice_Id_To))
                            AND (@P_Batch_Id_To IS NULL
                                OR (pb.batch_id >= @P_Batch_Id_To
                                    AND pb.batch_id <= @P_Batch_Id_To))
                            AND (@P_Office_Id IS NULL
                                OR (ofc.office_id = @P_Office_Id))
                            AND (@P_Client_Id IS NULL
                                OR (cl.client_id IN (SELECT client_id
                                                        FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                OR (proj.project_id IN (SELECT project_id
                                                        FROM   #tmp_project_id)))
                            AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                            AND (@P_Check_Date_From IS NULL
                                OR (ps.pay_date >= @P_Check_Date_From
                                    AND ps.pay_date <= @P_Check_Date_To))
                            AND (@P_Union_Id IS NULL
                                OR (un.union_local_id IN (SELECT union_local_id
                                                            FROM   #tmp_union_local_id)))
                            AND (@P_Contract_Id IS NULL
                                OR (cont.contract_id IN (SELECT contract_id
                                                            FROM   #tmp_contract_id)))
                            AND (ig.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                        AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                        OR (@P_Invoice_Id_From IS NOT NULL
                                            AND @P_Invoice_Id_From = @P_Invoice_Id_To)
                                        OR (@P_Batch_Id_To IS NOT NULL
                                            AND @P_Batch_Id_To = @P_Batch_Id_To)))
                --Expenses
                UNION ALL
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
                                                cl.Client_Id,
                                                '' AS signatory_number,
                            emp_m.Last_Name  AS						employee_last_name, 
							emp_m.First_Name AS   					employee_first_name,
							ISNULL(emp_m.Middle_Initial,'') AS		employee_mid_name,  
							ISNULL(sched_occ.union_occ_code,'')			AS 			occ_code,           
							ISNULL(CONVERT(VARCHAR(200),iif(ISNULL(cont.DGA_Agreement_Code,'') = '', NULL, cont.DGA_Agreement_Code)),cont.Contract_Name) AS   dga_agree_code,
							case when pt.pay_type='173' then 1 else 0 end as completion_of_assignment
                FROM       CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                    AND inv.is_deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
			    -- INNER JOIN CapsPay.vw_tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                INNER JOIN CapsPay.tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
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
                            AND (@P_Invoice_Group_Id_From IS NULL
                                OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                            AND (@P_Invoice_Id_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Id_From
                                    AND inv.invoice_num <= @P_Invoice_Id_To))
                            AND (@P_Batch_Id_To IS NULL
                                OR (pb.batch_id >= @P_Batch_Id_To
                                    AND pb.batch_id <= @P_Batch_Id_To))
                            AND (@P_Office_Id IS NULL
                                OR (ofc.office_id = @P_Office_Id))
                            AND (@P_Client_Id IS NULL
                                OR (cl.client_id IN (SELECT client_id
                                                        FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                OR (proj.project_id IN (SELECT project_id
                                                        FROM   #tmp_project_id)))
                            AND (@P_Invoice_Date_From IS NULL
                                OR (ig.pay_date >= @P_Invoice_Date_From
                                    AND ig.pay_date <= @P_Invoice_Date_To))
                           AND (@P_Check_Date_From IS NULL
                                OR (ps.pay_date >= @P_Check_Date_From
                                    AND ps.pay_date <= @P_Check_Date_To))
                            AND (@P_Union_Id IS NULL
                                OR (un.union_local_id IN (SELECT union_local_id
                                                            FROM   #tmp_union_local_id)))
                           AND (@P_Contract_Id IS NULL
                                OR (cont.contract_id IN (SELECT contract_id
                                                            FROM   #tmp_contract_id)))
                            AND (ig.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                        AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                        OR (@P_Invoice_Id_From IS NOT NULL
                                            AND @P_Invoice_Id_From = @P_Invoice_Id_To)
                                        OR (@P_Batch_Id_To IS NOT NULL
                                            AND @P_Batch_Id_To = @P_Batch_Id_To)))
                --Other Pay
                UNION ALL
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
                            ps.pay_date,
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
                            cl.Client_Id,
                            '' AS signatory_number,
							emp_m.Last_Name  AS						employee_last_name, 
							emp_m.First_Name AS   					employee_first_name,
							ISNULL(emp_m.Middle_Initial,'') AS		employee_mid_name,  
							ISNULL(sched_occ.union_occ_code,'')			AS 			occ_code,           
							ISNULL(CONVERT(VARCHAR(200),iif(ISNULL(cont.DGA_Agreement_Code,'') = '', NULL, cont.DGA_Agreement_Code)),cont.Contract_Name) AS   dga_agree_code,
							case when pt.pay_type='173' then 1 else 0 end as completion_of_assignment
                FROM       CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND inv.is_deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                    AND pb.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                AND tch.is_deleted = 0
                -- INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
				INNER JOIN CapsPay.Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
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
                            AND pt.is_fringeable = 1
                            AND (@P_Invoice_Group_Id_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                            AND (@P_Invoice_Id_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_Id_From
                                        AND inv.invoice_num <= @P_Invoice_Id_To))
                            AND (@P_Batch_Id_To IS NULL
                                    OR (pb.batch_id >= @P_Batch_Id_To
                                        AND pb.batch_id <= @P_Batch_Id_To))
                            AND (@P_Office_Id IS NULL
                                    OR (ofc.office_id = @P_Office_Id))
                            AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                        FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                    OR (proj.project_id IN (SELECT project_id
                                                            FROM   #tmp_project_id)))
                            AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                            AND (@P_Check_Date_From IS NULL
                                    OR (ps.pay_date >= @P_Check_Date_From
                                        AND ps.pay_date <= @P_Check_Date_To))
                            AND (@P_Union_Id IS NULL
                                    OR (un.union_local_id IN (SELECT union_local_id
                                                            FROM   #tmp_union_local_id)))
                            AND (@P_Contract_Id IS NULL
                                    OR (cont.contract_id IN (SELECT contract_id
                                                            FROM   #tmp_contract_id)))
                            AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                        AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                        OR (@P_Invoice_Id_From IS NOT NULL
                                            AND @P_Invoice_Id_From = @P_Invoice_Id_To)
                                        OR (@P_Batch_Id_To IS NOT NULL
                                            AND @P_Batch_Id_To = @P_Batch_Id_To)))) AS a;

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
            timecard_header_id
    INTO   #tmp_tch_keys
    FROM   #tmp_gross_lines;

    CREATE INDEX Ix_#tmp_tch_keys_timecard_header_id
    ON #tmp_tch_keys ( timecard_header_id );

    CREATE INDEX Ix_#tmp_gross_lines_invoice_num
    ON #tmp_gross_lines ( invoice_num )
    INCLUDE ( batch_id );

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

    SELECT     CASE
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
                un.union_local_id,
                cont.contract_id,
                ps.eor_employee_id AS eor_employee_id,
                tcf.schedule_occupation_id AS Schedule_Occupation_Id,
                iif((frl.is_incl_vacation = 1
                    AND frl.is_incl_holiday = 0
                    AND frl.is_incl_gross = 0), 1, 0) AS is_dga,
                SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', tcf.fringe_quantity, NULL)) AS pension_hours,
               rg.rate_group AS rate_group,
                bg.benefit_group AS benefit_group,
                isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                max_fringe_effective_date.fringe_effective_date AS fringe_effective_date,
                frl.fr_fringe_line_id
    INTO       #tmp_fringe_pension_hours
    FROM       #tmp_tch_keys tchk
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tchk.timecard_header_id
                                                AND tch.is_deleted = 0
    INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                    AND pb.is_deleted = 0
    INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                        AND inv.is_deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                            AND ig.is_deleted = 0
    INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                            AND tcd.is_deleted = 0
    INNER JOIN CapsPay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                        AND tcf.timecard_day_id = tcd.timecard_day_id
                                        AND tcf.is_deleted = 0
    INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
    INNER JOIN CapsPay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                AND fr_type.is_deleted = 0
    LEFT JOIN  CapsPay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                        AND lkp.lookup_name = 'RATE_TYPE'
                                        AND lkp.is_deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                        AND ps.is_deleted = 0
    INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = ISNULL(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                            AND sched_occ.is_deleted = 0
    INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                            AND sched.is_deleted = 0
    INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                    AND un_cont.is_deleted = 0
    INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                            AND cont.is_deleted = 0
    INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                            AND un.is_deleted = 0
    LEFT JOIN  #tmp_max_union_effective_date max_rg ON max_rg.tc_fringe_id = tcf.tc_fringe_id
    LEFT JOIN  CapsPay.Hg_Union_Contract_Benefit_Group rg ON rg.union_contract_id = max_rg.union_contract_id
                                                            AND rg.is_deleted = 0
                                                            AND rg.effective_date = max_rg.max_effective_date
    LEFT JOIN  CapsPay.Cc_Benefit_Group bg ON bg.benefit_group_id = rg.benefit_group_id
                                            AND bg.is_deleted = 0
    LEFT JOIN  #tmp_inv_batches invb ON invb.invoice_num = inv.invoice_num
    LEFT JOIN  #tmp_max_fringe_effective_date AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tcf.timecard_header_id
                                                                            AND max_fringe_effective_date.timecard_day_id = tcf.timecard_day_id
    LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                            AND tcha.is_deleted = 0
    WHERE      (frl.is_pay_to_employee = 0
                OR (fr_type.fringe_type = 'LEGEDUC'
                    AND frl.is_pay_to_employee = 1))
                AND (fr_type.is_holiday = 0
                    AND fr_type.is_vacation = 0)
    GROUP      BY
    CASE
        WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
        inv.invoice_num
        ELSE
        NULL
    END,
    CASE
        WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
        invb.batch_id
        ELSE
        NULL
    END,
    un.union_local_id,
    cont.contract_id,
    ps.eor_employee_id,
    tcf.schedule_occupation_id,
    iif((frl.is_incl_vacation = 1
            AND frl.is_incl_holiday = 0
            AND frl.is_incl_gross = 0), 1, 0),
    rg.rate_group,
    bg.benefit_group,
    isnull(tcha.is_negative_adjustment, 0),
    max_fringe_effective_date.fringe_effective_date,
    frl.fr_fringe_line_id;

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

    SELECT     tcf.timecard_header_id,
                            un_cont.contract_id,
                            un_cont.union_local_id,
                            tcd.timecard_day_id,
                            MAX(COALESCE(frld.effective_date, tcd.g_date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date 
                                            INTO #temp_sq
                FROM       #tmp_tch_keys tchk
                INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                    AND tcf.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                        AND tcd.is_deleted = 0
                INNER JOIN CapsPay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                        AND sched_occ.is_deleted = 0
                INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                        AND sched.is_deleted = 0
                INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                AND un_cont.is_deleted = 0
                INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.contract_id = un_cont.contract_id
                                                            AND tcg.union_local_id = un_cont.union_local_id
                                                            AND un_cont.is_deleted = 0
                                                            AND tcg.timecard_header_id = tchk.timecard_header_id
                                                            AND tcd.timecard_day_id = tcg.timecard_day_id
                WHERE      tcd.g_date >= frld.effective_date
                GROUP      BY
                tcf.timecard_header_id,
                tcd.timecard_day_id,
                un_cont.contract_id,
                un_cont.union_local_id

--------------------------------------------------------------------------------
SELECT     tcf.timecard_header_id,
                                un_cont.contract_id,
                                un_cont.union_local_id,
                                tcd.timecard_day_id,
                                MAX(COALESCE(frld.effective_date, tcd.g_date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date INTO #temp_sq1
                        FROM       #tmp_tch_keys tchk
                        INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                            AND tcf.is_deleted = 0
                        INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                                AND tcd.is_deleted = 0
                        INNER JOIN CapsPay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                                        AND frld.is_deleted = 0
                        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                            AND sched_occ.is_deleted = 0
                        INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                AND sched.is_deleted = 0
                        INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                        AND un_cont.is_deleted = 0
                        INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.contract_id = un_cont.contract_id
                                                                    AND tcg.union_local_id = un_cont.union_local_id
                                                                    AND un_cont.is_deleted = 0
                                                                    AND tcg.timecard_header_id = tchk.timecard_header_id
                                                                    AND tcd.timecard_day_id = tcg.timecard_day_id
                        WHERE      tcd.g_date >= frld.effective_date
                        GROUP      BY
                        tcf.timecard_header_id,
                        un_cont.contract_id,
                        un_cont.union_local_id,
                        tcd.timecard_day_id
----------------------------------------------------------------------------------------
SELECT                              tcf.timecard_header_id,
                                    isnull(un_cont.contract_id, tcg.contract_id) AS contract_id,
                                    isnull(un_cont.union_local_id, tcg.union_local_id) AS union_local_id,
                                    MAX(COALESCE(frld.effective_date, tcd.g_date, CONVERT(DATE, GETDATE()))) AS fringe_effective_date
                                                        INTO #temp_sq2
                        FROM       #tmp_tch_keys tchk
                        INNER JOIN CapsPay.Tc_Fringe tcf ON tchk.timecard_header_id = tcf.timecard_header_id
                                                            AND tcf.is_deleted = 0
                        INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                                AND tcd.is_deleted = 0
                        INNER JOIN CapsPay.Fr_Fringe_Line_Detail frld ON frld.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                                        AND frld.is_deleted = 0
                        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                                AND sched_occ.is_deleted = 0
                        INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tchk.timecard_header_id
                                                                    AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                    AND tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                        LEFT JOIN  CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                AND sched.is_deleted = 0
                        LEFT JOIN  CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                        AND tcg.contract_id = un_cont.contract_id
                                                                        AND tcg.union_local_id = un_cont.union_local_id
                                                                        AND un_cont.is_deleted = 0
                        WHERE      tcd.g_date >= frld.effective_date
                        GROUP      BY
                        tcf.timecard_header_id,
                        isnull(un_cont.contract_id, tcg.contract_id),
                        isnull(un_cont.union_local_id, tcg.union_local_id)
-----------------------------------------------------------------------------------------
				SELECT tcg.timecard_header_id,
                                 cont.contract_id,
                                 un.union_local_id,
                                 MAX(tcg.schedule_occupation_id) AS Schedule_Occupation_Id INTO #temp_sq3
                          FROM   #tmp_tch_keys tchk
                          JOIN   CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tchk.timecard_header_id
                                                                  AND tcg.is_deleted = 0
                          JOIN   CapsPay.Hg_Contract cont ON cont.contract_id = tcg.contract_id
                                                             AND cont.is_deleted = 0
                          JOIN   CapsPay.Ax_Union_Local un ON un.union_local_id = tcg.union_local_id
                                                              AND un.is_deleted = 0
                          GROUP  BY
                           tcg.timecard_header_id,
                           cont.contract_id,
                           un.union_local_id


    --fringes and deductions
    SELECT timecard_header_id,
            invoice_num,
            batch_id,
            eor_employee_id,
            schedule_occupation_id,
            CONVERT(DECIMAL(18, 2), SUM(union_dues)) AS union_dues,
            CONVERT(DECIMAL(18, 2), SUM([401k])) AS [401k],
            CONVERT(DECIMAL(18, 2), SUM(iap_amount)) AS iap_amount,
            is_negative_adjustment,
            is_dga,
            fringe_effective_date,
            CONVERT(DECIMAL(18, 2), SUM(leg_edu)) AS leg_edu,
            contractid,
            unionid
    INTO   #tmp_ded
    FROM   (
            --fringes
            SELECT     tch.timecard_header_id,
                    inv.invoice_num,
                    pb.batch_id,
                    ps.eor_employee_id,
                    isnull(tcf.schedule_occupation_id, tcd.schedule_occupation_id) AS Schedule_Occupation_Id,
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
            FROM       CapsPay.Pr_Invoice inv
            INNER JOIN CapsPay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                            AND pb.is_deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                        AND tch.is_deleted = 0
            INNER JOIN #tmp_tch_keys tchk ON tchk.timecard_header_id = tch.timecard_header_id
                                            AND tch.is_deleted = 0
            INNER JOIN CapsPay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                                AND tcf.is_deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation scdocc ON scdocc.schedule_occupation_id = tcf.schedule_occupation_id
                                                                AND scdocc.is_deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sch ON sch.schedule_id = scdocc.schedule_id
            INNER JOIN CapsPay.Hg_Union_Contract ucon ON ucon.union_contract_id = sch.union_contract_id
            INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
                                                    --AND frl.is_deleted = 0
            INNER JOIN CapsPay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                        AND fr_type.is_deleted = 0
            LEFT JOIN  CapsPay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                                AND lkp.lookup_name = 'RATE_TYPE'
                                                AND lkp.is_deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                    AND tcd.is_deleted = 0
            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
            LEFT JOIN  #temp_sq1 AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tcf.timecard_header_id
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
            SELECT     tch.timecard_header_id,
                        inv.invoice_num,
                        pb.batch_id,
                        ps.eor_employee_id,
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
            INNER JOIN CapsPay.Tc_Timecard_Header tch ON tchk.timecard_header_id = tch.timecard_header_id
                                                        AND tch.is_deleted = 0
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
			INNER JOIN #temp_sq3 max_tcg_sched_occ ON max_tcg_sched_occ.timecard_header_id = tc_ded.timecard_header_id
                                                                AND max_tcg_sched_occ.contract_id = isnull(ucon.contract_id, max_tcg_sched_occ.contract_id)
                                                                AND max_tcg_sched_occ.union_local_id = isnull(ucon.union_local_id, max_tcg_sched_occ.union_local_id)
            LEFT JOIN  CapsPay.Hg_Schedule_Occupation sched_occ ON max_tcg_sched_occ.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                    AND sched_occ.is_deleted = 0
            LEFT JOIN  CapsPay.Hg_Schedule sched ON sched.union_contract_id = ucon.union_contract_id
                                                    AND sched_occ.schedule_id = sched.schedule_id
                                                    AND sched.is_deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                AND inv.is_deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
            LEFT JOIN   #temp_sq2   AS max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tc_ded.timecard_header_id
                                                                                                            AND max_fringe_effective_date.contract_id = isnull(ucon.contract_id,
                                                                                                                                                        max_tcg_sched_occ.contract_id)
                                                                                                            AND max_fringe_effective_date.union_local_id = isnull(ucon.union_local_id,
                                                                                                                                                            max_tcg_sched_occ.union_local_id)) AS a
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
    unionid;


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
                        ssn,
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
                        tcg.union_local_id,
                        tcg.client_id,
                        tcg.signatory_number,
						tcg.employee_last_name,
						tcg.employee_first_name,
						tcg.employee_mid_name,
						tcg.occ_code,
						tcg.dga_agree_code,
						MAX(tcg.completion_of_assignment) AS completion_of_assignment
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
                ssn,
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
                tcg.union_local_id,
                tcg.client_id,
                tcg.signatory_number,
				tcg.employee_last_name,
				tcg.employee_first_name,
				tcg.employee_mid_name,
				tcg.occ_code,
				tcg.dga_agree_code) gross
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

    UPDATE results SET results.signatory_number = ISNULL(cbgrp.Benefit_Grp_Id,'')
        FROM #tmp_gross_results results
        INNER JOIN CapsPay.Cl_Client_Benefit_Grp cbgrp ON cbgrp.Client_Id = results.client_id AND cbgrp.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Benefit_Group bg ON bg.Benefit_Group_Id = cbgrp.Benefit_Group_Id
        WHERE  bg.Benefit_Group='DGA' AND bg.Is_Deleted=0

    SELECT timecard_header_id,
            schedule_occupation_id,
            is_dga,
            MAX(gross_fringe_quantity) AS GROSS_fringe_quantity
    INTO   #tmp_fr_quantity_GROSS
    FROM   (SELECT     tcf.timecard_header_id,
                        tcf.schedule_occupation_id,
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
            INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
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
    FROM   (SELECT     pb.invoice_id,
                        pb.batch_id,
                        un_cont.union_contract_id,
                        un_cont.contract_id,
                        un_cont.union_local_id,
                        MAX(rg.effective_date) AS max_effective_date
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
            JOIN       CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                        AND tch.is_deleted = 0
            JOIN       CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
            WHERE      tcd.g_date >= rg.effective_date
            GROUP      BY
            pb.invoice_id,
            pb.batch_id,
            un_cont.contract_id,
            un_cont.union_local_id,
            un_cont.union_contract_id) AS max_rg;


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
                proj.job_number,
                cont_type.contract_type,
                un.description AS union_name,
                un.union_id,
                cont.contract_name,
                eor.corp_name,
                cl.client_name,
                proj.proj_name AS proj_name,
                CASE
                WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
                    ig.pay_date
                ELSE
                    NULL
                END AS pay_date,
                ofc.process_center_name,
                cl.fein_number,
                emp.Eor_Employee_Id AS eor_employee_id,
                CONVERT(VARCHAR(20), emp_m.ssn) AS ssn,
                CONVERT(VARCHAR(200), NULL) AS employee_name,
                tcf.Schedule_Occupation_Id AS Schedule_Occupation_Id,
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
                SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Day', tcf.fringe_quantity, 0)) AS pension_days,
                SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', tcf.fringe_quantity, 0)) AS pension_hours,
                SUM(iif(isnull(lkp.description, tcf.calc_by) = '%', tcf.fringe_quantity, 0)) AS pension_gross,
                SUM(tcf.fringe_quantity) AS Fringe_Quantity,
                SUM(tcf.fringe_amount) AS fringe_amount,
                max_rg.rate_group AS rate_group,
                max_rg.benefit_group AS benefit_group,
                CONVERT(VARCHAR(8000), NULL) AS work_dates,
                0 AS Is_Negative_Adjustment,
                CONVERT(DECIMAL(18, 2), 0) AS dues,
                CONVERT(DECIMAL(18, 2), 0) AS deductions_401k,
                CONVERT(DECIMAL(18, 2), 0) AS IAP,
                max_fringe_effective_date.fringe_effective_date AS fringe_effective_date,
                cont.Contract_Id AS contract_id,
                un_cont.Union_Local_Id AS union_local_id,
				CONVERT(VARCHAR(20), NULL) AS signatory_number,
				cl.Client_Id AS client_id,
				emp_m.last_name AS  employee_last_name,
				emp_m.first_name AS employee_first_name,
				ISNULL(emp_m.Middle_Initial,'') AS middleName,
				ISNULL(sched_occ.Union_Occ_Code,'') AS occ_code,
				ISNULL(cont.DGA_Agreement_Code,'') AS dga_agree_code,
				0 as completion_of_assignment
    INTO       #tmp_fringe_results 
    FROM       #tmp_tch_keys tchk
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tchk.timecard_header_id
                                                AND tch.is_deleted = 0
    INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                    AND pb.is_deleted = 0
    INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                        AND inv.is_deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                            AND ig.is_deleted = 0
    INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                            AND tcd.is_deleted = 0
    INNER JOIN CapsPay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                        AND tcf.timecard_day_id = tcd.timecard_day_id
                                        AND tcf.is_deleted = 0
    INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
    INNER JOIN CapsPay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                AND fr_type.is_deleted = 0
    LEFT JOIN  CapsPay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                        AND lkp.lookup_name = 'RATE_TYPE'
                                        AND lkp.is_deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                        AND ps.is_deleted = 0
    INNER JOIN CapsPay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                            AND occ.is_deleted = 0
    INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                        AND cl.is_deleted = 0
    INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = ISNULL(tcf.schedule_occupation_id, tcd.schedule_occupation_id)
                                                            AND sched_occ.is_deleted = 0
    INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                            AND sched.is_deleted = 0
    INNER JOIN CapsPay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                    AND un_cont.is_deleted = 0
    INNER JOIN CapsPay.Hg_Contract cont ON cont.contract_id = un_cont.contract_id
                                            AND cont.is_deleted = 0
    INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                            AND un.is_deleted = 0
    INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                        AND ofc.is_deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                            AND emp.is_deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                        AND emp_m.is_deleted = 0
    INNER JOIN CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                    AND cont_type.is_deleted = 0
    LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                    AND loc.is_deleted = 0
    INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                    AND eor.is_deleted = 0
    LEFT JOIN  #tmp_inv_rg max_rg ON max_rg.invoice_id = inv.invoice_id
                                    AND max_rg.batch_id = tch.batch_id
                                    AND max_rg.contract_id = cont.contract_id
                                    AND max_rg.union_local_id = un.union_local_id
    LEFT JOIN  #tmp_inv_batches invb ON invb.invoice_num = inv.invoice_num

        LEFT JOIN  #temp_sq AS  max_fringe_effective_date ON max_fringe_effective_date.timecard_header_id = tcf.timecard_header_id
                                                                        AND max_fringe_effective_date.timecard_day_id = tcf.timecard_day_id
                                                                        AND max_fringe_effective_date.contract_id = cont.contract_id
                                                                        AND max_fringe_effective_date.union_local_id = un.union_local_id
    WHERE      (frl.is_pay_to_employee = 0
                OR (frl.is_pay_to_employee = 1
                    AND fr_type.fringe_type = 'LEGEDUC'))
                AND (fr_type.is_holiday = 0
                    AND fr_type.is_vacation = 0)
    GROUP      BY
    CASE
        WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
        inv.invoice_num
        ELSE
        NULL
    END,
    CASE
        WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
        invb.batch_id
        ELSE
        NULL
    END,
    proj.job_number,
    cont_type.contract_type,
    un.description,
    un.union_id,
    cont.contract_name,
    eor.corp_name,
    cl.client_name,
    CASE
        WHEN @P_Aggregate_By IN ('Invoice', 'Employee') THEN
        ig.pay_date
        ELSE
        NULL
    END,
    cl.fein_number,
    ofc.process_center_name,
    iif((frl.is_incl_vacation = 1
            AND frl.is_incl_holiday = 0
            AND frl.is_incl_gross = 0), 1, 0),
    fr_type.fringe_sub_type,
    fr_type.description,
    iif(tcf.calc_by = '%', tcf.fringe_rate * 100, tcf.fringe_rate),
    isnull(lkp.description, tcf.calc_by),
    fr_type.is_401k,
    iif(fr_type.fringe_sub_type LIKE '%IAP%', 1, 0),
    max_rg.rate_group,
    max_rg.benefit_group,
    max_fringe_effective_date.fringe_effective_date,
    emp.Eor_Employee_Id,
    tcf.Schedule_Occupation_Id,
    cont.Contract_Id,
    un_cont.Union_Local_Id,
	proj.proj_name,
	cl.Client_Id,
	emp_m.last_name,
	emp_m.first_name,
	ISNULL(emp_m.Middle_Initial,''),
	CONVERT(VARCHAR(20), emp_m.ssn),
	ISNULL(sched_occ.Union_Occ_Code,''),
	ISNULL(cont.DGA_Agreement_Code,'')

    UPDATE frngeresults SET frngeresults.signatory_number = ISNULL(cbgrp.Benefit_Grp_Id,'')
        FROM #tmp_fringe_results frngeresults
        INNER JOIN CapsPay.Cl_Client_Benefit_Grp cbgrp ON cbgrp.Client_Id = frngeresults.client_id AND cbgrp.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Benefit_Group bg ON bg.Benefit_Group_Id = cbgrp.Benefit_Group_Id
        WHERE  bg.Benefit_Group='DGA' AND bg.Is_Deleted=0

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
                    tcg.union_local_id,
                    tcg.client_id,
                    tcg.signatory_number,
					tcg.employee_last_name,
					tcg.employee_first_name,
					tcg.employee_mid_name,
					tcg.occ_code,
					tcg.dga_agree_code,
					MAX(tcg.completion_of_assignment) AS completion_of_assignment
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
            tcg.union_local_id,
            tcg.client_id,
            tcg.signatory_number,
			tcg.employee_last_name,
			tcg.employee_first_name,
			tcg.employee_mid_name,
			tcg.occ_code,
			tcg.dga_agree_code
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
                    contract_id,
                    union_local_id,
                    client_id,
                    signatory_number,
					employee_last_name,
					employee_first_name,
					middleName,
					occ_code,
					dga_agree_code,
					completion_of_assignment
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
    INSERT INTO #tResult2(
                            "Payroll Co",                  
                            "Prod Num",                    
                            "Part SSN",                    
                            "Last Name",                   
                            "First Name",                      
                            "Mid Name",                          
                            "Cat Code",                          
                            "Project Name",         
                            "Project ID",
                            "Episode Name",  
                            "Episode ID",           
                            "LOP Code",      
                            "Earnings Code",  
                            "Res Type Code",  
                            "Res Run Code",                      
                            "Work From",                         
                            "Work To",                     
                            "Days Worked",                 
                            "Salary",                            
                            "EE Pension 2.5%",          
                            "ER Pension",                  
                            "Training Plan",  
                            "Training City",               
                            "Qual-List",                         
                            "Q-L City",                          
                            Health, 
							"Paid Parental Leave",
                            "Agree Code"     ,                   
                            "Loan Out Name"  ,            
                            "Loan Out Tax ID",             
                            "Health Rate",
							"Paid Parental Leave Rate",
                            "Original Work Start Date",                 
                            "ER Pension Rate",             
                            "CIAF",                  
                            "Invoice Date",                
                            Invoice, 
                            Batch)
                               SELECT     DISTINCT
                            CASE WHEN @P_Eor_Id = 1 THEN 'CAPS PAYROLL LLC' ELSE 'NEW PAYROLL ASSOCIATES LLC ' END AS payrollco,
                            empdtl.signatory_number,
                            CASE WHEN @P_ShowSSN = 'true' THEN empdtl.ssn ELSE CONCAT('xxxxx', SUBSTRING(empdtl.ssn, 6, 4)) END AS cempno,
                            REPLACE(empdtl.employee_last_name,',','') AS  employee_last_name,
                            REPLACE(empdtl.employee_first_name,',','') AS employee_first_name,
                            ISNULL(REPLACE(empdtl.employee_mid_name,',',''),'') AS middleName,
                            empdtl.occ_code,
							CASE WHEN empdtl.proj_name LIKE ('%#%')THEN SUBSTRING(REPLACE(empdtl.proj_name,',',''), 0, CHARINDEX('#', REPLACE(empdtl.proj_name,',','')))ELSE REPLACE(empdtl.proj_name,',','') END AS  proj_name,
                            empdtl.job_number cjobno,
                            '',
                            '',
                            '',
                            IIF(empdtl.is_dga_vacation = 1,'V', IIF(empdtl.completion_of_assignment=1, 'C', 'O')) AS earnigsCode,
                            '',
                            '',
                            FORMAT(CAST(empdtl.work_start_date AS date),'MM/dd/yyyy') AS dworkstart,
                            FORMAT(CAST(empdtl.work_end_date AS date),'MM/dd/yyyy') AS dworkend,
                            empdtl.emp_days ndays,
                            ISNULL(CASE WHEN empdtl.is_dga_vacation = 0 THEN  empdtl.pay_amount ELSE dgagross.pension_gross END,0)  salary,
                            ISNULL(empdtl.dues,0),
                            ISNULL(erpension.fringe_amount,0),
                            ISNULL(training.fringe_amount,0) AS trainingtrust,
                            'L',
                            ISNULL(diversity.fringe_amount,0) AS quallist,
                            'L',
                            ISNULL(IIF(empdtl.is_dga_vacation=0,health.fringe_amount,dgagross.fringe_amount),0) AS health,
							--ISNULL(IIF(empdtl.is_dga_vacation=0,ppl.fringe_amount,dgagross.fringe_amount),0) AS paid_parental_leave,
							CASE WHEN   ppl.record_type = '02-feedtot' AND ppl.fringe_type_desc LIKE '%parental%'  THEN ISNULL(ppl.fringe_amount,0) ELSE 0  END  AS paid_parental_leave,
                            empdtl.dga_agree_code AS dga_agree_code,
                            ISNULL(REPLACE(empdtl.loan_out_corp_name,',',''),'') AS loan_out_corp_name,
                            ISNULL(empdtl.fed_id,'') AS fed_id,
                            ISNULL(IIF(empdtl.is_dga_vacation=0,health.display_rate,dgagross.display_rate),0) AS healthrate,
							CASE WHEN   ppl.record_type = '02-feedtot' AND ppl.fringe_type_desc LIKE '%parental%' THEN ISNULL(ppl.display_rate,'') END  AS paid_parental_leave_rate,
							--ISNULL(IIF(empdtl.is_dga_vacation=0,ppl.display_rate,dgagross.display_rate),0) AS paid_parental_leave_rate,
                            '',
                            ISNULL(erpension.display_rate,0) AS erpensionrate,
                            ISNULL(commercial.fringe_amount,0) AS ciaf,
                            CASE @P_Aggregate_By
                            WHEN 'Invoice' THEN
                                FORMAT(CAST(empdtl.check_date AS date),'MM/dd/yyyy')
                            ELSE
                                NULL
                            END AS pay_date,
                            empdtl.invoice_num,
                            CASE @P_Aggregate_By
                            WHEN 'Invoice' THEN
                                empdtl.batch_id
                            ELSE
                                NULL
                            END AS batch
            FROM #tmp_results empdtl
                    LEFT JOIN #tmp_results dgagross ON ISNULL(dgagross.batch_id,0) = ISNULL(empdtl.batch_id,0)
                    AND ISNULL(dgagross.eor_employee_id,0) = ISNULL(empdtl.eor_employee_id,0)
                    AND ISNULL(dgagross.schedule_occupation_id,0) = ISNULL(empdtl.schedule_occupation_id,0)
                    AND ISNULL(dgagross.is_dga_vacation,0) = ISNULL(empdtl.is_dga_vacation,0)
                    AND ISNULL(dgagross.rate_group,'') = ISNULL(empdtl.rate_group,'')
                    --AND ISNULL(dgagross.is_negative_adjustment,0) = ISNULL(empdtl.is_negative_adjustment,0)
                    AND ISNULL(dgagross.contract_id,0) = ISNULL(empdtl.contract_id,0)
                    AND ISNULL(dgagross.union_local_id,0) = ISNULL(empdtl.union_local_id,0)
                    AND dgagross.record_type = '02-feedtot' AND dgagross.is_dga_vacation=1

                    LEFT JOIN #tmp_results erpension ON ISNULL(erpension.batch_id,0) = ISNULL(empdtl.batch_id,0)
                    AND ISNULL(erpension.eor_employee_id,0) = ISNULL(empdtl.eor_employee_id,0)
                    AND ISNULL(erpension.schedule_occupation_id,0) = ISNULL(empdtl.schedule_occupation_id,0)
                    AND ISNULL(erpension.is_dga_vacation,0) = ISNULL(empdtl.is_dga_vacation,0)
                    AND ISNULL(erpension.rate_group,'') = ISNULL(empdtl.rate_group,'')
                    --AND ISNULL(erpension.is_negative_adjustment,0) = ISNULL(empdtl.is_negative_adjustment,0)
                    AND ISNULL(erpension.contract_id,0) = ISNULL(empdtl.contract_id,0)
                    AND ISNULL(erpension.union_local_id,0) = ISNULL(empdtl.union_local_id,0)
                    AND erpension.record_type = '02-feedtot' AND erpension.fringe_type_desc LIKE '%pension%'
                                 
                    LEFT JOIN #tmp_results training ON ISNULL(training.batch_id,0) = ISNULL(empdtl.batch_id,0)
                    AND ISNULL(training.eor_employee_id,0) = ISNULL(empdtl.eor_employee_id,0)
                    AND ISNULL(training.schedule_occupation_id,0) = ISNULL(empdtl.schedule_occupation_id,0)
                    AND ISNULL(training.is_dga_vacation,0) = ISNULL(empdtl.is_dga_vacation,0)
                    AND ISNULL(training.rate_group,'') = ISNULL(empdtl.rate_group,'')
                    --AND ISNULL(training.is_negative_adjustment,0) = ISNULL(empdtl.is_negative_adjustment,0)
                    AND ISNULL(training.contract_id,0) = ISNULL(empdtl.contract_id,0)
                    AND ISNULL(training.union_local_id,0) = ISNULL(empdtl.union_local_id,0)
                    AND training.record_type = '02-feedtot' AND training.fringe_type_desc LIKE '%training%'

                    LEFT JOIN #tmp_results diversity ON ISNULL(diversity.batch_id,0) = ISNULL(empdtl.batch_id,0)
                    AND ISNULL(diversity.eor_employee_id,0) = ISNULL(empdtl.eor_employee_id,0)
                    AND ISNULL(diversity.schedule_occupation_id,0) = ISNULL(empdtl.schedule_occupation_id,0)
                    AND ISNULL(diversity.is_dga_vacation,0) = ISNULL(empdtl.is_dga_vacation,0)
                    AND ISNULL(diversity.rate_group,'') = ISNULL(empdtl.rate_group,'')
                    --AND ISNULL(diversity.is_negative_adjustment,0) = ISNULL(empdtl.is_negative_adjustment,0)
                    AND ISNULL(diversity.contract_id,0) = ISNULL(empdtl.contract_id,0)
                    AND ISNULL(diversity.union_local_id,0) = ISNULL(empdtl.union_local_id,0)
                    AND diversity.record_type = '02-feedtot' AND diversity.fringe_type_desc LIKE '%Diversity%'

                    LEFT JOIN #tmp_results Health ON ISNULL(Health.batch_id,0) = ISNULL(empdtl.batch_id,0)
                    AND ISNULL(Health.eor_employee_id,0) = ISNULL(empdtl.eor_employee_id,0)
                    AND ISNULL(Health.schedule_occupation_id,0) = ISNULL(empdtl.schedule_occupation_id,0)
                    AND ISNULL(Health.is_dga_vacation,0) = ISNULL(empdtl.is_dga_vacation,0)
                    AND ISNULL(Health.rate_group,'') = ISNULL(empdtl.rate_group,'')
                    --AND ISNULL(Health.is_negative_adjustment,0) = ISNULL(empdtl.is_negative_adjustment,0)
                    AND ISNULL(Health.contract_id,0) = ISNULL(empdtl.contract_id,0)
                    AND ISNULL(Health.union_local_id,0) = ISNULL(empdtl.union_local_id,0)
                    AND Health.record_type = '02-feedtot' AND Health.fringe_type_desc LIKE '%Health%'

					LEFT JOIN #tmp_results ppl ON ISNULL(ppl.batch_id,0) = ISNULL(ppl.batch_id,0)
                    AND ISNULL(ppl.eor_employee_id,0) = ISNULL(empdtl.eor_employee_id,0)
                    AND ISNULL(ppl.schedule_occupation_id,0) = ISNULL(empdtl.schedule_occupation_id,0)
                    AND ISNULL(ppl.is_dga_vacation,0) = ISNULL(empdtl.is_dga_vacation,0)
                    AND ISNULL(ppl.rate_group,'') = ISNULL(empdtl.rate_group,'')
                    --AND ISNULL(Health.is_negative_adjustment,0) = ISNULL(empdtl.is_negative_adjustment,0)
                    AND ISNULL(ppl.contract_id,0) = ISNULL(empdtl.contract_id,0)
                    AND ISNULL(ppl.union_local_id,0) = ISNULL(empdtl.union_local_id,0)
                    AND ppl.record_type = '02-feedtot' AND ppl.fringe_type_desc LIKE '%Parental%'

                    LEFT JOIN #tmp_results Commercial ON ISNULL(Commercial.batch_id,0) = ISNULL(empdtl.batch_id,0)
                    AND ISNULL(Commercial.eor_employee_id,0) = ISNULL(empdtl.eor_employee_id,0)
                    AND ISNULL(Commercial.schedule_occupation_id,0) = ISNULL(empdtl.schedule_occupation_id,0)
                    AND ISNULL(Commercial.is_dga_vacation,0) = ISNULL(empdtl.is_dga_vacation,0)
                    AND ISNULL(Commercial.rate_group,'') = ISNULL(empdtl.rate_group,'')
                    --AND ISNULL(Commercial.is_negative_adjustment,0) = ISNULL(empdtl.is_negative_adjustment,0)
                    AND ISNULL(Commercial.contract_id,0) = ISNULL(empdtl.contract_id,0)
                    AND ISNULL(Commercial.union_local_id,0) = ISNULL(empdtl.union_local_id,0)
                    AND Commercial.record_type = '02-feedtot' AND Commercial.fringe_type_desc LIKE '%Commercial%'
                    WHERE  
                    empdtl.record_type = '01-empdtl'
                    AND ((@V_Fring_Count = 0
					AND (empdtl.dues != 0.00
                        OR empdtl.deductions_401k != 0.00
                        OR empdtl.iap != 0.00))
                OR @V_Fring_Count != 0)

				UNION ALL
				 
				SELECT 	DISTINCT
                            CASE WHEN @P_Eor_Id = 1 THEN 'CAPS PAYROLL LLC' ELSE 'NEW PAYROLL ASSOCIATES LLC ' END AS payrollco,
                            results.signatory_number,
                            CASE WHEN @P_ShowSSN = 'true' THEN results.ssn ELSE CONCAT('xxxxx', SUBSTRING(results.ssn, 6, 4)) END AS cempno,
							REPLACE(results.employee_last_name,',','') AS  employee_last_name,
							REPLACE(results.employee_first_name,',','') AS employee_first_name,
							ISNULL(REPLACE(results.employee_mid_name,',',''),'') AS middleName,
                            results.occ_code AS occ_code,
							CASE WHEN results.proj_name LIKE ('%#%')THEN SUBSTRING(REPLACE(results.proj_name,',',''), 0, CHARINDEX('#', REPLACE(results.proj_name,',','')))ELSE REPLACE(results.proj_name,',','') END AS  proj_name,
                            results.job_number cjobno,
                            '',
                            '',
                            '',
                            'V' AS earnigsCode,
                            '',
                            '',
                            FORMAT(CAST(results.work_start_date AS date),'MM/dd/yyyy') AS dworkstart,
                            FORMAT(CAST(results.work_end_date AS date),'MM/dd/yyyy') AS dworkend,
                            results.emp_days ndays,
                            0  salary,
                            0,
                            0,
                            0 AS trainingtrust,
                            'L',
                            0 AS quallist,
                            'L',
                            results.fringe_amount AS health,
							 results.fringe_amount AS paid_parental_leave,
                            ISNULL(results.dga_agree_code,'') AS dga_agree_code,
                            ISNULL(REPLACE(results.loan_out_corp_name,',',''),'') AS loan_out_corp_name ,
                            ISNULL(results.fed_id,'')  AS fed_id,
                            results.display_rate AS healthrate,
							results.display_rate AS paid_parental_leave_rate,
                            '',
                            0 AS erpensionrate,
                            0 AS ciaf,
                            CASE 'Invoice'
                            WHEN 'Invoice' THEN
                                FORMAT(CAST(results.check_date AS date),'MM/dd/yyyy')
                            ELSE
                                NULL
                            END AS pay_date,
                            results.invoice_num,
                            CASE 'Invoice'
                            WHEN 'Invoice' THEN
                                results.batch_id
                            ELSE
                                NULL
                            END AS batch
				FROM #tmp_results results 
				WHERE is_dga_vacation = 1 AND record_type = '02-feedtot'
				AND NOT EXISTS (SELECT 1 
								FROM #tmp_results rslts 
								WHERE ISNULL(rslts.batch_id,0) = ISNULL(results.batch_id,0)
                    AND ISNULL(rslts.eor_employee_id,0) = ISNULL(results.eor_employee_id,0)
                    AND ISNULL(rslts.schedule_occupation_id,0) = ISNULL(results.schedule_occupation_id,0)
                    AND ISNULL(rslts.is_dga_vacation,0) = ISNULL(results.is_dga_vacation,0)
                    AND ISNULL(rslts.rate_group,'') = ISNULL(results.rate_group,'')
                    --AND ISNULL(rslts.is_negative_adjustment,0) = ISNULL(results.is_negative_adjustment,0)
                    AND ISNULL(rslts.contract_id,0) = ISNULL(results.contract_id,0)
                    AND ISNULL(rslts.union_local_id,0) = ISNULL(results.union_local_id,0)
					AND rslts.record_type = '01-empdtl') 
                              
     
IF ( @P_Rptfmt = 'CSV' )
    BEGIN

        DECLARE @Field_Delimiter VARCHAR(2);

        SET @Field_Delimiter = ',';

        CREATE TABLE #columnNames
            (
                Id INT IDENTITY ,
                Name VARCHAR(100)
            );

        CREATE TABLE #includecolumnNames
            (
                Id INT IDENTITY ,
                Name VARCHAR(100)
            );

        INSERT INTO #columnNames ( Name )
            VALUES
                                ( 'Payroll Co'),                        
                                ('Prod Num'),                     
                                ( 'Part SSN' ),                                
                                ( 'Last Name' ),                        
                                ( 'First Name' ),                 
                                ( 'Mid Name' ),                         
                                ( 'Cat Code' ),                                
                                ( 'Project Name'),                
                                ( 'Project ID'),
								('Episode Name'),
								('Episode ID'),
								('LOP Code'),                       
                                ('Earnings Code'),
                                ('Res Type Code'),
                                ('Res Run Code'),
                                ( 'Work From'),                                
                                ( 'Work To'),                           
                                ( 'Days Worked'),                 
                                ( 'Salary'),                                        
                                ( 'EE Pension 2.5%'),                             
                                ( 'ER Pension'),                                     
                                ( 'Training Plan'),         
                                ( 'Training City'),                           
                                ( 'Qual-List'),                                             
                                ( 'Q-L City'),                                              
                                ( 'Health'), 								
                                ( 'Agree Code'),                       
                                ( 'Loan Out Name'),              
                                ( 'Loan Out Tax ID'),                          
                                ( 'Health Rate'),								
                                ( 'Original Work Start Date'),                                           
                                ( 'ER Pension Rate'),                          
                                ('CIAF'),   
								( 'Paid Parental Leave'),
								( 'Paid Parental Leave Rate'),
                                ('Invoice Date'),
                                ('Invoice'),
                                ('Batch');                                           
                                                                    
        DECLARE @a INT = 1;                       
        DECLARE @b INT = 1;
        DECLARE @colname VARCHAR(100);

        WHILE ( @a <= (   SELECT COUNT(*)
                            FROM   #columnNames
                        )
                )
            BEGIN
                SET @colname = (   SELECT Name
                                    FROM   #columnNames
                                    WHERE  Id = @a
                                );

                SET @Sql = 'INSERT INTO #includecolumnNames SELECT DISTINCT '''
                            + @colname + ''' FROM #tResult2 ' ;
                EXEC sp_executesql @Sql;
                SET @a = @a + 1;
            END;

        DECLARE @pql NVARCHAR(MAX) = '';
        DECLARE @rql NVARCHAR(MAX) = '';

        SET @pql = 'Insert Into #tmpExport Select 0,NULL,';

        WHILE ( @b <= (   SELECT COUNT(*)
                            FROM   #includecolumnNames
                        )
                )
            BEGIN
                SET @colname = (   SELECT Name
                                    FROM   #includecolumnNames
                                    WHERE  Id = @b
                                );
                SET @rql = @rql
                            + CONCAT(
                                        '[' + @colname + ']' ,
                                        @Field_Delimiter
                                    );
                SET @b = @b + 1;
            END;
        SET @pql = CONCAT(
                                @pql ,
                                '''' ,
                                SUBSTRING(@rql, 1, IIF(LEN(@rql)=0,LEN(@rql),LEN(@rql) - 1)),
                                ''''
                            );

                SET @pql= REPLACE(REPLACE(@pql,'[',''),']','')
        EXEC sp_executesql @pql;

        SET @rql = REPLACE(@rql, ',', ','','',');

		SET @Sql =IIF(ISNULL(@rql,'')= '','', '   INSERT Into #tmpExport SELECT 1,
                                        NULL,
                                        CONCAT(' +ISNULL(@rql,'')
                    + ''''')
                                FROM #tResult2' )
				 

        EXEC sp_executesql @Sql;
             
        SELECT output_record AS output_record
        FROM   #tmpExport
		ORDER BY record_order;
    END;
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

END;

