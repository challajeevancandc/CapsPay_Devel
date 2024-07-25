----------------indexes----------------------------

PRINT N'Dropping index [IX_Cc_Cost_Group_Eor_Id_Is_Deleted] from [CapsPay].[Cc_Cost_Group]'
GO
DROP INDEX [IX_Cc_Cost_Group_Eor_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group]
GO

GO
PRINT N'Dropping index [IX_Cl_Client_Is_Active_Is_Deleted] from [CapsPay].[Cl_Client]'
GO
DROP INDEX [IX_Cl_Client_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Client]
GO

GO
PRINT N'Dropping index [IX_Cl_Project_Client_Id_Is_Active_Is_Deleted_Is_Internal_Use] from [CapsPay].[Cl_Project]'
GO
DROP INDEX [IX_Cl_Project_Client_Id_Is_Active_Is_Deleted_Is_Internal_Use] ON [CapsPay].[Cl_Project]
GO

GO
PRINT N'Dropping index [Ix_Cl_Project_Is_Deleted] from [CapsPay].[Cl_Project]'
GO
DROP INDEX [Ix_Cl_Project_Is_Deleted] ON [CapsPay].[Cl_Project]
GO

GO
PRINT N'Dropping index [IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted] from [CapsPay].[Eo_Eor_Loan_Out_Corp]'
GO
DROP INDEX [IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp]
GO

GO
PRINT N'Dropping index [IX_Fr_Fringe_Line_Is_Pay_To_Employee] from [CapsPay].[Fr_Fringe_Line]'
GO
DROP INDEX [IX_Fr_Fringe_Line_Is_Pay_To_Employee] ON [CapsPay].[Fr_Fringe_Line]
GO

GO
PRINT N'Dropping index [IX_Hg_Contract_Is_Deleted] from [CapsPay].[Hg_Contract]'
GO
DROP INDEX [IX_Hg_Contract_Is_Deleted] ON [CapsPay].[Hg_Contract]
GO

GO
PRINT N'Dropping index [IX_Hg_Schedule_Occupation_Is_Active_Is_Deleted] from [CapsPay].[Hg_Schedule_Occupation]'
GO
DROP INDEX [IX_Hg_Schedule_Occupation_Is_Active_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation]
GO

GO
PRINT N'Dropping index [IX_Hg_Union_Contract_Benefit_Group_Is_Deleted] from [CapsPay].[Hg_Union_Contract_Benefit_Group]'
GO
DROP INDEX [IX_Hg_Union_Contract_Benefit_Group_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Benefit_Group]
GO

GO
PRINT N'Dropping index [IX_Pr_Invoice_Is_Deleted] from [CapsPay].[Pr_Invoice]'
GO
DROP INDEX [IX_Pr_Invoice_Is_Deleted] ON [CapsPay].[Pr_Invoice]
GO

GO
PRINT N'Dropping index [IX_Pr_Invoice_Group_Is_Deleted] from [CapsPay].[Pr_Invoice_Group]'
GO
DROP INDEX [IX_Pr_Invoice_Group_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group]
GO

GO
PRINT N'Dropping index [Ix_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted] from [CapsPay].[Pr_Invoice_Group]'
GO
DROP INDEX [Ix_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group]
GO

GO
PRINT N'Dropping index [IX_Pr_Invoice_Sheet_Is_Deleted] from [CapsPay].[Pr_Invoice_Sheet]'
GO
DROP INDEX [IX_Pr_Invoice_Sheet_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet]
GO

GO
PRINT N'Dropping index [IX_Ps_Deduction_Is_Deleted] from [CapsPay].[Ps_Deduction]'
GO
DROP INDEX [IX_Ps_Deduction_Is_Deleted] ON [CapsPay].[Ps_Deduction]
GO

GO
PRINT N'Dropping index [IX_Ps_Pay_Sheet_Employee_Type_Id_Is_Deleted] from [CapsPay].[Ps_Pay_Sheet]'
GO
DROP INDEX [IX_Ps_Pay_Sheet_Employee_Type_Id_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet]
GO

GO
PRINT N'Dropping index [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date] from [CapsPay].[Ps_Pay_Sheet]'
GO
DROP INDEX [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date] ON [CapsPay].[Ps_Pay_Sheet]
GO

GO
PRINT N'Dropping index [IX_Ps_Payment_Ps_Payment_Void_From_Id_Is_Deleted] from [CapsPay].[Ps_Payment]'
GO
DROP INDEX [IX_Ps_Payment_Ps_Payment_Void_From_Id_Is_Deleted] ON [CapsPay].[Ps_Payment]
GO

GO
PRINT N'Dropping index [IX_Ps_Payment_Ps_Payment_Void_From_Id_Payment_Type_Is_Deleted] from [CapsPay].[Ps_Payment]'
GO
DROP INDEX [IX_Ps_Payment_Ps_Payment_Void_From_Id_Payment_Type_Is_Deleted] ON [CapsPay].[Ps_Payment]
GO

