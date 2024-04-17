DECLARE @archivedate DATE=DATEADD(YEAR,-10,GETDATE());

DROP TABLE IF EXISTS #invoicegroups
SELECT s.Invoice_Group_Id
INTO #invoicegroups

FROM Caps_Pay_Payroll_Dev_Redesign.capspay.pr_invoice_group s
WHERE s.Pay_Date<@archivedate
AND s.Is_Deleted=0

DROP TABLE IF EXISTS #invoice
SELECT s.Invoice_Id
INTO #invoice
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice s
JOIN #invoicegroups t ON s.Invoice_Group_Id = t.Invoice_Group_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,inv.Created_On)>@archivedate

DROP TABLE IF EXISTS #batch
SELECT s.Batch_Id
INTO #batch
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch s
JOIN #invoice t ON s.Invoice_Id = t.Invoice_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,ISNULL(pb.Created_On,pb.Updated_On))>@archivedate

DROP TABLE IF EXISTS #timecard_header
SELECT s.Timecard_Header_Id--,s.Updated_On,@archivedate
INTO #timecard_header
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Header s
JOIN #batch t ON s.Batch_Id = t.Batch_Id
WHERE s.Is_Deleted=0
AND CONVERT(DATE,ISNULL(s.Created_On,s.Updated_On))>@archivedate

DROP TABLE IF EXISTS #timecard_day
SELECT s.Timecard_Day_Id--,s.Updated_On,@archivedate
INTO #timecard_day
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Day s
JOIN #timecard_header t ON s.Timecard_Header_Id = t.Timecard_Header_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,s.Updated_On)>@archivedate

DROP TABLE IF EXISTS #timecard_gross
SELECT s.Timecard_Gross_Id--,s.Updated_On,@archivedate AS priorto10years
INTO #timecard_gross
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross s
JOIN #timecard_day t ON s.Timecard_Day_Id = t.Timecard_Day_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,s.Updated_On)>@archivedate

DROP TABLE IF EXISTS #timecard_gross_alloc
SELECT s.Timecard_Gross_Alloc_Id,s.Updated_On,@archivedate AS priorto10years
INTO #timecard_gross_alloc
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Gross_Alloc s
JOIN #timecard_gross t ON s.Timecard_Gross_Id = t.Timecard_Gross_Id
WHERE s.Is_Deleted=0
--AND CONVERT(DATE,ISNULL(s.Created_On,s.Updated_On))>@archivedate

DROP TABLE IF EXISTS #aa_bank_check_num_audit
SELECT Bank_Check_Num_Audit_Id
INTO #aa_bank_check_num_audit
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Aa_Bank_Check_Num_Audit s
JOIN #invoicegroups t ON t.Invoice_Group_Id = s.Invoice_Group_Id
WHERE s.Is_Deleted=0

DROP TABLE IF EXISTS #paysheet
SELECT ps.Pay_Sheet_Id,ps.Eor_Employee_Id,ps.Check_Number
INTO #paysheet
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps 
JOIN #invoicegroups ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id  
WHERE ps.Is_Deleted=0

DROP TABLE IF EXISTS #eoremployee_paysheet_w4_state
SELECT s.Eor_Employee_W4_State_Id
INTO #eoremployee_paysheet_w4_state
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State s
 JOIN #paysheet ps ON ps.Pay_Sheet_Id = s.Pay_sheet_id AND ps.Eor_Employee_Id = s.Eor_Employee_Id
WHERE s.Is_Deleted=0

DROP TABLE IF EXISTS #fileinput
SELECT fi.File_Input_Id
INTO #fileinput
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.File_Input fi
JOIN #batch ON #batch.Batch_Id = fi.Batch_Id 
WHERE fi.Is_Deleted=0

DROP TABLE IF EXISTS #invoicegrouptotal
SELECT igt.Invoice_Group_Totals_Id
INTO #invoicegrouptotal
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Invoice_Group_Totals igt
JOIN #invoicegroups ig ON ig.Invoice_Group_Id = igt.Invoice_Group_Id 
WHERE igt.Is_Deleted=0

DROP TABLE IF EXISTS #batchamtran
SELECT pba.Batch_Am_Tran_Id
INTO #batchamtran
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Am_Tran pba
 JOIN #batch ON #batch.Batch_Id = pba.Batch_Id 

DROP TABLE IF EXISTS #batchbilling
SELECT pbb.Batch_Billing_Id
INTO #batchbilling
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Billing pbb
 JOIN #batch ON #batch.Batch_Id = pbb.Batch_Id 
 WHERE pbb.Is_Deleted=0

DROP TABLE IF EXISTS #batchdeductions
SELECT ded.Batch_Deduction_Id
INTO #batchdeductions
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Deduction ded
 JOIN #batch ON #batch.Batch_Id = ded.Batch_Id 
 WHERE ded.Is_Deleted=0

DROP TABLE IF EXISTS #batchdefaults
SELECT de.Batch_Defaults_Id
INTO #batchdefaults
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Defaults de
JOIN #batch ON #batch.Batch_Id = de.Batch_Id
WHERE de.Is_Deleted=0

DROP TABLE IF EXISTS #batchexpensecostcodemapping
SELECT s.Batch_Expense_Costcode_Mapping_Id
INTO #batchexpensecostcodemapping
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Expense_Costcode_Mapping s
 JOIN #batch ON #batch.Batch_Id = s.Batch_Id 
 WHERE s.Is_Deleted=0

DROP TABLE IF EXISTS #batchfee
SELECT pbfee.Batch_Fee_Id
INTO #batchfee
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Fee pbfee
 JOIN #batch ON #batch.Batch_Id = pbfee.Batch_Id 
 WHERE pbfee.Is_Deleted=0

DROP TABLE IF EXISTS #batchgrosscostcodemapping
SELECT s.Batch_Gross_Costcode_Mapping_Id
INTO #batchgrosscostcodemapping
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Gross_Costcode_Mapping s
JOIN #batch ON #batch.Batch_Id = s.Batch_Id 
WHERE s.Is_Deleted=0

SELECT s.Batch_Other_Pay_Costcode_Mapping_Id
INTO #batchothercostcodemapping
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping s
JOIN #batch ON #batch.Batch_Id = s.Batch_Id
WHERE s.Is_Deleted=0

DROP TABLE IF EXISTS #invoicepayment
SELECT pay.Invoice_Payment_Id
INTO #invoicepayment
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Payment pay
 JOIN #invoice inv ON inv.Invoice_Id = pay.Invoice_Id 
 WHERE pay.Is_Deleted=0

 DROP TABLE IF EXISTS #invoicesheet
 SELECT sheet.Invoice_Sheet_Id
 INTO #invoicesheet
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Sheet sheet
 JOIN #invoice inv ON inv.Invoice_Id = sheet.Invoice_Id 
 WHERE sheet.Is_Deleted=0

 DROP TABLE IF EXISTS #taxpayment
 SELECT tax.Tax_Payment_Id
 INTO #taxpayment
  FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Tax_Payment tax
JOIN  #paysheet ON #paysheet.Check_Number = tax.Check_Number 
WHERE  tax.Is_Deleted=0

DROP TABLE IF EXISTS #psdeduction
SELECT  ded.Ps_Deduction_Id
INto #psdeduction
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Deduction ded
JOIN #paysheet ON #paysheet.Pay_Sheet_Id = ded.Pay_Sheet_Id 
WHERE ded.Is_Deleted=0

