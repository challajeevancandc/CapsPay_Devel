CREATE PROCEDURE CapsPay.usp_fringes_remap
(
    @P_Invoice_Group_Id BIGINT,
    @P_User_Id INT
)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF OBJECT_ID('tempdb..#tmp_work_billing1') IS NOT NULL
        DROP TABLE #tmp_work_billing1;

    IF OBJECT_ID('tempdb..#tmp_work_fringes') IS NOT NULL
        DROP TABLE #tmp_work_fringes;

    SELECT DISTINCT
           tch.Timecard_Header_Id,
           ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) AS cost_group_id,
           cl.Eor_Id
    INTO #tmp_work_billing1
    FROM CapsPay.Pr_Invoice inv
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Invoice_Id = inv.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
			AND tch.Is_Deleted=0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
    WHERE inv.Invoice_Group_Id = @P_Invoice_Group_Id
          AND inv.Is_Deleted=0;

    CREATE INDEX Ix_#tmp_work_billing1
    ON #tmp_work_billing1 (Timecard_Header_Id,cost_group_id,Eor_Id);


    SELECT tcb.Tc_Fringe_Id,
           tcb.Timecard_Header_Id,
           tcb.Fr_Fringe_Line_Id,
           tcb.Timecard_Day_Id,
           tcb.Schedule_Occupation_Id,
           tcb.Multiplier_Code,
           tcb.Calc_By,
           tcb.Fringe_Rate,
           ISNULL(cgo.Tk1_Val, '') AS tk1_val,
           tcb.Tk1_Val AS orig_tk1_val,
           coh.Overhead_Type
    INTO #tmp_work_fringes
    FROM #tmp_work_billing1 zz
        INNER JOIN CapsPay.Tc_Fringe tcb
            ON tcb.Timecard_Header_Id = zz.Timecard_Header_Id
               AND tcb.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Overhead_Type coh
            ON coh.Eor_Id = zz.Eor_Id
               AND coh.Overhead_Type IN ( 'FRINGE', 'PEN', 'OTHER' )
               AND coh.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Overhead cgo
            ON cgo.Eor_Id = zz.Eor_Id
               AND cgo.Cost_Group_Id = zz.cost_group_id
               AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
               AND cgo.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON zz.Eor_Id = cc.Eor_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = ISNULL(tcb.Tk1_Val, '')
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cgd.Cost_Group_Id = cgo.Cost_Group_Id
               AND cgd.Is_Deleted = 0
               AND cgo.Cat_Type_Id = cgd.Cat_Type_Id
               AND cgo.Is_Deleted = 0
               AND cc.Cost_Code_Id = cgd.Cost_Code_Id
    WHERE tcb.Is_Deleted = 0;

    CREATE INDEX Ix_#tmp_work_fringes ON #tmp_work_fringes (Tc_Fringe_Id);

    --now re-map TK1 (costcode) on the fringes - from the cost-group

    UPDATE tcb
    SET tcb.Tk1_Val_Fringe = ISNULL(zz.tk1_val, tcb.Tk1_Val),
        tcb.Tk1_Val = ISNULL(zz.tk1_val, tcb.Tk1_Val),
        tcb.Updated_On = GETDATE(),
        tcb.Updated_By = @P_User_Id
    FROM CapsPay.Tc_Fringe tcb
        INNER JOIN #tmp_work_fringes zz
            ON tcb.Tc_Fringe_Id = zz.Tc_Fringe_Id
    WHERE ISNULL(tcb.Tk1_Val, '') != zz.tk1_val;

    UPDATE tcb
    SET tcb.Tk1_Val_Fringe = ISNULL(zz.tk1_val, tcb.Tk1_Val),
        tcb.Updated_On = GETDATE(),
        tcb.Updated_By = @P_User_Id
    FROM CapsPay.Tc_Fringe tcb
        INNER JOIN #tmp_work_fringes zz
            ON tcb.Tc_Fringe_Id = zz.Tc_Fringe_Id
    WHERE ISNULL(tcb.Tk1_Val_Fringe, '') != zz.tk1_val;

    IF OBJECT_ID('tempdb..#tmp_work_billing1') IS NOT NULL
        DROP TABLE #tmp_work_billing1;

    IF OBJECT_ID('tempdb..#tmp_work_fringes') IS NOT NULL
        DROP TABLE #tmp_work_fringes;
END;