SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_batch_entry_audit_excel] 
	    @P_Client_Id							VARCHAR(MAX),
        @P_Project_Id							VARCHAR(MAX),
        @P_Client_Prod_Job_Num_Id				VARCHAR(MAX),
        @P_Invoice_Group_Id_From				BIGINT,
        @P_Invoice_Group_Id_To					BIGINT,
        @P_Invoice_Num_From						BIGINT,
        @P_Invoice_Num_To						BIGINT,
        @P_Batch_Id_From						BIGINT ,
        @P_Batch_Id_To							BIGINT,
		@P_Invoice_Date_From					DATE,
        @P_Invoice_Date_To						DATE,
        @P_Ssn_From								VARCHAR(10),
        @P_Ssn_To								VARCHAR(10),
        @P_Aggregate_By							VARCHAR(50),
		@P_RadioButton							VARCHAR(100),
		@P_PrintParams							VARCHAR(20),
		@P_Rpt_Fmt								VARCHAR(50),
        @P_User_Id								VARCHAR(50),
        @P_Eor_Id								VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    --  variables
    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @V_Print_Params VARCHAR(MAX);
    DECLARE @V_Batch_Count INT;
    DECLARE @Report_name VARCHAR(10);
    DECLARE @V_Delimiter VARCHAR(10) = ',';
	DECLARE @P_Report_Id VARCHAR(10);--1 - Batch Entry Audit, 2 - Features, 3 - BMP

    IF @P_Report_Id IS NULL
        SET @P_Report_Id = 1;

    -- Changes made as per Ticket# 1834
    SET @V_Batch_Count =
    (
        SELECT ISNULL(COUNT(DISTINCT pb.Batch_Id), 0)
        FROM CapsPay.Pa_Batch pb
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice_Group invg
                ON invg.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND invg.Is_Deleted = 0
        WHERE pb.Is_Deleted = 0
              AND inv.Invoice_Group_Id = ISNULL(@P_Invoice_Group_Id_From, 0)
    );

    IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = (CASE
                                   WHEN @V_Batch_Count > 1 THEN
                                       'Invoice'
                                   ELSE
                                       'Timecard'
                               END
                              );

    DROP TABLE IF EXISTS #beakeys;
    DROP TABLE IF EXISTS #beatx;
    DROP TABLE IF EXISTS #beatxgartrust;
    DROP TABLE IF EXISTS #beaagg;
    DROP TABLE IF EXISTS #tmp_client_id;
    DROP TABLE IF EXISTS #tmp_project_id;
    DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
    DROP TABLE IF EXISTS #tmp_gross_lines;
    DROP TABLE IF EXISTS #tmp_gross_occ;
    DROP TABLE IF EXISTS #tmp_total;
	DROP TABLE IF EXISTS #tmp_details;
	DROP TABLE IF EXISTS #tmp_sum_results;
	DROP TABLE IF EXISTS #tmp_Pre_total;
	DROP TABLE IF EXISTS #tmpsubtotal;
	DROP TABLE IF EXISTS #tmp_pre_results;
	DROP TABLE IF EXISTS  #tmp_result;

    CREATE TABLE #beakeys
    (
		cost_group_id INT,
        project_employee_id INT,
        eor_employee_id INT,
        batch_id BIGINT,
        pay_sheet_id BIGINT,
        timecard_header_id BIGINT,
        client_prod_job_num_id INT,
        as_of_date DATETIME,
        is_suppress_pension BIT,
        is_features BIT,
        aggregate_by VARCHAR(50),
        timecard_type VARCHAR(5)
    );

    CREATE INDEX Ix_beakeys_eor_employee_id ON #beakeys (eor_employee_id);

    CREATE INDEX Ix_beakeys_pay_sheet_id ON #beakeys (pay_sheet_id);

    CREATE INDEX Ix_beakeys_timecard_header_id
    ON #beakeys (timecard_header_id);

    CREATE TABLE #beaagg
    (
        aggregate_by VARCHAR(50),
        proj_name VARCHAR(4000),
        [batches] VARCHAR(4000)
    );
    CREATE TABLE #beatx
    (
        timecard_header_id BIGINT
            DEFAULT NULL,
        tx_type INT
            DEFAULT '0' NOT NULL,
        work_state VARCHAR(100)
            DEFAULT NULL,
        zip VARCHAR(10),
        loc_code VARCHAR(50)
            DEFAULT NULL,
        loc_name VARCHAR(45)
            DEFAULT NULL,
        wcomp_type_code VARCHAR(15)
            DEFAULT NULL,
        occ_code VARCHAR(20)
            DEFAULT NULL,
        occ_description VARCHAR(255)
            DEFAULT NULL,
        client_prod_job_num_id INT NULL,
        work_start_date DATETIME
            DEFAULT NULL,
        work_end_date DATETIME
            DEFAULT NULL,
        tk1_val VARCHAR(20)
            DEFAULT NULL,
        cost_code VARCHAR(50)
            DEFAULT '' NOT NULL,
		cost_code_hdr VARCHAR(250)
            DEFAULT '' NOT NULL,
		Cost_Group_Id INT
			 DEFAULT '' NOT NULL,
        payment_type VARCHAR(100)
            DEFAULT NULL,
        pay_units DECIMAL(31, 2)
            DEFAULT 0,
        calc_rate DECIMAL(20, 6)
            DEFAULT '0.000000' NOT NULL,
        pay_amount DECIMAL(20, 2)
            DEFAULT 0,
    );
    CREATE INDEX Ix_beatx_timecard_header_id ON #beatx (timecard_header_id);

    CREATE TABLE #beatxgartrust
    (
        project_employee_id BIGINT
            DEFAULT NULL,
        pay_sheet_id BIGINT
            DEFAULT NULL,
        timecard_header_id BIGINT
            DEFAULT NULL,
        work_start_date DATE
            DEFAULT NULL,
        work_end_date DATE
            DEFAULT NULL,
        tx_type INT
            DEFAULT '0' NOT NULL,
        sort_order VARCHAR(20)
            DEFAULT NULL,
        cost_code VARCHAR(50)
            DEFAULT '' NOT NULL,
        payment_type VARCHAR(63)
            DEFAULT NULL,
        pay_amount DECIMAL(20, 2)
            DEFAULT NULL
    );

    CREATE INDEX Ix_beatxgartrust_timecard_header_id
    ON #beatxgartrust (timecard_header_id);


    CREATE TABLE #tmp_client_prod_job_num_id
    (
        client_prod_job_num_id VARCHAR(15)
    );

    SET @Sql
        = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
          + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    --  -------------------------
    --  Keys
    --  -------------------------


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

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(   @V_Print_Params,
                                        'Client : ',
                              (
                                  SELECT STUFF(
                                         (
                                             SELECT DISTINCT
                                                    CONCAT(';', icl.Am_Customer_Num)
                                             FROM CapsPay.Cl_Client icl
                                                 JOIN #tmp_client_id
                                                     ON #tmp_client_id.client_id = icl.Client_Id
                                                        AND icl.Is_Deleted = 0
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
        SET @V_Print_Params = CONCAT(   @V_Print_Params,
                                        'Project : ',
                              (
                                  SELECT DISTINCT
                                         STUFF(
                                         (
                                             SELECT DISTINCT
                                                    CONCAT(';', icl.Proj_Name)
                                             FROM CapsPay.Cl_Project icl
                                                 JOIN #tmp_project_id
                                                     ON #tmp_project_id.project_id = icl.Project_Id
                                                        AND icl.Is_Deleted = 0
                                             ORDER BY CONCAT(';', icl.Proj_Name)
                                             FOR XML PATH('')
                                         ),
                                         1,
                                         1,
                                         ''
                                              ) AS Proj_Name
                              ),
                                        ';    '
                                    );
    END;

    IF @P_Client_Prod_Job_Num_Id IS NOT NULL
    BEGIN
        SET @V_Print_Params
            = CONCAT(   @V_Print_Params,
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
                                        AND icl.Is_Deleted = 0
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
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice Group : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From));

        IF @P_Invoice_Group_Id_To IS NOT NULL
           AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
            SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To));
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Invoice_Num_From IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From));

        IF @P_Invoice_Num_To IS NOT NULL
           AND @P_Invoice_Num_To != @P_Invoice_Num_From
            SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Invoice_Num_To));
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Batch_Id_From IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Batch : ', CONVERT(VARCHAR, @P_Batch_Id_From));

        IF @P_Batch_Id_To IS NOT NULL
           AND @P_Batch_Id_To != @P_Batch_Id_From
            SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', CONVERT(VARCHAR, @P_Batch_Id_To));
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Ssn_From IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'SSN : ', @P_Ssn_From);

        IF @P_Ssn_To IS NOT NULL
           AND @P_Ssn_To != @P_Ssn_From
            SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', @P_Ssn_To);
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Invoice_Date_From IS NOT NULL
    BEGIN
        SET @V_Print_Params
            = CONCAT(@V_Print_Params, 'Invoice Date : ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

        IF @P_Invoice_Date_To IS NOT NULL
           AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @V_Print_Params
                = CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Aggregate_By IS NOT NULL
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Aggregate By: ', @P_Aggregate_By, ';    ');

    INSERT INTO #beakeys
    (
		cost_group_id,
        project_employee_id,
        eor_employee_id,
        batch_id,
        pay_sheet_id,
        timecard_header_id,
        client_prod_job_num_id,
        is_features,
        aggregate_by,
        timecard_type
    )
    SELECT DISTINCT
		    ISNULL(proj.Cost_Group_Id,cl.Cost_Group_Id) AS cost_group_id,
           tch.Project_Employee_Id,
           cl_emp.Eor_Employee_Id,
           pb.Batch_Id,
           tch.Pay_Sheet_Id,
           tch.Timecard_Header_Id,
           ISNULL(cpjn.Client_Prod_Job_Num_Id, 0) AS Client_prod_job_num_id,
           CASE
               WHEN UPPER(RTRIM(LTRIM(tks.Set_Name))) = 'FEATURES' THEN
                   1
               ELSE
                   0
           END AS Is_features,
           CASE
               WHEN @P_Aggregate_By = 'Timecard' THEN
                   CAST(tch.Timecard_Header_Id AS VARCHAR)
               WHEN @P_Aggregate_By = 'Batch' THEN
                   CAST(pb.Batch_Id AS VARCHAR)
               WHEN @P_Aggregate_By = 'Invoice' THEN
                   CONVERT(VARCHAR, inv.Invoice_Num)
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   CONVERT(VARCHAR, ISNULL(cpjn.Client_Prod_Job_Num_Id, 0))
               WHEN @P_Aggregate_By = 'Project' THEN
                   proj.Proj_Name
               ELSE
                   CAST(tch.Timecard_Header_Id AS VARCHAR)
           END AS Aggregate_by,
           tc_type.Timecard_Type
    FROM CapsPay.Pa_Batch pb
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON pb.Batch_Id = tch.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Em_Project_Employee proj_emp
            ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
               AND proj_emp.Is_Deleted = 0
        INNER JOIN CapsPay.Em_Employee cl_emp
            ON proj_emp.Employee_Id = cl_emp.Employee_Id
               AND cl_emp.Is_Deleted = 0
        LEFT JOIN CapsPay.Ps_Pay_Sheet ps
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee emp
            ON COALESCE(ps.Eor_Employee_Id, cl_emp.Eor_Employee_Id) = emp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Invoice inv
            ON pb.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Invoice_Group ig
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn
            ON tch.Client_Prod_Job_Num_Id = cpjn.Client_Prod_Job_Num_Id
               AND cpjn.Is_Deleted = 0
        LEFT JOIN CapsPay.Su_Tracking_Key_Set tks
            ON COALESCE(proj.Tracking_Key_Set_Id, cl.Tracking_Key_Set_Id) = tks.Tracking_Key_Set_Id
               AND tks.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Tc_Timecard_Type tc_type
            ON tc_type.Timecard_Type_Id = tch.Timecard_Type_Id
               AND tc_type.Is_Deleted = 0
    WHERE (
              @P_Batch_Id_From IS NULL
              OR (pb.Batch_Id
          BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To
                 )
          )
          AND
          (
              @P_Invoice_Group_Id_From IS NULL
              OR (ig.Invoice_Group_Id
          BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To
                 )
          )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR (inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
                 )
          )
          AND
          (
              @P_Ssn_From IS NULL
              OR (cl_emp.Ssn
          BETWEEN @P_Ssn_From AND @P_Ssn_To
                 )
          )
          AND
          (
              @P_Client_Id IS NULL
              OR (cl.Client_Id IN
                  (
                      SELECT client_id FROM #tmp_client_id
                  )
                 )
          )
          AND
          (
              @P_Project_Id IS NULL
              OR (proj.Project_Id IN
                  (
                      SELECT project_id FROM #tmp_project_id
                  )
                 )
          )
          AND
          (
              @P_Client_Prod_Job_Num_Id IS NULL
              OR (cpjn.Prod_Job_Num IN
                  (
                      SELECT client_prod_job_num_id FROM #tmp_client_prod_job_num_id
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
          AND emp.Eor_Id = @P_Eor_Id
          AND pb.Is_Deleted = 0;

    SELECT gl.*,
           DENSE_RANK() OVER (PARTITION BY Occupation_Id,
                                           Work_Start_Date,
                                           Work_End_Date,
                                           Pay_Type_Id,
                                           Pay_Type,
                                           Pay_Type_Code
                              ORDER BY grossId
                             ) AS dup_tc
    INTO #tmp_gross_lines
    FROM
    (
        SELECT CONCAT('G', tcg.Timecard_Gross_Id) AS grossId,
               tch.Timecard_Header_Id,
               tcd.Timecard_Day_Id,
               tcg.Timecard_Gross_Id,
               ISNULL(tcg.Project_Employee_Id, tch.Project_Employee_Id) AS Project_Employee_Id,
               tch.Eor_Employee_Id,
               --isnull(tcg.contract_id, tch.contract_id) AS contract_id,
               COALESCE(tcg.Client_Prod_Job_Num_Id, tcd.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
               occ.Occupation_Id,
               sched_occ.Schedule_Occupation_Id,
               sched_occ.Occ_Code,
               sched_occ.[Description] AS occ_desc,
               COALESCE(tcg.Pay_Rate, tcd.Pay_Rate, tch.Pay_Rate) AS pay_rate,
               ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date,
               ISNULL(tcg.Work_End_Date, tcd.G_Date) AS Work_End_Date,
               CONCAT(tcg.Work_State,' - ', loc.Loc_Name) AS Work_State,
               tcg.Tk1_Val,
               tcg.Pay_Type_Code AS Pay_Type_Code,
               tcg.Pay_Type,
               tcg.G_Calc_Pay_Rate AS calc_rate,
               tcg.G_Hours AS pay_units,
               tcg.G_Gross AS pay_amount,
               tcg.Pay_Type_Id,
               tcg.Is_Deleted,
               0 AS tc_expense,
               loc.Zip
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #beakeys
                ON #beakeys.timecard_header_id = tch.Timecard_Header_Id
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tcd.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcd.Location_Id)
                   AND loc.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
        --Hourcard expenses with timecard day is null
        UNION ALL
        SELECT CONCAT('G', tcg.Timecard_Gross_Id) AS grossId,
               tch.Timecard_Header_Id,
               NULL AS timecard_day_id,
               tcg.Timecard_Gross_Id,
               ISNULL(tcg.Project_Employee_Id, tch.Project_Employee_Id) AS Project_Employee_Id,
               tch.Eor_Employee_Id,
               COALESCE(tcg.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
               occ.Occupation_Id,
               sched_occ.Schedule_Occupation_Id,
               sched_occ.Occ_Code,
               sched_occ.[Description] AS occ_desc,
               COALESCE(tcg.Pay_Rate, tch.Pay_Rate) AS pay_rate,
               tcg.Work_Start_Date AS Work_Start_Date,
               tcg.Work_End_Date AS Work_End_Date,
               CONCAT(tcg.Work_State,' - ', loc.Loc_Name)  AS Work_State,
               tcg.Tk1_Val,
               tcg.Pay_Type_Code AS Pay_Type_Code,
               tcg.Pay_Type,
               tcg.G_Calc_Pay_Rate AS calc_rate,
               tcg.G_Hours AS pay_units,
               tcg.G_Gross AS pay_amount,
               tcg.Pay_Type_Id,
               tcg.Is_Deleted,
               0 AS tc_expense,
               loc.Zip
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(tcg.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN #beakeys
                ON #beakeys.timecard_header_id = tch.Timecard_Header_Id
        WHERE tch.Is_Deleted = 0
              AND tcg.Timecard_Day_Id IS NULL
        --Expenses
        UNION ALL
        SELECT CONCAT('E', tce.Timecard_Expense_Id) AS grossId,
               tch.Timecard_Header_Id,
               NULL AS timecard_day_id,
               NULL AS timecard_gross_id,
               tch.Project_Employee_Id AS Project_Employee_Id,
               tch.Eor_Employee_Id,
               COALESCE(tce.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
               occ.Occupation_Id,
               sched_occ.Schedule_Occupation_Id,
               sched_occ.Occ_Code,
               sched_occ.[Description] AS occ_desc,
               tce.Expense_Rate AS pay_rate,
               tce.Expense_Date AS Work_Start_Date,
               tce.Expense_Date AS Work_End_Date,
               CONCAT(loc.Loc_State,' - ', loc.Loc_Name) AS work_state,
               tce.Tk1_Val,
               exp_def.Expense_Code AS Pay_Type_Code,
               exp_def.Am_Pay_Code AS Pay_type,
               tce.Expense_Rate AS calc_rate,
               tce.Expense_Quantity AS pay_units,
               tce.Expense_Amount AS pay_amount,
               tce.Pay_Type_Id,
               tce.Is_Deleted,
               1 AS tc_expense,
               loc.Zip
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = tch.Occupation_Id
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.As_Expense_Definition exp_def
                ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                   AND exp_def.Is_Deleted = 0
            INNER JOIN #beakeys
                ON #beakeys.timecard_header_id = tch.Timecard_Header_Id
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
        --Other Pay
        UNION ALL
        SELECT CONCAT('O', tco.Timecard_Other_Pay_Id) AS grossId,
               tch.Timecard_Header_Id,
               NULL AS timecard_day_id,
               NULL AS timecard_gross_id,
               tch.Project_Employee_Id AS Project_Employee_Id,
               tch.Eor_Employee_Id,
               tch.Client_Prod_Job_Num_Id AS Client_Prod_Job_Num_Id,
               occ.Occupation_Id,
               sched_occ.Schedule_Occupation_Id,
               sched_occ.Occ_Code,
               sched_occ.[Description] AS occ_desc,
               tco.Other_Pay_Rate AS pay_rate,
               tco.Other_Pay_Date AS Work_Start_Date,
               tco.Other_Pay_Date AS Work_End_Date,
               CONCAT(loc.Loc_State,' - ', loc.Loc_Name) AS work_state,
               tco.Tk1_Val,
               other_pay_def.Other_Pay_Code AS Pay_Type_Code,
               other_pay_def.Am_Pay_Code AS Pay_type,
               tco.Other_Pay_Rate AS calc_rate,
               tco.Other_Pay_Quantity AS pay_units,
               tco.Other_Pay_Total_Gross AS pay_amount,
               tco.Pay_Type_Id,
               tco.Is_Deleted,
               0 AS tc_expense,
               loc.Zip
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = tch.Occupation_Id
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = proj_loc.Location_Id
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def
                ON other_pay_def.Other_Pay_Definition_Id = tco.Other_Pay_Definition_Id
                   AND other_pay_def.Is_Deleted = 0
            INNER JOIN #beakeys
                ON #beakeys.timecard_header_id = tch.Timecard_Header_Id
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
    ) gl;

    CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
    ON #tmp_gross_lines (Timecard_Header_Id);

    /* as 1278 update Job title with expense job title */
    SELECT a.Timecard_Header_Id,
           a.Schedule_Occupation_Id,
           a.Occ_Code,
           a.occ_desc,
           a.Work_Start_Date
    INTO #tmp_gross_occ
    FROM
    (
        SELECT tch.Timecard_Header_Id,
               sched_occ.Schedule_Occupation_Id,
               sched_occ.Occ_Code,
               sched_occ.[Description] AS occ_desc,
               ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #beakeys
                ON #beakeys.timecard_header_id = tch.Timecard_Header_Id
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
        --Hourcard expenses with timecard day is null
        UNION ALL
        SELECT tch.Timecard_Header_Id,
               sched_occ.Schedule_Occupation_Id,
               sched_occ.Occ_Code,
               sched_occ.[Description] AS occ_desc,
               tcg.Work_Start_Date AS Work_Start_Date
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN #beakeys
                ON #beakeys.timecard_header_id = tch.Timecard_Header_Id
        WHERE tch.Is_Deleted = 0
              AND tcg.Timecard_Day_Id IS NULL
    ) a;

    UPDATE #tmp_gross_lines
    SET Schedule_Occupation_Id = g_exp.Schedule_Occupation_Id,
        Occ_Code = g_exp.Occ_Code,
        occ_desc = g_exp.occ_desc
    FROM #tmp_gross_lines g_lines
        INNER JOIN #tmp_gross_occ g_exp
            ON g_exp.Timecard_Header_Id = g_lines.Timecard_Header_Id
               AND g_exp.Work_Start_Date = g_lines.Work_Start_Date
    WHERE g_lines.tc_expense = 1;
    --  ---------------------------------
    --  transactions: earnings
    --  ---------------------------------

    INSERT INTO #beatx
    (
        timecard_header_id,
        work_state,
        zip,
        wcomp_type_code,
        occ_description,
        work_start_date,
        work_end_date,
        cost_code,
		cost_code_hdr,
		Cost_Group_Id,
		tk1_val,
        payment_type,
        pay_units,
        calc_rate,
        pay_amount
    )
    SELECT #beakeys.timecard_header_id,
           Tcg.Work_State,
           Tcg.Zip,
           Sched_occ.Wcomp_Type_Code,
           COALESCE(Sched_occ.[Description], '') AS Occ_description,
           Tcg.Work_Start_Date AS Work_start_date,
           Tcg.Work_End_Date AS Work_end_date,
           COALESCE(tcga.Tk1_Val, Tcg.Tk1_Val, '') AS Cost_code,
		   '' AS Cost_code_hdr,
		   '' AS Cost_Group_Id,
		   Tcg.Tk1_Val,
           IIF(
               @P_Report_Id IN ( 2, 3 )
               AND #beakeys.timecard_type = 'HRC',
               Pt.Pay_Type,
               COALESCE(Tcg.Pay_Type_Code, Pt.Pay_Type)) AS payment_type,
           SUM(IIF(@P_Report_Id IN ( 2, 3 ) AND Pt.Is_Show_Hours = 1, 0, COALESCE(tcga.Split_Hours, Tcg.pay_units, 0))) AS pay_units,
           Tcg.calc_rate,
           SUM(COALESCE(tcga.Split_Gross, Tcg.pay_amount, 0)) AS Pay_amount
    FROM #beakeys
        INNER JOIN #tmp_gross_lines Tcg
            ON #beakeys.timecard_header_id = Tcg.Timecard_Header_Id
               AND Tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Pay_Type Pt
            ON Tcg.Pay_Type_Id = Pt.Pay_Type_Id
               AND Pt.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation Sched_occ
            ON Tcg.Schedule_Occupation_Id = Sched_occ.Schedule_Occupation_Id
               AND Sched_occ.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num Cpjn
            ON Tcg.Client_Prod_Job_Num_Id = Cpjn.Client_Prod_Job_Num_Id
               AND Cpjn.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Gross_Alloc tcga
            ON tcga.Timecard_Gross_Id = Tcg.Timecard_Gross_Id
               AND tcga.Is_Deleted = 0
    WHERE (
              @P_Client_Prod_Job_Num_Id IS NULL
              OR Cpjn.Prod_Job_Num IN
                 (
                     SELECT client_prod_job_num_id FROM #tmp_client_prod_job_num_id
                 )
          )
    GROUP BY #beakeys.timecard_header_id,
             Tcg.Work_State,
             Tcg.Zip,
             Sched_occ.Wcomp_Type_Code,
             COALESCE(Sched_occ.[Description], ''),
             Tcg.Work_Start_Date,
             Tcg.Work_End_Date,
			 Tcg.Tk1_Val,
             COALESCE(tcga.Tk1_Val, Tcg.Tk1_Val, ''),
             IIF(
                 @P_Report_Id IN ( 2, 3 )
                 AND #beakeys.timecard_type = 'HRC',
                 Pt.Pay_Type,
                 COALESCE(Tcg.Pay_Type_Code, Pt.Pay_Type)),
             Tcg.calc_rate;

			 
			UPDATE bkt
			SET bkt.Cost_code_hdr=cdg.Description 
			FROM #beatx bkt
		 JOIN CapsPay.Cc_Cost_Group ccg
			ON ccg.Cost_Group_Id = bkt.cost_group_id 
				AND ccg.Is_Deleted=0
		 JOIN CapsPay.Cc_Cost_Group_Detail cdg 
			ON cdg.Cost_Group_Id = ccg.Cost_Group_Id  
				AND cdg.Is_Deleted=0
		INNER JOIN CapsPay.Cc_Cost_Code cc 
			ON cc.Tk1_Val = bkt.Tk1_Val  AND cc.Cost_Code_Id = cdg.Cost_Code_Id
				AND cc.Is_Deleted=0


    --  ----------------------
    --  transactions: deductions
    --  ----------------------
    --  Regular
    INSERT INTO #beatx
    (
        timecard_header_id,
        work_start_date,
        work_end_date,
        cost_code,
        payment_type,
        pay_amount
    )
    SELECT #beakeys.timecard_header_id,
           NULL,
           NULL,
           IIF(@P_Report_Id = 3,
               CONCAT(   CASE
                             WHEN ISNULL(ded.Tk3_Val, '') > '' THEN
                                 ded.Tk3_Val
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk2_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk2_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk1_Val, '') = '' THEN
                                 ''
                             ELSE
                                 CONCAT(' | ', ISNULL(ded.Tk1_Val, ''))
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk4_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk4_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk5_Val, '') > '' THEN
                                 CONCAT(' |', ded.Tk5_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk6_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk6_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk7_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk7_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk8_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk8_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk9_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk9_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk10_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk10_Val)
                             ELSE
                                 ''
                         END
                     ),
               CONCAT(   CASE
                             WHEN ded.Tk1_Val = '' THEN
                                 ''
                             ELSE
                                 ISNULL(ded.Tk1_Val, '')
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk2_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk2_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk3_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk3_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk4_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk4_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk5_Val, '') > '' THEN
                                 CONCAT(' |', ded.Tk5_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk6_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk6_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk7_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk7_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk8_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk8_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk9_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk9_Val)
                             ELSE
                                 ''
                         END,
                         CASE
                             WHEN ISNULL(ded.Tk10_Val, '') > '' THEN
                                 CONCAT(' | ', ded.Tk10_Val)
                             ELSE
                                 ''
                         END
                     )) AS Cost_code,
           ded_type.Deduction_Type AS Payment_type,
           SUM(ISNULL(ded.Amount, 0)) AS Pay_amount
    FROM #beakeys
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON #beakeys.timecard_header_id = tch.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Deduction ded
            ON tch.Timecard_Header_Id = ded.Timecard_Header_Id
               AND ded.Is_Deleted = 0
               AND ded.Is_Not_Taken = 0
        INNER JOIN CapsPay.Pr_Deduction_Type ded_type
            ON ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
               AND ded_type.Is_Deleted = 0
    GROUP BY #beakeys.timecard_header_id,
             IIF(@P_Report_Id = 3,
                 CONCAT(   CASE
                               WHEN ISNULL(ded.Tk3_Val, '') > '' THEN
                                   ded.Tk3_Val
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk2_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk2_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk1_Val, '') = '' THEN
                                   ''
                               ELSE
                                   CONCAT(' | ', ISNULL(ded.Tk1_Val, ''))
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk4_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk4_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk5_Val, '') > '' THEN
                                   CONCAT(' |', ded.Tk5_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk6_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk6_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk7_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk7_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk8_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk8_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk9_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk9_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk10_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk10_Val)
                               ELSE
                                   ''
                           END
                       ),
                 CONCAT(   CASE
                               WHEN ded.Tk1_Val = '' THEN
                                   ''
                               ELSE
                                   ISNULL(ded.Tk1_Val, '')
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk2_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk2_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk3_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk3_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk4_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk4_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk5_Val, '') > '' THEN
                                   CONCAT(' |', ded.Tk5_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk6_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk6_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk7_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk7_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk8_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk8_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk9_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk9_Val)
                               ELSE
                                   ''
                           END,
                           CASE
                               WHEN ISNULL(ded.Tk10_Val, '') > '' THEN
                                   CONCAT(' | ', ded.Tk10_Val)
                               ELSE
                                   ''
                           END
                       )),
             ded_type.Deduction_Type
    HAVING SUM(ISNULL(ded.Amount, 0)) != 0;

    --  Garnishments
    INSERT INTO #beatxgartrust
    (
        timecard_header_id,
        work_start_date,
        work_end_date,
        cost_code,
        payment_type,
        pay_amount
    )
    SELECT #beakeys.timecard_header_id,
           NULL,
           NULL,
           '' AS Cost_code,
           CONCAT(
                     garn_type.Garnishment_Type,
                     ISNULL(
                               CONCAT(
                                         ' - ',
                                         CASE
                                             WHEN COALESCE(eo_garn.Case_Identifier, eo_garn.Order_Identifier) = '' THEN
                                                 NULL
                                             ELSE
                                                 COALESCE(eo_garn.Case_Identifier, eo_garn.Order_Identifier)
                                         END
                                     ),
                               ''
                           )
                 ) AS Payment_type,
           SUM(ISNULL(pd.Amount, 0)) AS Pay_amount
    FROM #beakeys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #beakeys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Deduction pd
            ON ps.Pay_Sheet_Id = pd.Pay_Sheet_Id
               AND pd.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eo_garn
            ON pd.Eor_Employee_Garnishment_Id = eo_garn.Eor_Employee_Garnishment_Id
               AND eo_garn.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Garnishment_Type garn_type
            ON garn_type.Garnishment_Type_Id = eo_garn.Garnishment_Type_Id
               AND garn_type.Is_Deleted = 0
    GROUP BY #beakeys.project_employee_id,
             #beakeys.pay_sheet_id,
             #beakeys.timecard_header_id,
             CONCAT(
                       garn_type.Garnishment_Type,
                       ISNULL(
                                 CONCAT(
                                           ' - ',
                                           CASE
                                               WHEN COALESCE(eo_garn.Case_Identifier, eo_garn.Order_Identifier) = '' THEN
                                                   NULL
                                               ELSE
                                                   COALESCE(eo_garn.Case_Identifier, eo_garn.Order_Identifier)
                                           END
                                       ),
                                 ''
                             )
                   );

    --  Trust Funds
    INSERT INTO #beatxgartrust
    (
        timecard_header_id,
        work_start_date,
        work_end_date,
        cost_code,
        payment_type,
        pay_amount
    )
    SELECT #beakeys.timecard_header_id,
           NULL,
           NULL,
           '' AS Cost_code,
           CONCAT(
                     'Trust Fund',
                     ISNULL(CONCAT(   ' - ',
                                      CASE
                                          WHEN COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name) = '' THEN
                                              NULL
                                          ELSE
                                              COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name)
                                      END
                                  ),
                            ''
                           )
                 ) AS Payment_type,
           SUM(ISNULL(pd.Amount, 0)) AS Pay_amount
    FROM #beakeys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #beakeys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Deduction pd
            ON ps.Pay_Sheet_Id = pd.Pay_Sheet_Id
               AND pd.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund emp_mtf
            ON pd.Eor_Employee_Minor_Trust_Fund_Id = emp_mtf.Eor_Employee_Minor_Trust_Fund_Id
               AND emp_mtf.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Vendor vendor
            ON emp_mtf.Pr_Vendor_Id = vendor.Pr_Vendor_Id
        LEFT JOIN CapsPay.Pr_Vendor vendor2
            ON emp_mtf.Pr_Vendor2_Id = vendor2.Pr_Vendor_Id
    GROUP BY #beakeys.timecard_header_id,
             CONCAT(
                       'Trust Fund',
                       ISNULL(CONCAT(   ' - ',
                                        CASE
                                            WHEN COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name) = '' THEN
                                                NULL
                                            ELSE
                                                COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name)
                                        END
                                    ),
                              ''
                             )
                   );

    INSERT INTO #beatx
    (
        timecard_header_id,
        work_start_date,
        work_end_date,
        cost_code,
        payment_type,
        pay_amount
    )
    SELECT MAX(timecard_header_id) AS Timecard_header_id,
           NULL,
           NULL,
           '' AS Cost_code,
           payment_type,
           pay_amount
    FROM #beatxgartrust
    GROUP BY pay_sheet_id,
             project_employee_id,
             sort_order,
             payment_type,
             pay_amount;


    --	aggregates
    INSERT INTO #beaagg
    SELECT Aggregate_by,
           MAX(Proj_name) AS Proj_name,
           MAX(Batches) AS Batches
    FROM
    (
        SELECT DISTINCT
               CASE
                   WHEN @P_Aggregate_By = 'Timecard' THEN
                       CAST(keys.timecard_header_id AS CHAR)
                   WHEN @P_Aggregate_By = 'Batch' THEN
                       CAST(pb.Batch_Id AS CHAR)
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                       CONVERT(VARCHAR, inv.Invoice_Num)
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                       CONVERT(VARCHAR, keys.client_prod_job_num_id)
                   WHEN @P_Aggregate_By = 'Project' THEN
                       proj.Proj_Name
                   ELSE
                       CAST(keys.timecard_header_id AS CHAR)
               END AS Aggregate_by,
               CASE
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                       REPLACE((STUFF(
                                         (
                                             SELECT DISTINCT
                                                    CONCAT(',', proj1.Proj_Name)
                                             FROM #beakeys keys1
                                                 INNER JOIN CapsPay.Pa_Batch batch1
                                                     ON keys1.batch_id = batch1.Batch_Id
                                                        AND batch1.Is_Deleted = 0
                                                 INNER JOIN CapsPay.Cl_Project proj1
                                                     ON batch1.Project_Id = proj1.Project_Id
                                                        AND proj1.Is_Deleted = 0
                                             WHERE keys1.client_prod_job_num_id = keys.client_prod_job_num_id
                                             ORDER BY CONCAT(',', proj1.Proj_Name)
                                             FOR XML PATH(''), TYPE
                                         ).value('.', 'NVARCHAR(MAX)'),
                                         1,
                                         1,
                                         ''
                                     )
                               ),
                               '&amp;',
                               '&'
                              )
                   ELSE
                       REPLACE((STUFF(
                                         (
                                             SELECT DISTINCT
                                                    CONCAT(',', proj1.Proj_Name)
                                             FROM CapsPay.Cl_Project proj1
                                             WHERE pb.Project_Id = proj1.Project_Id
                                                   AND proj1.Is_Deleted = 0
                                             ORDER BY CONCAT(',', proj1.Proj_Name)
                                             FOR XML PATH(''), TYPE
                                         ).value('.', 'NVARCHAR(MAX)'),
                                         1,
                                         1,
                                         ''
                                     )
                               ),
                               '&amp;',
                               '&'
                              )
               END AS Proj_name,
               CASE
                   WHEN @P_Aggregate_By = 'Timecard'
                        OR @P_Aggregate_By = 'Batch'
                        OR @P_Aggregate_By = 'Invoice' THEN
                       STUFF(
                                (
                                    SELECT DISTINCT
                                           CONCAT(',', batch1.Batch_Id)
                                    FROM CapsPay.Pa_Batch batch1
                                    WHERE keys.batch_id = batch1.Batch_Id
                                          AND batch1.Is_Deleted = 0
                                    ORDER BY CONCAT(',', batch1.Batch_Id)
                                    FOR XML PATH(''), TYPE
                                ).value('.', 'NVARCHAR(MAX)'),
                                1,
                                1,
                                ''
                            )
                   ELSE
                       ''
               END AS Batches
        FROM #beakeys keys
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = keys.timecard_header_id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON tch.Batch_Id = pb.Batch_Id
                   AND pb.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Invoice inv
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON pb.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cl
                ON proj.Client_Id = cl.Client_Id
            LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr
                ON cl.Client_Id = clAddr.Client_Id
                   AND clAddr.Addr_Type = 'P'
                   AND clAddr.Is_Deleted = 0
    ) AS a
    GROUP BY a.Aggregate_by
    ORDER BY a.Aggregate_by;

    --
    --  Final resultset
    --
    -- CREATE TEMPORARY TABLE BEArs


    SELECT DISTINCT
           proj_name AS Proj_Name,
           #beaagg.[batches] AS batches,
           emp_keys.Eor_Employee_Id AS ideor_employee,
           emp_keys.Eor_Last_Name,
           emp_keys.Eor_First_Name,
           CASE
               WHEN LEN(ISNULL(emp_keys.Eor_Ssn, '')) > 8 THEN
                   STUFF((STUFF(emp_keys.Eor_Ssn, 4, 0, '-')), 7, 0, '-')
               ELSE
                   emp_keys.Eor_Ssn
           END AS SSN,
           Eor_Ssn_Masked AS SSN_masked,
           emp_keys.Am_Employee_Num AS employee_number,
           loan_out.Corp_Name AS corp_name,
           #beatx.work_start_date AS work_start_date,
           #beatx.work_end_date AS work_end_date,
           #beatx.work_state,
           #beatx.zip,
           #beatx.loc_code,
           #beatx.loc_name AS loc_name,
           #beatx.occ_description AS occ_description,
           CASE
               WHEN #beakeys.is_features = 1
                    AND #beatx.tx_type = 1 THEN
                   ''
               ELSE
                   #beatx.cost_code
           END AS cost_code,
		   cost_code_hdr,
           #beatx.payment_type,
           #beatx.pay_units AS pay_units,
           #beatx.calc_rate,
           #beatx.pay_amount AS pay_amount,
           tch.Timecard_Header_Id
    INTO #tmp_details
    FROM #beakeys
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = #beakeys.timecard_header_id
               AND tch.Is_Deleted = 0
        INNER JOIN #beaagg
            ON #beaagg.aggregate_by = #beakeys.aggregate_by
        INNER JOIN CapsPay.vw_employee_keys emp_keys
            ON emp_keys.Project_Employee_Id = tch.Project_Employee_Id
        INNER JOIN CapsPay.Eo_Eor_Employee_Master em_master
            ON em_master.Eor_Employee_Master_Id = emp_keys.Eor_Employee_Master_Id
               AND em_master.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee emp
            ON emp_keys.Eor_Employee_Id = emp.Eor_Employee_Id
        INNER JOIN CapsPay.Aa_Employee_Type emp_type
            ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out
            ON emp.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
               AND emp_type.Employee_Type_Id = 2
        LEFT JOIN #beatx
            ON #beakeys.timecard_header_id = #beatx.timecard_header_id;

			
    SELECT DENSE_RANK() OVER (ORDER BY Eor_Last_Name, Eor_First_Name, SSN) AS rownum,
           Proj_Name,
           batches,
           ideor_employee,
           Eor_Last_Name,
           Eor_First_Name,
           SSN,
           SSN_masked,
           employee_number,
           corp_name,
		   cost_code_hdr,
           CONVERT( DATE,work_start_date) AS work_start_date,
           CONVERT(DATE,work_end_date) AS work_end_date,
           work_state,
           zip,
           occ_description,
           cost_code,
           payment_type,
           SUM(ISNULL(pay_units, 0)) AS pay_units,
           calc_rate,
           SUM(ISNULL(pay_amount, 0)) AS pay_amount
    INTO #tmp_sum_results
    FROM #tmp_details
    GROUP BY Proj_Name,
             batches,
             ideor_employee,
             Eor_Last_Name,
             Eor_First_Name,
             SSN,
             SSN_masked,
             employee_number,
             corp_name,
			 cost_code_hdr,
             work_start_date,
             work_end_date,
             work_state,
             zip,
             occ_description,
             cost_code,
             payment_type,
             calc_rate
    ORDER BY rownum,
             work_start_date;

    
    SELECT rownum,
           SUM(pay_amount) AS subtotal
    INTO #tmpsubtotal
    FROM #tmp_sum_results
    GROUP BY rownum;
   
    CREATE TABLE #tmp_Pre_total
    (
        rownum INT,
        Proj_Name VARCHAR(45),
        Eor_Last_Name VARCHAR(50),
        Eor_First_Name VARCHAR(50),
        SSN_masked VARCHAR(20),
		SSN VARCHAR(20),
        batches VARCHAR(15),
        work_state VARCHAR(100),
        zip VARCHAR(10),
        occ_description VARCHAR(255),
        cost_code VARCHAR(50),
        cost_code_hdr VARCHAR(250),
        work_start_date VARCHAR(50),
        work_end_date VARCHAR(50),
        payment_type VARCHAR(50),
        units VARCHAR(25),
        pay_rate VARCHAR(25),
        wages VARCHAR(100),
		[subtotals] VARCHAR(50) 
    );
    INSERT INTO #tmp_Pre_total
    SELECT t1.rownum,
           Proj_Name,
           Eor_Last_Name,
           Eor_First_Name,
           SSN_masked,
		   ssn,
           batches,
           work_state,
           zip,
           occ_description,
           cost_code,
           t1.cost_code_hdr,
           CONVERT(VARCHAR,work_start_date),
           CONVERT(varchar,work_end_date),
           payment_type,
           CONVERT(VARCHAR, pay_units) AS units,
           CONVERT(VARCHAR, calc_rate) AS pay_rate,
           pay_amount AS wages,
		   '' 
    FROM #tmp_sum_results t1;
    --ORDER BY t1.rownum;

    INSERT INTO #tmp_Pre_total
    SELECT rownum,
           '' AS Proj_Name,
           '' AS Eor_Last_Name,
           '' AS Eor_First_Name,
           '' AS SSN_masked,
		   '' AS SSN,
           '' AS batches,
           '' AS work_state,
           '' AS zip,
           '' AS occ_description,
           '' AS cost_code,
           '' AS cost_code_hdr,
           '' AS work_start_date,
           '' AS work_end_date,
           '' AS payment_type,
           '' AS units,
           '' AS pay_rate,
           subtotal AS wages,
		   'Subtotal'
    FROM #tmpsubtotal
    ORDER BY rownum ASC;
	DROP TABLE IF EXISTS  #tmp_result
	
	CREATE TABLE #tmp_result
	(RECORDNUM INT,
	rownum INT,
        Proj_Name VARCHAR(45),
        Eor_Last_Name VARCHAR(50),
        Eor_First_Name VARCHAR(50),
		SSN VARCHAR(20),
        batches VARCHAR(15),
        work_state VARCHAR(100),
        zip VARCHAR(10),
        occ_description VARCHAR(255),
        cost_code VARCHAR(50),
		cost_code_hdr VARCHAR(250),
        work_start_date VARCHAR(50),
        work_end_date VARCHAR(50),
        payment_type VARCHAR(50),
        units VARCHAR(25),
        pay_rate VARCHAR(25),
        wages VARCHAR(100),
		[subtotals] VARCHAR(50) 
	)
	INSERT INTO #tmp_result
	SELECT DENSE_RANK()OVER( ORDER BY rownum,subtotals ) AS RECORDNUM,
	rownum,
    Proj_Name ,
    Eor_Last_Name ,
    Eor_First_Name ,
     SSN  ,
    batches ,
    work_state ,
    zip ,
    occ_description ,
    cost_code ,
	cost_code_hdr,
    work_start_date ,
    work_end_date ,
    payment_type ,
    units ,
    pay_rate,
    wages ,
	subtotals 	
    FROM #tmp_Pre_total
	ORDER BY RECORDNUM
	

	DROP TABLE IF EXISTS #tExport;
      CREATE TABLE #tExport
      (
          rec_id BIGINT IDENTITY NOT NULL,
          record_order INT,
          data_record VARCHAR(MAX),
          PRIMARY KEY (rec_id)
      );
      INSERT #tExport
      SELECT 1 AS Record_order,
             CONCAT(
                       'Project Name',
                       @V_Delimiter,
                       'Last Name',
                       @V_Delimiter,
                       'First Name',
                       @V_Delimiter,
                       'SSN',
                       @V_Delimiter,
                       'Batch Num',
                       @V_Delimiter,
                       'Work Loc',
                       @V_Delimiter,
                       'Work ZIP',
                       @V_Delimiter,
                       'Title',
                       @V_Delimiter,
                       'Cost Code',
					   @V_Delimiter,
                       'Cost Code Description',
                       @V_Delimiter,
                       'Work Start Date',
                       @V_Delimiter,
                       'Work End Dates',
                       @V_Delimiter,
                       'Pay Type Description',
                       @V_Delimiter,
                       'Units',
                       @V_Delimiter,
                       'Pay rate',
                       @V_Delimiter,
                       'Wages',
                       @V_Delimiter,
                       ' '
                   );
      
      
      INSERT #tExport
      SELECT 2 AS Record_order,
             CONCAT(
                       REPLACE(Proj_Name, ',', ' '),
                       @V_Delimiter,
                       REPLACE(Eor_Last_Name, ',', ' '),
                       @V_Delimiter,
                       REPLACE(Eor_First_Name, ',', ' '),
                       @V_Delimiter,
                       REPLACE(SSN, ',', ' '),
                       @V_Delimiter,
                       REPLACE(batches, ',', ' '),
                       @V_Delimiter,
                       REPLACE(work_state, ',', ' '),
                       @V_Delimiter,
                       REPLACE(zip, ',', ' '),
                       @V_Delimiter,
                       REPLACE(occ_description, ',', ' '),
                       @V_Delimiter,
                       REPLACE(cost_code, ',', ' '),
					   @V_Delimiter,
                       REPLACE(cost_code_hdr, ',', ' '),
                       @V_Delimiter,
                       REPLACE(work_start_date, ',', ' '),
                       @V_Delimiter,
                       REPLACE(work_end_date, ',', ' '),
                       @V_Delimiter,
                       REPLACE(payment_type, ',', ' '),
                       @V_Delimiter,
                       units,
                       @V_Delimiter,
                       pay_rate,
                       @V_Delimiter,
                       wages,
                       @V_Delimiter,
                       subtotals
                   )
      FROM #tmp_result
      ORDER BY RECORDNUM;
      SELECT data_record
      FROM #tExport
      ORDER BY record_order,
               rec_id;
	  


      DROP TABLE IF EXISTS #beakeys;
      DROP TABLE IF EXISTS #beatx;
      DROP TABLE IF EXISTS #beatxgartrust;
      DROP TABLE IF EXISTS #beaagg;
      DROP TABLE IF EXISTS #tmp_results;
      DROP TABLE IF EXISTS #tmp_client_id;
      DROP TABLE IF EXISTS #tmp_project_id;
      DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
      DROP TABLE IF EXISTS #tmp_gross_lines;
      DROP TABLE IF EXISTS #tmp_gross_occ;
	  DROP TABLE IF EXISTS #tmp_details;
	  DROP TABLE IF EXISTS #tmp_sum_results;
	  DROP TABLE IF EXISTS #tmp_Pre_total;
	  DROP TABLE IF EXISTS #tmpsubtotal;
	  DROP TABLE IF EXISTS #tmp_pre_results;
	  DROP TABLE IF EXISTS  #tmp_result;
	  
	  
END;
GO