DROP TABLE IF EXISTS #pseortax
SELECT  tax.Ps_Eor_Tax_Id
INTO #pseortax
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax tax
JOIN #timecard_header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
WHERE tax.Is_Deleted=0

SELECT pay.Ps_Payment_Id
INTO #pspayment
 FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment pay
 JOIN #paysheet ps ON ps.Pay_Sheet_Id = pay.Pay_Sheet_Id AND ps.Check_Number = pay.Check_Number
 WHERE pay.Is_Deleted=0

 DROP TABLE IF EXISTS #psstoppaymentdetails
 SELECT t.Stop_Payment_Detail_Id
 INTO #psstoppaymentdetails
  FROM CapsPay.Ps_Stop_Payment_Detail t
  JOIN #pspayment s ON s.Ps_Payment_Id = t.Ps_Payment_Id 
  WHERE t.Is_Deleted=0
 
SET IDENTITY_INSERT CapsPay.Aa_Bank_Check_Num_Audit ON
INSERT INTO CapsPay.Aa_Bank_Check_Num_Audit (Bank_Check_Num_Audit_Id,
											 Bank_Id,
                                             Invoice_Group_Id,
                                             From_Check_Num,
                                             To_Check_Num,
                                             Updated_By,
                                             Created_On,
                                             Is_Deleted,
                                             Archived_On)
SELECT aud.Bank_Check_Num_Audit_Id,
											 aud.Bank_Id,
                                             aud.Invoice_Group_Id,
                                             aud.From_Check_Num,
                                             aud.To_Check_Num,
                                             aud.Updated_By,
                                             aud.Created_On,
                                             aud.Is_Deleted,
                                             GETDATE() AS Archived_On
FROM #aa_bank_check_num_audit aa
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Aa_Bank_Check_Num_Audit aud ON aud.Bank_Check_Num_Audit_Id = aa.Bank_Check_Num_Audit_Id
AND aud.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Aa_Bank_Check_Num_Audit OFF


 SET IDENTITY_INSERT CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State ON
 INSERT INTO CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State (Eor_Employee_Pay_Sheet_W4__Id,
														 Eor_Employee_W4_State_Id,
                                                         Pay_sheet_id,
                                                         Eor_Employee_Id,
                                                         State,
                                                         Effective_Date,
                                                         Internal_Param_Name,
                                                         Value,
                                                         Is_Deleted,
                                                         Is_Current_State_W4,
                                                         Archived_On)
SELECT s.Eor_Employee_Pay_Sheet_W4__Id,
							 s.Eor_Employee_W4_State_Id,
                             s.Pay_sheet_id,
                             s.Eor_Employee_Id,
                             s.State,
                             s.Effective_Date,
                             s.Internal_Param_Name,
                             s.Value,
                             s.Is_Deleted,
                             s.Is_Current_State_W4,
                             GETDATE() as Archived_On
FROM #eoremployee_paysheet_w4_state t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State s ON t.Eor_Employee_W4_State_Id = s.Eor_Employee_W4_State_Id 
WHERE s.Is_Deleted=0
 SET IDENTITY_INSERT CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State OFF

 SET IDENTITY_INSERT CapsPay.File_Input ON
 INSERT INTO CapsPay.File_Input (File_Input_Id,
								 Batch_Id,
                                 Upload_File_Name,
                                 File_Reference_Id,
                                 Is_Reviewed,
                                 File_Type,
                                 Created_On,
                                 Created_by,
                                 Updated_On,
                                 Updated_By,
                                 Is_Deleted,
                                 File_Input_Received,
                                 Is_File_Upload_In_Progress,
                                 Is_Received_Empty_Input,
                                 Archived_On)
 SELECT fip.File_Input_Id,
								 fip.Batch_Id,
                                 fip.Upload_File_Name,
                                 fip.File_Reference_Id,
                                 fip.Is_Reviewed,
                                 fip.File_Type,
                                 fip.Created_On,
                                 fip.Created_by,
                                 fip.Updated_On,
                                 fip.Updated_By,
                                 fip.Is_Deleted,
                                 fip.File_Input_Received,
                                 fip.Is_File_Upload_In_Progress,
                                 fip.Is_Received_Empty_Input,
                                 GETDATE() AS Archived_On
FROM #fileinput fi
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.File_Input  fip ON fip.File_Input_Id = fi.File_Input_Id AND fip.Is_Deleted=0
 SET IDENTITY_INSERT CapsPay.File_Input OFF

 SET IDENTITY_INSERT CapsPay.Invoice_Group_Totals ON
 INSERT INTO CapsPay.Invoice_Group_Totals (Invoice_Group_Totals_Id,
										   Invoice_Group_Id,
                                           Report_Id,
                                           SP_Name,
                                           Invoice_Total,
                                           Is_Deleted,
                                           Created_On,
                                           Created_By,
                                           Sub_Report_Id,
                                           Updated_On,
                                           Updated_By,
                                           Archived_On)
SELECT t.Invoice_Group_Totals_Id,
										   t.Invoice_Group_Id,
                                           t.Report_Id,
                                           t.SP_Name,
                                           t.Invoice_Total,
                                           t.Is_Deleted,
                                           t.Created_On,
                                           t.Created_By,
                                           t.Sub_Report_Id,
                                           t.Updated_On,
                                           t.Updated_By,
                                           GETDATE() AS Archived_On
FROM #invoicegrouptotal igt
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Invoice_Group_Totals t 
ON t.Invoice_Group_Totals_Id = igt.Invoice_Group_Totals_Id AND t.Is_Deleted=0
 SET IDENTITY_INSERT CapsPay.Invoice_Group_Totals OFF

 SET IDENTITY_INSERT CapsPay.Pa_Batch ON
 INSERT INTO CapsPay.Pa_Batch (Batch_Id,
					   Project_Id,
                       Office_Id,
                       Invoice_Office_Id,
                       Location_Id,
                       Project_Location_Id,
                       Client_Prod_Job_Num_Id,
                       Invoice_Id,
                       Signatory_Number,
                       Signatory_Account,
                       Batch_Type,
                       Batch_Description,
                       Batch_Status,
                       Pre_Consol_Status,
                       Pay_Date,
                       Due_Date,
                       Work_Start_Date,
                       Is_Use_French_Hours,
                       Is_Allow_Walking_Meals,
                       Is_Waive_Mp,
                       Is_Ignore_Premium_Ot,
                       Is_Allow_Premium_Ot,
                       Is_Travel_At_Ot_Prem_Rate,
                       Is_Ignore_Producers_Week,
                       Am_Transaction_Num,
                       French_Hours_Day_1,
                       French_Hours_Day_2,
                       French_Hours_Day_3,
                       French_Hours_Day_4,
                       French_Hours_Day_5,
                       French_Hours_Day_6,
                       French_Hours_Day_7,
                       Is_Suppress_Reg_Pay,
                       Default_Work_Zone,
                       Is_Default_On_Prod,
                       Process_Status,
                       Check_Memo,
                       Check_Pay_Period_Override,
                       Is_Internal_Use,
                       Is_Rxd_From_Client,
                       Is_Deleted,
                       Update_Count,
                       Updated_On,
                       Created_On,
                       Updated_By,
                       Is_Etc_Batch,
                       Is_Reviewed,
                       Is_Cfwt_Exempt,
                       Project_Special_Rule_Id,
                       Source,
                       Arrival_Date_Time,
                       Submitted_Date_Time,
                       Created_By,
                       First_PreInvoiced_Date_Time,
                       Payroll_Soruce_Id,
                       Is_Do_Not_Display_Checks,
                       ECAD,
                       Is_Master_Filed,
                       Master_Filed_Updated_By,
                       Is_Checked_Keyed,
                       Checked_Keyed_Updated_By,
                       Is_Audit_Sent,
                       Audit_Sent,
                       Is_Followed_Up,
                       Followed_Up,
                       Notes,
                       Is_QC_QA,
                       QC_QA_Updated_By,
                       QC_QA_Updated_On,
                       Master_Filed_Updated_On,
                       Checked_Keyed_Updated_On,
                       Audit_Sent_Updated_On,
                       Followed_Up_Updated_On,
                       Notes_Updated_On,
                       Is_Live_Checks_Only,
                       Is_Client_Approved,
                       Client_Approved_On,
                       Client_Approved_Updated_On,
                       Runner,
                       WC_Type,
                       Duplicate_Check,
                       Is_Questions_Sent,
                       Invoice_Sent,
                       Cover_Sheet_Notes,
                       Is_Checks_Return_To_Coordinator,
                       Is_Check_Copies,
                       Is_Invoice_Only,
                       Cover_Sheet_Contract_Type,
                       Is_Mail_Checks,
                       Batch_Cover_Sheet_Updated_By,
                       Is_Mail_Checks_Except_For_These_Names,
                       Arrival_Time,
                       Audit_Sent_Time,
                       Payroll_Input_Id,
                       Archived_On)
