CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_Corp_Name ON CapsPay.Eo_Eor_Loan_Out_Corp (  Corp_Name ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , City , Country , Eor_Id , Eor_Loan_Out_Corp_Id , Fed_Id , Is_Active , Is_Deleted , State , Update_Count , Updated_By , Updated_On , Zip )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_Fed_Id_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp (  Fed_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Loan_Out_Corp_Id , Status )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Is_Deleted_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Is_Deleted ASC  , Eor_Employee_Master_Id ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Loan_Out_Corp_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Id , Pay_Frequency )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Is_Deleted_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Is_Deleted ASC  , Eor_Employee_Master_Id ASC  )   INCLUDE ( Eor_Employee_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Eor_Employee_Master_Id ASC  )   INCLUDE ( Agent_Commission , Agent_Id , Check_Memo , Created_On , Employee_Type_Id , Eor_Employee_Id , Eor_Hire_Date , Eor_Id , Eor_Loan_Out_Corp_Id , Is_Deleted , Is_Direct_Deposit , Is_Expense_On_Sep_Check , Is_Pay_To_Agent , Pay_Frequency , Term_Date , Update_Count , Updated_By , Updated_On , Warning_Message )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id_Status_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Loan_Out_Corp_Id ASC  , Status ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Status_Is_Deleted_Eor_Employee_Id ON CapsPay.Eo_Eor_Employee (  Status ASC  , Is_Deleted ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Eor_Loan_Out_Corp_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id ON CapsPay.Eo_Eor_Employee (  Eor_Loan_Out_Corp_Id ASC  )   INCLUDE ( Agent_Commission , Agent_Id , Check_Memo , Created_On , Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Hire_Date , Eor_Id , Is_Deleted , Is_Direct_Deposit , Is_Expense_On_Sep_Check , Is_Pay_To_Agent , Pay_Frequency , Status , Term_Date , Update_Count , Updated_By , Updated_On , Warning_Message )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Eor_Loan_Out_Corp_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Eor_Loan_Out_Corp_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Status )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Invoice_Group_Id_Is_Deleted_Net_Amount ON CapsPay.Ps_Pay_Sheet (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Net_Amount )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id , Invoice_Group_Id , Pay_Sheet_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Eor_Employee_Id_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Pay_Date , Pay_Sheet_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Ssn_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Ssn ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Check_Number_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Check_Number ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Wc_Group_Id_Is_Deleted ON CapsPay.Cf_Wc_State (  Wc_Group_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Table_Is_Deleted ON CapsPay.Su_Text (  Parent_Table ASC  , Is_Deleted ASC  )   INCLUDE ( Parent_Key )    
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Table_Parent_Key_Is_Deleted ON CapsPay.Su_Text (  Parent_Table ASC  , Parent_Key ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Key_Is_Deleted ON CapsPay.Su_Text (  Parent_Key ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Batch_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Occupation_Id , Project_Employee_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Pay_Sheet_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Pay_Sheet_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Adjusted_From_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  )   INCLUDE ( Batch_Id , Client_Prod_Job_Num_Id , Hire_Location_Id , Occupation_Id , Pay_Sheet_Id , Project_Employee_Id , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Employee_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Project_Employee_Id ASC  )   INCLUDE ( Batch_Id , Occupation_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Employee_Id ON CapsPay.Tc_Timecard_Header (  Project_Employee_Id ASC  )   INCLUDE ( Batch_Id , Pay_Sheet_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Voucher_Number )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Hourly_Pay_Rate , Is_Cfwt_Exempt , Is_Flagged , Is_Sick_Time_Accrual , Location_Id , Pay_Rate , Prev_Timecard_Type_Id , Project_Employee_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Update_Count , Updated_By , Updated_On , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Timecard_Type_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Prev_Timecard_Type_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Timecard_Header_Adjusted_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Min_Call_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Min_Call_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Client_Id_Is_Deleted ON CapsPay.Em_Employee (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Employee_Num , Email , Employee_Id , Eor_Employee_Id , First_Name , Is_Corp_Ind , Last_Name , Ssn , Suta_State , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Is_Deleted_Eor_Employee_Id ON CapsPay.Em_Employee (  Is_Deleted ASC  , Eor_Employee_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Eor_Employee_Id ON CapsPay.Em_Employee (  Eor_Employee_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Ssn_Is_Deleted ON CapsPay.Em_Employee (  Ssn ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Is_Deleted_Updated_By ON CapsPay.Em_Employee (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( Am_Employee_Num , Client_Id , Email , Employee_Id , Eor_Employee_Id , First_Name , Is_Corp_Ind , Last_Name , Ssn , Suta_State , Update_Count , Updated_On , Wcomp_Type_Code )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Client_Id_Last_Name_Ssn_Am_Employee_Num_Is_Deleted ON CapsPay.Em_Employee (  Client_Id ASC  , Last_Name ASC  , Ssn ASC  , Am_Employee_Num ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Billing_Contact_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Billing_Contact (  Client_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Is_Deleted_Internal_Param_Name ON CapsPay.Eo_Eor_Employee_W4_State (  Is_Deleted ASC  , Internal_Param_Name ASC  )   INCLUDE ( Eor_Employee_Id , Value )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Eor_Employee_Id_Is_Deleted_Internal_Param_Name ON CapsPay.Eo_Eor_Employee_W4_State (  Eor_Employee_Id ASC  , Is_Deleted ASC  , Internal_Param_Name ASC  )   INCLUDE ( Value )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Effective_Date_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_State (  Effective_Date ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_State (  Is_Deleted ASC  )   INCLUDE ( Effective_Date , Eor_Employee_Id , State )    
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Is_Deleted ASC  )   INCLUDE ( Holiday_Def_Id , Union_Local_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Union_Local_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Union_Local_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Holiday_Def_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Contract_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Contract_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Contract_Id_Union_Local_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Contract_Id ASC  , Union_Local_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Security_User_Id_Is_User_Viewable_Remove_Datetime ON CapsPay.Rp_Report_Audit (  Security_User_Id ASC  , Is_User_Viewable ASC  , Remove_Datetime ASC  )   INCLUDE ( Batch_Id , Build_Elap_Time , Created_On , Eor_Id , File_Name , Invoice_Group_Id , Is_Crystal , Is_Error , Is_Pdf_Only , Project_Id , Report_Audit_Id , Report_Complete_Datetime , Report_Group_Id , Report_Id , Report_Name_Id , Report_Params , Report_Submit_Type , Viewed_Count , Viewed_Datetime , Viewer_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Batch_Id_Is_Error ON CapsPay.Rp_Report_Audit (  Batch_Id ASC  , Is_Error ASC  )   INCLUDE ( File_Name , Report_Audit_Id , Report_Complete_Datetime , Report_Name_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Invoice_Group_Id_Is_User_Viewable_Remove_Datetime ON CapsPay.Rp_Report_Audit (  Invoice_Group_Id ASC  , Is_User_Viewable ASC  , Remove_Datetime ASC  )   INCLUDE ( Report_Audit_Id , Viewer_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Is_Deleted ON CapsPay.Em_Project_Employee (  Is_Deleted ASC  )   INCLUDE ( Contract_Id , Employee_Id , Hire_Location_Id , Project_Employee_Id , Schedule_Id , Union_Contract_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Employee_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Project_Employee_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Project_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Project_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Is_Deleted_Updated_By ON CapsPay.Em_Project_Employee (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( Accrual_Paid_Unworked_Hol , Card_Number , Contract_Id , Department_Id , Employee_Id , Hire_Location_Id , Is_Active , Is_Allow_Pay_Below_Scale , Is_On_Producer_Week , Is_Overtime_Exempt , Is_Pay_Expense_Sep_Check , Is_Restrict_To_8_Per_Day , Project_Employee_Id , Project_Id , Schedule_Id , Union_Contract_Id , Update_Count , Updated_On , Wcomp_Type_Code )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id_Union_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Contract_Id ASC  , Union_Contract_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Union_Contract_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id ON CapsPay.Em_Project_Employee (  Contract_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Checks_Printed ON CapsPay.Pr_Invoice_Group (  Is_Checks_Printed ASC  )   INCLUDE ( Invoice_Group_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Client_Id_Is_Finalized_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Client_Id ASC  , Is_Finalized ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Deleted ASC  )   INCLUDE ( Due_Date , Invoice_Group_Id , Invoice_Office_Id , Is_Check_Numbers_Assigned , Is_Check_Reissue , Is_Checks_Printed , Is_Executive_Pay , Is_On_Hold , Is_Sent_To_Accounting , Office_Id , Pay_Date , Status , Update_Count , Updated_By )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Sent_To_Accounting ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Office_Id , Office_Id , Pay_Date , Status , Updated_By )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Deleted_Is_Sent_To_Accounting ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Deleted ASC  , Is_Sent_To_Accounting ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Office_Id , Is_Checks_Printed , Is_On_Hold , Office_Id , Pay_Date , Status , Updated_By )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Sent_To_Accounting ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Date )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp_State (  Eor_Loan_Out_Corp_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Is_Deleted ON CapsPay.Em_Occupation (  Is_Deleted ASC  )   INCLUDE ( Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Project_Employee_Id , Rate_Units , Schedule_Occupation_Id , Update_Count , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Project_Employee_Id_Is_Deleted ON CapsPay.Em_Occupation (  Project_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Rate_Units , Schedule_Occupation_Id , Update_Count , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Em_Occupation (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Occupation_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Union_Contract_Id_Is_Deleted ON CapsPay.Hg_Schedule (  Union_Contract_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Timecard_Type_Id ON CapsPay.Hg_Schedule (  Timecard_Type_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Schedule_Code ON CapsPay.Hg_Schedule (  Schedule_Code ASC  )   INCLUDE ( Schedule_Id , Union_Contract_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Security_User_Id_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Security_User_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Security_Role_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Security_User_Id_Security_Role_Id_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Security_User_Id ASC  , Security_Role_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Security_User_Role_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Is_Deleted ASC  )   INCLUDE ( Security_Role_Id , Security_User_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Last_Name_First_Name ON CapsPay.Eo_Eor_Employee_Master (  Last_Name ASC  , First_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , Phone1 , Phone2 , SSN )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_SSN ON CapsPay.Eo_Eor_Employee_Master (  SSN ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Is_Deleted ON CapsPay.Eo_Eor_Employee_Master (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Master_Id , SSN )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Last_Name ON CapsPay.Eo_Eor_Employee_Master (  Last_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , First_Name , Phone1 , Phone2 , SSN )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_First_Name ON CapsPay.Eo_Eor_Employee_Master (  First_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , Last_Name , Phone1 , Phone2 , SSN )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Contract (  Client_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Is_Deleted ON CapsPay.Cl_Client_Contract (  Is_Deleted ASC  )   INCLUDE ( Client_Contract_Id , Client_Id , Contract_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Contract_Id_Is_Deleted ON CapsPay.Cl_Client_Contract (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_Eor_Employee_Id_Addr_Type ON CapsPay.Eo_Eor_Employee_Address (  Eor_Employee_Id ASC  , Addr_Type ASC  )   INCLUDE ( Effective_Date , Is_Deleted , Is_Latest , State )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_Addr_Type_Is_Deleted_Is_Latest_Effective_Date ON CapsPay.Eo_Eor_Employee_Address (  Addr_Type ASC  , Is_Deleted ASC  , Is_Latest ASC  , Effective_Date ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , City , Eor_Employee_Id , State , Zip )    
GO
CREATE NONCLUSTERED INDEX IX_Aa_Bank_Check_Num_Audit_Invoice_Group_Id_Is_Deleted ON CapsPay.Aa_Bank_Check_Num_Audit (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Bank_Id , From_Check_Num , To_Check_Num )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Deleted ON CapsPay.Tc_Timecard_Gross_old1 (  is_deleted ASC  )   INCLUDE ( G_Calc_Pay_Rate , G_Gross , G_Hours , hourly_scale_rate , is_expense , is_taxable , Pay_Type , tc_timecard_day_hnw_payout_id , timecard_day_id , timecard_gross_id , timecard_header_id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Gross_old1 (  timecard_header_id ASC  , is_deleted ASC  )   INCLUDE ( G_Calc_Pay_Rate , G_Gross , G_Hours , is_expense , is_holidayable , is_taxable , is_vacationable , Pay_Type_Code , tc_fringe_payout_id , timecard_day_id , timecard_gross_id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_timecard_day_id_is_deleted ON CapsPay.Tc_Timecard_Gross_old1 (  timecard_day_id ASC  , is_deleted ASC  )   INCLUDE ( tc_timecard_day_hnw_payout_id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Client_Rehire_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Client_Rehire (  Eor_Employee_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Id_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Fringe (  Fr_Fringe_Line_Id ASC  , Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Fringe_Amount )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Is_Deleted ON CapsPay.Tc_Fringe (  Is_Deleted ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Fringe_Amount , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Fringe (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Fringe_Amount )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Fr_Fringe_Line_Id_Is_Deleted ON CapsPay.Tc_Fringe (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Fringe_Amount , Timecard_Day_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Timecard_Day_Id_Is_Deleted_Fringe_Amount ON CapsPay.Tc_Fringe (  Timecard_Day_Id ASC  , Is_Deleted ASC  , Fringe_Amount ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Tc_Fringe_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Is_Deleted_Fringe_Amount ON CapsPay.Tc_Fringe (  Is_Deleted ASC  , Fringe_Amount ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Tc_Fringe_Id , Timecard_Day_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Invoice_Id_Is_Deleted ON CapsPay.Pr_Invoice (  Invoice_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Num )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Invoice_Group_Id_Is_Deleted ON CapsPay.Pr_Invoice (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Is_Deleted ON CapsPay.Pr_Invoice (  Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Id , Invoice_Num )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Is_Deleted ON CapsPay.Cl_Client_Fee (  Is_Deleted ASC  )   INCLUDE ( Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Client_Id , Fee_Type_Id , Is_Default , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Rate )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Client_Id_Fee_Type_Id_Is_Deleted ON CapsPay.Cl_Client_Fee (  Client_Id ASC  , Fee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Is_Default , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Rate )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Fee (  Client_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id ON CapsPay.Cc_Cost_Code (  Eor_Id ASC  )   INCLUDE ( Acct_Type , Cost_Code_Id , Tk1_Val )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Schedule_Id_Is_Active_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (  Schedule_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Description , Occ_Code )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Invoice_Group_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Invoice_Group_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Is_Active_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Deduction_Type_Id , Effective_Date , Eor_Employee_Deduction_Id , Eor_Employee_Id , Invoice_Group_Id , Pay_Cycle , Union_Local_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Is_Deleted ASC  )   INCLUDE ( Client_Id , Deduction_Type_Id , Description , Effective_Date , Eor_Employee_Id , Invoice_Group_Id , Pay_Cycle , Union_Local_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Deduction_Type_Id , Description , Effective_Date , Invoice_Group_Id , Pay_Cycle , Union_Local_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted ON CapsPay.Pa_Batch (  Is_Deleted ASC  )   INCLUDE ( Batch_Id , Created_On , Due_Date , Invoice_Id , Pay_Date , Project_Id , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Invoice_Id_Is_Deleted ON CapsPay.Pa_Batch (  Invoice_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Batch_Status , Batch_Type , Project_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Location_Id_Batch_Type_Work_Start_Date_Is_Internal_Use_Is_Deleted_Batch_Status ON CapsPay.Pa_Batch (  Location_Id ASC  , Batch_Type ASC  , Work_Start_Date ASC  , Is_Internal_Use ASC  , Is_Deleted ASC  , Batch_Status ASC  )   INCLUDE ( Batch_Description , Batch_Id , Project_Id , Update_Count , Updated_By )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Batch_Status_Is_Deleted ON CapsPay.Pa_Batch (  Batch_Status ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Description , Batch_Id , Batch_Type , Due_Date , Invoice_Office_Id , Office_Id , Project_Id , Update_Count , Updated_By , Work_Start_Date )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Project_Id_Is_Deleted ON CapsPay.Pa_Batch (  Project_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Description , Batch_Id , Batch_Status , Batch_Type , Check_Memo , Check_Pay_Period_Override , Client_Prod_Job_Num_Id , Created_On , Default_Work_Zone , Due_Date , French_Hours_Day_1 , French_Hours_Day_2 , French_Hours_Day_3 , French_Hours_Day_4 , French_Hours_Day_5 , French_Hours_Day_6 , French_Hours_Day_7 , Invoice_Id , Invoice_Office_Id , Is_Allow_Premium_Ot , Is_Allow_Walking_Meals , Is_Cfwt_Exempt , Is_Default_On_Prod , Is_Etc_Batch , Is_Ignore_Premium_Ot , Is_Ignore_Producers_Week , Is_Internal_Use , Is_Reviewed , Is_Suppress_Reg_Pay , Is_Travel_At_Ot_Prem_Rate , Is_Use_French_Hours , Is_Waive_Mp , Location_Id , Office_Id , Pay_Date , Project_Location_Id , Project_Special_Rule_Id , Signatory_Account , Signatory_Number , Update_Count , Updated_By , Updated_On , Work_Start_Date )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Project_Location_Id ON CapsPay.Pa_Batch (  Project_Location_Id ASC  )   INCLUDE ( Batch_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted_Batch_Status ON CapsPay.Pa_Batch (  Is_Deleted ASC  , Batch_Status ASC  )   INCLUDE ( Batch_Id , Batch_Type , Invoice_Id , Project_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Batch_Type_Is_Deleted ON CapsPay.Pa_Batch (  Batch_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Project_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Expense (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Expense_Amount , Expense_Definition_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted ON CapsPay.Tc_Expense (  Is_Deleted ASC  )   INCLUDE ( Expense_Amount , Expense_Definition_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Is_Deleted ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Is_Deleted_Effective_Date ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  , Effective_Date ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Effective_Date_Is_Deleted ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Effective_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Cap_Annual , Cap_Annual_Per_Client , Cap_Daily , Cap_Episode , Cap_Project , Expiry_Date , Fr_Fringe_Line_Detail_Id , Max_Units , Max_Units_Daily , Min_Units , Multiplier_Code , Pr_Vendor_Id , Rounding_Code , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Group_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (  Cost_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Cost_Code_Id , Cost_Group_Detail_Id , Description , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Code_Id ON CapsPay.Cc_Cost_Group_Detail (  Cost_Code_Id ASC  )   INCLUDE ( Cat_Type_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Group_Id_Cost_Code_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (  Cost_Group_Id ASC  , Cost_Code_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Other_Pay (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Other_Pay_Total_Gross )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Tk_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header_Tk (  Timecard_Header_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Severity ON CapsPay.Pr_Invoice_Messages (  Is_Deleted ASC  , Invoice_Group_Id ASC  , Severity ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Is_Deleted_Severity ON CapsPay.Pr_Invoice_Messages (  Is_Deleted ASC  , Severity ASC  )   INCLUDE ( Invoice_Group_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Type_Is_Deleted ON CapsPay.Tc_Timecard_Type (  Is_Deleted ASC  )   INCLUDE ( Timecard_Type )    
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Fr_Fringe_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Id ,  G_Date , Union_Local_Id )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_day_is_deleted ON CapsPay.Tc_Timecard_Day (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Contract_Id , G_Date , G_Grid_Index , G_Guarantee_Hours , G_Work_Day_Num , Hourly_Ot_Rate , Hourly_Pay_Rate , Location_Id , Occupation_Id , Project_Location_Id , Timecard_Day_Id , Timecard_Header_Id , Union_Local_Id , Work_End_Date , Work_Start_Date , Work_Status )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Is_Deleted_Union_Local_Id ON CapsPay.Tc_Timecard_Day (  Is_Deleted ASC  , Union_Local_Id ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Contract_Id ,  G_Grid_Index , G_Guarantee_Hours , G_Work_Day_Num , Hourly_Ot_Rate , Hourly_Pay_Rate , Location_Id , Occupation_Id , Project_Location_Id , Timecard_Day_Id , Work_Status )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Is_Negative_Adjustment ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Negative_Adjustment ASC  )   INCLUDE ( Timecard_Header_Adjustment_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Eor_Id_Cat_Type_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (  Cost_Group_Id ASC  , Eor_Id ASC  , Cat_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Overhead_Id , Overhead_Type_Id , Tk1_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (  Cost_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Eor_Id , Overhead_Type_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Billing_Is_Deleted ON CapsPay.Pa_Batch_Billing (  Is_Deleted ASC  )   INCLUDE ( Amount , Batch_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Billing_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Billing (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Invoice_Id_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Invoice_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Is_Deleted ASC  )   INCLUDE ( Invoice_Id )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_is_deleted ON CapsPay.Tc_Timecard_Gross (  is_deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , g_calc_pay_rate , g_gross , g_hours , hourly_scale_rate , is_expense , is_taxable , pay_type , pay_type_id , tc_timecard_day_hnw_payout_id , timecard_day_id , timecard_gross_id , timecard_header_id )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Gross (  timecard_header_id ASC  , is_deleted ASC  )   INCLUDE ( g_calc_pay_rate , g_gross , g_hours , is_expense , is_holidayable , is_taxable , is_vacationable , pay_type_code , tc_fringe_payout_id , timecard_day_id , timecard_gross_id )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_day_id_is_deleted ON CapsPay.Tc_Timecard_Gross (  timecard_day_id ASC  , is_deleted ASC  )   INCLUDE ( tc_timecard_day_hnw_payout_id )    
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Is_Deleted ON CapsPay.Rp_Report_Param (  Is_Deleted ASC  )   INCLUDE ( Param_Id , Report_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Report_Id_Is_Deleted ON CapsPay.Rp_Report_Param (  Report_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Default_Sql , Display_Order , Is_Ignore_If_Empty , Param_Id , Param_Prompt , Source_Sql )    
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Param_Id_Is_Deleted ON CapsPay.Rp_Report_Param (  Param_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Report_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Report_Id ON CapsPay.Rp_Report_Param (  Report_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_Eor_Id_Is_Active_Is_Deleted ON CapsPay.Pr_Vendor (  Eor_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , Am_Vendor_No , City , Country , Pr_Vendor_Id , State , Update_Count , Updated_By , Updated_On , Vendor_Name , Zip )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Deduction_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Contract_Deduction_Id , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Is_One_Time_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Union_Contract_Deduction_Id ASC  , Is_One_Time_Deduction ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Union_Contract_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Eor_Employee_Deduction_Id ASC  , Union_Contract_Deduction_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Client_Prod_Job_Num_Id , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Split , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Eor_Employee_Deduction_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Client_Prod_Job_Num_Id , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Split , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Contract_Deduction_Id , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Is_Deleted_Union_Contract_Deduction_Id ON CapsPay.Tc_Timecard_Deduction (  Is_Deleted ASC  , Union_Contract_Deduction_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Is_Deleted ASC  )   INCLUDE ( Deduction_Type_Id , Eor_Employee_Deduction_Id , Is_One_Time_Deduction , Timecard_Deduction_Id , Timecard_Header_Id , Union_Contract_Deduction_Id , Update_Count )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fringe_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Fringe (  Timecard_Header_Id DESC  , Is_Deleted DESC  )   INCLUDE ( Amount )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fringe_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Fringe (  Is_Deleted ASC  )   INCLUDE ( Timecard_Billing_Fringe_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Is_Deleted ON CapsPay.Ps_Deduction (  Is_Deleted ASC  )   INCLUDE ( Amount , Eor_Employee_Minor_Trust_Fund_Id , Pay_Sheet_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted ON CapsPay.Ps_Deduction (  Pay_Sheet_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Eor_Employee_Minor_Trust_Fund_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Garnishment_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Garnishment (  Eor_Employee_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Ot_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Defaults_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Defaults (  Batch_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Tax (  Timecard_Header_Id DESC  , Is_Deleted DESC  )   INCLUDE ( Amount )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_billing_tax_is_deleted ON CapsPay.Tc_Timecard_Billing_Tax (  Is_Deleted ASC  )   INCLUDE ( Amount , Timecard_Billing_Tax_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_is_deleted ON CapsPay.tc_timecard_gross_old2 (  is_deleted ASC  )   INCLUDE ( g_calc_pay_rate , g_gross , g_hours , hourly_scale_rate , is_expense , is_taxable , pay_type , tc_timecard_day_hnw_payout_id , timecard_day_id , timecard_gross_id , timecard_header_id )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_header_id_is_deleted ON CapsPay.tc_timecard_gross_old2 (  timecard_header_id ASC  , is_deleted ASC  )   INCLUDE ( g_calc_pay_rate , g_gross , g_hours , is_expense , is_holidayable , is_taxable , is_vacationable , pay_type_code , tc_fringe_payout_id , timecard_day_id , timecard_gross_id )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_day_id_is_deleted ON CapsPay.tc_timecard_gross_old2 (  timecard_day_id ASC  , is_deleted ASC  )   INCLUDE ( tc_timecard_day_hnw_payout_id )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Batch_Id ON CapsPay.Tc_Timecard_Msgs (  Batch_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Msgs (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Compute_Msg , process_type , severity , Updated_By )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Batch_Id_Is_Deleted ON CapsPay.Tc_Timecard_Msgs (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Compute_Msg , process_type , severity , Timecard_Header_Id , Updated_By )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Is_Deleted_process_type ON CapsPay.Tc_Timecard_Msgs (  Is_Deleted ASC  , process_type ASC  )   INCLUDE ( Batch_Id , Compute_Msg , severity , Timecard_Header_Id , Updated_By )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Is_Deleted_Pay_Year_Month ON CapsPay.Ps_Eor_Tax (  Is_Deleted ASC  , Pay_Year_Month ASC  )   INCLUDE ( Amount , Amount_Calculated_On , State , Tax_Type_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted_Pay_Year_Month ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Pay_Year_Month ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Is_Employee_Tax , Orig_Pay_Year_Month , State , Tax_Type_Id , Taxable_Amount )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Is_Deleted ON CapsPay.Ps_Eor_Tax (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Orig_Pay_Year_Month , State , Tax_Type_Id , Taxable_Amount )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Timecard_Header_Id DESC  , Is_Deleted DESC  )   INCLUDE ( Amount )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_billing_workers_comp_is_deleted ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Is_Deleted ASC  )   INCLUDE ( Amount , Timecard_Billing_Workers_Comp_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Client_Id_Is_Deleted ON CapsPay.Cl_Project (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Type_Id , Proj_Name , Tracking_Key_Set_Id , Update_Count , Updated_By )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Proj_Name ON CapsPay.Cl_Project (  Proj_Name ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Is_Deleted ON CapsPay.Cl_Project (  Is_Deleted ASC  )   INCLUDE ( Client_Id , Contract_Type_Id , Job_Number , Proj_Name , Project_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Fee_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Fee (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Fee_Id , Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Created_On , Fee_Type_Id , Is_Default , Is_Flat_Fee_For_Batch , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Rate , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fee_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Fee (  Timecard_Header_Id DESC  , Is_Deleted DESC  )   INCLUDE ( Amount )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_billing_fee_is_deleted ON CapsPay.Tc_Timecard_Billing_Fee (  Is_Deleted ASC  )   INCLUDE ( Amount , Timecard_Billing_Fee_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  Eor_Employee_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction (  Timecard_Header_Id DESC  , Is_Deleted DESC  )   INCLUDE ( Amount )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction (  Is_Deleted ASC  )   INCLUDE ( Timecard_Billing_Deduction_Id , Timecard_Header_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Consec_Day_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Consec_Day_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Benefit_Grp_Project_Id_Is_Deleted ON CapsPay.Cl_Project_Benefit_Grp (  Project_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Is_Sep_Expense_Is_Deleted_Payment_Status ON CapsPay.Ps_Payment (  Is_Sep_Expense ASC  , Is_Deleted ASC  , Payment_Status ASC  )   INCLUDE ( Amount , Pay_Sheet_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Pay_Sheet_Id ON CapsPay.Ps_Payment (  Pay_Sheet_Id ASC  )   INCLUDE ( Acct_Type , Amount , Bank_Acct , Bank_Id , Bank_Name , Bank_Route , Check_Number , Cleared_Datetime , Created_On , Is_Deleted , Is_Sep_Expense , Limit_Amount , Memo_Line , Payment_Number , Payment_Status , Payment_Type , Ps_Payment_Id , Ps_Payment_Reissue_From_Id , Ps_Payment_Void_From_Id , Update_Count , Updated_By , Updated_On )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Pay_Sheet_Id_Check_Number ON CapsPay.Ps_Payment (  Is_Deleted ASC  )   INCLUDE ( Check_Number , Pay_Sheet_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Payment_Type_Is_Deleted_Amount ON CapsPay.Ps_Payment (  Payment_Type ASC  , Is_Deleted ASC  , Amount ASC  )   INCLUDE ( Acct_Type , Bank_Acct , Bank_Route , Pay_Sheet_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Is_Deleted ON CapsPay.Ps_Payment (  Is_Deleted ASC  )   INCLUDE ( Amount , Bank_Id , Check_Number , Cleared_Datetime , Pay_Sheet_Id , Payment_Status , Payment_Type , Ps_Payment_Id , Ps_Payment_Reissue_From_Id , Ps_Payment_Void_From_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Ps_Payment_Void_From_Id_Is_Deleted ON CapsPay.Ps_Payment (  Ps_Payment_Void_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id , Payment_Status )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Check_Number_Is_Deleted ON CapsPay.Ps_Payment (  Check_Number ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id , Ps_Payment_Reissue_From_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Payment_Is_Deleted ON CapsPay.Eo_Eor_Employee_Payment (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id , Is_Paperless_Check_Stub )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Payment_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Payment (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Is_Paperless_Check_Stub )    
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Is_Deleted ON CapsPay.Sys_Security_User (  Is_Deleted ASC  )   INCLUDE ( Security_User_Id , User_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Updated_By ON CapsPay.Sys_Security_User (  Updated_By ASC  )   INCLUDE ( User_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Project_Id_Is_Deleted ON CapsPay.Sys_Security_User (  Project_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_User_Id ON CapsPay.Sys_Security_User (  User_Id ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Is_Client_Coordinator_Is_Deleted ON CapsPay.Sys_Security_User (  Is_Client_Coordinator ASC  , Is_Deleted ASC  )   INCLUDE ( First_Name , Last_Name , Security_User_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Billing_Pool_Id , Client_Id , Client_Name , Client_Parent_Id , Is_Wage_Base_Per_Client )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Active_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Client_Type_Id , Disk_Format_Id , Ignore_Premium_Ot , Is_Sick_Time_Accrual , Report_Group_Id , Tracking_Key_Set_Id , User_Id_Prefix )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted ON CapsPay.Cl_Client (  Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Active ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Active ASC  )   INCLUDE ( Client_Parent_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Am_Customer_Num ON CapsPay.Cl_Client (  Am_Customer_Num ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Deleted_Client_Billing_Pool_Id ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Deleted ASC  , Client_Billing_Pool_Id ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Tracking_Key_Set_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Client_Billing_Pool_Id_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Client_Billing_Pool_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Tracking_Key_Set_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted_Client_Type_Id ON CapsPay.Cl_Client (  Is_Deleted ASC  , Client_Type_Id ASC  )   INCLUDE ( Client_Name )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_Is_Deleted ON CapsPay.Cl_Project_Location (  Is_Deleted ASC  )   INCLUDE ( Geocode , Location_Id , Project_Id , Project_Location_Id , State , Update_Count , Zip )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_Project_Id_Is_Deleted ON CapsPay.Cl_Project_Location (  Project_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Geocode , Location_Id , Project_Location_Id , State , Update_Count , Zip )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Hg_Scale_Rate (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Distant_Hourly_Scale_Ot_Rate , Distant_Scale_Prod_Fee , Distant_Scale_Rate , Effective_Date , Hourly_Scale_Ot_Rate , Hourly_Scale_Rate , Rate_Units , Scale_Prod_Fee , Scale_Prod_Fee_Units , Scale_Rate , Work_Zone )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted_Effective_Date ON CapsPay.Hg_Scale_Rate (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  , Effective_Date ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Is_Deleted_Effective_Date ON CapsPay.Hg_Scale_Rate (  Is_Deleted ASC  , Effective_Date ASC  )   INCLUDE ( Schedule_Occupation_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Hire_Location_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Hire_Location (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Hire_Location_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_Fed (  Is_Deleted ASC  )   INCLUDE ( Additional_Wh , Eor_Employee_Id , Filing_Status , Num_Allowances , Res_State , Sui_State )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_Fed (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Additional_Wh , Filing_Status , Num_Allowances , Res_State , Sui_State )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Effective_Date ON CapsPay.Eo_Eor_Employee_W4_Fed (  Effective_Date ASC  )   INCLUDE ( Eor_Employee_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Location_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Is_Deleted ASC  )   INCLUDE ( Contract_Id , Location_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Location_Id_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Location_Id ASC  , Contract_Id ASC  , Is_Deleted ASC  )     
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Location_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Location_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Employer_Is_Local_Is_Deleted ON CapsPay.Pr_Tax_Type (  Is_Employer ASC  , Is_Local ASC  , Is_Deleted ASC  )   INCLUDE ( Description , State , Tax_Type , Tax_Type_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Employer_Is_Fed_Is_Deleted_Overhead_Type ON CapsPay.Pr_Tax_Type (  Is_Employer ASC  , Is_Fed ASC  , Is_Deleted ASC  , Overhead_Type ASC  )   INCLUDE ( Tax_Type , Tax_Type_Id )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_State ON CapsPay.Pr_Tax_Type (  State ASC  )   INCLUDE ( Created_On , Description , Exp_Gl_Acct , Is_Deleted , Is_Employer , Is_Exclude_Billing , Is_Exclude_Eor , Is_Fed , Is_Local , Is_Rate_Available , Is_State , Is_Symmetry , Lia_Gl_Acct , Mastertax_Code , Overhead_Type , Overhead_Type_Cc , Overhead_Type_Uf , Rev_Gl_Acct , Sort_Order , Symmetry_Id , Tax_Type , Tax_Type_Id , Update_Count , Updated_By , Updated_On , Wage_Base_Type )    
GO