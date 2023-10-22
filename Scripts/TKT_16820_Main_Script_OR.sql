USE Caps_Pay_Payroll_W2
GO


DECLARE @v_create_batch BIT = 1, 
		@v_create_timecard BIT  = 1, 
		@v_create_tax_liability BIT = 1, 
		@v_create_tax_billing BIT = 1, 
		@v_create_invoice BIGINT = 1, 
		@v_recalc_invoice BIGINT = 0;



DROP TABLE IF EXISTS #tc_list
SELECT lst.Client_Id,
       lst.Eor_Employee_Id,
       lst.Project_Id,
       lst.Timecard_Header_Id,
       lst.max_pay_date,
       lst.row_id,
       lst.Batch_Id
INTO #tc_list
FROM
(
SELECT client_id, eor_employee_id, project_id, timecard_header_id, max_pay_date, ROW_NUMBER() OVER (PARTITION BY client_id, project_id, eor_employee_id ORDER BY client_id ASC, eor_employee_id ASC, max_pay_date DESC, project_id ASC, timecard_header_id DESC)  AS row_id,Batch_Id
FROM
(
SELECT client_id, eor_employee_id, project_id, timecard_header_id, MAX(pay_date) AS max_pay_date,Batch_Id
FROM
(
SELECT DISTINCT CONCAT(FORMAT(ig.pay_date, 'yyyyMMdd'), '_', proj.client_id, '_', ba.project_id) AS pay_date_client_id_project_id, 
ig.pay_date, ba.batch_id, ba.project_id, tch.eor_employee_id, tch.timecard_header_id, 
							--tax.tax_type_id, tax.tax_type,tax.State ,
							tax.work_state, tax.G_Gross, proj.client_id
FROM capspay.pa_batch ba (NOLOCK)
JOIN capspay.cl_project proj (NOLOCK)
ON ba.project_id = proj.project_id
AND proj.is_deleted = 0
AND ba.is_deleted = 0
JOIN ##RawData R ON r.BatchID = ba.Batch_Id 
JOIN capspay.tc_timecard_header tch (NOLOCK)
ON ba.batch_id = tch.batch_id
AND ba.is_deleted = 0
AND tch.is_deleted = 0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
	AND ps.ssn =r.ssn --  001621981--
	AND ps.Is_Deleted = 0
JOIN capspay.Tc_Timecard_Gross  tax (NOLOCK)
ON tch.timecard_header_id = tax.timecard_header_id
AND tax.is_deleted = 0
--AND tax.amount != 0
AND tax.Work_State= 'OR'
JOIN capspay.pr_invoice inv (NOLOCK)
ON ba.invoice_id = inv.invoice_id
AND inv.is_deleted = 0
JOIN capspay.pr_invoice_group ig (NOLOCK)
ON inv.invoice_group_id = ig.invoice_group_id
AND ig.is_deleted = 0
AND ISNULL(ig.is_sent_to_accounting, 0) = 1
AND (ig.pay_date >= '2023-01-01' AND ig.pay_date <= '2023-06-30')
--WHERE ba.Batch_Id = 1460944

) det
GROUP BY client_id, eor_employee_id, project_id, timecard_header_id , det.Batch_Id
) agg
) lst
ORDER BY eor_employee_id, client_id, row_id

--SELECT * FROM ##RawData
--select * FROM #tc_list 


DROP TABLE IF EXISTS #MissedBatches
SELECT * 
INTO #MissedBatches
FROM ##RawData
WHERE BatchId NOT IN (SELECT DISTINCT batch_id FROM #tc_list)

--SELECT * FROM #MissedBatches

DECLARE @Cnt INT 
SELECT  @Cnt = COUNT(*) FROM  #MissedBatches

IF @Cnt > 0 
BEGIN 

INSERT INTO #tc_list
SELECT lst.Client_Id,
       lst.Eor_Employee_Id,
       lst.Project_Id,
       lst.Timecard_Header_Id,
       lst.max_pay_date,
       lst.row_id,
       lst.Batch_Id
FROM
(
SELECT batch_id,client_id, eor_employee_id, project_id, timecard_header_id, max_pay_date, ROW_NUMBER() OVER (PARTITION BY client_id, project_id, eor_employee_id ORDER BY client_id ASC, eor_employee_id ASC, max_pay_date DESC, project_id ASC, timecard_header_id DESC)  AS row_id
FROM
(
SELECT batch_id,client_id, eor_employee_id, project_id, timecard_header_id, MAX(pay_date) AS max_pay_date
FROM
(
SELECT DISTINCT CONCAT(FORMAT(ig.pay_date, 'yyyyMMdd'), '_', proj.client_id, '_', ba.project_id) AS pay_date_client_id_project_id, 
ig.pay_date, ba.batch_id, ba.project_id, tch.eor_employee_id, tch.timecard_header_id, 
							--tax.tax_type_id, tax.tax_type,tax.State ,
							tax.State, proj.client_id
FROM capspay.pa_batch ba (NOLOCK)
JOIN capspay.cl_project proj (NOLOCK)
ON ba.project_id = proj.project_id
AND proj.is_deleted = 0
AND ba.is_deleted = 0
JOIN #MissedBatches R ON r.BatchID = ba.Batch_Id 
JOIN capspay.tc_timecard_header tch (NOLOCK)
ON ba.batch_id = tch.batch_id
AND ba.is_deleted = 0
AND tch.is_deleted = 0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
	AND ps.ssn = r.ssn --  001621981--
	AND ps.Is_Deleted = 0
JOIN capspay.Ps_Eor_Tax  tax (NOLOCK)
ON tch.timecard_header_id = tax.timecard_header_id
AND tax.is_deleted = 0
--AND tax.amount != 0
AND tax.State= 'OR'
JOIN capspay.pr_invoice inv (NOLOCK)
ON ba.invoice_id = inv.invoice_id
AND inv.is_deleted = 0
JOIN capspay.pr_invoice_group ig (NOLOCK)
ON inv.invoice_group_id = ig.invoice_group_id
AND ig.is_deleted = 0
AND ISNULL(ig.is_sent_to_accounting, 0) = 1
AND (ig.pay_date >= '2023-01-01' AND ig.pay_date <= '2023-06-30')
--WHERE ba.Batch_Id = 1460944

) det
GROUP BY client_id, eor_employee_id, project_id, timecard_header_id,Batch_Id
) agg
) lst
ORDER BY eor_employee_id, client_id, row_id
END



DROP TABLE IF EXISTS #project_batch_list
SELECT *
INTO #project_batch_list
FROM
(
SELECT DISTINCT tch.batch_id, l.project_id, batch_type,
ROW_NUMBER() OVER (PARTITION BY ba.project_id ORDER BY ba.project_id ASC, ba.batch_id DESC)  AS row_id
FROM #tc_list l
JOIN capspay.tc_timecard_header tch
ON l.Timecard_Header_Id = tch.Timecard_Header_Id
JOIN capspay.pa_batch ba
ON ba.Batch_Id = tch.batch_id
AND tch.is_deleted = 0
AND ba.is_deleted= 0
JOIN ##RawData R ON R.BatchID = ba.Batch_Id
) agg
WHERE row_id = 1
ORDER BY project_id, row_id


DROP TABLE IF EXISTS #project_list
SELECT DISTINCT project_id
INTO #project_list
FROM #project_batch_list l


IF @v_create_batch = 1 
BEGIN
BEGIN TRANSACTION

/*
UPDATE ba
set is_deleted = 1
FROM capspay.pa_batch ba (nolock)
WHERE [Batch_Description] = 'OR FLI RETRO BILLING'
AND is_deleted = 0;
*/

INSERT INTO [CapsPay].[Pa_Batch]
           ([Project_Id]
           ,[Office_Id]
           ,[Invoice_Office_Id]
           ,[Location_Id]
           ,[Project_Location_Id]
           ,[Client_Prod_Job_Num_Id]
           ,[Invoice_Id]
           ,[Signatory_Number]
           ,[Signatory_Account]
           ,[Batch_Type]
           ,[Batch_Description]
           ,[Batch_Status]
           ,[Pre_Consol_Status]
           ,[Pay_Date]
           ,[Due_Date]
           ,[Work_Start_Date]
           ,[Is_Use_French_Hours]
           ,[Is_Allow_Walking_Meals]
           ,[Is_Waive_Mp]
           ,[Is_Ignore_Premium_Ot]
           ,[Is_Allow_Premium_Ot]
           ,[Is_Travel_At_Ot_Prem_Rate]
           ,[Is_Ignore_Producers_Week]
           ,[Am_Transaction_Num]
           ,[French_Hours_Day_1]
           ,[French_Hours_Day_2]
           ,[French_Hours_Day_3]
           ,[French_Hours_Day_4]
           ,[French_Hours_Day_5]
           ,[French_Hours_Day_6]
           ,[French_Hours_Day_7]
           ,[Is_Suppress_Reg_Pay]
           ,[Default_Work_Zone]
           ,[Is_Default_On_Prod]
           ,[Process_Status]
           ,[Check_Memo]
           ,[Check_Pay_Period_Override]
           ,[Is_Internal_Use]
           ,[Is_Rxd_From_Client]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Updated_On]
           ,[Created_On]
           ,[Updated_By]
           ,[Is_Etc_Batch]
           ,[Is_Reviewed]
           ,[Is_Cfwt_Exempt]
           ,[Project_Special_Rule_Id]
           ,[Source]
           ,[Arrival_Date_Time]
           ,[Submitted_Date_Time]
           ,[Created_By]
           ,[First_PreInvoiced_Date_Time]
           ,[Payroll_Soruce_Id]
           ,[Is_Do_Not_Display_Checks]
           ,[ECAD]
           ,[Is_Master_Filed]
           ,[Master_Filed_Updated_By]
           ,[Is_Checked_Keyed]
           ,[Checked_Keyed_Updated_By]
           ,[Is_Audit_Sent]
           ,[Audit_Sent]
           ,[Is_Followed_Up]
           ,[Followed_Up]
           ,[Notes]
           ,[Is_QC_QA]
           ,[QC_QA_Updated_By]
           ,[QC_QA_Updated_On]
           ,[Master_Filed_Updated_On]
           ,[Checked_Keyed_Updated_On]
           ,[Audit_Sent_Updated_On]
           ,[Followed_Up_Updated_On]
           ,[Notes_Updated_On]
           ,[Is_Live_Checks_Only]
           ,[Is_Client_Approved]
           ,[Client_Approved_On]
           ,[Client_Approved_Updated_On]
           ,[Runner]
           ,[WC_Type]
           ,[Duplicate_Check]
           ,[Is_Questions_Sent]
           ,[Invoice_Sent]
           ,[Cover_Sheet_Notes]
           ,[Is_Checks_Return_To_Coordinator]
           ,[Is_Check_Copies]
           ,[Is_Invoice_Only]
           ,[Cover_Sheet_Contract_Type]
           ,[Is_Mail_Checks]
           ,[Batch_Cover_Sheet_Updated_By]
           ,[Is_Mail_Checks_Except_For_These_Names]
           ,[Arrival_Time]
           ,[Audit_Sent_Time]
           ,[Payroll_Input_Id])
