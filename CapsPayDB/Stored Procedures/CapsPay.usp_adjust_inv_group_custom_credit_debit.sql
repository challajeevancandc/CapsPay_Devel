SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[usp_adjust_inv_group_custom_credit_debit]
    (
      @P_Invoice_Group_Id BIGINT,
      @P_User_Id INT
    )
AS
    SET NOCOUNT ON;

    BEGIN
        IF @P_Invoice_Group_Id IS NULL
            OR @P_User_Id IS NULL
            RETURN;

        BEGIN TRY

            IF OBJECT_ID('tempdb..#tmp_all_keys') IS NOT NULL
                DROP TABLE #tmp_all_keys;

            SELECT     DISTINCT
                    pb.Batch_Id AS adj_batch_id,
                    pb_orig.Batch_Id AS orig_batch_id,
                    tch.Eor_Employee_Id,
                    inv_orig.Invoice_Group_Id AS orig_invoice_group_id,
                    inv.Invoice_Group_Id AS adj_invoice_group_id,
                    tch.Timecard_Header_Id AS adj_timecard_header_id,
                    tch_Orig.Timecard_Header_Id AS orig_timecard_header_id,
                    0 AS is_void,
                    0 AS is_Do_Not_ReCalculate_Employer_Taxes,
                    0 AS is_Do_Not_ReCalculate_Employee_Taxes,
                    0 AS is_Do_Not_ReCalculate_Workers_Comp,
                    0 AS is_Do_Not_ReCalculate_Handling_Fees
            INTO    #tmp_all_keys
            FROM    CapsPay.Pr_Invoice inv
                    INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                              AND tch.Is_Deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header tch_Orig ON tch_Orig.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                                                              AND tch_Orig.Is_Deleted = 0
                    INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND tcha.Is_Deleted = 0
                                                              AND tcha.Is_Negative_Adjustment = 0
                    INNER JOIN CapsPay.Pa_Batch pb_orig ON pb_orig.Batch_Id = tch_Orig.Batch_Id
                                                           AND pb_orig.Is_Deleted = 0
                    INNER JOIN CapsPay.Pr_Invoice inv_orig ON inv_orig.Invoice_Id = pb_orig.Invoice_Id
                                                              AND inv_orig.Is_Deleted = 0
            WHERE   inv.Invoice_Group_Id = @P_Invoice_Group_Id
                    AND inv.Is_Deleted = 0
					AND tcha.Adjustment_Type = 'CUSTOM_CREDIT_DEBIT';

            UPDATE  #tmp_all_keys
            SET     is_void = ISNULL(tcha.Is_Void_Check, 0),
                    is_Do_Not_ReCalculate_Employer_Taxes = ISNULL(tcha.Is_Do_Not_ReCalculate_Employer_Taxes, 0),
                    is_Do_Not_ReCalculate_Employee_Taxes = ISNULL(tcha.Is_Do_Not_ReCalculate_Employee_Taxes, 0),
                    is_Do_Not_ReCalculate_Workers_Comp = ISNULL(tcha.Is_Do_Not_ReCalculate_Workers_Comp, 0),
                    is_Do_Not_ReCalculate_Handling_Fees = ISNULL(tcha.Is_Do_Not_ReCalculate_Handling_Fees, 0)
            FROM    #tmp_all_keys
                    INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = #tmp_all_keys.adj_timecard_header_id
                                                              AND tcha.Is_Deleted = 0;

			----- Positive Eor Taxes from Original TC
			INSERT  INTO CapsPay.Ps_Eor_Tax
                    ( Timecard_Header_Id,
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
                      Is_Courtesy_Tax
                    )
                    SELECT     DISTINCT
                            tmp.adj_timecard_header_id,
                            eor_tax.Tax_Type_Id,
                            eor_tax.State_W4_Effective_Date,
                            eor_tax.Is_Employee_Tax,
                            eor_tax.Is_Supplemental_Pay,
                            eor_tax.Is_Pending,
                            eor_tax.Country,
                            eor_tax.State,
                            eor_tax.Amount,
                            eor_tax.Amount_Calculated_On,
                            eor_tax.Taxable_Amount,
                            eor_tax.Tax_Rate,
                            eor_tax.Geocode,
                            eor_tax.Pay_Year_Month,
                            eor_tax.Orig_Pay_Year_Month,
                            eor_tax.Tax_Type,
                            0 AS Is_Deleted,
                            0 AS Update_Count,
                            GETDATE() AS Created_On,
                            GETDATE() AS Updated_On,
                            @P_User_Id AS Updated_By,
                            NULL AS Timecard_Header_Void_Id,
                            eor_tax.Is_Courtesy_Tax
                    FROM    #tmp_all_keys tmp
                            INNER JOIN CapsPay.Ps_Eor_Tax eor_tax ON eor_tax.Timecard_Header_Id = tmp.orig_timecard_header_id
                                                              AND eor_tax.Is_Deleted = 0
                    WHERE   tmp.is_void = 0
							AND tmp.is_Do_Not_ReCalculate_Employee_Taxes = 1;

            --INSERT  INTO CapsPay.Tc_Timecard_Billing_Deduction
            --        ( Timecard_Header_Id,
            --          Deduction_Type_Id,
            --          Schedule_Occupation_Id,
            --          Work_Date,
            --          Work_State,
            --          Is_Flat,
            --          Amount_Billed_On,
            --          Taxable_Amount,
            --          Tax_Rate,
            --          Calc_By,
            --          Amount,
            --          Description,
            --          Country,
            --          State,
            --          Client_Prod_Job_Num_Id,
            --          Tk1_Val_Fringe,
            --          Tk1_Val,
            --          Tk2_Val,
            --          Tk3_Val,
            --          Tk4_Val,
            --          Tk5_Val,
            --          Tk6_Val,
            --          Tk7_Val,
            --          Tk8_Val,
            --          Tk9_Val,
            --          Tk10_Val,
            --          Tk_Work_State,
            --          Is_Deleted,
            --          Update_Count,
            --          Created_On,
            --          Updated_On,
            --          Updated_By,
            --          Temp_Id
            --        )
            --        SELECT  #tmp_all_keys.adj_timecard_header_id AS positive_timecard_header_id,
            --                tcb_ded.Deduction_Type_Id,
            --                tcb_ded.Schedule_Occupation_Id,
            --                tcb_ded.Work_Date,
            --                tcb_ded.Work_State,
            --                tcb_ded.Is_Flat,
            --                tcb_ded.Amount_Billed_On,
            --                tcb_ded.Taxable_Amount,
            --                tcb_ded.Tax_Rate,
            --                tcb_ded.Calc_By,
            --                tcb_ded.Amount,
            --                tcb_ded.Description,
            --                tcb_ded.Country,
            --                tcb_ded.State,
            --                tcb_ded.Client_Prod_Job_Num_Id,
            --                tcb_ded.Tk1_Val_Fringe,
            --                tcb_ded.Tk1_Val,
            --                tcb_ded.Tk2_Val,
            --                tcb_ded.Tk3_Val,
            --                tcb_ded.Tk4_Val,
            --                tcb_ded.Tk5_Val,
            --                tcb_ded.Tk6_Val,
            --                tcb_ded.Tk7_Val,
            --                tcb_ded.Tk8_Val,
            --                tcb_ded.Tk9_Val,
            --                tcb_ded.Tk10_Val,
            --                tcb_ded.Tk_Work_State,
            --                0 AS Is_Deleted,
            --                0 AS Update_Count,
            --                GETDATE() AS Created_On,
            --                GETDATE() AS Updated_On,
            --                @P_User_Id AS Updated_By,
            --                NULL AS Temp_Id
            --        FROM    CapsPay.Tc_Timecard_Billing_Deduction tcb_ded
            --                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcb_ded.Timecard_Header_Id
            --                                                  AND tch.Is_Deleted = 0
            --                INNER JOIN #tmp_all_keys ON #tmp_all_keys.orig_timecard_header_id = tch.Timecard_Header_Id
            --        WHERE   tcb_ded.Is_Deleted = 0
            --                AND is_void = 0;

            ----- Positive Billing Fee from Original TC
			INSERT  INTO CapsPay.Tc_Timecard_Billing_Fee
                    ( Timecard_Header_Id,
                      Fee_Type_Id,
                      Wc_Code_Id,
                      Wc_State_Id,
                      Fr_Fringe_Line_Id,
                      Line_Type,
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
                      Is_Deleted,
                      Update_Count,
                      Created_On,
                      Updated_On,
                      Updated_By,
                      Temp_Id
                    )
                    SELECT  tmp.adj_timecard_header_id AS positive_timecard_header_id,
                            tcb_fee.Fee_Type_Id,
                            tcb_fee.Wc_Code_Id,
                            tcb_fee.Wc_State_Id,
                            tcb_fee.Fr_Fringe_Line_Id,
                            tcb_fee.Line_Type,
                            tcb_fee.Schedule_Occupation_Id,
                            tcb_fee.Work_Date,
                            tcb_fee.Work_State,
                            tcb_fee.Is_Flat,
                            tcb_fee.Amount_Billed_On,
                            tcb_fee.Taxable_Amount,
                            tcb_fee.Tax_Rate,
                            tcb_fee.Calc_By,
                            tcb_fee.Amount,
                            tcb_fee.Description,
                            tcb_fee.Country,
                            tcb_fee.State,
                            tcb_fee.Client_Prod_Job_Num_Id,
                            tcb_fee.Tk1_Val_Fringe,
                            tcb_fee.Tk1_Val,
                            tcb_fee.Tk2_Val,
                            tcb_fee.Tk3_Val,
                            tcb_fee.Tk4_Val,
                            tcb_fee.Tk5_Val,
                            tcb_fee.Tk6_Val,
                            tcb_fee.Tk7_Val,
                            tcb_fee.Tk8_Val,
                            tcb_fee.Tk9_Val,
                            tcb_fee.Tk10_Val,
                            tcb_fee.Tk_Work_State,
                            0 AS Is_Deleted,
                            0 AS Update_Count,
                            GETDATE() AS Created_On,
                            GETDATE() AS Updated_On,
                            @P_User_Id AS Updated_By,
                            NULL AS Temp_Id
                    FROM    CapsPay.Tc_Timecard_Billing_Fee tcb_fee
                            INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcb_fee.Timecard_Header_Id
                                                              AND tch.Is_Deleted = 0
                            INNER JOIN #tmp_all_keys tmp ON tmp.orig_timecard_header_id = tch.Timecard_Header_Id
                    WHERE   tcb_fee.Is_Deleted = 0
                            AND tmp.is_void = 0
							AND tmp.is_Do_Not_ReCalculate_Handling_Fees = 1;

            ----- Positive Billing Taxes from Original TC
			INSERT  INTO CapsPay.Tc_Timecard_Billing_Tax
                    ( Timecard_Header_Id,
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
                      Temp_Id
                    )
                    SELECT  tmp.adj_timecard_header_id AS positive_timecard_header_id,
                            tcb_tax.Tax_Type_Id,
                            tcb_tax.Schedule_Occupation_Id,
                            tcb_tax.Work_Date,
                            tcb_tax.Work_State,
                            tcb_tax.Is_Flat,
                            tcb_tax.Amount_Billed_On,
                            tcb_tax.Taxable_Amount,
                            tcb_tax.Tax_Rate,
                            tcb_tax.Calc_By,
                            tcb_tax.Amount,
                            tcb_tax.Description,
                            tcb_tax.Country,
                            tcb_tax.State,
                            tcb_tax.Client_Prod_Job_Num_Id,
                            tcb_tax.Tk1_Val_Fringe,
                            tcb_tax.Tk1_Val,
                            tcb_tax.Tk2_Val,
                            tcb_tax.Tk3_Val,
                            tcb_tax.Tk4_Val,
                            tcb_tax.Tk5_Val,
                            tcb_tax.Tk6_Val,
                            tcb_tax.Tk7_Val,
                            tcb_tax.Tk8_Val,
                            tcb_tax.Tk9_Val,
                            tcb_tax.Tk10_Val,
                            tcb_tax.Tk_Work_State,
                            tcb_tax.Tax_Type,
                            0 AS Is_Deleted,
                            0 AS Update_Count,
                            GETDATE() AS Created_On,
                            GETDATE() AS Updated_On,
                            @P_User_Id AS Updated_By,
                            NULL AS Temp_Id
                    FROM    CapsPay.Tc_Timecard_Billing_Tax tcb_tax
                            INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcb_tax.Timecard_Header_Id
                                                              AND tch.Is_Deleted = 0
                            INNER JOIN #tmp_all_keys tmp ON tmp.orig_timecard_header_id = tch.Timecard_Header_Id
                    WHERE   tcb_tax.Is_Deleted = 0
                            AND tmp.is_void = 0
							AND tmp.is_Do_Not_ReCalculate_Employer_Taxes = 1;

            ----- Positive Billing Works Comp from Original TC
			INSERT  INTO CapsPay.Tc_Timecard_Billing_Workers_Comp
                    ( Timecard_Header_Id,
                      Wc_Code_Id,
                      Wc_State_Id,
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
                      Is_Deleted,
                      Update_Count,
                      Created_On,
                      Updated_On,
                      Updated_By,
                      Temp_Id
                    )
                    SELECT  tmp.adj_timecard_header_id AS positive_timecard_header_id,
                            tcb_wcomp.Wc_Code_Id,
                            tcb_wcomp.Wc_State_Id,
                            tcb_wcomp.Schedule_Occupation_Id,
                            tcb_wcomp.Work_Date,
                            tcb_wcomp.Work_State,
                            tcb_wcomp.Is_Flat,
                            tcb_wcomp.Amount_Billed_On,
                            tcb_wcomp.Taxable_Amount,
                            tcb_wcomp.Tax_Rate,
                            tcb_wcomp.Calc_By,
                            tcb_wcomp.Amount,
                            tcb_wcomp.Description,
                            tcb_wcomp.Country,
                            tcb_wcomp.State,
                            tcb_wcomp.Client_Prod_Job_Num_Id,
                            tcb_wcomp.Tk1_Val_Fringe,
                            tcb_wcomp.Tk1_Val,
                            tcb_wcomp.Tk2_Val,
                            tcb_wcomp.Tk3_Val,
                            tcb_wcomp.Tk4_Val,
                            tcb_wcomp.Tk5_Val,
                            tcb_wcomp.Tk6_Val,
                            tcb_wcomp.Tk7_Val,
                            tcb_wcomp.Tk8_Val,
                            tcb_wcomp.Tk9_Val,
                            tcb_wcomp.Tk10_Val,
                            tcb_wcomp.Tk_Work_State,
                            0 AS Is_Deleted,
                            0 AS Update_Count,
                            GETDATE() AS Created_On,
                            GETDATE() AS Updated_On,
                            @P_User_Id AS Updated_By,
                            NULL AS Temp_Id
                    FROM    CapsPay.Tc_Timecard_Billing_Workers_Comp tcb_wcomp
                            INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcb_wcomp.Timecard_Header_Id
                                                              AND tch.Is_Deleted = 0
                            INNER JOIN #tmp_all_keys tmp ON tmp.orig_timecard_header_id = tch.Timecard_Header_Id
                    WHERE   tcb_wcomp.Is_Deleted = 0
                            AND tmp.is_void = 0
							AND tmp.is_Do_Not_ReCalculate_Workers_Comp = 1;

------------------------------------------------------------------------------------------------------------------------------------------------
/*consolidate payment lines*/
            EXEC CapsPay.usp_consolidate_billing_fee_payment_line_by_Invoice_group @P_Invoice_Group_Id;

        END TRY

        BEGIN CATCH
            THROW;
        END CATCH;
    END;