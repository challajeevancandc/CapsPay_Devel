SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_adjust_inv_group_negatives] @P_Invoice_Group_Id INT,
                                                            @P_User_Id          INT,
                                                            @P_Message          VARCHAR(500) OUTPUT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Error INT
      DECLARE @V_Error_Msg NVARCHAR(4000)
      DECLARE @V_Bad_Batch_Type INT=0
      DECLARE @V_Reps INT
      DECLARE @V_Rows INT
      DECLARE @V_Pmt_Num INT
      DECLARE @V_Pay_Date DATE
      DECLARE @V_Bad_Rows INT;
      DECLARE @V_Adjustment_Type NVARCHAR(20);

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            BEGIN
                SET @P_Message = 'Must supply invoice_idGroup'

                RETURN
            END

          SELECT     @V_Bad_Batch_Type = COUNT(*)
          FROM       Capspay.Pa_Batch pb
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
          WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                     AND pb.is_deleted = 0
                     AND batch_type != 'Adjustment'
                     AND batch_type != 'Reissue-Checks'

          IF @V_Bad_Batch_Type IS NULL
              OR @V_Bad_Batch_Type > 0
            BEGIN
                SET @P_Message = 'Incorrect batch type'

                RETURN
            END

          --DELETE previous deductions
		  ;with prevDeductions
		  AS
		  (Select distinct tcd.timecard_deduction_id
		    FROM   CapsPay.Tc_Timecard_Deduction tcd
            JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
                                                AND tch.is_deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
            JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
			WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
					AND tcd.is_deleted = 0
					AND tcd.is_one_time_deduction = 1
					AND tcd.note LIKE '%System Generated%')
          UPDATE tcd
          SET    Is_Deleted = 1
          FROM   CapsPay.Tc_Timecard_Deduction tcd
                 JOIN prevDeductions prevded on tcd.Timecard_Deduction_Id=prevded.Timecard_Deduction_Id

          --
          -- temp fix for HRC wiping out is_adjust_EOR and is_adjust_billing flags on PC
          --
          IF OBJECT_ID('tempdb..#tmp_neg_timecards') IS NOT NULL
            DROP TABLE #tmp_neg_timecards;

          IF OBJECT_ID('tempdb..#tmp_pos_timecards') IS NOT NULL
            DROP TABLE #tmp_pos_timecards;

          SELECT     tch.timecard_header_id,
                     tch.timecard_header_adjusted_from_id,
                     ISNULL(tcha.is_adjust_eor, 0) AS is_adjust_eor,
                     ISNULL(tcha.is_adjust_billing, 0) AS is_adjust_billing,
                     ISNULL(tcha.is_adjust_orig_geocode, 0) AS is_adjust_orig_geocode,
                     ISNULL(tcha.is_adjust_orig_fed_state_w4, 0) AS is_adjust_orig_fed_state_w4,
                     pb.batch_id,
                     tcha.adjustment_type,
                     tcha.is_force_garnishments_refund,
                     tcha.is_check_reissue
          INTO       #tmp_neg_timecards
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                               AND inv.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          WHERE      tch.is_deleted = 0
                     AND pb.is_deleted = 0
                     AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                     AND Inv.invoice_group_id = @P_Invoice_Group_Id
		

			CREATE NONCLUSTERED COLUMNSTORE INDEX Ix_tmp_neg_timecards ON #tmp_neg_timecards
			(
			timecard_header_id,
			adjustment_type,
			timecard_header_adjusted_from_id,
			is_force_garnishments_refund,
			is_check_reissue,
			batch_id,
			is_adjust_billing,
			is_adjust_eor,
			is_adjust_orig_geocode,
			is_adjust_orig_fed_state_w4
			)

          SELECT     DISTINCT
                     tch.timecard_header_id,
                     CASE
                       WHEN ntc.adjustment_type = 'CREDIT_DEBIT' THEN
                         ntc.timecard_header_adjusted_from_id
                       ELSE
                         tch.timecard_header_adjusted_from_id
                     END AS Timecard_Header_Adjusted_From_Id,
                     ISNULL(tcha.is_adjust_eor, 0) AS is_adjust_eor,
                     ISNULL(tcha.is_adjust_billing, 0) AS is_adjust_billing,
                     ISNULL(tcha.is_adjust_orig_geocode, 0) AS is_adjust_orig_geocode,
                     ISNULL(tcha.is_adjust_orig_fed_state_w4, 0) AS is_adjust_orig_fed_state_w4,
                     ntc.is_force_garnishments_refund,
                     ntc.is_check_reissue,
                     ntc.adjustment_type
          INTO       #tmp_pos_timecards
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                               AND inv.is_deleted = 0
          LEFT JOIN  #tmp_neg_timecards ntc ON ntc.batch_id = tch.batch_id
                                               AND ntc.timecard_header_adjusted_from_id = tch.timecard_header_adjusted_from_id
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          WHERE      tch.is_deleted = 0
                     AND pb.is_deleted = 0
                     AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                     AND Inv.invoice_group_id = @P_Invoice_Group_Id
			
			CREATE NONCLUSTERED COLUMNSTORE INDEX Ix_tmp_pos_timecards ON #tmp_pos_timecards
		    (
			timecard_header_id,
			is_force_garnishments_refund,
			timecard_header_adjusted_from_id,
			adjustment_type,
			is_check_reissue			
			)

		 ;with adjustmentFields
		 AS
		 (  Select tcha.Timecard_Header_Adjustment_Id,
		           zz.is_adjust_billing,
				   zz.is_adjust_eor,
				   zz.is_adjust_orig_geocode,
				   zz.is_adjust_orig_fed_state_w4
			FROM   Capspay.Tc_Timecard_Header_Adjustment tcha
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON tcha.timecard_header_id = tch.timecard_header_id
                                                              AND tch.is_deleted = 0
                 INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                 INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                      AND inv.is_deleted = 0
                                                      AND inv.invoice_group_id = @P_Invoice_Group_Id
                 INNER JOIN #tmp_neg_timecards zz ON tch.timecard_header_adjusted_from_id = zz.timecard_header_adjusted_from_id
                                                     AND tch.is_deleted = 0
                                                     AND ISNULL(tcha.is_negative_adjustment, 0) = 0)
          UPDATE tcha
          SET    is_adjust_billing = adjfields.is_adjust_billing,
                 is_adjust_eor = adjfields.is_adjust_eor,
                 is_adjust_orig_geocode = adjfields.is_adjust_orig_geocode,
                 is_adjust_orig_fed_state_w4 = adjfields.is_adjust_orig_fed_state_w4
          FROM   Capspay.Tc_Timecard_Header_Adjustment tcha
                 INNER JOIN adjustmentFields adjfields on tcha.Timecard_Header_Adjustment_Id=adjfields.Timecard_Header_Adjustment_Id

          SET @P_Message = ''

          -- timecard_billing for neg rows
		  ;with sel
		  AS
		  (SELECT          DISTINCT
                                            tch.timecard_header_id AS Timecard_Header_Id_old,
                                            tch_neg.timecard_header_id AS Timecard_Header_Id_neg
                            FROM            #tmp_neg_timecards zz
                            INNER JOIN      Capspay.Tc_Timecard_Header tch ON zz.timecard_header_adjusted_from_id = tch.timecard_header_id
                                                                              AND tch.is_deleted = 0
                            INNER JOIN      Capspay.Tc_Timecard_Header tch_neg ON zz.timecard_header_id = tch_neg.timecard_header_id
                                                                                  AND tch_neg.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha_neg ON tcha_neg.timecard_header_id = tch_neg.timecard_header_id
                                                                                              AND tcha_neg.is_deleted = 0
                            WHERE           ISNULL(tcha_neg.is_adjust_billing, 0) = 1
                                            AND ISNULL(tcha_neg.void_type, '') != 'REISSUE_CHECK'),
		  selbillingTaxIds
		  AS
		  (Select distinct tax.Timecard_Billing_Tax_Id
		   From sel
		   INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tax on sel.Timecard_Header_Id_neg=tax.Timecard_Billing_Tax_Id)

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 INNER JOIN selbillingTaxIds ON selbillingTaxIds.Timecard_Billing_Tax_Id = tcb.Timecard_Billing_Tax_Id
          WHERE  tcb.is_deleted = 0

          SELECT          DISTINCT
                          tch.timecard_header_id AS Timecard_Header_Id_old,
                          tch_neg.timecard_header_id AS Timecard_Header_Id_neg
          INTO            #tmp_adjust_billing_neg_timecards
          FROM            #tmp_neg_timecards zz
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON zz.timecard_header_adjusted_from_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch_neg ON zz.timecard_header_id = tch_neg.timecard_header_id
                                                                AND tch_neg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha_neg ON tcha_neg.timecard_header_id = tch_neg.timecard_header_id
                                                                            AND tcha_neg.is_deleted = 0
          WHERE           ISNULL(tcha_neg.is_adjust_billing, 0) = 1
                          AND ISNULL(tcha_neg.void_type, '') != 'REISSUE_CHECK'

          INSERT INTO Capspay.Tc_Timecard_Billing_Tax
                      (timecard_header_id,
                       tax_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       is_flat,
                       amount_billed_on,
                       taxable_amount,
                       tax_rate,
                       calc_by,
                       amount,
                       description,
                       country,
                       state,
                       client_prod_job_num_id,
                       tk1_val_fringe,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       tk6_val,
                       tk7_val,
                       tk8_val,
                       tk9_val,
                       tk10_val,
                       tk_work_state,
                       tax_type,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     sel.timecard_header_id_neg,
                     tcb.tax_type_id,
                     tcb.schedule_occupation_id,
                     tcb.work_date,
                     tcb.work_state,
                     tcb.is_flat,
                     tcb.amount_billed_on * -1,
                     tcb.taxable_amount * -1,
                     tcb.tax_rate * -1,
                     calc_by,
                     tcb.amount * -1,
                     tcb.description,
                     tcb.country,
                     tcb.state,
                     tcb.client_prod_job_num_id,
                     tcb.tk1_val_fringe,
                     tcb.tk1_val,
                     tcb.tk2_val,
                     tcb.tk3_val,
                     tcb.tk4_val,
                     tcb.tk5_val,
                     tcb.tk6_val,
                     tcb.tk7_val,
                     tcb.tk8_val,
                     tcb.tk9_val,
                     tcb.tk10_val,
                     tcb.tk_work_state,
                     tcb.tax_type,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By
          FROM       Capspay.Tc_Timecard_Billing_Tax tcb
          INNER JOIN #tmp_adjust_billing_neg_timecards sel ON sel.timecard_header_id_old = tcb.timecard_header_id
          WHERE      tcb.is_deleted = 0

          INSERT INTO Capspay.Tc_Timecard_Billing_Fee
                      (timecard_header_id,
                       fee_type_id,
                       wc_code_id,
                       wc_state_id,
                       fr_fringe_line_id,
                       line_type,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       is_flat,
                       amount_billed_on,
                       taxable_amount,
                       tax_rate,
                       calc_by,
                       amount,
                       description,
                       country,
                       state,
                       client_prod_job_num_id,
                       tk1_val_fringe,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       tk6_val,
                       tk7_val,
                       tk8_val,
                       tk9_val,
                       tk10_val,
                       tk_work_state,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     sel.timecard_header_id_neg,
                     tcb.fee_type_id,
                     tcb.wc_code_id,
                     tcb.wc_state_id,
                     tcb.fr_fringe_line_id,
                     tcb.line_type,
                     tcb.schedule_occupation_id,
                     tcb.work_date,
                     tcb.work_state,
                     tcb.is_flat,
                     amount_billed_on * -1,
                     taxable_amount * -1,
                     tax_rate * -1,
                     calc_by,
                     amount * -1,
                     description,
                     country,
                     state,
                     client_prod_job_num_id,
                     tk1_val_fringe,
                     tk1_val,
                     tk2_val,
                     tk3_val,
                     tk4_val,
                     tk5_val,
                     tk6_val,
                     tk7_val,
                     tk8_val,
                     tk9_val,
                     tk10_val,
                     tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By
          FROM       Capspay.Tc_Timecard_Billing_Fee tcb
          INNER JOIN #tmp_adjust_billing_neg_timecards sel ON sel.timecard_header_id_old = tcb.timecard_header_id
          WHERE      tcb.is_deleted = 0

          INSERT INTO Capspay.Tc_Timecard_Billing_Deduction
                      (timecard_header_id,
                       deduction_type_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       is_flat,
                       amount_billed_on,
                       taxable_amount,
                       tax_rate,
                       calc_by,
                       amount,
                       description,
                       country,
                       state,
                       client_prod_job_num_id,
                       tk1_val_fringe,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       tk6_val,
                       tk7_val,
                       tk8_val,
                       tk9_val,
                       tk10_val,
                       tk_work_state,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     sel.timecard_header_id_neg,
                     tcb.deduction_type_id,
                     tcb.schedule_occupation_id,
                     tcb.work_date,
                     tcb.work_state,
                     tcb.is_flat,
                     tcb.amount_billed_on * -1,
                     tcb.taxable_amount * -1,
                     tcb.tax_rate * -1,
                     tcb.calc_by,
                     tcb.amount * -1,
                     tcb.description,
                     tcb.country,
                     tcb.state,
                     tcb.client_prod_job_num_id,
                     tcb.tk1_val_fringe,
                     tcb.tk1_val,
                     tcb.tk2_val,
                     tcb.tk3_val,
                     tcb.tk4_val,
                     tcb.tk5_val,
                     tcb.tk6_val,
                     tcb.tk7_val,
                     tcb.tk8_val,
                     tcb.tk9_val,
                     tcb.tk10_val,
                     tcb.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By
          FROM       Capspay.Tc_Timecard_Billing_Deduction tcb
          INNER JOIN #tmp_adjust_billing_neg_timecards sel ON sel.timecard_header_id_old = tcb.timecard_header_id
          WHERE      tcb.is_deleted = 0

          INSERT INTO Capspay.Tc_Timecard_Billing_Workers_Comp
                      (timecard_header_id,
                       wc_code_id,
                       wc_state_id,
                       schedule_occupation_id,
                       work_date,
                       work_state,
                       is_flat,
                       amount_billed_on,
                       taxable_amount,
                       tax_rate,
                       calc_by,
                       amount,
                       description,
                       country,
                       state,
                       client_prod_job_num_id,
                       tk1_val_fringe,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       tk6_val,
                       tk7_val,
                       tk8_val,
                       tk9_val,
                       tk10_val,
                       tk_work_state,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     sel.timecard_header_id_neg,
                     tcb.wc_code_id,
                     tcb.wc_state_id,
                     tcb.schedule_occupation_id,
                     tcb.work_date,
                     tcb.work_state,
                     tcb.is_flat,
                     tcb.amount_billed_on * -1,
                     tcb.taxable_amount * -1,
                     tcb.tax_rate * -1,
                     calc_by,
                     tcb.amount * -1,
                     tcb.description,
                     tcb.country,
                     tcb.state,
                     tcb.client_prod_job_num_id,
                     tcb.tk1_val_fringe,
                     tcb.tk1_val,
                     tcb.tk2_val,
                     tcb.tk3_val,
                     tcb.tk4_val,
                     tcb.tk5_val,
                     tcb.tk6_val,
                     tcb.tk7_val,
                     tcb.tk8_val,
                     tcb.tk9_val,
                     tcb.tk10_val,
                     tcb.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By
          FROM       Capspay.Tc_Timecard_Billing_Workers_Comp tcb
          INNER JOIN #tmp_adjust_billing_neg_timecards sel ON sel.timecard_header_id_old = tcb.timecard_header_id
          WHERE      tcb.is_deleted = 0

		  -- ;with selPaySheets
		  -- AS
		  -- (
        SELECT     DISTINCT
                                tch.pay_sheet_id,
                                tch_old.pay_sheet_id AS pay_sheet_id_old,
                                MAX(tch.timecard_header_id) AS Timecard_Header_Id,
                                MAX(tch_old.timecard_header_id) AS Timecard_Header_Id_old,
                                tcha.Adjustment_Type,
                                tcha.Is_Void_Check
                     INTO #selPaySheets
                     FROM       #tmp_neg_timecards zz
                     INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = zz.timecard_header_id
                                                                  AND tch.is_deleted = 0
                     LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                     INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                           AND ps.is_deleted = 0
                     INNER JOIN Capspay.Tc_Timecard_Header tch_old ON tch_old.timecard_header_id = zz.timecard_header_adjusted_from_id
                                                                      AND tch_old.is_deleted = 0
                     WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                AND tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                                AND ISNULL(tcha.is_void_check, 0) = 1
                     GROUP      BY
                      tch.pay_sheet_id,
                      tch_old.pay_sheet_id,
                      tcha.Adjustment_Type,
                      tcha.Is_Void_Check
                      --)


			INSERT INTO CapsPay.Vacation_Accrual_Process_Data
			       (
			           Pay_Sheet_Id,
			           Is_Eligible,
			           Is_Deleted,			      
			           Flat_Units,
			           Calc_Rate,
			           Band,
			           Cap_Hours,
			           Created_By,
			           Created_On,
					       Updated_on,
					       Updated_By,
			           Vacation_Accrual_Employee_Id,
					       Vacation_Accrual_Processed_Data_Void_From_Id
			       ) 

				   SELECT DISTINCT 
					      sel.Pay_Sheet_Id,
			           vacpd.Is_Eligible,
			           0,
			           0,
			           vacpd.Calc_Rate,
			           vacpd.Band,
			           vacpd.Cap_Hours,
			           @P_User_Id,
			           GETDATE(),
					       NULL,
					      NULL,
			           vacpd.Vacation_Accrual_Employee_Id,
					       vacpd.Vacation_Accrual_Processed_Data_Id
				FROM  Capspay.Ps_Pay_Sheet ps 
				INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
															                 AND ig.is_deleted = 0
				INNER JOIN #selPaySheets sel ON sel.pay_sheet_id_old = ps.pay_sheet_id
				INNER JOIN CapsPay.Vacation_Accrual_Process_Data vacpd ON sel.pay_sheet_id_old = vacpd.Pay_Sheet_Id AND vacpd.Is_Deleted = 0 
				WHERE   vacpd.Vacation_Accrual_Employee_Id IS NOT NULL
				  AND   ps.is_deleted = 0
          AND 	ISNULL(sel.Adjustment_Type, '') != 'CUSTOMER_VOID' AND ISNULL(sel.Is_Void_Check, 0) != 1;	

          -- ps_payment for void check
          INSERT INTO Capspay.Ps_Payment
                      (pay_sheet_id,
                       bank_id,
                       payment_type,
                       payment_status,
                       payment_number,
                       amount,
                       check_number,
                       bank_name,
                       bank_route,
                       acct_type,
                       bank_acct,
                       limit_amount,
                       memo_line,
                       ps_payment_void_from_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       timecard_header_void_id)
          SELECT     sel.pay_sheet_id,
                     COALESCE(pmt.bank_id, ig.bank_id) AS idbank,
                     payment_type,
                     'V' AS payment_status,
                     (ROW_NUMBER()
                        OVER (
                          ORDER BY ps.pay_sheet_id)) + 50 AS payment_number,
                     amount * -1,
                     pmt.check_number,
                     bank_name,
                     bank_route,
                     acct_type,
                     bank_acct,
                     limit_amount,
                     memo_line,
                     pmt.ps_payment_id,
                     0 AS Deleted,
                     0 AS update_count,
                     GETDATE() AS create_datetime,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
                     sel.timecard_header_id
          FROM       Capspay.Ps_Payment pmt
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON pmt.pay_sheet_id = ps.pay_sheet_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN #selPaySheets sel ON sel.pay_sheet_id_old = pmt.pay_sheet_id
          WHERE      pmt.is_deleted = 0
                     AND ISNULL(pmt.payment_status, '') = ''


                     


          -- Adjustment inside "Week" Window - START
          -- OK to write negative PS_DEDUCTIONS for Garnishments and MTFs
          --
          -- This code is in SP usp_pre_gtn_by_invg
          --
          -- Adjustment inside "Week" Window - END
          --
          -- Adjustment outside "Week" Window - START 
          -- Don't write PS_DEDUCTIONS for Garnishments and MTFs, instead write off-setting deduction and credit
          -- 
          -- Insert 1-Time Off-Setting Deduction for Garnishments
          SELECT     DISTINCT
                     timecard_header_id,
                     eor_employee_garnishment_id,
                     (SELECT     TOP(1) deduction_type_id
                      FROM       Capspay.Pr_Deduction_Type pr
                      INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                         AND pr.Is_Active = 1
														 AND pr.is_deleted = 0
                                                         AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                         AND su.value = 'OSETGARN2'
                                                         AND su.is_deleted = 0) AS deduction_type_id,
                     CONVERT(DATE, GETDATE()) AS deduction_date,
                     CONCAT('System Generated 1-Time Offsetting Deduction for Garnishment for Invoice Group - ', invoice_group_id) AS note,
                     psd.amount * -1 AS amount,
                     amount_calculated_on * -1 AS amount_calculated_on,
                     'F' AS calc_by,
                     psd.amount * -1 AS calc_rate,
                     0 AS is_not_taken,
                     1 AS is_one_time_deduction,
                     0 AS is_zero_net,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     psd.ps_deduction_id
          INTO       #tmp_tc_neg_deductions
          FROM       Capspay.Ps_Deduction psd
          INNER JOIN(SELECT     DISTINCT
                                ps.invoice_group_id,
                                ps.pay_sheet_id,
                                MIN(tch.timecard_header_id) AS Timecard_Header_Id,
                                MAX(CONVERT(INT, tcha.is_force_garnishments_refund)) AS Is_Force_Garnishments_Refund,
                                MIN(tch_old.timecard_header_id) AS Timecard_Header_Id_Old,
                                MIN(tch_old.pay_sheet_id) AS pay_sheet_id_old
                     FROM       #tmp_neg_timecards zz
                     INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = zz.timecard_header_id
                                                                  AND tch.is_deleted = 0
                     INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                           AND ps.is_deleted = 0
                     INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                     INNER JOIN Capspay.Tc_Timecard_Header tch_old ON tch_old.timecard_header_id = zz.timecard_header_adjusted_from_id
                                                                      AND tch_old.is_deleted = 0
                     INNER JOIN Capspay.Ps_Pay_Sheet ps_old ON tch_old.pay_sheet_id = ps_old.pay_sheet_id
                                                               AND ps_old.is_deleted = 0
                     INNER JOIN Capspay.Pr_Invoice_Group ig_old ON ps_old.invoice_group_id = ig_old.invoice_group_id
                                                                   AND ig_old.is_deleted = 0
                     INNER JOIN Capspay.Eo_Eor_Employee eoremp ON ps.eor_employee_id = eoremp.eor_employee_id
                                                                  AND eoremp.is_deleted = 0 -- PS Added 12/14/2013 
                     LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                     WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                AND tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                                AND ISNULL(tcha.is_check_reissue, 0) = 0
                                AND (DATEDIFF(DAY, ig.pay_date, ig_old.pay_date) > 6 -- Ticket --2389 - PS 3/11/2014
                                      OR DATEDIFF(DAY, ig.pay_date, ig_old.pay_date) < 0
                                      OR DATEPART(Dw, ig.pay_date) < DATEPART(Dw, ig_old.pay_date)
                                      OR DATEDIFF(DAY, CONVERT(DATE, GETDATE()), ig_old.pay_date) > 6
                                      OR DATEDIFF(DAY, CONVERT(DATE, GETDATE()), ig_old.pay_date) < 0
                                      OR DATEPART(Dw, GETDATE()) < DATEPART(Dw, ig_old.pay_date))
                     GROUP      BY
                      ps.invoice_group_id,
                      ps.pay_sheet_id) sel ON sel.pay_sheet_id_old = psd.pay_sheet_id
                                              AND sel.pay_sheet_id_old = psd.pay_sheet_id
          WHERE      psd.is_deleted = 0
                     AND psd.eor_employee_garnishment_id IS NOT NULL
                     AND sel.is_force_garnishments_refund = 0
          ORDER      BY
            timecard_header_id,
            eor_employee_garnishment_id


          DROP TABLE IF EXISTS #updatenegativepaymentrecord;
          
          SELECT pmt.Ps_Payment_Id,(ABS(pmt.amount) + ABS(ded.amount)) * -1 AS amount
          INTO #updatenegativepaymentrecord
          FROM #selPaySheets sel
          INNER JOIN Capspay.Ps_Payment pmt ON pmt.Pay_Sheet_Id = sel.Pay_Sheet_Id
          INNER JOIN Capspay.Ps_Pay_Sheet ps 
            ON pmt.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch 
            ON tch.pay_sheet_id = ps.pay_sheet_id AND tch.is_deleted = 0
          INNER JOIN #tmp_tc_neg_deductions ded 
            ON ded.timecard_header_id = tch.timecard_header_id
          INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha 
            ON tcha.timecard_header_id = tch.timecard_header_id AND tcha.is_deleted = 0            
          WHERE pmt.is_deleted = 0
            AND ISNULL(pmt.payment_status, '') = 'V'
            AND ISNULL(tcha.is_force_garnishments_refund, 0) = 0

            UPDATE pmt SET pmt.Amount=upmt.amount
            FROM #updatenegativepaymentrecord upmt
            INNER JOIN CapsPay.Ps_Payment pmt ON pmt.Ps_Payment_Id = upmt.Ps_Payment_Id
            WHERE pmt.Is_Deleted=0


          INSERT INTO Capspay.Tc_Timecard_Deduction
                      (timecard_header_id,
                       eor_employee_garnishment_id,
                       deduction_type_id,
                       deduction_date,
                       note,
                       amount,
                       amount_calculated_on,
                       calc_by,
                       calc_rate,
                       is_not_taken,
                       is_one_time_deduction,
                       is_zero_net,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT timecard_header_id,
                 eor_employee_garnishment_id,
                 deduction_type_id,
                 deduction_date,
                 note,
                 amount,
                 amount_calculated_on,
                 calc_by,
                 calc_rate,
                 is_not_taken,
                 is_one_time_deduction,
                 is_zero_net,
                 is_deleted,
                 update_count,
                 created_on,
                 updated_on,
                 updated_by
          FROM   #tmp_tc_neg_deductions

          SELECT     DISTINCT
                     timecard_header_id,
                     eor_employee_garnishment_id,
                     (SELECT     TOP(1) deduction_type_id
                      FROM       Capspay.Pr_Deduction_Type pr
                      INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                         AND pr.Is_Active = 1
														 AND pr.is_deleted = 0
                                                         AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                         AND su.value = 'OSETGARN2'
                                                         AND su.is_deleted = 0) AS deduction_type_id,
                     CONVERT(DATE, GETDATE()) AS deduction_date,
                     CONCAT('System Generated 1-Time Offsetting Deduction for Garnishment for Invoice Group - ', invoice_group_id) AS note,
                     psd.amount AS amount,
                     amount_calculated_on AS amount_calculated_on,
                     'F' AS calc_by,
                     psd.amount AS calc_rate,
                     0 AS is_not_taken,
                     1 AS is_one_time_deduction,
                     0 AS is_zero_net,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     psd.ps_deduction_id
          INTO       #tmp_tc_pos_deductions
          FROM       Capspay.Ps_Deduction psd
          INNER JOIN (SELECT     DISTINCT
                                 ps.invoice_group_id,
                                 ps.pay_sheet_id,
                                 MIN(tch.timecard_header_id) AS Timecard_Header_Id,
                                 MAX(CONVERT(INT, zz.is_force_garnishments_refund)) AS Is_Force_Garnishments_Refund,
                                 MIN(tch_old.timecard_header_id) AS Timecard_Header_Id_Old,
                                 MIN(tch_old.pay_sheet_id) AS pay_sheet_id_old
                      FROM       #tmp_pos_timecards zz
                      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = zz.timecard_header_id
                                                                   AND tch.is_deleted = 0
                      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                            AND ps.is_deleted = 0
                      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                                AND ig.is_deleted = 0
                      INNER JOIN Capspay.Tc_Timecard_Header tch_old ON tch_old.timecard_header_id = zz.timecard_header_adjusted_from_id
                                                                       AND tch_old.is_deleted = 0
                      INNER JOIN Capspay.Ps_Pay_Sheet ps_old ON tch_old.pay_sheet_id = ps_old.pay_sheet_id
                                                                AND ps_old.is_deleted = 0
                      INNER JOIN Capspay.Pr_Invoice_Group ig_old ON ps_old.invoice_group_id = ig_old.invoice_group_id
                                                                    AND ig_old.is_deleted = 0
                      INNER JOIN Capspay.Eo_Eor_Employee eoremp ON ps.eor_employee_id = eoremp.eor_employee_id
                                                                   AND eoremp.is_deleted = 0 -- PS Added 12/14/2013 
                      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                 AND tch.is_deleted = 0
                                 AND zz.adjustment_type = 'CREDIT_DEBIT'
                                 AND ISNULL(zz.is_check_reissue, 0) = 0
                                 AND (DATEDIFF(DAY, ig.pay_date, ig_old.pay_date) > 6 -- Ticket --2389 - PS 3/11/2014
                                       OR DATEDIFF(DAY, ig.pay_date, ig_old.pay_date) < 0
                                       OR DATEPART(Dw, ig.pay_date) < DATEPART(Dw, ig_old.pay_date)
                                       OR DATEDIFF(DAY, CONVERT(DATE, GETDATE()), ig_old.pay_date) > 6
                                       OR DATEDIFF(DAY, CONVERT(DATE, GETDATE()), ig_old.pay_date) < 0
                                       OR DATEPART(Dw, GETDATE()) < DATEPART(Dw, ig_old.pay_date))
                      GROUP      BY
                       ps.invoice_group_id,
                       ps.pay_sheet_id) sel ON sel.pay_sheet_id_old = psd.pay_sheet_id
                                               AND sel.pay_sheet_id_old = psd.pay_sheet_id
          WHERE      psd.is_deleted = 0
                     AND psd.eor_employee_garnishment_id IS NOT NULL
                     AND sel.is_force_garnishments_refund = 0
          ORDER      BY
            timecard_header_id,
            eor_employee_garnishment_id
			--Commented on CPY-2159
         /*INSERT INTO Capspay.Tc_Timecard_Deduction
                      (timecard_header_id,
                       eor_employee_garnishment_id,
                       deduction_type_id,
                       deduction_date,
                       note,
                       amount,
                       amount_calculated_on,
                       calc_by,
                       calc_rate,
                       is_not_taken,
                       is_one_time_deduction,
                       is_zero_net,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT timecard_header_id,
                 eor_employee_garnishment_id,
                 deduction_type_id,
                 deduction_date,
                 note,
                 amount,
                 amount_calculated_on,
                 calc_by,
                 calc_rate,
                 is_not_taken,
                 is_one_time_deduction,
                 is_zero_net,
                 is_deleted,
                 update_count,
                 created_on,
                 updated_on,
                 updated_by
          FROM   #tmp_tc_pos_deductions*/

          --
          -- 
          -- Insert 1-Time Off-Setting Deduction for MTFs
          -- 
          INSERT INTO Capspay.Tc_Timecard_Deduction
                      (timecard_header_id,
                       eor_employee_minor_trust_fund_id,
                       deduction_type_id,
                       deduction_date,
                       note,
                       amount,
                       amount_calculated_on,
                       calc_by,
                       calc_rate,
                       is_not_taken,
                       is_one_time_deduction,
                       is_zero_net,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     DISTINCT
                     timecard_header_id,
                     psd.eor_employee_minor_trust_fund_id,
                     (SELECT     TOP(1) pr.deduction_type_id
                      FROM       Capspay.Pr_Deduction_Type pr
                      INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                         AND pr.Is_Active = 1
														 AND pr.is_deleted = 0
                                                         AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                         AND su.value = 'OSETMTF2'
                                                         AND su.is_deleted = 0) AS idDeduction_type,
                     CONVERT(DATE, GETDATE()) AS deduction_date,
                     CONCAT('System Generated 1-Time Offsetting Deduction for MTF for Invoice Group - ', invoice_group_id) AS note,
                     psd.amount * -1 AS amount,
                     psd.amount_calculated_on * -1 AS calculated_on,
                     'F' AS calc_by,
                     psd.amount * -1 AS calc_rate,
                     0 AS is_not_taken,
                     1 AS is_one_time_deduction,
                     0 AS zero_net,
                     0 AS Deleted,
                     0 AS update_count,
                     GETDATE() AS create_datetime,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user
          FROM       Capspay.Ps_Deduction psd
          INNER JOIN(SELECT     DISTINCT
                                ps.invoice_group_id,
                                ps.pay_sheet_id,
                                emp_m.birth_date,
                                MIN(tch.timecard_header_id) AS Timecard_Header_Id,
                                MAX(CONVERT(INT, tcha.is_force_mtf_refund)) AS is_force_mtf_refund,-- CR --2773 --PS 6/18/2014
                                MIN(tch_old.timecard_header_id) AS Timecard_Header_Id_Old,
                                MIN(tch_old.pay_sheet_id) AS pay_sheet_id_old
                     FROM       #tmp_neg_timecards zz
                     INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = zz.timecard_header_id
                                                                  AND tch.is_deleted = 0
                     INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                           AND ps.is_deleted = 0
                     INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                     INNER JOIN Capspay.Tc_Timecard_Header tch_old ON tch_old.timecard_header_id = zz.timecard_header_adjusted_from_id
                                                                      AND tch_old.is_deleted = 0
                     INNER JOIN Capspay.Ps_Pay_Sheet ps_old ON tch_old.pay_sheet_id = ps_old.pay_sheet_id
                                                               AND ps_old.is_deleted = 0
                     INNER JOIN Capspay.Pr_Invoice_Group ig_old ON ps_old.invoice_group_id = ig_old.invoice_group_id
                                                                   AND ig_old.is_deleted = 0
                     INNER JOIN Capspay.Eo_Eor_Employee eoremp ON ps.eor_employee_id = eoremp.eor_employee_id
                                                                  AND eoremp.is_deleted = 0 -- PS Added 12/14/2013
                     LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                     INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eoremp.eor_employee_master_id
                                                                        AND emp_m.is_deleted = 0
                     WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                AND tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                                AND ISNULL(tcha.is_check_reissue, 0) = 0
                                AND (DATEDIFF(DAY, ig.pay_date, ig_old.pay_date) > 6 -- Ticket --2389 - PS 3/11/2014
                                      OR DATEDIFF(DAY, ig.pay_date, ig_old.pay_date) < 0
                                      OR DATEPART(Dw, ig.pay_date) < DATEPART(Dw, ig_old.pay_date)
                                      OR DATEDIFF(DAY, CONVERT(DATE, GETDATE()), ig_old.pay_date) > 6
                                      OR DATEDIFF(DAY, CONVERT(DATE, GETDATE()), ig_old.pay_date) < 0
                                      OR DATEPART(Dw, GETDATE()) < DATEPART(Dw, ig_old.pay_date))
                     GROUP      BY
                      ps.invoice_group_id,
                      ps.pay_sheet_id,
                      emp_m.birth_date) sel ON sel.pay_sheet_id_old = psd.pay_sheet_id
          INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON psd.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
          INNER JOIN Capspay.Su_Minor_Trust wlookup ON mtf.state = wlookup.state
                                                       AND DATEADD(YEAR, COALESCE(wlookup.cutoff_age, 18), sel.birth_date) > @V_Pay_Date -- Ensure Employee is under cut-off age (usually 18)
                                                       AND sel.is_force_mtf_refund = 0 -- Exclude if MTF Refund is being Forced			-- CR --2773 --PS 6/18/2014	
                                                       AND sel.birth_date <= @V_Pay_Date -- Exclude Employees with DOB in future	
          WHERE      psd.is_deleted = 0
                     AND psd.eor_employee_minor_trust_fund_id IS NOT NULL
          ORDER      BY
            timecard_header_id,
            psd.eor_employee_minor_trust_fund_id

          --Negative pay_sheets
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     ps.eor_employee_id,
                     tch_adj_from.pay_sheet_id AS orig_pay_sheet_id,
                     tcha.is_force_mtf_refund,
                     tcha.is_force_garnishments_refund
          INTO       #tmp_negative_pay_sheets
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                AND tch_adj_from.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
          WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                     AND tcha.is_negative_adjustment = 1

          --Refund MTF
          INSERT INTO Capspay.Ps_Deduction
                      (pay_sheet_id,
                       eor_employee_garnishment_id,
                       eor_employee_minor_trust_fund_id,
                       deduction_date,
                       amount,
                       calc_by,
                       amount_calculated_on,
                       is_not_taken,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       work_period,
                       ps_deduction_adjustment_from_id)
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     eor_employee_garnishment_id,
                     eor_employee_minor_trust_fund_id,
                     deduction_date,
                     -amount,
                     calc_by,
                     -amount_calculated_on,
                     is_not_taken,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     work_period,
                     pd.ps_deduction_id AS Ps_Deduction_Adjustment_From_Id
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_negative_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
          INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ps.orig_pay_sheet_id
                                                   AND sheet.is_deleted = 0
          WHERE      pd.is_deleted = 0
                     AND ps.is_force_mtf_refund = 1
                     AND eor_employee_minor_trust_fund_id IS NOT NULL

          --Refund Garnishments
          INSERT INTO Capspay.Ps_Deduction
                      (pay_sheet_id,
                       eor_employee_garnishment_id,
                       eor_employee_minor_trust_fund_id,
                       deduction_date,
                       amount,
                       calc_by,
                       amount_calculated_on,
                       is_not_taken,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       work_period,
                       ps_deduction_adjustment_from_id)
          SELECT     ps.pay_sheet_id,
                     eor_employee_garnishment_id,
                     eor_employee_minor_trust_fund_id,
                     deduction_date,
                     -amount,
                     calc_by,
                     -amount_calculated_on,
                     is_not_taken,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     work_period,
                     pd.ps_deduction_id AS Ps_Deduction_Adjustment_From_Id
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_negative_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
          INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ps.orig_pay_sheet_id
                                                   AND sheet.is_deleted = 0
          WHERE      pd.is_deleted = 0
                     AND ps.is_force_garnishments_refund = 1
                     AND eor_employee_garnishment_id IS NOT NULL

          INSERT INTO Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
                      (eor_employee_minor_trust_fund_id,
                       invoice_group_id,
                       timecard_deduction_id,
                       amount,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     DISTINCT
                     pd.eor_employee_minor_trust_fund_id,
                     @P_Invoice_Group_Id AS Invoice_Group_Id,
                     NULL AS timecard_deduction_id,
                     pd.amount,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_negative_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
          INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ps.orig_pay_sheet_id
                                                   AND sheet.is_deleted = 0
          WHERE      pd.is_deleted = 0
                     AND ps.is_force_mtf_refund = 0
                     AND pd.eor_employee_minor_trust_fund_id IS NOT NULL

          INSERT INTO Capspay.Eo_Eor_Employee_Garnishment_Credit
                      (eor_employee_garnishment_id,
                       invoice_group_id,
                       timecard_deduction_id,
                       amount,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       pay_sheet_id,
                       eor_employee_id,
                       garnishment_type_id)
          SELECT     DISTINCT
                     pd.eor_employee_garnishment_id,
                     @P_Invoice_Group_Id AS Invoice_Group_Id,
                     NULL AS timecard_deduction_id,
                     pd.amount,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL,
                     ps.eor_employee_id,
                     eor_garn.garnishment_type_id
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_negative_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
          INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ps.orig_pay_sheet_id
                                                   AND sheet.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eor_garn ON eor_garn.eor_employee_garnishment_id = pd.eor_employee_garnishment_id
                                                                     AND eor_garn.is_deleted = 0
          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          RIGHT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
                                                                   AND tcha.adjustment_type != 'CREDIT_DEBIT'
          WHERE      pd.is_deleted = 0
                     AND ps.is_force_garnishments_refund = 0
                     AND pd.eor_employee_garnishment_id IS NOT NULL

          -- 
          -- Adjustment outside "Week" Window - END 
          --
          ----
          ---- ps_eor_tax
          ----
          INSERT INTO Capspay.Ps_Eor_Tax
                      (timecard_header_id,
                       tax_type_id,
                       timecard_header_void_id,
                       is_employee_tax,
                       country,
                       state,
                       amount,
                       amount_calculated_on,
                       taxable_amount,
                       tax_rate,
                       geocode,
                       pay_year_month,
                       orig_pay_year_month,
                       tax_type,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
					   Is_Courtesy_Tax)
          SELECT     sel.timecard_header_id,
                     tax_type_id,
                     sel.timecard_header_id,
                     is_employee_tax,
                     country,
                     state,
                     amount * -1,
                     amount_calculated_on * -1,
                     taxable_amount * -1,
                     tax_rate,
                     geocode,
                     CASE
                       WHEN sel.adjustment_type IN('CUSTOMER_VOID', 'WRONG_EMPLOYEE') THEN
                         tax.pay_year_month
                       ELSE
                         sel.pay_year_month
                     END AS pay_year_month,
                     tax.pay_year_month AS orig_pay_year_month,
                     tax.tax_type,
                     0 AS Deleted,
                     0 AS update_count,
                     GETDATE() AS create_datetime,
                     GETDATE() AS update_datetime,
                     @P_User_Id AS update_user,
					 tax.Is_Courtesy_Tax
          FROM       Capspay.Ps_Eor_Tax tax
          INNER JOIN(SELECT     DISTINCT
                                tch.timecard_header_id,
                                IIF(tch.timecard_header_adjusted_from_id IS NOT NULL, 1, 0) AS is_adjust_eor,
                                tch.pay_sheet_id,
                                ps.pay_year_month,
                                tch_old.timecard_header_id AS Timecard_Header_Id_Old,
                                tch_old.pay_sheet_id AS pay_sheet_id_old,
                                tcha.adjustment_type
                     FROM       #tmp_neg_timecards zz
                     INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = zz.timecard_header_id
                                                                  AND tch.is_deleted = 0
                     INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                           AND ps.is_deleted = 0
                     INNER JOIN Capspay.Tc_Timecard_Header tch_old ON zz.timecard_header_adjusted_from_id = tch_old.timecard_header_id
                                                                      AND tch_old.is_deleted = 0
                     LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                              AND tcha.is_deleted = 0
                     WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                AND tch.is_deleted = 0
                                AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                                AND ISNULL(tcha.is_check_reissue, 0) = 0) sel ON sel.timecard_header_id_old = tax.timecard_header_id
          WHERE      tax.is_deleted = 0
                     AND sel.is_adjust_eor = 1

          SET @V_Adjustment_Type = (SELECT     TOP(1) tcha.adjustment_type
                                    FROM       CapsPay.Tc_Timecard_Header tch
                                    INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                    INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                    WHERE      tch.is_deleted = 0
                                               AND tcha.is_deleted = 0
                                               AND sheet.is_deleted = 0
                                               AND sheet.invoice_group_id = @P_Invoice_Group_Id);

          IF @V_Adjustment_Type = 'WRONG_EMPLOYEE'
            BEGIN
                --
                -- now set the net on pay-sheets for wrong-employee voids
                --
                IF OBJECT_ID('tempdb..#zz_wrong_employee_net') IS NOT NULL
                  DROP TABLE #zz_wrong_employee_net;

                SELECT     ps.pay_sheet_id,
                           ps.net_amount,
                           SUM(pp.amount) AS amount
                INTO       #zz_wrong_employee_net
                FROM       Capspay.Ps_Pay_Sheet ps
                INNER JOIN Capspay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.net_amount = 0
                                                    AND COALESCE(ps.check_number, 0) = 0
                                                    AND ps.is_deleted = 0
                                                    AND pp.is_deleted = 0
                WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                GROUP      BY
                  ps.pay_sheet_id,
                  ps.net_amount

                -- update net amount
                UPDATE Capspay.Ps_Pay_Sheet
                SET    net_amount = zz.amount
                FROM   Capspay.Ps_Pay_Sheet ps
                       INNER JOIN #zz_wrong_employee_net zz ON ps.pay_sheet_id = zz.pay_sheet_id
                WHERE  zz.amount != 0
            END

          IF OBJECT_ID('tempdb..#zz_wrong_employee_net') IS NOT NULL
            DROP TABLE #zz_wrong_employee_net;

          --
          SET @V_Bad_Rows = 0

          SELECT          @V_Bad_Rows = COUNT(*)
          FROM            (SELECT     tch.pay_sheet_id,
                                      tch.timecard_header_id,
                                      tax.tax_type_id,
                                      ps.pay_year_month,
                                      SUM(tax.amount) AS amount,
                                      SUM(tax.amount_calculated_on) AS calculated_on
                           FROM       #tmp_neg_timecards zz
                           INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = zz.timecard_header_id
                                                                        AND tch.is_deleted = 0
                           INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                           INNER JOIN Capspay.Tc_Timecard_Header tch_old ON tch_old.timecard_header_id = zz.timecard_header_adjusted_from_id
                                                                            AND tch_old.is_deleted = 0
                           INNER JOIN Capspay.Ps_Eor_Tax tax ON tch_old.timecard_header_id = tax.timecard_header_id
                                                                AND tax.is_deleted = 0
                           LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                           WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                      AND tch.is_deleted = 0
                                      AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                                      AND ISNULL(tcha.is_check_reissue, 0) = 0
                           GROUP      BY
                            tch.pay_sheet_id,
                            tch.timecard_header_id,
                            tax.tax_type_id,
                            ps.pay_year_month) pos
          LEFT OUTER JOIN(SELECT     tch.pay_sheet_id,
                                     tch.timecard_header_id,
                                     tax.tax_type_id,
                                     SUM(tax.amount) AS amount,
                                     SUM(tax.amount_calculated_on) AS calculated_on
                          FROM       Capspay.Tc_Timecard_Header tch
                          INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                AND ps.is_deleted = 0
                          INNER JOIN Capspay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                                               AND tax.is_deleted = 0
                          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                   AND tcha.is_deleted = 0
                          WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                     AND tch.is_deleted = 0
                                     AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                                     AND ISNULL(tcha.is_check_reissue, 0) = 0
                          GROUP      BY
                           tch.pay_sheet_id,
                           tch.timecard_header_id,
                           tax.tax_type_id) neg ON pos.pay_sheet_id = neg.pay_sheet_id
                                                   AND pos.timecard_header_id = neg.timecard_header_id
                                                   AND pos.tax_type_id = neg.tax_type_id
          WHERE           COALESCE(pos.amount, -1)
                          + COALESCE(neg.amount, 2) != 0
                           OR COALESCE(pos.calculated_on, -1)
                              + COALESCE(neg.calculated_on, 2) != 0

          IF COALESCE(@V_Bad_Rows, -1) != 0
            BEGIN
                SET @P_Message = 'Error copying negative rows for adjustment - please unconsolidate and try to preinvoice again.'

                RETURN;
            END
      END TRY

      BEGIN CATCH
          SET @V_Error = ERROR_NUMBER()
          SET @V_Error_Msg = ERROR_MESSAGE()

          RAISERROR('Error Code: %d. %s',16,1,@V_Error,@V_Error_Msg)
      END CATCH

      -- CLEAN UP
      IF OBJECT_ID('tempdb..#tmp_neg_timecards') IS NOT NULL
        DROP TABLE #tmp_neg_timecards;

      IF OBJECT_ID('tempdb..#zz_wrong_employee_net') IS NOT NULL
        DROP TABLE #zz_wrong_employee_net;

      IF OBJECT_ID('tempdb..#zz_wrong_employee_net') IS NOT NULL
        DROP TABLE #zz_wrong_employee_net;
  END 
GO