SELECT		DISTINCT
			l.[Project_Id]
           ,[Office_Id]
           ,[Invoice_Office_Id]
           ,[Location_Id]
           ,[Project_Location_Id]
           ,[Client_Prod_Job_Num_Id]
           ,NULL AS [Invoice_Id]
           ,[Signatory_Number]
           ,[Signatory_Account]
           ,'Adjustment' AS [Batch_Type]
           ,'OR FLI RETRO BILLING' AS [Batch_Description]
           ,'Invoiced' AS [Batch_Status]
           ,[Pre_Consol_Status]
           ,CONVERT(DATE, GETDATE()) AS [Pay_Date]
           ,CONVERT(DATE, GETDATE()) AS [Due_Date]
           ,[Work_Start_Date]
           ,[Is_Use_French_Hours]
           ,[Is_Allow_Walking_Meals]
           ,[Is_Waive_Mp]
           ,[Is_Ignore_Premium_Ot]
           ,[Is_Allow_Premium_Ot]
           ,[Is_Travel_At_Ot_Prem_Rate]
           ,[Is_Ignore_Producers_Week]
           ,[Am_Transaction_Num]
           ,[French_Hours_Day_1]
           ,[French_Hours_Day_2]
           ,[French_Hours_Day_3]
           ,[French_Hours_Day_4]
           ,[French_Hours_Day_5]
           ,[French_Hours_Day_6]
           ,[French_Hours_Day_7]
           ,[Is_Suppress_Reg_Pay]
           ,[Default_Work_Zone]
           ,[Is_Default_On_Prod]
           ,[Process_Status]
           ,[Check_Memo]
           ,[Check_Pay_Period_Override]
           ,[Is_Internal_Use]
           ,[Is_Rxd_From_Client]
           ,0 AS [Is_Deleted]
           ,0 AS [Update_Count]
           ,GETDATE() AS [Updated_On]
           ,GETDATE() AS [Created_On]
           ,30819 AS [Updated_By]
           ,0 AS [Is_Etc_Batch]
           ,0 AS [Is_Reviewed]
           ,[Is_Cfwt_Exempt]
           ,[Project_Special_Rule_Id]
           ,[Source]
           ,NULL AS [Arrival_Date_Time]
           ,NULL AS [Submitted_Date_Time]
           ,30819 AS [Created_By]
           ,NULL AS [First_PreInvoiced_Date_Time]
           ,[Payroll_Soruce_Id]
           ,[Is_Do_Not_Display_Checks]
           ,[ECAD]
           ,[Is_Master_Filed]
           ,[Master_Filed_Updated_By]
           ,[Is_Checked_Keyed]
           ,[Checked_Keyed_Updated_By]
           ,[Is_Audit_Sent]
           ,[Audit_Sent]
           ,[Is_Followed_Up]
           ,[Followed_Up]
           ,[Notes]
           ,[Is_QC_QA]
           ,[QC_QA_Updated_By]
           ,[QC_QA_Updated_On]
           ,[Master_Filed_Updated_On]
           ,[Checked_Keyed_Updated_On]
           ,[Audit_Sent_Updated_On]
           ,[Followed_Up_Updated_On]
           ,[Notes_Updated_On]
           ,[Is_Live_Checks_Only]
           ,[Is_Client_Approved]
           ,[Client_Approved_On]
           ,[Client_Approved_Updated_On]
           ,[Runner]
           ,[WC_Type]
           ,[Duplicate_Check]
           ,[Is_Questions_Sent]
           ,[Invoice_Sent]
           ,[Cover_Sheet_Notes]
           ,[Is_Checks_Return_To_Coordinator]
           ,[Is_Check_Copies]
           ,[Is_Invoice_Only]
           ,[Cover_Sheet_Contract_Type]
           ,[Is_Mail_Checks]
           ,[Batch_Cover_Sheet_Updated_By]
           ,[Is_Mail_Checks_Except_For_These_Names]
           ,[Arrival_Time]
           ,[Audit_Sent_Time]
           ,[Payroll_Input_Id]
