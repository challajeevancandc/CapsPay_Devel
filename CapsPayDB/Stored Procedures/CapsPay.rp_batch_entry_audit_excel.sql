SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_batch_entry_audit_excel]
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
    @P_Invoice_Group_Id_From BIGINT,
    @P_Invoice_Group_Id_To BIGINT,
    @P_Invoice_Num_From BIGINT,
    @P_Invoice_Num_To BIGINT,
    @P_Batch_Id_From BIGINT,
    @P_Batch_Id_To BIGINT,
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Ssn_From VARCHAR(10),
    @P_Ssn_To VARCHAR(10),
    @P_Aggregate_By VARCHAR(50),
    @P_RadioButton VARCHAR(100),
    @P_PrintParams VARCHAR(20),
    @P_Rpt_Fmt VARCHAR(50),
    @P_User_Id VARCHAR(50),
    @P_Eor_Id VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    --  variables
    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @V_Batch_Count INT;
    DECLARE @V_Delimiter VARCHAR(10) = ',';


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

    IF @P_Batch_Id_From IS NOT NULL
       AND @P_Batch_Id_To IS NULL
        SET @P_Batch_Id_To = @P_Batch_Id_From;

    IF @P_Invoice_Group_Id_From IS NOT NULL
       AND @P_Invoice_Group_Id_To IS NULL
        SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;

    IF @P_Invoice_Num_From IS NOT NULL
       AND @P_Invoice_Num_To IS NULL
        SET @P_Invoice_Num_To = @P_Invoice_Num_From;

    IF @P_Ssn_From IS NOT NULL
       AND @P_Ssn_To IS NULL
        SET @P_Ssn_To = @P_Ssn_From;

    IF @P_Invoice_Date_From IS NOT NULL
       AND @P_Invoice_Date_To IS NULL
        SET @P_Invoice_Date_To = @P_Invoice_Date_From;

    DROP TABLE IF EXISTS #beakeys;
    DROP TABLE IF EXISTS #beatx;
    DROP TABLE IF EXISTS #tmp_client_id;
    DROP TABLE IF EXISTS #tmp_project_id;
    DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
    DROP TABLE IF EXISTS #tmp_gross_lines;
    DROP TABLE IF EXISTS #tmp_total;
    DROP TABLE IF EXISTS #tmp_details;
    DROP TABLE IF EXISTS #tmp_sum_results;
    DROP TABLE IF EXISTS #tmp_Pre_total;
    DROP TABLE IF EXISTS #tmpsubtotal;
    DROP TABLE IF EXISTS #tmp_pre_results;
    DROP TABLE IF EXISTS #tmp_result;

    CREATE TABLE #beakeys
    (
        cost_group_id INT,
        Proj_Name VARCHAR(45),
        project_employee_id INT,
        eor_employee_id INT,
        batch_id BIGINT,
        pay_sheet_id BIGINT,
        timecard_header_id BIGINT,
        client_prod_job_num_id INT,
		tracking_key_set_id  SMALLINT
    );

    CREATE TABLE #beatx
    (
        timecard_header_id BIGINT,
        work_state VARCHAR(100),
        zip VARCHAR(10),
        occ_description VARCHAR(255),
        work_start_date DATETIME,
        work_end_date DATETIME,
		tracking_key_set VARCHAR(MAX),
        cost_code VARCHAR(50),
        cost_code_hdr VARCHAR(250),
        Cost_Group_Id INT,
        tk1_val VARCHAR(20),
        payment_type VARCHAR(100),
        pay_units DECIMAL(31, 2),
        calc_rate DECIMAL(20, 6),
        pay_amount DECIMAL(20, 2),
        ded_type VARCHAR(20),
        ded_amount DECIMAL(18, 2),
        Union_Id VARCHAR(20),
		Tkset1 VARCHAR(255),
		Tkset2 VARCHAR(255),		
		Tkset3 VARCHAR(255),
		Tkset4 VARCHAR(255),
		Tkset5 VARCHAR(255),
		Tkset6 VARCHAR(255),
		Tkset7 VARCHAR(255),
		Tkset8 VARCHAR(255),
		Tkset9 VARCHAR(255),
		Tkset10 VARCHAR(255)



    );
    CREATE TABLE #tmp_client_prod_job_num_id
    (
        client_prod_job_num_id VARCHAR(15)
    );

    SET @Sql
        = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
          + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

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

    INSERT INTO #beakeys
    (
        cost_group_id,
        Proj_Name,
        project_employee_id,
        eor_employee_id,
        batch_id,
        pay_sheet_id,
        timecard_header_id,
        client_prod_job_num_id,
		tracking_key_set_id
    )
    SELECT DISTINCT
           ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) AS cost_group_id,
           proj.Proj_Name,
           tch.Project_Employee_Id,
           cl_emp.Eor_Employee_Id,
           pb.Batch_Id,
           tch.Pay_Sheet_Id,
           tch.Timecard_Header_Id,
           ISNULL(cpjn.Client_Prod_Job_Num_Id, 0) AS Client_prod_job_num_id,
		   isnull(Proj.tracking_key_set_id, Cl.tracking_key_set_id) AS Tracking_key_set_id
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
        LEFT JOIN  Capspay.Su_Tracking_Key_Set tks 
	        ON COALESCE(Proj.tracking_key_set_id, Cl.tracking_key_set_id) = Tks.tracking_key_set_id 
            AND tks.Is_Deleted = 0

    WHERE (
              @P_Batch_Id_From IS NULL
              OR
              (
                  pb.Batch_Id >= @P_Batch_Id_From
                  AND pb.Batch_Id <= @P_Batch_Id_To
              )
          )
          AND
          (
              @P_Invoice_Group_Id_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_Id_To
              )
          )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR
              (
                  inv.Invoice_Num >= @P_Invoice_Num_From
                  AND inv.Invoice_Num <= @P_Invoice_Num_To
              )
          )
          AND
          (
              @P_Ssn_From IS NULL
              OR
              (
                  cl_emp.Ssn >= @P_Ssn_From
                  AND cl_emp.Ssn <= @P_Ssn_To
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
           DENSE_RANK() OVER (PARTITION BY Work_Start_Date,
                                           Work_End_Date,
                                           Pay_Type_Code
                              ORDER BY grossId
                             ) AS dup_tc
    INTO #tmp_gross_lines
    FROM
    (
        SELECT CONCAT('G', tcg.Timecard_Gross_Id) AS grossId,
               tch.Timecard_Header_Id,
               tcg.Timecard_Gross_Id,
               ISNULL(tcg.Project_Employee_Id, tch.Project_Employee_Id) AS Project_Employee_Id,
               COALESCE(tcg.Client_Prod_Job_Num_Id, tcd.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
               sched_occ.Schedule_Occupation_Id,
               ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date,
               ISNULL(tcg.Work_End_Date, tcd.G_Date) AS Work_End_Date,
               CONCAT(tcg.Work_State, ' - ', loc.Loc_Name) AS Work_State,
               tcg.Tk1_Val,
               tcg.Pay_Type AS Pay_Type_Code,
               tcg.G_Calc_Pay_Rate AS calc_rate,
               tcg.G_Hours AS pay_units,
               tcg.G_Gross AS pay_amount,
               proj_loc.Zip,
               tcg.Pay_Type_Id,
               ax.Union_Id,
			   CASE WHEN ISNULL(Tks.tk1_name, '') = '' THEN '' ELSE CONCAT(Tks.tk1_name, ':', COALESCE(NULLIF(tcga.tk1_val, ''), tcg.tk1_val)) END  AS Tkset1,
			   CASE WHEN ISNULL(Tks.tk2_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk2_name, ':', COALESCE(NULLIF(tcga.tk2_val, ''), tcg.tk2_val)) END  AS Tkset2,
               CASE WHEN ISNULL(Tks.tk3_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk3_name, ':', COALESCE(NULLIF(tcga.tk3_val, ''), tcg.tk3_val)) END AS Tkset3,
			   CASE WHEN ISNULL(Tks.tk4_name, '') = '' THEN '' ELSE CONCAT(Tks.tk4_name, ':', COALESCE(NULLIF(tcga.tk4_val, ''), tcg.tk4_val)) END AS Tkset4,
			   CASE WHEN ISNULL(Tks.tk5_name, '') = '' THEN '' ELSE CONCAT(Tks.tk5_name, ':', COALESCE(NULLIF(tcga.tk5_val, ''), tcg.tk5_val)) END AS Tkset5,
			   CASE WHEN ISNULL(Tks.tk6_name, '') = '' THEN '' ELSE CONCAT(Tks.tk6_name, ':', COALESCE(NULLIF(tcga.tk6_val, ''), tcg.tk6_val)) END  AS Tkset6,
			   CASE WHEN ISNULL(Tks.tk7_name, '') = '' THEN '' ELSE CONCAT(Tks.tk7_name, ':', COALESCE(NULLIF(tcga.tk7_val, ''), tcg.tk7_val)) END AS Tkset7,
			   CASE WHEN ISNULL(Tks.tk8_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk8_name, ':', COALESCE(NULLIF(tcga.tk8_val, ''), tcg.tk8_val)) END AS Tkset8,
			   CASE WHEN ISNULL(Tks.tk9_name, '') = '' THEN '' ELSE CONCAT(Tks.tk9_name, ':', COALESCE(NULLIF(tcga.tk9_val, ''), tcg.tk9_val)) END AS Tkset9,
			   CASE WHEN ISNULL(Tks.tk10_name, '') = '' THEN '' ELSE CONCAT(Tks.tk10_name, ':', COALESCE(NULLIF(tcga.tk10_val, ''), tcg.tk10_val)) END AS Tkset10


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
            INNER JOIN CapsPay.Ax_Union_Local ax
                ON ax.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                   AND ax.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(tcg.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
              LEFT JOIN  Capspay.Su_Tracking_Key_Set Tks
			   ON #beakeys.tracking_key_set_id = Tks.tracking_key_set_id 
			   AND tks.Is_Deleted = 0

			  LEFT JOIN  CapsPay.tc_timecard_gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                         AND tcga.is_deleted = 0
        WHERE tch.Is_Deleted = 0
        --Hourcard expenses with timecard day is null
        UNION ALL
        SELECT CONCAT('G', tcg.Timecard_Gross_Id) AS grossId,
               tch.Timecard_Header_Id,
               tcg.Timecard_Gross_Id,
               ISNULL(tcg.Project_Employee_Id, tch.Project_Employee_Id) AS Project_Employee_Id,
               COALESCE(tcg.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
               sched_occ.Schedule_Occupation_Id,
               tcg.Work_Start_Date AS Work_Start_Date,
               tcg.Work_End_Date AS Work_End_Date,
               CONCAT(tcg.Work_State, ' - ', loc.Loc_Name) AS Work_State,
               tcg.Tk1_Val,
               tcg.Pay_Type AS Pay_Type_Code,
               tcg.G_Calc_Pay_Rate AS calc_rate,
               tcg.G_Hours AS pay_units,
               tcg.G_Gross AS pay_amount,
               proj_loc.Zip,
               tcg.Pay_Type_Id,
               ax.Union_Id,
			   CASE WHEN ISNULL(Tks.tk1_name, '') = '' THEN '' ELSE CONCAT(Tks.tk1_name, ':', COALESCE(NULLIF(tcga.tk1_val, ''), tcg.tk1_val)) END  AS Tkset1,
			   CASE WHEN ISNULL(Tks.tk2_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk2_name, ':', COALESCE(NULLIF(tcga.tk2_val, ''), tcg.tk2_val)) END  AS Tkset2,
               CASE WHEN ISNULL(Tks.tk3_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk3_name, ':', COALESCE(NULLIF(tcga.tk3_val, ''), tcg.tk3_val)) END AS Tkset3,
			   CASE WHEN ISNULL(Tks.tk4_name, '') = '' THEN '' ELSE CONCAT(Tks.tk4_name, ':', COALESCE(NULLIF(tcga.tk4_val, ''), tcg.tk4_val)) END AS Tkset4,
			   CASE WHEN ISNULL(Tks.tk5_name, '') = '' THEN '' ELSE CONCAT(Tks.tk5_name, ':', COALESCE(NULLIF(tcga.tk5_val, ''), tcg.tk5_val)) END AS Tkset5,
			   CASE WHEN ISNULL(Tks.tk6_name, '') = '' THEN '' ELSE CONCAT(Tks.tk6_name, ':', COALESCE(NULLIF(tcga.tk6_val, ''), tcg.tk6_val)) END  AS Tkset6,
			   CASE WHEN ISNULL(Tks.tk7_name, '') = '' THEN '' ELSE CONCAT(Tks.tk7_name, ':', COALESCE(NULLIF(tcga.tk7_val, ''), tcg.tk7_val)) END AS Tkset7,
			   CASE WHEN ISNULL(Tks.tk8_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk8_name, ':', COALESCE(NULLIF(tcga.tk8_val, ''), tcg.tk8_val)) END AS Tkset8,
			   CASE WHEN ISNULL(Tks.tk9_name, '') = '' THEN '' ELSE CONCAT(Tks.tk9_name, ':', COALESCE(NULLIF(tcga.tk9_val, ''), tcg.tk9_val)) END AS Tkset9,
			   CASE WHEN ISNULL(Tks.tk10_name, '') = '' THEN '' ELSE CONCAT(Tks.tk10_name, ':', COALESCE(NULLIF(tcga.tk10_val, ''), tcg.tk10_val)) END AS Tkset10
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
              INNER JOIN CapsPay.pa_batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
			  INNER JOIN capspay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
			  INNER JOIN capspay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.is_deleted=0

               INNER JOIN CapsPay.Ax_Union_Local ax
                ON ax.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                   AND ax.Is_Deleted = 0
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
                ON loc.Location_Id = COALESCE(tcg.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            LEFT JOIN  Capspay.Su_Tracking_Key_Set tks 
	            ON COALESCE(Proj.tracking_key_set_id, Cl.tracking_key_set_id) = Tks.tracking_key_set_id
			      AND tks.Is_Deleted = 0

			LEFT JOIN  CapsPay.tc_timecard_gross_Alloc tcga 
			    ON tcga.timecard_gross_id = tcg.timecard_gross_id
                   AND tcga.is_deleted = 0

        WHERE tch.Is_Deleted = 0
              AND tcg.Timecard_Day_Id IS NULL
        --Expenses
        UNION ALL
        SELECT CONCAT('E', tce.Timecard_Expense_Id) AS grossId,
               tch.Timecard_Header_Id,
               NULL AS timecard_gross_id,
               tch.Project_Employee_Id AS Project_Employee_Id,
               COALESCE(tce.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
               sched_occ.Schedule_Occupation_Id,
               tce.Expense_Date AS Work_Start_Date,
               tce.Expense_Date AS Work_End_Date,
               CONCAT(loc.Loc_State, ' - ', loc.Loc_Name) AS work_state,
               tce.Tk1_Val,
               exp_def.Expense_Code AS Pay_Type_Code,
               tce.Expense_Rate AS calc_rate,
               tce.Expense_Quantity AS pay_units,
               tce.Expense_Amount AS pay_amount,
               proj_loc.Zip,
               tce.Pay_Type_Id,
               '' AS Union_Id,
			   CASE WHEN ISNULL(Tks.tk1_name, '') = '' THEN '' ELSE CONCAT(Tks.tk1_name, ':', COALESCE(NULLIF(tcga.tk1_val, ''), tce.tk1_val)) END  AS Tkset1,
			   CASE WHEN ISNULL(Tks.tk2_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk2_name, ':', COALESCE(NULLIF(tcga.tk2_val, ''), tce.tk2_val)) END  AS Tkset2,
               CASE WHEN ISNULL(Tks.tk3_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk3_name, ':', COALESCE(NULLIF(tcga.tk3_val, ''), tce.tk3_val)) END AS Tkset3,
			   CASE WHEN ISNULL(Tks.tk4_name, '') = '' THEN '' ELSE CONCAT(Tks.tk4_name, ':', COALESCE(NULLIF(tcga.tk4_val, ''), tce.tk4_val)) END AS Tkset4,
			   CASE WHEN ISNULL(Tks.tk5_name, '') = '' THEN '' ELSE CONCAT(Tks.tk5_name, ':', COALESCE(NULLIF(tcga.tk5_val, ''), tce.tk5_val)) END AS Tkset5,
			   CASE WHEN ISNULL(Tks.tk6_name, '') = '' THEN '' ELSE CONCAT(Tks.tk6_name, ':', COALESCE(NULLIF(tcga.tk6_val, ''), tce.tk6_val)) END  AS Tkset6,
			   CASE WHEN ISNULL(Tks.tk7_name, '') = '' THEN '' ELSE CONCAT(Tks.tk7_name, ':', COALESCE(NULLIF(tcga.tk7_val, ''), tce.tk7_val)) END AS Tkset7,
			   CASE WHEN ISNULL(Tks.tk8_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk8_name, ':', COALESCE(NULLIF(tcga.tk8_val, ''), tce.tk8_val)) END AS Tkset8,
			   CASE WHEN ISNULL(Tks.tk9_name, '') = '' THEN '' ELSE CONCAT(Tks.tk9_name, ':', COALESCE(NULLIF(tcga.tk9_val, ''), tce.tk9_val)) END AS Tkset9,
			   CASE WHEN ISNULL(Tks.tk10_name, '') = '' THEN '' ELSE CONCAT(Tks.tk10_name, ':', COALESCE(NULLIF(tcga.tk10_val, ''), tce.tk10_val)) END AS Tkset10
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
                ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(tce.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.As_Expense_Definition exp_def
                ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                   AND exp_def.Is_Deleted = 0
            INNER JOIN #beakeys
                ON #beakeys.timecard_header_id = tch.Timecard_Header_Id

	       LEFT JOIN  Capspay.Su_Tracking_Key_Set Tks
			   ON #beakeys.tracking_key_set_id = Tks.tracking_key_set_id 
			   AND tks.Is_Deleted = 0

			  LEFT JOIN  CapsPay.Tc_Timecard_Expense_Alloc tcga ON tcga.Timecard_Expense_Id = tce.Timecard_Expense_Id
                                                         AND tcga.is_deleted = 0

        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
        --Other Pay
        UNION ALL
        SELECT CONCAT('O', tco.Timecard_Other_Pay_Id) AS grossId,
               tch.Timecard_Header_Id,
               NULL AS timecard_gross_id,
               tch.Project_Employee_Id AS Project_Employee_Id,
               tch.Client_Prod_Job_Num_Id AS Client_Prod_Job_Num_Id,
               sched_occ.Schedule_Occupation_Id,
               tco.Other_Pay_Date AS Work_Start_Date,
               tco.Other_Pay_Date AS Work_End_Date,
               CONCAT(loc.Loc_State, ' - ', loc.Loc_Name) AS work_state,
               tco.Tk1_Val,
               other_pay_def.Other_Pay_Code AS Pay_Type_Code,
               tco.Other_Pay_Rate AS calc_rate,
               tco.Other_Pay_Quantity AS pay_units,
               tco.Other_Pay_Total_Gross AS pay_amount,
               proj_loc.Zip,
               tco.Pay_Type_Id,
               '' AS Union_Id,
			   CASE WHEN ISNULL(Tks.tk1_name, '') = '' THEN '' ELSE CONCAT(Tks.tk1_name, ':', tco.tk1_val) END  AS Tkset1,
			   CASE WHEN ISNULL(Tks.tk2_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk2_name, ':',tco.tk2_val) END  AS Tkset2,
               CASE WHEN ISNULL(Tks.tk3_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk3_name, ':',tco.tk3_val) END AS Tkset3,
			   CASE WHEN ISNULL(Tks.tk4_name, '') = '' THEN '' ELSE CONCAT(Tks.tk4_name, ':', tco.tk4_val) END AS Tkset4,
			   CASE WHEN ISNULL(Tks.tk5_name, '') = '' THEN '' ELSE CONCAT(Tks.tk5_name, ':', tco.tk5_val) END AS Tkset5,
			   CASE WHEN ISNULL(Tks.tk6_name, '') = '' THEN '' ELSE CONCAT(Tks.tk6_name, ':', tco.tk6_val) END  AS Tkset6,
			   CASE WHEN ISNULL(Tks.tk7_name, '') = '' THEN '' ELSE CONCAT(Tks.tk7_name, ':', tco.tk7_val) END AS Tkset7,
			   CASE WHEN ISNULL(Tks.tk8_name, '') = '' THEN ''  ELSE CONCAT(Tks.tk8_name, ':',tco.tk8_val) END AS Tkset8,
			   CASE WHEN ISNULL(Tks.tk9_name, '') = '' THEN '' ELSE CONCAT(Tks.tk9_name, ':', tco.tk9_val) END AS Tkset9,
			   CASE WHEN ISNULL(Tks.tk10_name, '') = '' THEN '' ELSE CONCAT(Tks.tk10_name, ':',tco.tk10_val) END AS Tkset10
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
                ON loc.Location_Id = tch.Location_Id
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def
                ON other_pay_def.Other_Pay_Definition_Id = tco.Other_Pay_Definition_Id
                   AND other_pay_def.Is_Deleted = 0
            INNER JOIN #beakeys
                ON #beakeys.timecard_header_id = tch.Timecard_Header_Id

				LEFT JOIN  Capspay.Su_Tracking_Key_Set Tks
			   ON #beakeys.tracking_key_set_id = Tks.tracking_key_set_id 
			   AND tks.Is_Deleted = 0

			  
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
    ) gl;
    INSERT INTO #beatx
    (
        timecard_header_id,
        work_state,
        zip,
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
        pay_amount,
        Union_Id,
		Tkset1,
		Tkset2 ,		
		Tkset3,
		Tkset4,
		Tkset5,
		Tkset6,
		Tkset7,
		Tkset8,
		Tkset9,
		Tkset10
    )
    SELECT #beakeys.timecard_header_id,
           Tcg.Work_State,
           '' AS Zip,
           COALESCE(Sched_occ.[Description], '') AS Occ_description,
           Tcg.Work_Start_Date AS Work_start_date,
           Tcg.Work_End_Date AS Work_end_date,
           COALESCE(tcga.Tk1_Val, Tcg.Tk1_Val, '') AS Cost_code,
           '' AS Cost_code_hdr,
           cost_group_id AS Cost_Group_Id,
           Tcg.Tk1_Val,
           CONCAT(COALESCE(Tcg.Pay_Type_Code, Pt.Pay_Type), ' - ', Pt.[Description]) AS payment_type,
           COALESCE(tcga.Split_Hours, Tcg.pay_units, 0) AS pay_units,
           Tcg.calc_rate,
           SUM(COALESCE(tcga.Split_Gross, Tcg.pay_amount, 0)) AS Pay_amount,
           '' AS Union_Id,
		  tcg.Tkset1,
		  tcg.Tkset2 ,		
		  tcg.Tkset3,
		  tcg.Tkset4,
		  tcg.Tkset5,
		  tcg.Tkset6,
		  tcg.Tkset7,
		  tcg.Tkset8,
		  tcg.Tkset9,
		  tcg.Tkset10
    FROM #beakeys
        INNER JOIN #tmp_gross_lines Tcg
            ON #beakeys.timecard_header_id = Tcg.Timecard_Header_Id
        INNER JOIN CapsPay.Pr_Pay_Type Pt
            ON Tcg.Pay_Type_Id = Pt.Pay_Type_Id
               AND Pt.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation Sched_occ
            ON Tcg.Schedule_Occupation_Id = Sched_occ.Schedule_Occupation_Id
               AND Sched_occ.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Gross_Alloc tcga
            ON tcga.Timecard_Gross_Id = Tcg.Timecard_Gross_Id
               AND tcga.Is_Deleted = 0
    GROUP BY #beakeys.timecard_header_id,
             Tcg.Work_State,
             COALESCE(Sched_occ.[Description], ''),
             Tcg.Zip,
             Tcg.Work_Start_Date,
             Tcg.Work_End_Date,
             Tcg.Tk1_Val,
             cost_group_id,
             COALESCE(tcga.Tk1_Val, Tcg.Tk1_Val, ''),
             CONCAT(COALESCE(Tcg.Pay_Type_Code, Pt.Pay_Type), ' - ', Pt.[Description]),
             COALESCE(tcga.Split_Hours, Tcg.pay_units, 0),
             Tcg.calc_rate,
			 tcg.Tkset1,
		     tcg.Tkset2 ,		
		     tcg.Tkset3,
		     tcg.Tkset4,
		     tcg.Tkset5,  
		     tcg.Tkset6,
		     tcg.Tkset7,
		     tcg.Tkset8,
		     tcg.Tkset9,
		     tcg.Tkset10

    UPDATE bkt
    SET bkt.cost_code_hdr = cdg.Description
    FROM #beatx bkt
        JOIN CapsPay.Cc_Cost_Group ccg
            ON ccg.Cost_Group_Id = bkt.Cost_Group_Id
               AND ccg.Is_Deleted = 0
        JOIN CapsPay.Cc_Cost_Group_Detail cdg
            ON cdg.Cost_Group_Id = ccg.Cost_Group_Id
               AND cdg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Tk1_Val = bkt.tk1_val
               AND cc.Cost_Code_Id = cdg.Cost_Code_Id
               AND cc.Is_Deleted = 0;

    INSERT INTO #beatx
    (
        timecard_header_id,
        zip,
        ded_type,
        ded_amount,
        Union_Id
    )
    SELECT #beakeys.timecard_header_id,
           '' AS Zip,
           ded_type.Deduction_Type AS Payment_type,
           SUM(ISNULL(ded.Amount, 0)) AS Pay_amount,
           '' AS Union_Id
    FROM #beakeys
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON #beakeys.timecard_header_id = tch.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = tch.Location_Id
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Deduction ded
            ON tch.Timecard_Header_Id = ded.Timecard_Header_Id
               AND ded.Is_Deleted = 0
               AND ded.Is_Not_Taken = 0
        INNER JOIN CapsPay.Pr_Deduction_Type ded_type
            ON ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
               AND ded_type.Is_Deleted = 0
    GROUP BY #beakeys.timecard_header_id,
             ded_type.Deduction_Type,
             loc.Zip
    HAVING SUM(ISNULL(ded.Amount, 0)) != 0;

    UPDATE t1
    SET t1.zip = tcg.Zip,
        t1.Union_Id = tcg.Union_Id
    FROM #beatx t1
        JOIN #tmp_gross_lines tcg
           ON tcg.Timecard_Header_Id = t1.timecard_header_id
		    AND tcg.work_state=t1.work_state
    SELECT Proj_Name AS Proj_Name,
           #beakeys.batch_id AS batches,
           emp_keys.Eor_Last_Name,
           emp_keys.Eor_First_Name,
           CASE
               WHEN LEN(ISNULL(emp_keys.Eor_Ssn, '')) > 8 THEN
                   STUFF((STUFF(emp_keys.Eor_Ssn, 4, 0, '-')), 7, 0, '-')
               ELSE
                   emp_keys.Eor_Ssn
           END AS SSN,
           #beatx.work_start_date AS work_start_date,
           #beatx.work_end_date AS work_end_date,
           #beatx.work_state,
           #beatx.zip,
           Union_Id,
           #beatx.occ_description AS occ_description,
		   #beatx.Tkset1,
		   #beatx.Tkset2, 
		   #beatx.Tkset3, 
		   #beatx.Tkset4,  
		   #beatx.Tkset5,  
		   #beatx.Tkset6,  
		   #beatx.Tkset7,
		   #beatx.Tkset8,
		   #beatx.Tkset9,
		   #beatx.Tkset10,
           #beatx.cost_code AS cost_code,
           cost_code_hdr,
           payment_type,
           SUM(#beatx.pay_units) AS pay_units,
           #beatx.calc_rate,
           SUM(#beatx.pay_amount) AS pay_amount,
           #beatx.ded_type,
           SUM(#beatx.ded_amount) AS ded_amount
    INTO #tmp_details
    FROM #beakeys
        INNER JOIN CapsPay.vw_employee_keys emp_keys
            ON emp_keys.Project_Employee_Id = #beakeys.project_employee_id
        INNER JOIN CapsPay.Eo_Eor_Employee emp
            ON emp_keys.Eor_Employee_Id = emp.Eor_Employee_Id
        INNER JOIN CapsPay.Aa_Employee_Type emp_type
            ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out
            ON emp.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
               AND emp_type.Employee_Type_Id = 2
        LEFT JOIN #beatx
            ON #beakeys.timecard_header_id = #beatx.timecard_header_id
    GROUP BY Proj_Name,
             #beakeys.batch_id,
             emp_keys.Eor_Last_Name,
             emp_keys.Eor_First_Name,
             CASE
                 WHEN LEN(ISNULL(emp_keys.Eor_Ssn, '')) > 8 THEN
                     STUFF((STUFF(emp_keys.Eor_Ssn, 4, 0, '-')), 7, 0, '-')
                 ELSE
                     emp_keys.Eor_Ssn
             END,
             #beatx.work_start_date,
             #beatx.work_end_date,
             #beatx.work_state,
             #beatx.zip,
             Union_Id,
			
             #beatx.occ_description,
             #beatx.cost_code,
             cost_code_hdr,
             payment_type,
             #beatx.calc_rate,
             #beatx.ded_type,
			#beatx.Tkset1,
		   #beatx.Tkset2, 
		   #beatx.Tkset3, 
		   #beatx.Tkset4,  
		   #beatx.Tkset5,  
		   #beatx.Tkset6,  
		   #beatx.Tkset7,
		   #beatx.Tkset8,
		   #beatx.Tkset9,
		   #beatx.Tkset10;

    SELECT DENSE_RANK() OVER (ORDER BY Eor_Last_Name, Eor_First_Name, SSN) AS rownum,
           Proj_Name,
           batches,
           Eor_Last_Name,
           Eor_First_Name,
           SUBSTRING(SSN, 8, 4) AS SSN,
           cost_code_hdr,
           CONVERT(DATE, work_start_date) AS work_start_date,
           CONVERT(DATE, work_end_date) AS work_end_date,
           work_state,
           zip,
           Union_Id,
           occ_description,
		   Tkset1,
		   Tkset2 ,		
		   Tkset3,
		   Tkset4,
		   Tkset5,
		   Tkset6,
		   Tkset7,
		   Tkset8,
		   Tkset9,
		   Tkset10,
           cost_code,
           payment_type,
           SUM(ISNULL(pay_units, 0)) AS pay_units,
           calc_rate,
           SUM(ISNULL(pay_amount, 0)) AS pay_amount,
           ded_type,
           SUM(ISNULL(ded_amount, 0)) AS ded_amount
    INTO #tmp_sum_results
    FROM #tmp_details
    GROUP BY Proj_Name,
             batches,
             Eor_Last_Name,
             Eor_First_Name,
             SSN,
             cost_code_hdr,
             work_start_date,
             work_end_date,
             work_state,
             zip,
             Union_Id,
             occ_description,
			 Tkset1,
		     Tkset2 ,		
		     Tkset3,
		     Tkset4,
		     Tkset5,
		     Tkset6,
		     Tkset7,
		     Tkset8,
		     Tkset9,
		     Tkset10,
             cost_code,
             payment_type,
             calc_rate,
             ded_type
    ORDER BY rownum,
             work_start_date;

    DROP TABLE IF EXISTS #tmp_result;

    CREATE TABLE #tmp_result
    (
        RECORDNUM INT,
        rownum INT,
        Proj_Name VARCHAR(45),
        emp_Name VARCHAR(250),
        SSN VARCHAR(20),
        batches VARCHAR(15),
        work_state VARCHAR(100),
        zip VARCHAR(10),
        Union_Id VARCHAR(20),
        occ_description VARCHAR(255),
		Tkset1 VARCHAR(255),
		Tkset2 VARCHAR(255),		
		Tkset3 VARCHAR(255),
		Tkset4 VARCHAR(255),
		Tkset5 VARCHAR(255),
		Tkset6 VARCHAR(255),
		Tkset7 VARCHAR(255),
		Tkset8 VARCHAR(255),
		Tkset9 VARCHAR(255),
		Tkset10 VARCHAR(255),
        cost_code VARCHAR(50),
        cost_code_hdr VARCHAR(250),
        work_start_date VARCHAR(50),
        work_end_date VARCHAR(50),
        payment_type VARCHAR(100),
        units VARCHAR(25),
        pay_rate VARCHAR(25),
        wages VARCHAR(100),
        ded_type VARCHAR(50),
        ded_amount VARCHAR(100)
    );
    INSERT INTO #tmp_result
    SELECT DENSE_RANK() OVER (ORDER BY rownum) AS RECORDNUM,
           rownum,
           Proj_Name,
           CONCAT(Eor_Last_Name, ' , ', Eor_First_Name) AS emp_Name,
           SSN,
           batches,
           ISNULL(work_state, '') AS work_state,
           zip,
           ISNULL(Union_Id, '') AS Union_Id,
           ISNULL(occ_description, '') AS occ_description,
		   ISNULL(Tkset1,'') AS Tkset1,
		   ISNULL(Tkset2,'') AS Tkset2,
		   ISNULL(Tkset3,'') AS Tkset3,
		   ISNULL(Tkset4,'') AS Tkset4,
		   ISNULL(Tkset5,'') AS Tkset5,
		   ISNULL(Tkset6,'') AS Tkset6,
		   ISNULL(Tkset7,'') AS Tkset7,
		   ISNULL(Tkset8,'') AS Tkset8,
		   ISNULL(Tkset9,'') AS Tkset9,
		   ISNULL(Tkset10,'') AS Tkset10,
           ISNULL(cost_code, '') AS cost_code,
           ISNULL(cost_code_hdr, '') AS cost_code_hdr,
           ISNULL(CONVERT(VARCHAR, work_start_date), '') work_start_date,
           ISNULL(CONVERT(VARCHAR, work_end_date), '') AS work_end_date,
           ISNULL(payment_type, '') AS payment_type,
           IIF(pay_units = 0, '', CONVERT(VARCHAR, pay_units)) AS units,
           ISNULL(CONVERT(VARCHAR, calc_rate), '') AS pay_rate,
           IIF(pay_amount = 0, '', CONVERT(VARCHAR, pay_amount)) AS wages,
           ISNULL(ded_type, '') AS ded_type,
           IIF(ded_amount = 0, '', CONVERT(VARCHAR, ded_amount)) AS ded_amount
    FROM #tmp_sum_results
    ORDER BY RECORDNUM;
	if @P_Rpt_Fmt='CSV' 
	Begin 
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
                     'Name',
                      @V_Delimiter,
                     'SSN',
                      @V_Delimiter,
                      'Batch Num',
                      @V_Delimiter,
                     'Work Loc',
                      @V_Delimiter,
                     'Work ZIP',
                      @V_Delimiter,
                     'Union',
                      @V_Delimiter,
                     'Occupation',
					  @V_Delimiter,
                     'Tkset1',
					   @V_Delimiter,
                     'Tkset2',
					   @V_Delimiter,
                     'Tkset3',
					   @V_Delimiter,
                     'Tkset4',
					   @V_Delimiter,
                     'Tkset5',
					   @V_Delimiter,
                     'Tkset6',
					   @V_Delimiter,
                     'Tkset7',
					   @V_Delimiter,
                     'Tkset8',
					   @V_Delimiter,
                     'Tkset9',
					   @V_Delimiter,
                     'Tkset10',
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
                     'Pay Amount',
                     @V_Delimiter,
                     'Ded Type Desc',
                     @V_Delimiter,
                     'Ded Amount'
                 );

    INSERT #tExport
    SELECT 2 AS Record_order,
           CONCAT(
                     REPLACE(Proj_Name, ',', ' '),
                     @V_Delimiter,
                     REPLACE(emp_Name, ',', ' '),
                     @V_Delimiter,
                     REPLACE(SSN, ',', ' '),
                     @V_Delimiter,
                     REPLACE(batches, ',', ' '),
                     @V_Delimiter,
                     REPLACE(work_state, ',', ' '),
                     @V_Delimiter,
                     REPLACE(zip, ',', ' '),
                     @V_Delimiter,
                     REPLACE(Union_Id, ',', ' '),
                     @V_Delimiter,
                     REPLACE(occ_description, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset1, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset2, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset3, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset4, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset5, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset6, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset7, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset8, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset9, ',', ' '),
					 @V_Delimiter,
                     REPLACE(Tkset10, ',', ' '),					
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
                     ded_type,
                     @V_Delimiter,
                     ded_amount
                 )
    FROM #tmp_result
    ORDER BY RECORDNUM;
    SELECT data_record
    FROM #tExport
    ORDER BY record_order,
             rec_id;
	End	
	else 
	Begin
	Select 
	Proj_Name AS 'Project Name', 
	emp_Name AS 'Name',
	SSN AS 'SSN',
	batches AS 'Batch Num',	
	work_state AS 'Work Loc',
	zip AS 'Work ZIP',
	Union_Id AS 'Union',	
	occ_description AS'Occupation',
	Tkset1 AS 'Tkset1',
	Tkset2 AS 'Tkset2',
	Tkset3 AS 'Tkset3',
	Tkset4 AS 'Tkset4',
	Tkset5 AS 'Tkset5',
	Tkset6 AS 'Tkset6',
	Tkset7 AS 'Tkset7',
	Tkset8 AS 'Tkset8',
	Tkset9 AS 'Tkset9',
	Tkset10 AS 'Tkset10',
	cost_code AS 'Cost Code',
	cost_code_hdr AS 'Cost Code Description',
	work_start_date AS 'Work Start Date',
	work_end_date AS 'Work End Dates',
	payment_type AS'Pay Type Description',
	units AS 'Units',
	pay_rate AS 'Pay rate',
	wages AS'Pay Amount',
	ded_type AS 'Ded Type Desc',
	ded_amount AS 'Ded Amount'

	 from #tmp_result
	End
    DROP TABLE IF EXISTS #beakeys;
    DROP TABLE IF EXISTS #beatx;
    DROP TABLE IF EXISTS #tmp_results;
    DROP TABLE IF EXISTS #tmp_client_id;
    DROP TABLE IF EXISTS #tmp_project_id;
    DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
    DROP TABLE IF EXISTS #tmp_gross_lines;
    DROP TABLE IF EXISTS #tmp_details;
    DROP TABLE IF EXISTS #tmp_sum_results;
    DROP TABLE IF EXISTS #tmp_Pre_total;
    DROP TABLE IF EXISTS #tmpsubtotal;
    DROP TABLE IF EXISTS #tmp_pre_results;
    DROP TABLE IF EXISTS #tmp_result;
   

END;
GO