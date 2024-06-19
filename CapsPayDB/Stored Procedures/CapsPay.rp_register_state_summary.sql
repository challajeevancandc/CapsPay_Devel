CREATE PROCEDURE [CapsPay].[rp_register_state_summary]
    @P_Office TINYINT,
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
    @P_Invoice_Group_From BIGINT,
    @P_Invoice_Group_To BIGINT,
    @P_Invoice_From BIGINT,
    @P_Invoice_To BIGINT,
    @P_Batch_From BIGINT,
    @P_Batch_To BIGINT,
    @P_Ssn_From VARCHAR(10),
    @P_Ssn_To VARCHAR(10),
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Work_Date_From DATE,
    @P_Work_Date_To DATE,
    @P_Check_Date_From DATE,
    @P_Check_Date_To DATE,
    @P_Aggregate_By VARCHAR(50),
    @P_Eor TINYINT,
    @P_Is_Gtn_Process BIT,
    @P_Union_Local_Id VARCHAR(MAX),
    @P_Contract_Id VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @P_Client_Prod_Job_Num_Id = ''
        SET @P_Client_Prod_Job_Num_Id = NULL;

    DECLARE @Sql NVARCHAR(MAX);

    -- Temp tables   
    IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

    IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

    IF OBJECT_ID('tempdb..#tmp_tcg_work_date_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_tcg_work_date_pay_sheets;

    IF OBJECT_ID('tempdb..#tmp_tcg_cpjn_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_tcg_cpjn_pay_sheets;

    IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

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
    DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
    CREATE TABLE #tmp_client_prod_job_num_id
    (
        client_prod_job_num_id VARCHAR(15)
    );

    IF @P_Client_Prod_Job_Num_Id != ''
    BEGIN
        SET @Sql
            = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
              + REPLACE('''' + @P_Client_Prod_Job_Num_Id + '''', ',', ' UNION ALL Select ');
    END;
    ELSE
    BEGIN
        INSERT INTO #tmp_client_prod_job_num_id
        SELECT @P_Client_Prod_Job_Num_Id;
    END;

    EXEC sp_executesql @Sql;
    DROP TABLE IF EXISTS #tmp_union_local_id;
    CREATE TABLE #tmp_union_local_id
    (
        union_local_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_union_local_id Select ' + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;
    DROP TABLE IF EXISTS #tmp_contract_id;
    CREATE TABLE #tmp_contract_id
    (
        contract_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_contract_id Select ' + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;
    DROP TABLE IF EXISTS #tmpkeys;
    CREATE TABLE #tmpkeys
    (
        pay_sheet_id BIGINT
    );
    DROP TABLE IF EXISTS #tmp_gross_lines;
    CREATE TABLE #tmp_gross_lines
    (
        timecard_header_id BIGINT,
        eor_employee_id INT,
        client_prod_job_num_id INT,
        work_start_date DATE,
        work_state VARCHAR(20),
        pay_units DECIMAL(9, 2),
        pay_amount DECIMAL(20, 6),
        pay_type_id INT,
        is_taxable BIT,
        pay_sheet_id INT,
        location_id INT,
        occ_description VARCHAR(255),
        calc_rate DECIMAL(16, 6),
        work_end_date DATE,
        union_local_id INT
    );

    CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
    ON #tmp_gross_lines (timecard_header_id);
    DROP TABLE IF EXISTS #tmp_tcg_work_date_pay_sheets;
    CREATE TABLE #tmp_tcg_work_date_pay_sheets
    (
        pay_sheet_id INT
    );

    CREATE INDEX Ix_#tmp_tcg_work_date_pay_sheets_pay_sheet_id
    ON #tmp_tcg_work_date_pay_sheets (pay_sheet_id);
    DROP TABLE IF EXISTS #tmp_tcg_cpjn_pay_sheets;
    CREATE TABLE #tmp_tcg_cpjn_pay_sheets
    (
        pay_sheet_id INT
    );

    CREATE INDEX Ix_#tmp_tcg_cpjn_pay_sheets_pay_sheet_id
    ON #tmp_tcg_cpjn_pay_sheets (pay_sheet_id);

    IF (@P_Is_Gtn_Process = 1)
    BEGIN
        --Gross
        INSERT INTO #tmp_gross_lines
        SELECT Timecard_Header_Id,
               Eor_Employee_Id,
               Client_Prod_Job_Num_Id,
               Work_Start_Date,
               Work_State,
               pay_units,
               pay_amount,
               Pay_Type_Id,
               Is_Taxable,
               Pay_Sheet_Id,
               Location_Id,
               occ_desc,
               calc_rate,
               Work_End_Date,
               Union_Local_Id
        FROM
        (
            SELECT tch.Timecard_Header_Id,
                   tch.Eor_Employee_Id,
                   COALESCE(tcg.Client_Prod_Job_Num_Id, tcd.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
                   ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date,
                   tcg.Work_State,
                   tcg.G_Hours AS pay_units,
                   tcg.G_Gross AS pay_amount,
                   tcg.Pay_Type_Id,
                   tcg.Is_Taxable,
                   ps.Pay_Sheet_Id,
                   loc.Location_Id,
                   sched_occ.[Description] AS occ_desc,
                   tcg.G_Calc_Pay_Rate AS calc_rate,
                   ISNULL(tcg.Work_End_Date, tcd.G_Date) AS Work_End_Date,
                   un.Union_Local_Id,
                   ig.Invoice_Group_Id
            FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
                INNER JOIN CapsPay.Tc_Timecard_Day tcd (NOLOCK)
                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg (NOLOCK)
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                       AND tcg.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb (NOLOCK)
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj (NOLOCK)
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                LEFT JOIN CapsPay.Pr_Invoice inv (NOLOCK)
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
                LEFT JOIN CapsPay.Pr_Invoice_Group ig (NOLOCK)
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Em_Occupation occ (NOLOCK)
                    ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                       AND occ.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ (NOLOCK)
                    ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                       AND sched_occ.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Schedule sched (NOLOCK)
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
                    ON proj_loc.Project_Location_Id = COALESCE(
                                                                  tcg.Project_Location_Id,
                                                                  tcd.Project_Location_Id,
                                                                  tch.Project_Location_Id
                                                              )
                       AND proj_loc.Is_Deleted = 0
                INNER JOIN CapsPay.Su_Location loc (NOLOCK)
                    ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcd.Location_Id)
                       AND loc.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un (NOLOCK)
                    ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                       AND un.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
            --Expenses
            UNION ALL
            SELECT tch.Timecard_Header_Id,
                   tch.Eor_Employee_Id,
                   COALESCE(tce.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
                   tce.Expense_Date AS Work_Start_Date,
                   loc.Loc_State AS work_state,
                   tce.Expense_Quantity AS pay_units,
                   tce.Expense_Amount AS pay_amount,
                   tce.Pay_Type_Id,
                   tce.Is_Taxable,
                   ps.Pay_Sheet_Id,
                   loc.Location_Id,
                   sched_occ.[Description] AS occ_desc,
                   tce.Expense_Rate AS calc_rate,
                   tce.Expense_Date AS Work_End_Date,
                   un.Union_Local_Id,
                   ig.Invoice_Group_Id
            FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
                INNER JOIN CapsPay.vw_Tc_Expense tce (NOLOCK)
                    ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tce.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb (NOLOCK)
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj (NOLOCK)
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                LEFT JOIN CapsPay.Pr_Invoice inv (NOLOCK)
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
                LEFT JOIN CapsPay.Pr_Invoice_Group ig (NOLOCK)
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Em_Occupation occ (NOLOCK)
                    ON occ.Occupation_Id = tch.Occupation_Id
                INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ (NOLOCK)
                    ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                       AND sched_occ.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Schedule sched (NOLOCK)
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
                    ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                       AND proj_loc.Is_Deleted = 0
                INNER JOIN CapsPay.Su_Location loc (NOLOCK)
                    ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                       AND loc.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un (NOLOCK)
                    ON un.Union_Local_Id = tch.Union_Local_Id
                       AND un.Is_Deleted = 0
                INNER JOIN CapsPay.As_Expense_Definition exp_def (NOLOCK)
                    ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                       AND exp_def.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND tch.Timecard_Type_Id != 5
            --Other Pay
            UNION ALL
            SELECT tch.Timecard_Header_Id,
                   tch.Eor_Employee_Id,
                   tch.Client_Prod_Job_Num_Id AS Client_Prod_Job_Num_Id,
                   tco.Other_Pay_Date AS Work_Start_Date,
                   loc.Loc_State AS work_state,
                   tco.Other_Pay_Quantity AS pay_units,
                   tco.Other_Pay_Total_Gross AS pay_amount,
                   tco.Pay_Type_Id,
                   Is_Taxable AS is_taxable,
                   ps.Pay_Sheet_Id,
                   loc.Location_Id,
                   sched_occ.[Description] AS occ_desc,
                   tco.Other_Pay_Rate AS calc_rate,
                   tco.Other_Pay_Date AS Work_End_Date,
                   un.Union_Local_Id,
                   ig.Invoice_Group_Id
            FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
                INNER JOIN CapsPay.vw_Tc_Other_Pay tco (NOLOCK)
                    ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tco.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb (NOLOCK)
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj (NOLOCK)
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                LEFT JOIN CapsPay.Pr_Invoice inv (NOLOCK)
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
                LEFT JOIN CapsPay.Pr_Invoice_Group ig (NOLOCK)
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Em_Occupation occ (NOLOCK)
                    ON occ.Occupation_Id = tch.Occupation_Id
                INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ (NOLOCK)
                    ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                       AND sched_occ.Is_Deleted = 0
                INNER JOIN CapsPay.Hg_Schedule sched (NOLOCK)
                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                       AND sched.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
                    ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                       AND proj_loc.Is_Deleted = 0
                INNER JOIN CapsPay.Su_Location loc (NOLOCK)
                    ON loc.Location_Id = proj_loc.Location_Id
                       AND loc.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un (NOLOCK)
                    ON un.Union_Local_Id = tch.Union_Local_Id
                       AND un.Is_Deleted = 0
                INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def (NOLOCK)
                    ON other_pay_def.Other_Pay_Definition_Id = tco.Other_Pay_Definition_Id
                       AND other_pay_def.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)
                    ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND tch.Timecard_Type_Id != 5
        ) gl
        WHERE gl.Invoice_Group_Id = @P_Invoice_Group_From;

        INSERT INTO #tmpkeys
        (
            pay_sheet_id
        )
        SELECT DISTINCT
               pay_sheet_id
        FROM #tmp_gross_lines;
    END;
    ELSE IF (@P_Is_Gtn_Process = 0)
    BEGIN
        --pay sheets for given parameters
        INSERT INTO #tmpkeys
        SELECT DISTINCT
               Pay_Sheet_Id
        FROM
        (
            SELECT ps.Pay_Sheet_Id
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Office ofc
                    ON pb.Office_Id = ofc.Office_Id
                       AND ofc.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn
                    ON cpjn.Client_Prod_Job_Num_Id = COALESCE(
                                                                 tcg.Client_Prod_Job_Num_Id,
                                                                 pb.Client_Prod_Job_Num_Id,
                                                                 proj.Client_Prod_Job_Num_Id,
                                                                 0
                                                             )
                       AND cpjn.Is_Deleted = 0
            WHERE ig.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_From IS NULL
                      OR
                      (
                          ig.Invoice_Group_Id >= @P_Invoice_Group_From
                          AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
                      )
                  )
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
                      @P_Batch_From IS NULL
                      OR
                      (
                          pb.Batch_Id >= @P_Batch_From
                          AND pb.Batch_Id <= @P_Batch_To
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
                      @P_Office IS NULL
                      OR (ofc.Office_Id = @P_Office)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cl.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR (proj.Project_Id IN
                          (
                              SELECT * FROM #tmp_project_id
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
                      OR tcg.Work_Start_Date
                  BETWEEN @P_Work_Date_From AND @P_Work_Date_To
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR cpjn.Prod_Job_Num IN
                         (
                             SELECT * FROM #tmp_client_prod_job_num_id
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
                      ig.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_From IS NOT NULL
                              AND @P_Invoice_Group_From = @P_Invoice_Group_To
                          )
                          OR
                          (
                              @P_Invoice_From IS NOT NULL
                              AND @P_Invoice_From = @P_Invoice_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND ig.Is_Deleted = 0
                  AND
                  (
                      @P_Union_Local_Id IS NULL
                      OR (tcg.Union_Local_Id IN
                          (
                              SELECT union_local_id FROM #tmp_union_local_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Contract_Id IS NULL
                      OR (tcg.Contract_Id IN
                          (
                              SELECT contract_id FROM #tmp_contract_id
                          )
                         )
                  )
            UNION
            SELECT ps.Pay_Sheet_Id
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Office ofc
                    ON pb.Office_Id = ofc.Office_Id
                       AND ofc.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Expense tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn
                    ON cpjn.Client_Prod_Job_Num_Id = COALESCE(
                                                                 tcg.Client_Prod_Job_Num_Id,
                                                                 pb.Client_Prod_Job_Num_Id,
                                                                 proj.Client_Prod_Job_Num_Id,
                                                                 0
                                                             )
                       AND cpjn.Is_Deleted = 0
            WHERE ig.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_From IS NULL
                      OR
                      (
                          ig.Invoice_Group_Id >= @P_Invoice_Group_From
                          AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
                      )
                  )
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
                      @P_Batch_From IS NULL
                      OR
                      (
                          pb.Batch_Id >= @P_Batch_From
                          AND pb.Batch_Id <= @P_Batch_To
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
                      @P_Office IS NULL
                      OR (ofc.Office_Id = @P_Office)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cl.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR (proj.Project_Id IN
                          (
                              SELECT * FROM #tmp_project_id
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
                      OR tcg.Expense_Date
                  BETWEEN @P_Work_Date_From AND @P_Work_Date_To
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR cpjn.Prod_Job_Num IN
                         (
                             SELECT * FROM #tmp_client_prod_job_num_id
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
                      ig.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_From IS NOT NULL
                              AND @P_Invoice_Group_From = @P_Invoice_Group_To
                          )
                          OR
                          (
                              @P_Invoice_From IS NOT NULL
                              AND @P_Invoice_From = @P_Invoice_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND ig.Is_Deleted = 0
                  AND
                  (
                      @P_Union_Local_Id IS NULL
                      OR (tch.Union_Local_Id IN
                          (
                              SELECT union_local_id FROM #tmp_union_local_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Contract_Id IS NULL
                      OR (tch.Contract_Id IN
                          (
                              SELECT contract_id FROM #tmp_contract_id
                          )
                         )
                  )
            UNION
            SELECT ps.Pay_Sheet_Id
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Office ofc
                    ON pb.Office_Id = ofc.Office_Id
                       AND ofc.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN CapsPay.vw_Tc_Other_Pay tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn
                    ON cpjn.Client_Prod_Job_Num_Id = COALESCE(
                                                                 tch.Client_Prod_Job_Num_Id,
                                                                 pb.Client_Prod_Job_Num_Id,
                                                                 proj.Client_Prod_Job_Num_Id,
                                                                 0
                                                             )
                       AND cpjn.Is_Deleted = 0
            WHERE ig.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_From IS NULL
                      OR
                      (
                          ig.Invoice_Group_Id >= @P_Invoice_Group_From
                          AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
                      )
                  )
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
                      @P_Batch_From IS NULL
                      OR
                      (
                          pb.Batch_Id >= @P_Batch_From
                          AND pb.Batch_Id <= @P_Batch_To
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
                      @P_Office IS NULL
                      OR (ofc.Office_Id = @P_Office)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cl.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR (proj.Project_Id IN
                          (
                              SELECT * FROM #tmp_project_id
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
                      OR tcg.Other_Pay_Date
                  BETWEEN @P_Work_Date_From AND @P_Work_Date_To
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR cpjn.Prod_Job_Num IN
                         (
                             SELECT * FROM #tmp_client_prod_job_num_id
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
                      ig.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_From IS NOT NULL
                              AND @P_Invoice_Group_From = @P_Invoice_Group_To
                          )
                          OR
                          (
                              @P_Invoice_From IS NOT NULL
                              AND @P_Invoice_From = @P_Invoice_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND ig.Is_Deleted = 0
                  AND
                  (
                      @P_Union_Local_Id IS NULL
                      OR (tch.Union_Local_Id IN
                          (
                              SELECT union_local_id FROM #tmp_union_local_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Contract_Id IS NULL
                      OR (tch.Contract_Id IN
                          (
                              SELECT contract_id FROM #tmp_contract_id
                          )
                         )
                  )
        ) AS a;

        --Gross
        INSERT INTO #tmp_gross_lines
        SELECT *
        FROM
        (
            SELECT tch.Timecard_Header_Id,
                   tch.Eor_Employee_Id,
                   COALESCE(tcg.Client_Prod_Job_Num_Id, tcd.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_prod_job_num_id,
                   ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date,
                   tcg.Work_State,
                   tcg.G_Hours AS pay_units,
                   tcg.G_Gross AS Pay_amount,
                   tcg.Pay_Type_Id,
                   tcg.Is_Taxable,
                   tch.Pay_Sheet_Id,
                   loc.Location_Id,
                   sched_occ.[Description] AS Occ_desc,
                   COALESCE(tcg.Pay_Rate, tcd.Pay_Rate, tch.Pay_Rate) AS pay_rate,
                   ISNULL(tcg.Work_End_Date, tcd.G_Date) AS Work_End_Date,
                   un_local.Union_Local_Id
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN #tmpkeys
                    ON #tmpkeys.pay_sheet_id = tch.Pay_Sheet_Id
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
                INNER JOIN CapsPay.Ax_Union_Local un_local
                    ON un_local.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                       AND un_local.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                    ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                       AND cont_type.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
            UNION ALL
            --Hour card expenses with no timecard day
            SELECT tch.Timecard_Header_Id,
                   tch.Eor_Employee_Id,
                   COALESCE(tcg.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_prod_job_num_id,
                   tcg.Work_Start_Date AS Work_Start_Date,
                   tcg.Work_State,
                   tcg.G_Hours AS pay_units,
                   tcg.G_Gross AS Pay_amount,
                   tcg.Pay_Type_Id,
                   tcg.Is_Taxable,
                   tch.Pay_Sheet_Id,
                   loc.Location_Id,
                   sched_occ.[Description] AS Occ_desc,
                   COALESCE(tcg.Pay_Rate, tch.Pay_Rate) AS pay_rate,
                   tcg.Work_End_Date AS Work_End_Date,
                   un_local.Union_Local_Id
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN #tmpkeys
                    ON #tmpkeys.pay_sheet_id = tch.Pay_Sheet_Id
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
                    ON loc.Location_Id = proj_loc.Location_Id
                       AND loc.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un_local
                    ON un_local.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                       AND un_local.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                    ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                       AND cont_type.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND tcg.Timecard_Day_Id IS NULL
            --Expenses
            UNION ALL
            SELECT tch.Timecard_Header_Id,
                   tch.Eor_Employee_Id,
                   COALESCE(tce.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_prod_job_num_id,
                   tce.Expense_Date AS Work_Start_Date,
                   loc.Loc_State AS Work_state,
                   tce.Expense_Quantity AS pay_units,
                   tce.Expense_Amount AS Pay_amount,
                   tce.Pay_Type_Id,
                   tce.Is_Taxable,
                   tch.Pay_Sheet_Id,
                   loc.Location_Id,
                   sched_occ.[Description] AS Occ_desc,
                   tce.Expense_Rate AS Pay_rate,
                   tce.Expense_Date AS Work_end_date,
                   un_local.Union_Local_Id
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN #tmpkeys
                    ON #tmpkeys.pay_sheet_id = tch.Pay_Sheet_Id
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
                INNER JOIN CapsPay.Ax_Union_Local un_local
                    ON un_local.Union_Local_Id = tch.Union_Local_Id
                       AND un_local.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                    ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                       AND cont_type.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND ISNULL(tch.Timecard_Type_Id, 0) != 5
            --Other Pay
            UNION ALL
            SELECT tch.Timecard_Header_Id,
                   tch.Eor_Employee_Id,
                   tch.Client_Prod_Job_Num_Id AS Client_prod_job_num_id,
                   tco.Other_Pay_Date AS Work_start_date,
                   loc.Loc_State AS Work_state,
                   tco.Other_Pay_Quantity AS Pay_units,
                   tco.Other_Pay_Total_Gross AS Pay_amount,
                   tco.Pay_Type_Id,
                   Is_Taxable AS Is_taxable,
                   tch.Pay_Sheet_Id,
                   loc.Location_Id,
                   sched_occ.[Description] AS Occ_desc,
                   tco.Other_Pay_Rate AS Pay_rate,
                   tco.Other_Pay_Date AS Work_end_date,
                   un_local.Union_Local_Id
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN #tmpkeys
                    ON #tmpkeys.pay_sheet_id = tch.Pay_Sheet_Id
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
                INNER JOIN CapsPay.Ax_Union_Local un_local
                    ON un_local.Union_Local_Id = tch.Union_Local_Id
                       AND un_local.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Batch_Id = tch.Batch_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                    ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                       AND cont_type.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND ISNULL(tch.Timecard_Type_Id, 0) != 5
        ) AS A;
    END;

    --  taxable and non-taxable gross earnings by Work State
    SELECT tcg.work_state,
           SUM(   CASE
                      WHEN IIF(emp.Employee_Type_Id = 2, 1, 0) = 0
                           AND ISNULL(tcg.is_taxable, 1) = 1 THEN
                          ISNULL(ROUND(tcg.pay_amount, 2), 0)
                      ELSE
                          0
                  END
              ) AS taxable_gross,
           SUM(   CASE
                      WHEN ISNULL(tcg.is_taxable, 1) = 0 THEN
                          ISNULL(ROUND(tcg.pay_amount, 2), 0)
                      ELSE
                          0
                  END
              ) AS nontaxable_gross,
           SUM(   CASE
                      WHEN IIF(emp.Employee_Type_Id = 2, 1, 0) = 1
                           AND ISNULL(tcg.is_taxable, 1) = 1 THEN
                          ISNULL(ROUND(tcg.pay_amount, 2), 0)
                      ELSE
                          0
                  END
              ) AS corporate_gross,
           SUM(ISNULL(ROUND(tcg.pay_amount, 2), 0)) AS total_gross
    FROM #tmpkeys
        INNER JOIN #tmp_gross_lines tcg
            ON #tmpkeys.pay_sheet_id = tcg.pay_sheet_id
        LEFT JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = tcg.eor_employee_id
               AND emp.Is_Deleted = 0
    GROUP BY tcg.work_state
    ORDER BY tcg.work_state;
END;