FROM #project_batch_list l
JOIN capspay.pa_batch ba
on l.batch_id = ba.batch_id
and ba.is_deleted = 0

COMMIT
END;


/*
SELECT * FROM capspay.pa_batch ba 
WHERE [Batch_Description] = 'OR FLI RETRO BILLING'
AND is_deleted = 0
*/

drop table if exists #new_project_batch_list
select ba.project_id, ba.batch_id
into #new_project_batch_list
from CAPSPAY.pa_batch ba
where ba.batch_description = 'OR FLI RETRO BILLING'
-- and ba.batch_status = 'OPEN'
and ba.is_deleted = 0
group by ba.project_id, ba.batch_id



IF @v_create_timecard = 1
BEGIN
--DECLARE @tc_added BIGINT, @last_tc_id BIGINT;
BEGIN TRANSACTION


INSERT INTO [CapsPay].[Tc_Timecard_Header]
           ([Location_Id]
           ,[Project_Location_Id]
           ,[Client_Prod_Job_Num_Id]
           ,[Created_By]
           ,[Start_Of_Week]
           ,[Contract_Id]
           ,[Is_No_Pension]
           ,[Occupation_Id]
           ,[Pay_Rate]
           ,[Rate_Units]
           ,[Hourly_Pay_Rate]
           ,[Is_Pay_Premium_Ot]
           ,[Ot_Premium_Based_On]
           ,[Hourly_Ot_Rate]
           ,[Prior_Period_Work_Days]
           ,[Is_Override_Consec_Days]
           ,[Guarantee_Hours]
           ,[Guarantee_Days]
           ,[Min_Call_Hrs]
           ,[Is_Payout_Holiday]
           ,[Is_Payout_Vacation]
           ,[Is_Payout_Ot_Only]
           ,[Is_Payout_St_Only]
           ,[Total_Gross]
           ,[Total_Expenses]
           ,[Total_Otherpay]
           ,[Estimated_Gross]
           ,[Pay_Freq]
           ,[Voucher_Number]
           ,[Is_New_Commercial]
           ,[Hire_Location_Id]
           ,[Is_Allow_Partial_Work_Week]
           ,[Pay_Sheet_Id]
           ,[Is_Deductions_Calced]
           ,[Is_Fringes_Calced]
           ,[Temp_Id]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Updated_On]
           ,[Updated_By]
           ,[Batch_Id]
           ,[Project_Employee_Id]
           ,[Eor_Employee_Id]
           ,[Timecard_Header_Adjusted_From_Id]
           ,[Is_Reduce_Fwt_To_Avoid_Recoup]
           ,[Is_Reduce_Swt_To_Avoid_Recoup]
           ,[Resident_Geocode]
           ,[Work_Period_D]
           ,[Work_Period_W]
           ,[Work_Period_Bw]
           ,[Work_Period_Sm]
           ,[Work_Period_M]
           ,[Work_Period_Q]
           ,[Work_Period_Sa]
           ,[Work_Period_A]
           ,[Check_Memo]
           ,[Is_Flagged]
           ,[Is_Cfwt_Exempt]
           ,[Is_Sick_Time_Accrual]
           ,[Union_Local_Id]
           ,[Timecard_Type_Id]
           ,[Prev_Timecard_Type_Id]
           ,[Is_Calc_Error]
           ,[Timecard_Header_Overriden_From_Id]
           ,[Is_Sick_Time_Processed]
           ,[Created_On]
           ,[Is_Auto]
           ,[Tc_Automation_Tracking_Id]
           ,[Tc_Doc_Page_Num])
SELECT	DISTINCT 
			[Location_Id]
           ,[Project_Location_Id]
           ,[Client_Prod_Job_Num_Id]
           ,30819 as [Created_By]
           ,[Start_Of_Week]
           ,[Contract_Id]
           ,[Is_No_Pension]
           ,[Occupation_Id]
           ,[Pay_Rate]
           ,[Rate_Units]
           ,[Hourly_Pay_Rate]
           ,[Is_Pay_Premium_Ot]
           ,[Ot_Premium_Based_On]
           ,[Hourly_Ot_Rate]
           ,[Prior_Period_Work_Days]
           ,[Is_Override_Consec_Days]
           ,[Guarantee_Hours]
           ,[Guarantee_Days]
           ,[Min_Call_Hrs]
           ,[Is_Payout_Holiday]
           ,[Is_Payout_Vacation]
           ,[Is_Payout_Ot_Only]
           ,[Is_Payout_St_Only]
           ,0 as [Total_Gross]
           ,0 as [Total_Expenses]
           ,0 as [Total_Otherpay]
           ,0 as [Estimated_Gross]
           ,'BW' AS [Pay_Freq]
           ,[Voucher_Number]
           ,[Is_New_Commercial]
           ,[Hire_Location_Id]
           ,[Is_Allow_Partial_Work_Week]
           ,NULL as [Pay_Sheet_Id]
           ,[Is_Deductions_Calced]
           ,[Is_Fringes_Calced]
           ,[Temp_Id]
           ,0 as [Is_Deleted]
           ,0 as [Update_Count]
           ,getdate() as [Updated_On]
           ,30819 as [Updated_By]
           ,bl.[Batch_Id]
           ,[Project_Employee_Id]
           ,l.[Eor_Employee_Id]
           ,l.Timecard_Header_Id as [Timecard_Header_Adjusted_From_Id]
           ,[Is_Reduce_Fwt_To_Avoid_Recoup]
           ,[Is_Reduce_Swt_To_Avoid_Recoup]
           ,[Resident_Geocode]
           ,[Work_Period_D]
           ,[Work_Period_W]
           ,[Work_Period_Bw]
           ,[Work_Period_Sm]
           ,[Work_Period_M]
           ,[Work_Period_Q]
           ,[Work_Period_Sa]
           ,[Work_Period_A]
           ,[Check_Memo]
           ,[Is_Flagged]
           ,[Is_Cfwt_Exempt]
           ,[Is_Sick_Time_Accrual]
           ,[Union_Local_Id]
           ,3 as [Timecard_Type_Id]
           ,[Prev_Timecard_Type_Id]
           ,[Is_Calc_Error]
           ,[Timecard_Header_Overriden_From_Id]
           ,[Is_Sick_Time_Processed]
           ,GETDATE() AS [Created_On]
           ,[Is_Auto]
           ,[Tc_Automation_Tracking_Id]
           ,[Tc_Doc_Page_Num]
FROM #tc_list l
join capspay.tc_timecard_header tch
on l.timecard_header_id = tch.timecard_header_id
   AND L.Eor_Employee_Id = TCH.Eor_Employee_Id
	AND tch.Is_Deleted = 0
join #new_project_batch_list bl
on l.Project_Id = bl.Project_Id
   
--JOIN ##RawData R ON  R.BatchID = tch.Batch_Id
--COMMIT;
--END

--SET @tc_added = @@ROWCOUNT;
--SET @last_tc_id = SCOPE_IDENTITY();
--BEGIN
--BEGIN TRANSACTION