GO
PRINT N'Dropping index [IX_Sys_Security_User_Is_Deleted] from [CapsPay].[Sys_Security_User]'
GO
DROP INDEX [IX_Sys_Security_User_Is_Deleted] ON [CapsPay].[Sys_Security_User]
GO

GO
PRINT N'Dropping index [IX_Fr_Fringe_Line_Id_Timecard_Header_Id_Is_Deleted] from [CapsPay].[Tc_Fringe]'
GO
DROP INDEX [IX_Fr_Fringe_Line_Id_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe]
GO

GO
PRINT N'Dropping index [IX_Tc_Fringe_Is_Deleted_Fringe_Amount] from [CapsPay].[Tc_Fringe]'
GO
DROP INDEX [IX_Tc_Fringe_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe]
GO

GO
PRINT N'Dropping index [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted] from [CapsPay].[Tc_Fringe]'
GO
DROP INDEX [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe]
GO

GO
PRINT N'Dropping index [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount] from [CapsPay].[Tc_Fringe]'
GO
DROP INDEX [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe]
GO

GO
PRINT N'Dropping index [IX_Tc_Other_Pay_Is_Deleted] from [CapsPay].[Tc_Other_Pay]'
GO
DROP INDEX [IX_Tc_Other_Pay_Is_Deleted] ON [CapsPay].[Tc_Other_Pay]
GO

GO
PRINT N'Dropping index [IX_Tc_Timecard_Gross_Is_Deleted] from [CapsPay].[Tc_Timecard_Gross]'
GO
DROP INDEX [IX_Tc_Timecard_Gross_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross]
GO

GO
PRINT N'Dropping index [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] from [CapsPay].[Tc_Timecard_Gross]'
GO
DROP INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] ON [CapsPay].[Tc_Timecard_Gross]
GO

GO
PRINT N'Dropping index [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted] from [CapsPay].[Tc_Timecard_Gross]'
GO
DROP INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross]
GO

GO
PRINT N'Dropping index [IX_Tc_Timecard_Header_Is_Deleted_Tc_Automation_Tracking_Id] from [CapsPay].[Tc_Timecard_Header]'
GO
DROP INDEX [IX_Tc_Timecard_Header_Is_Deleted_Tc_Automation_Tracking_Id] ON [CapsPay].[Tc_Timecard_Header]
GO

GO
PRINT N'Dropping index [Ix_tc_timecard_header_adjustment_is_deleted] from [CapsPay].[Tc_Timecard_Header_Adjustment]'
GO
DROP INDEX [Ix_tc_timecard_header_adjustment_is_deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment]
GO

GO
PRINT N'Dropping index [IX_Vi_Interface_Timecard_Interface_Batch_Id_Is_Deleted] from [CapsPay].[Vi_Interface_Timecard]'
GO
DROP INDEX [IX_Vi_Interface_Timecard_Interface_Batch_Id_Is_Deleted] ON [CapsPay].[Vi_Interface_Timecard]
GO

GO

