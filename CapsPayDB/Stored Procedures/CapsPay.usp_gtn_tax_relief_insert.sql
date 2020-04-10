CREATE PROCEDURE CapsPay.usp_gtn_tax_relief_insert
    (
        @P_Invoice_Group_Id BIGINT,
        @P_User_Id INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		-- inserting tax relief for eor
        ;WITH eor_tax
        AS ( SELECT DISTINCT tax.Ps_Eor_Tax_Id,
                             tax.Timecard_Header_Id,
                             tax.Tax_Type_Id,
                             tax.State_W4_Effective_Date,
                             tax.Is_Employee_Tax,
                             tax.Is_Supplemental_Pay,
                             tax.Is_Pending,
                             tax.Country,
                             tax.State,
                             ( -1 * tax.Amount * non_sym.Tax_Relief_Rate )
                             / 100 AS Amount,
                             ( -1 * tax.Amount_Calculated_On
                               * non_sym.Tax_Relief_Rate ) / 100 AS Amount_Calculated_On,
                             ( -1 * tax.Taxable_Amount
                               * non_sym.Tax_Relief_Rate ) / 100 AS Taxable_Amount,
                             tax.Tax_Rate,
                             tax.Geocode,
                             tax.Pay_Year_Month,
                             tax.Orig_Pay_Year_Month,
                             tax.Tax_Type,
                             tax.Is_Deleted,
                             1 AS Update_Count,
                             GETDATE() AS Created_On,
                             GETDATE() AS Updated_On,
                             @P_User_Id AS Updated_By,
                             NULL AS Timecard_Header_Void_Id,
                             tax.Is_Courtesy_Tax
             FROM   CapsPay.Pr_Invoice_Group ig
                    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                                          AND ps.Is_Deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                 AND tch.Is_Deleted = 0
                    INNER JOIN CapsPay.Ps_Eor_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                                         AND tax.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Tax_Non_Symmetry non_sym ON non_sym.Tax_Type_Id = tax.Tax_Type_Id
                                                                      AND non_sym.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Tax_Non_Symmetry_Client non_sym_cl ON non_sym_cl.Tax_Non_Symmetry_Id = non_sym.Tax_Non_Symmetry_Id
                                                                                     AND non_sym_cl.Is_Deleted = 0
                    INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                      AND pb.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                          AND proj.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                       AND cl.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Tax_Non_Symmetry_Employee_Type non_sym_et ON non_sym_et.Tax_Non_Symmetry_Id = non_sym.Tax_Non_Symmetry_Id
                                                                                            AND non_sym_et.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                  AND tcha.Is_Deleted = 0
             WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id
                    AND non_sym.Is_Active = 1
                    AND non_sym.Is_Tax_Relief = 1
                    AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                    AND (   non_sym_et.Employee_Type_Id IS NULL
                            OR non_sym_et.Employee_Type_Id = ps.Employee_Type_Id )
                    AND (   non_sym.Eor_Id IS NULL
                            OR non_sym.eor_id = ig.eor_id )
                    AND (   non_sym_cl.client_id IS NULL
                            OR ( cl.client_id = non_sym_cl.client_id ))
                    AND CONVERT(DATE, non_sym.Tax_Relief_Effective_Date) <= ig.Pay_Date )
        INSERT INTO CapsPay.Ps_Eor_Tax ( Timecard_Header_Id,
                                         Tax_Type_Id,
                                         State_W4_Effective_Date,
                                         Is_Employee_Tax,
                                         Is_Supplemental_Pay,
                                         Is_Pending,
                                         Country,
                                         State,
                                         Amount,
                                         Amount_Calculated_On,
                                         Taxable_Amount,
                                         Tax_Rate,
                                         Geocode,
                                         Pay_Year_Month,
                                         Orig_Pay_Year_Month,
                                         Tax_Type,
                                         Is_Deleted,
                                         Update_Count,
                                         Created_On,
                                         Updated_On,
                                         Updated_By,
                                         Timecard_Header_Void_Id,
                                         Is_Courtesy_Tax,
										 Is_Tax_Relief)
                    SELECT tax.Timecard_Header_Id,
                           tax.Tax_Type_Id,
                           tax.State_W4_Effective_Date,
                           tax.Is_Employee_Tax,
                           tax.Is_Supplemental_Pay,
                           tax.Is_Pending,
                           tax.Country,
                           tax.State,
                           tax.Amount,
                           tax.Amount_Calculated_On,
                           tax.Taxable_Amount,
                           tax.Tax_Rate,
                           tax.Geocode,
                           tax.Pay_Year_Month,
                           tax.Orig_Pay_Year_Month,
                           tax.Tax_Type,
                           tax.Is_Deleted,
                           tax.Update_Count,
                           tax.Created_On,
                           tax.Updated_On,
                           tax.Updated_By,
                           tax.Timecard_Header_Void_Id,
                           tax.Is_Courtesy_Tax,
						   1 AS Is_Tax_Relief
                    FROM   eor_tax tax;


		-- inserting tax relief for billing
        ;WITH billing_tax
        AS ( SELECT DISTINCT tax.Timecard_Billing_Tax_Id,
                             tax.Timecard_Header_Id,
                             tax.Tax_Type_Id,
                             tax.Schedule_Occupation_Id,
                             tax.Work_Date,
                             tax.Work_State,
                             tax.Is_Flat,
                             ( -1 * tax.Amount_Billed_On
                               * non_sym.Tax_Relief_Rate ) / 100 AS Amount_Billed_On,
                             ( -1 * tax.Taxable_Amount
                               * non_sym.Tax_Relief_Rate ) / 100 AS Taxable_Amount,
                             tax.Tax_Rate,
                             tax.Calc_By,
                             ( -1 * tax.Amount * non_sym.Tax_Relief_Rate )
                             / 100 AS Amount,
                             tax.Description,
                             tax.Country,
                             tax.State,
                             tax.Client_Prod_Job_Num_Id,
                             tax.Tk1_Val_Fringe,
                             tax.Tk1_Val,
                             tax.Tk2_Val,
                             tax.Tk3_Val,
                             tax.Tk4_Val,
                             tax.Tk5_Val,
                             tax.Tk6_Val,
                             tax.Tk7_Val,
                             tax.Tk8_Val,
                             tax.Tk9_Val,
                             tax.Tk10_Val,
                             tax.Tk_Work_State,
                             tax.Tax_Type,
                             tax.Is_Deleted,
                             1 AS Update_Count,
                             GETDATE() AS Created_On,
                             GETDATE() AS Updated_On,
                             @P_User_Id AS Updated_By,
                             NULL AS Temp_Id
             FROM   CapsPay.Pr_Invoice_Group ig
                    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                                          AND ps.Is_Deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                 AND tch.Is_Deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                      AND tax.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Tax_Non_Symmetry non_sym ON non_sym.Tax_Type_Id = tax.Tax_Type_Id
                                                                      AND non_sym.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Tax_Non_Symmetry_Client non_sym_cl ON non_sym_cl.Tax_Non_Symmetry_Id = non_sym.Tax_Non_Symmetry_Id
                                                                                     AND non_sym_cl.Is_Deleted = 0
                    INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                      AND pb.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                          AND proj.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                       AND cl.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Pr_Tax_Non_Symmetry_Employee_Type non_sym_et ON non_sym_et.Tax_Non_Symmetry_Id = non_sym.Tax_Non_Symmetry_Id
                                                                                            AND non_sym_et.Is_Deleted = 0
                    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                  AND tcha.Is_Deleted = 0
             WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id
                    AND non_sym.Is_Active = 1
                    AND non_sym.Is_Tax_Relief = 1
                    AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
                    AND (   non_sym_et.Employee_Type_Id IS NULL
                            OR non_sym_et.Employee_Type_Id = ps.Employee_Type_Id )
                    AND (   non_sym.Eor_Id IS NULL
                            OR non_sym.eor_id = ig.eor_id )
                    AND (   non_sym_cl.client_id IS NULL
                            OR ( cl.client_id = non_sym_cl.client_id ))
                    AND CONVERT(DATE, non_sym.Tax_Relief_Effective_Date) <= ig.Pay_Date )
        INSERT INTO CapsPay.Tc_Timecard_Billing_Tax ( Timecard_Header_Id,
                                                      Tax_Type_Id,
                                                      Schedule_Occupation_Id,
                                                      Work_Date,
                                                      Work_State,
                                                      Is_Flat,
                                                      Amount_Billed_On,
                                                      Taxable_Amount,
                                                      Tax_Rate,
                                                      Calc_By,
                                                      Amount,
                                                      Description,
                                                      Country,
                                                      State,
                                                      Client_Prod_Job_Num_Id,
                                                      Tk1_Val_Fringe,
                                                      Tk1_Val,
                                                      Tk2_Val,
                                                      Tk3_Val,
                                                      Tk4_Val,
                                                      Tk5_Val,
                                                      Tk6_Val,
                                                      Tk7_Val,
                                                      Tk8_Val,
                                                      Tk9_Val,
                                                      Tk10_Val,
                                                      Tk_Work_State,
                                                      Tax_Type,
                                                      Is_Deleted,
                                                      Update_Count,
                                                      Created_On,
                                                      Updated_On,
                                                      Updated_By,
                                                      Temp_Id,
													  Is_Tax_Relief )
                    SELECT tax.Timecard_Header_Id,
                           tax.Tax_Type_Id,
                           tax.Schedule_Occupation_Id,
                           tax.Work_Date,
                           tax.Work_State,
                           tax.Is_Flat,
                           tax.Amount_Billed_On,
                           tax.Taxable_Amount,
                           tax.Tax_Rate,
                           tax.Calc_By,
                           tax.Amount,
                           tax.Description,
                           tax.Country,
                           tax.State,
                           tax.Client_Prod_Job_Num_Id,
                           tax.Tk1_Val_Fringe,
                           tax.Tk1_Val,
                           tax.Tk2_Val,
                           tax.Tk3_Val,
                           tax.Tk4_Val,
                           tax.Tk5_Val,
                           tax.Tk6_Val,
                           tax.Tk7_Val,
                           tax.Tk8_Val,
                           tax.Tk9_Val,
                           tax.Tk10_Val,
                           tax.Tk_Work_State,
                           tax.Tax_Type,
                           tax.Is_Deleted,
                           tax.Update_Count,
                           tax.Created_On,
                           tax.Updated_On,
                           tax.Updated_By,
                           tax.Temp_Id,
						   1 AS Is_Tax_Relief
                    FROM   billing_tax tax;
    END;