INSERT INTO [CapsPay].[Tc_Timecard_Gross]
           ([Timecard_Header_Id]
           ,[Timecard_Day_Id]
           ,[Tk1_Val]
           ,[Tk2_Val]
           ,[Tk3_Val]
           ,[Tk4_Val]
           ,[Tk5_Val]
           ,[Tk6_Val]
           ,[Tk7_Val]
           ,[Tk8_Val]
           ,[Tk9_Val]
           ,[Tk10_Val]
           ,[Pay_Type_Code]
           ,[Pay_Type]
           ,[G_Mp1units]
           ,[G_Mp2units]
           ,[G_Is_Force]
           ,[G_Calc_Pay_Rate]
           ,[G_Mult]
           ,[G_Hours]
           ,[G_Gross]
           ,[Is_Actual_Work]
           ,[Is_Pensionable]
           ,[Is_Compable]
           ,[Is_Billable]
           ,[Is_Holidayable]
           ,[Is_Vacationable]
           ,[Is_Taxable]
           ,[G_Pension_Hours]
           ,[Is_From_Calc]
           ,[Schedule_Occupation_Id]
           ,[Tc_Fringe_Payout_Id]
           ,[Tc_Timecard_Day_Hnw_Payout_Id]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Updated_On]
           ,[Updated_By]
           ,[Temp_Id]
           ,[Hourly_Scale_Rate]
           ,[Benefit_Hourly_Scale_Rate]
           ,[Pay_Type_Id]
           ,[Scale]
           ,[Job_Gl]
           ,[Proj_Gl]
           ,[Work_Div]
           ,[Work_Dept]
           ,[Is_Hide_Rate]
           ,[Is_Override_Sick_Time_Hours]
           ,[Sick_Time_Hours]
           ,[Is_Override_Pay_Amount]
           ,[Work_State]
           ,[Actual_Work_Hours]
           ,[Sort_Order]
           ,[Is_Multiple]
           ,[Is_Usage]
           ,[Exp_Mask]
           ,[Exp_Mask_Corp]
           ,[Is_Commissionable]
           ,[Is_Expense]
           ,[Is_Feesable]
           ,[Is_Misc]
           ,[Is_Other_Pay]
           ,[Is_Supplemental_Pay]
           ,[Rev_Mask]
           ,[Rev_Mask_Corp]
           ,[Client_Prod_Job_Num_Id]
           ,[Voucher_Number]
           ,[Work_Zone]
           ,[Work_Status]
           ,[Work_Day_Num]
           ,[Is_On_Prod]
           ,[Work_Start_Date]
           ,[Work_End_Date]
           ,[Pay_Rate]
           ,[Hourly_Pay_Rate]
           ,[Hourly_Ot_Rate]
           ,[Geocode]
           ,[Project_Employee_Id]
           ,[Contract_Id]
           ,[Union_Local_Id]
           ,[Union_Id]
           ,[Project_Location_Id]
           ,[Expense_Location]
           ,[Occupation_Id]
           ,[Location_Id]
           ,[Is_Split]
           ,[Is_Pay_Type_Sick_Time_Accrual]
           ,[is_worked_hours]
           ,[G_Pension_Gross]
           ,[G_Pension_Units]
           ,[Is_Cfwt_Exempt])
SELECT		DISTINCT 
			tch.[Timecard_Header_Id]
           ,NULL AS [Timecard_Day_Id]
           ,[Tk1_Val]
           ,[Tk2_Val]
           ,[Tk3_Val]
           ,[Tk4_Val]
           ,[Tk5_Val]
           ,[Tk6_Val]
           ,[Tk7_Val]
           ,[Tk8_Val]
           ,[Tk9_Val]
           ,[Tk10_Val]
           ,[Pay_Type_Code]
           ,[Pay_Type]
           ,[G_Mp1units]
           ,[G_Mp2units]
           ,[G_Is_Force]
           ,[G_Calc_Pay_Rate]
           ,[G_Mult]
           ,0 AS [G_Hours]
           ,0 AS [G_Gross]
           ,[Is_Actual_Work]
           ,[Is_Pensionable]
           ,[Is_Compable]
           ,[Is_Billable]
           ,[Is_Holidayable]
           ,[Is_Vacationable]
           ,[Is_Taxable]
           ,0 AS [G_Pension_Hours]
           ,[Is_From_Calc]
           ,[Schedule_Occupation_Id]
           ,[Tc_Fringe_Payout_Id]
           ,[Tc_Timecard_Day_Hnw_Payout_Id]
           ,0 AS [Is_Deleted]
           ,0 AS [Update_Count]
           ,GETDATE() AS [Updated_On]
           ,30819 AS [Updated_By]
           ,NULL AS [Temp_Id]
           ,[Hourly_Scale_Rate]
           ,[Benefit_Hourly_Scale_Rate]
           ,[Pay_Type_Id]
           ,[Scale]
           ,[Job_Gl]
           ,[Proj_Gl]
           ,[Work_Div]
           ,[Work_Dept]
           ,[Is_Hide_Rate]
           ,[Is_Override_Sick_Time_Hours]
           ,0 AS [Sick_Time_Hours]
           ,[Is_Override_Pay_Amount]
           ,[Work_State]
           ,0 AS [Actual_Work_Hours]
           ,[Sort_Order]
           ,[Is_Multiple]
           ,[Is_Usage]
           ,[Exp_Mask]
           ,[Exp_Mask_Corp]
           ,[Is_Commissionable]
           ,[Is_Expense]
           ,[Is_Feesable]
           ,[Is_Misc]
           ,[Is_Other_Pay]
           ,[Is_Supplemental_Pay]
           ,[Rev_Mask]
           ,[Rev_Mask_Corp]
           ,tcg.[Client_Prod_Job_Num_Id]
           ,tcg.[Voucher_Number]
           ,[Work_Zone]
           ,[Work_Status]
           ,[Work_Day_Num]
           ,[Is_On_Prod]
           ,[Work_Start_Date]
           ,[Work_End_Date]
           ,tcg.[Pay_Rate]
           ,tcg.[Hourly_Pay_Rate]
           ,tcg.[Hourly_Ot_Rate]
           ,[Geocode]
           ,tcg.[Project_Employee_Id]
           ,tcg.[Contract_Id]
           ,tcg.[Union_Local_Id]
           ,[Union_Id]
           ,tcg.[Project_Location_Id]
           ,[Expense_Location]
           ,tcg.[Occupation_Id]
           ,tcg.[Location_Id]
           ,[Is_Split]
           ,[Is_Pay_Type_Sick_Time_Accrual]
           ,[is_worked_hours]
           ,[G_Pension_Gross]
           ,[G_Pension_Units]
           ,tcg.[Is_Cfwt_Exempt]
-- select tch.timecard_header_id, tch.[Timecard_Header_Adjusted_From_Id], tcg.*
FROM #new_project_batch_list bl
JOIN capspay.tc_timecard_header tch
ON bl.batch_id = tch.batch_id
AND tch.is_deleted = 0
JOIN capspay.tc_timecard_gross tcg
ON tch.[Timecard_Header_Adjusted_From_Id] = tcg.timecard_header_id
AND tcg.is_deleted = 0

COMMIT;
END 

drop table if exists #subject_wages

