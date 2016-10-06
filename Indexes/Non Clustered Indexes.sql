CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_Corp_Name ON CapsPay.Eo_Eor_Loan_Out_Corp (  Corp_Name ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , City , Country , Eor_Id , Eor_Loan_Out_Corp_Id , Fed_Id , Is_Active , Is_Deleted , State , Update_Count , Updated_By , Updated_On , Zip ) 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Loan_Out_Corp_Id , Fed_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_Fed_Id_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp (  Fed_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_State ON CapsPay.Eo_Eor_Loan_Out_Corp (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Created_On ON CapsPay.Eo_Eor_Employee (  Created_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Employee_Type_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Employee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Agent_Commission , Agent_Id , Check_Memo , Created_On , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Hire_Date , Eor_Id , Eor_Loan_Out_Corp_Id , Is_Direct_Deposit , Is_Expense_On_Sep_Check , Is_Pay_To_Agent , Pay_Frequency , Source , Status , Term_Date , Update_Count , Updated_By , Updated_On , Warning_Message)
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Eor_Employee_Master_Id ASC  )   INCLUDE ( Agent_Commission , Agent_Id , Check_Memo , Created_On , Employee_Type_Id , Eor_Employee_Id , Eor_Hire_Date , Eor_Id , Eor_Loan_Out_Corp_Id , Is_Deleted , Is_Direct_Deposit , Is_Expense_On_Sep_Check , Is_Pay_To_Agent , Pay_Frequency , Term_Date , Update_Count , Updated_By , Updated_On , Warning_Message )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Employee_Type_Id_status_Is_Deleted_Eor_Employee_Id ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Employee_Type_Id ASC  , Status ASC  , Is_Deleted ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Eor_Employee_Master_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Eor_Loan_Out_Corp_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Eor_Loan_Out_Corp_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Status )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Loan_Out_Corp_Id , Pay_Frequency , Status )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Id_Is_Deleted_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Eor_Id ASC  , Is_Deleted ASC  , Eor_Employee_Master_Id ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Eor_Loan_Out_Corp_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id ON CapsPay.Eo_Eor_Employee (  Eor_Loan_Out_Corp_Id ASC  )   INCLUDE ( Agent_Commission , Agent_Id , Check_Memo , Created_On , Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Hire_Date , Eor_Id , Is_Deleted , Is_Direct_Deposit , Is_Expense_On_Sep_Check , Is_Pay_To_Agent , Pay_Frequency , Status , Term_Date , Update_Count , Updated_By , Updated_On , Warning_Message )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id_Status_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Eor_Loan_Out_Corp_Id ASC  , Status ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Is_Deleted ASC  )   INCLUDE ( Agent_Id , Employee_Type_Id , Eor_Employee_Id , Eor_Employee_Master_Id , Eor_Id , Eor_Loan_Out_Corp_Id , Is_Pay_To_Agent , Pay_Frequency,Status, Eor_Hire_Date )
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Is_Deleted_Eor_Employee_Master_Id ON CapsPay.Eo_Eor_Employee (  Is_Deleted ASC  , Eor_Employee_Master_Id ASC  )   INCLUDE ( Eor_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Is_Direct_Deposit_Is_Deleted ON CapsPay.Eo_Eor_Employee (  Is_Direct_Deposit ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Status_Is_Deleted_Eor_Employee_Id ON CapsPay.Eo_Eor_Employee (  Status ASC  , Is_Deleted ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Eor_Loan_Out_Corp_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Check_Number_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Check_Number ASC  , Is_Deleted ASC  )  INCLUDE (Eor_Employee_Id, State_W4_Effective_Date)
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Eor_Employee_Id_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Net_Amount , Pay_Date , Pay_Period_Bw , Pay_Period_M , Pay_Period_Sa , Pay_Period_Sm , Pay_Period_W , Pay_Sheet_Id , Pay_Year , Pay_Year_Month )   
GO
CREATE NONCLUSTERED INDEX Ix_ps_pay_sheet_invoice_group_id_employee_type_id_is_deleted ON CapsPay.Ps_Pay_Sheet (  Invoice_Group_Id ASC  , Employee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id , Pay_Sheet_Reprint_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Invoice_Group_Id_Eor_Employee_Id ON CapsPay.Ps_Pay_Sheet (  Invoice_Group_Id ASC  , Eor_Employee_Id ASC  )   INCLUDE ( First_Name , Last_Name , Ssn )   
GO
CREATE NONCLUSTERED INDEX Ix_ps_pay_sheet_invoice_group_id_is_deleted ON CapsPay.Ps_Pay_Sheet (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Address_Res_Id , Eor_Employee_Id , Eor_Employee_W4_Fed_Id , Is_Pay_To_Agent , Net_Amount , Pay_Date , Pay_Period_Bw , Pay_Period_D , Pay_Period_M , Pay_Period_Q , Pay_Period_Sa , Pay_Period_Sm , Pay_Period_W , Pay_Year , Pay_Year_Month , Payee , Ssn , State_W4_Effective_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Is_Deleted ASC  )   INCLUDE ( Agent_Id , Check_Number , Employee_Type_Id , Eor_Employee_Address_Mail_Id , Eor_Employee_Address_Res_Id , Eor_Employee_Id , Eor_Employee_W4_Fed_Id , Eor_Loan_Out_Corp_Id , First_Name , Invoice_Group_Id , Is_Pay_To_Agent , Last_Name , Middle_Initial , Pay_Date , Pay_Frequency , Pay_Period_Bw , Pay_Period_D , Pay_Period_Q , Pay_Period_Sa , Pay_Period_Sm , Pay_Period_W , Pay_Sheet_Id , Pay_Year , Pay_Year_Month , Payee , Project_Employee_Id , Ssn,Pay_Sheet_Reprint_Id )
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Is_Deleted_Net_Amount ON CapsPay.Ps_Pay_Sheet (  Is_Deleted ASC  , Net_Amount ASC  )   INCLUDE ( Eor_Employee_Id , Invoice_Group_Id , Pay_Sheet_Id,Check_Number )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Pay_Date_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Pay_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Pay_Sheet_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Pay_Sheet_Reprint_Id_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Pay_Sheet_Reprint_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Payee_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Payee ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Ssn_Is_Deleted ON CapsPay.Ps_Pay_Sheet (  Ssn ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Type_Id , Eor_Employee_Id , Invoice_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Is_Deleted ON CapsPay.Cf_Wc_State (  Is_Deleted ASC  )   INCLUDE ( Effective_Date , Is_Based_On_Hours , Is_Employee_Workers_Comp , Is_Exclude_Corp , Limit , Rate , State , sub_wc_code , Wc_Code_Id , Wc_Group_Id , Wc_State_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Is_Deleted_Is_Employee_Workers_Comp ON CapsPay.Cf_Wc_State (  Is_Deleted ASC  , Is_Employee_Workers_Comp ASC  )   INCLUDE ( Effective_Date , Rate , State , Wc_Code_Id , Wc_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Is_Employee_Workers_Comp ON CapsPay.Cf_Wc_State (  Is_Employee_Workers_Comp ASC  )   INCLUDE ( Effective_Date , State , Wc_Code_Id , Wc_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Is_Employee_Workers_Comp_Effective_Date ON CapsPay.Cf_Wc_State (  Is_Employee_Workers_Comp ASC  , Effective_Date ASC  )   INCLUDE ( State , Wc_Code_Id , Wc_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_State_Wc_Code_Id ON CapsPay.Cf_Wc_State (  Wc_Code_Id ASC  )   INCLUDE ( Wc_State_Id )   
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_Group_Id_Is_Deleted ON CapsPay.Cf_Wc_State (  Wc_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Is_Based_On_Hours , Is_Employee_Workers_Comp , Is_Exclude_Corp , Limit , Rate , State , Wc_Code_Id , Wc_State_Id )   
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_Group_Id_Is_Employee_Workers_Comp_Effective_Date ON CapsPay.Cf_Wc_State (  Wc_Group_Id ASC  , Is_Employee_Workers_Comp ASC  , Effective_Date ASC  )   INCLUDE ( State , Wc_Code_Id )   
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_Group_Id_State_Is_Deleted ON CapsPay.Cf_Wc_State (  Wc_Group_Id ASC  , State ASC  , Is_Deleted ASC  )   INCLUDE ( Effective_Date , Is_Employee_Workers_Comp , Rate , sub_wc_code , Updated_On , Wc_Code_Id )   
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_State_Id ON CapsPay.Cf_Wc_State (  Wc_State_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Key_Is_Deleted ON CapsPay.Su_Text (  Parent_Key ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Table_Is_Deleted ON CapsPay.Su_Text (  Parent_Table ASC  , Is_Deleted ASC  )   INCLUDE ( Parent_Key )   
GO
CREATE NONCLUSTERED INDEX IX_Su_Text_Parent_Table_Parent_Key_Is_Deleted ON CapsPay.Su_Text (  Parent_Table ASC  , Parent_Key ASC  , Is_Deleted ASC  )   INCLUDE ( Comment )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Batch_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Contract_Id , Eor_Employee_Id , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Location_Id , Occupation_Id , Pay_Rate , Pay_Sheet_Id , Project_Employee_Id , Project_Location_Id , Rate_Units , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Union_Local_Id , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W,Total_Gross, Total_Expenses, Total_Otherpay, Estimated_Gross, Update_Count, Updated_By, Check_Memo, Prev_Timecard_Type_Id,Is_Flagged,Is_Calc_Error )
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Eor_Employee_Id ON CapsPay.Tc_Timecard_Header (  Eor_Employee_Id ASC  )   INCLUDE ( Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_is_deleted ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  )   INCLUDE ( Batch_Id , Client_Prod_Job_Num_Id , Eor_Employee_Id , Hire_Location_Id , Is_Cfwt_Exempt , Is_No_Pension , Location_Id , Occupation_Id , Pay_Sheet_Id , Project_Employee_Id , Project_Location_Id , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_is_deleted_eor_employee_id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id_Pay_Sheet_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Eor_Employee_Id ASC  , Pay_Sheet_Id ASC  , Start_Of_Week ASC  , Batch_Id ASC  , Project_Employee_Id ASC  , Timecard_Header_Adjusted_From_Id ASC  , Work_Period_D ASC  , Work_Period_W ASC  , Work_Period_Bw ASC  , Work_Period_Sm ASC  , Work_Period_M ASC  , Work_Period_Q ASC  , Work_Period_Sa ASC  , Work_Period_A ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Is_Calc_Error ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Is_Calc_Error ASC  )   INCLUDE ( Batch_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Prev_Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id , Client_Prod_Job_Num_Id , Contract_Id , Eor_Employee_Id , Location_Id , Occupation_Id , Pay_Sheet_Id , Project_Employee_Id , Timecard_Header_Id , Union_Local_Id , Voucher_Number )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Timecard_Type_Id ASC  , Prev_Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Hourly_Pay_Rate , Is_Cfwt_Exempt , Is_Flagged , Is_Sick_Time_Accrual , Location_Id , Pay_Rate , Prev_Timecard_Type_Id , Project_Employee_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Update_Count , Updated_By , Updated_On , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Pay_Sheet_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Pay_Sheet_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Contract_Id , Eor_Employee_Id , Is_Cfwt_Exempt , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Location_Id , Occupation_Id , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Gross , Union_Local_Id , Update_Count , Updated_By , Updated_On , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Prev_Timecard_Type_Id ASC  )   INCLUDE ( Timecard_Header_Id , Timecard_Type_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Employee_Id ON CapsPay.Tc_Timecard_Header (  Project_Employee_Id ASC  )   INCLUDE ( Batch_Id , Pay_Sheet_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Voucher_Number )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Employee_Id_Is_Deleted  ON Capspay.Tc_timecard_header ( is_deleted ASC, project_employee_id ASC )  Include ( Batch_id, Eor_employee_id, Occupation_id, Pay_sheet_id, Start_of_week, Work_period_a, Work_period_bw, Work_period_d, Work_period_m, Work_period_q, Work_period_sa, Work_period_sm,Work_period_w,Location_Id, Contract_Id, Voucher_Number, Union_Local_Id,Client_Prod_Job_Num_Id,Pay_Rate )
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Location_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Project_Location_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Temp_Id ON CapsPay.Tc_Timecard_Header (  Temp_Id ASC  )   INCLUDE ( Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_timecard_header_adjusted_from_id_is_deleted ON CapsPay.Tc_Timecard_Header (  Timecard_Header_Adjusted_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Eor_Employee_Id , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Deleted , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Updated_By ON CapsPay.Tc_Timecard_Header (  Updated_By ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Eor_Employee_Id , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Deleted , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Min_Call_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Min_Call_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE(Day_Type, Day_Number, Day_Of_Week, Union_Contract_Id, Schedule_Id, Schedule_Occupation_Id, Work_Zone, Is_Prod, Number_Of_Days_Worked, Min_Call_Hours, Rpv_Min_Call_Hours, Rpv_Min_Call_Mult, Project_Special_Rule_Id, Budget_Type_Id, Project_Category_Id) 
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Client_Id_Is_Deleted ON CapsPay.Em_Employee (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Employee_Num , Email , Employee_Id , Eor_Employee_Id , First_Name , Is_Corp_Ind , Last_Name , Ssn , Suta_State , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Client_Id_Last_Name_Ssn_Am_Employee_Num_Is_Deleted ON CapsPay.Em_Employee (  Client_Id ASC  , Last_Name ASC  , Ssn ASC  , Am_Employee_Num ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Eor_Employee_Id ON CapsPay.Em_Employee (  Eor_Employee_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Is_Deleted_Eor_Employee_Id ON CapsPay.Em_Employee (  Is_Deleted ASC  , Eor_Employee_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Is_Deleted_Is_Corp_Ind_Eor_Employee_Id ON CapsPay.Em_Employee (  Is_Deleted ASC  , Is_Corp_Ind ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Client_Id , Employee_Id , First_Name , Last_Name , Ssn )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Is_Deleted_Last_Name_First_Name ON CapsPay.Em_Employee (  Is_Deleted ASC  , Last_Name ASC  , First_Name ASC  )   INCLUDE ( Employee_Id , Eor_Employee_Id , Ssn )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Is_Deleted_Updated_By ON CapsPay.Em_Employee (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( Am_Employee_Num , Client_Id , Email , Employee_Id , Eor_Employee_Id , First_Name , Is_Corp_Ind , Last_Name , Ssn , Suta_State , Update_Count , Updated_On , Wcomp_Type_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Employee_Ssn_Is_Deleted ON CapsPay.Em_Employee (  Ssn ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Billing_Contact_Addr_Type_Is_Deleted ON CapsPay.Cl_Client_Billing_Contact (  Addr_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Production_Company,Addr_Line_1, Addr_Line_2, City, State, Zip ) 
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Billing_Contact_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Billing_Contact (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , City , Contact_First_Name , Contact_Last_Name , Country , Production_Company , State , Zip )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Billing_Contact_State ON CapsPay.Cl_Client_Billing_Contact (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Effective_Date_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_State (  Effective_Date ASC  , Is_Deleted ASC  , State ASC  , Internal_Param_Name ASC  , Value ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Eor_Employee_Id_Is_Deleted_Internal_Param_Name ON CapsPay.Eo_Eor_Employee_W4_State (  Eor_Employee_Id ASC  , Is_Deleted ASC  , Internal_Param_Name ASC  )   INCLUDE ( Effective_Date , State , Value )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_State (  Is_Deleted ASC  )   INCLUDE ( Effective_Date , Eor_Employee_Id , State )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_Is_Deleted_Internal_Param_Name ON CapsPay.Eo_Eor_Employee_W4_State (  Is_Deleted ASC  , Internal_Param_Name ASC  )   INCLUDE ( Effective_Date , Eor_Employee_Id , Value )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_State_State ON CapsPay.Eo_Eor_Employee_W4_State (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Contract_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Contract_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Contract_Id_Union_Local_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Contract_Id ASC  , Union_Local_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Holiday_Def_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Holiday_Def_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Id , Union_Holiday_Id , Union_Local_Id , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Is_Deleted ASC  )   INCLUDE ( Holiday_Def_Id , Union_Local_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ax_Union_Holiday_Union_Local_Id_Is_Deleted ON CapsPay.Ax_Union_Holiday (  Union_Local_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Holiday_Def_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Batch_Id_Is_Error ON CapsPay.Rp_Report_Audit (  Batch_Id ASC  , Is_Error ASC  )   INCLUDE ( File_Name , Report_Audit_Id , Report_Complete_Datetime , Report_Name_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Created_On ON CapsPay.Rp_Report_Audit (  Created_On ASC  )   INCLUDE ( Report_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_File_Ext_Remove_Datetime ON CapsPay.Rp_Report_Audit (  File_Ext ASC  , Remove_Datetime ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Invoice_Group_Id_Is_User_Viewable_Remove_Datetime ON CapsPay.Rp_Report_Audit (  Invoice_Group_Id ASC  , Is_User_Viewable ASC  , Remove_Datetime ASC  )   INCLUDE ( Report_Audit_Id , Viewer_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Remove_Datetime ON CapsPay.Rp_Report_Audit (  Remove_Datetime ASC  )   INCLUDE ( Batch_Id , Build_Elap_Time , Created_On , Eor_Id , File_Ext , File_Name , Invoice_Group_Id , Is_Crystal , Is_Error , Is_Pdf_Only , Is_User_Viewable , Project_Id , Report_Audit_Id , Report_Complete_Datetime , Report_Group_Id , Report_Id , Report_Name_Id , Report_Params , Report_Submit_Type , Security_User_Id , Viewed_Count , Viewed_Datetime , Viewer_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Remove_Datetime_File_Name ON CapsPay.Rp_Report_Audit (  Remove_Datetime ASC  , File_Name ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_Security_User_Id_Is_User_Viewable_Remove_Datetime ON CapsPay.Rp_Report_Audit (  Security_User_Id ASC  , Is_User_Viewable ASC  , Remove_Datetime ASC  )   INCLUDE ( Batch_Id , Build_Elap_Time , Created_On , Eor_Id , File_Ext , File_Name , Invoice_Group_Id , Is_Crystal , Is_Error , Is_Pdf_Only , Project_Id , Report_Audit_Id , Report_Complete_Datetime , Report_Group_Id , Report_Id , Report_Name_Id , Report_Params , Report_Submit_Type , Viewed_Count , Viewed_Datetime , Viewer_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id ON CapsPay.Em_Project_Employee (  Contract_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Union_Contract_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Contract_Id_Union_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Contract_Id ASC  , Union_Contract_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Employee_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Project_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Is_Deleted ON CapsPay.Em_Project_Employee (  Is_Deleted ASC  )   INCLUDE ( Contract_Id , Employee_Id , Hire_Location_Id , Project_Employee_Id , Schedule_Id , Union_Contract_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Is_Deleted_Updated_By ON CapsPay.Em_Project_Employee (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( Accrual_Paid_Unworked_Hol , Card_Number , Contract_Id , Department_Id , Employee_Id , Hire_Location_Id , Is_Active , Is_Allow_Pay_Below_Scale , Is_On_Producer_Week , Is_Overtime_Exempt , Is_Pay_Expense_Sep_Check , Is_Restrict_To_8_Per_Day , Project_Employee_Id , Project_Id , Schedule_Id , Union_Contract_Id , Update_Count , Updated_On , Wcomp_Type_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Project_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Project_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Project_Id_Union_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Project_Id ASC  , Union_Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Card_Number , Contract_Id , Department_Id , Employee_Id , Hire_Location_Id , Is_Active , Is_Allow_Pay_Below_Scale , Is_On_Producer_Week , Is_Overtime_Exempt , Is_Pay_Expense_Sep_Check , Is_Restrict_To_8_Per_Day , Project_Employee_Id , Schedule_Id , Update_Count , Updated_By , Updated_On , Wcomp_Type_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Union_Contract_Id_Is_Deleted ON CapsPay.Em_Project_Employee (  Union_Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Employee_Id , Project_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Project_Employee_Updated_By ON CapsPay.Em_Project_Employee (  Updated_By ASC  )   INCLUDE ( Accrual_Paid_Unworked_Hol , Card_Number , Contract_Id , Department_Id , Employee_Id , Hire_Location_Id , Is_Active , Is_Allow_Pay_Below_Scale , Is_Deleted , Is_On_Producer_Week , Is_Overtime_Exempt , Is_Pay_Expense_Sep_Check , Is_Restrict_To_8_Per_Day , Project_Employee_Id , Project_Id , Schedule_Id , Union_Contract_Id , Update_Count , Updated_On , Wcomp_Type_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Client_Id_Is_Finalized_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Client_Id ASC  , Is_Finalized ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Id , Is_Executive_Pay , Pay_Date , Project_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Client_Id_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Client_Id ASC  , Is_Sent_To_Accounting ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Created_On ON CapsPay.Pr_Invoice_Group (  Created_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Eor_Id_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Invoice_Group_Id , Invoice_Office_Id , Is_Checks_Printed , Is_Finalized , Is_Sent_To_Accounting , Office_Id , Pay_Date , Project_Id,Finalized_Date )
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Eor_Id_Is_Finalized_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Eor_Id ASC  , Is_Finalized ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Pay_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Eor_Id_Is_Finalized_Is_Sent_To_Accounting_Is_Deleted_Pay_Date ON CapsPay.Pr_Invoice_Group (  Eor_Id ASC  , Is_Finalized ASC  , Is_Sent_To_Accounting ASC  , Is_Deleted ASC  , Pay_Date ASC  )   INCLUDE ( Invoice_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Checks_Printed ON CapsPay.Pr_Invoice_Group (  Is_Checks_Printed ASC  )   INCLUDE ( Invoice_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Deleted ASC  )   INCLUDE ( Bank_Dd_Id , Bank_Id , Client_Id , Created_On , Due_Date , Eor_Id , Finalized_Date , Invoice_Group_Id , Invoice_Office_Id , Is_Adjusted_Pre_Close_W2 , Is_Check_Numbers_Assigned , Is_Check_Reissue , Is_Checks_Printed , Is_Dd_Created , Is_Error , Is_Executive_Pay , Is_Finalized , Is_Gtn_Ran , Is_On_Hold , Is_Prior_Year_W2 , Is_Sent_To_Accounting , Office_Id , Pay_Date , Project_Id , Status , Update_Count , Updated_By , Updated_On , Wc_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Error_Is_Sent_To_Accounting_Is_Deleted_Project_Id ON CapsPay.Pr_Invoice_Group (  Is_Error ASC  , Is_Sent_To_Accounting ASC  , Is_Deleted ASC  , Project_Id ASC  )   INCLUDE ( Bank_Dd_Id , Bank_Id , Client_Id , Created_On , Due_Date , Eor_Id , Finalized_Date , Invoice_Group_Id , Invoice_Office_Id , Is_Adjusted_Pre_Close_W2 , Is_Check_Numbers_Assigned , Is_Check_Reissue , Is_Checks_Printed , Is_Dd_Created , Is_Executive_Pay , Is_Finalized , Is_Gtn_Ran , Is_On_Hold , Is_Prior_Year_W2 , Office_Id , Pay_Date , Status , Update_Count , Updated_By , Updated_On , Wc_Group_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_pr_invoice_group_is_finalized_is_deleted ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Deleted ASC  )   INCLUDE ( Finalized_Date , Invoice_Group_Id , Project_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Deleted_Finalized_Date ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Deleted ASC  , Finalized_Date ASC  )   INCLUDE ( Invoice_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Deleted_Is_Sent_To_Accounting ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Deleted ASC  , Is_Sent_To_Accounting ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Office_Id , Is_Checks_Printed , Is_On_Hold , Office_Id , Pay_Date , Status , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Finalized ASC  , Is_Sent_To_Accounting ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Office_Id , Office_Id , Pay_Date , Status , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Is_Sent_To_Accounting ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Eor_Id_Is_Checks_Printed_Is_Deleted ON CapsPay.Pr_Invoice_Group (  Eor_Id ASC  , Is_Checks_Printed ASC  , Is_Deleted ASC  )   INCLUDE ( Bank_Id , Finalized_Date , Invoice_Group_Id , Is_Finalized , Is_Sent_To_Accounting , Office_Id , Pay_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp_State (  Eor_Loan_Out_Corp_Id ASC  , Is_Deleted ASC  )   INCLUDE ( State , Status )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Loan_Out_Corp_State_State ON CapsPay.Eo_Eor_Loan_Out_Corp_State (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ax_Work_Comp_Mapping_Ax_Work_Comp_Def_Id_Is_Deleted ON CapsPay.Ax_Work_Comp_Mapping (  Ax_Work_Comp_Def_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Wcomp_Code , State )   
GO
CREATE NONCLUSTERED INDEX IX_Ax_Work_Comp_Mapping_State_Is_Deleted ON CapsPay.Ax_Work_Comp_Mapping (  State ASC  , Is_Deleted ASC  )   INCLUDE ( Ax_Work_Comp_Def_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_First_Name ON CapsPay.Eo_Eor_Employee_Master (  First_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , Last_Name , Phone1 , Phone2 , SSN )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Is_Deleted ON CapsPay.Eo_Eor_Employee_Master (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Master_Id , First_Name , Last_Name , SSN,Middle_Initial,Home_Venue ) 
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Last_Name ON CapsPay.Eo_Eor_Employee_Master (  Last_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , First_Name , Phone1 , Phone2 , SSN )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Last_Name_First_Name ON CapsPay.Eo_Eor_Employee_Master (  Last_Name ASC  , First_Name ASC  )   INCLUDE ( Eor_Employee_Master_Id , Phone1 , Phone2 , SSN )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_SSN ON CapsPay.Eo_Eor_Employee_Master (  SSN ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Effective_Date_Is_Deleted ON CapsPay.Em_Occupation (  Effective_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Distant_Guarantee_Days , Distant_Guarantee_Hours , Distant_Hourly_Ot_Rate , Distant_Hourly_Pay_Rate , Distant_Ot_Premium_Based_On , Distant_Pay_Rate , Distant_Prod_Fee , Distant_Prod_Fee_Cap , Distant_Tk1_Default , Distant_Tk10_Default , Distant_Tk2_Default , Distant_Tk3_Default , Distant_Tk4_Default , Distant_Tk5_Default , Distant_Tk6_Default , Distant_Tk7_Default , Distant_Tk8_Default , Distant_Tk9_Default , Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Prod_Fee , Prod_Fee_Cap , Prod_Fee_Units , Project_Employee_Id , Rate_Units , Schedule_Occupation_Id , Tk1_Default , Tk10_Default , Tk2_Default , Tk3_Default , Tk4_Default , Tk5_Default , Tk6_Default , Tk7_Default , Tk8_Default , Tk9_Default , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Is_Deleted ON CapsPay.Em_Occupation (  Is_Deleted ASC  )   INCLUDE ( Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Project_Employee_Id , Rate_Units , Schedule_Occupation_Id , Update_Count , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Project_Employee_Id_Is_Deleted ON CapsPay.Em_Occupation (  Project_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Rate_Units , Schedule_Occupation_Id , Update_Count , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Schedule_Occupation_Id ON CapsPay.Em_Occupation (  Schedule_Occupation_Id ASC  )   INCLUDE ( Distant_Guarantee_Days , Distant_Guarantee_Hours , Distant_Hourly_Ot_Rate , Distant_Hourly_Pay_Rate , Distant_Ot_Premium_Based_On , Distant_Pay_Rate , Distant_Prod_Fee , Distant_Prod_Fee_Cap , Distant_Tk1_Default , Distant_Tk10_Default , Distant_Tk2_Default , Distant_Tk3_Default , Distant_Tk4_Default , Distant_Tk5_Default , Distant_Tk6_Default , Distant_Tk7_Default , Distant_Tk8_Default , Distant_Tk9_Default , Effective_Date , Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Deleted , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Prod_Fee , Prod_Fee_Cap , Prod_Fee_Units , Project_Employee_Id , Rate_Units , Tk1_Default , Tk10_Default , Tk2_Default , Tk3_Default , Tk4_Default , Tk5_Default , Tk6_Default , Tk7_Default , Tk8_Default , Tk9_Default , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Em_Occupation (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Occupation_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Updated_By ON CapsPay.Em_Occupation (  Updated_By ASC  )   INCLUDE ( Distant_Guarantee_Days , Distant_Guarantee_Hours , Distant_Hourly_Ot_Rate , Distant_Hourly_Pay_Rate , Distant_Ot_Premium_Based_On , Distant_Pay_Rate , Distant_Prod_Fee , Distant_Prod_Fee_Cap , Distant_Tk1_Default , Distant_Tk10_Default , Distant_Tk2_Default , Distant_Tk3_Default , Distant_Tk4_Default , Distant_Tk5_Default , Distant_Tk6_Default , Distant_Tk7_Default , Distant_Tk8_Default , Distant_Tk9_Default , Effective_Date , Guarantee_Days , Guarantee_Hours , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Deleted , Is_Pay_Premium_Ot , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Rate , Prod_Fee , Prod_Fee_Cap , Prod_Fee_Units , Project_Employee_Id , Rate_Units , Schedule_Occupation_Id , Tk1_Default , Tk10_Default , Tk2_Default , Tk3_Default , Tk4_Default , Tk5_Default , Tk6_Default , Tk7_Default , Tk8_Default , Tk9_Default , Update_Count , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Em_Occupation_Updated_On ON CapsPay.Em_Occupation (  Updated_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Is_Deleted ON CapsPay.Hg_Schedule (  Is_Deleted ASC  )   INCLUDE ( Timecard_Type_Id , Union_Contract_Id,Schedule_Id,Schedule_Code )
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Schedule_Code ON CapsPay.Hg_Schedule (  Schedule_Code ASC  )   INCLUDE ( Schedule_Id , Union_Contract_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Timecard_Type_Id ON CapsPay.Hg_Schedule (  Timecard_Type_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Union_Contract_Id_Is_Deleted ON CapsPay.Hg_Schedule (  Union_Contract_Id ASC  , Is_Deleted ASC  )    INCLUDE(Max_Basic_Hourly_Rate)
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Multiplier_Detail_Ot_Rule_Detail_Id ON CapsPay.Hg_Ot_Rule_Multiplier_Detail (  Ot_Rule_Detail_Id ASC  )   INCLUDE ( Ot_Rule_Multiplier_Detail_Id , Ot_Rule_Multiplier_Id , Rule_Hours , Rule_Multiplier )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Multiplier_Detail_Ot_Rule_Multiplier_Detail_Id ON CapsPay.Hg_Ot_Rule_Multiplier_Detail (  Ot_Rule_Multiplier_Detail_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Is_Deleted ASC  )   INCLUDE ( Security_Role_Id , Security_User_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Security_User_Id_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Security_User_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Security_Role_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Role_Security_User_Id_Security_Role_Id_Is_Deleted ON CapsPay.Sys_Security_User_Role (  Security_User_Id ASC  , Security_Role_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Security_User_Role_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Contract (  Client_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Contract_Id_Is_Deleted ON CapsPay.Cl_Client_Contract (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Contract_Is_Deleted ON CapsPay.Cl_Client_Contract (  Is_Deleted ASC  )   INCLUDE ( Client_Contract_Id , Client_Id , Contract_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_Addr_Type_Is_Deleted_Is_Latest_Effective_Date ON CapsPay.Eo_Eor_Employee_Address (  Addr_Type ASC  , Is_Deleted ASC  , Is_Latest ASC  , Effective_Date ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , City , Eor_Employee_Id , State , Zip )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_Addr_Type_State_Is_Deleted_Is_Latest_City ON CapsPay.Eo_Eor_Employee_Address (  Addr_Type ASC  , State ASC  , Is_Deleted ASC  , Is_Latest ASC  , City ASC  )   INCLUDE ( Eor_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_Eor_Employee_Id_Addr_Type ON CapsPay.Eo_Eor_Employee_Address (  Eor_Employee_Id ASC  , Addr_Type ASC  )   INCLUDE ( Addr_Geocode , Addr_Line_1 , Addr_Line_2 , City , Country , Effective_Date , Is_Deleted , Is_Latest , Is_Mailing_Active , Municipality_Code , School_District_Code , State , Transit_District_Code , Update_Count , Updated_By , Updated_On , Zip )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_State ON CapsPay.Eo_Eor_Employee_Address (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Address_State_Is_Deleted ON CapsPay.Eo_Eor_Employee_Address (  State ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Aa_Bank_Check_Num_Audit_Bank_Id ON CapsPay.Aa_Bank_Check_Num_Audit (  Bank_Id ASC  )   INCLUDE ( Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Aa_Bank_Check_Num_Audit_Invoice_Group_Id_Is_Deleted ON CapsPay.Aa_Bank_Check_Num_Audit (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Bank_Id , From_Check_Num , To_Check_Num )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted ON CapsPay.Tc_Timecard_Gross (  Is_Compable ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Mult , Geocode , Pay_Type , Project_Location_Id , Schedule_Occupation_Id , Timecard_Day_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Work_Start_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_is_deleted ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Pension_Hours , Hourly_Scale_Rate , Is_Expense , Is_Taxable , Occupation_Id , Pay_Rate , Pay_Type , Pay_Type_Id , Project_Employee_Id , Project_Location_Id , Rev_Mask , Schedule_Occupation_Id , Tc_Timecard_Day_Hnw_Payout_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Union_Local_Id , Work_End_Date , Work_Start_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  , Pay_Type_Code ASC  , G_Gross ASC  )   INCLUDE ( Timecard_Day_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  , Work_Start_Date ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Calc_Pay_Rate , G_Gross , G_Hours , Pay_Type , Pay_Type_Id , Schedule_Occupation_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Is_Misc ON CapsPay.Tc_Timecard_Gross (  Is_Taxable ASC  , Is_Deleted ASC  , Is_Misc ASC  )   INCLUDE ( G_Gross , Pay_Type_Id , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Pay_Type ON CapsPay.Tc_Timecard_Gross (  Pay_Type ASC  )   INCLUDE ( Actual_Work_Hours , Benefit_Hourly_Scale_Rate , Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , Exp_Mask_Corp , Expense_Location , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Is_Force , G_Mp1units , G_Mp2units , G_Mult , G_Pension_Hours , Geocode , Hourly_Ot_Rate , Hourly_Pay_Rate , Hourly_Scale_Rate , Is_Actual_Work , Is_Billable , Is_Commissionable , Is_Compable , Is_Deleted , Is_Expense , Is_Feesable , Is_From_Calc , Is_Hide_Rate , Is_Holidayable , Is_Misc , Is_Multiple , Is_On_Prod , Is_Other_Pay , Is_Override_Pay_Amount , Is_Override_Sick_Time_Hours , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Job_Gl , Location_Id , Occupation_Id , Pay_Rate , Pay_Type_Code , Pay_Type_Id , Proj_Gl , Project_Employee_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sick_Time_Hours , Sort_Order , Tc_Fringe_Payout_Id , Tc_Timecard_Day_Hnw_Payout_Id , Temp_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Id , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Day_Num , Work_Dept , Work_Div , Work_End_Date , Work_Start_Date , Work_State , Work_Status , Work_Zone )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Pay_Type_Location_Id ON CapsPay.Tc_Timecard_Gross (  Pay_Type ASC  , Location_Id ASC  )   INCLUDE ( Actual_Work_Hours , Benefit_Hourly_Scale_Rate , Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , Exp_Mask_Corp , Expense_Location , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Is_Force , G_Mp1units , G_Mp2units , G_Mult , G_Pension_Hours , Geocode , Hourly_Ot_Rate , Hourly_Pay_Rate , Hourly_Scale_Rate , Is_Actual_Work , Is_Billable , Is_Commissionable , Is_Compable , Is_Deleted , Is_Expense , Is_Feesable , Is_From_Calc , Is_Hide_Rate , Is_Holidayable , Is_Misc , Is_Multiple , Is_On_Prod , Is_Other_Pay , Is_Override_Pay_Amount , Is_Override_Sick_Time_Hours , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Job_Gl , Occupation_Id , Pay_Rate , Pay_Type_Code , Pay_Type_Id , Proj_Gl , Project_Employee_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sick_Time_Hours , Sort_Order , Tc_Fringe_Payout_Id , Tc_Timecard_Day_Hnw_Payout_Id , Temp_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Id , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Day_Num , Work_Dept , Work_Div , Work_End_Date , Work_Start_Date , Work_State , Work_Status , Work_Zone )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Timecard_Day_Id_Is_Deleted ON CapsPay.Tc_Timecard_Gross (  Timecard_Day_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Calc_Pay_Rate , G_Gross , G_Hours , Is_Feesable , Is_Taxable , Occupation_Id , Pay_Rate , Pay_Type , Pay_Type_Id , Tc_Timecard_Day_Hnw_Payout_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Work_Start_Date , Work_State,Tk6_Val, Tk7_Val, Tk8_Val, Tk9_Val, Tk10_Val, Pay_Type_Code, G_Mult, Is_Pensionable, Is_Compable, Is_Holidayable, Is_Vacationable, G_Pension_Hours, Schedule_Occupation_Id, Hourly_Scale_Rate, Benefit_Hourly_Scale_Rate, Scale, Job_Gl, Proj_Gl, Work_Div, Work_Dept, Is_Hide_Rate, Is_Override_Sick_Time_Hours, Sick_Time_Hours, Is_Override_Pay_Amount, Actual_Work_Hours, Sort_Order, Is_Multiple, Is_Usage, Exp_Mask, Exp_Mask_Corp, Is_Commissionable, Is_Expense, Is_Misc, Is_Other_Pay, Is_Supplemental_Pay, Rev_Mask, Rev_Mask_Corp, Voucher_Number, Work_End_Date, Hourly_Pay_Rate, Hourly_Ot_Rate, Geocode, Project_Employee_Id, Contract_Id, Union_Local_Id, Project_Location_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_header_id ON CapsPay.Tc_Timecard_Gross (  Timecard_Header_Id ASC  )   INCLUDE ( Exp_Mask , Exp_Mask_Corp , Is_Commissionable , Is_Compable , Is_Deleted , Is_Expense , Is_Feesable , Is_From_Calc , Is_Holidayable , Is_Misc , Is_Multiple , Is_Other_Pay , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Pay_Type , Pay_Type_Code , Pay_Type_Id , Rev_Mask , Rev_Mask_Corp , Timecard_Gross_Id , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Gross (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Actual_Work_Hours , Benefit_Hourly_Scale_Rate , Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , Exp_Mask_Corp , Expense_Location , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Mult , G_Pension_Hours , Geocode , Hourly_Ot_Rate , Hourly_Pay_Rate , Hourly_Scale_Rate , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Hide_Rate , Is_Holidayable , Is_Misc , Is_Multiple , Is_Other_Pay , Is_Override_Pay_Amount , Is_Override_Sick_Time_Hours , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Job_Gl , Location_Id , Occupation_Id , Pay_Rate , Pay_Type , Pay_Type_Code , Pay_Type_Id , Proj_Gl , Project_Employee_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sick_Time_Hours , Sort_Order , Tc_Fringe_Payout_Id , Timecard_Day_Id , Timecard_Gross_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Id , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Dept , Work_Div , Work_End_Date , Work_Start_Date , Work_State , Work_Status )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Client_Rehire_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Client_Rehire (  Eor_Employee_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Id_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Fringe (  Fr_Fringe_Line_Id ASC  , Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Fringe_Amount )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Fr_Fringe_Line_Id_Is_Deleted ON CapsPay.Tc_Fringe (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Fringe_Amount , Timecard_Day_Id , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Is_Deleted ON CapsPay.Tc_Fringe (  Is_Deleted ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Fringe_Amount , Timecard_Header_Id,Timecard_Day_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Is_Deleted_Fringe_Amount ON CapsPay.Tc_Fringe (  Is_Deleted ASC  , Fringe_Amount ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Tc_Fringe_Id , Timecard_Day_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Timecard_Day_Id_Is_Deleted_Fringe_Amount ON CapsPay.Tc_Fringe (  Timecard_Day_Id ASC  , Is_Deleted ASC  , Fringe_Amount ASC  )   INCLUDE ( Fr_Fringe_Line_Id , Tc_Fringe_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_fringe_timecard_header_id_is_deleted ON CapsPay.Tc_Fringe (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Calc_By , Client_Prod_Job_Num_Id , Fr_Fringe_Line_Id , Fringe_Amount , Fringe_Effective_Date , Fringe_Quantity , Fringe_Rate , Multiplier_Code , Schedule_Occupation_Id , Timecard_Day_Id , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount ON CapsPay.Tc_Fringe (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Fringe_Amount ASC  )   INCLUDE ( Calc_By , Fr_Fringe_Line_Id , Fringe_Effective_Date , Fringe_Quantity , Fringe_Rate , Multiplier_Code , Schedule_Occupation_Id , Tc_Fringe_Id , Timecard_Day_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Created_On ON CapsPay.Pr_Invoice (  Created_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Invoice_Group_Id_Is_Deleted ON CapsPay.Pr_Invoice (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Id , Invoice_Num )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Invoice_Id_Is_Deleted ON CapsPay.Pr_Invoice (  Invoice_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Num )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Invoice_Num ON CapsPay.Pr_Invoice (  Invoice_Num ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Is_Deleted ON CapsPay.Pr_Invoice (  Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Invoice_Id , Invoice_Num )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Client_Id_Fee_Type_Id_Is_Deleted ON CapsPay.Cl_Client_Fee (  Client_Id ASC  , Fee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Is_Default , Limit , Min_Amt , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Rate )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Fee (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Cap_Ytd_Limit_Amt , Fee_Type_Id , Is_Default , Min_Amt , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Not_Before_Client_Payroll_Weeks , Not_Before_Client_Total_Gross , Rate )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Fee_Type_Id_Is_Deleted ON CapsPay.Cl_Client_Fee (  Fee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Rate )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fee_Is_Deleted ON CapsPay.Cl_Client_Fee (  Is_Deleted ASC  )   INCLUDE ( Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Cap_Ytd_Limit_Amt , Client_Id , Fee_Type_Id , Is_Default , Min_Amt , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Not_Before_Client_Payroll_Weeks , Not_Before_Client_Total_Gross , Rate )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id ON CapsPay.Cc_Cost_Code (  Eor_Id ASC  )   INCLUDE ( Acct_Type , Cost_Code_Id , Tk1_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id_Acct_Type_Is_Deleted ON CapsPay.Cc_Cost_Code (  Eor_Id ASC  , Acct_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Code_Id , Tk1_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id_Is_Deleted ON CapsPay.Cc_Cost_Code (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Code_Id , Tk1_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Eor_Id_Tk1_Val_Is_Deleted ON CapsPay.Cc_Cost_Code (  Eor_Id ASC  , Tk1_Val ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Code_Id,Description, Acct_Type )
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Is_Deleted ON CapsPay.Cc_Cost_Code (  Is_Deleted ASC  )   INCLUDE ( Acct_Type , Cost_Code_Id , Eor_Id , Tk1_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Tk1_Val_Is_Deleted ON CapsPay.Cc_Cost_Code (  Tk1_Val ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Code_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Code_Updated_On ON CapsPay.Cc_Cost_Code (  Updated_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Is_Active_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (  Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Occ_Code , Schedule_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (  Is_Deleted ASC  )   INCLUDE ( Description , Occ_Code , Schedule_Id , Schedule_Occupation_Id , Wcomp_Type_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Occ_Code ON CapsPay.Hg_Schedule_Occupation (  Occ_Code ASC  )    INCLUDE(Schedule_Id)
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Schedule_Id_Is_Active_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (  Schedule_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Description , Occ_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Wcomp_Type_Code_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (  Wcomp_Type_Code ASC  , Is_Deleted ASC  )   INCLUDE ( Schedule_Occupation_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Calc_By_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Calc_By ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Deduction_Type_Id , Description , Effective_Date , Eor_Employee_Id , Invoice_Group_Id , Pay_Cycle , Union_Local_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Deduction_Type_Id_Is_Active_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Deduction_Type_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id , Invoice_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Calc_By , Calc_On , Calc_Rate , Cap_Check_Amt , Cap_Lifetime_Amt , Cap_Month_Amt , Cap_Work_Period_Amt , Cap_Ytd_Amt , Cap_Ytd_Catchup_Amt , Client_Id , Deduction_Type_Id , Description , Effective_Date , Emp_Match_Amt , Emp_Match_Pct , Inactive_Reason , Invoice_Group_Id , Is_Active , Is_Zero_Net , Net_Check_Min , Pay_Cycle , Pr_Vendor_Id , Priority , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Local_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Invoice_Group_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Invoice_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Deduction_Type_Id , Eor_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Is_Active_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Id , Deduction_Type_Id , Effective_Date , Eor_Employee_Deduction_Id , Eor_Employee_Id , Invoice_Group_Id , Pay_Cycle , Union_Local_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Is_Deleted ON CapsPay.Eo_Eor_Employee_Deduction (  Is_Deleted ASC  )   INCLUDE ( Calc_By , Cap_Check_Amt , Cap_Lifetime_Amt , Cap_Ytd_Amt , Client_Id , Deduction_Type_Id , Description , Effective_Date , Eor_Employee_Deduction_Id , Eor_Employee_Id , Invoice_Group_Id , Pay_Cycle , Pr_Vendor_Id , Union_Local_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Deduction_Invoice_Group_Id_Is_Deleted_Eor_Employee_Id_Deduction_Type_Id ON CapsPay.Eo_Eor_Employee_Deduction (  Invoice_Group_Id ASC  , Is_Deleted ASC  , Eor_Employee_Id ASC  , Deduction_Type_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Vi_Interface_Batch_Batch_Id ON CapsPay.Vi_Interface_Batch (  Batch_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Vi_Interface_Batch_Interface_Batch_Id ON CapsPay.Vi_Interface_Batch (  Interface_Batch_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Vi_Interface_Batch_Interface_Batch_Id_Is_Deleted ON CapsPay.Vi_Interface_Batch (  Interface_Batch_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Vi_Interface_Batch_Interface_Batch_Id_Status ON CapsPay.Vi_Interface_Batch (  Interface_Batch_Id ASC  , Status ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Batch_Status_Is_Deleted ON CapsPay.Pa_Batch (  Batch_Status ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Description , Batch_Id , Batch_Type , Due_Date , Invoice_Office_Id , Office_Id , Project_Id , Update_Count , Updated_By , Work_Start_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Batch_Status_Is_Deleted_Is_Etc_Batch ON CapsPay.Pa_Batch (  Batch_Status ASC  , Is_Deleted ASC  , Is_Etc_Batch ASC  )   INCLUDE ( Am_Transaction_Num , Batch_Description , Batch_Id , Batch_Type , Check_Memo , Check_Pay_Period_Override , Client_Prod_Job_Num_Id , Created_On , Default_Work_Zone , Due_Date , French_Hours_Day_1 , French_Hours_Day_2 , French_Hours_Day_3 , French_Hours_Day_4 , French_Hours_Day_5 , French_Hours_Day_6 , French_Hours_Day_7 , Invoice_Id , Invoice_Office_Id , Is_Allow_Premium_Ot , Is_Allow_Walking_Meals , Is_Cfwt_Exempt , Is_Default_On_Prod , Is_Ignore_Premium_Ot , Is_Ignore_Producers_Week , Is_Internal_Use , Is_Reviewed , Is_Rxd_From_Client , Is_Suppress_Reg_Pay , Is_Travel_At_Ot_Prem_Rate , Is_Use_French_Hours , Is_Waive_Mp , Location_Id , Office_Id , Pay_Date , Pre_Consol_Status , Process_Status , Project_Id , Project_Location_Id , Project_Special_Rule_Id , Signatory_Account , Signatory_Number , Source , Update_Count , Updated_By , Updated_On , Work_Start_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Batch_Type_Is_Deleted ON CapsPay.Pa_Batch (  Batch_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Project_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Invoice_Id_Is_Deleted ON CapsPay.Pa_Batch (  Invoice_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Batch_Status , Batch_Type , Client_Prod_Job_Num_Id , Due_Date , Invoice_Office_Id , Office_Id , Pay_Date , Project_Id , Work_Start_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted ON CapsPay.Pa_Batch (  Is_Deleted ASC  )   INCLUDE ( Batch_Description , Batch_Id , Batch_Status , Batch_Type , Check_Memo , Check_Pay_Period_Override , Client_Prod_Job_Num_Id , Created_On , Default_Work_Zone , Due_Date , French_Hours_Day_1 , French_Hours_Day_2 , French_Hours_Day_3 , French_Hours_Day_4 , French_Hours_Day_5 , French_Hours_Day_6 , French_Hours_Day_7 , Invoice_Id , Invoice_Office_Id , Is_Allow_Premium_Ot , Is_Allow_Walking_Meals , Is_Cfwt_Exempt , Is_Default_On_Prod , Is_Etc_Batch , Is_Ignore_Premium_Ot , Is_Ignore_Producers_Week , Is_Internal_Use , Is_Reviewed , Is_Suppress_Reg_Pay , Is_Travel_At_Ot_Prem_Rate , Is_Use_French_Hours , Is_Waive_Mp , Location_Id , Office_Id , Pay_Date , Project_Id , Project_Location_Id , Project_Special_Rule_Id , Signatory_Account , Signatory_Number , Update_Count , Updated_By , Updated_On , Work_Start_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted_Batch_Status ON CapsPay.Pa_Batch (  Is_Deleted ASC  , Batch_Status ASC  )   INCLUDE ( Batch_Id , Batch_Type , Invoice_Id , Project_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted_Batch_Type ON CapsPay.Pa_Batch (  Is_Deleted ASC  , Batch_Type ASC  )   INCLUDE ( Batch_Id , Batch_Status , Project_Id,Office_Id, Invoice_Office_Id, Location_Id, Project_Location_Id, Client_Prod_Job_Num_Id, Invoice_Id, Signatory_Number, Signatory_Account, Batch_Description, Pay_Date, Due_Date, Work_Start_Date, Is_Use_French_Hours, Is_Allow_Walking_Meals, Is_Waive_Mp, Is_Ignore_Premium_Ot, Is_Allow_Premium_Ot, Is_Travel_At_Ot_Prem_Rate, Is_Ignore_Producers_Week, French_Hours_Day_1, French_Hours_Day_2, French_Hours_Day_3, French_Hours_Day_4, French_Hours_Day_5, French_Hours_Day_6, French_Hours_Day_7, Is_Suppress_Reg_Pay, Default_Work_Zone, Is_Default_On_Prod, Check_Memo, Check_Pay_Period_Override, Is_Internal_Use, Update_Count, Updated_On, Created_On, Updated_By, Is_Etc_Batch, Is_Reviewed, Is_Cfwt_Exempt, Project_Special_Rule_Id)
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Location_Id_Batch_Type_Work_Start_Date_Is_Internal_Use_Is_Deleted_Batch_Status ON CapsPay.Pa_Batch (  Location_Id ASC  , Batch_Type ASC  , Work_Start_Date ASC  , Is_Internal_Use ASC  , Is_Deleted ASC  , Batch_Status ASC  )   INCLUDE ( Batch_Description , Batch_Id , Project_Id , Update_Count , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Project_Id_Is_Deleted ON CapsPay.Pa_Batch (  Project_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Description , Batch_Id , Batch_Status , Batch_Type , Check_Memo , Check_Pay_Period_Override , Client_Prod_Job_Num_Id , Created_On , Default_Work_Zone , Due_Date , French_Hours_Day_1 , French_Hours_Day_2 , French_Hours_Day_3 , French_Hours_Day_4 , French_Hours_Day_5 , French_Hours_Day_6 , French_Hours_Day_7 , Invoice_Id , Invoice_Office_Id , Is_Allow_Premium_Ot , Is_Allow_Walking_Meals , Is_Cfwt_Exempt , Is_Default_On_Prod , Is_Etc_Batch , Is_Ignore_Premium_Ot , Is_Ignore_Producers_Week , Is_Internal_Use , Is_Reviewed , Is_Suppress_Reg_Pay , Is_Travel_At_Ot_Prem_Rate , Is_Use_French_Hours , Is_Waive_Mp , Location_Id , Office_Id , Pay_Date , Project_Location_Id , Project_Special_Rule_Id , Signatory_Account , Signatory_Number , Update_Count , Updated_By , Updated_On , Work_Start_Date )
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Project_Location_Id ON CapsPay.Pa_Batch (  Project_Location_Id ASC  )   INCLUDE ( Batch_Id , Invoice_Id , Project_Id , Work_Start_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Expense_Date_Is_Deleted ON CapsPay.Tc_Expense (  Expense_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Expense_Amount , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Pay_Type_Id , Timecard_Expense_Id , Timecard_Header_Id , Tk1_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted ON CapsPay.Tc_Expense (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Expense_Amount , Expense_Date , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Pay_Type_Id , Timecard_Expense_Id , Timecard_Header_Id , Tk1_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_Expense_Date ON CapsPay.Tc_Expense (  Is_Deleted ASC  , Expense_Date ASC  )   INCLUDE ( Expense_Amount , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Location_Id , Timecard_Expense_Id , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_Is_Misc_Is_Taxable ON CapsPay.Tc_Expense (  Is_Deleted ASC  , Is_Misc ASC  , Is_Taxable ASC  )   INCLUDE ( Expense_Amount , Expense_Definition_Id , Is_Holiday , Is_Vacation , Pay_Type_Id , Sort_Order , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Location_Id_Is_Deleted ON CapsPay.Tc_Expense (  Location_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Expense (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Exp_Mask , Exp_Mask_Corp , Expense_Amount , Expense_Date , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Fringeable , Is_Holiday , Is_Misc , Is_Multiple , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacation , Location_Id , Pay_Type_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sort_Order , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Effective_Date_Is_Deleted ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Effective_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Cap_Annual , Cap_Annual_Per_Client , Cap_Daily , Cap_Episode , Cap_Project , Expiry_Date , Fr_Fringe_Line_Detail_Id , Max_Units , Max_Units_Daily , Min_Units , Multiplier_Code , Pr_Vendor_Id , Rounding_Code , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Is_Deleted ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Is_Deleted_Effective_Date ON CapsPay.Fr_Fringe_Line_Detail (  Fr_Fringe_Line_Id ASC  , Is_Deleted ASC  , Effective_Date ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Is_Deleted_Amount ON CapsPay.Fr_Fringe_Line_Detail (  Is_Deleted ASC  , Amount ASC  )   INCLUDE ( Cap_Annual , Cap_Annual_Per_Client , Cap_Daily , Cap_Episode , Cap_Project , Effective_Date , Expiry_Date , Fr_Fringe_Line_Detail_Id , Fr_Fringe_Line_Id , Max_Units , Max_Units_Daily , Min_Units , Multiplier_Code , Rounding_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Line_Detail_Multiplier_Code_Is_Deleted ON CapsPay.Fr_Fringe_Line_Detail (  Multiplier_Code ASC  , Is_Deleted ASC  )   INCLUDE ( Fr_Fringe_Line_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_Vi_Interface_Timecard ON CapsPay.Vi_Interface_Timecard (  Ssn ASC  )    
GO
CREATE NONCLUSTERED INDEX Ix_Vi_Interface_Timecard_Interface_Batch_Id ON CapsPay.Vi_Interface_Timecard (  Interface_Batch_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Vi_Interface_Timecard_Interface_Batch_Id_Is_Deleted ON CapsPay.Vi_Interface_Timecard (  Interface_Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num , Contract_Id , Contract_Name , Cost_Code , Earnings_Code , Interface_Timecard_Id , Job_Gl , Meal1_In , Meal1_Out , Meal2_In , Meal2_Out , Misc_Amount , Msg , Num_100_Hrs , Num_150_Hrs , Num_200_Hrs , Num_Oth_Hrs , Oth_Multiplier , Paid_Rate , Pay_Period , Per_Diem_Amount , Performance_Type , Project_Gl , Scale_Rate , Ssn , Status , Time_In , Time_Out , Union_Code , Week_Start_Date , Work_Address_1 , Work_City , Work_Country , Work_Department , Work_Division , Work_End_Date , Work_Start_Date , Work_State , Work_Units , Work_Zip , Worker_Comp_Type )   
GO
CREATE NONCLUSTERED INDEX IX_Vi_Interface_Timecard_Performance_Type_Contract_Id ON CapsPay.Vi_Interface_Timecard (  Performance_Type ASC  , Contract_Id ASC  )   INCLUDE ( Client_Prod_Job_Num , Contract_Name , Cost_Code , Earnings_Code , Interface_Batch_Id , Interface_Timecard_Id , Job_Gl , Meal1_In , Meal1_Out , Meal2_In , Meal2_Out , Misc_Amount , Msg , Num_100_Hrs , Num_150_Hrs , Num_200_Hrs , Num_Oth_Hrs , Oth_Multiplier , Paid_Rate , Pay_Period , Per_Diem_Amount , Project_Gl , Scale_Rate , Ssn , Status , Time_In , Time_Out , Union_Code , Week_Start_Date , Work_Address_1 , Work_City , Work_Country , Work_Department , Work_Division , Work_End_Date , Work_Start_Date , Work_State , Work_Units , Work_Zip , Worker_Comp_Type )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Code_Id ON CapsPay.Cc_Cost_Group_Detail (  Cost_Code_Id ASC  )   INCLUDE ( Cat_Type_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Group_Id_Cost_Code_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (  Cost_Group_Id ASC  , Cost_Code_Id ASC  , Is_Deleted ASC,Description, Cat_Type_Id  )
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Cost_Group_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (  Cost_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Cost_Code_Id , Cost_Group_Detail_Id , Description , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Detail_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (  Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Cost_Code_Id , Cost_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  )   INCLUDE ( Is_Holiday , Is_Taxable , Is_Vacation , Other_Pay_Date , Other_Pay_Total_Gross , Timecard_Header_Id , Tk2_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted_is_misc_is_taxable ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  , Is_Misc ASC  , Is_Taxable ASC  )   INCLUDE ( Other_Pay_Definition_Id , Other_Pay_Total_Gross , Sort_Order , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted_Other_Pay_Date ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  , Other_Pay_Date ASC  )   INCLUDE ( Other_Pay_Definition_Id , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Timecard_Header_Id , Timecard_Other_Pay_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Other_Pay_Definition_Id_Is_Deleted ON CapsPay.Tc_Other_Pay (  Other_Pay_Definition_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Exp_Mask , Exp_Mask_Corp , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Fringeable , Is_Holiday , Is_Misc , Is_Multiple , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacation , Other_Pay_Date , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Pay_Type_Id , Rev_Mask , Rev_Mask_Corp , Scale , Sort_Order , Timecard_Header_Id , Timecard_Other_Pay_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Other_Pay (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Exp_Mask , Exp_Mask_Corp , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Fringeable , Is_Holiday , Is_Misc , Is_Multiple , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacation , Other_Pay_Date , Other_Pay_Definition_Id , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Pay_Type_Id , Rev_Mask , Rev_Mask_Corp , Scale , Sort_Order , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On,Schedule_Occupation_Id )
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Invoice_Group_Id ON CapsPay.Pr_Invoice_Messages (  Invoice_Group_Id ASC  )   INCLUDE ( Invoice_Id , Invoice_Messages_Id , Is_Deleted , Message , Message_Type , Severity )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Message_Type ON CapsPay.Pr_Invoice_Messages (  Is_Deleted ASC  , Invoice_Group_Id ASC  , Message_Type ASC  )   INCLUDE ( Message , Severity )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Is_Deleted_Invoice_Group_Id_Severity ON CapsPay.Pr_Invoice_Messages (  Is_Deleted ASC  , Invoice_Group_Id ASC  , Severity ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Is_Deleted_Severity ON CapsPay.Pr_Invoice_Messages (  Is_Deleted ASC  , Severity ASC  )   INCLUDE ( Invoice_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Message_Is_Deleted_Invoice_Group_Id ON CapsPay.Pr_Invoice_Messages (  Message ASC  , Is_Deleted ASC  , Invoice_Group_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Message_Type_Is_Deleted ON CapsPay.Pr_Invoice_Messages (  Message_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Messages_Message_Type_Is_Deleted_Invoice_Group_Id_Severity ON CapsPay.Pr_Invoice_Messages (  Message_Type ASC  , Is_Deleted ASC  , Invoice_Group_Id ASC  , Severity ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Fr_Fringe_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  , Day_Type ASC  , Work_Status_Desc ASC  , Union_Contract_Id ASC  , Fr_Fringe_Rule_Id ASC  )   INCLUDE ( Budget_Type_Id , Fr_Fringe_Rule_Assignment_Id , Project_Category_Id , Project_Special_Rule_Id , Schedule_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Rule_Assignment_Fr_Fringe_Rule_Id_Is_Deleted ON CapsPay.Fr_Fringe_Rule_Assignment (  Fr_Fringe_Rule_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Rule_Assignment_Is_Deleted_Project_Special_Rule_Id_Budget_Type_Id_Project_Category_Id ON CapsPay.Fr_Fringe_Rule_Assignment (  Is_Deleted ASC  , Project_Special_Rule_Id ASC  , Budget_Type_Id ASC  , Project_Category_Id ASC  )   INCLUDE ( Contract_Id , Day_Number , Day_Of_Week , Day_Type , Fr_Fringe_Rule_Id , Is_Prod , Schedule_Id , Schedule_Occupation_Id , Union_Contract_Id , Work_Status_Desc , Work_Zone )   
GO
CREATE NONCLUSTERED INDEX IX_Fr_Fringe_Rule_Assignment_Union_Contract_Id_Is_Deleted ON CapsPay.Fr_Fringe_Rule_Assignment (  Union_Contract_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Date , Hourly_Ot_Rate , Hourly_Pay_Rate , Location_Id , Occupation_Id , Pay_Rate , Project_Location_Id , Schedule_Occupation_Id , Temp_Id , Timecard_Day_Id , Timecard_Header_Id , Tk2_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Is_Deleted_Temp_Id ON CapsPay.Tc_Timecard_Day (  Is_Deleted ASC  , Temp_Id ASC  )   INCLUDE ( Timecard_Day_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Date , Hourly_Ot_Rate , Hourly_Pay_Rate , Location_Id , Occupation_Id , Pay_Rate , Project_Location_Id , Schedule_Occupation_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val,G_Grid_Index, G_Day_Of_Week, G_Work_Day_Num, Work_Status, Ot_Premium_Based_On, G_Guarantee_Hours, G_Is_Waive_Mp1, G_Is_Waive_Mp2, G_Is_Apply_Grace_Period_1, G_Is_Apply_Grace_Period_2, G_Is_Apply_Wrap_Period, G_Is_Work, G_Is_On_Prod, G_Is_Idle, G_Is_Holiday, G_Is_Travel, G_Work_Zone, Travel_To_Leave, Travel_To_Arrive, G_Unpaid_Travel_Hours_To, Sag_Makeup_Ward_To_In, Sag_Makeup_Ward_To_Out, G_Time_In, G_Is_Ndb, G_Is_Half_Day, G_Time_Ndb_In, G_Time_Ndb_Out, G_Time_M1_Out, G_Time_M1_In, G_Is_Walking_M1, G_Time_M2_Out, G_Time_M2_In, G_Is_Walking_M2, G_Time_Set_Dismissal, G_Time_Out, G_Travel_Hours, G_Unpaid_Travel_Hours_From, Sag_Makeup_Ward_From_In, Sag_Makeup_Ward_From_Out, Travel_From_Leave, Travel_From_Arrive, Sag_Wardrobe, Sag_Stunt_Adj, Sag_Smoke_Pay, Sag_Wet_Pay, Sag_Nude_Pay, OT_rule_name, MP_rule_name, CD_rule_name, RV_rule_name, COD_rule_name, Rv_Hours, Rv_Hours_Override, NP_rule_name, G_Is_Wet, G_Is_Smoke, G_Is_Dust, G_Is_Snow, G_Is_Wig, G_Is_Makeup, G_Is_Additional_Spot, G_Is_Photodouble, G_Is_Integration, G_Is_Foreign_Use, G_Bump, G_Allowance, G_Other_Adjustment, G_Stunt_Adjustment, Is_Day_Ended_In_Gold, G_Pension_Hours, Actual_Unpaid_Travel_Hours, Unworked_Paid_Hrs, Is_Wk_Tot_Include_Travel, Venue_High_Hours, Venue_High_Maint, Venue_Construct_Hours, Venue_Construct_Maint, Venue_Rigging_Hours, Venue_Rigging_Maint, Venue_Loading_100, Venue_Loading_150, Venue_Loading_200, Job_100, Job_150, Job_200, G_Punch_Time_In, G_Punch_Time_M1_Out, G_Punch_Time_M1_In, G_Punch_Time_Out, Is_Venue_Meal_Paid, Venue_Base_Maint_100, Venue_Base_Maint_150, Venue_Base_Maint_200, Worked_1X_Hours, Worked_All_Hours, Paid_1X_Hours, Paid_All_Hours, Update_Count, Updated_On, Updated_By, Sick_Or_Vacation, Sick_Or_Vacation_Hrs, Ot_Rule_Id, Meal_Penalty_Id, Hg_Consec_Day_Rule_Id, Hg_Change_Of_Day_Rule_Id, Hg_Rest_Violation_Rule_Id, Night_Premium_Id )
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Am_Tran_State ON CapsPay.Pa_Batch_Am_Tran (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX Ix_Vi_Interface_Employee ON CapsPay.Vi_Interface_Employee (  Ssn ASC  )    
GO
CREATE NONCLUSTERED INDEX Ix_Vi_Interface_Employee_Vi_Interface_Batch ON CapsPay.Vi_Interface_Employee (  Interface_Batch_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Eor_Id_Cat_Type_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (  Cost_Group_Id ASC  , Eor_Id ASC  , Cat_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cost_Overhead_Id , Overhead_Type_Id , Tk1_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (  Cost_Group_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Eor_Id , Overhead_Type_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (Is_Deleted) INCLUDE (Cost_Group_Id, Eor_Id, Cat_Type_Id, Overhead_Type_Id, Tk1_Val)
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Overhead_Type_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (  Overhead_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Cat_Type_Id , Cost_Group_Id , Tk1_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Updated_On ON CapsPay.Cc_Cost_Group_Overhead (  Updated_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Salesperson_Client_Id_Is_Deleted ON CapsPay.Cl_Client_Salesperson (  Client_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Billing_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Billing (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Calc_By , Description , Fee_Type_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Billing_Fee_Type_Id_Is_Deleted ON CapsPay.Pa_Batch_Billing (  Fee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Batch_Id , Calc_By , Description )   
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Billing_Is_Deleted ON CapsPay.Pa_Batch_Billing (  Is_Deleted ASC  )   INCLUDE ( Amount , Batch_Id , Calc_By , Description , Fee_Type_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Id , Invoice_Sheet_Id , Project_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted_Pay_Date ON CapsPay.Pr_Invoice_Sheet (  Eor_Employee_Id ASC  , Is_Deleted ASC  , Pay_Date ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Invoice_Id_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Invoice_Id ASC  , Is_Deleted ASC  , Eor_Employee_Id ASC  , Pay_Date ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id , Invoice_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Sheet_Project_Employee_Id_Is_Deleted ON CapsPay.Pr_Invoice_Sheet (  Project_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Is_Deleted ON CapsPay.Rp_Report_Param (  Is_Deleted ASC  )   INCLUDE ( Param_Id , Report_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Param_Id_Is_Deleted ON CapsPay.Rp_Report_Param (  Param_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Report_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Param_Report_Id_Is_Deleted ON CapsPay.Rp_Report_Param (  Report_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Default_Sql , Display_Order , Is_Ignore_If_Empty , Param_Id , Param_Prompt , Source_Sql )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_Created_On ON CapsPay.Pr_Vendor (  Created_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_Eor_Id_Is_Active_Is_Deleted ON CapsPay.Pr_Vendor (  Eor_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Addr_Line_1 , Addr_Line_2 , Am_Vendor_No , City , Country , Pr_Vendor_Id , State , Update_Count , Updated_By , Updated_On , Vendor_Name , Zip )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_State ON CapsPay.Pr_Vendor (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pr_Vendor_Updated_On ON CapsPay.Pr_Vendor (  Updated_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Batch_Deduction_Id_Is_Deleted_Update_Count ON CapsPay.Tc_Timecard_Deduction (  Batch_Deduction_Id ASC  , Is_Deleted ASC  , Update_Count ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Deduction_Date , Deduction_Type_Id , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Created_On ON CapsPay.Tc_Timecard_Deduction (  Created_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Deduction_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Not_Taken_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Deduction_Type_Id ASC  , Is_Not_Taken ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Eor_Employee_Deduction_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Client_Prod_Job_Num_Id , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Split , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Contract_Deduction_Id , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Union_Contract_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Eor_Employee_Deduction_Id ASC  , Union_Contract_Deduction_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Client_Prod_Job_Num_Id , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Split , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_deduction_is_deleted ON CapsPay.Tc_Timecard_Deduction (  Is_Deleted ASC  )   INCLUDE ( Amount , Batch_Deduction_Id , Deduction_Type_Id , Eor_Employee_Deduction_Id , Is_One_Time_Deduction , Timecard_Deduction_Id , Timecard_Header_Id , Union_Contract_Deduction_Id , Update_Count )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Is_Deleted_Union_Contract_Deduction_Id ON CapsPay.Tc_Timecard_Deduction (  Is_Deleted ASC  , Union_Contract_Deduction_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_deduction_is_not_taken_is_deleted ON CapsPay.Tc_Timecard_Deduction (  Is_Not_Taken ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Deduction_Type_Id , Is_Zero_Net , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Batch_Deduction_Id , Calc_By , Calc_Rate , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Deduction_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Contract_Deduction_Id , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Is_One_Time_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Union_Contract_Deduction_Id ASC  , Is_One_Time_Deduction ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Updated_On ON CapsPay.Tc_Timecard_Deduction (  Updated_On ASC  )   INCLUDE ( Timecard_Deduction_Id , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Vi_Interface_Audit_Interface_Batch_Id ON CapsPay.Vi_Interface_Audit (  Interface_Batch_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Tk_Is_Deleted ON CapsPay.Tc_Timecard_Header_Tk (  Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id , Tk2_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Tk_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header_Tk (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Tk1_Val ASC  , Tk2_Val ASC  , Tk3_Val ASC  , Tk4_Val ASC  , Tk5_Val ASC  , Tk6_Val ASC  , Tk7_Val ASC  , Tk8_Val ASC  , Tk9_Val ASC  , Tk10_Val ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Eor_Employee_Garnishment_Id_Eor_Employee_Minor_Trust_Fund_Id_Is_Deleted ON CapsPay.Ps_Deduction (  Eor_Employee_Garnishment_Id ASC  , Eor_Employee_Minor_Trust_Fund_Id ASC  , Is_Deleted ASC  , Pay_Sheet_Id ASC  , Amount ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id ON CapsPay.Ps_Deduction (  Eor_Employee_Minor_Trust_Fund_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Is_Deleted ON CapsPay.Ps_Deduction (  Eor_Employee_Minor_Trust_Fund_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Is_Deleted ON CapsPay.Ps_Deduction (  Is_Deleted ASC  )   INCLUDE ( Amount , Deduction_Date , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Pay_Sheet_Id , Ps_Deduction_Adjustment_From_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Is_Deleted_Amount ON CapsPay.Ps_Deduction (  Is_Deleted ASC  , Amount ASC  )   INCLUDE ( Eor_Employee_Minor_Trust_Fund_Id , Pay_Sheet_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Is_Deleted_Eor_Employee_Minor_Trust_Fund_Id_Amount ON CapsPay.Ps_Deduction (  Is_Deleted ASC  , Eor_Employee_Minor_Trust_Fund_Id ASC  , Amount ASC  )   INCLUDE ( Pay_Sheet_Id , Ps_Deduction_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted ON CapsPay.Ps_Deduction (  Pay_Sheet_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Deduction_Date , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Work_Period )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted_Amount ON CapsPay.Ps_Deduction (  Pay_Sheet_Id ASC  , Is_Deleted ASC  , Amount ASC  )   INCLUDE ( Eor_Employee_Minor_Trust_Fund_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted_Eor_Employee_Minor_Trust_Fund_Id_Amount ON CapsPay.Ps_Deduction (  Pay_Sheet_Id ASC  , Is_Deleted ASC  , Eor_Employee_Minor_Trust_Fund_Id ASC  , Amount ASC  )   INCLUDE ( Ps_Deduction_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Garnishment_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Garnishment (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amt_Due , Case_Identifier , Ccpa_Max , Credit_Amt , Credit_Garnishment_Type_Id , Effective_Date , Exclude_S125 , Exempt_Pct , Expiry_Date , Final_Amt , Garnishment_Type_Id , Identifier , Initial_Amt , Is_Active , Is_Exclude_401K , Lump_Sum_Pmt , Max_Order_Pct , Max_Period_Pct , Min_Wage_Multiplier , Multiple_Orders , Order_Identifier , Pay_Cycle , Pay_Period_Amt , Pay_Period_Exempt_Amt , Priority , Received_668D , State )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Garnishment_Is_Active_Is_Deleted ON CapsPay.Eo_Eor_Employee_Garnishment (  Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Amt_Due , Effective_Date , Eor_Employee_Id , Expiry_Date , Garnishment_Type_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Garnishment_State ON CapsPay.Eo_Eor_Employee_Garnishment (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Garnishment_Is_Deleted ON CapsPay.Eo_Eor_Employee_Garnishment (  Is_Deleted ASC  )   INCLUDE ( Case_Identifier , Effective_Date , Eor_Employee_Garnishment_Id , Eor_Employee_Id , Expiry_Date , Garnishment_Type_Id , Identifier , Order_Identifier , Pay_Cycle , State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Type_Is_Deleted ON CapsPay.Tc_Timecard_Type (  Is_Deleted ASC  )   INCLUDE ( Timecard_Type )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Ot_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Assignment_Ot_Rule_Assignment_Id ON CapsPay.Hg_Ot_Rule_Assignment (  Ot_Rule_Assignment_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Defaults_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Defaults (  Batch_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Batch_Id ON CapsPay.Tc_Timecard_Msgs (  Batch_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Batch_Id_Is_Deleted ON CapsPay.Tc_Timecard_Msgs (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Compute_Msg , Process_Type , Severity , Timecard_Header_Id , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Is_Deleted_process_type ON CapsPay.Tc_Timecard_Msgs (  Is_Deleted ASC  , Process_Type ASC  )   INCLUDE ( Batch_Id , Compute_Msg , Severity , Timecard_Header_Id , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Msgs_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Msgs (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Compute_Msg , Process_Type , Severity , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Is_Deleted ON CapsPay.Ps_Eor_Tax (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Orig_Pay_Year_Month , State , Tax_Type_Id , Taxable_Amount )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Is_Deleted_Pay_Year_Month ON CapsPay.Ps_Eor_Tax (  Is_Deleted ASC  , Pay_Year_Month ASC  )   INCLUDE ( Amount , Amount_Calculated_On , State , Tax_Type_Id , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_ps_eor_tax_is_employee_tax_is_deleted ON CapsPay.Ps_Eor_Tax (  Is_Employee_Tax ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Is_Supplemental_Pay , State , Tax_Type_Id , Timecard_Header_Id , Timecard_Header_Void_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Is_Employee_Tax_Is_Deleted_Timecard_Header_Void_Id ON CapsPay.Ps_Eor_Tax (  Is_Employee_Tax ASC  , Is_Deleted ASC  , Timecard_Header_Void_Id ASC  )   INCLUDE ( Amount , Tax_Type_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_State ON CapsPay.Ps_Eor_Tax (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Tax_Rate_Is_Deleted_Tax_Type_Id ON CapsPay.Ps_Eor_Tax (  Tax_Rate ASC  , Is_Deleted ASC  , Tax_Type_Id ASC  )   INCLUDE ( Ps_Eor_Tax_Id , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Tax_Type_Id ON CapsPay.Ps_Eor_Tax (  Tax_Type_Id ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Country , Created_On , Geocode , Is_Deleted , Is_Employee_Tax , Is_Pending , Is_Supplemental_Pay , Orig_Pay_Year_Month , Pay_Year_Month , Ps_Eor_Tax_Id , State , State_W4_Effective_Date , Tax_Rate , Tax_Type , Taxable_Amount , Timecard_Header_Id , Timecard_Header_Void_Id , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Tax_Type_Id_Is_Employee_Tax_Is_Deleted ON CapsPay.Ps_Eor_Tax (  Tax_Type_Id ASC  , Is_Employee_Tax ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Country , Geocode , Is_Employee_Tax , Is_Supplemental_Pay , State , Tax_Type_Id , Taxable_Amount,Tax_Type )
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted_Pay_Year_Month ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Pay_Year_Month ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Is_Employee_Tax , Orig_Pay_Year_Month , State , Tax_Type_Id , Taxable_Amount )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Employee_Tax_Is_Deleted ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Is_Employee_Tax ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Is_Supplemental_Pay , State , Tax_Type_Id , Timecard_Header_Void_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Eor_Tax_Timecard_Header_Id_Tax_Rate_Is_Deleted_Tax_Type_Id ON CapsPay.Ps_Eor_Tax (  Timecard_Header_Id ASC  , Tax_Rate ASC  , Is_Deleted ASC  , Tax_Type_Id ASC  )   INCLUDE ( Ps_Eor_Tax_Id,Tax_Type )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Tax_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Tax (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Tax_Type_Id , Taxable_Amount , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Tax (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Is_Flat , Schedule_Occupation_Id , State , Tax_Rate , Tax_Type_Id , Taxable_Amount , Temp_Id , Timecard_Billing_Tax_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Work_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Tk1_Val_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Tax (  Timecard_Header_Id ASC  , Tk1_Val ASC  , Is_Deleted ASC  )   INCLUDE ( Description , Schedule_Occupation_Id , Tax_Type , Tax_Type_Id , Timecard_Billing_Tax_Id , Work_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Punch_Project_Employee_Id_Is_Deleted ON CapsPay.Tc_Timecard_Punch (  Project_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Punch_Date )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_I9_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_I9 (  Eor_Employee_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_I9_Is_Deleted_Updated_By ON CapsPay.Eo_Eor_Employee_I9 (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( A_Document , A_Document_Num , A_Expiry_Date , A_Issuing_Authority , B_Document , B_Document_Num , B_Expiry_Date , B_Issuing_Authority , C_Document , C_Document_Num , C_Expiry_Date , C_Issuing_Authority , Created_On , Eor_Employee_I9_Id , Eor_Employee_Id , Update_Count , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Is_Flat , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Workers_Comp_Id , Timecard_Header_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Wc_State_Id , Work_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted_Wc_Code_Id ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Is_Deleted ASC  , Wc_Code_Id ASC  )   INCLUDE ( Amount , Amount_Billed_On , Schedule_Occupation_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Work_Date )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_billing_workers_comp_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Is_Flat , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Workers_Comp_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Wc_State_Id , Work_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Work_Date_Is_Deleted_Wc_Code_Id ON CapsPay.Tc_Timecard_Billing_Workers_Comp (  Timecard_Header_Id ASC  , Work_Date ASC  , Is_Deleted ASC  , Wc_Code_Id ASC  )   INCLUDE ( Amount , Amount_Billed_On , Schedule_Occupation_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Client_Id_Is_Active_Is_Deleted ON CapsPay.Cl_Project (  Client_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Proj_Name , Project_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Client_Id_Is_Deleted ON CapsPay.Cl_Project (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Job_Num , Budget_Type_Id , Client_Billing_Contact_Id , Client_Prod_Job_Num_Id , Contact_Email , Contact_Name , Contact_Phone , Contract_Type_Id , Cost_Group_Id , Credit_Terms , Default_Time_In , Default_Time_M1_In , Default_Time_M1_Out , Default_Time_Out , Default_Tk1_Val , Default_Tk10_Val , Default_Tk2_Val , Default_Tk3_Val , Default_Tk4_Val , Default_Tk5_Val , Default_Tk6_Val , Default_Tk7_Val , Default_Tk8_Val , Default_Tk9_Val , Default_Work_Zone , Department_Id , Description , Disk_Format_Id , Garnishment_Work_Week , Hire_Location_Id , Is_Active , Is_Allow_Pay_Below_Scale , Is_Allow_Walking_Meals , Is_Cfwt_Exempt , Is_Default_On_Prod , Is_Force_Zero_Scale , Is_Ignore_Premium_Ot , Is_No_Billing_Cutoffs , Is_Option_To_Waive_Mp , Is_Other_Pay , Is_Sick_Time_Accrual , Is_Travel_At_Ot_Prem_Rate , Is_Use_Costcode_Mapping , Is_Use_French_Hours , Is_Waive_Mp , Job_Number , Principal_Photo_Start_Date , Proj_Name , Project_Category_Id , Project_Special_Rule_Id , Report_Group_Id , Signatory_Number , Start_Of_Producers_Week , Tracking_Key_Set_Id , Update_Count , Updated_By , Updated_On , Wc_Group_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Client_Id_Is_Deleted_Contract_Type_Id ON CapsPay.Cl_Project (  Client_Id ASC  , Is_Deleted ASC  , Contract_Type_Id ASC  )   INCLUDE ( Proj_Name , Project_Id , Update_Count , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Contract_Type_Id ON CapsPay.Cl_Project (  Contract_Type_Id ASC  )   INCLUDE ( Client_Id , Job_Number , Proj_Name , Project_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Is_Active_Is_Deleted ON CapsPay.Cl_Project (  Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Proj_Name )   
GO
CREATE NONCLUSTERED INDEX Ix_Cl_Project_Is_Deleted ON CapsPay.Cl_Project (  Is_Deleted ASC  )   INCLUDE ( Am_Job_Num , Budget_Type_Id , Client_Id , Client_Prod_Job_Num_Id , Contract_Type_Id , Cost_Group_Id , Job_Number , Proj_Name , Project_Category_Id , Project_Id , Project_Special_Rule_Id , Report_Group_Id , Signatory_Number , Tracking_Key_Set_Id , Wc_Group_Id , Wcomp_Type_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Proj_Name ON CapsPay.Cl_Project (  Proj_Name ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Fee_Batch_Id_Is_Deleted ON CapsPay.Pa_Batch_Fee (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Fee_Id , Cap_Person_Day_Invoice_Amt , Cap_Person_Invoice_Amt , Cap_Person_Period_Invoice_Amt , Cap_Total_Invoice_Amt , Created_On , Fee_Type_Id , Is_Default , Is_Flat_Fee_For_Batch , Min_Invoice_Amt , Min_Person_Day_Invoice_Amt , Min_Person_Invoice_Amt , Min_Person_Period_Invoice_Amt , Rate , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_Created_On ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  Created_On ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Is_Active , State )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_Is_Deleted_Updated_By ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  Is_Deleted ASC  , Updated_By ASC  )   INCLUDE ( Account_Number , Created_On , Effective_Date , Eor_Employee_Id , Eor_Employee_Minor_Trust_Fund_Id , Expiry_Date , Is_Active , Minimum_Contract , Pr_Vendor_Id , Pr_Vendor2_Id , State , Update_Count , Updated_On , Withhold_Percent )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Minor_Trust_Fund_State ON CapsPay.Eo_Eor_Employee_Minor_Trust_Fund (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Detail_Ot_Rule_Detail_Id_Is_Deleted ON CapsPay.Hg_Ot_Rule_Detail (  Ot_Rule_Detail_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Detail_Ot_Rule_Header_Id ON CapsPay.Hg_Ot_Rule_Detail (  Ot_Rule_Header_Id ASC  )   INCLUDE ( Day_Code , Gold_Time_After , Is_Apply_Ot_Ceiling , Is_Gold_Time_Round_1St_Hour , Is_Multi_Gold_Time_Rule , Is_Travel_In_Min_Call , Is_Travel_Outside_Mc_Counts_To_Gold , Ot_Premium , Ot_Rule_Detail_Id , Short_Week_Proration_Percent , Travel_Max_Mult , Travel_Min_Mult )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fee_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Fee (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Fee_Type_Id , Fr_Fringe_Line_Id , Is_Flat , Line_Type , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Fee_Id , Timecard_Header_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Wc_State_Id , Work_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_billing_fee_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Billing_Fee (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Fee_Type_Id , Fr_Fringe_Line_Id , Is_Flat , Line_Type , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Fee_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Work_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Fee_Timecard_Header_Id_Is_Deleted_Line_Type ON CapsPay.Tc_Timecard_Billing_Fee (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Line_Type ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Country , Description , Fee_Type_Id , Fr_Fringe_Line_Id , Is_Flat , Schedule_Occupation_Id , State , Taxable_Amount , Timecard_Billing_Fee_Id , Wc_Code_Id , Work_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Sick_Time_Accrual_Processed_History_Data_Eor_Employee_Id_Is_Eligible_Last_Run_Date ON CapsPay.Sick_Time_Accrual_Processed_History_Data (  Eor_Employee_Id ASC  , Is_Eligible ASC  , Last_Run_Date ASC  )   INCLUDE ( City , Client_Id , Processeed_History_Id , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Consec_Day_Rule_Assignment_Contract_Id_Is_Deleted ON CapsPay.Hg_Consec_Day_Rule_Assignment (  Contract_Id ASC  , Is_Deleted ASC  )    INCLUDE(Unworked_Day_Type, Work_Status_Desc, Day_Number, Day_Of_Week, Union_Contract_Id, Schedule_Id, Schedule_Occupation_Id, Work_Zone, Is_Prod, Project_Special_Rule_Id, Hg_Consec_Day_Rule_Id, Budget_Type_Id, Project_Category_Id)
GO
CREATE NONCLUSTERED INDEX IX_Hg_Consec_Day_Rule_Assignment_Hg_Consec_Day_Rule_Id_Is_Deleted ON CapsPay.Hg_Consec_Day_Rule_Assignment (  Hg_Consec_Day_Rule_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Consec_Day_Rule_Assignment_Is_Deleted ON CapsPay.Hg_Consec_Day_Rule_Assignment (  Is_Deleted ASC  )   INCLUDE ( Contract_Id , Hg_Consec_Day_Rule_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Benefit_Grp_Project_Id_Is_Deleted ON CapsPay.Cl_Project_Benefit_Grp (  Project_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_Deduction_Type_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction (  Deduction_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Timecard_Header_Id , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction (  Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Client_Prod_Job_Num_Id , Deduction_Type_Id , Description , Schedule_Occupation_Id , Timecard_Billing_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Work_Date , Work_State )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_State ON CapsPay.Tc_Timecard_Billing_Deduction (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Deduction_Type_Id , Description , Schedule_Occupation_Id , State , Tax_Rate , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Work_Date , Work_State,Taxable_Amount )
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Check_Number_Is_Deleted ON CapsPay.Ps_Payment (  Check_Number ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id , Ps_Payment_Reissue_From_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Created_On ON CapsPay.Ps_Payment (  Created_On ASC  )   INCLUDE ( Ps_Payment_Id , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Is_Deleted ON CapsPay.Ps_Payment (  Is_Deleted ASC  )   INCLUDE ( Amount , Bank_Id , Bank_Name , Check_Number , Cleared_Datetime , Memo_Line , Pay_Sheet_Id , Payment_Number , Payment_Status , Payment_Type , Ps_Payment_Id , Ps_Payment_Reissue_From_Id , Ps_Payment_Void_From_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Is_Deleted_Cleared_Datetime ON CapsPay.Ps_Payment (  Is_Deleted ASC  , Cleared_Datetime ASC  )   INCLUDE ( Pay_Sheet_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Is_Sep_Expense_Is_Deleted_Payment_Status ON CapsPay.Ps_Payment (  Is_Sep_Expense ASC  , Is_Deleted ASC  , Payment_Status ASC  )   INCLUDE ( Amount , Pay_Sheet_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Pay_Sheet_Id ON CapsPay.Ps_Payment (  Pay_Sheet_Id ASC  )   INCLUDE ( Acct_Type , Amount , Bank_Acct , Bank_Id , Bank_Name , Bank_Route , Check_Number , Cleared_Datetime , Created_On , Is_Deleted , Is_Sep_Expense , Limit_Amount , Memo_Line , Payment_Number , Payment_Status , Payment_Type , Ps_Payment_Id , Ps_Payment_Reissue_From_Id , Ps_Payment_Void_From_Id , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Pay_Sheet_Id_Check_Number ON CapsPay.Ps_Payment (  Is_Deleted ASC  )   INCLUDE ( Check_Number , Pay_Sheet_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Payment_Status_Cleared_Datetime ON CapsPay.Ps_Payment (  Payment_Status ASC  , Cleared_Datetime ASC  )   INCLUDE ( Pay_Sheet_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Payment_Status_Is_Deleted ON CapsPay.Ps_Payment (  Payment_Status ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Payment_Type_Is_Deleted_Amount ON CapsPay.Ps_Payment (  Payment_Type ASC  , Is_Deleted ASC  , Amount ASC  )   INCLUDE ( Acct_Type , Bank_Acct , Bank_Route , Pay_Sheet_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Ps_Payment_Void_From_Id_Is_Deleted ON CapsPay.Ps_Payment (  Ps_Payment_Void_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Pay_Sheet_Id , Payment_Status )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Ps_Payment_Void_From_Id_Payment_Type_Is_Deleted ON CapsPay.Ps_Payment (  Ps_Payment_Void_From_Id ASC  , Payment_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Check_Number , Pay_Sheet_Id , Payment_Status , Ps_Payment_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Reissue_From_Id_Is_Deleted ON CapsPay.Ps_Payment (  Ps_Payment_Reissue_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Ps_Payment_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Updated_By ON CapsPay.Ps_Payment (  Updated_By ASC  )   INCLUDE ( Acct_Type , Amount , Bank_Acct , Bank_Id , Bank_Name , Bank_Route , Check_Number , Cleared_Datetime , Created_On , Is_Deleted , Is_Sep_Expense , Limit_Amount , Memo_Line , Pay_Sheet_Id , Payment_Number , Payment_Status , Payment_Type , Ps_Payment_Id , Ps_Payment_Reissue_From_Id , Ps_Payment_Void_From_Id , Timecard_Header_Void_Id , Update_Count , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Ps_Payment_Updated_On ON CapsPay.Ps_Payment (  Updated_On ASC  )   INCLUDE ( Ps_Payment_Id , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Payment_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_Payment (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Is_Paperless_Check_Stub )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Payment_Is_Deleted ON CapsPay.Eo_Eor_Employee_Payment (  Is_Deleted ASC  )   INCLUDE ( Eor_Employee_Id , Is_Paperless_Check_Stub )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Payment_Is_Deleted_Is_Paperless_Check_Stub ON CapsPay.Eo_Eor_Employee_Payment (  Is_Deleted ASC  , Is_Paperless_Check_Stub ASC  )   INCLUDE ( Eor_Employee_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cf_Fee_Gl_Fee_Type_Id_Is_Deleted ON CapsPay.Cf_Fee_Gl (  Fee_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Distribution , Glacct_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cf_Fee_Gl_Is_Deleted ON CapsPay.Cf_Fee_Gl (  Is_Deleted ASC  )   INCLUDE ( Distribution , Fee_Type_Id , Glacct_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Is_Client_Coordinator_Is_Deleted ON CapsPay.Sys_Security_User (  Is_Client_Coordinator ASC  , Is_Deleted ASC  )   INCLUDE ( First_Name , Last_Name , Security_User_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_sys_security_user_is_deleted ON CapsPay.Sys_Security_User (  Is_Deleted ASC  )   INCLUDE ( Security_Question_1_Id , Security_Question_2_Id , Security_Question_3_Id , Security_User_Id , Updated_By , User_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Project_Id_Is_Deleted ON CapsPay.Sys_Security_User (  Project_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_Updated_By ON CapsPay.Sys_Security_User (  Updated_By ASC  )   INCLUDE ( User_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Sys_Security_User_User_Id ON CapsPay.Sys_Security_User (  User_Id ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Is_Check_Reissue_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Check_Reissue ASC  , Is_Deleted ASC  )   INCLUDE ( Is_Negative_Adjustment , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_adjustment_is_deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Deleted ASC  )   INCLUDE ( Adjustment_Type , Is_Negative_Adjustment , Is_Void_Check , Timecard_Header_Id , Void_Type )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Is_Negative_Adjustment ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Negative_Adjustment ASC  )   INCLUDE ( Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Is_Void_Check ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Void_Check ASC  )   INCLUDE ( Adjustment_Type )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id ON CapsPay.Tc_Timecard_Header_Adjustment (  Timecard_Header_Id ASC  )   INCLUDE ( Is_Adjust_Billing , Is_Check_Reissue , Is_Negative_Adjustment , Is_Void_Check )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Adjustment_Type , Is_Adjust_Billing , Is_Adjust_EOR , Is_Adjust_Orig_Fed_State_W4 , Is_Adjust_Orig_Geocode , Is_Check_Reissue , Is_Force_Mtf_Refund , Is_Negative_Adjustment , Is_Net_Returned , Is_Void_Check , Void_Type )   
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Void_Type_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Void_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Adjustment_Type , Is_Negative_Adjustment , Is_Void_Check , Timecard_Header_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Am_Customer_Num ON CapsPay.Cl_Client (  Am_Customer_Num ASC  ) INCLUDE(Client_Id, Client_Name, Client_Parent_Id)   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Client_Billing_Pool_Id ON CapsPay.Cl_Client (  Client_Billing_Pool_Id ASC  )   INCLUDE ( Client_Id , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Client_Billing_Pool_Id_Client_Id ON CapsPay.Cl_Client (  Client_Billing_Pool_Id ASC  , Client_Id ASC  )   INCLUDE ( Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Client_Name ON CapsPay.Cl_Client (  Client_Name ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Client_Billing_Pool_Id_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Client_Billing_Pool_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Tracking_Key_Set_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Active ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Active ASC  )   INCLUDE ( Client_Parent_Id , Is_Deleted,Client_Name )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Active_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Active ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Client_Type_Id , Disk_Format_Id , Ignore_Premium_Ot , Is_Sick_Time_Accrual , Report_Group_Id , Tracking_Key_Set_Id , User_Id_Prefix )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Deleted ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Check_Stub_Detail , Client_Billing_Pool_Id , Client_Coordinator_Email , Client_Id , Client_Name , Client_Parent_Id , Client_Prod_Id , Client_R10_Id , Client_Type_Id , Cost_Group_Id , Created_On , Credit_Limit , Credit_Terms , Department_Id , Disk_Format_Id , External_Client_Id , External_Client_Id_Len , Fein_Number , Has_Outstanding_Balance , Home_Venue , Ignore_Premium_Ot , Is_Active , Is_Allow_Client_Use , Is_Allow_Employee_Punches , Is_Auto_Timecard_Refresh , Is_Calc_Taxes , Is_Egnyte , Is_Force_No_Fringe_Calc , Is_Force_Sui_On_Res , Is_Force_Wc_On_Res , Is_Hide_Gross_From_Project_User , Is_No_Bill_Futa_Cr , Is_No_Billing_Cutoffs , Is_Send_Check_To_Client , Is_Sick_Time_Accrual , Is_Unlock_Comm_Occ_Pay_Rates , Is_Use_Costcode_Mapping , Is_Wage_Base_Per_Client , Is_Waive_Mp , Max_Invoice_Amt , Producers_Week_Sow , Product_Line_Id , Project_Special_Rule_Id , Report_Group_Id , Start_Of_Producers_Week , Start_Of_Work_Period , Time_Card_Sow , Tracking_Key_Set_Id , Update_Count , Updated_By , Updated_On , User_Id_Prefix , Wc_Group_Id , Wcomp_Type_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Deleted_Client_Billing_Pool_Id ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Deleted ASC  , Client_Billing_Pool_Id ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Tracking_Key_Set_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Eor_Id_Is_Deleted_Department_Id ON CapsPay.Cl_Client (  Eor_Id ASC  , Is_Deleted ASC  , Department_Id ASC  )   INCLUDE ( Am_Customer_Num , Check_Stub_Detail , Client_Billing_Pool_Id , Client_Coordinator_Email , Client_Id , Client_Name , Client_Parent_Id , Client_Prod_Id , Client_R10_Id , Client_Type_Id , Cost_Group_Id , Created_On , Credit_Limit , Credit_Terms , Disk_Format_Id , External_Client_Id , External_Client_Id_Len , Fein_Number , Has_Outstanding_Balance , Home_Venue , Ignore_Premium_Ot , Is_Active , Is_Allow_Client_Use , Is_Allow_Employee_Punches , Is_Auto_Timecard_Refresh , Is_Calc_Taxes , Is_Egnyte , Is_Force_No_Fringe_Calc , Is_Force_Sui_On_Res , Is_Force_Wc_On_Res , Is_Hide_Gross_From_Project_User , Is_No_Bill_Futa_Cr , Is_No_Billing_Cutoffs , Is_Send_Check_To_Client , Is_Sick_Time_Accrual , Is_Unlock_Comm_Occ_Pay_Rates , Is_Use_Costcode_Mapping , Is_Wage_Base_Per_Client , Is_Waive_Mp , Max_Invoice_Amt , Producers_Week_Sow , Product_Line_Id , Project_Special_Rule_Id , Report_Group_Id , Start_Of_Producers_Week , Start_Of_Work_Period , Time_Card_Sow , Tracking_Key_Set_Id , Update_Count , Updated_By , Updated_On , User_Id_Prefix , Wc_Group_Id , Wcomp_Type_Code )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Fein_Number ON CapsPay.Cl_Client (  Fein_Number ASC  )   INCLUDE ( Client_Name , Is_Deleted )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted ON CapsPay.Cl_Client (  Is_Deleted ASC  )   INCLUDE ( Am_Customer_Num , Client_Id , Client_Name , Client_Parent_Id , Eor_Id , Time_Card_Sow )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted_Client_Type_Id ON CapsPay.Cl_Client (  Is_Deleted ASC  , Client_Type_Id ASC  )   INCLUDE ( Client_Name )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted_Cost_Group_Id ON CapsPay.Cl_Client (  Is_Deleted ASC  , Cost_Group_Id ASC  )   INCLUDE ( Client_Id , Client_Type_Id , Eor_Id , Tracking_Key_Set_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted_Fein_Number ON CapsPay.Cl_Client (  Is_Deleted ASC  , Fein_Number ASC  )   INCLUDE ( Client_Name )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_Is_Deleted ON CapsPay.Cl_Project_Location (  Is_Deleted ASC  )   INCLUDE ( Geocode , Location_Id , Project_Id , Project_Location_Id , State , Update_Count , Zip )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_Location_Id_Is_Deleted ON CapsPay.Cl_Project_Location (  Location_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_Project_Id_Is_Deleted ON CapsPay.Cl_Project_Location (  Project_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Addr_Line_1 , City , Country , Geocode , Location_Id , Project_Location_Id , State , Update_Count , Zip )   
GO
CREATE NONCLUSTERED INDEX IX_Cl_Project_Location_State ON CapsPay.Cl_Project_Location (  State ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Is_Deleted_Effective_Date ON CapsPay.Hg_Scale_Rate (  Is_Deleted ASC  , Effective_Date ASC  )   INCLUDE ( Schedule_Occupation_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Hg_Scale_Rate (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Benefit_Hourly_Scale_Rate , Distant_Hourly_Scale_Ot_Rate , Distant_Hourly_Scale_Rate , Distant_Scale_Prod_Fee , Distant_Scale_Rate , Effective_Date , Hourly_Scale_Ot_Rate , Hourly_Scale_Rate , Rate_Units , Scale_Prod_Fee , Scale_Prod_Fee_Units , Scale_Rate , Work_Zone )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted_Effective_Date ON CapsPay.Hg_Scale_Rate (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  , Effective_Date ASC  )   INCLUDE ( Contract_Type_Id , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Hire_Location_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Hire_Location (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Hire_Location_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Created_On ON CapsPay.Eo_Eor_Employee_W4_Fed (  Created_On ASC  )   INCLUDE ( Eor_Employee_W4_Fed_Id , Updated_By )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Effective_Date ON CapsPay.Eo_Eor_Employee_W4_Fed (  Effective_Date ASC  )   INCLUDE ( Eor_Employee_Id , Is_Deleted )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_Fed (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Additional_Wh , Effective_Date , Exempt_Expiry , Filing_Status , Is_Fwt_Exempt , Is_Irs_Status_Lock , Is_Latest , Is_Specify_Sui_State , Is_Sui_Res_State , Num_Allowances , Res_State , Sui_State , Update_Count , Updated_By , Updated_On )   
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_Fed (  Is_Deleted ASC  )   INCLUDE ( Additional_Wh , Effective_Date , Eor_Employee_Id , Filing_Status , Is_Latest , Num_Allowances , Res_State , Sui_State )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Contract_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Location_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Is_Deleted ASC  )   INCLUDE ( Contract_Id , Location_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Location_Id_Contract_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Location_Id ASC  , Contract_Id ASC  , Is_Deleted ASC  )    
GO
CREATE NONCLUSTERED INDEX IX_Hg_Contract_Work_Location_Location_Id_Is_Deleted ON CapsPay.Hg_Contract_Work_Location (  Location_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Contract_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Deleted ON CapsPay.Pr_Tax_Type (  Is_Deleted ASC  )   INCLUDE ( Description , Sort_Order , State , Tax_Type , Tax_Type_Id,Is_Employer )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Employer_Is_Fed_Is_Deleted_Overhead_Type ON CapsPay.Pr_Tax_Type (  Is_Employer ASC  , Is_Fed ASC  , Is_Deleted ASC  , Overhead_Type ASC  )   INCLUDE ( Tax_Type , Tax_Type_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Employer_Is_Local_Is_Deleted ON CapsPay.Pr_Tax_Type (  Is_Employer ASC  , Is_Local ASC  , Is_Deleted ASC  )   INCLUDE ( Description , State , Tax_Type , Tax_Type_Id )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_State ON CapsPay.Pr_Tax_Type (  State ASC  )   INCLUDE ( Created_On , Description , Exp_Gl_Acct , Is_Deleted , Is_Employer , Is_Exclude_Billing , Is_Exclude_Eor , Is_Fed , Is_Local , Is_Rate_Available , Is_State , Is_Symmetry , Lia_Gl_Acct , Mastertax_Code , Overhead_Type , Overhead_Type_Cc , Overhead_Type_Uf , Rev_Gl_Acct , Sort_Order , Symmetry_Id , Tax_Type , Tax_Type_Id , Update_Count , Updated_By , Updated_On , Wage_Base_Type )   
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Tax_Type_Is_Deleted ON CapsPay.Pr_Tax_Type (  Tax_Type ASC  , Is_Deleted ASC  , Is_Fed ASC  )    
GO
CREATE INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Checks_Printed_Is_Sent_To_Accounting_Is_On_Hold_Is_Deleted ON CapsPay.Pr_Invoice_Group (Is_Finalized, Is_Checks_Printed, Is_Sent_To_Accounting, Is_On_Hold, Is_Deleted) INCLUDE (Invoice_Group_Id, Eor_Id, Status, Finalized_Date, Updated_On)
GO
CREATE INDEX IX_Pr_Invoice_Group_Pay_Date_Is_Sent_To_Accounting_Is_Deleted ON CapsPay.Pr_Invoice_Group (Pay_Date, Is_Sent_To_Accounting, Is_Deleted) INCLUDE (Invoice_Group_Id,Eor_Id,Bank_Id)
GO
CREATE INDEX IX_Pr_Invoice_Group_Pay_Date_Is_Deleted ON CapsPay.Pr_Invoice_Group (Pay_Date, Is_Deleted) INCLUDE (Invoice_Group_Id, Eor_Id)
GO
CREATE NONCLUSTERED INDEX IX_Cost_Group_Id_Cat_Type_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Detail (Cost_Group_Id,Cat_Type_Id,Is_Deleted) INCLUDE (Cost_Code_Id)
GO
CREATE NONCLUSTERED INDEX IX_Hg_Schedule_Occupation_Schedule_Id_Is_Deleted ON CapsPay.Hg_Schedule_Occupation (Schedule_Id, Is_Deleted) INCLUDE (Schedule_Occupation_Id, Occ_Code, Description, Guarantee_Hours, Distant_Guarantee_Hours, Guarantee_Days, Distant_Guarantee_Days, Is_Active, Update_Count, Updated_By)
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Eor_Id_Cat_Type_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (Eor_Id, Cat_Type_Id, Is_Deleted) INCLUDE (Cost_Group_Id, Overhead_Type_Id, Tk1_Val)
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Billing_Deduction_Tk1_Val_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction (Tk1_Val, Is_Deleted) INCLUDE (Timecard_Billing_Deduction_Id, Timecard_Header_Id, Deduction_Type_Id, Schedule_Occupation_Id, Work_Date, Work_State, Description)
GO
CREATE NONCLUSTERED INDEX IX_Cc_Cost_Group_Overhead_Cost_Group_Id_Eor_Id_Overhead_Type_Id_Is_Deleted ON CapsPay.Cc_Cost_Group_Overhead (Cost_Group_Id, Eor_Id, Overhead_Type_Id, Is_Deleted) INCLUDE (Cat_Type_Id, Tk1_Val)
GO
CREATE INDEX IX_Eo_Eor_Employee_Master_Email_Is_Deleted ON CapsPay.Eo_Eor_Employee_Master (Email, Is_Deleted)
GO
CREATE INDEX IX_Eo_Eor_Employee_Address_Addr_Type_Is_Deleted_Eor_Employee_Id_Addr_Geocode ON CapsPay.Eo_Eor_Employee_Address (Addr_Type, Is_Deleted,Eor_Employee_Id, Addr_Geocode)
GO
CREATE NONCLUSTERED INDEX IX_Hg_Ot_Rule_Multiplier_Detail_Rule_Hours ON CapsPay.Hg_Ot_Rule_Multiplier_Detail (Rule_Hours) INCLUDE (Ot_Rule_Multiplier_Detail_Id,Rule_Multiplier,Ot_Rule_Detail_Id,Ot_Rule_Multiplier_Id)
GO
CREATE INDEX IX_Cl_Client_Is_Active_Is_Deleted ON CapsPay.Cl_Client (Is_Active, Is_Deleted) INCLUDE (Client_Id)
GO
CREATE INDEX IX_Cl_Client_Is_Allow_Client_Use ON CapsPay.Cl_Client (Is_Allow_Client_Use) INCLUDE (Client_Id)
GO
CREATE INDEX IX_Em_Employee_Client_Id_Eor_Employee_Id ON CapsPay.Em_Employee (Client_Id,Eor_Employee_Id) INCLUDE (Employee_Id)
GO
CREATE INDEX IX_Eo_Eor_Loan_Out_Corp_Is_Deleted ON CapsPay.Eo_Eor_Loan_Out_Corp (Is_Deleted) INCLUDE (Eor_Loan_Out_Corp_Id, Corp_Name)
GO
CREATE INDEX IX_Hg_Scale_Rate_Distant_Scale_Rate_Is_Deleted ON CapsPay.Hg_Scale_Rate (Distant_Scale_Rate, Is_Deleted) INCLUDE (Scale_Rate_Id, Schedule_Occupation_Id, Work_Zone, Is_Prod, Scale_Rate, Rate_Units, Hourly_Scale_Rate, Distant_Hourly_Scale_Rate, Benefit_Hourly_Scale_Rate, Hourly_Scale_Ot_Rate, Distant_Hourly_Scale_Ot_Rate, Scale_Prod_Fee, Distant_Scale_Prod_Fee, Scale_Prod_Fee_Units, Effective_Date, Import_Datetime, Import_File_Name, Update_Count, Updated_On, Updated_By, Contract_Type_Id)
GO
CREATE INDEX IX_Hg_Scale_Rate_Distant_Hourly_Scale_Rate_Is_Deleted ON CapsPay.Hg_Scale_Rate (Distant_Hourly_Scale_Rate, Is_Deleted) INCLUDE (Scale_Rate_Id, Schedule_Occupation_Id, Work_Zone, Is_Prod, Scale_Rate, Distant_Scale_Rate, Rate_Units, Hourly_Scale_Rate, Benefit_Hourly_Scale_Rate, Hourly_Scale_Ot_Rate, Distant_Hourly_Scale_Ot_Rate, Scale_Prod_Fee, Distant_Scale_Prod_Fee, Scale_Prod_Fee_Units, Effective_Date, Import_Datetime, Import_File_Name, Update_Count, Updated_On, Updated_By, Contract_Type_Id)
GO
CREATE INDEX IX_Hg_Scale_Rate_Distant_Hourly_Scale_Rate ON CapsPay.Hg_Scale_Rate (Distant_Hourly_Scale_Rate) INCLUDE (Scale_Rate_Id, Schedule_Occupation_Id, Work_Zone, Is_Prod, Scale_Rate, Distant_Scale_Rate, Rate_Units, Hourly_Scale_Rate, Benefit_Hourly_Scale_Rate, Hourly_Scale_Ot_Rate, Distant_Hourly_Scale_Ot_Rate, Scale_Prod_Fee, Distant_Scale_Prod_Fee, Scale_Prod_Fee_Units, Effective_Date, Import_Datetime, Import_File_Name, Is_Deleted, Update_Count, Updated_On, Updated_By, Contract_Type_Id)
GO
CREATE NONCLUSTERED INDEX IX_Sick_Time_Accrual_Processed_Data_Client_Id_Eor_Employee_Id_Work_State ON CapsPay.Sick_Time_Accrual_Processed_Data (Client_Id,Eor_Employee_Id,Work_State) INCLUDE(last_worked_date,employee_accrual_id,total_worked_hours,total_sick_time_availble,total_sick_time_taken,prev_year_sick_time_available,partial_hours) 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Gross (Schedule_Occupation_Id,Is_Deleted) INCLUDE (Timecard_Header_Id)
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Pay_Type_Id ON CapsPay.Tc_Timecard_Gross (Pay_Type_Id) INCLUDE (Timecard_Header_Id)
GO