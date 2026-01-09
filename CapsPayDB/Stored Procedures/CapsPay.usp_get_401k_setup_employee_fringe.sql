CREATE PROCEDURE CapsPay.usp_get_401k_setup_employee_fringe
    @P_Timecard_Header_Id BIGINT, -- = 9648158,
    @P_Eor_Employee_Id INT        --= 1931466;
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @Is_401k_Fringe_Setup_Exists BIT = 0;

    DROP TABLE IF EXISTS #tmp_tcg_cards;
    SELECT tcg.Timecard_Gross_Id,
           tcg.Timecard_Day_Id,
           ISNULL(tcg.Contract_Id, tch.Contract_Id) AS Contract_id,
           ISNULL(un_cont.Union_Contract_Id, '') AS Union_Contract_Id,
           ISNULL(sched_occ.Schedule_Id, '') AS Schedule_Id,
           sched_occ.Schedule_Occupation_Id,
           proj_cat.Project_Category_Id,
           proj_spr.Project_Special_Rule_Id,
           proj_spr.Project_Special_Rule,
           proj_budget_type.Budget_Type_Id,
           proj_budget_type.Budget_Type,
           CONVERT(VARCHAR, NULL) AS G_work_zone,
           NULL AS G_is_on_prod,
           CONVERT(VARCHAR, NULL) AS Work_status,
           99 AS G_work_day_num,
           tcg.Work_Start_Date
    INTO #tmp_tcg_cards
    FROM CapsPay.Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Pay_Type pt
            ON tcg.Pay_Type_Id = pt.Pay_Type_Id
               AND pt.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON tch.Batch_Id = pb.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
            ON tcg.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
               AND sched_occ.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Union_Contract un_cont
            ON ISNULL(tcg.Contract_Id, tch.Contract_Id) = un_cont.Contract_Id
               AND ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) = un_cont.Union_Local_Id
               AND un_cont.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Cl_Project_Category proj_cat
            ON proj_cat.Project_Category_Id = ISNULL(proj.Project_Category_Id, cl.Project_Category_Id)
               AND proj_cat.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Cl_Project_Special_Rule proj_spr
            ON proj_spr.Project_Special_Rule_Id = proj.Project_Special_Rule_Id
               AND proj_spr.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Cl_Budget_Type proj_budget_type
            ON proj_budget_type.Budget_Type_Id = proj.Budget_Type_Id
               AND proj_budget_type.Is_Deleted = 0
    WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
    ORDER BY tcg.Work_Start_Date;

    UPDATE #tmp_tcg_cards
    SET G_work_zone = tcd.G_Work_Zone,
        G_is_on_prod = tcd.G_Is_On_Prod,
        Work_status = tcd.Work_Status,
        G_work_day_num = ISNULL(tcd.G_Work_Day_Num, t1.G_work_day_num)
    FROM #tmp_tcg_cards t1
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tcd.Timecard_Day_Id = t1.Timecard_Day_Id;

    UPDATE #tmp_tcg_cards
    SET G_work_zone = tcg.Work_Zone,
        Work_status = tcg.Work_Status,
        G_work_day_num = ISNULL(tcg.Work_Day_Num, t1.G_work_day_num)
    FROM #tmp_tcg_cards t1
        INNER JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Gross_Id = t1.Timecard_Gross_Id
    WHERE t1.Timecard_Day_Id IS NULL;



    DROP TABLE IF EXISTS #tmp_fr_fringe_rules;
    SELECT DISTINCT
           Fra.Fr_Fringe_Rule_Id
    INTO #tmp_fr_fringe_rules
    FROM #tmp_tcg_cards Tcg
        INNER JOIN CapsPay.Fr_Fringe_Rule_Assignment Fra
            ON Tcg.Contract_id = Fra.Contract_Id
               AND Fra.Union_Contract_Id = Tcg.Union_Contract_Id
               AND
               (
                   Fra.Schedule_Id = Tcg.Schedule_Id
                   OR Fra.Schedule_Id IS NULL
               )
               AND
               (
                   Fra.Schedule_Occupation_Id = Tcg.Schedule_Occupation_Id
                   OR Fra.Schedule_Occupation_Id IS NULL
               )
               AND
               (
                   Fra.Project_Category_Id = Tcg.Project_Category_Id
                   OR Fra.Project_Category_Id IS NULL
               )
               AND
               (
                   Fra.Project_Special_Rule_Id = Tcg.Project_Special_Rule_Id
                   OR Fra.Project_Special_Rule_Id IS NULL
               )
               AND
               (
                   Fra.Budget_Type_Id = Tcg.Budget_Type_Id
                   OR Fra.Budget_Type_Id IS NULL
               )
               AND Fra.Work_Zone IN ( Tcg.G_work_zone, '' )
               AND Fra.Is_Prod IN ( Tcg.G_is_on_prod, '' )
               AND COALESCE(Fra.Day_Type, '') IN ( Tcg.Work_status, '' )
               AND COALESCE(Fra.Work_Status_Desc, '') IN ( Tcg.Work_status, '' )
               AND Fra.Day_Number IN ( Tcg.G_work_day_num, '' )
               AND
               (
                   (
                       Fra.Day_Of_Week IN ( CONVERT(VARCHAR(10), DATEPART(WEEKDAY, Tcg.Work_Start_Date)), '' )
                       AND Fra.Day_Of_Week NOT IN ( 'MF', 'SS' )
                   )
                   OR
                   (
                       Fra.Day_Of_Week = 'MF'
                       AND DATENAME(WEEKDAY, Tcg.Work_Start_Date) IN ( 'Monday', 'Tuesday', 'Wednesday', 'Thursday',
                                                                       'Friday'
                                                                     )
                   )
                   OR
                   (
                       Fra.Day_Of_Week = 'SS'
                       AND DATENAME(WEEKDAY, Tcg.Work_Start_Date) IN ( 'Saturday', 'Sunday' )
                   )
               )
               AND Fra.Is_Deleted = 0
    WHERE COALESCE(Tcg.Work_status, '') != 'HNW'; --AND Fra.Schedule_Occupation_Id IS  NULL




    DECLARE @Is_Employee_401k_Deduction_Setup_Exists BIT = 0;
    SELECT @Is_Employee_401k_Deduction_Setup_Exists = 1
    WHERE EXISTS
    (
        SELECT 1
        FROM CapsPay.Eo_Eor_Employee_Deduction empded
            JOIN CapsPay.Pr_Deduction_Type dedtype
                ON dedtype.Deduction_Type_Id = empded.Deduction_Type_Id
                   AND dedtype.Is_Active = 1
				   AND dedtype.Is_Deleted = 0
        WHERE empded.Is_Deleted = 0
              AND empded.Eor_Employee_Id = @P_Eor_Employee_Id
              AND dedtype.Deduction_Class_Id IN (2, 5) AND empded.Calc_Rate>0
    );


    SELECT @Is_401k_Fringe_Setup_Exists = 1
    WHERE EXISTS
    (
        SELECT 1
        FROM #tmp_fr_fringe_rules fr
            JOIN CapsPay.Fr_Fringe_Line frl
                ON frl.Fr_Fringe_Rule_Id = fr.Fr_Fringe_Rule_Id
                   AND frl.Is_Deleted = 0
            JOIN CapsPay.Fr_Fringe_Line_Detail frd
                ON frd.Fr_Fringe_Line_Id = frl.Fr_Fringe_Line_Id
                   AND frd.Is_Deleted = 0
            JOIN CapsPay.Fr_Fringe_Type frt
                ON frt.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
                   AND frt.Is_Deleted = 0
        WHERE frt.Is_401K = 1
              AND frl.Is_Bill_To_Client = 1
              AND frd.ER_MATCH_MAX_PERCENT > 0
    );

    SELECT 1 AS result
    WHERE @Is_401k_Fringe_Setup_Exists = 1
          AND @Is_Employee_401k_Deduction_Setup_Exists = 1;

END;