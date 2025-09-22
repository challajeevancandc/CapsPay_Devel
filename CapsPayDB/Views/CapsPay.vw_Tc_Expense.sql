SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW CapsPay.vw_Tc_Expense   
AS    
SELECT      
 tce.Timecard_Expense_Id    
,tce.Expense_Definition_Id    
,tce.Timecard_Header_Id    
,tce.Client_Prod_Job_Num_Id    
,tce.Tk1_Val    
,tce.Tk2_Val    
,tce.Tk3_Val    
,tce.Tk4_Val    
,tce.Tk5_Val    
,tce.Tk6_Val    
,tce.Tk7_Val    
,tce.Tk8_Val    
,tce.Tk9_Val    
,tce.Tk10_Val    
,tce.Expense_Date    
,tce.Expense_Rate    
,tce.Location_Id    
,CASE WHEN pb.Batch_Type ='Pensiononly' THEN 0 ELSE  tce.Expense_Quantity END AS Expense_Quantity    
,CASE WHEN pb.Batch_Type ='Pensiononly' THEN 0 ELSE tce.Expense_Amount END AS Expense_Amount    
,tce.Is_Deleted    
,tce.Update_Count    
,tce.Updated_On    
,tce.Updated_By    
,tce.Temp_Id    
,tce.Expense_Location    
,tce.Project_Location_Id    
,tce.Is_Split    
,tce.Schedule_Occupation_Id    
,tce.Work_State    
,tce.Sort_Order    
,tce.Is_Multiple    
,tce.Is_Usage    
,tce.Is_Session    
,tce.Scale    
,tce.Is_Vacation    
,tce.Is_Holiday    
,tce.Is_Misc    
,tce.Is_Expense    
,tce.Is_Taxable    
,tce.Is_Compable    
,tce.Is_Fringeable    
,tce.Is_Commissionable    
,tce.Is_Feesable    
,tce.Rev_Mask    
,tce.Exp_Mask    
,tce.Rev_Mask_Corp    
,tce.Exp_Mask_Corp    
,tce.Is_Supplemental_Pay    
,tce.Pay_Type_Id    
,ISNULL(tce.is_worked_hours,0) AS is_worked_hours    
,tce.project_employee_expense_id  
,tce.Is_Nondiscretionary
,tce.Document_Id
,tce.Rental_Days,
tce.Expense_Tracking_Id
FROM capspay.Tc_Expense  AS tce WITH (NOLOCK)    
JOIN CapsPay.Tc_Timecard_Header AS tch WITH (NOLOCK)    
ON tch.Timecard_Header_Id = tce.Timecard_Header_Id    
JOIN CapsPay.Pa_Batch  pb WITH (NOLOCK)    
ON pb.Batch_Id = Tch.Batch_Id    
  