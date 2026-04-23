SET Quoted_identifier ON
SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_reissue_check_pay_sheets] (@P_Invoice_Group_Id BIGINT,
                                                           @P_Pay_Date         DATE,
                                                           @P_User_Id          INT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      IF @P_Invoice_Group_Id IS NULL
          OR @P_User_Id IS NULL
        RETURN;

      BEGIN TRY
          SELECT     NULL AS reissue_pay_sheet_id,
                     tch_Orig.pay_sheet_id AS orig_pay_sheet_id,
                     MAX(IIF(tcha.is_negative_adjustment = 0, tcha.timecard_header_id, NULL)) AS positive_timecard_header_id,
                     MAX(IIF(tcha.is_negative_adjustment = 1, tcha.timecard_header_id, NULL)) AS negative_timecard_header_id,
                     MAX(tch_Orig.timecard_header_id) AS orig_timecard_header_id,
					 IIF(ISNULL(projemp.Is_Pay_To_Agent,0)=1,1,NULL) AS Is_Pay_To_Agent,
					 projemp.Agent_Id
          INTO       #tmp_keys
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_Orig ON tch_orig.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                            AND tch_orig.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
		  INNER JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id
														AND projemp.Is_Deleted=0
          INNER JOIN Capspay.Pa_Batch pb_orig ON pb_orig.batch_id = tch_Orig.batch_id
                                                 AND pb_orig.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv_orig ON inv_orig.invoice_id = pb_orig.invoice_id
                                                    AND inv_orig.is_deleted = 0
          WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                     AND inv.is_deleted = 0
          GROUP      BY
            tch_Orig.pay_sheet_id,projemp.Is_Pay_To_Agent,
					 projemp.Agent_Id

          SELECT     DISTINCT
                     pb.batch_id AS reissue_batch_id,
                     pb_orig.batch_id AS orig_batch_id,
                     NULL AS reissue_pay_sheet_id,
                     tch_Orig.pay_sheet_id AS orig_pay_sheet_id,
                     tch.eor_employee_id,
                     inv_orig.invoice_group_id AS orig_invoice_group_id,
                     inv.invoice_group_id AS reissue_invoice_group_id,
                     tch.timecard_header_id AS reissue_timecard_header_id,
                     tch_Orig.timecard_header_id AS orig_timecard_header_id,
                     0 AS is_void,
                     invg.Client_Id,
                     origSheet.pay_sheet_id,
                     origSheet.Paysheet_Vacation_Hours,
                     origSheet.Paysheet_Vacation_Accrued,
                      origSheet.Paysheet_Vacation_Taken
          INTO       #tmp_all_keys
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_Orig ON tch_orig.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                            AND tch_orig.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb_orig ON pb_orig.batch_id = tch_Orig.batch_id
                                                 AND pb_orig.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv_orig ON inv_orig.invoice_id = pb_orig.invoice_id
                                                    AND inv_orig.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet origSheet ON origSheet.pay_sheet_id = tch_Orig.pay_sheet_id
          INNER JOIN CapsPay.Pr_Invoice_Group AS invg ON invg.Invoice_Group_Id = inv_orig.Invoice_Group_Id
          WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                     AND inv.is_deleted = 0

        DROP TABLE IF EXISTS #max_pay_sheet_Id
        SELECT vae.Client_Id, vae.Eor_Employee_Id, MAX(pps.Pay_Sheet_Id) AS Pay_Sheet_Id
        INTO    #max_pay_sheet_Id
        FROM    #tmp_all_keys AS zps
        INNER JOIN CapsPay.Vacation_Accrual_Employee AS vae 
                ON vae.Client_Id = zps.Client_Id
                        AND vae.Eor_Employee_Id = zps.Eor_Employee_Id 
                        AND vae.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet AS pps
                ON pps.Eor_Employee_Id = vae.Eor_Employee_Id
                  AND pps.Is_Deleted = 0
        GROUP BY vae.Client_Id, vae.Eor_Employee_Id

        DROP TABLE IF EXISTS #max_pay_sheet_vac_details
        SELECT  maxps.Client_Id,
                pps.Eor_Employee_Id, 
                pps.Vacation_Qualified_Hours,
                pps.Vacation_Accrued,
                pps.Vacation_Taken,
                pps.Vacation_Balance,
                pps.Pay_Sheet_Id
        INTO #max_pay_sheet_vac_details
        FROM #max_pay_sheet_Id maxps
        INNER JOIN CapsPay.Ps_Pay_Sheet AS pps
                ON pps.Pay_Sheet_Id = maxps.Pay_Sheet_Id
        WHERE pps.Is_Deleted = 0;


        UPDATE ps
        SET   ps.vacation_balance = (maxpay.vacation_balance - zpay.Paysheet_Vacation_Accrued)  + zpay.Paysheet_Vacation_Taken,
              ps.Vacation_Accrued = maxpay.Vacation_Accrued - zpay.Paysheet_Vacation_Accrued,
              ps.Vacation_Taken = maxpay.Vacation_Taken	  - zpay.Paysheet_Vacation_Taken,
              ps.Vacation_Qualified_Hours = maxpay.Vacation_Qualified_Hours - zpay.Paysheet_Vacation_Hours
        from #max_pay_sheet_vac_details AS maxpay 
        INNER JOIN CapsPay.Ps_Pay_Sheet AS ps 
            ON ps.Pay_Sheet_Id = maxpay.Pay_Sheet_Id
        INNER JOIN #tmp_all_keys AS zpay 
            ON maxpay.Client_Id = zpay.Client_Id
        AND maxpay.Eor_Employee_Id = zpay.Eor_Employee_Id
        WHERE ps.Is_Deleted = 0



        SELECT  ps.vacation_balance,ps.Vacation_Accrued, ps.Vacation_Taken,ps.Vacation_Qualified_Hours,
                maxpay.Client_Id, maxpay.Eor_Employee_Id
        INTO #max_pay_sheet_Id_detail
        from #max_pay_sheet_vac_details AS maxpay 
        INNER JOIN CapsPay.Ps_Pay_Sheet AS ps 
            ON ps.Pay_Sheet_Id = maxpay.Pay_Sheet_Id
        INNER JOIN #tmp_all_keys AS zpay 
            ON maxpay.Client_Id = zpay.Client_Id
        AND maxpay.Eor_Employee_Id = zpay.Eor_Employee_Id
        WHERE ps.Is_Deleted = 0


          INSERT INTO Capspay.Ps_Pay_Sheet
                      (invoice_group_id,
                       eor_employee_id,
                       employee_type_id,
                       pay_sheet_reprint_id,
                       pay_date,
                       state_w4_effective_date,
                       pay_year,
                       pay_year_month,
                       pay_period_d,
                       pay_period_w,
                       pay_period_bw,
                       pay_period_sm,
                       pay_period_m,
                       pay_period_q,
                       pay_period_sa,
                       project_employee_id,
                       ssn,
                       eor_loan_out_corp_id,
                       is_pay_to_agent,
                       agent_id,
                       pay_frequency,
                       last_name,
                       first_name,
                       middle_initial,
                       payee,
                       eor_employee_address_res_id,
                       eor_employee_address_mail_id,
                       eor_employee_w4_fed_id,
                       net_amount,
                       expense_check_number,
                       check_number,
                       is_error,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       is_paper_less,
					             Check_Memo,
					             Vacation_Qualified_Hours,
					             Vacation_Accrued,
					             Vacation_Taken,
					             Vacation_Balance,
								       Paysheet_Vacation_Hours ,
								       Paysheet_Vacation_Accrued ,
								       Paysheet_Vacation_Taken
                       )
          SELECT    DISTINCT
                    @P_Invoice_Group_Id,
                    ps.eor_employee_id,
                    ps.employee_type_id,
                    #tmp_Keys.orig_pay_sheet_id AS pay_sheet_reprint_id,
                    @P_Pay_Date AS pay_date,
                    state_w4_effective_date,
                    YEAR(@P_Pay_Date) AS pay_year,
                    CONCAT(DATEPART(Yyyy, @P_Pay_Date), FORMAT(DATEPART(MONTH, @P_Pay_Date), '00')) AS pay_year_month,
                    DATEPART(Yyyy, @P_Pay_Date) * 1000 + DATEPART(Dd, @P_Pay_Date) AS pay_period_d,
                    DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Wk, @P_Pay_Date) AS pay_period_w,
                    DATEPART(Yyyy, @P_Pay_Date) * 100 + FLOOR(DATEPART(Wk, @P_Pay_Date) / 2) + DATEPART(Wk, @P_Pay_Date) % 2 AS pay_period_bw,
                    DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                          WHEN DATEPART(Dd, @P_Pay_Date) <= 15 THEN
                                                            ((DATEPART(Mm, @P_Pay_Date) * 2) - 1)
                                                          ELSE
                                                            (DATEPART(Mm, @P_Pay_Date) * 2)
                                                        END AS pay_period_sm,
                    CONCAT(DATEPART(Yyyy, @P_Pay_Date), DATEPART(MONTH, @P_Pay_Date)) AS pay_period_m,
                    DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Qq, @P_Pay_Date) AS pay_period_q,
                    DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                          WHEN DATEPART(Mm, @P_Pay_Date) < 7 THEN
                                                            1
                                                          ELSE
                                                            2
                                                        END AS pay_period_sa,
                    project_employee_id,
                    emp_m.SSN,
                    ps.eor_loan_out_corp_id,
					ISNULL(#tmp_keys.Is_Pay_To_Agent, emp.Is_Pay_To_Agent) AS is_pay_to_agent,
                    IIF(#tmp_keys.Is_Pay_To_Agent = 1, #tmp_keys.Agent_Id, emp.Agent_Id) AS agent_id,
                    ps.pay_frequency,
                    emp_m.Last_Name,
                    emp_m.First_Name,
                    emp_m.Middle_Initial,
                    IIF(emp.Employee_Type_Id=2,CONCAT(ISNULL(loc_corp.Corp_Name,''),' /FSO ',emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name),CONCAT(emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name)) AS Payee,
                    res_address.eor_employee_address_id AS eor_employee_address_res_id,
                    mail_address.eor_employee_address_id AS eor_employee_address_mail_id,
                    ps.eor_employee_w4_fed_id,
                    ps.net_amount,
                    NULL AS expense_check_number,
                    NULL AS check_number,
                    0 AS is_error,
                    0 AS is_deleted,
                    0 AS update_count,
                    GETDATE() AS created_on,
                    GETDATE() AS updated_on,
                    @P_User_Id AS updated_by,
                    ps.is_paper_less AS is_paper_less, 
					          ps.Check_Memo ,
					          maxdet.Vacation_Qualified_Hours+ tak.Paysheet_Vacation_Hours,
					          maxdet.Vacation_Accrued + tak.Paysheet_Vacation_Accrued,
					          maxdet.Vacation_Taken  + tak.Paysheet_Vacation_Taken,
					          maxdet.Vacation_Balance + tak.Paysheet_Vacation_Accrued -  tak.Paysheet_Vacation_Taken,
                    tak.Paysheet_Vacation_Hours,
                    tak.Paysheet_Vacation_Accrued,
                    tak.Paysheet_Vacation_Taken
          FROM      Capspay.Ps_Pay_Sheet ps
          JOIN      #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = ps.pay_sheet_id
          JOIN #tmp_all_keys AS tak ON tak.orig_pay_sheet_id = ps.Pay_Sheet_Id
		INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted=0
          INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND emp_m.Is_Deleted=0
		LEFT JOIN Capspay.Eo_Eor_Employee_Address res_address ON res_address.eor_employee_id = ps.eor_employee_id
                                                                   AND res_address.is_deleted = 0
                                                                   AND res_address.is_latest = 1
                                                                   AND res_address.addr_type = 'P'
          LEFT JOIN Capspay.Eo_Eor_Employee_Address mail_address ON mail_address.eor_employee_id = ps.eor_employee_id
                                                                    AND mail_address.is_deleted = 0
                                                                    AND mail_address.is_latest = 1
                                                                    AND mail_address.addr_type = 'M'
																	AND mail_address.is_mailing_active = 1
          LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc_corp ON loc_corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND loc_corp.Is_Deleted=0
          LEFT JOIN #max_pay_sheet_Id_detail maxdet ON maxdet.Client_Id = tak.Client_Id AND maxdet.Eor_Employee_Id = tak.Eor_Employee_Id
		WHERE     ps.is_deleted = 0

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
					       ps.Pay_Sheet_Id,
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
				  FROM      Capspay.Ps_Pay_Sheet ps
				  JOIN      #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = ps.Pay_Sheet_Id
					INNER JOIN CapsPay.Vacation_Accrual_Process_Data vacpd ON #tmp_keys.orig_pay_sheet_id = vacpd.Pay_Sheet_Id AND vacpd.Is_Deleted = 0 
					WHERE     ps.is_deleted = 0
					AND vacpd.Vacation_Accrual_Employee_Id IS NOT NULL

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
					       ps.Pay_Sheet_Id,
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
					       NULL
				  FROM      Capspay.Ps_Pay_Sheet ps
				  JOIN      #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = ps.Pay_Sheet_Reprint_Id
					INNER JOIN CapsPay.Vacation_Accrual_Process_Data vacpd ON #tmp_keys.orig_pay_sheet_id = vacpd.Pay_Sheet_Id AND vacpd.Is_Deleted = 0 
					WHERE     ps.is_deleted = 0
					AND vacpd.Vacation_Accrual_Employee_Id IS NOT NULL

          --Updating temp table with reissued pay_sheet_id
          UPDATE #tmp_keys
          SET    reissue_pay_sheet_id = ps_reissue.pay_sheet_id
          FROM   #tmp_keys
                 INNER JOIN Capspay.Ps_Pay_Sheet ps_reissue ON ps_reissue.pay_sheet_reprint_id = #tmp_Keys.orig_pay_sheet_id
          WHERE  ps_reissue.invoice_group_id = @P_Invoice_Group_Id

          UPDATE #tmp_all_keys
          SET    reissue_pay_sheet_id = ps_reissue.pay_sheet_id
          FROM   #tmp_all_keys
                 INNER JOIN Capspay.Ps_Pay_Sheet ps_reissue ON ps_reissue.pay_sheet_reprint_id = #tmp_All_Keys.orig_pay_sheet_id
                                                               AND ps_reissue.is_deleted = 0
          WHERE  ps_reissue.invoice_group_id = @P_Invoice_Group_Id

          UPDATE #tmp_all_keys
          SET    is_void = 1
          FROM   #tmp_all_keys
                 INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = #tmp_All_Keys.reissue_timecard_header_id
                                                                          AND tcha.is_deleted = 0
          WHERE  ISNULL(tcha.is_void_check, 0) = 1

          --Updating timecard table with reissued pay_sheet_id
          UPDATE tch
          SET    Pay_Sheet_Id = #tmp_All_Keys.reissue_pay_sheet_id
          FROM   Capspay.Tc_Timecard_Header tch
                 --INNER JOIN #tmp_keys ON tch.Timecard_Header_Id=#tmp_keys.positive_timecard_header_id
                 INNER JOIN #tmp_all_keys ON #tmp_All_Keys.reissue_timecard_header_id = tch.timecard_header_id

          --negetive Payment Lines
          INSERT INTO Capspay.Ps_Payment
                      (pay_sheet_id,
                       bank_id,
                       ps_payment_void_from_id,
                       ps_payment_reissue_from_id,
                       payment_type,
                       is_sep_expense,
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
                       is_deleted,
                       update_count,
                       created_on,
                       cleared_datetime,
                       updated_on,
                       updated_by,
                       timecard_header_void_id)
          SELECT     DISTINCT
                     #tmp_Keys.reissue_pay_sheet_id,
                     bank_id,
                     pp.ps_payment_id AS ps_payment_void_from_id,
                     NULL AS ps_payment_reissue_from_id,
                     pp.payment_type AS payment_type,
                     is_sep_expense,
                     'V' AS payment_status,
                     payment_number,
                     -amount,
                     check_number,
                     bank_name,
                     bank_route,
                     acct_type,
                     bank_acct,
                     limit_amount,
                     memo_line,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     NULL AS cleared_datetime,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     negative_timecard_header_id AS timecard_header_void_id
          FROM       Capspay.Ps_Payment pp
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pp.pay_sheet_id
          WHERE      pp.is_deleted = 0
                     AND pp.amount > 0;

          --Positive Deduction Lines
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
                     #tmp_Keys.reissue_pay_sheet_id,
                     pd.eor_employee_garnishment_id AS eor_employee_garnishment_id,
                     pd.eor_employee_minor_trust_fund_id AS eor_employee_minor_trust_fund_id,
                     deduction_date,
                     amount,
                     calc_by,
                     amount_calculated_on,
                     is_not_taken,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by,
                     pd.work_period,
                     NULL
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pd.pay_sheet_id
          WHERE      pd.is_deleted = 0
                     AND pd.amount > 0;

          --Negative Deduction Lines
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
                     #tmp_Keys.reissue_pay_sheet_id,
                     pd.eor_employee_garnishment_id AS eor_employee_garnishment_id,
                     pd.eor_employee_minor_trust_fund_id AS eor_employee_minor_trust_fund_id,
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
                     pd.work_period,
                     pd.ps_deduction_id
          FROM       Capspay.Ps_Deduction pd
          INNER JOIN #tmp_keys ON #tmp_Keys.orig_pay_sheet_id = pd.pay_sheet_id
          WHERE      pd.is_deleted = 0
                     AND pd.amount > 0;

          INSERT INTO Capspay.Ps_Eor_Tax
                      (timecard_header_id,
                       tax_type_id,
                       state_w4_effective_date,
                       is_employee_tax,
                       is_supplemental_pay,
                       is_pending,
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
                       timecard_header_void_id,
					   Is_Courtesy_Tax)
          SELECT     DISTINCT
                     #tmp_All_Keys.reissue_timecard_header_id,
                     eor_tax.tax_type_id,
                     eor_tax.state_w4_effective_date,
                     eor_tax.is_employee_tax,
                     eor_tax.is_supplemental_pay,
                     eor_tax.is_pending,
                     eor_tax.country,
                     eor_tax.state,
                     eor_tax.amount,
                     eor_tax.amount_calculated_on,
                     eor_tax.taxable_amount,
                     eor_tax.tax_rate,
                     eor_tax.geocode,
                     eor_tax.pay_year_month,
                     eor_tax.orig_pay_year_month,
                     eor_tax.tax_type,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Timecard_Header_Void_Id,
					 eor_tax.Is_Courtesy_Tax
          FROM       #tmp_all_keys
          INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON eor_tax.timecard_header_id = #tmp_All_Keys.orig_timecard_header_id
                                                   AND eor_tax.is_deleted = 0
          WHERE      is_void = 0

          INSERT INTO Capspay.Ps_Eor_Tax
                      (timecard_header_id,
                       tax_type_id,
                       state_w4_effective_date,
                       is_employee_tax,
                       is_supplemental_pay,
                       is_pending,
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
                       timecard_header_void_id,
					   Is_Courtesy_Tax)
          SELECT     DISTINCT
                     reissue_timecard_header_id,
                     eor_tax.tax_type_id,
                     eor_tax.state_w4_effective_date,
                     eor_tax.is_employee_tax,
                     eor_tax.is_supplemental_pay,
                     eor_tax.is_pending,
                     eor_tax.country,
                     eor_tax.state,
                     -eor_tax.amount,
                     -eor_tax.amount_calculated_on,
                     -eor_tax.taxable_amount,
                     -eor_tax.tax_rate,
                     eor_tax.geocode,
                     eor_tax.pay_year_month,
                     eor_tax.orig_pay_year_month,
                     eor_tax.tax_type,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     reissue_timecard_header_id AS timecard_header_void_id,
					 eor_tax.Is_Courtesy_Tax
          FROM       #tmp_all_keys
          INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON eor_tax.timecard_header_id = #tmp_All_Keys.orig_timecard_header_id
                                                   AND eor_tax.is_deleted = 0
          WHERE      is_void = 1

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.reissue_timecard_header_id AS positive_timecard_header_id,
                     tcb_ded.deduction_type_id,
                     tcb_ded.schedule_occupation_id,
                     tcb_ded.work_date,
                     tcb_ded.work_state,
                     tcb_ded.is_flat,
                     tcb_ded.amount_billed_on,
                     tcb_ded.taxable_amount,
                     tcb_ded.tax_rate,
                     tcb_ded.calc_by,
                     tcb_ded.amount,
                     tcb_ded.description,
                     tcb_ded.country,
                     tcb_ded.state,
                     tcb_ded.client_prod_job_num_id,
                     tcb_ded.tk1_val_fringe,
                     tcb_ded.tk1_val,
                     tcb_ded.tk2_val,
                     tcb_ded.tk3_val,
                     tcb_ded.tk4_val,
                     tcb_ded.tk5_val,
                     tcb_ded.tk6_val,
                     tcb_ded.tk7_val,
                     tcb_ded.tk8_val,
                     tcb_ded.tk9_val,
                     tcb_ded.tk10_val,
                     tcb_ded.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Deduction tcb_ded
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_ded.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_ded.is_deleted = 0
                     AND is_void = 0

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.reissue_timecard_header_id,
                     tcb_ded.deduction_type_id,
                     tcb_ded.schedule_occupation_id,
                     tcb_ded.work_date,
                     tcb_ded.work_state,
                     tcb_ded.is_flat,
                     -tcb_ded.amount_billed_on,
                     -tcb_ded.taxable_amount,
                     -tcb_ded.tax_rate,
                     tcb_ded.calc_by,
                     -tcb_ded.amount,
                     tcb_ded.description,
                     tcb_ded.country,
                     tcb_ded.state,
                     tcb_ded.client_prod_job_num_id,
                     tcb_ded.tk1_val_fringe,
                     tcb_ded.tk1_val,
                     tcb_ded.tk2_val,
                     tcb_ded.tk3_val,
                     tcb_ded.tk4_val,
                     tcb_ded.tk5_val,
                     tcb_ded.tk6_val,
                     tcb_ded.tk7_val,
                     tcb_ded.tk8_val,
                     tcb_ded.tk9_val,
                     tcb_ded.tk10_val,
                     tcb_ded.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Deduction tcb_ded
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_ded.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_ded.is_deleted = 0
                     AND is_void = 1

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.reissue_timecard_header_id AS positive_timecard_header_id,
                     tcb_fee.fee_type_id,
                     tcb_fee.wc_code_id,
                     tcb_fee.wc_state_id,
                     tcb_fee.fr_fringe_line_id,
                     tcb_fee.line_type,
                     tcb_fee.schedule_occupation_id,
                     tcb_fee.work_date,
                     tcb_fee.work_state,
                     tcb_fee.is_flat,
                     tcb_fee.amount_billed_on,
                     tcb_fee.taxable_amount,
                     tcb_fee.tax_rate,
                     tcb_fee.calc_by,
                     tcb_fee.amount,
                     tcb_fee.description,
                     tcb_fee.country,
                     tcb_fee.state,
                     tcb_fee.client_prod_job_num_id,
                     tcb_fee.tk1_val_fringe,
                     tcb_fee.tk1_val,
                     tcb_fee.tk2_val,
                     tcb_fee.tk3_val,
                     tcb_fee.tk4_val,
                     tcb_fee.tk5_val,
                     tcb_fee.tk6_val,
                     tcb_fee.tk7_val,
                     tcb_fee.tk8_val,
                     tcb_fee.tk9_val,
                     tcb_fee.tk10_val,
                     tcb_fee.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Fee tcb_fee
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_fee.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_fee.is_deleted = 0
                     AND is_void = 0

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.reissue_timecard_header_id,
                     tcb_fee.fee_type_id,
                     tcb_fee.wc_code_id,
                     tcb_fee.wc_state_id,
                     tcb_fee.fr_fringe_line_id,
                     tcb_fee.line_type,
                     tcb_fee.schedule_occupation_id,
                     tcb_fee.work_date,
                     tcb_fee.work_state,
                     tcb_fee.is_flat,
                     -tcb_fee.amount_billed_on,
                     -tcb_fee.taxable_amount,
                     -tcb_fee.tax_rate,
                     tcb_fee.calc_by,
                     -tcb_fee.amount,
                     tcb_fee.description,
                     tcb_fee.country,
                     tcb_fee.state,
                     tcb_fee.client_prod_job_num_id,
                     tcb_fee.tk1_val_fringe,
                     tcb_fee.tk1_val,
                     tcb_fee.tk2_val,
                     tcb_fee.tk3_val,
                     tcb_fee.tk4_val,
                     tcb_fee.tk5_val,
                     tcb_fee.tk6_val,
                     tcb_fee.tk7_val,
                     tcb_fee.tk8_val,
                     tcb_fee.tk9_val,
                     tcb_fee.tk10_val,
                     tcb_fee.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Fee tcb_fee
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_fee.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_fee.is_deleted = 0
                     AND is_void = 1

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.reissue_timecard_header_id AS positive_timecard_header_id,
                     tcb_tax.tax_type_id,
                     tcb_tax.schedule_occupation_id,
                     tcb_tax.work_date,
                     tcb_tax.work_state,
                     tcb_tax.is_flat,
                     tcb_tax.amount_billed_on,
                     tcb_tax.taxable_amount,
                     tcb_tax.tax_rate,
                     tcb_tax.calc_by,
                     tcb_tax.amount,
                     tcb_tax.description,
                     tcb_tax.country,
                     tcb_tax.state,
                     tcb_tax.client_prod_job_num_id,
                     tcb_tax.tk1_val_fringe,
                     tcb_tax.tk1_val,
                     tcb_tax.tk2_val,
                     tcb_tax.tk3_val,
                     tcb_tax.tk4_val,
                     tcb_tax.tk5_val,
                     tcb_tax.tk6_val,
                     tcb_tax.tk7_val,
                     tcb_tax.tk8_val,
                     tcb_tax.tk9_val,
                     tcb_tax.tk10_val,
                     tcb_tax.tk_work_state,
                     tcb_tax.tax_type,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Tax tcb_tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_tax.is_deleted = 0
                     AND is_void = 0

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.reissue_timecard_header_id,
                     tcb_tax.tax_type_id,
                     tcb_tax.schedule_occupation_id,
                     tcb_tax.work_date,
                     tcb_tax.work_state,
                     tcb_tax.is_flat,
                     -tcb_tax.amount_billed_on,
                     -tcb_tax.taxable_amount,
                     -tcb_tax.tax_rate,
                     tcb_tax.calc_by,
                     -tcb_tax.amount,
                     tcb_tax.description,
                     tcb_tax.country,
                     tcb_tax.state,
                     tcb_tax.client_prod_job_num_id,
                     tcb_tax.tk1_val_fringe,
                     tcb_tax.tk1_val,
                     tcb_tax.tk2_val,
                     tcb_tax.tk3_val,
                     tcb_tax.tk4_val,
                     tcb_tax.tk5_val,
                     tcb_tax.tk6_val,
                     tcb_tax.tk7_val,
                     tcb_tax.tk8_val,
                     tcb_tax.tk9_val,
                     tcb_tax.tk10_val,
                     tcb_tax.tk_work_state,
                     tcb_tax.tax_type,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Tax tcb_tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_tax.is_deleted = 0
                     AND is_void = 1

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.reissue_timecard_header_id AS positive_timecard_header_id,
                     tcb_wcomp.wc_code_id,
                     tcb_wcomp.wc_state_id,
                     tcb_wcomp.schedule_occupation_id,
                     tcb_wcomp.work_date,
                     tcb_wcomp.work_state,
                     tcb_wcomp.is_flat,
                     tcb_wcomp.amount_billed_on,
                     tcb_wcomp.taxable_amount,
                     tcb_wcomp.tax_rate,
                     tcb_wcomp.calc_by,
                     tcb_wcomp.amount,
                     tcb_wcomp.description,
                     tcb_wcomp.country,
                     tcb_wcomp.state,
                     tcb_wcomp.client_prod_job_num_id,
                     tcb_wcomp.tk1_val_fringe,
                     tcb_wcomp.tk1_val,
                     tcb_wcomp.tk2_val,
                     tcb_wcomp.tk3_val,
                     tcb_wcomp.tk4_val,
                     tcb_wcomp.tk5_val,
                     tcb_wcomp.tk6_val,
                     tcb_wcomp.tk7_val,
                     tcb_wcomp.tk8_val,
                     tcb_wcomp.tk9_val,
                     tcb_wcomp.tk10_val,
                     tcb_wcomp.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Workers_Comp tcb_wcomp
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_wcomp.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_wcomp.is_deleted = 0
                     AND is_void = 0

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
                       updated_by,
                       temp_id)
          SELECT     #tmp_All_Keys.reissue_timecard_header_id,
                     tcb_wcomp.wc_code_id,
                     tcb_wcomp.wc_state_id,
                     tcb_wcomp.schedule_occupation_id,
                     tcb_wcomp.work_date,
                     tcb_wcomp.work_state,
                     tcb_wcomp.is_flat,
                     -tcb_wcomp.amount_billed_on,
                     -tcb_wcomp.taxable_amount,
                     -tcb_wcomp.tax_rate,
                     tcb_wcomp.calc_by,
                     -tcb_wcomp.amount,
                     tcb_wcomp.description,
                     tcb_wcomp.country,
                     tcb_wcomp.state,
                     tcb_wcomp.client_prod_job_num_id,
                     tcb_wcomp.tk1_val_fringe,
                     tcb_wcomp.tk1_val,
                     tcb_wcomp.tk2_val,
                     tcb_wcomp.tk3_val,
                     tcb_wcomp.tk4_val,
                     tcb_wcomp.tk5_val,
                     tcb_wcomp.tk6_val,
                     tcb_wcomp.tk7_val,
                     tcb_wcomp.tk8_val,
                     tcb_wcomp.tk9_val,
                     tcb_wcomp.tk10_val,
                     tcb_wcomp.tk_work_state,
                     0 AS Is_Deleted,
                     0 AS Update_Count,
                     GETDATE() AS Created_On,
                     GETDATE() AS Updated_On,
                     @P_User_Id AS Updated_By,
                     NULL AS Temp_Id
          FROM       Capspay.Tc_Timecard_Billing_Workers_Comp tcb_wcomp
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb_wcomp.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_all_keys ON #tmp_All_Keys.orig_timecard_header_id = tch.timecard_header_id
          WHERE      tcb_wcomp.is_deleted = 0
                     AND is_void = 1

------------------------------------------------------------------------------------------------------------------------------------------------
                --Year End Process for W2 Adjustments
                -- Check for w2 adjustments
                -- check for eor taxes 
				DECLARE @V_Previous_Year INT
				DECLARE @V_Eor_Status VARCHAR(100)
				DECLARE @V_Total_Net_Amount DECIMAL(18,2)
				DECLARE @V_Eor_W2_Last_Work_Date DATE
                SET @V_Previous_Year = 0;
				DECLARE @V_Is_Reissue_PY BIT=0;
				SET @V_Is_Reissue_PY=ISNULL((SELECT TOP 1 1
	                                FROM CapsPay.Ps_Pay_Sheet ps 
									JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
									JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
									WHERE ps.Invoice_Group_Id=@P_Invoice_Group_Id AND tcha.Adjustment_Type = 'REISSUE_CHECK_PRIOR'),0)

                SELECT     @V_Previous_Year = MIN(CONVERT(INT, (LEFT(CONVERT(CHAR, Pt.orig_pay_year_month), 4))))
                FROM       Capspay.Ps_Eor_Tax pt
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Pt.timecard_header_id
                INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                           AND Pt.is_deleted = 0
                           AND Ps.is_deleted = 0
                           AND Pt.orig_pay_year_month IS NOT NULL
                           AND Pt.is_employee_tax = 1

				UPDATE CapsPay.Pr_Invoice_Group
				SET    is_prior_year_w2 = 1,
					   is_adjusted_pre_close_w2 = 1
				FROM   CapsPay.Pr_Invoice_Group invg
					   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = invg.invoice_group_id
													   AND ps.is_deleted = 0
					   JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
															  AND tch.is_deleted = 0
					   JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
																		  AND tcha.is_deleted = 0
				WHERE  tcha.adjustment_type = 'REISSUE_CHECK_PRIOR' AND invg.Invoice_Group_Id = @P_Invoice_Group_Id

				-- For CORP employyes who does not have employee taxes and doing adjustment.
                -- Will remove below if block after Jan 31.
                IF @V_Previous_Year IS NULL
                  BEGIN
                      SELECT     @V_Previous_Year = YEAR(ps1.pay_date)
                      FROM       Capspay.Ps_Pay_Sheet ps1
                      INNER JOIN Capspay.Tc_Timecard_Header tch1 ON Tch1.pay_sheet_id = ps1.pay_sheet_id
                      INNER JOIN(SELECT     MAX(Tch.timecard_header_adjusted_from_id) AS timecard_header_adjusted_from_id
                                 FROM       Capspay.Tc_Timecard_Header tch
                                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = Tch.pay_sheet_id
                                                                       AND ps.is_deleted = 0
                                 WHERE      Tch.is_deleted = 0
                                            AND ps.invoice_group_id = @P_Invoice_Group_Id) cur ON Cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
                      WHERE      Tch1.is_deleted = 0
                                 AND ps1.is_deleted = 0
                  END

				IF EXISTS (   SELECT 1
							  FROM   CapsPay.Aa_Eor_Status
							  WHERE  eor_status IN ( 'Pre-Close', 'PreClose' )
									 AND Eor_Year = @V_Previous_Year
									 AND W2_Period_Last_Work_Date IS NULL )
				BEGIN
					RETURN;
				END;

                SELECT     @V_Eor_Status = CONVERT(VARCHAR, eor_status),
							@V_Eor_W2_Last_Work_Date = st.W2_Period_Last_Work_Date
                FROM       Capspay.Aa_Eor_Status st
                INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.eor_id = St.eor_id
                WHERE      Ig.invoice_group_id = @P_Invoice_Group_Id
                           AND St.eor_year = @V_Previous_Year

                IF iif(@V_Previous_Year != 0
                       AND @V_Previous_Year != YEAR(GETDATE()), 1, 0) = 1
					   
                   AND (@V_Eor_Status = 'Pre-Close'
                         OR @V_Eor_Status = 'PreClose')
					AND @V_Is_Reissue_PY = 0
                  BEGIN
                      UPDATE Capspay.Pr_Invoice_Group
                      SET    is_prior_year_w2 = 1,
                             is_adjusted_pre_close_w2 = 1
                      WHERE  invoice_group_id = @P_Invoice_Group_Id

                      SET @V_Total_Net_Amount = 0

                      SELECT @V_Total_Net_Amount = SUM(net_amount)
                      FROM   Capspay.Ps_Pay_Sheet
                      WHERE  invoice_group_id = @P_Invoice_Group_Id

                      UPDATE Capspay.Ps_Pay_Sheet
                      SET    pay_date = @V_Eor_W2_Last_Work_Date,
                             pay_year_month = concat(@V_Previous_Year, MONTH(@V_Eor_W2_Last_Work_Date)),
                             pay_year = @V_Previous_Year,
                             pay_period_d = concat(@V_Previous_Year, '365'),
                             pay_period_w = concat(@V_Previous_Year, '52'),
                             pay_period_bw = concat(@V_Previous_Year, '26'),
                             pay_period_sm = concat(@V_Previous_Year, '24'),
                             pay_period_m = concat(@V_Previous_Year, MONTH(@V_Eor_W2_Last_Work_Date)),
                             pay_period_q = concat(@V_Previous_Year, '04'),
                             pay_period_sa = concat(@V_Previous_Year, '02')
                      WHERE  invoice_group_id = @P_Invoice_Group_Id

                      UPDATE Capspay.Pr_Invoice_Group
                      SET    pay_date = @V_Eor_W2_Last_Work_Date,
                             finalized_date = @V_Eor_W2_Last_Work_Date
                      WHERE  invoice_group_id = @P_Invoice_Group_Id

                      UPDATE Capspay.Ps_Eor_Tax
                      SET    pay_year_month = concat(@V_Previous_Year, MONTH(@V_Eor_W2_Last_Work_Date)) --Every year for W2 adjustment this has to be updated.
                      FROM   Capspay.Ps_Eor_Tax tax
                             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                                          AND tch.is_deleted = 0
                             INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                             AND ps.is_deleted = 0
                             AND Tax.is_deleted = 0
					END

--update net
EXEC CapsPay.usp_update_invoice_net @P_Invoice_Group_Id;
------------------------------------------------------------------------------------------------------------------------------------------------
/*consolidate payment lines*/
EXEC CapsPay.usp_consolidate_billing_fee_payment_line_by_Invoice_group @P_Invoice_Group_Id

      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