PRINT N'Creating index [IX_As_Expense_Scale_Rate_Expense_Definition_Id] on [CapsPay].[As_Expense_Scale_Rate]'
GO
CREATE NONCLUSTERED INDEX [IX_As_Expense_Scale_Rate_Expense_Definition_Id] ON [CapsPay].[As_Expense_Scale_Rate] ([Expense_Definition_Id]) INCLUDE ([Contract_Id], [Is_Deleted], [Scale_Rate], [Update_Count], [Updated_By], [Updated_On]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Cc_Cost_Group_Eor_Id_Is_Deleted] on [CapsPay].[Cc_Cost_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Eor_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group] ([Eor_Id], [Is_Deleted]) INCLUDE ([Updated_On], [Updated_By], [Update_Count], [Cost_Group], [Acct_Type], [Description]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Cl_Client_Is_Active_Is_Deleted] on [CapsPay].[Cl_Client]'
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Client] ([Is_Active], [Is_Deleted]) INCLUDE ([Eor_Id], [Am_Customer_Num], [CC_ProdCo], [Credit_Terms], [Client_Billing_Pool_Id], [Client_Parent_Id], [Client_Name], [Product_Line_Id], [Client_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Cl_Client_Client_Parent_Id_Is_Active_Is_Deleted] on [CapsPay].[Cl_Client]'
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Client_Parent_Id_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Client] ([Is_Deleted], [Client_Parent_Id], [Is_Active]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Cl_Client_Is_Active_Product_Line_Id_Is_Deleted] on [CapsPay].[Cl_Client]'
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Active_Product_Line_Id_Is_Deleted] ON [CapsPay].[Cl_Client] ([Is_Deleted], [Is_Active], [Product_Line_Id]) INCLUDE ([Client_Name], [Client_Parent_Id], [Credit_Terms], [CC_ProdCo], [Am_Customer_Num], [Eor_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Cl_Client_Billing_Contact_Is_Deleted] on [CapsPay].[Cl_Client_Billing_Contact]'
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Billing_Contact_Is_Deleted] ON [CapsPay].[Cl_Client_Billing_Contact] ([Is_Deleted]) INCLUDE ([Email], [Addr_Line_1], [Addr_Type], [City], [Contact_Title], [Contact_First_Name], [Contact_Last_Name], [Client_Id], [Phone1], [Zip], [State]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Cl_Project_Is_Deleted] on [CapsPay].[Cl_Project]'
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Is_Deleted] ON [CapsPay].[Cl_Project] ([Is_Deleted]) INCLUDE ([Client_Id], [Is_Studio_Plus_Folder_Created], [Am_Job_Num], [Budget_Type_Id], [Client_Prod_Job_Num_Id], [Cost_Group_Id], [Contract_Type_Id], [Job_Number], [Pay_Frequency], [Proj_Name], [Project_Category_Id], [Project_Id], [Project_Special_Rule_Id], [Report_Group_Id], [Signatory_Number], [Tracking_Key_Set_Id], [Wc_Group_Id], [Wcomp_Type_Code]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Cl_Project_Client_Id_Is_Active_Is_Deleted_Is_Internal_Use] on [CapsPay].[Cl_Project]'
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Client_Id_Is_Active_Is_Deleted_Is_Internal_Use] ON [CapsPay].[Cl_Project] ([Is_Deleted], [Client_Id], [Is_Active], [Is_Internal_Use]) INCLUDE ([Signatory_Number], [Project_Special_Rule_Id], [Principal_Photo_Start_Date], [Start_Of_Producers_Week], [Wc_Group_Id], [Wcomp_Type_Code], [Update_Count], [Tracking_Key_Set_Id], [Updated_By], [Updated_On], [Product_Line_Id], [Proj_Name], [Project_Category_Id], [Report_Group_Id], [Is_Default_On_Prod], [Is_Default_Sui_On_Res], [Is_Default_Wc_On_Res], [Is_Email_Reports_To_Client], [Is_Ignore_Premium_Ot], [Is_Allow_Client_Use], [Is_Allow_Pay_Below_Scale], [is_Allow_Special_Character_TK_Values], [Is_Allow_Walking_Meals], [Is_Cfwt_Exempt], [Is_Force_Zero_Scale], [Is_No_Billing_Cutoffs], [Is_Option_To_Waive_Mp], [Is_Other_Pay], [Is_Sick_Time_Accrual], [Is_Travel_At_Ot_Prem_Rate], [Is_Use_Costcode_Mapping], [Is_Use_French_Hours], [Is_Waive_Mp], [Job_Number], [Is_Send_Check_To_Client], [Client_Prod_Job_Num_Id], [Contact_Email], [Contact_Name], [Contact_Phone], [Credit_Terms], [Cost_Group_Id], [Client_Billing_Contact_Id], [Check_Stub_Detail], [CC_Project], [Budget_Type_Id], [Am_Job_Num], [Description], [Contract_Type_Id], [Disk_Format_Id], [Default_Time_In], [Default_Time_M1_In], [Default_Time_M1_Out], [Default_Time_Out], [Default_Tk1_Val], [Default_Tk10_Val], [Default_Tk2_Val], [Default_Tk3_Val], [Default_Tk4_Val], [Default_Tk5_Val], [Default_Tk6_Val], [Default_Tk7_Val], [Default_Tk8_Val], [Default_Tk9_Val], [Default_Work_Zone], [Department_Id], [Garnishment_Work_Week], [Hire_Location_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Cl_Project_Contract_Contract_Id] on [CapsPay].[Cl_Project_Contract]'
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Contract_Contract_Id] ON [CapsPay].[Cl_Project_Contract] ([Contract_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Em_Employee_Client_Id_Ssn_Is_Deleted] on [CapsPay].[Em_Employee]'
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Ssn_Is_Deleted] ON [CapsPay].[Em_Employee] ([Client_Id], [Is_Deleted], [Ssn]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Eo_Eor_Employee_W4_Fed_Is_Sui_Res_State_Is_Deleted_Is_Latest] on [CapsPay].[Eo_Eor_Employee_W4_Fed]'
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Is_Sui_Res_State_Is_Deleted_Is_Latest] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Is_Latest], [Is_Sui_Res_State], [Is_Deleted]) INCLUDE ([Res_State], [Eor_Employee_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted] on [CapsPay].[Eo_Eor_Loan_Out_Corp]'
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Is_Deleted], [Eor_Id]) INCLUDE ([Corp_Name], [Fed_Id], [Eor_Loan_Out_Corp_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_File_Input_Is_Reviewed] on [CapsPay].[File_Input]'
GO
CREATE NONCLUSTERED INDEX [IX_File_Input_Is_Reviewed] ON [CapsPay].[File_Input] ([Is_Reviewed]) INCLUDE ([File_Reference_Id], [Is_Deleted]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Fr_Fringe_Line_Is_Pay_To_Employee] on [CapsPay].[Fr_Fringe_Line]'
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Is_Pay_To_Employee] ON [CapsPay].[Fr_Fringe_Line] ([Is_Pay_To_Employee]) INCLUDE ([Is_Incl_Gross], [Is_Incl_Holiday], [Is_Incl_Vacation], [Fr_Fringe_Type_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Hg_Contract_Is_Deleted] on [CapsPay].[Hg_Contract]'
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Contract_Is_Deleted] ON [CapsPay].[Hg_Contract] ([Is_Deleted]) INCLUDE ([Contract_Type_Id], [Contract_Name], [Am_Contract_Type], [Is_Force_Prem_Ot_Based_10], [Is_Apply_Producers_Week]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Hg_Schedule_Occupation_Is_Active_Is_Deleted] on [CapsPay].[Hg_Schedule_Occupation]'
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Is_Active_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Is_Deleted], [Is_Active]) INCLUDE ([Schedule_Id], [Occ_Code], [Description]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Hg_Union_Contract_Benefit_Group_Is_Deleted] on [CapsPay].[Hg_Union_Contract_Benefit_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Benefit_Group_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Benefit_Group] ([Is_Deleted]) INCLUDE ([Effective_Date], [Union_Contract_Id], [Rate_Group]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Client_Id_Eor_Employee_Id_Rule_Id] on [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data]'
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Client_Id_Eor_Employee_Id_Rule_Id] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Client_Id], [Eor_Employee_Id], [Rule_Id]) INCLUDE ([Migrated_Employees_Sick_Time_Eligibility_Data_Id], [Migrated_Last_Worked_Date]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Eor_Employee_Id_Is_Rehire] on [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data]'
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Eor_Employee_Id_Is_Rehire] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Eor_Employee_Id], [Is_Rehire]) INCLUDE ([Rule_Id], [Client_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Is_Rehire] on [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data]'
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Is_Rehire] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Is_Rehire]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Rule_Id], [Migrated_Total_Number_Of_Days], [Migrated_First_Work_Start_Date], [Migrated_Total_Worked_Hours], [Migrated_Employees_Sick_Time_Eligibility_Data_Id], [Total_Number_Of_Days], [Total_Worked_Hours]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Rule_Id_Is_Rehire] on [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data]'
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Rule_Id_Is_Rehire] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Is_Rehire], [Rule_Id]) INCLUDE ([Total_Worked_Hours], [Total_Number_Of_Days], [Migrated_Employees_Sick_Time_Eligibility_Data_Id], [Migrated_Total_Worked_Hours], [Migrated_First_Work_Start_Date], [Migrated_Total_Number_Of_Days], [Eor_Employee_Id], [Client_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Client_Id_Eor_Employee_Id_Rule_Id_Is_Rehire] on [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data]'
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Client_Id_Eor_Employee_Id_Rule_Id_Is_Rehire] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Rule_Id], [Is_Rehire], [Eor_Employee_Id], [Client_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pa_Batch_Is_Deleted_Batch_Type_Created_On] on [CapsPay].[Pa_Batch]'
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_Batch_Type_Created_On] ON [CapsPay].[Pa_Batch] ([Created_On], [Batch_Type], [Is_Deleted]) INCLUDE ([Created_By], [Arrival_Date_Time], [Due_Date], [Project_Id], [Office_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pa_Batch_Is_Deleted_First_PreInvoiced_Date_Time] on [CapsPay].[Pa_Batch]'
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_First_PreInvoiced_Date_Time] ON [CapsPay].[Pa_Batch] ([Is_Deleted], [First_PreInvoiced_Date_Time]) INCLUDE ([Invoice_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Payroll_Input_Is_Deleted] on [CapsPay].[Payroll_Input]'
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Is_Deleted] ON [CapsPay].[Payroll_Input] ([Is_Deleted]) INCLUDE ([Package_Tracking_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Payroll_Input_Package_Tracking_Id] on [CapsPay].[Payroll_Input]'
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Package_Tracking_Id] ON [CapsPay].[Payroll_Input] ([Package_Tracking_Id]) INCLUDE ([Payroll_Input], [Payroll_Input_Sent], [Payroll_Input_Source], [Payroll_Input_Type], [Is_Processed], [Is_Errored], [Is_Deleted], [Exception], [Child_Package_Tracking_Id], [Created_by], [Created_On], [Updated_On], [Updated_By]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Is_Deleted] on [CapsPay].[Pr_Invoice]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Is_Deleted] ON [CapsPay].[Pr_Invoice] ([Is_Deleted]) INCLUDE ([Updated_On], [Invoice_Id], [Credit_Terms], [Invoice_Balance], [Invoice_Group_Id], [Invoice_Num], [Is_Payment_On_Hold], [Payment_Due_On]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Is_Deleted_Credit_Terms] on [CapsPay].[Pr_Invoice]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Is_Deleted_Credit_Terms] ON [CapsPay].[Pr_Invoice] ([Is_Deleted], [Credit_Terms]) INCLUDE ([Invoice_Num], [Invoice_Group_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Client_Id_Project_Id_Is_Sent_To_Accounting_Is_Deleted] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Client_Id_Project_Id_Is_Sent_To_Accounting_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Client_Id], [Is_Deleted], [Project_Id], [Is_Sent_To_Accounting]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted_File_Reference_Id_Fms_File_Uploaded_On] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted_File_Reference_Id_Fms_File_Uploaded_On] ON [CapsPay].[Pr_Invoice_Group] ([File_Reference_Id], [Fms_File_Uploaded_On], [Is_Deleted], [Is_Sent_To_Accounting]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted_Printed_Checks_File_Reference_Id_Hold_Release_On_File_Reference_Id] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted_Printed_Checks_File_Reference_Id_Hold_Release_On_File_Reference_Id] ON [CapsPay].[Pr_Invoice_Group] ([File_Reference_Id], [Hold_Release_On], [Is_Deleted], [Is_Sent_To_Accounting], [Printed_Checks_File_Reference_Id]) INCLUDE ([Updated_On], [Pay_Date], [Project_Id], [Client_Id], [Eor_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Deleted] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Is_Deleted]) INCLUDE ([Invoice_Office_Id], [Is_Checks_Printed], [Is_Finalized], [Is_Sent_To_Accounting], [Posted_To_AP], [Posted_To_AR], [Project_Id], [Office_Id], [Pay_Date], [Client_Id], [Bank_Id], [Eor_Id], [Is_Check_Numbers_Assigned], [Check_Print_Date], [Checks_Printed_On], [Status], [Approval_Status], [Sent_To_GL]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Is_Deleted], [Is_Sent_To_Accounting]) INCLUDE ([Pay_Date], [Status], [Client_Id], [Updated_On], [Invoice_Office_Id], [Eor_Id], [Invoice_Group_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Error_Is_Sent_To_Accounting_Is_Deleted_Pay_Date] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Error_Is_Sent_To_Accounting_Is_Deleted_Pay_Date] ON [CapsPay].[Pr_Invoice_Group] ([Is_Deleted], [Pay_Date], [Is_Error], [Is_Sent_To_Accounting]) INCLUDE ([Client_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Sent_To_Accounting] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Sent_To_Accounting] ON [CapsPay].[Pr_Invoice_Group] ([Is_Sent_To_Accounting]) INCLUDE ([Hold_Release_On]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_ACH_Debit_Is_ACH_Debit_Approved] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_ACH_Debit_Is_ACH_Debit_Approved] ON [CapsPay].[Pr_Invoice_Group] ([Is_Sent_To_Accounting], [Is_ACH_Debit], [Is_ACH_Debit_Approved]) INCLUDE ([FR_First_Followed_Up_On], [FR_Followed_Up_Count], [ACH_Debit_Date], [Office_Id], [Invoice_Amount]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted_File_Reference_Id] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted_File_Reference_Id] ON [CapsPay].[Pr_Invoice_Group] ([Is_Sent_To_Accounting], [Is_Deleted], [File_Reference_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Eor_Id_Is_Error_Is_Sent_To_Accounting_Is_Deleted_Pay_Date] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Eor_Id_Is_Error_Is_Sent_To_Accounting_Is_Deleted_Pay_Date] ON [CapsPay].[Pr_Invoice_Group] ([Is_Sent_To_Accounting], [Is_Error], [Pay_Date], [Is_Deleted], [Eor_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Finalized_Is_Checks_Printed_Is_Sent_To_Accounting_Is_Deleted_Pay_Date] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Finalized_Is_Checks_Printed_Is_Sent_To_Accounting_Is_Deleted_Pay_Date] ON [CapsPay].[Pr_Invoice_Group] ([Is_Sent_To_Accounting], [Is_Finalized], [Is_Checks_Printed], [Pay_Date], [Is_Deleted]) INCLUDE ([Client_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted_File_Reference_Id_Fms_File_Uploaded_On_Is_Ready_To_Push_Fms] on [CapsPay].[Pr_Invoice_Group]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted_File_Reference_Id_Fms_File_Uploaded_On_Is_Ready_To_Push_Fms] ON [CapsPay].[Pr_Invoice_Group] ([Is_Sent_To_Accounting], [Is_Ready_To_Push_Fms], [Is_Deleted], [Fms_File_Uploaded_On], [File_Reference_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Invoice_Sheet_Is_Deleted] on [CapsPay].[Pr_Invoice_Sheet]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Is_Deleted]) INCLUDE ([Project_Employee_Id], [Invoice_Id], [Eor_Employee_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Pr_Pay_Type_Fee_Class_Fee_Class_Id] on [CapsPay].[Pr_Pay_Type_Fee_Class]'
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Pay_Type_Fee_Class_Fee_Class_Id] ON [CapsPay].[Pr_Pay_Type_Fee_Class] ([Fee_Class_Id]) INCLUDE ([Pay_Type_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Deduction_Is_Deleted] on [CapsPay].[Ps_Deduction]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Is_Deleted] ON [CapsPay].[Ps_Deduction] ([Is_Deleted]) INCLUDE ([Pay_Sheet_Id], [Eor_Employee_Garnishment_Id], [Amount_Calculated_On], [Amount], [Eor_Employee_Minor_Trust_Fund_Id], [Ps_Deduction_Adjustment_From_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Eor_Tax_Tax_Type_Is_Deleted_Amount] on [CapsPay].[Ps_Eor_Tax]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Is_Deleted_Amount] ON [CapsPay].[Ps_Eor_Tax] ([Is_Deleted], [Amount], [Tax_Type]) INCLUDE ([Amount_Calculated_On], [Timecard_Header_Id], [Tax_Type_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Eor_Tax_Country_Is_Deleted] on [CapsPay].[Ps_Eor_Tax]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Country_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax] ([Is_Deleted], [Country]) INCLUDE ([Tax_Type_Id], [Timecard_Header_Id], [Pay_Year_Month]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Eor_Tax_Is_Deleted_Tax_Type_Id] on [CapsPay].[Ps_Eor_Tax]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Deleted_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax] ([Is_Deleted], [Tax_Type_Id]) INCLUDE ([Amount_Calculated_On], [Timecard_Header_Id], [Taxable_Amount]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Eor_Tax_Tax_Type_Id_Is_Deleted] on [CapsPay].[Ps_Eor_Tax]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax] ([Tax_Type_Id], [Is_Deleted]) INCLUDE ([Taxable_Amount], [Timecard_Header_Id], [Amount_Calculated_On]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Pay_Sheet_Employee_Type_Id_Is_Deleted] on [CapsPay].[Ps_Pay_Sheet]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Employee_Type_Id_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Employee_Type_Id], [Is_Deleted]) INCLUDE ([Check_Number], [Eor_Employee_Id], [Pay_Sheet_Reprint_Id], [Pay_Date], [Invoice_Group_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Pay_Sheet_Is_Error_Is_Deleted_Invoice_Group_Id] on [CapsPay].[Ps_Pay_Sheet]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Error_Is_Deleted_Invoice_Group_Id] ON [CapsPay].[Ps_Pay_Sheet] ([Invoice_Group_Id], [Is_Error], [Is_Deleted]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date] on [CapsPay].[Ps_Pay_Sheet]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted], [Pay_Date]) INCLUDE ([Invoice_Group_Id], [Eor_Employee_Id], [Employee_Type_Id], [Pay_Sheet_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Payment_Payment_Type_Check_Number_Is_Deleted] on [CapsPay].[Ps_Payment]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Payment_Type_Check_Number_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Is_Deleted], [Check_Number], [Payment_Type]) INCLUDE ([Bank_Route], [Bank_Acct], [Acct_Type], [Amount], [Pay_Sheet_Id], [Payment_Status]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Payment_Ps_Payment_Void_From_Id_Payment_Type_Is_Deleted] on [CapsPay].[Ps_Payment]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Ps_Payment_Void_From_Id_Payment_Type_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Is_Deleted], [Ps_Payment_Void_From_Id], [Payment_Type]) INCLUDE ([Ps_Payment_Id], [Check_Number], [Amount], [Pay_Sheet_Id], [Payment_Status], [Payment_Number]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Ps_Payment_Ps_Payment_Void_From_Id_Is_Deleted] on [CapsPay].[Ps_Payment]'
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Payment_Ps_Payment_Void_From_Id_Is_Deleted] ON [CapsPay].[Ps_Payment] ([Ps_Payment_Void_From_Id], [Is_Deleted]) INCLUDE ([Payment_Type], [Pay_Sheet_Id], [Amount], [Check_Number], [Payment_Status]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Sys_Security_User_Client_Id_Is_Active_Is_Deleted_Last_Login_Time] on [CapsPay].[Sys_Security_User]'
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Client_Id_Is_Active_Is_Deleted_Last_Login_Time] ON [CapsPay].[Sys_Security_User] ([Client_Id], [Is_Deleted], [Is_Active], [Last_Login_Time]) INCLUDE ([User_Id], [Valid_From], [Valid_To], [Updated_On], [Updated_By], [Update_Count], [Security_Answer_1_Hash], [Security_Answer_2_Hash], [Security_Answer_3_Hash], [Supervisor_User_Key], [Security_Answer_Salt], [Security_Question_1_Id], [Security_Question_2_Id], [Security_Question_3_Id], [phone], [Salt], [Project_Id], [Office_Id], [Num_Of_Failed_Attempts], [Password_Expiry_Date], [Password_Hash], [Is_Client_Coordinator], [Is_External_For_All_Clients], [Is_Internal_Ops], [Is_Enforce_Password_Expire], [Last_Pwd_Updated_Date], [Is_Forgot_Pwd_Link_Expired], [Is_Locked], [Is_Supervisor_Flag], [Last_Name], [Email], [First_Name]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Sys_Security_User_Client_Id_Is_Active_Is_Deleted] on [CapsPay].[Sys_Security_User]'
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Client_Id_Is_Active_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Active], [Is_Deleted], [Client_Id]) INCLUDE ([User_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Sys_Security_User_Is_Deleted] on [CapsPay].[Sys_Security_User]'
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Deleted] ON [CapsPay].[Sys_Security_User] ([Is_Deleted]) INCLUDE ([User_Id], [Client_Id], [Security_Question_1_Id], [Security_Question_2_Id], [Security_Question_3_Id], [Project_Id], [Supervisor_User_Key], [Update_Count], [Updated_On], [Updated_By], [Office_Id], [Last_Name], [Is_Enforce_Password_Expire], [Is_Supervisor_Flag], [Email], [First_Name], [Is_Active], [Is_Client_Coordinator]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Sys_Security_User_Is_Active_Last_Login_Time] on [CapsPay].[Sys_Security_User]'
GO
CREATE NONCLUSTERED INDEX [IX_Sys_Security_User_Is_Active_Last_Login_Time] ON [CapsPay].[Sys_Security_User] ([Last_Login_Time], [Is_Active]) INCLUDE ([First_Name], [Email], [Client_Id], [Last_Name], [Is_Supervisor_Flag], [Is_Locked], [Is_Forgot_Pwd_Link_Expired], [Last_Pwd_Updated_Date], [Is_Enforce_Password_Expire], [Is_Deleted], [Is_Internal_Ops], [Is_External_For_All_Clients], [Is_Client_Coordinator], [Password_Hash], [Password_Expiry_Date], [Num_Of_Failed_Attempts], [Office_Id], [Project_Id], [Salt], [phone], [Security_Question_3_Id], [Security_Question_2_Id], [Security_Question_1_Id], [Security_Answer_Salt], [Supervisor_User_Key], [Security_Answer_3_Hash], [Security_Answer_2_Hash], [Security_Answer_1_Hash], [Update_Count], [Updated_By], [Updated_On], [Valid_To], [Valid_From], [User_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Expense_Is_Deleted_Is_Fringeable] on [CapsPay].[Tc_Expense]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Is_Fringeable] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Fringeable]) INCLUDE ([Schedule_Occupation_Id], [Timecard_Header_Id], [Work_State], [Pay_Type_Id], [Expense_Amount], [Expense_Date], [Expense_Quantity]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Fringe_Is_Deleted_Fringe_Amount] on [CapsPay].[Tc_Fringe]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe] ([Is_Deleted], [Fringe_Amount]) INCLUDE ([Fr_Fringe_Line_Id], [Fringe_Quantity], [Timecard_Header_Id], [Timecard_Day_Id], [Tc_Fringe_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted] on [CapsPay].[Tc_Fringe]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe] ([Is_Deleted], [Timecard_Header_Id]) INCLUDE ([Timecard_Day_Id], [Temp_Id], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Schedule_Occupation_Id], [Updated_By], [Update_Count], [Tk9_Val], [Tk7_Val], [Tk8_Val], [Fringe_Quantity], [Fringe_Amount], [Fringe_Effective_Date], [Fringe_Rate], [Fr_Fringe_Line_Id], [Er_Match_Max_Percent], [Client_Prod_Job_Num_Id], [Calc_By], [Multiplier_Code], [Is_Payout_Pending]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount] on [CapsPay].[Tc_Fringe]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe] ([Timecard_Header_Id], [Is_Deleted], [Fringe_Amount]) INCLUDE ([Multiplier_Code], [Calc_By], [Er_Match_Max_Percent], [Fr_Fringe_Line_Id], [Fringe_Rate], [Fringe_Effective_Date], [Fringe_Quantity], [Tk8_Val], [Tk7_Val], [Tk9_Val], [Update_Count], [Updated_By], [Schedule_Occupation_Id], [Tk6_Val], [Tk5_Val], [Tk4_Val], [Tk3_Val], [Tk2_Val], [Tk10_Val], [Tk1_Val], [Timecard_Day_Id], [Tc_Fringe_Id], [Updated_On]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Other_Pay_Is_Deleted] on [CapsPay].[Tc_Other_Pay]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted] ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted]) INCLUDE ([Tk1_Val], [Other_Pay_Definition_Id], [Other_Pay_Quantity], [Other_Pay_Rate], [Pay_Type_Id], [Timecard_Header_Id], [Work_State], [Other_Pay_Date], [Other_Pay_Total_Gross]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Is_Deleted_Note] on [CapsPay].[Tc_Timecard_Deduction]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Is_Deleted_Note] ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Deleted], [Eor_Employee_Garnishment_Id], [Note]) INCLUDE ([Amount], [Timecard_Header_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Timecard_Gross_Is_Deleted] on [CapsPay].[Tc_Timecard_Gross]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Tk1_Val], [Schedule_Occupation_Id], [Sick_Time_Hours], [Work_State], [Work_Start_Date], [Work_End_Date], [Union_Local_Id], [Union_Id], [G_Hours], [Hourly_Pay_Rate], [G_Gross], [Pay_Type_Id], [Project_Location_Id], [Location_Id], [Is_Taxable]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] on [CapsPay].[Tc_Timecard_Gross]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Work_Start_Date]) INCLUDE ([Pay_Type_Id], [G_Hours], [Tk1_Val], [Timecard_Day_Id], [Timecard_Gross_Id], [Pay_Type], [G_Calc_Pay_Rate], [G_Gross], [Client_Prod_Job_Num_Id], [Work_End_Date], [Schedule_Occupation_Id], [Timecard_Header_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted] on [CapsPay].[Tc_Timecard_Gross]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Taxable], [Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Schedule_Occupation_Id], [Work_State], [Actual_Work_Hours], [G_Hours], [Geocode], [Project_Employee_Id], [Is_Supplemental_Pay], [is_worked_hours], [Location_Id], [Project_Location_Id], [Work_Start_Date], [Work_End_Date], [G_Gross], [Pay_Type_Id]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Timecard_Header_Is_Deleted_Tc_Automation_Tracking_Id_Location_Id] on [CapsPay].[Tc_Timecard_Header]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Tc_Automation_Tracking_Id_Location_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Tc_Automation_Tracking_Id]) INCLUDE ([Location_Id], [Project_Location_Id], [Client_Prod_Job_Num_Id], [Created_By], [Start_Of_Week], [Contract_Id], [Occupation_Id], [Pay_Rate], [Rate_Units], [Hourly_Pay_Rate], [Is_Pay_Premium_Ot], [Ot_Premium_Based_On], [Hourly_Ot_Rate], [Prior_Period_Work_Days], [Is_Override_Consec_Days], [Guarantee_Hours], [Guarantee_Days], [Min_Call_Hrs], [Is_Payout_Holiday], [Is_Payout_Vacation], [Is_Payout_Ot_Only], [Is_Payout_St_Only], [Total_Gross], [Total_Expenses], [Total_Otherpay], [Estimated_Gross], [Pay_Freq], [Voucher_Number], [Is_New_Commercial], [Hire_Location_Id], [Is_Allow_Partial_Work_Week], [Is_Deductions_Calced], [Update_Count], [Updated_On], [Updated_By], [Batch_Id], [Project_Employee_Id], [Eor_Employee_Id], [Timecard_Header_Adjusted_From_Id], [Is_Flagged], [Is_Cfwt_Exempt], [Is_Sick_Time_Accrual], [Timecard_Type_Id], [Prev_Timecard_Type_Id], [Is_Calc_Error], [Created_On], [Is_Auto], [Rounded_Gross], [Ssn], [First_Name], [Last_Name]) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Tc_Timecard_Header_Adjustment_Is_Deleted] on [CapsPay].[Tc_Timecard_Header_Adjustment]'
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Adjustment_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header_Adjustment] ([Is_Deleted]) INCLUDE ([Is_Negative_Adjustment], [Is_Check_Reissue], [Timecard_Header_Adjustment_Id], [Void_Type], [Updated_By], [Updated_On], [Is_Do_Not_ReCalculate_Handling_Fees], [Is_Void_Check], [Created_By], [Created_On], [Is_Adjust_Billing], [Timecard_Header_Id], [Adjustment_Type]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO

GO
PRINT N'Creating index [IX_Vi_Interface_Timecard_Interface_Batch_Id_Is_Deleted] on [CapsPay].[Vi_Interface_Timecard]'
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Timecard_Interface_Batch_Id_Is_Deleted] ON [CapsPay].[Vi_Interface_Timecard] ([Is_Deleted], [Interface_Batch_Id]) INCLUDE ([Alternate_Employee_ID], [Work_State], [Work_Zip], [Client_Prod_Job_Num], [Bump], [Work_Start_Date], [Updated_By], [Timecard_Header_Id], [Ssn], [Is_Deduction], [Guarantee_Days], [Guarantee_Hours], [First_Name], [Created_On], [Contract_Name], [Client_Employee_Alternate_Id], [Cost_Code], [Estimated_Gross], [Is_Expense], [Is_Reimbursement], [Job_Gl], [Last_Name], [Location_Id], [Meal1_In], [Meal1_Out], [Meal2_In], [Meal2_Out], [Misc_Amount], [Msg], [Num_100_Hrs], [Num_150_Hrs], [Num_200_Hrs], [Num_Oth_Hrs], [Per_Diem_Amount], [Project_Gl], [Pay_Period], [Oth_Multiplier], [Updated_On], [Week_Start_Date], [Work_Address_1], [Work_City], [Work_Country], [Work_Department], [Work_Division], [Work_End_Date], [Work_Status], [Work_Units], [Worker_Comp_Type], [Update_Count], [Union_Code], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Rate_Units], [Project_Location_Id], [Time_In], [Time_Out], [Status], [Scale_Rate], [Schedule_Occupation_Id], [Paid_Rate], [Performance_Type], [Contract_Id], [EO_Tax_Type_Id], [EO_Tax_Withholding], [Earnings_Code]) WITH (SORT_IN_TEMPDB = ON,ONLINE = ON) ON [PRIMARY]
GO