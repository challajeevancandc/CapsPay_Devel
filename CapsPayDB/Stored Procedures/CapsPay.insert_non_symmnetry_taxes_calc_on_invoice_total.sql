SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO
CREATE procedure CapsPay.insert_non_symmnetry_taxes_calc_on_invoice_total
(
    @P_Invoice_Group_Id BIGINT,
    @P_User_Id INT,
    @P_Invoice_Total DECIMAL(20, 6)
)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        DECLARE @Taxable_Amount DECIMAL(20, 6);

        DROP TABLE IF EXISTS #tmp_keys;
        CREATE TABLE #tmp_keys
        (
            Invoice_Group_Id BIGINT,
            Pay_amount DECIMAL(20, 6),
            Invoice_Id BIGINT,
            work_state VARCHAR(15),
            Timecard_Gross_Id BIGINT,
            Eor_Employee_Id INT
        );

        INSERT INTO #tmp_keys
        (
            Invoice_Group_Id,
            Pay_amount,
            Invoice_Id,
            work_state,
            Timecard_Gross_Id,
            Eor_Employee_Id
        )
        SELECT DISTINCT
               invg.Invoice_Group_Id,
               tcg.G_Gross AS Pay_amount,
               inv.Invoice_Id,
               tcg.Work_State,
               tcg.Timecard_Gross_Id,
               tch.Eor_Employee_Id
        FROM CapsPay.Pr_Invoice_Group invg
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = ISNULL(tcg.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(tcg.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
        WHERE invg.Is_Deleted = 0
              AND tcg.Is_Taxable = 1
              AND tcg.Is_Misc = 0
              AND invg.Invoice_Group_Id = @p_invoice_group_id;

        ---------------- Expenses--------------
        INSERT INTO #tmp_keys
        (
            Invoice_Group_Id,
            Pay_amount,
            Invoice_Id,
            work_state,
            Timecard_Gross_Id,
            Eor_Employee_Id
        )
        SELECT DISTINCT
               invg.Invoice_Group_Id,
               tce.Expense_Amount AS Pay_amount,
               inv.Invoice_Id,
               tce.Work_State,
               tce.Timecard_Expense_Id AS Timecard_Gross_Id,
               tch.Eor_Employee_Id
        FROM CapsPay.Pr_Invoice_Group invg
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
                   AND tch.Timecard_Type_Id != 5
            INNER JOIN CapsPay.vw_Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                   AND ps.Is_Deleted = 0
        WHERE invg.Is_Deleted = 0
              AND tce.Is_Taxable = 1
              AND tce.Is_Misc = 0
              AND invg.Invoice_Group_Id = @p_invoice_group_id;



        ------- Other Pay-------------  
        INSERT INTO #tmp_keys
        (
            Invoice_Group_Id,
            Pay_amount,
            Invoice_Id,
            work_state,
            Timecard_Gross_Id,
            Eor_Employee_Id
        )
        SELECT DISTINCT
               invg.Invoice_Group_Id,
               tco.Other_Pay_Total_Gross AS Pay_amount,
               inv.Invoice_Id,
               tco.Work_State,
               tco.Timecard_Other_Pay_Id AS Timecard_Gross_Id,
               tch.Eor_Employee_Id
        FROM CapsPay.Pr_Invoice_Group invg
            LEFT JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
                   AND tch.Timecard_Type_Id != 5
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
        WHERE invg.Is_Deleted = 0
              AND tco.Is_Taxable = 1
              AND tco.Is_Misc = 0
              AND invg.Invoice_Group_Id = @p_invoice_group_id;


        DROP TABLE IF EXISTS #tmp_invoicetotals;
        SELECT ac.Invoice_Group_Id,
               ac.Invoice_Id,
               SUM(ISNULL(Pay_amount, 0)) AS taxableamount
        INTO #tmp_invoicetotals
        FROM #tmp_keys ac
        GROUP BY ac.Invoice_Group_Id,
                 ac.Invoice_Id;

        SELECT @Taxable_Amount = taxableamount
        FROM #tmp_invoicetotals;

--------------------------------------------------------------------------

--INSERT INTO CapsPay.Tc_Timecard_Billing_Tax
--(
--    Timecard_Header_Id,
--    Tax_Type_Id,
--    Schedule_Occupation_Id,
--    Work_Date,
--    Work_State,
--    Is_Flat,
--    Amount_Billed_On,
--    Taxable_Amount,
--    Tax_Rate,
--    Calc_By,
--    Amount,
--    Description,
--    Country,
--    State,
--    Client_Prod_Job_Num_Id,
--    Tk1_Val_Fringe,
--    Tk1_Val,
--    Tk2_Val,
--    Tk3_Val,
--    Tk4_Val,
--    Tk5_Val,
--    Tk6_Val,
--    Tk7_Val,
--    Tk8_Val,
--    Tk9_Val,
--    Tk10_Val,
--    Tk_Work_State,
--    Tax_Type,
--    Is_Deleted,
--    Update_Count,
--    Created_On,
--    Updated_On,
--    Updated_By,
--    Temp_Id,
--    Is_Tax_Relief
--)
        SELECT DISTINCT TOP 2
               tcg.Timecard_Header_Id,
               nonsym.Tax_Type_Id,
               tcg.Schedule_Occupation_Id,
               tcg.Work_Start_Date,
               tcg.Work_State,
               nonsym.Is_Flat,
               @P_Invoice_Total AS Amount_Billed_On,
               @Taxable_Amount AS Taxable_Amount,
               nonsym.Tax_Rate,
               nonsym.Calc_By,
               (@P_Invoice_Total * nonsym.Tax_Rate) AS Amount,
               pt.Description,
               nonsym.Country,
               pt.State,
               tcg.Client_Prod_Job_Num_Id,
               NULL AS Tk1_Val_Fringe,
               tcg.Tk1_Val,
               tcg.Tk2_Val,
               tcg.Tk3_Val,
               tcg.Tk4_Val,
               tcg.Tk5_Val,
               tcg.Tk6_Val,
               tcg.Tk7_Val,
               tcg.Tk8_Val,
               tcg.Tk9_Val,
               tcg.Tk10_Val,
               NULL AS Tk_Work_State,
               pt.Tax_Type,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Created_On,
               NULL AS Updated_On,
               @P_User_Id AS Updated_By,
               NULL AS Temp_Id,
               nonsym.Is_Tax_Relief
        FROM CapsPay.Pr_Invoice_Group ig
            JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            JOIN CapsPay.Pr_Tax_Non_Symmetry_Location nonsymloc
                ON nonsymloc.Location_Id = tcg.Location_Id
                   AND nonsymloc.Is_Deleted = 0
            JOIN CapsPay.Pr_Tax_Non_Symmetry nonsym
                ON nonsym.Tax_Non_Symmetry_Id = nonsymloc.Tax_Non_Symmetry_Id
                   AND nonsym.Is_Deleted = 0
            JOIN CapsPay.Pr_Tax_Type pt
                ON pt.Tax_Type_Id = nonsym.Tax_Type_Id
                   AND pt.Is_Deleted = 0
        WHERE ig.Invoice_Group_Id = @p_invoice_group_id
              AND ig.Is_Deleted = 0
             -- AND nonsym.Is_Calc_On_Invoice_Amount = 1;
        SELECT 1 AS isSuccess;
    END TRY
    BEGIN CATCH
        SELECT 0 isSuccess;
    END CATCH;
END;




