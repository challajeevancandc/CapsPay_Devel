SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_process_void_adjustment]
    (
      @P_Invoice_Group_Id BIGINT,
      @P_User_Id INT,
      @P_Void_Type VARCHAR(20),
      @P_Net_Returned BIT
    )
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN  
        IF OBJECT_ID('tempdb..#zz_pay_sheets') IS NOT NULL
            DROP TABLE #zz_pay_sheets;

        IF OBJECT_ID('tempdb..#tmp_ded_detais') IS NOT NULL
            DROP TABLE #tmp_ded_detais;

        DECLARE @V_Recoup_Deduction_Count INT = 0;
        DECLARE @V_Offset_Deduction_Count INT = 0;
        DECLARE @V_Warning_Message TABLE (
		Warn_Message VARCHAR(255)) ;
      -- Get all invoice sheets
        SELECT  sheet.pay_sheet_id,
                origSheet.pay_sheet_id AS orig_pay_sheet_id,
                origSheet.net_amount,
                tcha.Is_Force_Mtf_Refund,
                tcha.Is_Force_Garnishments_Refund,
				tcha.Adjustment_Type,
				tcha.Is_Void_Check,
				origSheet.Vacation_Qualified_Hours,
				origSheet.Vacation_Accrued,
				origSheet.Vacation_Taken
        INTO    #zz_pay_sheets
        FROM    Capspay.Ps_Pay_Sheet sheet
                INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                INNER JOIN Capspay.Tc_Timecard_Header origTch ON origTch.timecard_header_id = tch.timecard_header_adjusted_from_id
                INNER JOIN Capspay.Ps_Pay_Sheet origSheet ON origSheet.pay_sheet_id = origTch.pay_sheet_id
        WHERE   sheet.is_deleted = 0
                AND tch.is_deleted = 0
                AND tcha.is_deleted = 0
                AND origTch.is_deleted = 0
                AND origSheet.is_deleted = 0
                AND sheet.invoice_group_id = @P_Invoice_Group_Id;

	 -- Update netgetive amount
        UPDATE  CapsPay.Ps_Pay_Sheet
        SET     Net_Amount = -t1.Net_Amount, Vacation_Qualified_Hours = t1.Vacation_Qualified_Hours,Vacation_Accrued = t1.Vacation_Accrued, Vacation_Taken = t1.Vacation_Taken
        FROM    CapsPay.Ps_Pay_Sheet sheet
                INNER JOIN #zz_pay_sheets t1 ON t1.Pay_Sheet_Id = sheet.Pay_Sheet_Id
        WHERE   sheet.Is_Deleted = 0
                AND sheet.Invoice_Group_Id = @P_Invoice_Group_Id;

          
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

				   SELECT 
				   t1.Pay_Sheet_Id,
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
				   FROM    CapsPay.Ps_Pay_Sheet sheet
				   INNER JOIN #zz_pay_sheets t1 ON t1.Pay_Sheet_Id = sheet.Pay_Sheet_Id
				   INNER JOIN CapsPay.Vacation_Accrual_Process_Data vacpd ON t1.orig_pay_sheet_id = vacpd.Pay_Sheet_Id AND vacpd.Is_Deleted = 0 
				   WHERE   sheet.Is_Deleted = 0
                                   AND  sheet.Invoice_Group_Id = @P_Invoice_Group_Id			  
				   AND 	ISNULL(t1.Adjustment_Type, '') != 'CUSTOMER_VOID' AND ISNULL(t1.Is_Void_Check, 0) != 1;		   
		
	DROP TABLE IF EXISTS #vacc_client_emp
	DROP TABLE IF EXISTS #Vacc_Pay_Sheet
	 -- Get client , employee, vacation accrued from voided paysheet
	 IF NOT EXISTS ( SELECT '1' FROM    CapsPay.Ps_Pay_Sheet sheet
                                INNER JOIN #zz_pay_sheets t1 ON t1.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                INNER JOIN CapsPay.Vacation_Accrual_Process_Data vacpd ON t1.orig_pay_sheet_id = vacpd.Pay_Sheet_Id AND vacpd.Is_Deleted = 0 
                                INNER JOIN CapsPay.Pr_Invoice_Group AS ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id AND ig.Is_Deleted = 0
                                WHERE   sheet.Is_Deleted = 0
				AND  sheet.Vacation_Accrued >0.00
				AND ISNULL(t1.Adjustment_Type, '') = 'CUSTOMER_VOID'
                                AND sheet.Invoice_Group_Id = @P_Invoice_Group_Id
			)
	BEGIN 
        SELECT   ig.Client_Id, sheet.Eor_Employee_Id, sheet.Pay_Sheet_Id,sheet.Vacation_Accrued,sheet.Vacation_Taken
	         ,sheet.Paysheet_Vacation_Accrued,sheet.Paysheet_Vacation_Taken ,sheet.Paysheet_Vacation_Hours ,
		CAST( '' AS VARCHAR(30)) AS Adjustment_Type
        INTO    #vacc_client_emp 
        FROM    CapsPay.Ps_Pay_Sheet sheet
                                INNER JOIN #zz_pay_sheets t1 ON t1.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                INNER JOIN CapsPay.Vacation_Accrual_Process_Data vacpd ON t1.orig_pay_sheet_id = vacpd.Pay_Sheet_Id AND vacpd.Is_Deleted = 0 
                                INNER JOIN CapsPay.Pr_Invoice_Group AS ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id AND ig.Is_Deleted = 0
                                WHERE   sheet.Is_Deleted = 0
                                AND sheet.Invoice_Group_Id = @P_Invoice_Group_Id;
        
        SELECT #vacc_client_emp.Client_Id, #vacc_client_emp.Eor_Employee_Id, MAX(ps.Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
        INTO #Vacc_Pay_Sheet
        FROM #vacc_client_emp 
                INNER JOIN 	CapsPay.Vacation_Accrual_Employee     AS vacemp WITH (NOLOCK) ON	vacemp.Client_Id = #vacc_client_emp.Client_Id AND vacemp.Eor_Employee_Id = #vacc_client_emp.Eor_Employee_Id
                INNER JOIN  CapsPay.Vacation_Accrual_Process_Data AS vacdata WITH (NOLOCK) ON vacdata.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id AND vacemp.Is_Deleted = 0 AND vacdata.Is_Deleted = 0
                                        AND vacdata.Vacation_Accrual_Processed_Data_Id =
                                                (
                                                        SELECT MAX(p2.Vacation_Accrual_Processed_Data_Id)
                                                        FROM CapsPay.Vacation_Accrual_Process_Data p2
                                                        WHERE p2.Vacation_Accrual_Processed_Data_Id = vacdata.Vacation_Accrual_Processed_Data_Id
                                                                AND p2.Is_Deleted = 0
                                                )


                INNER JOIN  CapsPay.Ps_Pay_Sheet AS ps ON	ps.Eor_Employee_Id	= vacemp.Eor_Employee_Id AND ps.Pay_Sheet_Id = vacdata.Pay_Sheet_Id AND ps.Is_Deleted	= 0
                GROUP BY #vacc_client_emp.Client_Id, #vacc_client_emp.Eor_Employee_Id

	UPDATE  sheet
        SET     sheet.vacation_balance =  (sheet.vacation_balance - vce.Paysheet_Vacation_Accrued)  + vce.Paysheet_Vacation_Taken,
		sheet.Vacation_Accrued =   sheet.Vacation_Accrued - vce.Paysheet_Vacation_Accrued,
		sheet.Vacation_Taken   =   sheet.Vacation_Taken	  - vce.Paysheet_Vacation_Taken,
                sheet.Vacation_Qualified_Hours =  sheet.Vacation_Qualified_Hours - sheet.Paysheet_Vacation_Hours
        FROM    #Vacc_Pay_Sheet vaccpay
		INNER JOIN CapsPay.Ps_Pay_Sheet sheet  ON sheet.Eor_Employee_Id = vaccpay.Eor_Employee_Id AND sheet.Pay_Sheet_Id = vaccpay.Pay_Sheet_Id
		INNER JOIN #vacc_client_emp AS vce ON vce.Eor_Employee_Id = sheet.Eor_Employee_Id AND vce.Eor_Employee_Id = vaccpay.Eor_Employee_Id
        WHERE   sheet.Is_Deleted = 0
		AND 	vaccpay.Pay_Sheet_Id <> vce.Pay_Sheet_Id
      END 
	ELSE
        BEGIN 
	DROP TABLE IF EXISTS #vacc_client_emp1
		DROP TABLE IF EXISTS #Vacc_Pay_Sheet1

        SELECT   ig.Client_Id, sheet.Eor_Employee_Id, sheet.Pay_Sheet_Id,sheet.Vacation_Accrued,sheet.Vacation_Taken
				 ,sheet.Paysheet_Vacation_Accrued,sheet.Paysheet_Vacation_Taken ,sheet.Paysheet_Vacation_Hours 
				 ,ISNULL(t1.Adjustment_Type, '')  AS Adjustment_Type
        INTO    #vacc_client_emp1 
        FROM    CapsPay.Ps_Pay_Sheet sheet
                                INNER JOIN #zz_pay_sheets t1 ON t1.orig_pay_sheet_id = sheet.Pay_Sheet_Id
                                INNER JOIN CapsPay.Vacation_Accrual_Process_Data vacpd ON t1.orig_pay_sheet_id = vacpd.Pay_Sheet_Id AND vacpd.Is_Deleted = 0 
				LEFT JOIN CapsPay.Vacation_Accrual_Process_Data AS DataAdj  
				        ON DataAdj.Vacation_Accrual_Employee_Id = vacpd.Vacation_Accrual_Employee_Id							
						AND DataAdj.Is_Deleted = 0
				INNER JOIN CapsPay.Tc_Timecard_Header AS tch
					ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
						AND tch.Is_Deleted = 0
                                LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha 
                                        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id 
                                                AND tcha.Is_Deleted=0
                                LEFT JOIN CapsPay.Tc_Timecard_Header tcho 
                                        ON tcho.Timecard_Header_Id=tch.Timecard_Header_Adjusted_From_Id
                                                AND tcho.Is_Deleted=0
                                INNER JOIN CapsPay.Pr_Invoice_Group AS ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id AND ig.Is_Deleted = 0
                                WHERE   sheet.Is_Deleted = 0
                                AND DataAdj.Vacation_Accrual_Processed_Data_Void_From_Id = vacpd.Vacation_Accrual_Processed_Data_Id
                                AND  sheet.Vacation_Accrued > 0.00
                                AND 	ISNULL(t1.Adjustment_Type, '') = 'CUSTOMER_VOID'

        SELECT #vacc_client_emp1.Client_Id, #vacc_client_emp1.Eor_Employee_Id, MAX(ps.Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
	       INTO #Vacc_Pay_Sheet1
        FROM #vacc_client_emp1 
                INNER JOIN  CapsPay.Vacation_Accrual_Employee     AS vacemp WITH (NOLOCK) ON	vacemp.Client_Id = #vacc_client_emp1.Client_Id AND vacemp.Eor_Employee_Id = #vacc_client_emp1.Eor_Employee_Id
                INNER JOIN  CapsPay.Vacation_Accrual_Process_Data AS vacdata WITH (NOLOCK) ON vacdata.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id AND vacemp.Is_Deleted = 0 AND vacdata.Is_Deleted = 0
                           AND vacdata.Vacation_Accrual_Processed_Data_Id =
                                                (
                                                        SELECT MAX(p2.Vacation_Accrual_Processed_Data_Id)
                                                        FROM CapsPay.Vacation_Accrual_Process_Data p2
                                                        WHERE p2.Vacation_Accrual_Processed_Data_Id = vacdata.Vacation_Accrual_Processed_Data_Id
                                                        AND p2.Is_Deleted = 0
                                                )
                INNER JOIN  CapsPay.Ps_Pay_Sheet AS ps ON ps.Eor_Employee_Id = vacemp.Eor_Employee_Id AND ps.Pay_Sheet_Id = vacdata.Pay_Sheet_Id AND ps.Is_Deleted	= 0
		LEFT JOIN CapsPay.Vacation_Accrual_Process_Data AS DataAdj 
		        ON DataAdj.Vacation_Accrual_Employee_Id = vacdata.Vacation_Accrual_Employee_Id							
				AND DataAdj.Is_Deleted = 0
		INNER JOIN CapsPay.Tc_Timecard_Header AS tch
                                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                        AND tch.Is_Deleted = 0
                LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha 
                                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id 
                                        AND tcha.Is_Deleted=0
                LEFT JOIN CapsPay.Tc_Timecard_Header tcho 
                                ON tcho.Timecard_Header_Id=tch.Timecard_Header_Adjusted_From_Id
                                        AND tcho.Is_Deleted=0
                WHERE  DataAdj.Vacation_Accrual_Processed_Data_Void_From_Id <> vacdata.Vacation_Accrual_Processed_Data_Id
                AND ps.Paysheet_Vacation_Accrued >0.00
                AND ISNULL(#vacc_client_emp1.Adjustment_Type, '') = 'CUSTOMER_VOID'
                GROUP BY #vacc_client_emp1.Client_Id, #vacc_client_emp1.Eor_Employee_Id


	UPDATE  sheet
        SET     sheet.vacation_balance =  (sheet.vacation_balance - vce.Paysheet_Vacation_Accrued)  + vce.Paysheet_Vacation_Taken,
		sheet.Vacation_Accrued =   sheet.Vacation_Accrued - vce.Paysheet_Vacation_Accrued,
		sheet.Vacation_Taken   =   sheet.Vacation_Taken	  - vce.Paysheet_Vacation_Taken,
                sheet.Vacation_Qualified_Hours =  sheet.Vacation_Qualified_Hours - sheet.Paysheet_Vacation_Hours
        FROM    #Vacc_Pay_Sheet1 vaccpay
		INNER JOIN CapsPay.Ps_Pay_Sheet sheet  ON sheet.Eor_Employee_Id = vaccpay.Eor_Employee_Id AND sheet.Pay_Sheet_Id = vaccpay.Pay_Sheet_Id
		INNER JOIN #vacc_client_emp1 AS vce ON vce.Eor_Employee_Id = sheet.Eor_Employee_Id AND vce.Eor_Employee_Id = vaccpay.Eor_Employee_Id
        WHERE   sheet.Is_Deleted = 0
		AND 	vaccpay.Pay_Sheet_Id <> vce.Pay_Sheet_Id

	END

	 -- Update netgetive amount
        INSERT  INTO Capspay.Ps_Payment
                ( pay_sheet_id,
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
                  timecard_header_void_id
                )
                SELECT  t1.pay_sheet_id,
                        t2.bank_id,
                        t2.ps_payment_id AS ps_payment_void_from_id,
    NULL ps_payment_reissue_from_id,
                        t2.payment_type,
                        t2.is_sep_expense,
                        'V' payment_status,
                        t2.payment_number,
                        -t2.amount AS amount,
                        NULL check_number,
                        t2.bank_name,
                        t2.bank_route,
                        t2.acct_type,
                        t2.bank_acct,
                        t2.limit_amount,
                        t2.memo_line,
                        0 is_deleted,
                        0 update_count,
                        GETDATE() AS created_on,
                        NULL AS cleared_datetime,
                        GETDATE() AS updated_on,
                        @P_User_Id updated_by,
                        NULL timecard_header_void_id
                FROM    #zz_pay_sheets t1
                        INNER JOIN Capspay.Ps_Payment t2 ON t2.pay_sheet_id = t1.orig_pay_sheet_id
                                                            AND t2.is_deleted = 0 AND ISNULL(t1.Adjustment_Type, '') != 'CUSTOMER_VOID' AND ISNULL(t1.Is_Void_Check, 0) != 1;


        IF ISNULL(@P_Void_Type, '') = 'ChkCashed'  -- as we call this SP only if it is Customervoid
            BEGIN
                SELECT  DISTINCT
                        ps.Eor_Employee_Id AS eorEmployeeId,
                        ps.Net_Amount AS netAmount,
                        CONCAT(ps.First_Name, ' ', ps.Last_Name) AS employeeName,
                        ps.Ssn AS ssn,
                        tch.Timecard_Header_Id AS timecardHeaderId
                INTO    #tmp_ded_detais
                FROM    Capspay.Tc_Timecard_Header tch
                        INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                              AND ps.is_deleted = 0
                        INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tch_adj ON tch_adj.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND tch_adj.Is_Deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
                                                              AND invg.is_deleted = 0
                WHERE   tch.is_deleted = 0
                        --AND tch_adj.Is_Net_Returned = 0
                        AND tch_adj.Void_Type = 'ChkCashed'
                        AND tch_adj.Adjustment_Type = 'CUSTOMER_VOID'
                        AND ps.invoice_group_id = @P_Invoice_Group_Id;

		-- Insert 1-Time Offsetting  Deduction  
                INSERT  INTO Capspay.Tc_Timecard_Deduction
                        ( timecard_header_id,
                          deduction_type_id,
                          eor_employee_deduction_id,
                          union_contract_deduction_id,
                          batch_deduction_id,
                          eor_employee_garnishment_id,
                          eor_employee_minor_trust_fund_id,
                          client_prod_job_num_id,
                          deduction_date,
                          amount,
                          amount_calculated_on,
                          is_not_taken,
                          is_one_time_deduction,
                          is_zero_net,
                          calc_by,
                          calc_rate,
                          pr_vendor_id,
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
                          note,
                          is_deleted,
                          update_count,
                          created_on,
                          updated_on,
                          updated_by,
                          is_split
                        )
                        SELECT     DISTINCT
                                ded.timecardHeaderId,
                                1139 deduction_type_id,
                                NULL AS eor_employee_deduction_id,
                                NULL AS union_contract_deduction_id,
                                NULL AS batch_deduction_id,
                                NULL AS eor_employee_garnishment_id,
                                NULL AS eor_employee_minor_trust_fund_id,
                                NULL AS client_prod_job_num_id,
                                CONVERT(DATE, GETDATE()) deduction_date,
                                ded.netAmount AS amount,
                                0 AS amount_calculated_on,
                                0 AS is_not_taken,
                                1 AS is_one_time_deduction,
                                0 AS is_zero_net,
                                'F' AS calc_by,
                                ded.netAmount AS calc_rate,
                                NULL AS pr_vendor_id,
                                NULL AS tk1_val,
                                NULL AS tk2_val,
                                NULL AS tk3_val,
                                NULL AS tk4_val,
                                NULL AS tk5_val,
                                NULL AS tk6_val,
                                NULL AS tk7_val,
                                NULL AS tk8_val,
                                NULL AS tk9_val,
                                NULL AS tk10_val,
                                'System Generated 1-Time Offsetting Deduction for previously Cashed /Returned amount for Invoice Group - ' AS note,
                                0 AS Is_Deleted,
                                0 AS Update_Count,
                                GETDATE() AS Created_On,
                                GETDATE() AS Updated_On,
                                @P_User_Id AS Updated_By,
                                0 AS Is_Split
                        FROM    #tmp_ded_detais ded;
                SET @V_Offset_Deduction_Count = @@ROWCOUNT;
                IF @V_Offset_Deduction_Count >= 1
                    BEGIN
                        IF @P_Net_Returned = 1
						    INSERT INTO @V_Warning_Message
						            ( Warn_Message )
						    
                              SELECT CONCAT('Employee -  ',
                                                              ded.employeeName,
                                                              ' SSN ', ded.ssn,
                                                              '- System Generated 1-Time Offsetting Deduction for previously Cashed amount for Invoice Group ',
                                                              @P_Invoice_Group_Id)
                                                       FROM   #tmp_ded_detais ded ;
                                                     
                        ELSE
						 INSERT INTO @V_Warning_Message
						            ( Warn_Message )
                            SELECT CONCAT('Employee -  ',
                                                              ded.employeeName,
                                                              ' SSN ', ded.ssn,
                                                              ' - System Generated Net Recoup and 1-Time Offsetting Deduction for Invoice Group ',
                                                              @P_Invoice_Group_Id)
                                                       FROM   #tmp_ded_detais ded ;

                        INSERT  INTO CapsPay.Pr_Invoice_Messages
                                ( Invoice_Id,
              Invoice_Sheet_Id,
                                  Message_Type,
                                  Message,
                                  Is_Deleted,
                                  Created_On,
                                  Created_By,
                                  Invoice_Group_Id,
                                  Severity
                                )
                                SELECT  DISTINCT
                                        NULL,
                                        NULL,
                                        'GTN-PAYMNT',
                                        Warn_Message,
                                        0,
                                        GETDATE(),
                                        @P_User_Id,
                                        @P_Invoice_Group_Id,
                                        'W'
                                FROM    #tmp_ded_detais ded
								JOIN @V_Warning_Message ON 1 = 1 
                    END; 

		-- Insert Net Recoup Deduction
                IF @P_Net_Returned = 0
                    BEGIN
                        INSERT  INTO CapsPay.Eo_Eor_Employee_Deduction
                                ( Eor_Employee_Id,
                                  Deduction_Type_Id,
                                  Union_Contract_Id,
                                  Union_Local_Id,
                                  Description,
                                  Is_Billable_Deduction,
                                  Client_Id,
                                  Invoice_Group_Id,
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
                                  Calc_By,
                                  Calc_On,
                                  Calc_Rate,
                                  Pay_Cycle,
                                  Cap_Lifetime_Amt,
                                  Cap_Ytd_Amt,
                                  Cap_Work_Period_Amt,
                                  Cap_Month_Amt,
                                  Cap_Check_Amt,
                                  Pr_Vendor_Id,
                                  Bank_Route,
                                  Net_Check_Min,
                                  Inactive_Reason,
                                  Priority,
                                  Effective_Date,
                                  Cap_Ytd_Catchup_Amt,
                                  Is_Zero_Net,
                                  Emp_Match_Pct,
                                  Emp_Match_Amt,
                                  Is_Active,
                                  Created_On,
                                  Is_Deleted,
                                  Update_Count,
                                  Updated_On,
                                  Updated_By,
                                  Is_Restrict_To_Client_Parent
                                )
                                SELECT DISTINCT
                                        ded.eorEmployeeId,
                                        897,
                                        NULL,
                                        NULL,
                                        CONCAT('System Generated Recoup Deduction for Invoice Group - ',
                                               @P_Invoice_Group_Id),
                                        0,
                                        NULL,
                                        @P_Invoice_Group_Id,
       NULL,
                                        NULL,
                                        NULL,
                                        NULL,
                                        NULL,
                                        NULL,
                                        NULL,
                                        NULL,
                                        NULL,
                                        NULL,
                                        'F',
                                        'F',
                                        -ded.netAmount,
                                        NULL,
                                        -ded.netAmount,
                                        0.00,
                                        0.00,
                                        0.00,
                                        0.00,
                                        NULL,
                                        NULL,
                                        0,
                                        'AWAITING',
                                        1,
                                        GETDATE(),
                                        0.00,
                                        0,
                                        0.00,
                                        0.00,
                                        0,
                                        GETDATE(),
                                        1,
                                        0,
                                        GETDATE(),
                                        @P_User_Id,
                                        0
                                FROM    #tmp_ded_detais ded;
                        SET @V_Recoup_Deduction_Count = @@ROWCOUNT;


    -- Insert Invoice messages
                        IF @V_Recoup_Deduction_Count >= 1
                            BEGIN

                                INSERT  INTO CapsPay.Pr_Invoice_Messages
                                        ( Invoice_Id,
                                          Invoice_Sheet_Id,
                                          Message_Type,
                                          Message,
                                          Is_Deleted,
                                          Created_On,
                                          Created_By,
                                          Invoice_Group_Id,
                                          Severity
                                        )
                                        SELECT  DISTINCT
                                                NULL,
                                                NULL,
                                                'GTN-PAYMNT',
                                                CONCAT('Employee -  ',
                                                       ded.employeeName,
                                                       ' SSN ', ded.ssn,
                                                       ' Recoup Deduction will be created for Invoice Group ',
                                                       @P_Invoice_Group_Id),
                                                0,
                                                GETDATE(),
                                                @P_User_Id,
                                                @P_Invoice_Group_Id,
                                                'W'
                                        FROM    #tmp_ded_detais ded;
                            END;
                    END;
            END;

			EXEC CapsPay.usp_update_invoice_net @P_Invoice_Group_Id;

			EXEC CapsPay.usp_update_invoice_total @P_Invoice_Group_Id
			    
------------------------------------------------------------------------------------------------------------------------------------------------
                --Year End Process for W2 Adjustments
   -- Check for w2 adjustments
                -- check for eor taxes 
				DECLARE @V_Previous_Year INT
				DECLARE @V_Eor_Status VARCHAR(100)
				DECLARE @V_Total_Net_Amount DECIMAL(18,2)
				DECLARE @V_Eor_W2_Last_Work_Date DATE
                SET @V_Previous_Year = 0;

                SELECT     @V_Previous_Year = MIN(CONVERT(INT, (LEFT(CONVERT(CHAR, Pt.orig_pay_year_month), 4))))
                FROM       Capspay.Ps_Eor_Tax pt
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Pt.timecard_header_id
                INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                           AND Pt.is_deleted = 0
                           AND Ps.is_deleted = 0
                           AND Pt.orig_pay_year_month IS NOT NULL
                           AND Pt.is_employee_tax = 1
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



                IF iif(@V_Previous_Year != 0
                       AND @V_Previous_Year != YEAR(GETDATE()), 1, 0) = 1
					   
                   AND (@V_Eor_Status = 'Pre-Close'
                         OR @V_Eor_Status = 'PreClose')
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
------------------------------------------------------------------------------------------------------------------------------------------------

    END; 