SELECT pb.Batch_Id,
					   pb.Project_Id,
                       pb.Office_Id,
                       pb.Invoice_Office_Id,
                       pb.Location_Id,
                       pb.Project_Location_Id,
                       pb.Client_Prod_Job_Num_Id,
                       pb.Invoice_Id,
                       pb.Signatory_Number,
                       pb.Signatory_Account,
                       pb.Batch_Type,
                       pb.Batch_Description,
                       pb.Batch_Status,
                       pb.Pre_Consol_Status,
                       pb.Pay_Date,
                       pb.Due_Date,
                       pb.Work_Start_Date,
                       pb.Is_Use_French_Hours,
                       pb.Is_Allow_Walking_Meals,
                       pb.Is_Waive_Mp,
                       pb.Is_Ignore_Premium_Ot,
                       pb.Is_Allow_Premium_Ot,
                       pb.Is_Travel_At_Ot_Prem_Rate,
                       pb.Is_Ignore_Producers_Week,
                       pb.Am_Transaction_Num,
                       pb.French_Hours_Day_1,
                       pb.French_Hours_Day_2,
                       pb.French_Hours_Day_3,
                       pb.French_Hours_Day_4,
                       pb.French_Hours_Day_5,
                       pb.French_Hours_Day_6,
                       pb.French_Hours_Day_7,
                       pb.Is_Suppress_Reg_Pay,
                       pb.Default_Work_Zone,
                       pb.Is_Default_On_Prod,
                       pb.Process_Status,
                       pb.Check_Memo,
                       pb.Check_Pay_Period_Override,
                       pb.Is_Internal_Use,
                       pb.Is_Rxd_From_Client,
                       pb.Is_Deleted,
                       pb.Update_Count,
                       pb.Updated_On,
                       pb.Created_On,
                       pb.Updated_By,
                       pb.Is_Etc_Batch,
                       pb.Is_Reviewed,
                       pb.Is_Cfwt_Exempt,
                       pb.Project_Special_Rule_Id,
                       pb.Source,
                       pb.Arrival_Date_Time,
                       pb.Submitted_Date_Time,
                       pb.Created_By,
                       pb.First_PreInvoiced_Date_Time,
                       pb.Payroll_Soruce_Id,
                       pb.Is_Do_Not_Display_Checks,
                       pb.ECAD,
                       pb.Is_Master_Filed,
                       pb.Master_Filed_Updated_By,
                       pb.Is_Checked_Keyed,
                       pb.Checked_Keyed_Updated_By,
                       pb.Is_Audit_Sent,
                       pb.Audit_Sent,
                       pb.Is_Followed_Up,
                       pb.Followed_Up,
                       pb.Notes,
                       pb.Is_QC_QA,
                       pb.QC_QA_Updated_By,
                       pb.QC_QA_Updated_On,
                       pb.Master_Filed_Updated_On,
                       pb.Checked_Keyed_Updated_On,
                       pb.Audit_Sent_Updated_On,
                       pb.Followed_Up_Updated_On,
                       pb.Notes_Updated_On,
                       pb.Is_Live_Checks_Only,
                       pb.Is_Client_Approved,
                       pb.Client_Approved_On,
                       pb.Client_Approved_Updated_On,
                       pb.Runner,
                       pb.WC_Type,
                       pb.Duplicate_Check,
                       pb.Is_Questions_Sent,
                       pb.Invoice_Sent,
                       pb.Cover_Sheet_Notes,
                       pb.Is_Checks_Return_To_Coordinator,
                       pb.Is_Check_Copies,
                       pb.Is_Invoice_Only,
                       pb.Cover_Sheet_Contract_Type,
                       pb.Is_Mail_Checks,
                       pb.Batch_Cover_Sheet_Updated_By,
                       pb.Is_Mail_Checks_Except_For_These_Names,
                       pb.Arrival_Time,
                       pb.Audit_Sent_Time,
                       pb.Payroll_Input_Id,
                       GETDATE() AS Archived_On
FROM #batch b
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch pb ON pb.Batch_Id = b.Batch_Id AND pb.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pa_Batch ON

  SET IDENTITY_INSERT CapsPay.Pa_Batch_Am_Tran ON
  INSERT INTO CapsPay.Pa_Batch_Am_Tran (Batch_Am_Tran_Id,
										Batch_Id,
                                        State,
                                        Job_Number,
                                        Transno,
                                        Archived_On)
  SELECT s.Batch_Am_Tran_Id,
										s.Batch_Id,
                                        s.State,
                                        s.Job_Number,
                                        s.Transno,
                                        GETDATE() AS Archived_On
