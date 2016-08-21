alter table CapsPay.Aa_Bank ADD Constraint PK_Aa_Bank PRIMARY KEY CLUSTERED(Bank_Id)
GO
alter table CapsPay.Aa_Bank_Check_Num ADD Constraint PK_Aa_Bank_Check_Num PRIMARY KEY CLUSTERED(Bank_Check_Num_Id)
GO
alter table CapsPay.Aa_Bank_Check_Num_Audit ADD Constraint PK_Aa_Bank_Check_Num_Audit PRIMARY KEY CLUSTERED(Bank_Check_Num_Audit_Id)
GO
alter table CapsPay.Aa_Employee_Type ADD Constraint PK_Aa_Employee_Type PRIMARY KEY CLUSTERED(Employee_Type_Id)
GO
alter table CapsPay.Aa_Eor ADD Constraint PK_Aa_Eor PRIMARY KEY CLUSTERED(Eor_Id)
GO
alter table CapsPay.Aa_Eor_Invoice_Num ADD Constraint PK_Aa_Eor_Invoice_Num PRIMARY KEY CLUSTERED(Eor_Invoice_Num_Id)
GO
alter table CapsPay.Aa_Eor_State ADD Constraint PK_Aa_Eor_State PRIMARY KEY CLUSTERED(Aa_Eor_State_Id)
GO
alter table CapsPay.Aa_Eor_Status ADD Constraint PK_Aa_Eor_Status PRIMARY KEY CLUSTERED(W2_Eor_Status_Id)
GO
alter table CapsPay.Aa_Eor_Sui ADD Constraint PK_Aa_Eor_Sui PRIMARY KEY CLUSTERED(Eor_Sui_Id)
GO
alter table CapsPay.Aa_Sequence ADD Constraint PK_Aa_Sequence PRIMARY KEY CLUSTERED(Sequence)
GO
alter table CapsPay.Aa_Signatory ADD Constraint PK_Aa_Signatory PRIMARY KEY CLUSTERED(Signatory_Id)
GO
alter table CapsPay.As_Expense_Assignment ADD Constraint PK_As_Expense_Assignment PRIMARY KEY CLUSTERED(Expense_Assignment_Id)
GO
alter table CapsPay.As_Expense_Definition ADD Constraint PK_As_Expense_Definition PRIMARY KEY CLUSTERED(Expense_Definition_Id)
GO
alter table CapsPay.As_Expense_Scale_Rate ADD Constraint PK_As_Expense_Scale_Rate PRIMARY KEY CLUSTERED(Expense_Scale_Rate_Id)
GO
alter table CapsPay.As_Other_Pay_Assignment ADD Constraint PK_As_Other_Pay_Assignment PRIMARY KEY CLUSTERED(Other_Pay_Assignment_Id)
GO
alter table CapsPay.As_Other_Pay_Definition ADD Constraint PK_As_Other_Pay_Definition PRIMARY KEY CLUSTERED(Other_Pay_Definition_Id)
GO
alter table CapsPay.As_Other_Pay_Scale_Rate ADD Constraint PK_As_Other_Pay_Scale_Rate PRIMARY KEY CLUSTERED(Other_Pay_Scale_Rate_Id)
GO
alter table CapsPay.Ax_Agent ADD Constraint PK_Ax_Agent PRIMARY KEY CLUSTERED(Agent_Id)
GO
alter table CapsPay.Ax_Disk_Format ADD Constraint PK_Ax_Disk_Format PRIMARY KEY CLUSTERED(Disk_Format_Id)
GO
alter table CapsPay.Ax_Office ADD Constraint PK_Ax_Office PRIMARY KEY CLUSTERED(Office_Id)
GO
alter table CapsPay.Ax_Product_Line ADD Constraint PK_Ax_Product_Line PRIMARY KEY CLUSTERED(Product_Line_Id)
GO
alter table CapsPay.Ax_Sales_Person ADD Constraint PK_Ax_Sales_Person PRIMARY KEY CLUSTERED(Sales_Person_Id)
GO
alter table CapsPay.Ax_Union_Holiday ADD Constraint PK_Ax_Union_Holiday PRIMARY KEY CLUSTERED(Union_Holiday_Id)
GO
alter table CapsPay.Ax_Union_Local ADD Constraint PK_Ax_Union_Local PRIMARY KEY CLUSTERED(Union_Local_Id)
GO
alter table CapsPay.Ax_Work_Comp_Def ADD Constraint PK_Ax_Work_Comp_Def PRIMARY KEY CLUSTERED(Ax_Work_Comp_Def_Id)
GO
alter table CapsPay.Ax_Work_Comp_Mapping ADD Constraint PK_Ax_Work_Comp_Mapping PRIMARY KEY CLUSTERED(Ax_Work_Comp_Mapping_Id)
GO
alter table CapsPay.Cc_Acct_Type ADD Constraint PK_Cc_Acct_Type PRIMARY KEY CLUSTERED(Acct_Type_Id)
GO
alter table CapsPay.Cc_Benefit_Group ADD Constraint PK_Cc_Benefit_Group PRIMARY KEY CLUSTERED(Benefit_Group_Id)
GO
alter table CapsPay.Cc_Cat_Type ADD Constraint PK_Cc_Cat_Type PRIMARY KEY CLUSTERED(Cat_Type_Id)
GO
alter table CapsPay.Cc_Cost_Code ADD Constraint PK_Cc_Cost_Code PRIMARY KEY CLUSTERED(Cost_Code_Id)
GO
alter table CapsPay.Cc_Cost_Group ADD Constraint PK_Cc_Cost_Group PRIMARY KEY CLUSTERED(Cost_Group_Id)
GO
alter table CapsPay.Cc_Cost_Group_Detail ADD Constraint PK_Cc_Cost_Group_Detail PRIMARY KEY CLUSTERED(Cost_Group_Detail_Id)
GO
alter table CapsPay.Cc_Cost_Group_Overhead ADD Constraint PK_Cc_Cost_Group_Overhead PRIMARY KEY CLUSTERED(Cost_Overhead_Id)
GO
alter table CapsPay.Cc_Overhead_Type ADD Constraint PK_Cc_Overhead_Type PRIMARY KEY CLUSTERED(Overhead_Type_Id)
GO
alter table CapsPay.Cf_Fee_Class ADD Constraint PK_Cf_Fee_Class PRIMARY KEY CLUSTERED(Fee_Class_Id)
GO
alter table CapsPay.Cf_Fee_Gl ADD Constraint PK_Cf_Fee_Gl PRIMARY KEY CLUSTERED(Fee_Gl_Id)
GO
alter table CapsPay.Cf_Fee_Type ADD Constraint PK_Cf_Fee_Type PRIMARY KEY CLUSTERED(Fee_Type_Id)
GO
alter table CapsPay.Cf_Fee_Wcomp ADD Constraint PK_Cf_Fee_Wcomp PRIMARY KEY CLUSTERED(Fee_Wcomp_Id)
GO
alter table CapsPay.Cf_Wc_Code ADD Constraint PK_Cf_Wc_Code PRIMARY KEY CLUSTERED(Wc_Code_Id)
GO
alter table CapsPay.Cf_Wc_Group ADD Constraint PK_Cf_Wc_Group PRIMARY KEY CLUSTERED(Wc_Group_Id)
GO
alter table CapsPay.Cf_Wc_State ADD Constraint PK_Cf_Wc_State PRIMARY KEY CLUSTERED(Wc_State_Id)
GO
alter table CapsPay.Cl_Client ADD Constraint PK_Cl_Client PRIMARY KEY CLUSTERED(Client_Id)
GO
alter table CapsPay.Cl_Client_Benefit_Grp ADD Constraint PK_Cl_Client_Benefit_Grp PRIMARY KEY CLUSTERED(Client_Benefit_Grp_Id)
GO
alter table CapsPay.Cl_Client_Billing_Contact ADD Constraint PK_Cl_Client_Billing_Contact PRIMARY KEY CLUSTERED(Client_Billing_Contact_Id)
GO
alter table CapsPay.Cl_Client_Billing_Pool ADD Constraint PK_Cl_Client_Billing_Pool PRIMARY KEY CLUSTERED(Client_Billing_Pool_Id)
GO
alter table CapsPay.Cl_Client_Contract ADD Constraint PK_Cl_Client_Contract PRIMARY KEY CLUSTERED(Client_Contract_Id)
GO
alter table CapsPay.Cl_Client_Coordinators ADD Constraint PK_Cl_Client_Coordinators PRIMARY KEY CLUSTERED(Coordinator_Id)
GO
alter table CapsPay.Cl_Client_Costcode_Mapping ADD Constraint PK_Cl_Client_Costcode_Mapping PRIMARY KEY CLUSTERED(Client_Costcode_Mapping_Id)
GO
alter table CapsPay.Cl_Client_Fee ADD Constraint PK_Cl_Client_Fee PRIMARY KEY CLUSTERED(Client_Fee_Id)
GO
alter table CapsPay.Cl_Client_Fee_Loc ADD Constraint PK_Cl_Client_Fee_Loc PRIMARY KEY CLUSTERED(Client_Fee_Loc_Id)
GO
alter table CapsPay.Cl_Client_Ot_Prem_Mult ADD Constraint PK_Cl_Client_Ot_Prem_Mult PRIMARY KEY CLUSTERED(Client_Ot_Prem_Mult_Id)
GO
alter table CapsPay.Cl_Client_Prod_Job_Num ADD Constraint PK_Cl_Client_Prod_Job_Num PRIMARY KEY CLUSTERED(Client_Prod_Job_Num_Id)
GO
alter table CapsPay.Cl_Client_Salesperson ADD Constraint PK_Cl_Client_Salesperson PRIMARY KEY CLUSTERED(Client_Sales_Person_Id)
GO
alter table CapsPay.Cl_Client_Sui ADD Constraint PK_Cl_Client_Sui PRIMARY KEY CLUSTERED(Client_Sui_Id)
GO
alter table CapsPay.Cl_Client_Venue_Load_Detail ADD Constraint PK_Cl_Client_Venue_Load_Detail PRIMARY KEY CLUSTERED(Client_Venue_Load_Date_Id)
GO
alter table CapsPay.Cl_Project ADD Constraint PK_Cl_Project PRIMARY KEY CLUSTERED(Project_Id)
GO
alter table CapsPay.Cl_Project_Batch_Fee ADD Constraint PK_Cl_Project_Batch_Fee PRIMARY KEY CLUSTERED(Project_Batch_Fee_Id)
GO
alter table CapsPay.Cl_Project_Benefit_Grp ADD Constraint PK_Cl_Project_Benefit_Grp PRIMARY KEY CLUSTERED(Project_Benefit_Grp_Id)
GO
alter table CapsPay.Cl_Project_Contract ADD Constraint PK_Cl_Project_Contract PRIMARY KEY CLUSTERED(Project_Contract_Id)
GO
alter table CapsPay.Cl_Project_Location ADD Constraint PK_Cl_Project_Location PRIMARY KEY CLUSTERED(Project_Location_Id)
GO
alter table CapsPay.Cl_Project_Show ADD Constraint PK_Cl_Project_Show PRIMARY KEY CLUSTERED(Cl_Project_Show_Id)
GO
alter table CapsPay.Em_Employee ADD Constraint PK_Em_Employee PRIMARY KEY CLUSTERED(Employee_Id)
GO
alter table CapsPay.Em_Occupation ADD Constraint PK_Em_Occupation PRIMARY KEY CLUSTERED(Occupation_Id)
GO
alter table CapsPay.Em_Project_Employee ADD Constraint PK_Em_Project_Employee PRIMARY KEY CLUSTERED(Project_Employee_Id)
GO
alter table CapsPay.Em_Project_Employee_Expense ADD Constraint PK_Em_Project_Employee_Expense PRIMARY KEY CLUSTERED(Project_Employee_Expense_Id)
GO
alter table CapsPay.Eo_Eor_Employee ADD Constraint PK_Eo_Eor_Employee PRIMARY KEY CLUSTERED(Eor_Employee_Id)
GO
alter table CapsPay.Eo_Eor_Employee_Address ADD Constraint PK_Eo_Eor_Employee_Address PRIMARY KEY CLUSTERED(Eor_Employee_Address_Id)
GO
alter table CapsPay.Eo_Eor_Employee_Client_Rehire ADD Constraint PK_Eo_Eor_Employee_Client_Rehire PRIMARY KEY CLUSTERED(Eor_Employee_Client_Rehire_Id)
GO
alter table CapsPay.Eo_Eor_Employee_Deduction ADD Constraint PK_Eo_Eor_Employee_Deduction PRIMARY KEY CLUSTERED(Eor_Employee_Deduction_Id)
GO
alter table CapsPay.Eo_Eor_Employee_Garnishment ADD Constraint PK_Eo_Eor_Employee_Garnishment PRIMARY KEY CLUSTERED(Eor_Employee_Garnishment_Id)
GO
alter table CapsPay.Eo_Eor_Employee_Garnishment_Credit ADD Constraint PK_Eo_Eor_Employee_Garnishment_Credit PRIMARY KEY CLUSTERED(Eor_Employee_Garnishment_Credit_Id)
GO
alter table CapsPay.Eo_Eor_Employee_I9 ADD Constraint PK_Eo_Eor_Employee_I9 PRIMARY KEY CLUSTERED(Eor_Employee_I9_Id)
GO
alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund ADD Constraint PK_Eo_Eor_Employee_Minor_Trust_Fund PRIMARY KEY CLUSTERED(Eor_Employee_Minor_Trust_Fund_Id)
GO
alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit ADD Constraint PK_Eo_Eor_Employee_Minor_Trust_Fund_Credit PRIMARY KEY CLUSTERED(Eor_Employee_Minor_Trust_Fund_Credit_Id)
GO
alter table CapsPay.Eo_Eor_Employee_Payment ADD Constraint PK_Eo_Eor_Employee_Payment PRIMARY KEY CLUSTERED(Eor_Employee_Payment_Id)
GO
alter table CapsPay.Eo_Eor_Employee_W4_Fed ADD Constraint PK_Eo_Eor_Employee_W4_Fed PRIMARY KEY CLUSTERED(Eor_Employee_W4_Fed_Id)
GO
alter table CapsPay.Eo_Eor_Employee_W4_State ADD Constraint PK_Eo_Eor_Employee_W4_State PRIMARY KEY CLUSTERED(Eor_Employee_W4_State_Id)
GO
alter table CapsPay.Eo_Eor_Loan_Out_Corp ADD Constraint PK_Eo_Eor_Loan_Out_Corp PRIMARY KEY CLUSTERED(Eor_Loan_Out_Corp_Id)
GO
alter table CapsPay.Eo_Eor_Loan_Out_Corp_State ADD Constraint PK_Eo_Eor_Loan_Out_Corp_State PRIMARY KEY CLUSTERED(Eor_Loan_Out_Corp_State_Id)
GO
alter table CapsPay.Fr_Fringe_Line ADD Constraint PK_Fr_Fringe_Line PRIMARY KEY CLUSTERED(Fr_Fringe_Line_Id)
GO
alter table CapsPay.Fr_Fringe_Line_Detail ADD Constraint PK_Fr_Fringe_Line_Detail PRIMARY KEY CLUSTERED(Fr_Fringe_Line_Detail_Id)
GO
alter table CapsPay.Fr_Fringe_Mapping ADD Constraint PK_Fr_Fringe_Mapping PRIMARY KEY CLUSTERED(Fr_Fringe_Mapping_Id)
GO
alter table CapsPay.Fr_Fringe_Rule ADD Constraint PK_Fr_Fringe_Rule PRIMARY KEY CLUSTERED(Fr_Fringe_Rule_Id)
GO
alter table CapsPay.Fr_Fringe_Rule_Assignment ADD Constraint PK_Fr_Fringe_Rule_Assignment PRIMARY KEY CLUSTERED(Fr_Fringe_Rule_Assignment_Id)
GO
alter table CapsPay.Fr_Fringe_Type ADD Constraint PK_Fr_Fringe_Type PRIMARY KEY CLUSTERED(Fr_Fringe_Type_Id)
GO
alter table CapsPay.Hg_Change_Of_Day_Rule ADD Constraint PK_Hg_Change_Of_Day_Rule PRIMARY KEY CLUSTERED(Hg_Change_Of_Day_Rule_Id)
GO
alter table CapsPay.Hg_Change_Of_Day_Rule_Assignment ADD Constraint PK_Hg_Change_Of_Day_Rule_Assignment PRIMARY KEY CLUSTERED(Hg_Change_Of_Day_Rule_Assignment_Id)
GO
alter table CapsPay.Hg_Change_Of_Day_Rule_Detail ADD Constraint PK_Hg_Change_Of_Day_Rule_Detail PRIMARY KEY CLUSTERED(Hg_Change_Of_Day_Rule_Detail_Id)
GO
alter table CapsPay.Hg_Consec_Day_Pay_Band ADD Constraint PK_Hg_Consec_Day_Pay_Band PRIMARY KEY CLUSTERED(Consec_Day_Pay_Band_Id)
GO
alter table CapsPay.Hg_Consec_Day_Pay_Band_Detail ADD Constraint PK_Hg_Consec_Day_Pay_Band_Detail PRIMARY KEY CLUSTERED(Consec_Day_Pay_Band_Detail_Id)
GO
alter table CapsPay.Hg_Consec_Day_Rule ADD Constraint PK_Hg_Consec_Day_Rule PRIMARY KEY CLUSTERED(Hg_Consec_Day_Rule_Id)
GO
alter table CapsPay.Hg_Consec_Day_Rule_Assignment ADD Constraint PK_Hg_Consec_Day_Rule_Assignment PRIMARY KEY CLUSTERED(Hg_Consec_Day_Rule_Assignment_Id)
GO
alter table CapsPay.Hg_Consec_Day_Rule_Detail ADD Constraint PK_Hg_Consec_Day_Rule_Detail PRIMARY KEY CLUSTERED(Hg_Consec_Day_Rule_Detail_Id)
GO
alter table CapsPay.Hg_Contract ADD Constraint PK_Hg_Contract PRIMARY KEY CLUSTERED(Contract_Id)
GO
alter table CapsPay.Hg_Contract_Hire_Location ADD Constraint PK_Hg_Contract_Hire_Location PRIMARY KEY CLUSTERED(Contract_Hire_Location_Id)
GO
alter table CapsPay.Hg_Contract_Work_Location ADD Constraint PK_Hg_Contract_Work_Location PRIMARY KEY CLUSTERED(Contract_Work_Location_Id)
GO
alter table CapsPay.Hg_Meal_Penalty ADD Constraint PK_Hg_Meal_Penalty PRIMARY KEY CLUSTERED(Meal_Penalty_Id)
GO
alter table CapsPay.Hg_Meal_Penalty_Assignment ADD Constraint PK_Hg_Meal_Penalty_Assignment PRIMARY KEY CLUSTERED(Meal_Penalty_Assignment_Id)
GO
alter table CapsPay.Hg_Meal_Penalty_Detail ADD Constraint PK_Hg_Meal_Penalty_Detail PRIMARY KEY CLUSTERED(Meal_Penalty_Detail_Id)
GO
alter table CapsPay.Hg_Meal_Penalty_Meal ADD Constraint PK_Hg_Meal_Penalty_Meal PRIMARY KEY CLUSTERED(Meal_Penalty_Meal_Id)
GO
alter table CapsPay.Hg_Min_Call_Assignment ADD Constraint PK_Hg_Min_Call_Assignment PRIMARY KEY CLUSTERED(Hg_Min_Call_Assignment_Id)
GO
alter table CapsPay.Hg_Night_Premium ADD Constraint PK_Hg_Night_Premium PRIMARY KEY CLUSTERED(Night_Premium_Id)
GO
alter table CapsPay.Hg_Night_Premium_Assignment ADD Constraint PK_Hg_Night_Premium_Assignment PRIMARY KEY CLUSTERED(Night_Premium_Assignment_Id)
GO
alter table CapsPay.Hg_Night_Premium_Detail ADD Constraint PK_Hg_Night_Premium_Detail PRIMARY KEY CLUSTERED(Night_Premium_Detail_Id)
GO
alter table CapsPay.Hg_Prod_Fee_Assignment ADD Constraint PK_Hg_Prod_Fee_Assignment PRIMARY KEY CLUSTERED(Prod_Fee_Assignment_Id)
GO
alter table CapsPay.Hg_Rest_Violation_Rule ADD Constraint PK_Hg_Rest_Violation_Rule PRIMARY KEY CLUSTERED(Hg_Rest_Violation_Rule_Id)
GO
alter table CapsPay.Hg_Rest_Violation_Rule_Assignment ADD Constraint PK_Hg_Rest_Violation_Rule_Assignment PRIMARY KEY CLUSTERED(Hg_Rest_Violation_Rule_Assignment_Id)
GO
alter table CapsPay.Hg_Rest_Violation_Rule_Detail ADD Constraint PK_Hg_Rest_Violation_Rule_Detail PRIMARY KEY CLUSTERED(Hg_Rest_Violation_Rule_Detail_Id)
GO
alter table CapsPay.Hg_Rule_Long_Day ADD Constraint PK_Hg_Rule_Long_Day PRIMARY KEY CLUSTERED(Rule_Long_Day_Id)
GO
alter table CapsPay.Hg_Rule_Long_Day_Detail ADD Constraint PK_Hg_Rule_Long_Day_Detail PRIMARY KEY CLUSTERED(Rule_Long_Day_Detail_Id)
GO
alter table CapsPay.Hg_Scale_Rate ADD Constraint PK_Hg_Scale_Rate PRIMARY KEY CLUSTERED(Scale_Rate_Id)
GO
alter table CapsPay.Hg_Schedule ADD Constraint PK_Hg_Schedule PRIMARY KEY CLUSTERED(Schedule_Id)
GO
alter table CapsPay.Hg_Schedule_Occupation ADD Constraint PK_Hg_Schedule_Occupation PRIMARY KEY CLUSTERED(Schedule_Occupation_Id)
GO
alter table CapsPay.Hg_State_Min_Wage ADD Constraint PK_Hg_State_Min_Wage PRIMARY KEY CLUSTERED(State_Min_Wage_Id)
GO
alter table CapsPay.Hg_Union_Contract ADD Constraint PK_Hg_Union_Contract PRIMARY KEY CLUSTERED(Union_Contract_Id)
GO
alter table CapsPay.Hg_Union_Contract_Benefit_Group ADD Constraint PK_Hg_Union_Contract_Benefit_Group PRIMARY KEY CLUSTERED(Union_Contract_Benefit_Group_Id)
GO
alter table CapsPay.Hg_Union_Contract_Deduction ADD Constraint PK_Hg_Union_Contract_Deduction PRIMARY KEY CLUSTERED(Union_Contract_Deduction_Id)
GO
alter table CapsPay.Mpiphp_Qualifying_Period ADD Constraint PK_Mpiphp_Qualifying_Period PRIMARY KEY CLUSTERED(Qualifying_Period_Id)
GO
alter table CapsPay.Pa_Batch ADD Constraint PK_Pa_Batch PRIMARY KEY CLUSTERED(Batch_Id)
GO
alter table CapsPay.Pa_Batch_Am_Tran ADD Constraint PK_Pa_Batch_Am_Tran PRIMARY KEY CLUSTERED(Batch_Am_Tran_Id)
GO
alter table CapsPay.Pa_Batch_Billing ADD Constraint PK_Pa_Batch_Billing PRIMARY KEY CLUSTERED(Batch_Billing_Id)
GO
alter table CapsPay.Pa_Batch_Deduction ADD Constraint PK_Pa_Batch_Deduction PRIMARY KEY CLUSTERED(Batch_Deduction_Id)
GO
alter table CapsPay.Pa_Batch_Defaults ADD Constraint PK_Pa_Batch_Defaults PRIMARY KEY CLUSTERED(Batch_Defaults_Id)
GO
alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping ADD Constraint PK_Pa_Batch_Expense_Costcode_Mapping PRIMARY KEY CLUSTERED(Batch_Expense_Costcode_Mapping_Id)
GO
alter table CapsPay.Pa_Batch_Fee ADD Constraint PK_Pa_Batch_Fee PRIMARY KEY CLUSTERED(Batch_Fee_Id)
GO
alter table CapsPay.Pa_Batch_Gross_Costcode_Mapping ADD Constraint PK_Pa_Batch_Gross_Costcode_Mapping PRIMARY KEY CLUSTERED(Batch_Gross_Costcode_Mapping_Id)
GO
alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping ADD Constraint PK_Pa_Batch_Other_Pay_Costcode_Mapping PRIMARY KEY CLUSTERED(Batch_Other_Pay_Costcode_Mapping_Id)
GO
alter table CapsPay.Pr_Deduction_Class ADD Constraint PK_Pr_Deduction_Class PRIMARY KEY CLUSTERED(Deduction_Class_Id)
GO
alter table CapsPay.Pr_Deduction_Limit ADD Constraint PK_Pr_Deduction_Limit PRIMARY KEY CLUSTERED(Deduction_Limit_Id)
GO
alter table CapsPay.Pr_Deduction_Type ADD Constraint PK_Pr_Deduction_Type PRIMARY KEY CLUSTERED(Deduction_Type_Id)
GO
alter table CapsPay.Pr_Futa_Credit_Reduction ADD Constraint PK_Pr_Futa_Credit_Reduction PRIMARY KEY CLUSTERED(Futa_Credit_Reduction_Id)
GO
alter table CapsPay.Pr_Futa_Credit_Reduction_Billing ADD Constraint PK_Pr_Futa_Credit_Reduction_Billing PRIMARY KEY CLUSTERED(Futa_Credit_Reduction_Billing_Id)
GO
alter table CapsPay.Pr_Gl_Acct ADD Constraint PK_Pr_Gl_Acct PRIMARY KEY CLUSTERED(Glacct_Id)
GO
alter table CapsPay.Pr_Invoice ADD Constraint PK_Pr_Invoice PRIMARY KEY CLUSTERED(Invoice_Id)
GO
alter table CapsPay.Pr_Invoice_Group ADD Constraint PK_Pr_Invoice_Group PRIMARY KEY CLUSTERED(Invoice_Group_Id)
GO
alter table CapsPay.Pr_Invoice_Messages ADD Constraint PK_Pr_Invoice_Messages PRIMARY KEY CLUSTERED(Invoice_Messages_Id)
GO
alter table CapsPay.Pr_Invoice_Sheet ADD Constraint PK_Pr_Invoice_Sheet PRIMARY KEY CLUSTERED(Invoice_Sheet_Id)
GO
alter table CapsPay.Pr_Pay_Type ADD Constraint PK_Pr_Pay_Type PRIMARY KEY CLUSTERED(Pay_Type_Id)
GO
alter table CapsPay.Pr_Pay_Type_Fee_Class ADD Constraint PK_Pr_Pay_Type_Fee_Class PRIMARY KEY CLUSTERED(Pay_Type_Fee_Class_Id)
GO
alter table CapsPay.Pr_Tax_Non_Symmetry ADD Constraint PK_Pr_Tax_Non_Symmetry PRIMARY KEY CLUSTERED(Tax_Non_Symmetry_Id)
GO
alter table CapsPay.Pr_Tax_Non_Symmetry_Client ADD Constraint PK_Pr_Tax_Non_Symmetry_Client PRIMARY KEY CLUSTERED(Tax_Non_Symmetry_Client_Id)
GO
alter table CapsPay.Pr_Tax_Non_Symmetry_Location ADD Constraint PK_Pr_Tax_Non_Symmetry_Location PRIMARY KEY CLUSTERED(Tax_Non_Symmetry_Location_Id)
GO
alter table CapsPay.Pr_Tax_Payment ADD Constraint PK_Pr_Tax_Payment PRIMARY KEY CLUSTERED(Tax_Payment_Id)
GO
alter table CapsPay.Pr_Tax_States_Non_Res_Cert ADD Constraint PK_Pr_Tax_States_Non_Res_Cert PRIMARY KEY CLUSTERED(Tax_State_Non_Res_Cert_Id)
GO
alter table CapsPay.Pr_Tax_Type ADD Constraint PK_Pr_Tax_Type PRIMARY KEY CLUSTERED(Tax_Type_Id)
GO
alter table CapsPay.Pr_Tax_Type_Rate ADD Constraint PK_Pr_Tax_Type_Rate PRIMARY KEY CLUSTERED(Tax_Type_Rates_Id)
GO
alter table CapsPay.Pr_Vendor ADD Constraint PK_Pr_Vendor PRIMARY KEY CLUSTERED(Pr_Vendor_Id)
GO
alter table CapsPay.Ps_Deduction ADD Constraint PK_Ps_Deduction PRIMARY KEY CLUSTERED(Ps_Deduction_Id)
GO
alter table CapsPay.Ps_Eor_Tax ADD Constraint PK_Ps_Eor_Tax PRIMARY KEY CLUSTERED(Ps_Eor_Tax_Id)
GO
alter table CapsPay.Ps_Garnishment ADD Constraint PK_Ps_Garnishment PRIMARY KEY CLUSTERED(Ps_Garnishment_Id)
GO
alter table CapsPay.Ps_Gtn_Messages ADD Constraint PK_Ps_Gtn_Messages PRIMARY KEY CLUSTERED(Gtn_Messages_Id)
GO
alter table CapsPay.Ps_Pay_Sheet ADD Constraint PK_Ps_Pay_Sheet PRIMARY KEY CLUSTERED(Pay_Sheet_Id)
GO
alter table CapsPay.Ps_Payment ADD Constraint PK_Ps_Payment PRIMARY KEY CLUSTERED(Ps_Payment_Id)
GO
alter table CapsPay.Rp_Acaquery ADD Constraint PK_Rp_Acaquery PRIMARY KEY CLUSTERED(Rp_Acaquery_Id)
GO
alter table CapsPay.Rp_Category ADD Constraint PK_Rp_Category PRIMARY KEY CLUSTERED(Category_Id)
GO
alter table CapsPay.Rp_Param ADD Constraint PK_Rp_Param PRIMARY KEY CLUSTERED(Param_Id)
GO
alter table CapsPay.Rp_Print_Audit ADD Constraint PK_Rp_Print_Audit PRIMARY KEY CLUSTERED(Print_Audit_Id)
GO
alter table CapsPay.Rp_Report ADD Constraint PK_Rp_Report PRIMARY KEY CLUSTERED(Report_Id)
GO
alter table CapsPay.Rp_Report_Audit ADD Constraint PK_Rp_Report_Audit PRIMARY KEY CLUSTERED(Report_Audit_Id)
GO
alter table CapsPay.Rp_Report_Audit_Error ADD Constraint PK_Rp_Report_Audit_Error PRIMARY KEY CLUSTERED(Report_Audit_Error_Id)
GO
alter table CapsPay.Rp_Report_Category ADD Constraint PK_Rp_Report_Category PRIMARY KEY CLUSTERED(Report_Category_Id)
GO
alter table CapsPay.Rp_Report_Column ADD Constraint PK_Rp_Report_Column PRIMARY KEY CLUSTERED(Report_Column_Id)
GO
alter table CapsPay.Rp_Report_Group ADD Constraint PK_Rp_Report_Group PRIMARY KEY CLUSTERED(Report_Group_Id)
GO
alter table CapsPay.Rp_Report_Group_Detail ADD Constraint PK_Rp_Report_Group_Detail PRIMARY KEY CLUSTERED(Report_Group_Detail_Id)
GO
alter table CapsPay.Rp_Report_Group_Detail_Project ADD Constraint PK_Rp_Report_Group_Detail_Project PRIMARY KEY CLUSTERED(Report_Group_Detail_Project_Id)
GO
alter table CapsPay.Rp_Report_Param ADD Constraint PK_Rp_Report_Param PRIMARY KEY CLUSTERED(Report_Param_Id)
GO
alter table CapsPay.Rp_Report_Securable ADD Constraint PK_Rp_Report_Securable PRIMARY KEY CLUSTERED(Report_Securable_Id)
GO
alter table CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ADD Constraint PK_Sick_Time_Accrual_Caps_Weekly_Data PRIMARY KEY CLUSTERED(Accrual_Data_Id)
GO
alter table CapsPay.Sick_Time_Accrual_Processed_Data ADD Constraint PK_Sick_Time_Accrual_Processed_Data PRIMARY KEY CLUSTERED(Employee_Accrual_Id)
GO
alter table CapsPay.Sick_Time_Accrual_Processed_History_Data ADD Constraint PK_Sick_Time_Accrual_Processed_History_Data PRIMARY KEY CLUSTERED(Processeed_History_Id)
GO
alter table CapsPay.Sick_Time_Accrual_Rule ADD Constraint PK_Sick_Time_Accrual_Rule PRIMARY KEY CLUSTERED(Rule_Id)
GO
alter table CapsPay.Sick_Time_City_Zip_Code_Mapping ADD Constraint PK_Sick_Time_City_Zip_Code_Mapping PRIMARY KEY CLUSTERED(Sick_Time_City_Zip_Code_Mapping_Id)
GO
alter table CapsPay.Su_Hire_Location ADD Constraint PK_Su_Hire_Location PRIMARY KEY CLUSTERED(Hire_Location_Id)
GO
alter table CapsPay.Su_Holiday_Date ADD Constraint PK_Su_Holiday_Date PRIMARY KEY CLUSTERED(Holiday_Date_Id)
GO
alter table CapsPay.Su_Holiday_Def ADD Constraint PK_Su_Holiday_Def PRIMARY KEY CLUSTERED(Holiday_Def_Id)
GO
alter table CapsPay.Su_Location ADD Constraint PK_Su_Location PRIMARY KEY CLUSTERED(Location_Id)
GO
alter table CapsPay.Su_Lookup ADD Constraint PK_Su_Lookup PRIMARY KEY CLUSTERED(Lookup_Id)
GO
alter table CapsPay.Su_Minor_Trust ADD Constraint PK_Su_Minor_Trust PRIMARY KEY CLUSTERED(Minor_Trust_Id)
GO
alter table CapsPay.Su_Paytype_Mapping ADD Constraint PK_Su_Paytype_Mapping PRIMARY KEY CLUSTERED(Gross_Mapping_Id)
GO
alter table CapsPay.Su_Tax_Rate ADD Constraint PK_Su_Tax_Rate PRIMARY KEY CLUSTERED(Tax_Rate_Id)
GO
alter table CapsPay.Su_Text ADD Constraint PK_Su_Text PRIMARY KEY CLUSTERED(Text_Id)
GO
alter table CapsPay.Su_Tracking_Key_Set ADD Constraint PK_Su_Tracking_Key_Set PRIMARY KEY CLUSTERED(Tracking_Key_Set_Id)
GO
alter table CapsPay.Su_Versions ADD Constraint PK_Su_Versions PRIMARY KEY CLUSTERED(Version_Id)
GO
alter table CapsPay.Su_Work_Status ADD Constraint PK_Su_Work_Status PRIMARY KEY CLUSTERED(Work_Status_Id)
GO
alter table CapsPay.Su_Work_Zone ADD Constraint PK_Su_Work_Zone PRIMARY KEY CLUSTERED(Work_Zone_Id)
GO
alter table CapsPay.Sys_Iso_Country ADD Constraint PK_Sys_Iso_Country PRIMARY KEY CLUSTERED(Iso_Country_Id)
GO
alter table CapsPay.Sys_Printer ADD Constraint PK_Sys_Printer PRIMARY KEY CLUSTERED(Printer_Id)
GO
alter table CapsPay.Sys_Security_Question ADD Constraint PK_Sys_Security_Question PRIMARY KEY CLUSTERED(Security_Question_Id)
GO
alter table CapsPay.Sys_Security_Role ADD Constraint PK_Sys_Security_Role PRIMARY KEY CLUSTERED(Security_Role_Id)
GO
alter table CapsPay.Sys_Security_Role_Securable ADD Constraint PK_Sys_Security_Role_Securable PRIMARY KEY CLUSTERED(Sys_Security_Role_Securable_Id)
GO
alter table CapsPay.Sys_Security_Securable ADD Constraint PK_Sys_Security_Securable PRIMARY KEY CLUSTERED(Security_Securable_Id)
GO
alter table CapsPay.Sys_Security_User ADD Constraint PK_Sys_Security_User PRIMARY KEY CLUSTERED(Security_User_Id)
GO
alter table CapsPay.Sys_Security_User_History ADD Constraint PK_Sys_Security_User_History PRIMARY KEY CLUSTERED(Security_User_History_Id)
GO
alter table CapsPay.Sys_Security_User_Role ADD Constraint PK_Sys_Security_User_Role PRIMARY KEY CLUSTERED(Security_User_Role_Id)
GO
alter table CapsPay.Sys_System_Status ADD Constraint PK_Sys_System_Status PRIMARY KEY CLUSTERED(System_Status_Id)
GO
alter table CapsPay.Tc_Expense ADD Constraint PK_Tc_Expense PRIMARY KEY CLUSTERED(Timecard_Expense_Id)
GO
alter table CapsPay.Tc_Fringe ADD Constraint PK_Tc_Fringe PRIMARY KEY CLUSTERED(Tc_Fringe_Id)
GO
alter table CapsPay.Tc_Other_Pay ADD Constraint PK_Tc_Other_Pay PRIMARY KEY CLUSTERED(Timecard_Other_Pay_Id)
GO
alter table CapsPay.Tc_Timecard_Day ADD Constraint PK_Tc_Timecard_Day PRIMARY KEY CLUSTERED(Timecard_Day_Id)
GO
alter table CapsPay.Tc_Timecard_Day_Row ADD Constraint PK_Tc_Timecard_Day_Row PRIMARY KEY CLUSTERED(Timecard_Day_Row_Id)
GO
alter table CapsPay.Tc_Timecard_Deduction ADD Constraint PK_Tc_Timecard_Deduction PRIMARY KEY CLUSTERED(Timecard_Deduction_Id)
GO
alter table CapsPay.Tc_Timecard_Header ADD Constraint PK_Tc_Timecard_Header PRIMARY KEY CLUSTERED(Timecard_Header_Id)
GO