select Project_Id, client_id, Eor_Employee_Id, amount_billed_on, taxable_amount,
case when amount_billed_on > 12000 then 12000 else amount_billed_on end as subject_wages,
-- amount_billed_on as subject_wages,
CAST(CAST(amount_billed_on * 0.0040 AS FLOAT) AS NVARCHAR(MAX))  as ias_tax,
-- CONVERT(decimal(18, 2), amount_billed_on * 0.0023) as ias_tax,
CONVERT(decimal(16, 4), 0.40) AS ias_tax_rate,
CONVERT(date, null) as work_date,
(select tax_type_id FROM capspay.pr_tax_type where tax_type_id = 13280) as ias_tax_type_id,
(select tax_type FROM capspay.pr_tax_type where tax_type_id = 13280) as ias_tax_type,
(select description FROM capspay.pr_tax_type where tax_type_id = 13280) as ias_tax_description,
CONVERT(BIGINT, NULL) AS timecard_header_id,
CONVERT(BIGINT, NULL) AS Timecard_Header_Adjusted_From_Id,
CONVERT(BIGINT, Schedule_Occupation_Id) AS schedule_occupation_id,
CONVERT(VARCHAR(40), '41-000-0000') AS geocode,
CONVERT(INT, FORMAT(GETDATE(), 'yyyyMM')) AS pay_year_month,
CONVERT(INT, NULL) AS orig_pay_year_month,
CONVERT(INT, NULL) AS client_billing_pool_id
INTO #subject_wages
FROM
(
select ba.Project_Id, proj.client_id, tch.Eor_Employee_Id,SUM(iif(tcg.is_taxable = 1, isnull(tcg.g_gross, 0), 0)) amount_billed_on, 
SUM(iif(tcg.is_taxable = 1, isnull(tcg.g_gross, 0), 0)) taxable_amount, SUM(isnull(tcg.g_gross, 0)) amount,
occ.Schedule_Occupation_Id,tch.timecard_header_id
--tax.tax_type_id, tt.description, 
--SELECT tax.*
FROM capspay.pr_invoice_group ig (nolock)
join capspay.pr_invoice inv (nolock)
on ig.invoice_group_id = inv.invoice_group_id
and ig.is_deleted = 0
and inv.is_deleted = 0
and ig.Is_Sent_To_Accounting = 1
--and (ig.Pay_Date >= '2023-01-01' AND ig.Pay_Date >= '2023-06-30')
join capspay.pa_batch ba (nolock)
on inv.invoice_id = ba.invoice_id
and ba.is_deleted = 0
join capspay.cl_project proj (nolock)
on proj.project_id = ba.project_id
and proj.is_deleted = 0
join capspay.tc_timecard_header  tch (nolock)
on ba.batch_id = tch.batch_id
and tch.is_deleted = 0
join capspay.Em_Occupation occ (nolock)
on tch.Occupation_Id = occ.Occupation_Id
join #tc_list l
on tch.Eor_Employee_Id = l.Eor_Employee_Id
and tch.timecard_header_id = l.Timecard_Header_Id
and tch.is_deleted = 0
join capspay.Tc_Timecard_Gross tcg (nolock)
on tcg.Timecard_Header_Id = tch.Timecard_Header_Id
and tcg.is_deleted = 0
----and tax.tax_type_id = 13277 -- CO
--and tax.amount != 0
--join capspay.pr_tax_type tt (nolock)
--on tax.tax_type_id = tt.tax_type_id
--and tt.is_deleted = 0
WHERE tcg.Work_State = 'OR'
--AND tch.Eor_Employee_Id = 1796773
group by ba.Project_Id, proj.client_id, tch.Eor_Employee_Id,  occ.Schedule_Occupation_Id,tch.timecard_header_id --tax.tax_type_id, tt.Description
-- order by sum(amount_billed_on)
) agg

--SELECT * FROM #subject_wages


IF @Cnt > 0 
BEGIN 

INSERT INTO #subject_wages
(
[Project_Id] ,
[Client_Id] ,
[Eor_Employee_Id] ,
[amount_billed_on],
[taxable_amount],
[subject_wages],
[ias_tax],
[ias_tax_rate],
[work_date],
[ias_tax_type_id],
[ias_tax_type],
[ias_tax_description],
[timecard_header_id],
[Timecard_Header_Adjusted_From_Id],
[schedule_occupation_id],
[geocode],
[pay_year_month],
[orig_pay_year_month],
[client_billing_pool_id]
)
select Project_Id, client_id, Eor_Employee_Id, amount_billed_on, taxable_amount,
case when amount_billed_on > 12000 then 12000 else amount_billed_on end as subject_wages,
-- amount_billed_on as subject_wages,
CAST(CAST(amount_billed_on * 0.0040 AS FLOAT) AS NVARCHAR(MAX))  as ias_tax,
-- CONVERT(decimal(18, 2), amount_billed_on * 0.0023) as ias_tax,
CONVERT(decimal(16, 4), 0.40) AS ias_tax_rate,
CONVERT(date, null) as work_date,
(select tax_type_id FROM capspay.pr_tax_type where tax_type_id = 13280) as ias_tax_type_id,
(select tax_type FROM capspay.pr_tax_type where tax_type_id = 13280) as ias_tax_type,
(select description FROM capspay.pr_tax_type where tax_type_id = 13280) as ias_tax_description,
CONVERT(BIGINT, NULL) AS timecard_header_id,
CONVERT(BIGINT, NULL) AS Timecard_Header_Adjusted_From_Id,
CONVERT(BIGINT, Schedule_Occupation_Id) AS schedule_occupation_id,
CONVERT(VARCHAR(40), '41-000-0000') AS geocode,
CONVERT(INT, FORMAT(GETDATE(), 'yyyyMM')) AS pay_year_month,
CONVERT(INT, NULL) AS orig_pay_year_month,
CONVERT(INT, NULL) AS client_billing_pool_id
FROM
(
select ba.Project_Id, proj.client_id, tch.Eor_Employee_Id,SUM(amount_billed_on) AS amount_billed_on, 
SUM(taxable_amount) taxable_amount, SUM(amount) amount,
occ.Schedule_Occupation_Id,tch.timecard_header_id
--tax.tax_type_id, tt.description, 
--SELECT tax.*
FROM capspay.pr_invoice_group ig (nolock)
join capspay.pr_invoice inv (nolock)
on ig.invoice_group_id = inv.invoice_group_id
and ig.is_deleted = 0
and inv.is_deleted = 0
and ig.Is_Sent_To_Accounting = 1
--and (ig.Pay_Date >= '2023-01-01' AND ig.Pay_Date >= '2023-06-30')
join capspay.pa_batch ba (nolock)
on inv.invoice_id = ba.invoice_id
and ba.is_deleted = 0
join capspay.cl_project proj (nolock)
on proj.project_id = ba.project_id
and proj.is_deleted = 0
join capspay.tc_timecard_header  tch (nolock)
on ba.batch_id = tch.batch_id
and tch.is_deleted = 0
INNER JOIN #MissedBatches MS ON MS.batchid = tch.Batch_Id
join capspay.Em_Occupation occ (nolock)
on tch.Occupation_Id = occ.Occupation_Id
join #tc_list l
on tch.Eor_Employee_Id = l.Eor_Employee_Id
and tch.timecard_header_id = l.Timecard_Header_Id
and tch.is_deleted = 0
join capspay.Tc_Timecard_Billing_Tax tcg (nolock)
on tcg.Timecard_Header_Id = tch.Timecard_Header_Id
and tcg.is_deleted = 0
WHERE tcg.Work_State = 'OR'
AND tcg.Description = 'Oregon State Unemployment Tax'
--AND tch.Eor_Employee_Id = 1796773
group by ba.Project_Id, proj.client_id, tch.Eor_Employee_Id,  occ.Schedule_Occupation_Id,tch.timecard_header_id --tax.tax_type_id, tt.Description
-- order by sum(amount_billed_on)
) agg