FROM #batchamtran t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Am_Tran s ON s.Batch_Am_Tran_Id = t.Batch_Am_Tran_Id 
  SET IDENTITY_INSERT CapsPay.Pa_Batch_Am_Tran OFF

  SET IDENTITY_INSERT CapsPay.Pa_Batch_Billing ON
  INSERT INTO CapsPay.Pa_Batch_Billing (Batch_Billing_Id,
										  Batch_Id,
                                        Fee_Type_Id,
                                        Amount,
                                        Calc_By,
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
                                        Description,
                                        Is_Deleted,
                                        Update_Count,
                                        Created_On,
                                        Updated_On,
                                        Updated_By,
                                        Archived_On)
  SELECT s.Batch_Billing_Id,
										s.Batch_Id,
                                        s.Fee_Type_Id,
                                        s.Amount,
                                        s.Calc_By,
                                        s.Tk1_Val,
                                        s.Tk2_Val,
                                        s.Tk3_Val,
                                        s.Tk4_Val,
                                        s.Tk5_Val,
                                        s.Tk6_Val,
                                        s.Tk7_Val,
                                        s.Tk8_Val,
                                        s.Tk9_Val,
                                        s.Tk10_Val,
                                        s.Description,
                                        s.Is_Deleted,
                                        s.Update_Count,
                                        s.Created_On,
                                        s.Updated_On,
                                        s.Updated_By,
                                        GETDATE() AS Archived_On
 FROM #batchbilling b
 JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Billing s ON s.Batch_Billing_Id = b.Batch_Billing_Id AND s.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pa_Batch_Billing ON

  SET IDENTITY_INSERT CapsPay.Pa_Batch_Deduction ON
  INSERT INTO CapsPay.Pa_Batch_Deduction (Batch_Deduction_Id,
								  Batch_Id,
                                  Deduction_Type_Id,
                                  Deduction_Date,
                                  Is_Billable_Deduction,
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
                                  Calc_Rate,
                                  Pr_Vendor_Id,
                                  Note,
                                  Is_Deleted,
                                  Update_Count,
                                  Created_On,
                                  Updated_On,
                                  Updated_By,
                                  Valid_From,
                                  Valid_To,
                                  Archived_On)
  SELECT s.Batch_Deduction_Id,
								  s.Batch_Id,
                                  s.Deduction_Type_Id,
                                  s.Deduction_Date,
                                  s.Is_Billable_Deduction,
                                  s.Tk1_Val,
                                  s.Tk2_Val,
                                  s.Tk3_Val,
                                  s.Tk4_Val,
                                  s.Tk5_Val,
                                  s.Tk6_Val,
                                  s.Tk7_Val,
                                  s.Tk8_Val,
                                  s.Tk9_Val,
                                  s.Tk10_Val,
                                  s.Calc_By,
                                  s.Calc_Rate,
                                  s.Pr_Vendor_Id,
                                  s.Note,
                                  s.Is_Deleted,
                                  s.Update_Count,
                                  s.Created_On,
                                  s.Updated_On,
                                  s.Updated_By,
                                  s.Valid_From,
                                  s.Valid_To,
                                  GETDATE() AS Archived_On
FROM  #batchdeductions d
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Deduction s ON s.Batch_Deduction_Id = d.Batch_Deduction_Id AND s.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pa_Batch_Deduction OFF 

  SET IDENTITY_INSERT CapsPay.Pa_Batch_Defaults ON
  INSERT  INTO  CapsPay.Pa_Batch_Defaults (Batch_Defaults_Id,
								 Batch_Id,
                                 Shoot_Date,
                                 Work_Zone,
                                 Crew_Call_Time,
                                 Is_Ndb_Flag,
                                 Is_Walking_Meal,
                                 Is_Grace_Meal1,
                                 Is_Grace_Meal2,
                                 Is_Grace_Wrap,
                                 Time_In,
                                 Time_M1_Out,
                                 Time_M1_In,
                                 Time_Out,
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
                                 Is_Deleted,
                                 Update_Count,
                                 Updated_On,
                                 Updated_By,
                                 Project_Location_Id,
                                 Archived_On)
  SELECT s.Batch_Defaults_Id,
								 s.Batch_Id,
                                 s.Shoot_Date,
                                 s.Work_Zone,
                                 s.Crew_Call_Time,
                                 s.Is_Ndb_Flag,
                                 s.Is_Walking_Meal,
                                 s.Is_Grace_Meal1,
                                 s.Is_Grace_Meal2,
                                 s.Is_Grace_Wrap,
                                 s.Time_In,
                                 s.Time_M1_Out,
                                 s.Time_M1_In,
                                 s.Time_Out,
                                 s.Tk1_Val,
                                 s.Tk2_Val,
                                 s.Tk3_Val,
                                 s.Tk4_Val,
                                 s.Tk5_Val,
                                 s.Tk6_Val,
                                 s.Tk7_Val,
                                 s.Tk8_Val,
                                 s.Tk9_Val,
                                 s.Tk10_Val,
                                 s.Is_Deleted,
                                 s.Update_Count,
                                 s.Updated_On,
                                 s.Updated_By,
                                 s.Project_Location_Id,
                                 GETDATE() AS Archived_On
FROM #batchdefaults d
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Defaults s ON s.Batch_Defaults_Id = d.Batch_Defaults_Id AND s.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pa_Batch_Defaults OFF

  SET IDENTITY_INSERT CapsPay.Pa_Batch_Expense_Costcode_Mapping ON
  INSERT INTO CapsPay.Pa_Batch_Expense_Costcode_Mapping (Batch_Expense_Costcode_Mapping_Id,
														 Batch_Id,
                                                         Expense_Definition_Id,
                                                         Contract_Id,
                                                         Union_Contract_Id,
                                                         Schedule_Id,
                                                         Schedule_Occupation_Id,
                                                         Hire_Location_Id,
                                                         Work_Zone,
                                                         Is_Prod,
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
                                                         Is_Deleted,
                                                         Update_Count,
                                                         Updated_On,
                                                         Updated_By,
                                                         Contract_Type_Id,
                                                         Budget_Type_Id,
                                                         Valid_From,
                                                         Valid_To,
                                                         Archived_On)
  SELECT s.Batch_Expense_Costcode_Mapping_Id,
														 s.Batch_Id,
                                                         s.Expense_Definition_Id,
                                                         s.Contract_Id,
                                                         s.Union_Contract_Id,
                                                         s.Schedule_Id,
                                                         s.Schedule_Occupation_Id,
                                                         s.Hire_Location_Id,
                                                         s.Work_Zone,
                                                         s.Is_Prod,
                                                         s.Tk1_Val,
                                                         s.Tk2_Val,
                                                         s.Tk3_Val,
                                                         s.Tk4_Val,
                                                         s.Tk5_Val,
                                                         s.Tk6_Val,
                                                         s.Tk7_Val,
                                                         s.Tk8_Val,
                                                         s.Tk9_Val,
                                                         s.Tk10_Val,
                                                         s.Is_Deleted,
                                                         s.Update_Count,
                                                         s.Updated_On,
                                                         s.Updated_By,
                                                         s.Contract_Type_Id,
                                                         s.Budget_Type_Id,
                                                         s.Valid_From,
                                                         s.Valid_To,
                                                         GETDATE() AS Archived_On