alter table CapsPay.Hg_Ot_Rule_Header ADD Constraint PK_Hg_Ot_Rule_Header PRIMARY KEY CLUSTERED(Ot_Rule_Header_Id)
GO
alter table CapsPay.Hg_Ot_Rule ADD Constraint PK_Hg_Ot_Rule PRIMARY KEY CLUSTERED(Ot_Rule_Id)
GO
alter table CapsPay.Hg_Ot_Rule_Detail ADD Constraint PK_Hg_Ot_Rule_Detail PRIMARY KEY CLUSTERED(Ot_Rule_Detail_Id)
GO
--alter table CapsPay.Cl_Project_Show ADD Constraint PK_Cl_Project_Show PRIMARY KEY CLUSTERED(Project_Show_Id)
--GO
alter table CapsPay.Pr_Tax_Limits ADD Constraint PK_Pr_Tax_Limits PRIMARY KEY CLUSTERED(Tax_Limit_Id)
GO
alter table CapsPay.Hg_Ot_Rule_Assignment ADD Constraint PK_Hg_Ot_Rule_Assignment PRIMARY KEY CLUSTERED(Ot_Rule_Assignment_Id)
GO
alter table CapsPay.Tc_Timecard_Punch ADD Constraint PK_Tc_Timecard_Punch PRIMARY KEY CLUSTERED(Timecard_Punch_Id)
GO

alter table CapsPay.Tc_Timecard_Msgs ADD Constraint PK_Tc_Timecard_Msgs PRIMARY KEY CLUSTERED(Message_Id)
GO
--alter table CapsPay.Cl_Project_Payfreq_Override ADD Constraint PK_Cl_Project_Payfreq_Override PRIMARY KEY CLUSTERED(Project_Id)
--GO
ALTER TABLE CapsPay.Tc_Timecard_Deduction_Alloc ADD CONSTRAINT PK_Tc_Timecard_Deduction_Alloc PRIMARY KEY CLUSTERED(Timecard_Deduction_Alloc_Id)
GO
ALTER TABLE CapsPay.Tc_Timecard_Expense_Alloc ADD CONSTRAINT PK_Tc_Timecard_Expense_Alloc PRIMARY KEY CLUSTERED(Timecard_Expense_Alloc_Id)
GO
ALTER TABLE CapsPay.Tc_Timecard_Gross_Alloc ADD CONSTRAINT PK_Tc_Timecard_Gross_Alloc PRIMARY KEY CLUSTERED(Timecard_Gross_Alloc_Id)
GO