END


UPDATE s
SET s.client_billing_pool_id = cli.Client_Billing_Pool_Id
FROM #subject_wages s
JOIN capspay.cl_client cli (NOLOCK)
ON s.Client_Id = cli.Client_Id;

-- select top 25 * FROM capspay.ps_eor_tax where is_deleted = 0 and state = 'NY' and Is_Employee_Tax = 0 order by 1 desc;
-- select * from #subject_wages WHERE TIMECARD_HEADER_ID is null
UPDATE s
SET s.timecard_header_id = tch.Timecard_Header_Id,
s.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Adjusted_From_Id,
s.schedule_occupation_id = occ.schedule_occupation_id,
s.work_date = tch.Start_Of_Week
FROM #subject_wages s
JOIN capspay.pa_batch ba
on ba.Project_Id = s.Project_Id
and ba.Batch_Description = 'OR FLI RETRO BILLING'
-- AND ba.Batch_Status = 'OPEN'
and ba.is_deleted = 0
JOIN capspay.tc_timecard_header tch
on ba.batch_id = tch.batch_id
and tch.is_deleted = 0
and s.Eor_Employee_Id = tch.Eor_Employee_Id
join capspay.em_occupation occ
on tch.Occupation_Id = occ.Occupation_Id


if @v_create_tax_liability = 1
BEGIN


INSERT INTO [CapsPay].[Ps_Eor_Tax]
           ([Timecard_Header_Id]
           ,[Tax_Type_Id]
           ,[State_W4_Effective_Date]
           ,[Is_Employee_Tax]
           ,[Is_Supplemental_Pay]
           ,[Is_Pending]
           ,[Country]
           ,[State]
           ,[Amount]
           ,[Amount_Calculated_On]
           ,[Taxable_Amount]
           ,[Tax_Rate]
           ,[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,[Tax_Type]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Timecard_Header_Void_Id]
           ,[Is_Courtesy_Tax]
           ,[Is_Tax_Relief])
SELECT
			[Timecard_Header_Id]
           ,ias_tax_type_id as [Tax_Type_Id]
           ,null [State_W4_Effective_Date]
           ,0 as [Is_Employee_Tax]
           ,0 as [Is_Supplemental_Pay]
           ,0 as [Is_Pending]
           ,'US' AS [Country]
           ,'OR' AS [State]
		   --,ias_tax
           ,ias_tax AS [Amount]
           ,subject_wages AS [Amount_Calculated_On]
           ,subject_wages AS [Taxable_Amount]
           ,ias_tax_rate AS [Tax_Rate]
           ,[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,ias_tax_type [Tax_Type]
           ,0 AS [Is_Deleted]
           ,0 AS [Update_Count]
           ,GETDATE() AS [Created_On]
           ,GETDATE() AS [Updated_On]
           ,30819 AS [Updated_By]
           ,NULL AS [Timecard_Header_Void_Id]
           ,0 AS [Is_Courtesy_Tax]
           ,0 AS [Is_Tax_Relief]
FROM #subject_wages
--WHERE timecard_header_id = 18930468
END

IF @v_create_tax_billing = 1
BEGIN


INSERT INTO [CapsPay].[Tc_Timecard_Billing_Tax]
           ([Timecard_Header_Id]
           ,[Tax_Type_Id]
           ,[Schedule_Occupation_Id]
           ,[Work_Date]
           ,[Work_State]
           ,[Is_Flat]
           ,[Amount_Billed_On]
           ,[Taxable_Amount]
           ,[Tax_Rate]
           ,[Calc_By]
           ,[Amount]
           ,[Description]
           ,[Country]
           ,[State]
           ,[Client_Prod_Job_Num_Id]
           ,[Tk1_Val_Fringe]
           ,[Tk1_Val]
           ,[Tk2_Val]
           ,[Tk3_Val]
           ,[Tk4_Val]
           ,[Tk5_Val]
           ,[Tk6_Val]
           ,[Tk7_Val]
           ,[Tk8_Val]
           ,[Tk9_Val]
           ,[Tk10_Val]
           ,[Tk_Work_State]
           ,[Tax_Type]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Temp_Id]
           ,[Is_Tax_Relief])
SELECT
		   [Timecard_Header_Id]
           ,ias_tax_type_id AS [Tax_Type_Id]
           ,schedule_occupation_id AS [Schedule_Occupation_Id]
           ,[Work_Date]
           ,'OR' AS [Work_State]
           ,0 AS [Is_Flat]
           ,subject_wages AS [Amount_Billed_On]
           ,subject_wages AS [Taxable_Amount]
           ,ias_tax_rate AS [Tax_Rate]
           ,'P' [Calc_By]
           ,ias_tax AS [Amount]
           ,ias_tax_description [Description]
           ,'US' AS [Country]
           ,'OR' AS [State]
           ,NULL AS [Client_Prod_Job_Num_Id]
           ,'' AS [Tk1_Val_Fringe]
           ,'' AS [Tk1_Val]
           ,'' AS [Tk2_Val]
           ,'' AS [Tk3_Val]
           ,'' AS [Tk4_Val]
           ,'' AS [Tk5_Val]
           ,'' AS [Tk6_Val]
           ,'' AS [Tk7_Val]
           ,'' AS [Tk8_Val]
           ,'' AS [Tk9_Val]
           ,'' AS [Tk10_Val]
           ,'' AS [Tk_Work_State]
           ,ias_tax_type [Tax_Type]
           ,0 [Is_Deleted]
           ,0 AS [Update_Count]
           ,GETDATE() AS [Created_On]
           ,GETDATE() AS [Updated_On]
           ,30819 AS [Updated_By]
           ,NULL AS [Temp_Id]
           ,0 AS [Is_Tax_Relief]
FROM #subject_wages
end

-- select * from #project_batch_list
DROP TABLE IF EXISTS #invoice_list

SELECT eor.Corp_Code, cli.Eor_Id, cli.client_id, cli.am_customer_num, cli.client_name, ba.batch_id, ba.project_id, proj.proj_name, inv.invoice_id, ig.invoice_group_id,
CONVERT(BIGINT, COALESCE(inv.invoice_num, NULL)) AS invoice_num, 
COALESCE(CASE WHEN LEN(LTRIM(RTRIM(ISNULL(proj.Credit_Terms, '')))) = 0 THEN NULL ELSE proj.credit_terms end, cli.credit_terms) AS credit_terms,
ig.invoice_amount,
CONVERT(BIGINT, cli.Client_Billing_Pool_Id) AS client_billing_pool_id,
CONVERT(VARCHAR(40), cbp.pool_name) as client_billing_pool_name,
CONVERT(VARCHAR(255), '') as client_coordinator,
CONVERT(VARCHAR(255), '') as office,
CONVERT(VARCHAR(40), '') as product_line,
CONVERT(VARCHAR(100), '') as salesperson
INTO #invoice_list
FROM capspay.pa_batch ba (NOLOCK)
JOIN capspay.cl_project proj (NOLOCK)
ON ba.project_id = proj.project_id
JOIN capspay.cl_client cli (NOLOCK)
ON proj.client_id = cli.client_id
join capspay.aa_eor eor  (NOLOCK)
on cli.eor_id = eor.eor_id
LEFT JOIN capspay.pr_invoice inv (NOLOCK)
on ba.invoice_id = inv.invoice_id
and inv.is_deleted = 0
LEFT JOIN capspay.pr_invoice_group ig (NOLOCK)
on inv.invoice_group_id = ig.invoice_group_id
and ig.is_deleted = 0
LEFT JOIN [CapsPay].[Cl_Client_Billing_Pool] cbp
on cbp.client_billing_pool_id = cli.Client_Billing_Pool_Id
where ba.Batch_Description = 'OR FLI RETRO BILLING'
-- AND ba.Batch_Status = 'INVOICED'
and ba.is_deleted = 0
CREATE INDEX tmp_invoice_list ON #invoice_list (batch_id, project_id);
-- select * from #invoice_list -- alter table #invoice_list add client_coordinator varchar(255)