FROM #batchexpensecostcodemapping t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Expense_Costcode_Mapping s ON s.Batch_Expense_Costcode_Mapping_Id = t.Batch_Expense_Costcode_Mapping_Id AND s.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pa_Batch_Expense_Costcode_Mapping OFF

  SET IDENTITY_INSERT CapsPay.Pa_Batch_Fee ON 
  INSERT INTO CapsPay.Pa_Batch_Fee (Batch_Fee_Id,
									Batch_Id,
                                    Fee_Type_Id,
                                    Is_Flat_Fee_For_Batch,
                                    Is_Default,
                                    Rate,
                                    Amount,
                                    Min_Invoice_Amt,
                                    Min_Person_Invoice_Amt,
                                    Cap_Person_Invoice_Amt,
                                    Min_Person_Day_Invoice_Amt,
                                    Cap_Person_Day_Invoice_Amt,
                                    Min_Person_Period_Invoice_Amt,
                                    Cap_Person_Period_Invoice_Amt,
                                    Cap_Total_Invoice_Amt,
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
                                    Is_Deleted,
                                    Update_Count,
                                    Created_On,
                                    Updated_On,
                                    Updated_By,
                                    Archived_On)
  SELECT fee.Batch_Fee_Id,
									fee.Batch_Id,
                                    fee.Fee_Type_Id,
                                    fee.Is_Flat_Fee_For_Batch,
                                    fee.Is_Default,
                                    fee.Rate,
                                    fee.Amount,
                                    fee.Min_Invoice_Amt,
                                    fee.Min_Person_Invoice_Amt,
                                    fee.Cap_Person_Invoice_Amt,
                                    fee.Min_Person_Day_Invoice_Amt,
                                    fee.Cap_Person_Day_Invoice_Amt,
                                    fee.Min_Person_Period_Invoice_Amt,
                                    fee.Cap_Person_Period_Invoice_Amt,
                                    fee.Cap_Total_Invoice_Amt,
                                    fee.Tk1_Val,
                                    fee.Tk2_Val,
                                    fee.Tk3_Val,
                                    fee.Tk4_Val,
                                    fee.Tk5_Val,
                                    fee.Tk6_Val,
                                    fee.Tk7_Val,
                                    fee.Tk8_Val,
                                    fee.Tk9_Val,
                                    fee.Tk10_Val,
                                    fee.Is_Deleted,
                                    fee.Update_Count,
                                    fee.Created_On,
                                    fee.Updated_On,
                                    fee.Updated_By,
                                    GETDATE() AS Archived_On
 FROM #batchfee t
 JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Fee fee ON fee.Batch_Fee_Id = t.Batch_Fee_Id AND fee.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pa_Batch_Fee OFF

  SET IDENTITY_INSERT CapsPay.Pa_Batch_Gross_Costcode_Mapping ON 
  INSERT INTO CapsPay.Pa_Batch_Gross_Costcode_Mapping (Batch_Gross_Costcode_Mapping_Id,
													   Batch_Id,
                                                       Contract_Id,
                                                       Union_Contract_Id,
                                                       Schedule_Id,
                                                       Schedule_Occupation_Id,
                                                       Htg_Pay_Code,
                                                       G_Mult,
                                                       Day_Number,
                                                       Day_Of_Week,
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
                                                       Is_Deleted,
                                                       Update_Count,
                                                       Updated_On,
                                                       Updated_By,
                                                       Not_Null_Count,
                                                       Valid_From,
                                                       Valid_To,
                                                       Archived_On)
  SELECT s.Batch_Gross_Costcode_Mapping_Id,
													   s.Batch_Id,
                                                       s.Contract_Id,
                                                       s.Union_Contract_Id,
                                                       s.Schedule_Id,
                                                       s.Schedule_Occupation_Id,
                                                       s.Htg_Pay_Code,
                                                       s.G_Mult,
                                                       s.Day_Number,
                                                       s.Day_Of_Week,
                                                       s.Tk1_Val,
                                                       s.Tk2_Val,
                                                       s.Tk3_Val,
                                                       s.Tk4_Val,
                                                       s.Tk5_Val,
                                                       s.Tk6_Val,
                                                       s.Tk7_Val,
                                                       s.Tk8_Val,
                                                       s.Tk9_Val,
                                                       s.Tk10_Val,
                                                       s.Is_Deleted,
                                                       s.Update_Count,
                                                       s.Updated_On,
                                                       s.Updated_By,
                                                       s.Not_Null_Count,
                                                       s.Valid_From,
                                                       s.Valid_To,
                                                       GETDATE() AS Archived_On
FROM #batchgrosscostcodemapping t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Gross_Costcode_Mapping s ON s.Batch_Gross_Costcode_Mapping_Id = t.Batch_Gross_Costcode_Mapping_Id AND s.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pa_Batch_Gross_Costcode_Mapping OFF

  SET IDENTITY_INSERT CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping ON
  INSERT INTO CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping (Batch_Other_Pay_Costcode_Mapping_Id,
												   Batch_Id,
                                                   Other_Pay_Definition_Id,
                                                   Effective_Date,
                                                   Contract_Id,
                                                   Union_Contract_Id,
                                                   Schedule_Id,
                                                   Schedule_Occupation_Id,
                                                   Hire_Location_Id,
                                                   Work_Zone,
                                                   Is_Prod,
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
                                                   Is_Deleted,
                                                   Update_Count,
                                                   Updated_On,
                                                   Updated_By,
                                                   Contract_Type_Id,
                                                   Budget_Type_Id,
                                                   Valid_From,
                                                   Valid_To,
                                                   Archived_On)
  SELECT s.Batch_Other_Pay_Costcode_Mapping_Id,
												   s.Batch_Id,
                                                   s.Other_Pay_Definition_Id,
                                                   s.Effective_Date,
                                                   s.Contract_Id,
                                                   s.Union_Contract_Id,
                                                   s.Schedule_Id,
                                                   s.Schedule_Occupation_Id,
                                                   s.Hire_Location_Id,
                                                   s.Work_Zone,
                                                   s.Is_Prod,
                                                   s.Tk1_Val,
                                                   s.Tk2_Val,
                                                   s.Tk3_Val,
                                                   s.Tk4_Val,
                                                   s.Tk5_Val,
                                                   s.Tk6_Val,
                                                   s.Tk7_Val,
                                                   s.Tk8_Val,
                                                   s.Tk9_Val,
                                                   s.Tk10_Val,
                                                   s.Is_Deleted,
                                                   s.Update_Count,
                                                   s.Updated_On,
                                                   s.Updated_By,
                                                   s.Contract_Type_Id,
                                                   s.Budget_Type_Id,
                                                   s.Valid_From,
                                                   s.Valid_To,
                                                   GETDATE() AS Archived_On
FROM #batchothercostcodemapping t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping s ON s.Batch_Other_Pay_Costcode_Mapping_Id = t.Batch_Other_Pay_Costcode_Mapping_Id AND s.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping OFF

  SET IDENTITY_INSERT CapsPay.Pr_Invoice ON
  INSERT INTO CapsPay.Pr_Invoice (Invoice_Id,
						  Invoice_Num,
                          Invoice_Group_Id,
                          Is_Deleted,
                          Update_Count,
                          Created_On,
                          Updated_On,
                          Updated_By,
                          Payment_Due_On,
                          Is_Payment_On_Hold,
                          Credit_Terms,
                          Invoice_Balance,
                          Archived_On)
 SELECT s.Invoice_Id,
						  s.Invoice_Num,
                          s.Invoice_Group_Id,
                          s.Is_Deleted,
                          s.Update_Count,
                          s.Created_On,
                          s.Updated_On,
                          s.Updated_By,
                          s.Payment_Due_On,
                          s.Is_Payment_On_Hold,
                          s.Credit_Terms,
                          s.Invoice_Balance,
                          GETDATE() AS Archived_On
FROM #invoice t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice s ON s.Invoice_Id = t.Invoice_Id AND s.Is_Deleted=0
  SET IDENTITY_INSERT CapsPay.Pr_Invoice OFF

