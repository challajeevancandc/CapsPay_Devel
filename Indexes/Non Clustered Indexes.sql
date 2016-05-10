CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_Corp_Name ON CapsPay.Eo_Eor_Loan_Out_Corp (  Corp_Name ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , City , Country , Eor_Id , Eor_Loan_Out_Corp_Id , Fed_Id , Is_Active , Is_Deleted , State , Update_Count , Updated_By , Updated_On , Zip )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_Fed_Id_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp (  Fed_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Loan_Out_Corp_Id , Fed_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_State ON CapsPay.Eo_Eor_Loan_Out_Corp (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Loan_Out_Corp_Id , Pay_Frequency , Status )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Is_Deleted_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Is_Deleted ASC  , Eor_Employee_Master_Id ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Loan_Out_Corp_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Id , Pay_Frequency )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Is_Deleted_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Is_Deleted ASC  , Eor_Employee_Master_Id ASC  )   INCLUDE ( Eor_Employee_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Eor_Employee_Master_Id ASC  )   INCLUDE ( Agent_Commission , Agent_Id , Check_Memo , Created_On , Employee_Type_Id , Eor_Employee_Id , Eor_Hire_Date , Eor_Id , Eor_Loan_Out_Corp_Id , Is_Deleted , Is_Direct_Deposit , Is_Expense_On_Sep_Check , Is_Pay_To_Agent , Pay_Frequency , Term_Date , Update_Count , Updated_By , Updated_On , Warning_Message )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id_Status_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Loan_Out_Corp_Id ASC  , Status ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Status_Is_Deleted_Eor_Employee_Id ON CapsPay.Eo_Eor_Employee (  Status ASC  , Is_Deleted ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Eor_Loan_Out_Corp_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id ON CapsPay.Eo_Eor_Employee (  Eor_Loan_Out_Corp_Id ASC  )   INCLUDE ( Agent_Commission , Agent_Id , Check_Memo , Created_On , Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Hire_Date , Eor_Id , Is_Deleted , Is_Direct_Deposit , Is_Expense_On_Sep_Check , Is_Pay_To_Agent , Pay_Frequency , Status , Term_Date , Update_Count , Updated_By , Updated_On , Warning_Message )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Eor_Loan_Out_Corp_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Eor_Loan_Out_Corp_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Status )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Employee_Type_Id_status_Is_Deleted_Eor_Employee_Id ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Employee_Type_Id ASC  , Status ASC  , Is_Deleted ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Eor_Employee_Master_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Is_Direct_Deposit_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Is_Direct_Deposit ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_ps_pay_sheet_invoice_group_id_is_deleted ON CapsPay.Ps_Pay_Sheet (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Address_Res_Id , Eor_Employee_Id , Eor_Employee_W4_Fed_Id , Is_Pay_To_Agent , Net_Amount , Pay_Date , Ssn , State_W4_Effective_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_ps_pay_sheet_is_deleted ON CapsPay.Ps_Pay_Sheet (  Is_Deleted ASC  )   INCLUDE ( Check_Number , Eor_Employee_Id , Invoice_Group_Id , Pay_Date , Pay_Frequency , Pay_Sheet_Id , Pay_Year_Month )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Eor_Employee_Id_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Pay_Date , Pay_Sheet_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Ssn_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Ssn ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Invoice_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Check_Number_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Check_Number ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Invoice_Group_Id_Eor_Employee_Id ON CapsPay.Ps_Pay_Sheet (  Invoice_Group_Id ASC  , Eor_Employee_Id ASC  )   INCLUDE ( First_Name , Last_Name , Ssn )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Pay_Sheet_Reprint_Id_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Pay_Sheet_Reprint_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Pay_Date_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Pay_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Pay_Sheet_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_ps_pay_sheet_invoice_group_id_employee_type_id_is_deleted ON CapsPay.Ps_Pay_Sheet (  Invoice_Group_Id ASC  , Employee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id , Pay_Sheet_Reprint_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Is_Deleted ON CapsPay.Cf_Wc_State_Old (  Is_Deleted ASC  )   INCLUDE ( Effective_Date , Rate , State , Wc_Code_Id , Wc_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Wc_Code_Id ON CapsPay.Cf_Wc_State_Old (  Wc_Code_Id ASC  )   INCLUDE ( Wc_State_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Is_Employee_Workers_Comp ON CapsPay.Cf_Wc_State_Old (  Is_Employee_Workers_Comp ASC  )   INCLUDE ( Effective_Date , State , Wc_Code_Id , Wc_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Is_Employee_Workers_Comp_Effective_Date ON CapsPay.Cf_Wc_State_Old (  Is_Employee_Workers_Comp ASC  , Effective_Date ASC  )   INCLUDE ( State , Wc_Code_Id , Wc_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Wc_Group_Id_Is_Employee_Workers_Comp_Effective_Date ON CapsPay.Cf_Wc_State_Old (  Wc_Group_Id ASC  , Is_Employee_Workers_Comp ASC  , Effective_Date ASC  )   INCLUDE ( State , Wc_Code_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Table_Is_Deleted ON CapsPay.Su_Text (  Parent_Table ASC  , Is_Deleted ASC  )   INCLUDE ( Parent_Key )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Table_Parent_Key_Is_Deleted ON CapsPay.Su_Text (  Parent_Table ASC  , Parent_Key ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Key_Is_Deleted ON CapsPay.Su_Text (  Parent_Key ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Batch_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Occupation_Id , Project_Employee_Id , Timecard_Header_Id , Timecard_Type_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_pay_sheet_id_is_deleted ON CapsPay.Tc_Timecard_Header (  Pay_Sheet_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Contract_Id , Rate_Units , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Union_Local_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_is_deleted ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  )   INCLUDE ( Batch_Id , Client_Prod_Job_Num_Id , Eor_Employee_Id , Hire_Location_Id , Is_Cfwt_Exempt , Is_No_Pension , Location_Id , Occupation_Id , Pay_Sheet_Id , Project_Employee_Id , Project_Location_Id , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Employee_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Project_Employee_Id ASC  )   INCLUDE ( Batch_Id , Occupation_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Employee_Id ON CapsPay.Tc_Timecard_Header (  Project_Employee_Id ASC  )   INCLUDE ( Batch_Id , Pay_Sheet_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Voucher_Number )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Hourly_Pay_Rate , Is_Cfwt_Exempt , Is_Flagged , Is_Sick_Time_Accrual , Location_Id , Pay_Rate , Prev_Timecard_Type_Id , Project_Employee_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Update_Count , Updated_By , Updated_On , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Timecard_Type_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Prev_Timecard_Type_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Timecard_Header_Adjusted_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id , Client_Prod_Job_Num_Id , Contract_Id , Eor_Employee_Id , Location_Id , Occupation_Id , Pay_Sheet_Id , Project_Employee_Id , Timecard_Header_Id , Union_Local_Id , Voucher_Number )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Batch_Id , Pay_Sheet_Id , Project_Location_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id_Pay_Sheet_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Eor_Employee_Id ASC  , Pay_Sheet_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Temp_Id ON CapsPay.Tc_Timecard_Header (  Temp_Id ASC  )   INCLUDE ( Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Location_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Project_Location_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Batch_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Batch_Id ASC  )   INCLUDE ( Is_Calc_Error , Is_Flagged )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Min_Call_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Min_Call_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Client_Id_Is_Deleted ON CapsPay.Em_Employee (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Employee_Num , Email , Employee_Id , Eor_Employee_Id , First_Name , Is_Corp_Ind , Last_Name , Ssn , Suta_State , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Is_Deleted_Eor_Employee_Id ON CapsPay.Em_Employee (  Is_Deleted ASC  , Eor_Employee_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Eor_Employee_Id ON CapsPay.Em_Employee (  Eor_Employee_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Ssn_Is_Deleted ON CapsPay.Em_Employee (  Ssn ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Is_Deleted_Updated_By ON CapsPay.Em_Employee (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( Am_Employee_Num , Client_Id , Email , Employee_Id , Eor_Employee_Id , First_Name , Is_Corp_Ind , Last_Name , Ssn , Suta_State , Update_Count , Updated_On , Wcomp_Type_Code )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Client_Id_Last_Name_Ssn_Am_Employee_Num_Is_Deleted ON CapsPay.Em_Employee (  Client_Id ASC  , Last_Name ASC  , Ssn ASC  , Am_Employee_Num ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Billing_Contact_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Billing_Contact (  Client_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Billing_Contact_State ON CapsPay.Cl_Client_Billing_Contact (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Billing_Contact_Addr_Type_Is_Deleted ON CapsPay.Cl_Client_Billing_Contact (  Addr_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Production_Company )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Is_Deleted_Internal_Param_Name ON CapsPay.Eo_Eor_Employee_W4_State (  Is_Deleted ASC  , Internal_Param_Name ASC  )   INCLUDE ( Eor_Employee_Id , Value )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Eor_Employee_Id_Is_Deleted_Internal_Param_Name ON CapsPay.Eo_Eor_Employee_W4_State (  Eor_Employee_Id ASC  , Is_Deleted ASC  , Internal_Param_Name ASC  )   INCLUDE ( Value )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Effective_Date_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_State (  Effective_Date ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_State (  Is_Deleted ASC  )   INCLUDE ( Effective_Date , Eor_Employee_Id , State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_State ON CapsPay.Eo_Eor_Employee_W4_State (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Is_Deleted ASC  )   INCLUDE ( Holiday_Def_Id , Union_Local_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Union_Local_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Union_Local_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Holiday_Def_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Contract_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Contract_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Contract_Id_Union_Local_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Contract_Id ASC  , Union_Local_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Security_User_Id_Is_User_Viewable_Remove_Datetime ON CapsPay.Rp_Report_Audit (  Security_User_Id ASC  , Is_User_Viewable ASC  , Remove_Datetime ASC  )   INCLUDE ( Batch_Id , Build_Elap_Time , Created_On , Eor_Id , File_Ext , File_Name , Invoice_Group_Id , Is_Crystal , Is_Error , Is_Pdf_Only , Project_Id , Report_Audit_Id , Report_Complete_Datetime , Report_Group_Id , Report_Id , Report_Name_Id , Report_Params , Report_Submit_Type , Viewed_Count , Viewed_Datetime , Viewer_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Batch_Id_Is_Error ON CapsPay.Rp_Report_Audit (  Batch_Id ASC  , Is_Error ASC  )   INCLUDE ( File_Name , Report_Audit_Id , Report_Complete_Datetime , Report_Name_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Invoice_Group_Id_Is_User_Viewable_Remove_Datetime ON CapsPay.Rp_Report_Audit (  Invoice_Group_Id ASC  , Is_User_Viewable ASC  , Remove_Datetime ASC  )   INCLUDE ( Report_Audit_Id , Viewer_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Remove_Datetime ON CapsPay.Rp_Report_Audit (  Remove_Datetime ASC  )   INCLUDE ( Batch_Id , Build_Elap_Time , Created_On , Eor_Id , File_Ext , File_Name , Invoice_Group_Id , Is_Crystal , Is_Error , Is_Pdf_Only , Is_User_Viewable , Project_Id , Report_Audit_Id , Report_Complete_Datetime , Report_Group_Id , Report_Id , Report_Name_Id , Report_Params , Report_Submit_Type , Security_User_Id , Viewed_Count , Viewed_Datetime , Viewer_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Is_Deleted ON CapsPay.Em_Project_Employee (  Is_Deleted ASC  )   INCLUDE ( Contract_Id , Employee_Id , Hire_Location_Id , Project_Employee_Id , Schedule_Id , Union_Contract_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Employee_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Project_Employee_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Project_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Project_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Is_Deleted_Updated_By ON CapsPay.Em_Project_Employee (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( Accrual_Paid_Unworked_Hol , Card_Number , Contract_Id , Department_Id , Employee_Id , Hire_Location_Id , Is_Active , Is_Allow_Pay_Below_Scale , Is_On_Producer_Week , Is_Overtime_Exempt , Is_Pay_Expense_Sep_Check , Is_Restrict_To_8_Per_Day , Project_Employee_Id , Project_Id , Schedule_Id , Union_Contract_Id , Update_Count , Updated_On , Wcomp_Type_Code )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id_Union_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Contract_Id ASC  , Union_Contract_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Union_Contract_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id ON CapsPay.Em_Project_Employee (  Contract_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Updated_By ON CapsPay.Em_Project_Employee (  Updated_By ASC  )   INCLUDE ( Accrual_Paid_Unworked_Hol , Card_Number , Contract_Id , Department_Id , Employee_Id , Hire_Location_Id , Is_Active , Is_Allow_Pay_Below_Scale , Is_Deleted , Is_On_Producer_Week , Is_Overtime_Exempt , Is_Pay_Expense_Sep_Check , Is_Restrict_To_8_Per_Day , Project_Employee_Id , Project_Id , Schedule_Id , Union_Contract_Id , Update_Count , Updated_On , Wcomp_Type_Code )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Union_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Union_Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Id , Project_Employee_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Checks_Printed ON CapsPay.Pr_Invoice_Group (  Is_Checks_Printed ASC  )   INCLUDE ( Invoice_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Client_Id_Is_Finalized_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Client_Id ASC  , Is_Finalized ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Id , Pay_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Deleted ASC  )   INCLUDE ( Client_Id , Due_Date , Eor_Id , Finalized_Date , Invoice_Group_Id , Invoice_Office_Id , Is_Check_Numbers_Assigned , Is_Check_Reissue , Is_Checks_Printed , Is_Executive_Pay , Is_Finalized , Is_On_Hold , Is_Sent_To_Accounting , Office_Id , Pay_Date , Project_Id , Status , Update_Count , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Sent_To_Accounting ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Office_Id , Office_Id , Pay_Date , Status , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Deleted_Is_Sent_To_Accounting ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Deleted ASC  , Is_Sent_To_Accounting ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Office_Id , Is_Checks_Printed , Is_On_Hold , Office_Id , Pay_Date , Status , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Sent_To_Accounting ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Eor_Id_Is_Finalized_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Eor_Id ASC  , Is_Finalized ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Pay_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Client_Id_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Client_Id ASC  , Is_Sent_To_Accounting ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_pr_invoice_group_is_finalized_is_deleted ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Deleted ASC  )   INCLUDE ( Finalized_Date , Invoice_Group_Id , Project_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Eor_Id_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Invoice_Group_Id , Is_Checks_Printed , Is_Sent_To_Accounting , Office_Id , Pay_Date , Project_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Created_On ON CapsPay.Pr_Invoice_Group (  Created_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp_State (  Eor_Loan_Out_Corp_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_State_State ON CapsPay.Eo_Eor_Loan_Out_Corp_State (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ax_Work_Comp_Mapping_Ax_Work_Comp_Def_Id_Is_Deleted ON CapsPay.Ax_Work_Comp_Mapping (  Ax_Work_Comp_Def_Id ASC  , Is_Deleted ASC  )   INCLUDE ( State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ax_Work_Comp_Mapping_Ax_Work_Comp_Def_Id_State_Is_Deleted ON CapsPay.Ax_Work_Comp_Mapping (  Ax_Work_Comp_Def_Id ASC  , State ASC  , Is_Deleted ASC  )   INCLUDE ( Wc_Code_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ax_Work_Comp_Mapping_Is_Deleted ON CapsPay.Ax_Work_Comp_Mapping (  Is_Deleted ASC  )   INCLUDE ( Ax_Work_Comp_Def_Id , State , Wc_Code_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ax_Work_Comp_Mapping_State_Is_Deleted ON CapsPay.Ax_Work_Comp_Mapping (  State ASC  , Is_Deleted ASC  )   INCLUDE ( Ax_Work_Comp_Def_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Is_Deleted ON CapsPay.Em_Occupation (  Is_Deleted ASC  )   INCLUDE ( Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Project_Employee_Id , Rate_Units , Schedule_Occupation_Id , Update_Count , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Project_Employee_Id_Is_Deleted ON CapsPay.Em_Occupation (  Project_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Rate_Units , Schedule_Occupation_Id , Update_Count , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Em_Occupation (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Occupation_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Updated_On ON CapsPay.Em_Occupation (  Updated_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Effective_Date_Is_Deleted ON CapsPay.Em_Occupation (  Effective_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Distant_Guarantee_Days , Distant_Guarantee_Hours , Distant_Hourly_Ot_Rate , Distant_Hourly_Pay_Rate , Distant_Ot_Premium_Based_On , Distant_Pay_Rate , Distant_Prod_Fee , Distant_Prod_Fee_Cap , Distant_Tk1_Default , Distant_Tk10_Default , Distant_Tk2_Default , Distant_Tk3_Default , Distant_Tk4_Default , Distant_Tk5_Default , Distant_Tk6_Default , Distant_Tk7_Default , Distant_Tk8_Default , Distant_Tk9_Default , Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Prod_Fee , Prod_Fee_Cap , Prod_Fee_Units , Project_Employee_Id , Rate_Units , Schedule_Occupation_Id , Tk1_Default , Tk10_Default , Tk2_Default , Tk3_Default , Tk4_Default , Tk5_Default , Tk6_Default , Tk7_Default , Tk8_Default , Tk9_Default , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Schedule_Occupation_Id ON CapsPay.Em_Occupation (  Schedule_Occupation_Id ASC  )   INCLUDE ( Distant_Guarantee_Days , Distant_Guarantee_Hours , Distant_Hourly_Ot_Rate , Distant_Hourly_Pay_Rate , Distant_Ot_Premium_Based_On , Distant_Pay_Rate , Distant_Prod_Fee , Distant_Prod_Fee_Cap , Distant_Tk1_Default , Distant_Tk10_Default , Distant_Tk2_Default , Distant_Tk3_Default , Distant_Tk4_Default , Distant_Tk5_Default , Distant_Tk6_Default , Distant_Tk7_Default , Distant_Tk8_Default , Distant_Tk9_Default , Effective_Date , Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Deleted , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Prod_Fee , Prod_Fee_Cap , Prod_Fee_Units , Project_Employee_Id , Rate_Units , Tk1_Default , Tk10_Default , Tk2_Default , Tk3_Default , Tk4_Default , Tk5_Default , Tk6_Default , Tk7_Default , Tk8_Default , Tk9_Default , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Union_Contract_Id_Is_Deleted ON CapsPay.Hg_Schedule (  Union_Contract_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Timecard_Type_Id ON CapsPay.Hg_Schedule (  Timecard_Type_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Schedule_Code ON CapsPay.Hg_Schedule (  Schedule_Code ASC  )   INCLUDE ( Schedule_Id , Union_Contract_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Is_Deleted ON CapsPay.Hg_Schedule (  Is_Deleted ASC  )   INCLUDE ( Timecard_Type_Id , Union_Contract_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Last_Name_First_Name ON CapsPay.Eo_Eor_Employee_Master (  Last_Name ASC  , First_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , Phone1 , Phone2 , SSN )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_SSN ON CapsPay.Eo_Eor_Employee_Master (  SSN ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Is_Deleted ON CapsPay.Eo_Eor_Employee_Master (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Master_Id , SSN )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Last_Name ON CapsPay.Eo_Eor_Employee_Master (  Last_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , First_Name , Phone1 , Phone2 , SSN )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_First_Name ON CapsPay.Eo_Eor_Employee_Master (  First_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , Last_Name , Phone1 , Phone2 , SSN )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Security_User_Id_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Security_User_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Security_Role_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Security_User_Id_Security_Role_Id_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Security_User_Id ASC  , Security_Role_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Security_User_Role_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Is_Deleted ASC  )   INCLUDE ( Security_Role_Id , Security_User_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Contract (  Client_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Is_Deleted ON CapsPay.Cl_Client_Contract (  Is_Deleted ASC  )   INCLUDE ( Client_Contract_Id , Client_Id , Contract_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Contract_Id_Is_Deleted ON CapsPay.Cl_Client_Contract (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Multiplier_Detail_Ot_Rule_Detail_Id ON CapsPay.Hg_Ot_Rule_Multiplier_Detail (  Ot_Rule_Detail_Id ASC  )   INCLUDE ( Ot_Rule_Multiplier_Detail_Id , Ot_Rule_Multiplier_Id , Rule_Hours , Rule_Multiplier )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_Eor_Employee_Id_Addr_Type ON CapsPay.Eo_Eor_Employee_Address (  Eor_Employee_Id ASC  , Addr_Type ASC  )   INCLUDE ( Effective_Date , Is_Deleted , Is_Latest , State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_Addr_Type_Is_Deleted_Is_Latest_Effective_Date ON CapsPay.Eo_Eor_Employee_Address (  Addr_Type ASC  , Is_Deleted ASC  , Is_Latest ASC  , Effective_Date ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , City , Eor_Employee_Id , State , Zip )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_State ON CapsPay.Eo_Eor_Employee_Address (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Aa_Bank_Check_Num_Audit_Invoice_Group_Id_Is_Deleted ON CapsPay.Aa_Bank_Check_Num_Audit (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Bank_Id , From_Check_Num , To_Check_Num )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Client_Rehire_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Client_Rehire (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Id_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Fringe (  Fr_Fringe_Line_Id ASC  , Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Fringe_Amount )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Is_Deleted ON CapsPay.Tc_Fringe (  Is_Deleted ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Fringe_Amount , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Fringe (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Fringe_Amount )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Fr_Fringe_Line_Id_Is_Deleted ON CapsPay.Tc_Fringe (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Fringe_Amount , Timecard_Day_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Timecard_Day_Id_Is_Deleted_Fringe_Amount ON CapsPay.Tc_Fringe (  Timecard_Day_Id ASC  , Is_Deleted ASC  , Fringe_Amount ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Tc_Fringe_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Is_Deleted_Fringe_Amount ON CapsPay.Tc_Fringe (  Is_Deleted ASC  , Fringe_Amount ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Tc_Fringe_Id , Timecard_Day_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount ON CapsPay.Tc_Fringe (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Fringe_Amount ASC  )   INCLUDE ( Calc_By , Fr_Fringe_Line_Id , Fringe_Effective_Date , Fringe_Quantity , Fringe_Rate , Multiplier_Code , Schedule_Occupation_Id , Tc_Fringe_Id , Timecard_Day_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Invoice_Id_Is_Deleted ON CapsPay.Pr_Invoice (  Invoice_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Num )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Invoice_Group_Id_Is_Deleted ON CapsPay.Pr_Invoice (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Is_Deleted ON CapsPay.Pr_Invoice (  Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Id , Invoice_Num )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Invoice_Num ON CapsPay.Pr_Invoice (  Invoice_Num ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Created_On ON CapsPay.Pr_Invoice (  Created_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Client_Id_Fee_Type_Id_Is_Deleted ON CapsPay.Cl_Client_Fee (  Client_Id ASC  , Fee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Is_Default , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Rate )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Is_Deleted ON CapsPay.Cl_Client_Fee (  Is_Deleted ASC  )   INCLUDE ( Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Cap_Ytd_Limit_Amt , Client_Id , Fee_Type_Id , Is_Default , Min_Amt , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Not_Before_Client_Payroll_Weeks , Not_Before_Client_Total_Gross , Rate )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Fee (  Client_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Fee_Type_Id_Is_Deleted ON CapsPay.Cl_Client_Fee (  Fee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Rate )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id ON CapsPay.Cc_Cost_Code (  Eor_Id ASC  )   INCLUDE ( Acct_Type , Cost_Code_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Is_Deleted ON CapsPay.Cc_Cost_Code (  Is_Deleted ASC  )   INCLUDE ( Acct_Type , Cost_Code_Id , Eor_Id , Tk1_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Updated_On ON CapsPay.Cc_Cost_Code (  Updated_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id_Acct_Type_Is_Deleted ON CapsPay.Cc_Cost_Code (  Eor_Id ASC  , Acct_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Code_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id_Is_Deleted ON CapsPay.Cc_Cost_Code (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Code_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Schedule_Id_Is_Active_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (  Schedule_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Description , Occ_Code )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Is_Active_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (  Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Occ_Code , Schedule_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_hg_schedule_occupation_is_deleted ON CapsPay.Hg_Schedule_Occupation (  Is_Deleted ASC  )   INCLUDE ( Occ_Code , Schedule_Occupation_Id , Wcomp_Type_Code )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Wcomp_Type_Code_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (  Wcomp_Type_Code ASC  , Is_Deleted ASC  )   INCLUDE ( Schedule_Occupation_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Invoice_Group_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Is_Active_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Deduction_Type_Id , Effective_Date , Eor_Employee_Deduction_Id , Eor_Employee_Id , Invoice_Group_Id , Pay_Cycle , Union_Local_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Is_Deleted ASC  )   INCLUDE ( Calc_By , Cap_Check_Amt , Cap_Lifetime_Amt , Cap_Ytd_Amt , Client_Id , Deduction_Type_Id , Description , Effective_Date , Eor_Employee_Deduction_Id , Eor_Employee_Id , Invoice_Group_Id , Pay_Cycle , Pr_Vendor_Id , Union_Local_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Deduction_Type_Id , Description , Effective_Date , Invoice_Group_Id , Pay_Cycle , Union_Local_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Deduction_Type_Id_Is_Active_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Deduction_Type_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id , Invoice_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Calc_By_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Calc_By ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Deduction_Type_Id , Description , Effective_Date , Eor_Employee_Id , Invoice_Group_Id , Pay_Cycle , Union_Local_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted ON CapsPay.Pa_Batch (  Is_Deleted ASC  )   INCLUDE ( Batch_Id , Created_On , Due_Date , Invoice_Id , Pay_Date , Project_Id , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Invoice_Id_Is_Deleted ON CapsPay.Pa_Batch (  Invoice_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Batch_Status , Batch_Type , Project_Id , Work_Start_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Location_Id_Batch_Type_Work_Start_Date_Is_Internal_Use_Is_Deleted_Batch_Status ON CapsPay.Pa_Batch (  Location_Id ASC  , Batch_Type ASC  , Work_Start_Date ASC  , Is_Internal_Use ASC  , Is_Deleted ASC  , Batch_Status ASC  )   INCLUDE ( Batch_Description , Batch_Id , Project_Id , Update_Count , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Batch_Status_Is_Deleted ON CapsPay.Pa_Batch (  Batch_Status ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Description , Batch_Id , Batch_Type , Due_Date , Invoice_Office_Id , Office_Id , Project_Id , Update_Count , Updated_By , Work_Start_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Project_Id_Is_Deleted ON CapsPay.Pa_Batch (  Project_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Description , Batch_Id , Batch_Status , Batch_Type , Check_Memo , Check_Pay_Period_Override , Client_Prod_Job_Num_Id , Created_On , Default_Work_Zone , Due_Date , French_Hours_Day_1 , French_Hours_Day_2 , French_Hours_Day_3 , French_Hours_Day_4 , French_Hours_Day_5 , French_Hours_Day_6 , French_Hours_Day_7 , Invoice_Id , Invoice_Office_Id , Is_Allow_Premium_Ot , Is_Allow_Walking_Meals , Is_Cfwt_Exempt , Is_Default_On_Prod , Is_Etc_Batch , Is_Ignore_Premium_Ot , Is_Ignore_Producers_Week , Is_Internal_Use , Is_Reviewed , Is_Suppress_Reg_Pay , Is_Travel_At_Ot_Prem_Rate , Is_Use_French_Hours , Is_Waive_Mp , Location_Id , Office_Id , Pay_Date , Project_Location_Id , Project_Special_Rule_Id , Signatory_Account , Signatory_Number , Update_Count , Updated_By , Updated_On , Work_Start_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Project_Location_Id ON CapsPay.Pa_Batch (  Project_Location_Id ASC  )   INCLUDE ( Batch_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted_Batch_Status ON CapsPay.Pa_Batch (  Is_Deleted ASC  , Batch_Status ASC  )   INCLUDE ( Batch_Id , Batch_Type , Invoice_Id , Project_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Batch_Type_Is_Deleted ON CapsPay.Pa_Batch (  Batch_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Project_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted_Batch_Type ON CapsPay.Pa_Batch (  Is_Deleted ASC  , Batch_Type ASC  )   INCLUDE ( Batch_Id , Project_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Expense (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Expense_Amount , Expense_Date , Expense_Definition_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted ON CapsPay.Tc_Expense (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Expense_Amount , Expense_Date , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Timecard_Expense_Id , Timecard_Header_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Expense_Date_Is_Deleted ON CapsPay.Tc_Expense (  Expense_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Expense_Amount , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Timecard_Expense_Id , Timecard_Header_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_Expense_Date ON CapsPay.Tc_Expense (  Is_Deleted ASC  , Expense_Date ASC  )   INCLUDE ( Expense_Amount , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Location_Id , Timecard_Expense_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_is_misc_is_taxable ON CapsPay.Tc_Expense (  Is_Deleted ASC  , is_misc ASC  , is_taxable ASC  )   INCLUDE ( Expense_Amount , Expense_Definition_Id , sort_order , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Is_Deleted ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Is_Deleted_Effective_Date ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  , Effective_Date ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Effective_Date_Is_Deleted ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Effective_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Cap_Annual , Cap_Annual_Per_Client , Cap_Daily , Cap_Episode , Cap_Project , Expiry_Date , Fr_Fringe_Line_Detail_Id , Max_Units , Max_Units_Daily , Min_Units , Multiplier_Code , Pr_Vendor_Id , Rounding_Code , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Group_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (  Cost_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Cost_Code_Id , Cost_Group_Detail_Id , Description , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Code_Id ON CapsPay.Cc_Cost_Group_Detail (  Cost_Code_Id ASC  )   INCLUDE ( Cat_Type_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Group_Id_Cost_Code_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (  Cost_Group_Id ASC  , Cost_Code_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (  Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Cost_Code_Id , Cost_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Other_Pay (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Other_Pay_Total_Gross )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted_Other_Pay_Date ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  , Other_Pay_Date ASC  )   INCLUDE ( Other_Pay_Definition_Id , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Timecard_Header_Id , Timecard_Other_Pay_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Other_Pay_Definition_Id_Is_Deleted ON CapsPay.Tc_Other_Pay (  Other_Pay_Definition_Id ASC  , Is_Deleted ASC  )   INCLUDE ( exp_mask , exp_mask_corp , is_commissionable , is_compable , is_expense , is_feesable , is_fringeable , is_holiday , is_misc , is_multiple , is_supplemental_pay , is_taxable , is_usage , is_vacation , Other_Pay_Date , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Pay_Type_Id , rev_mask , rev_mask_corp , scale , sort_order , Timecard_Header_Id , Timecard_Other_Pay_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  )   INCLUDE ( is_holiday , is_taxable , is_vacation , Other_Pay_Total_Gross , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted_is_misc_is_taxable ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  , is_misc ASC  , is_taxable ASC  )   INCLUDE ( Other_Pay_Definition_Id , Other_Pay_Total_Gross , sort_order , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Message_Type_Is_Deleted ON CapsPay.Pr_Invoice_Messages (  Message_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Severity ON CapsPay.Pr_Invoice_Messages (  Is_Deleted ASC  , Invoice_Group_Id ASC  , Severity ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Is_Deleted_Severity ON CapsPay.Pr_Invoice_Messages (  Is_Deleted ASC  , Severity ASC  )   INCLUDE ( Invoice_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Message_Is_Deleted_Invoice_Group_Id ON CapsPay.Pr_Invoice_Messages (  Message ASC  , Is_Deleted ASC  , Invoice_Group_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Message_Type ON CapsPay.Pr_Invoice_Messages (  Is_Deleted ASC  , Invoice_Group_Id ASC  , Message_Type ASC  )   INCLUDE ( Message , Severity )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Invoice_Group_Id ON CapsPay.Pr_Invoice_Messages (  Invoice_Group_Id ASC  )   INCLUDE ( Invoice_Id , Invoice_Messages_Id , Is_Deleted , Message , Message_Type , Severity )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Fr_Fringe_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Rule_Assignment_Fr_Fringe_Rule_Id_Is_Deleted ON CapsPay.Fr_Fringe_Rule_Assignment (  Fr_Fringe_Rule_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Rule_Assignment_Is_Deleted_Project_Special_Rule_Id_Budget_Type_Id_Project_Category_Id ON CapsPay.Fr_Fringe_Rule_Assignment (  Is_Deleted ASC  , Project_Special_Rule_Id ASC  , Budget_Type_Id ASC  , Project_Category_Id ASC  )   INCLUDE ( Contract_Id , Day_Number , Day_Of_Week , Day_Type , Fr_Fringe_Rule_Id , Is_Prod , Schedule_Id , Schedule_Occupation_Id , Union_Contract_Id , Work_Status_Desc , Work_Zone )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Date , Hourly_Ot_Rate , Hourly_Pay_Rate , Location_Id , Occupation_Id , Pay_Rate , Project_Location_Id , Schedule_Occupation_Id , Timecard_Day_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( G_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Is_Deleted_Union_Local_Id ON CapsPay.Tc_Timecard_Day (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Grid_Index , G_Guarantee_Hours , G_Work_Day_Num , Hourly_Ot_Rate , Hourly_Pay_Rate , Location_Id , Occupation_Id , Project_Location_Id , Timecard_Day_Id , Work_Status )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Am_Tran_State ON CapsPay.Pa_Batch_Am_Tran (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Eor_Id_Cat_Type_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (  Cost_Group_Id ASC  , Eor_Id ASC  , Cat_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Overhead_Id , Overhead_Type_Id , Tk1_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (  Cost_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Eor_Id , Overhead_Type_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Updated_On ON CapsPay.Cc_Cost_Group_Overhead (  Updated_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Billing_Is_Deleted ON CapsPay.Pa_Batch_Billing (  Is_Deleted ASC  )   INCLUDE ( Amount , Batch_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Billing_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Billing (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Invoice_Id_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Invoice_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id , Invoice_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted_Pay_Date ON CapsPay.Pr_Invoice_Sheet (  Eor_Employee_Id ASC  , Is_Deleted ASC  , Pay_Date ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Id , Invoice_Sheet_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Project_Employee_Id_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Project_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Report_Id_Is_Deleted ON CapsPay.Rp_Report_Param (  Report_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Default_Sql , Display_Order , Is_Ignore_If_Empty , Param_Id , Param_Prompt , Source_Sql )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Is_Deleted ON CapsPay.Rp_Report_Param (  Is_Deleted ASC  )   INCLUDE ( Param_Id , Report_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Param_Id_Is_Deleted ON CapsPay.Rp_Report_Param (  Param_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Report_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_Eor_Id_Is_Active_Is_Deleted ON CapsPay.Pr_Vendor (  Eor_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , Am_Vendor_No , City , Country , Pr_Vendor_Id , State , Update_Count , Updated_By , Updated_On , Vendor_Name , Zip )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_State ON CapsPay.Pr_Vendor (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_Updated_On ON CapsPay.Pr_Vendor (  Updated_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_Created_On ON CapsPay.Pr_Vendor (  Created_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Deduction_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Contract_Deduction_Id , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Is_One_Time_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Union_Contract_Deduction_Id ASC  , Is_One_Time_Deduction ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Union_Contract_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Eor_Employee_Deduction_Id ASC  , Union_Contract_Deduction_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Client_Prod_Job_Num_Id , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Split , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Eor_Employee_Deduction_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Client_Prod_Job_Num_Id , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Split , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Contract_Deduction_Id , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Is_Deleted_Union_Contract_Deduction_Id ON CapsPay.Tc_Timecard_Deduction (  Is_Deleted ASC  , Union_Contract_Deduction_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_deduction_is_deleted ON CapsPay.Tc_Timecard_Deduction (  Is_Deleted ASC  )   INCLUDE ( Amount , Batch_Deduction_Id , Deduction_Type_Id , Eor_Employee_Deduction_Id , Is_One_Time_Deduction , Timecard_Deduction_Id , Timecard_Header_Id , Union_Contract_Deduction_Id , Update_Count )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Batch_Deduction_Id_Is_Deleted_Update_Count ON CapsPay.Tc_Timecard_Deduction (  Batch_Deduction_Id ASC  , Is_Deleted ASC  , Update_Count ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Deduction_Date , Deduction_Type_Id , Pr_Vendor_Id , Timecard_Deduction_Id , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_deduction_is_not_taken_is_deleted ON CapsPay.Tc_Timecard_Deduction (  Is_Not_Taken ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Deduction_Type_Id , Is_Zero_Net , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Updated_On ON CapsPay.Tc_Timecard_Deduction (  Updated_On ASC  )   INCLUDE ( Timecard_Deduction_Id , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Created_On ON CapsPay.Tc_Timecard_Deduction (  Created_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_ps_deduction_is_deleted ON CapsPay.Ps_Deduction (  Is_Deleted ASC  )   INCLUDE ( Amount , Deduction_Date , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Pay_Sheet_Id , Pay_Sheet_Void_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted ON CapsPay.Ps_Deduction (  Pay_Sheet_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Deduction_Date , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Pay_Sheet_Void_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Eor_Employee_Garnishment_Id_Eor_Employee_Minor_Trust_Fund_Id_Is_Deleted ON CapsPay.Ps_Deduction (  Eor_Employee_Garnishment_Id ASC  , Eor_Employee_Minor_Trust_Fund_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Is_Deleted ON CapsPay.Ps_Deduction (  Eor_Employee_Minor_Trust_Fund_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id ON CapsPay.Ps_Deduction (  Eor_Employee_Minor_Trust_Fund_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Garnishment_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Garnishment (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Garnishment_State ON CapsPay.Eo_Eor_Employee_Garnishment (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Ot_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Tk_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header_Tk (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Type_Is_Deleted ON CapsPay.Tc_Timecard_Type (  Is_Deleted ASC  )   INCLUDE ( Timecard_Type )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Defaults_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Defaults (  Batch_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fringe_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Fringe (  Is_Deleted ASC  )   INCLUDE ( Timecard_Billing_Fringe_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fringe_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Fringe (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Fr_Fringe_Line_Id ASC  , Schedule_Occupation_Id ASC  , Work_Date ASC  , Work_State ASC  , Is_Flat ASC  , Amount_Billed_On ASC  , Taxable_Amount ASC  , Tax_Rate ASC  , Calc_By ASC  , Amount ASC  , Country ASC  , State ASC  , Tk1_Val_Fringe ASC  , Tk_Work_State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Batch_Id ON CapsPay.Tc_Timecard_Msgs (  Batch_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Msgs (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Compute_Msg , Process_Type , Severity , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Batch_Id_Is_Deleted ON CapsPay.Tc_Timecard_Msgs (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Compute_Msg , Process_Type , Severity , Timecard_Header_Id , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Is_Deleted_process_type ON CapsPay.Tc_Timecard_Msgs (  Is_Deleted ASC  , Process_Type ASC  )   INCLUDE ( Batch_Id , Compute_Msg , Severity , Timecard_Header_Id , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Is_Deleted_Pay_Year_Month ON CapsPay.Ps_Eor_Tax (  Is_Deleted ASC  , Pay_Year_Month ASC  )   INCLUDE ( Amount , Amount_Calculated_On , State , Tax_Type_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted_Pay_Year_Month ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Pay_Year_Month ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Is_Employee_Tax , Orig_Pay_Year_Month , State , Tax_Type_Id , Taxable_Amount )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Is_Deleted ON CapsPay.Ps_Eor_Tax (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Orig_Pay_Year_Month , State , Tax_Type_Id , Taxable_Amount )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_State ON CapsPay.Ps_Eor_Tax (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_ps_eor_tax_is_employee_tax_is_deleted ON CapsPay.Ps_Eor_Tax (  Is_Employee_Tax ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Is_Supplemental_Pay , State , Tax_Type_Id , Timecard_Header_Id , Timecard_Header_Void_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Is_Employee_Tax_Is_Deleted_Timecard_Header_Void_Id ON CapsPay.Ps_Eor_Tax (  Is_Employee_Tax ASC  , Is_Deleted ASC  , Timecard_Header_Void_Id ASC  )   INCLUDE ( Amount , Tax_Type_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Country , Geocode , Is_Employee_Tax , Is_Supplemental_Pay , State , Tax_Type_Id , Taxable_Amount )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Tax_Rate_Is_Deleted_Tax_Type_Id ON CapsPay.Ps_Eor_Tax (  Tax_Rate ASC  , Is_Deleted ASC  , Tax_Type_Id ASC  )   INCLUDE ( Ps_Eor_Tax_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Employee_Tax_Is_Deleted ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Is_Employee_Tax ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Is_Supplemental_Pay , State , Tax_Type_Id , Timecard_Header_Void_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Tax_Rate_Is_Deleted_Tax_Type_Id ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Tax_Rate ASC  , Is_Deleted ASC  , Tax_Type_Id ASC  )   INCLUDE ( Ps_Eor_Tax_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Tax_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Tax (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Tax_Type_Id , Taxable_Amount , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Tax (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Is_Flat , Schedule_Occupation_Id , State , Tax_Rate , Tax_Type_Id , Taxable_Amount , Temp_Id , Timecard_Billing_Tax_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Work_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Tk1_Val_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Tax (  Timecard_Header_Id ASC  , Tk1_Val ASC  , Is_Deleted ASC  )   INCLUDE ( Description , Schedule_Occupation_Id , Tax_Type_Id , Timecard_Billing_Tax_Id , Work_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_I9_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_I9 (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_I9_Is_Deleted_Updated_By ON CapsPay.Eo_Eor_Employee_I9 (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( A_Document , A_Document_Num , A_Expiry_Date , A_Issuing_Authority , B_Document , B_Document_Num , B_Expiry_Date , B_Issuing_Authority , C_Document , C_Document_Num , C_Expiry_Date , C_Issuing_Authority , Created_On , Eor_Employee_I9_Id , Eor_Employee_Id , Update_Count , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Client_Id_Is_Deleted ON CapsPay.Cl_Project (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Type_Id , Proj_Name , Tracking_Key_Set_Id , Update_Count , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Proj_Name ON CapsPay.Cl_Project (  Proj_Name ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Is_Deleted ON CapsPay.Cl_Project (  Is_Deleted ASC  )   INCLUDE ( Client_Id , Contract_Type_Id , Cost_Group_Id , Job_Number , Proj_Name , Project_Id , Tracking_Key_Set_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Client_Id_Is_Deleted_Contract_Type_Id ON CapsPay.Cl_Project (  Client_Id ASC  , Is_Deleted ASC  , Contract_Type_Id ASC  )   INCLUDE ( Proj_Name , Project_Id , Update_Count , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Is_Active_Is_Deleted ON CapsPay.Cl_Project (  Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Proj_Name )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Fee_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Fee (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Fee_Id , Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Created_On , Fee_Type_Id , Is_Default , Is_Flat_Fee_For_Batch , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Rate , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Is_Flat , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Workers_Comp_Id , Timecard_Header_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Wc_State_Id , Work_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_billing_workers_comp_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Is_Flat , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Workers_Comp_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Wc_State_Id , Work_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted_Wc_Code_Id ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Is_Deleted ASC  , Wc_Code_Id ASC  )   INCLUDE ( Amount , Amount_Billed_On , Schedule_Occupation_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Work_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Work_Date_Is_Deleted_Wc_Code_Id ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Timecard_Header_Id ASC  , Work_Date ASC  , Is_Deleted ASC  , Wc_Code_Id ASC  )   INCLUDE ( Amount , Amount_Billed_On , Schedule_Occupation_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_State ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_Created_On ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  Created_On ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_Is_Deleted_Updated_By ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( Account_Number , Created_On , Effective_Date , Eor_Employee_Id , Eor_Employee_Minor_Trust_Fund_Id , Expiry_Date , Is_Active , Minimum_Contract , Pr_Vendor_Id , Pr_Vendor2_Id , State , Update_Count , Updated_On , Withhold_Percent )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Sick_Time_Accrual_Processed_History_Data_Eor_Employee_Id_Is_Eligible_Last_Run_Date ON CapsPay.Sick_Time_Accrual_Processed_History_Data (  Eor_Employee_Id ASC  , Is_Eligible ASC  , Last_Run_Date ASC  )   INCLUDE ( City , Client_Id , Processeed_History_Id , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fee_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Fee (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Fee_Type_Id , Fr_Fringe_Line_Id , Is_Flat , Line_Type , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Fee_Id , Timecard_Header_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Wc_State_Id , Work_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_billing_fee_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Billing_Fee (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Fee_Type_Id , Fr_Fringe_Line_Id , Is_Flat , Line_Type , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Fee_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Work_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fee_Timecard_Header_Id_Is_Deleted_Line_Type ON CapsPay.Tc_Timecard_Billing_Fee (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Line_Type ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Country , Description , Fee_Type_Id , Fr_Fringe_Line_Id , Is_Flat , Schedule_Occupation_Id , State , Taxable_Amount , Timecard_Billing_Fee_Id , Wc_Code_Id , Work_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Consec_Day_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Consec_Day_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Benefit_Grp_Project_Id_Is_Deleted ON CapsPay.Cl_Project_Benefit_Grp (  Project_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction (  Is_Deleted ASC  )   INCLUDE ( Amount , Client_Prod_Job_Num_Id , Deduction_Type_Id , Description , Schedule_Occupation_Id , Timecard_Billing_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Work_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_State ON CapsPay.Tc_Timecard_Billing_Deduction (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Is_Sep_Expense_Is_Deleted_Payment_Status ON CapsPay.Ps_Payment (  Is_Sep_Expense ASC  , Is_Deleted ASC  , Payment_Status ASC  )   INCLUDE ( Amount , Pay_Sheet_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Pay_Sheet_Id ON CapsPay.Ps_Payment (  Pay_Sheet_Id ASC  )   INCLUDE ( Acct_Type , Amount , Bank_Acct , Bank_Id , Bank_Name , Bank_Route , Check_Number , Cleared_Datetime , Created_On , Is_Deleted , Is_Sep_Expense , Limit_Amount , Memo_Line , Payment_Number , Payment_Status , Payment_Type , Ps_Payment_Id , Ps_Payment_Reissue_From_Id , Ps_Payment_Void_From_Id , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Pay_Sheet_Id_Check_Number ON CapsPay.Ps_Payment (  Is_Deleted ASC  )   INCLUDE ( Check_Number , Pay_Sheet_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Payment_Type_Is_Deleted_Amount ON CapsPay.Ps_Payment (  Payment_Type ASC  , Is_Deleted ASC  , Amount ASC  )   INCLUDE ( Acct_Type , Bank_Acct , Bank_Route , Pay_Sheet_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Is_Deleted ON CapsPay.Ps_Payment (  Is_Deleted ASC  )   INCLUDE ( Amount , Bank_Id , Check_Number , Cleared_Datetime , Pay_Sheet_Id , Payment_Status , Payment_Type , Ps_Payment_Id , Ps_Payment_Reissue_From_Id , Ps_Payment_Void_From_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Ps_Payment_Void_From_Id_Is_Deleted ON CapsPay.Ps_Payment (  Ps_Payment_Void_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id , Payment_Status )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Check_Number_Is_Deleted ON CapsPay.Ps_Payment (  Check_Number ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id , Ps_Payment_Reissue_From_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Created_On ON CapsPay.Ps_Payment (  Created_On ASC  )   INCLUDE ( Ps_Payment_Id , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Updated_On ON CapsPay.Ps_Payment (  Updated_On ASC  )   INCLUDE ( Ps_Payment_Id , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Reissue_From_Id_Is_Deleted ON CapsPay.Ps_Payment (  Ps_Payment_Reissue_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Ps_Payment_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Payment_Status_Is_Deleted ON CapsPay.Ps_Payment (  Payment_Status ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Ps_Payment_Void_From_Id_Payment_Type_Is_Deleted ON CapsPay.Ps_Payment (  Ps_Payment_Void_From_Id ASC  , Payment_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Check_Number , Pay_Sheet_Id , Payment_Status , Ps_Payment_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_Group_Id_State_Is_Deleted ON CapsPay.cf_wc_state (  Wc_Group_Id ASC  , State ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Is_Deleted ON CapsPay.cf_wc_state (  Is_Deleted ASC  )   INCLUDE ( Effective_Date , Rate , State , Wc_Code_Id , Wc_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_Group_Id_Is_Deleted ON CapsPay.cf_wc_state (  Wc_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Is_Based_On_Hours , Is_Employee_Workers_Comp , Is_Exclude_Corp , Limit , Rate , State , Wc_Code_Id , Wc_State_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_State_Id ON CapsPay.cf_wc_state (  Wc_State_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_cf_wc_state_wc_code_id ON CapsPay.cf_wc_state (  Wc_Code_Id ASC  )   INCLUDE ( Effective_Date , Is_Based_On_Hours , Is_Deleted , Is_Employee_Workers_Comp , Is_Exclude_Corp , Rate , State , sub_wc_code , Updated_On , Wc_Group_Id , Wc_State_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_Group_Id_Is_Employee_Workers_Comp_Effective_Date ON CapsPay.cf_wc_state (  Wc_Group_Id ASC  , Is_Employee_Workers_Comp ASC  , Effective_Date ASC  )   INCLUDE ( State , Wc_Code_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Is_Employee_Workers_Comp ON CapsPay.cf_wc_state (  Is_Employee_Workers_Comp ASC  )   INCLUDE ( Effective_Date , State , Wc_Code_Id , Wc_Group_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Payment_Is_Deleted ON CapsPay.Eo_Eor_Employee_Payment (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id , Is_Paperless_Check_Stub )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Payment_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Payment (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Is_Paperless_Check_Stub )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Payment_Is_Deleted_Is_Paperless_Check_Stub ON CapsPay.Eo_Eor_Employee_Payment (  Is_Deleted ASC  , Is_Paperless_Check_Stub ASC  )   INCLUDE ( Eor_Employee_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cf_Fee_Gl_Fee_Type_Id_Is_Deleted ON CapsPay.Cf_Fee_Gl (  Fee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Distribution , Glacct_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cf_Fee_Gl_Is_Deleted ON CapsPay.Cf_Fee_Gl (  Is_Deleted ASC  )   INCLUDE ( Distribution , Fee_Type_Id , Glacct_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_sys_security_user_is_deleted ON CapsPay.Sys_Security_User (  Is_Deleted ASC  )   INCLUDE ( Security_Question_1_Id , Security_Question_2_Id , Security_Question_3_Id , Security_User_Id , User_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Updated_By ON CapsPay.Sys_Security_User (  Updated_By ASC  )   INCLUDE ( User_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Project_Id_Is_Deleted ON CapsPay.Sys_Security_User (  Project_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_User_Id ON CapsPay.Sys_Security_User (  User_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Is_Client_Coordinator_Is_Deleted ON CapsPay.Sys_Security_User (  Is_Client_Coordinator ASC  , Is_Deleted ASC  )   INCLUDE ( First_Name , Last_Name , Security_User_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Is_Negative_Adjustment ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Negative_Adjustment ASC  )   INCLUDE ( Timecard_Header_Adjustment_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_adjustment_is_deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Deleted ASC  )   INCLUDE ( Adjustment_Type , Is_Negative_Adjustment , Is_Void_Check , Timecard_Header_Adjustment_Id , Void_Type )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Check_Stub_Detail , Client_Billing_Pool_Id , Client_Coordinator_Email , Client_Id , Client_Name , Client_Parent_Id , Client_Prod_Id , Client_R10_Id , Client_Type_Id , Cost_Group_Id , Created_On , Credit_Limit , Credit_Terms , Department_Id , Disk_Format_Id , External_Client_Id , External_Client_Id_Len , Fein_Number , Has_Outstanding_Balance , Home_Venue , Ignore_Premium_Ot , Is_Active , Is_Allow_Client_Use , Is_Allow_Employee_Punches , Is_Auto_Timecard_Refresh , Is_Calc_Taxes , Is_Egnyte , Is_Force_No_Fringe_Calc , Is_Force_Sui_On_Res , Is_Force_Wc_On_Res , Is_Hide_Gross_From_Project_User , Is_No_Bill_Futa_Cr , Is_No_Billing_Cutoffs , Is_Send_Check_To_Client , Is_Sick_Time_Accrual , Is_Unlock_Comm_Occ_Pay_Rates , Is_Use_Costcode_Mapping , Is_Wage_Base_Per_Client , Is_Waive_Mp , Max_Invoice_Amt , Producers_Week_Sow , Product_Line_Id , Project_Special_Rule_Id , Report_Group_Id , Start_Of_Producers_Week , Start_Of_Work_Period , Time_Card_Sow , Tracking_Key_Set_Id , Update_Count , Updated_By , Updated_On , User_Id_Prefix , Wc_Group_Id , Wcomp_Type_Code )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Active_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Client_Type_Id , Disk_Format_Id , Ignore_Premium_Ot , Is_Sick_Time_Accrual , Report_Group_Id , Tracking_Key_Set_Id , User_Id_Prefix )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted ON CapsPay.Cl_Client (  Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Active ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Active ASC  )   INCLUDE ( Client_Parent_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Am_Customer_Num ON CapsPay.Cl_Client (  Am_Customer_Num ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Deleted_Client_Billing_Pool_Id ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Deleted ASC  , Client_Billing_Pool_Id ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Tracking_Key_Set_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Client_Billing_Pool_Id_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Client_Billing_Pool_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Tracking_Key_Set_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted_Client_Type_Id ON CapsPay.Cl_Client (  Is_Deleted ASC  , Client_Type_Id ASC  )   INCLUDE ( Client_Name )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted_Cost_Group_Id ON CapsPay.Cl_Client (  Is_Deleted ASC  , Cost_Group_Id ASC  )   INCLUDE ( Client_Id , Client_Type_Id , Eor_Id , Tracking_Key_Set_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_Is_Deleted ON CapsPay.Cl_Project_Location (  Is_Deleted ASC  )   INCLUDE ( Geocode , Location_Id , Project_Id , Project_Location_Id , State , Update_Count , Zip )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_Project_Id_Is_Deleted ON CapsPay.Cl_Project_Location (  Project_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Geocode , Location_Id , Project_Location_Id , State , Update_Count , Zip )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_Location_Id_Is_Deleted ON CapsPay.Cl_Project_Location (  Location_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_State ON CapsPay.Cl_Project_Location (  State ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Hg_Scale_Rate (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Distant_Hourly_Scale_Ot_Rate , Distant_Scale_Prod_Fee , Distant_Scale_Rate , Effective_Date , Hourly_Scale_Ot_Rate , Hourly_Scale_Rate , Rate_Units , Scale_Prod_Fee , Scale_Prod_Fee_Units , Scale_Rate , Work_Zone )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted_Effective_Date ON CapsPay.Hg_Scale_Rate (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  , Effective_Date ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Is_Deleted_Effective_Date ON CapsPay.Hg_Scale_Rate (  Is_Deleted ASC  , Effective_Date ASC  )   INCLUDE ( Schedule_Occupation_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Hire_Location_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Hire_Location (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Hire_Location_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_is_deleted ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Pension_Hours , Hourly_Scale_Rate , Is_Expense , Is_Taxable , Occupation_Id , Pay_Rate , Pay_Type , Pay_Type_Id , Project_Employee_Id , Project_Location_Id , Rev_Mask , Schedule_Occupation_Id , Tc_Timecard_Day_Hnw_Payout_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Union_Local_Id , Work_End_Date , Work_Start_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Gross (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Id , Exp_Mask , G_Calc_Pay_Rate , G_Gross , G_Hours , Is_Expense , Is_Holidayable , Is_Taxable , Is_Vacationable , Pay_Type , Pay_Type_Code , Pay_Type_Id , Rev_Mask , Schedule_Occupation_Id , Tc_Fringe_Payout_Id , Timecard_Day_Id , Timecard_Gross_Id , Tk1_Val , Union_Local_Id , Work_End_Date , Work_Start_Date )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_day_id_is_deleted ON CapsPay.Tc_Timecard_Gross (  Timecard_Day_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Tc_Timecard_Day_Hnw_Payout_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  , Work_Start_Date ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Calc_Pay_Rate , G_Gross , G_Hours , Pay_Type , Pay_Type_Id , Schedule_Occupation_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted ON CapsPay.Tc_Timecard_Gross (  Is_Compable ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Mult , Geocode , Pay_Type , Project_Location_Id , Schedule_Occupation_Id , Timecard_Day_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Work_Start_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  , Pay_Type_Code ASC  , G_Gross ASC  )   INCLUDE ( Timecard_Day_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Occupation_Id ON CapsPay.Tc_Timecard_Gross (  Occupation_Id ASC  )   INCLUDE ( Actual_Work_Hours , Benefit_Hourly_Scale_Rate , Client_Prod_Job_Num_Id , Contract_Id , drop_backup_before_split , drop_oldidtracking_key , Exp_Mask , Exp_Mask_Corp , Expense_Location , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Is_Force , G_Mp1units , G_Mp2units , G_Mult , G_Pension_Hours , Geocode , Hourly_Ot_Rate , Hourly_Pay_Rate , Hourly_Scale_Rate , Is_Actual_Work , Is_Billable , Is_Commissionable , Is_Compable , Is_Deleted , Is_Expense , Is_Feesable , Is_From_Calc , Is_Hide_Rate , Is_Holidayable , Is_Misc , Is_Multiple , Is_On_Prod , Is_Other_Pay , Is_Override_Pay_Amount , Is_Override_Sick_Time_Hours , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Job_Gl , Pay_Rate , Pay_Type , Pay_Type_Code , Pay_Type_Id , Proj_Gl , Project_Employee_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sick_Time_Hours , Sort_Order , Tc_Fringe_Payout_Id , Tc_Timecard_Day_Hnw_Payout_Id , Temp_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Id , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Day_Num , Work_Dept , Work_Div , Work_End_Date , Work_Start_Date , Work_State , Work_Status , Work_Zone )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_Fed (  Is_Deleted ASC  )   INCLUDE ( Additional_Wh , Eor_Employee_Id , Filing_Status , Num_Allowances , Res_State , Sui_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_Fed (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Additional_Wh , Filing_Status , Num_Allowances , Res_State , Sui_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Effective_Date ON CapsPay.Eo_Eor_Employee_W4_Fed (  Effective_Date ASC  )   INCLUDE ( Eor_Employee_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Created_On ON CapsPay.Eo_Eor_Employee_W4_Fed (  Created_On ASC  )   INCLUDE ( Eor_Employee_W4_Fed_Id , Updated_By )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Location_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Is_Deleted ASC  )   INCLUDE ( Contract_Id , Location_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Location_Id_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Location_Id ASC  , Contract_Id ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Location_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Location_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Employer_Is_Local_Is_Deleted ON CapsPay.Pr_Tax_Type (  Is_Employer ASC  , Is_Local ASC  , Is_Deleted ASC  )   INCLUDE ( Description , State , Tax_Type , Tax_Type_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Employer_Is_Fed_Is_Deleted_Overhead_Type ON CapsPay.Pr_Tax_Type (  Is_Employer ASC  , Is_Fed ASC  , Is_Deleted ASC  , Overhead_Type ASC  )   INCLUDE ( Tax_Type , Tax_Type_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_State ON CapsPay.Pr_Tax_Type (  State ASC  )   INCLUDE ( Created_On , Description , Exp_Gl_Acct , Is_Deleted , Is_Employer , Is_Exclude_Billing , Is_Exclude_Eor , Is_Fed , Is_Local , Is_Rate_Available , Is_State , Is_Symmetry , Lia_Gl_Acct , Mastertax_Code , Overhead_Type , Overhead_Type_Cc , Overhead_Type_Uf , Rev_Gl_Acct , Sort_Order , Symmetry_Id , Tax_Type , Tax_Type_Id , Update_Count , Updated_By , Updated_On , Wage_Base_Type )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Tax_Type_Is_Deleted ON CapsPay.Pr_Tax_Type (  Tax_Type ASC  , Is_Deleted ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Deleted ON CapsPay.Pr_Tax_Type (  Is_Deleted ASC  )   INCLUDE ( Description , Sort_Order , Tax_Type_Id )  With Drop_Existing 
GO