UPDATE il
set il.product_line = pl.Product_Line
FROM #invoice_list il
JOIN capspay.Cl_Project proj
on il.Project_Id = proj.Project_Id
and proj.is_deleted = 0
join capspay.cl_client cli 
on proj.client_id = cli.client_id
and cli.is_deleted = 0
join capspay.Ax_Product_Line pl
on pl.Product_Line_Id = COALESCE(proj.Product_Line_Id, cli.product_line_id)

UPDATE il
set office = ofc.Process_Center_Name
FROM #invoice_list il
join capspay.pa_batch ba
on il.Batch_Id = ba.batch_id
join capspay.Ax_Office ofc
on ofc.office_id = coalesce(ba.Invoice_Office_Id, ba.office_id)

-- select * from #invoice_list where invoice_amount != 0

update il
SET il.client_coordinator = clist.coordinators
from #invoice_list il
join
(
select il.client_id, string_agg(uid.user_id, ', ') as coordinators
from
(SELECT DISTINCT il.client_id FROM #invoice_list il) il
join [CapsPay].[Cl_Client_Coordinators] coord
on il.Client_Id = coord.Client_Id
and coord.is_deleted = 0
and coord.Coordinator_Type = 'M'
join capspay.Sys_Security_User uid
on coord.Coordinator_User_Id = uid.Security_User_Id
and uid.is_deleted = 0
group by il.client_id
) clist
on il.Client_Id = clist.Client_Id



update il
SET il.salesperson = agg.salesperson
from #invoice_list il
join
(
select client_id, string_agg([Sales_person_name], ', ') as salesperson
from
(
SELECT DISTINCT il.client_id, salesp.[Salesperson_Code], salesp.Sales_Person_Id, sp.Sales_Person_Name
FROM #invoice_list il
join [CapsPay].[Cl_Client_Salesperson] salesp
on il.Client_Id = salesp.Client_Id
and salesp.is_deleted = 0
join [CapsPay].[Ax_Sales_Person] sp
on salesp.Sales_Person_Id = sp.Sales_Person_Id
group by il.client_id, salesp.[Salesperson_Code], salesp.Sales_Person_Id, sp.Sales_Person_Name
) clist
group by client_id
) agg
on il.Client_Id = agg.Client_Id


--DECLARE @v_create_invoice INT
IF @v_create_invoice = 1
BEGIN
DECLARE @eor_id BIGINT, @client_id BIGINT, @batch_id BIGINT, @project_id BIGINT, @invoice_id BIGINT, @invoice_group_id BIGINT, @invoice_num BIGINT, @credit_terms VARCHAR(10), @copy_invoice_group BIGINT, @new_invoice_group_id BIGINT, @new_invoice_id BIGINT;
DECLARE C1 CURSOR FOR SELECT eor_id, client_id, batch_id, project_id, invoice_id, invoice_group_id, credit_terms FROM #invoice_list
OPEN C1
FETCH NEXT FROM C1 INTO @eor_id, @client_id, @batch_id, @project_id, @invoice_id, @invoice_group_id, @credit_terms
WHILE @@FETCH_STATUS = 0
BEGIN
    IF ISNULL(@invoice_id, 0) = 0
	BEGIN
		IF ISNULL(@invoice_group_id, 0) = 0
		BEGIN
		-- select * from #invoice_list
	    --  declare @client_id bigint = 8805, @project_id bigint = 120038
		   SELECT TOP 1 @copy_invoice_group = ig.Invoice_Group_Id
		   FROM capspay.pr_invoice_group ig 
		   JOIN capspay.pr_invoice inv
		   ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
		   and ig.is_deleted = 0
--		   and ig.Is_Sent_To_Accounting = 1
		   and inv.is_deleted = 0
		   join capspay.pa_batch ba
		   on ba.invoice_id = inv.Invoice_Id
		   and ba.is_deleted = 0
		   join capspay.cl_project proj
		   on ba.Project_Id = proj.project_id
		   WHERE proj.Client_Id = @client_id and ba.Project_Id = @project_id AND ISNULL(ig.Invoice_Group_Id, 0) != 0
		   ORDER BY ig.pay_date DESC;
		   IF @copy_invoice_group IS NOT NULL
		   BEGIN
				INSERT INTO [CapsPay].[Pr_Invoice_Group]
						   ([Eor_Id]
						   ,[Client_Id]
						   ,[Project_Id]
						   ,[Office_Id]
						   ,[Invoice_Office_Id]
						   ,[Wc_Group_Id]
						   ,[Due_Date]
						   ,[Pay_Date]
						   ,[Status]
						   ,[Is_Gtn_Ran]
						   ,[Is_Error]
						   ,[Is_Finalized]
						   ,[Is_Check_Reissue]
						   ,[Is_Check_Numbers_Assigned]
						   ,[Is_Checks_Printed]
						   ,[Is_Dd_Created]
						   ,[Is_Sent_To_Accounting]
						   ,[Is_On_Hold]
						   ,[Is_Deleted]
						   ,[Update_Count]
						   ,[Created_On]
						   ,[Finalized_Date]
						   ,[Updated_On]
						   ,[Updated_By]
						   ,[Bank_Id]
						   ,[Bank_Dd_Id]
						   ,[Is_Executive_Pay]
						   ,[Is_Prior_Year_W2]
						   ,[Is_Adjusted_Pre_Close_W2]
						   ,[Is_ACH_Debit]
						   ,[Is_ACH_Debit_Approved]
						   ,[ACH_Debit_Approve_Date]
						   ,[ACH_Debit_Approve_By]
						   ,[Net_Amount]
						   ,[Invoice_Amount]
						   ,[Check_Count]
						   ,[Sent_To_GL]
						   ,[Hold_Release_On]
						   ,[Posted_To_AR]
						   ,[Posted_To_AP]
						   ,[Posted_To_IPR]
						   ,[ACH_Debit_Date]
						   ,[Checks_Printed_On]
						   ,[Dd_Effective_Date]
						   ,[Is_Invoice_Locked_For_ACH_Debit]
						   ,[Invoice_Locked_Date]
						   ,[File_Reference_Id]
						   ,[Fms_File_Uploaded_On]
						   ,[Is_Ready_To_Push_Fms]
						   ,[Batch_Entry_File_Reference_Id]
						   ,[Invoice_Rpt_Name]
						   ,[Cl_Batch_Entry_Rpt_Name]
						   ,[Batch_Entry_Rpt_Name]
						   ,[Process_Status]
						   ,[Approval_Status]
						   ,[Check_Print_Date]
						   ,[Is_Auto_Mode]
						   ,[Auto_Fields_Updated_On]
						   ,[Auto_Fields_Updated_By]
						   ,[Is_Ready_To_Print]
						   ,[First_CBEA_Uploaded_On]
						   ,[Client_Batch_Entry_File_Reference_Id]
						   ,[First_Pre_Invoice_Uploaded_On]
						   ,[Cost_Code_File_Reference_Id]
						   ,[Pre_Invoice_File_Reference_Id]
						   ,[Pre_Invoice_File_Version_Id]
						   ,[Invoice_File_Version_Id]
						   ,[Cl_Batch_Entry_File_Version_Id]
						   ,[Cost_Code_File_Version_Id]
						   ,[Std_Pls_Inv_Fl_Id]
						   ,[Std_Pls_Cbea_Fl_Id]
						   ,[Is_Auto_Invoice_Report_Sent])
					SELECT
						   [Eor_Id]
						   ,[Client_Id]
						   ,[Project_Id]
						   ,[Office_Id]
						   ,[Invoice_Office_Id]
						   ,[Wc_Group_Id]
						   ,CONVERT(DATE, getdate()) AS [Due_Date]
						   ,CONVERT(DATE, getdate()) AS [Pay_Date]
						   ,'PROCESSED' AS [Status]
						   ,1 AS [Is_Gtn_Ran]
						   ,0 AS [Is_Error]
						   ,0 AS [Is_Finalized]
						   ,0 AS [Is_Check_Reissue]
						   ,0 AS [Is_Check_Numbers_Assigned]
						   ,0 AS [Is_Checks_Printed]
						   ,0 AS [Is_Dd_Created]
						   ,0 AS [Is_Sent_To_Accounting]
						   ,0 AS [Is_On_Hold]
						   ,0 AS [Is_Deleted]
						   ,0 AS [Update_Count]
						   ,GETDATE() AS [Created_On]
						   ,NULL AS [Finalized_Date]
						   ,GETDATE() AS [Updated_On]
						   ,30819 AS [Updated_By]
						   ,[Bank_Id]
						   ,[Bank_Dd_Id]
						   ,[Is_Executive_Pay]
						   ,0 AS [Is_Prior_Year_W2]
						   ,0 AS [Is_Adjusted_Pre_Close_W2]
						   ,0 AS [Is_ACH_Debit]
						   ,0 AS [Is_ACH_Debit_Approved]
						   ,NULL AS [ACH_Debit_Approve_Date]
						   ,NULL AS [ACH_Debit_Approve_By]
						   ,0 AS [Net_Amount]
						   ,0 AS [Invoice_Amount]
						   ,0 AS [Check_Count]
						   ,0 AS [Sent_To_GL]
						   ,NULL AS [Hold_Release_On]
						   ,NULL AS [Posted_To_AR]
						   ,NULL AS [Posted_To_AP]
						   ,NULL AS [Posted_To_IPR]
						   ,NULL AS [ACH_Debit_Date]
						   ,NULL AS [Checks_Printed_On]
						   ,NULL AS [Dd_Effective_Date]
						   ,0 AS [Is_Invoice_Locked_For_ACH_Debit]
						   ,NULL AS [Invoice_Locked_Date]
						   ,NULL AS [File_Reference_Id]
						   ,NULL AS [Fms_File_Uploaded_On]
						   ,0 AS [Is_Ready_To_Push_Fms]
						   ,NULL AS [Batch_Entry_File_Reference_Id]
						   ,NULL AS [Invoice_Rpt_Name]
						   ,NULL AS [Cl_Batch_Entry_Rpt_Name]
						   ,NULL AS [Batch_Entry_Rpt_Name]
						   ,NULL AS [Process_Status]
						   ,NULL AS [Approval_Status]
						   ,NULL AS [Check_Print_Date]
						   ,0 AS [Is_Auto_Mode]
						   ,NULL AS [Auto_Fields_Updated_On]
						   ,NULL AS [Auto_Fields_Updated_By]
						   ,0 AS [Is_Ready_To_Print]
						   ,NULL AS [First_CBEA_Uploaded_On]
						   ,NULL AS [Client_Batch_Entry_File_Reference_Id]
						   ,NULL AS [First_Pre_Invoice_Uploaded_On]
						   ,NULL AS [Cost_Code_File_Reference_Id]
						   ,NULL AS [Pre_Invoice_File_Reference_Id]
						   ,NULL AS [Pre_Invoice_File_Version_Id]
						   ,NULL AS [Invoice_File_Version_Id]
						   ,NULL AS [Cl_Batch_Entry_File_Version_Id]
						   ,NULL AS [Cost_Code_File_Version_Id]
						   ,NULL AS [Std_Pls_Inv_Fl_Id]
						   ,NULL AS [Std_Pls_Cbea_Fl_Id]
						   ,NULL AS [Is_Auto_Invoice_Report_Sent]
						FROM capspay.Pr_Invoice_Group WHERE Invoice_Group_Id = @copy_invoice_group;
						SELECT @new_invoice_group_id = SCOPE_IDENTITY();
						--EXEC [CapsPay].[usp_gtn_insert_pay_sheet] @new_invoice_group_id, '2023-01-01', 30819 
						--EXEC [CapsPay].[usp_update_invoice_total] @new_invoice_group_id
	
		   END
		END
		-- (SELECT NEXT VALUE FOR capspay.seq_caps_Invoice_number) AS invoice_num
		IF @eor_id = 1
			SELECT @invoice_num = NEXT VALUE FOR capspay.seq_caps_invoice_number
		ELSE IF @eor_id = 3
			SELECT @invoice_num = NEXT VALUE FOR capspay.seq_pai_invoice_number
		ELSE
			SELECT @invoice_num = NULL;

		IF @invoice_num IS NOT NULL
		BEGIN
			INSERT INTO [CapsPay].[Pr_Invoice]
					   ([Invoice_Num]
					   ,[Invoice_Group_Id]
					   ,[Is_Deleted]
					   ,[Update_Count]
					   ,[Created_On]
					   ,[Updated_On]
					   ,[Updated_By]
					   ,[Payment_Due_On]
					   ,[Is_Payment_On_Hold]
					   ,[Credit_Terms]
					   ,[Invoice_Balance])
			SELECT    @Invoice_Num
					   ,@new_invoice_group_id
					   ,0 AS [Is_Deleted]
					   ,0 AS [Update_Count]
					   ,GETDATE() AS [Created_On]
					   ,GETDATE() AS [Updated_On]
					   ,30819 AS [Updated_By]
					   ,CONVERT(DATE, GETDATE()) AS [Payment_Due_On]
					   ,0 AS [Is_Payment_On_Hold]
					   ,@credit_terms AS [Credit_Terms]
					   ,0 AS [Invoice_Balance]
			SELECT @new_invoice_id = SCOPE_IDENTITY()
			UPDATE ba
			SET invoice_id = @new_invoice_id
			FROM capspay.pa_batch ba
			WHERE batch_id = @batch_id;
			UPDATE #invoice_list
			SET invoice_num = @invoice_num,
			invoice_id = @new_invoice_id,
			Invoice_Group_Id = @new_invoice_group_id
			WHERE current of c1;
		END
	END
	FETCH NEXT FROM C1 INTO @eor_id, @client_id, @batch_id, @project_id, @invoice_id, @invoice_group_id, @credit_terms
END
CLOSE C1
DEALLOCATE C1
END