SET IDENTITY_INSERT CapsPay.Pr_Invoice_Group ON
INSERT INTO CapsPay.Pr_Invoice_Group (Invoice_Group_Id,
									  Eor_Id,
                                      Client_Id,
                                      Project_Id,
                                      Office_Id,
                                      Invoice_Office_Id,
                                      Wc_Group_Id,
                                      Due_Date,
                                      Pay_Date,
                                      Status,
                                      Is_Gtn_Ran,
                                      Is_Error,
                                      Is_Finalized,
                                      Is_Check_Reissue,
                                      Is_Check_Numbers_Assigned,
                                      Is_Checks_Printed,
                                      Is_Dd_Created,
                                      Is_Sent_To_Accounting,
                                      Is_On_Hold,
                                      Is_Deleted,
                                      Update_Count,
                                      Created_On,
                                      Finalized_Date,
                                      Updated_On,
                                      Updated_By,
                                      Bank_Id,
                                      Bank_Dd_Id,
                                      Is_Executive_Pay,
                                      Is_Prior_Year_W2,
                                      Is_Adjusted_Pre_Close_W2,
                                      Is_ACH_Debit,
                                      Is_ACH_Debit_Approved,
                                      ACH_Debit_Approve_Date,
                                      ACH_Debit_Approve_By,
                                      Net_Amount,
                                      Invoice_Amount,
                                      Check_Count,
                                      Sent_To_GL,
                                      Hold_Release_On,
                                      Posted_To_AR,
                                      Posted_To_AP,
                                      Posted_To_IPR,
                                      ACH_Debit_Date,
                                      Checks_Printed_On,
                                      Dd_Effective_Date,
                                      Is_Invoice_Locked_For_ACH_Debit,
                                      Invoice_Locked_Date,
                                      File_Reference_Id,
                                      Fms_File_Uploaded_On,
                                      Is_Ready_To_Push_Fms,
                                      Batch_Entry_File_Reference_Id,
                                      Invoice_Rpt_Name,
                                      Cl_Batch_Entry_Rpt_Name,
                                      Batch_Entry_Rpt_Name,
                                      Process_Status,
                                      Approval_Status,
                                      Check_Print_Date,
                                      Is_Auto_Mode,
                                      Auto_Fields_Updated_On,
                                      Auto_Fields_Updated_By,
                                      Is_Ready_To_Print,
                                      First_CBEA_Uploaded_On,
                                      Client_Batch_Entry_File_Reference_Id,
                                      First_Pre_Invoice_Uploaded_On,
                                      Cost_Code_File_Reference_Id,
                                      Pre_Invoice_File_Reference_Id,
                                      Pre_Invoice_File_Version_Id,
                                      Invoice_File_Version_Id,
                                      Cl_Batch_Entry_File_Version_Id,
                                      Cost_Code_File_Version_Id,
                                      Std_Pls_Inv_Fl_Id,
                                      Std_Pls_Cbea_Fl_Id,
                                      Is_Auto_Invoice_Report_Sent,
                                      FR_First_Followed_Up_On,
                                      FR_Followed_Up_Count,
                                      Printed_Checks_File_Reference_Id,
                                      Printed_Checks_FMS_Uploaded_On,
                                      Auto_Invoice_Report_Sent_On,
                                      Is_Net_Calc_Error,
                                      Is_Invoice_Total_Mismatch,
                                      Is_Approved,
                                      Approved_By,
                                      Approved_on,
                                      Archived_On)
SELECT pig.Invoice_Group_Id,
									  pig.Eor_Id,
                                      pig.Client_Id,
                                      pig.Project_Id,
                                      pig.Office_Id,
                                      pig.Invoice_Office_Id,
                                      pig.Wc_Group_Id,
                                      pig.Due_Date,
                                      pig.Pay_Date,
                                      pig.Status,
                                      pig.Is_Gtn_Ran,
                                      pig.Is_Error,
                                      pig.Is_Finalized,
                                      pig.Is_Check_Reissue,
                                      pig.Is_Check_Numbers_Assigned,
                                      pig.Is_Checks_Printed,
                                      pig.Is_Dd_Created,
                                      pig.Is_Sent_To_Accounting,
                                      pig.Is_On_Hold,
                                      pig.Is_Deleted,
                                      pig.Update_Count,
                                      pig.Created_On,
                                      pig.Finalized_Date,
                                      pig.Updated_On,
                                      pig.Updated_By,
                                      pig.Bank_Id,
                                      pig.Bank_Dd_Id,
                                      pig.Is_Executive_Pay,
                                      pig.Is_Prior_Year_W2,
                                      pig.Is_Adjusted_Pre_Close_W2,
                                      pig.Is_ACH_Debit,
                                      pig.Is_ACH_Debit_Approved,
                                      pig.ACH_Debit_Approve_Date,
                                      pig.ACH_Debit_Approve_By,
                                      pig.Net_Amount,
                                      pig.Invoice_Amount,
                                      pig.Check_Count,
                                      pig.Sent_To_GL,
                                      pig.Hold_Release_On,
                                      pig.Posted_To_AR,
                                      pig.Posted_To_AP,
                                      pig.Posted_To_IPR,
                                      pig.ACH_Debit_Date,
                                      pig.Checks_Printed_On,
                                      pig.Dd_Effective_Date,
                                      pig.Is_Invoice_Locked_For_ACH_Debit,
                                      pig.Invoice_Locked_Date,
                                      pig.File_Reference_Id,
                                      pig.Fms_File_Uploaded_On,
                                      pig.Is_Ready_To_Push_Fms,
                                      pig.Batch_Entry_File_Reference_Id,
                                      pig.Invoice_Rpt_Name,
                                      pig.Cl_Batch_Entry_Rpt_Name,
                                      pig.Batch_Entry_Rpt_Name,
                                      pig.Process_Status,
                                      pig.Approval_Status,
                                      pig.Check_Print_Date,
                                      pig.Is_Auto_Mode,
                                      pig.Auto_Fields_Updated_On,
                                      pig.Auto_Fields_Updated_By,
                                      pig.Is_Ready_To_Print,
                                      pig.First_CBEA_Uploaded_On,
                                      pig.Client_Batch_Entry_File_Reference_Id,
                                      pig.First_Pre_Invoice_Uploaded_On,
                                      pig.Cost_Code_File_Reference_Id,
                                      pig.Pre_Invoice_File_Reference_Id,
                                      pig.Pre_Invoice_File_Version_Id,
                                      pig.Invoice_File_Version_Id,
                                      pig.Cl_Batch_Entry_File_Version_Id,
                                      pig.Cost_Code_File_Version_Id,
                                      pig.Std_Pls_Inv_Fl_Id,
                                      pig.Std_Pls_Cbea_Fl_Id,
                                      pig.Is_Auto_Invoice_Report_Sent,
                                      pig.FR_First_Followed_Up_On,
                                      pig.FR_Followed_Up_Count,
                                      pig.Printed_Checks_File_Reference_Id,
                                      pig.Printed_Checks_FMS_Uploaded_On,
                                      pig.Auto_Invoice_Report_Sent_On,
                                      pig.Is_Net_Calc_Error,
                                      pig.Is_Invoice_Total_Mismatch,
                                      pig.Is_Approved,
                                      pig.Approved_By,
                                      pig.Approved_on,
                                      GETDATE() AS Archived_On
FROM #invoicegroups ig
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Group pig ON pig.Invoice_Group_Id = ig.Invoice_Group_Id
SET IDENTITY_INSERT CapsPay.Pr_Invoice_Group OFF

SET IDENTITY_INSERT CapsPay.Pr_Invoice_Payment ON 
INSERT INTO CapsPay.Pr_Invoice_Payment (Invoice_Payment_Id,
										Invoice_Id,
                                        Individual_Id_Number,
                                        Individual_Name,
                                        Payment_Processed_On,
                                        Amount,
                                        Invoice_Payment_Batch_Id,
                                        Is_Sent_To_Bank,
                                        Is_EMail_Sent_To_Client,
                                        Payment_Type,
                                        Payment_Status,
                                        Payment_Number,
                                        Bank_Name,
                                        Bank_Route,
                                        Bank_Acct,
                                        Acct_Type,
                                        Is_Deleted,
                                        Update_Count,
                                        Created_On,
                                        Cleared_Datetime,
                                        Updated_On,
                                        Updated_By,
                                        Addenda_Data,
                                        ACH_Debit_Consolidate_To_One_Transaction,
                                        Transaction_Code,
                                        Archived_On)
SELECT s.Invoice_Payment_Id,
										s.Invoice_Id,
                                        s.Individual_Id_Number,
                                        s.Individual_Name,
                                        s.Payment_Processed_On,
                                        s.Amount,
                                        s.Invoice_Payment_Batch_Id,
                                        s.Is_Sent_To_Bank,
                                        s.Is_EMail_Sent_To_Client,
                                        s.Payment_Type,
                                        s.Payment_Status,
                                        s.Payment_Number,
                                        s.Bank_Name,
                                        s.Bank_Route,
                                        s.Bank_Acct,
                                        s.Acct_Type,
                                        s.Is_Deleted,
                                        s.Update_Count,
                                        s.Created_On,
                                        s.Cleared_Datetime,
                                        s.Updated_On,
                                        s.Updated_By,
                                        s.Addenda_Data,
                                        s.ACH_Debit_Consolidate_To_One_Transaction,
                                        s.Transaction_Code,
                                        GETDATE() AS Archived_On
FROM #invoicepayment t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Payment s ON s.Invoice_Payment_Id = t.Invoice_Payment_Id AND s.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Pr_Invoice_Payment OFF

SET IDENTITY_INSERT CapsPay.Pr_Invoice_Sheet ON
INSERT INTO CapsPay.Pr_Invoice_Sheet (Invoice_Sheet_Id,
								      Invoice_Id,
                                      Pay_Date,
                                      Pay_Year,
                                      Pay_Year_Month,
                                      Project_Employee_Id,
                                      Eor_Employee_Id,
                                      Is_Error,
                                      Is_Deleted,
                                      Update_Count,
                                      Created_On,
                                      Updated_On,
                                      Updated_By,
                                      Archived_On)
SELECT s.Invoice_Sheet_Id,
								      s.Invoice_Id,
                                      s.Pay_Date,
                                      s.Pay_Year,
                                      s.Pay_Year_Month,
                                      s.Project_Employee_Id,
                                      s.Eor_Employee_Id,
                                      s.Is_Error,
                                      s.Is_Deleted,
                                      s.Update_Count,
                                      s.Created_On,
                                      s.Updated_On,
                                      s.Updated_By,
                                      GETDATE() AS Archived_On
FROM #invoicesheet t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Invoice_Sheet s ON s.Invoice_Sheet_Id = t.Invoice_Sheet_Id AND s.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Pr_Invoice_Sheet OFF

SET IDENTITY_INSERT CapsPay.Pr_Tax_Payment ON 
INSERT INTO CapsPay.Pr_Tax_Payment (Tax_Payment_Id,
									Tax_Type_Id,
                                    Bank_Id,
                                    Eor_Id,
                                    Amount,
                                    Tax_Year_Month,
                                    Pmt_Year_Month,
                                    Check_Type,
                                    Check_Number,
                                    Check_Date,
                                    Liability_Date,
                                    Payment_Comment,
                                    Is_Sent_To_Gl,
                                    Is_Deleted,
                                    Update_Count,
                                    Updated_On,
                                    Updated_By,
                                    Is_Send_To_Gl,
                                    Valid_From,
                                    Valid_To,
                                    Archived_On)
SELECT s.Tax_Payment_Id,
									s.Tax_Type_Id,
                                    s.Bank_Id,
                                    s.Eor_Id,
                                    s.Amount,
                                    s.Tax_Year_Month,
                                    s.Pmt_Year_Month,
                                    s.Check_Type,
                                    s.Check_Number,
                                    s.Check_Date,
                                    s.Liability_Date,
                                    s.Payment_Comment,
                                    s.Is_Sent_To_Gl,
                                    s.Is_Deleted,
                                    s.Update_Count,
                                    s.Updated_On,
                                    s.Updated_By,
                                    s.Is_Send_To_Gl,
                                    s.Valid_From,
                                    s.Valid_To,
                                    GETDATE() AS Archived_On
FROM #taxpayment t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pr_Tax_Payment s ON s.Tax_Payment_Id = t.Tax_Payment_Id AND s.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Pr_Tax_Payment OFF

SET IDENTITY_INSERT CapsPay.Ps_Deduction ON
INSERT INTO CapsPay.Ps_Deduction (Ps_Deduction_Id,
								  Pay_Sheet_Id,
                                  Eor_Employee_Garnishment_Id,
                                  Eor_Employee_Minor_Trust_Fund_Id,
                                  Deduction_Date,
                                  Amount,
                                  Calc_By,
                                  Amount_Calculated_On,
                                  Is_Not_Taken,
                                  Is_Deleted,
                                  Update_Count,
                                  Created_On,
                                  Updated_On,
                                  Updated_By,
                                  Work_Period,
                                  Ps_Deduction_Adjustment_From_Id,
                                  Archived_On)
SELECT s.Ps_Deduction_Id,
								  s.Pay_Sheet_Id,
                                  s.Eor_Employee_Garnishment_Id,
                                  s.Eor_Employee_Minor_Trust_Fund_Id,
                                  s.Deduction_Date,
                                  s.Amount,
                                  s.Calc_By,
                                  s.Amount_Calculated_On,
                                  s.Is_Not_Taken,
                                  s.Is_Deleted,
                                  s.Update_Count,
                                  s.Created_On,
                                  s.Updated_On,
                                  s.Updated_By,
                                  s.Work_Period,
                                  s.Ps_Deduction_Adjustment_From_Id,
                                  GETDATE() AS Archived_On
FROM #psdeduction t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Deduction s ON s.Ps_Deduction_Id = t.Ps_Deduction_Id AND s.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Ps_Deduction OFF

SET IDENTITY_INSERT CapsPay.Ps_Eor_Tax ON 
INSERT INTO CapsPay.Ps_Eor_Tax (Ps_Eor_Tax_Id.
								Timecard_Header_Id,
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
                                Is_Tax_Relief,
                                Archived_On)
SELECT s.Ps_Eor_Tax_Id.
								s.Timecard_Header_Id,
                                s.Tax_Type_Id,
                                s.State_W4_Effective_Date,
                                s.Is_Employee_Tax,
                                s.Is_Supplemental_Pay,
                                s.Is_Pending,
                                s.Country,
                                s.State,
                                s.Amount,
                                s.Amount_Calculated_On,
                                s.Taxable_Amount,
                                s.Tax_Rate,
                                s.Geocode,
                                s.Pay_Year_Month,
                                s.Orig_Pay_Year_Month,
                                s.Tax_Type,
                                s.Is_Deleted,
                                s.Update_Count,
                                s.Created_On,
                                s.Updated_On,
                                s.Updated_By,
                                s.Timecard_Header_Void_Id,
                                s.Is_Courtesy_Tax,
                                s.Is_Tax_Relief,
                                GETDATE() AS Archived_On
FROM #pseortax t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Eor_Tax s ON s.Ps_Eor_Tax_Id = t.Ps_Eor_Tax_Id AND s.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Ps_Eor_Tax OFF

SET IDENTITY_INSERT CapsPay.Ps_Pay_Sheet ON 
INSERT INTO CapsPay.Ps_Pay_Sheet (Pay_Sheet_Id,
								  Invoice_Group_Id,
                                  Eor_Employee_Id,
                                  Employee_Type_Id,
                                  Pay_Sheet_Reprint_Id,
                                  Pay_Date,
                                  State_W4_Effective_Date,
                                  Pay_Year,
                                  Pay_Year_Month,
                                  Pay_Period_D,
                                  Pay_Period_W,
                                  Pay_Period_Bw,
                                  Pay_Period_Sm,
                                  Pay_Period_M,
                                  Pay_Period_Q,
                                  Pay_Period_Sa,
                                  Project_Employee_Id,
                                  Ssn,
                                  Eor_Loan_Out_Corp_Id,
                                  Is_Pay_To_Agent,
                                  Agent_Id,
                                  Pay_Frequency,
                                  Last_Name,
                                  First_Name,
                                  Middle_Initial,
                                  Payee,
                                  Eor_Employee_Address_Res_Id,
                                  Eor_Employee_Address_Mail_Id,
                                  Eor_Employee_W4_Fed_Id,
                                  Net_Amount,
                                  Expense_Check_Number,
                                  Check_Number,
                                  Is_Error,
                                  Is_Deleted,
                                  Update_Count,
                                  Created_On,
                                  Updated_On,
                                  Updated_By,
                                  Is_Paper_Less,
                                  Check_Memo,
                                  Is_Do_Not_Display_Checks,
                                  ECAD,
                                  File_Reference_Id,
                                  Fms_File_Uploaded_On,
                                  Is_Override,
                                  FMS_Upload_Initiated_On,
                                  Report_Id,
                                  Report_Group_Id,
                                  Archived_On)
SELECT s.Pay_Sheet_Id,
								  s.Invoice_Group_Id,
                                  s.Eor_Employee_Id,
                                  s.Employee_Type_Id,
                                  s.Pay_Sheet_Reprint_Id,
                                  s.Pay_Date,
                                  s.State_W4_Effective_Date,
                                  s.Pay_Year,
                                  s.Pay_Year_Month,
                                  s.Pay_Period_D,
                                  s.Pay_Period_W,
                                  s.Pay_Period_Bw,
                                  s.Pay_Period_Sm,
                                  s.Pay_Period_M,
                                  s.Pay_Period_Q,
                                  s.Pay_Period_Sa,
                                  s.Project_Employee_Id,
                                  s.Ssn,
                                  s.Eor_Loan_Out_Corp_Id,
                                  s.Is_Pay_To_Agent,
                                  s.Agent_Id,
                                  s.Pay_Frequency,
                                  s.Last_Name,
                                  s.First_Name,
                                  s.Middle_Initial,
                                  s.Payee,
                                  s.Eor_Employee_Address_Res_Id,
                                  s.Eor_Employee_Address_Mail_Id,
                                  s.Eor_Employee_W4_Fed_Id,
                                  s.Net_Amount,
                                  s.Expense_Check_Number,
                                  s.Check_Number,
                                  s.Is_Error,
                                  s.Is_Deleted,
                                  s.Update_Count,
                                  s.Created_On,
                                  s.Updated_On,
                                  s.Updated_By,
                                  s.Is_Paper_Less,
                                  s.Check_Memo,
                                  s.Is_Do_Not_Display_Checks,
                                  s.ECAD,
                                  s.File_Reference_Id,
                                  s.Fms_File_Uploaded_On,
                                  s.Is_Override,
                                  s.FMS_Upload_Initiated_On,
                                  s.Report_Id,
                                  s.Report_Group_Id,
                                  GETDATE() AS Archived_On
FROM #paysheet t 
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet s ON s.Pay_Sheet_Id = t.Pay_Sheet_Id AND s.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Ps_Pay_Sheet OFF

SET IDENTITY_INSERT CapsPay.Ps_Payment ON 
INSERT INTO CapsPay.Ps_Payment (Ps_Payment_Id,
								Pay_Sheet_Id,
                                Bank_Id,
                                Ps_Payment_Void_From_Id,
                                Ps_Payment_Reissue_From_Id,
                                Payment_Type,
                                Is_Sep_Expense,
                                Payment_Status,
                                Payment_Number,
                                Amount,
                                Check_Number,
                                Bank_Name,
                                Bank_Route,
                                Acct_Type,
                                Bank_Acct,
                                Limit_Amount,
                                Memo_Line,
                                Is_Deleted,
                                Update_Count,
                                Created_On,
                                Cleared_Datetime,
                                Updated_On,
                                Updated_By,
                                Timecard_Header_Void_Id,
                                Is_Sent_To_Bank,
                                Dd_Batch_Num,
                                Stop_Payment_Status_Id,
                                Payment_Status_Id,
                                Sent_To_Bank_On,
                                Archived_On)
SELECT s.Ps_Payment_Id,
								s.Pay_Sheet_Id,
                                s.Bank_Id,
                                s.Ps_Payment_Void_From_Id,
                                s.Ps_Payment_Reissue_From_Id,
                                s.Payment_Type,
                                s.Is_Sep_Expense,
                                s.Payment_Status,
                                s.Payment_Number,
                                s.Amount,
                                s.Check_Number,
                                s.Bank_Name,
                                s.Bank_Route,
                                s.Acct_Type,
                                s.Bank_Acct,
                                s.Limit_Amount,
                                s.Memo_Line,
                                s.Is_Deleted,
                                s.Update_Count,
                                s.Created_On,
                                s.Cleared_Datetime,
                                s.Updated_On,
                                s.Updated_By,
                                s.Timecard_Header_Void_Id,
                                s.Is_Sent_To_Bank,
                                s.Dd_Batch_Num,
                                s.Stop_Payment_Status_Id,
                                s.Payment_Status_Id,
                                s.Sent_To_Bank_On,
                                GETDATE() AS Archived_On
FROM #pspayment t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Payment s ON s.Ps_Payment_Id = t.Ps_Payment_Id AND s.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Ps_Payment OFF


SET IDENTITY_INSERT CapsPay.Ps_Stop_Payment_Detail ON
INSERT INTO CapsPay.Ps_Stop_Payment_Detail (Stop_Payment_Detail_Id,
											Stop_Payment_Header_Id,
                                            Ps_Payment_Id,
                                            Check_Number,
                                            Request_Date,
                                            Stop_Payment_Action_Type,
                                            Expire_Date,
                                            Status_Out,
                                            Status_Description,
                                            Created_On,
                                            Created_By,
                                            Updated_On,
                                            Updated_By,
                                            Update_Count,
                                            Is_Deleted,
                                            Archived_On)
SELECT s.Stop_Payment_Detail_Id,
											s.Stop_Payment_Header_Id,
                                            s.Ps_Payment_Id,
                                            s.Check_Number,
                                            s.Request_Date,
                                            s.Stop_Payment_Action_Type,
                                            s.Expire_Date,
                                            s.Status_Out,
                                            s.Status_Description,
                                            s.Created_On,
                                            s.Created_By,
                                            s.Updated_On,
                                            s.Updated_By,
                                            s.Update_Count,
                                            s.Is_Deleted,
                                            GETDATE() AS Archived_On
FROM #psstoppaymentdetails t
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Stop_Payment_Detail s ON s.Stop_Payment_Detail_Id = t.Stop_Payment_Detail_Id AND s.Is_Deleted=0
SET IDENTITY_INSERT CapsPay.Ps_Stop_Payment_Detail OFF
