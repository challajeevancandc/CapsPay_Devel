Alter table Aa_Bank Add Constraint PK_Aa_Bank Primary Key Clustered(Bank_Id)
GO
Alter table Aa_Bank_Check_Num Add Constraint PK_Aa_Bank_Check_Num Primary Key Clustered(Bank_Check_Num_Id)
GO
Alter table Aa_Bank_Check_Num_Audit Add Constraint PK_Aa_Bank_Check_Num_Audit Primary Key Clustered(Bank_Check_Num_Audit_Id)
GO
Alter table Aa_Employee_Type Add Constraint PK_Aa_Employee_Type Primary Key Clustered(Employee_Type_Id)
GO
Alter table Aa_Eor Add Constraint PK_Aa_Eor Primary Key Clustered(Eor_Id)
GO
Alter table Aa_Eor_Invoice_Num Add Constraint PK_Aa_Eor_Invoice_Num Primary Key Clustered(Eor_Invoice_Num_Id)
GO
Alter table aa_eor_state Add Constraint PK_aa_eor_state Primary Key Clustered(Aa_Eor_State_Id)
GO
Alter table Aa_Eor_Status Add Constraint PK_Aa_Eor_Status Primary Key Clustered(W2_Eor_Status_Id)
GO
Alter table Aa_Eor_Sui Add Constraint PK_Aa_Eor_Sui Primary Key Clustered(Eor_Sui_Id)
GO
Alter table Aa_Sequence Add Constraint PK_Aa_Sequence Primary Key Clustered(Sequence)
GO
Alter table Aa_Signatory Add Constraint PK_Aa_Signatory Primary Key Clustered(Signatory_Id)
GO
Alter table As_Day_Type_Code Add Constraint PK_As_Day_Type_Code Primary Key Clustered(Day_Type_Code)
GO
Alter table As_Expense_Assignment Add Constraint PK_As_Expense_Assignment Primary Key Clustered(Expense_Assignment_Id)
GO
Alter table As_Expense_Definition Add Constraint PK_As_Expense_Definition Primary Key Clustered(Expense_Definition_Id)
GO
Alter table As_Expense_Scale_Rate Add Constraint PK_As_Expense_Scale_Rate Primary Key Clustered(Expense_Scale_Rate_Id)
GO
Alter table As_Other_Pay_Assignment Add Constraint PK_As_Other_Pay_Assignment Primary Key Clustered(Other_Pay_Assignment_Id)
GO
Alter table As_Other_Pay_Definition Add Constraint PK_As_Other_Pay_Definition Primary Key Clustered(Other_Pay_Definition_Id)
GO
Alter table As_Other_Pay_Scale_Rate Add Constraint PK_As_Other_Pay_Scale_Rate Primary Key Clustered(Other_Pay_Scale_Rate_Id)
GO
Alter table Ax_Agent Add Constraint PK_Ax_Agent Primary Key Clustered(Agent_Id)
GO
Alter table Ax_Disk_Format Add Constraint PK_Ax_Disk_Format Primary Key Clustered(Disk_Format_Id)
GO
Alter table Ax_Office Add Constraint PK_Ax_Office Primary Key Clustered(Office_Id)
GO
Alter table Ax_Product_Line Add Constraint PK_Ax_Product_Line Primary Key Clustered(Product_Line_Id)
GO
Alter table ax_sales_person Add Constraint PK_ax_sales_person Primary Key Clustered(Sales_Person_Id)
GO
Alter table Ax_Union_Holiday Add Constraint PK_Ax_Union_Holiday Primary Key Clustered(Union_Holiday_Id)
GO
Alter table Ax_Union_Local Add Constraint PK_Ax_Union_Local Primary Key Clustered(Union_Local_Id)
GO
Alter table Ax_Work_Comp_Def Add Constraint PK_Ax_Work_Comp_Def Primary Key Clustered(Ax_Work_Comp_Def_Id)
GO
Alter table Ax_Work_Comp_Mapping Add Constraint PK_Ax_Work_Comp_Mapping Primary Key Clustered(Ax_Work_Comp_Mapping_Id)
GO
Alter table Cc_Acct_Type Add Constraint PK_Cc_Acct_Type Primary Key Clustered(Acct_Type_Id)
GO
Alter table Cc_Benefit_Group Add Constraint PK_Cc_Benefit_Group Primary Key Clustered(Benefit_Group_Id)
GO
Alter table Cc_Cat_Type Add Constraint PK_Cc_Cat_Type Primary Key Clustered(Cat_Type_Id)
GO
Alter table Cc_Cost_Code Add Constraint PK_Cc_Cost_Code Primary Key Clustered(Cost_Code_Id)
GO
Alter table Cc_Cost_Group Add Constraint PK_Cc_Cost_Group Primary Key Clustered(Cost_Group_Id)
GO
Alter table Cc_Cost_Group_Detail Add Constraint PK_Cc_Cost_Group_Detail Primary Key Clustered(Cost_Group_Detail_Id)
GO
Alter table Cc_Cost_Group_Overhead Add Constraint PK_Cc_Cost_Group_Overhead Primary Key Clustered(Cost_Overhead_Id)
GO
Alter table Cc_Overhead_Type Add Constraint PK_Cc_Overhead_Type Primary Key Clustered(Overhead_Type_Id)
GO
Alter table Cf_Fee_Class Add Constraint PK_Cf_Fee_Class Primary Key Clustered(Fee_Class_Id)
GO
Alter table Cf_Fee_Gl Add Constraint PK_Cf_Fee_Gl Primary Key Clustered(Fee_Gl_Id)
GO
Alter table Cf_Fee_Type Add Constraint PK_Cf_Fee_Type Primary Key Clustered(Fee_Type_Id)
GO
Alter table Cf_Fee_Wcomp Add Constraint PK_Cf_Fee_Wcomp Primary Key Clustered(Fee_Wcomp_Id)
GO
Alter table Cf_Wc_Code Add Constraint PK_Cf_Wc_Code Primary Key Clustered(Wc_Code_Id)
GO
Alter table Cf_Wc_Group Add Constraint PK_Cf_Wc_Group Primary Key Clustered(Wc_Group_Id)
GO
Alter table Cf_Wc_State Add Constraint PK_Cf_Wc_State Primary Key Clustered(Wc_State_Id)
GO
Alter table Cl_Client Add Constraint PK_Cl_Client Primary Key Clustered(Client_Id)
GO
Alter table Cl_Client_Benefit_Grp Add Constraint PK_Cl_Client_Benefit_Grp Primary Key Clustered(Client_Benefit_Grp_Id)
GO
Alter table Cl_Client_Billing_Contact Add Constraint PK_Cl_Client_Billing_Contact Primary Key Clustered(Client_Billing_Contact_Id)
GO
Alter table Cl_Client_Billing_Pool Add Constraint PK_Cl_Client_Billing_Pool Primary Key Clustered(Client_Billing_Pool_Id)
GO
Alter table Cl_Client_Contract Add Constraint PK_Cl_Client_Contract Primary Key Clustered(Client_Contract_Id)
GO
Alter table Cl_Client_Coordinators Add Constraint PK_Cl_Client_Coordinators Primary Key Clustered(Coordinator_Id)
GO
Alter table Cl_Client_Costcode_Mapping Add Constraint PK_Cl_Client_Costcode_Mapping Primary Key Clustered(Client_Costcode_Mapping_Id)
GO
Alter table Cl_Client_Fee Add Constraint PK_Cl_Client_Fee Primary Key Clustered(Client_Fee_Id)
GO
Alter table Cl_Client_Fee_Loc Add Constraint PK_Cl_Client_Fee_Loc Primary Key Clustered(Client_Fee_Loc_Id)
GO
Alter table Cl_Client_Ot_Prem_Mult Add Constraint PK_Cl_Client_Ot_Prem_Mult Primary Key Clustered(Client_Ot_Prem_Mult_Id)
GO
Alter table Cl_Client_Prod_Job_Num Add Constraint PK_Cl_Client_Prod_Job_Num Primary Key Clustered(Client_Prod_Job_Num_Id)
GO
Alter table Cl_Client_Salesperson Add Constraint PK_Cl_Client_Salesperson Primary Key Clustered(Client_Sales_Person_Id)
GO
Alter table Cl_Client_Sui Add Constraint PK_Cl_Client_Sui Primary Key Clustered(Client_Sui_Id)
GO
Alter table cl_client_venue_load_detail Add Constraint PK_cl_client_venue_load_detail Primary Key Clustered(Client_Venue_Load_Date_Id)
GO
Alter table Cl_Project Add Constraint PK_Cl_Project Primary Key Clustered(Project_Id)
GO
Alter table Cl_Project_Batch_Fee Add Constraint PK_Cl_Project_Batch_Fee Primary Key Clustered(Project_Batch_Fee_Id)
GO
Alter table Cl_Project_Benefit_Grp Add Constraint PK_Cl_Project_Benefit_Grp Primary Key Clustered(Project_Benefit_Grp_Id)
GO
Alter table Cl_Project_Contract Add Constraint PK_Cl_Project_Contract Primary Key Clustered(Project_Contract_Id)
GO
Alter table Cl_Project_Location Add Constraint PK_Cl_Project_Location Primary Key Clustered(Project_Location_Id)
GO
Alter table Cl_Project_Payfreq_Override Add Constraint PK_Cl_Project_Payfreq_Override Primary Key Clustered(Project_Id)
GO
Alter table Cl_Project_Show Add Constraint PK_Cl_Project_Show Primary Key Clustered(Cl_Project_Show_Id)
GO
Alter table Em_Employee Add Constraint PK_Em_Employee Primary Key Clustered(Employee_Id)
GO
Alter table Em_Occupation Add Constraint PK_Em_Occupation Primary Key Clustered(Occupation_Id)
GO
Alter table Em_Project_Employee Add Constraint PK_Em_Project_Employee Primary Key Clustered(Project_Employee_Id)
GO
Alter table Em_Project_Employee_Expense Add Constraint PK_Em_Project_Employee_Expense Primary Key Clustered(Project_Employee_Expense_Id)
GO
Alter table Eo_Eor_Employee Add Constraint PK_Eo_Eor_Employee Primary Key Clustered(Eor_Employee_Id)
GO
Alter table Eo_Eor_Employee_Address Add Constraint PK_Eo_Eor_Employee_Address Primary Key Clustered(Eor_Employee_Address_Id)
GO
Alter table Eo_Eor_Employee_Client_Rehire Add Constraint PK_Eo_Eor_Employee_Client_Rehire Primary Key Clustered(Eor_Employee_Client_Rehire_Id)
GO
Alter table Eo_Eor_Employee_Deduction Add Constraint PK_Eo_Eor_Employee_Deduction Primary Key Clustered(Eor_Employee_Deduction_Id)
GO
Alter table Eo_Eor_Employee_Garnishment Add Constraint PK_Eo_Eor_Employee_Garnishment Primary Key Clustered(Eor_Employee_Garnishment_Id)
GO
Alter table Eo_Eor_Employee_Garnishment_Credit Add Constraint PK_Eo_Eor_Employee_Garnishment_Credit Primary Key Clustered(Eor_Employee_Garnishment_Credit_Id)
GO
Alter table Eo_Eor_Employee_I9 Add Constraint PK_Eo_Eor_Employee_I9 Primary Key Clustered(Eor_Employee_I9_Id)
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund Add Constraint PK_Eo_Eor_Employee_Minor_Trust_Fund Primary Key Clustered(Eor_Employee_Minor_Trust_Fund_Id)
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit Add Constraint PK_Eo_Eor_Employee_Minor_Trust_Fund_Credit Primary Key Clustered(Eor_Employee_Minor_Trust_Fund_Credit_Id)
GO
Alter table Eo_Eor_Employee_Payment Add Constraint PK_Eo_Eor_Employee_Payment Primary Key Clustered(Eor_Employee_Payment_Id)
GO
Alter table Eo_Eor_Employee_W4_Fed Add Constraint PK_Eo_Eor_Employee_W4_Fed Primary Key Clustered(Eor_Employee_W4_Fed_Id)
GO
Alter table Eo_Eor_Employee_W4_State Add Constraint PK_Eo_Eor_Employee_W4_State Primary Key Clustered(Eor_Employee_W4_State_Id)
GO
Alter table Eo_Eor_Loan_Out_Corp Add Constraint PK_Eo_Eor_Loan_Out_Corp Primary Key Clustered(Eor_Loan_Out_Corp_Id)
GO
Alter table Eo_Eor_Loan_Out_Corp_State Add Constraint PK_Eo_Eor_Loan_Out_Corp_State Primary Key Clustered(Eor_Loan_Out_Corp_State_Id)
GO
Alter table Fr_Fringe_Line Add Constraint PK_Fr_Fringe_Line Primary Key Clustered(Fr_Fringe_Line_Id)
GO
Alter table Fr_Fringe_Line_Detail Add Constraint PK_Fr_Fringe_Line_Detail Primary Key Clustered(Fr_Fringe_Line_Detail_Id)
GO
Alter table Fr_Fringe_Mapping Add Constraint PK_Fr_Fringe_Mapping Primary Key Clustered(Fr_Fringe_Mapping_Id)
GO
Alter table Fr_Fringe_Rule Add Constraint PK_Fr_Fringe_Rule Primary Key Clustered(Fr_Fringe_Rule_Id)
GO
Alter table Fr_Fringe_Rule_Assignment Add Constraint PK_Fr_Fringe_Rule_Assignment Primary Key Clustered(Fr_Fringe_Rule_Assignment_Id)
GO
Alter table Fr_Fringe_Type Add Constraint PK_Fr_Fringe_Type Primary Key Clustered(Fr_Fringe_Type_Id)
GO
Alter table Hg_Change_Of_Day_Rule Add Constraint PK_Hg_Change_Of_Day_Rule Primary Key Clustered(Hg_Change_Of_Day_Rule_Id)
GO
Alter table Hg_Change_Of_Day_Rule_Assignment Add Constraint PK_Hg_Change_Of_Day_Rule_Assignment Primary Key Clustered(Hg_Change_Of_Day_Rule_Assignment_Id)
GO
Alter table Hg_Change_Of_Day_Rule_Detail Add Constraint PK_Hg_Change_Of_Day_Rule_Detail Primary Key Clustered(Hg_Change_Of_Day_Rule_Detail_Id)
GO
Alter table Hg_Consec_Day_Pay_Band Add Constraint PK_Hg_Consec_Day_Pay_Band Primary Key Clustered(Consec_Day_Pay_Band_Id)
GO
Alter table Hg_Consec_Day_Pay_Band_Detail Add Constraint PK_Hg_Consec_Day_Pay_Band_Detail Primary Key Clustered(Consec_Day_Pay_Band_Detail_Id)
GO
Alter table Hg_Consec_Day_Rule Add Constraint PK_Hg_Consec_Day_Rule Primary Key Clustered(Hg_Consec_Day_Rule_Id)
GO
Alter table Hg_Consec_Day_Rule_Assignment Add Constraint PK_Hg_Consec_Day_Rule_Assignment Primary Key Clustered(Hg_Consec_Day_Rule_Assignment_Id)
GO
Alter table Hg_Consec_Day_Rule_Detail Add Constraint PK_Hg_Consec_Day_Rule_Detail Primary Key Clustered(Hg_Consec_Day_Rule_Detail_Id)
GO
Alter table Hg_Contract Add Constraint PK_Hg_Contract Primary Key Clustered(Contract_Id)
GO
Alter table Hg_Contract_Hire_Location Add Constraint PK_Hg_Contract_Hire_Location Primary Key Clustered(Contract_Hire_Location_Id)
GO
Alter table Hg_Contract_Work_Location Add Constraint PK_Hg_Contract_Work_Location Primary Key Clustered(Contract_Work_Location_Id)
GO
Alter table Hg_Meal_Penalty Add Constraint PK_Hg_Meal_Penalty Primary Key Clustered(Meal_Penalty_Id)
GO
Alter table Hg_Meal_Penalty_Assignment Add Constraint PK_Hg_Meal_Penalty_Assignment Primary Key Clustered(Meal_Penalty_Assignment_Id)
GO
Alter table Hg_Meal_Penalty_Detail Add Constraint PK_Hg_Meal_Penalty_Detail Primary Key Clustered(Meal_Penalty_Detail_Id)
GO
Alter table Hg_Meal_Penalty_Meal Add Constraint PK_Hg_Meal_Penalty_Meal Primary Key Clustered(Meal_Penalty_Meal_Id)
GO
Alter table Hg_Min_Call_Assignment Add Constraint PK_Hg_Min_Call_Assignment Primary Key Clustered(Hg_Min_Call_Assignment_Id)
GO
Alter table Hg_Night_Premium Add Constraint PK_Hg_Night_Premium Primary Key Clustered(Night_Premium_Id)
GO
Alter table Hg_Night_Premium_Assignment Add Constraint PK_Hg_Night_Premium_Assignment Primary Key Clustered(Night_Premium_Assignment_Id)
GO
Alter table Hg_Night_Premium_Detail Add Constraint PK_Hg_Night_Premium_Detail Primary Key Clustered(Night_Premium_Detail_Id)
GO
Alter table hg_ot_rule Add Constraint PK_hg_ot_rule Primary Key Clustered(Hg_Ot_Rule_Id)
GO
Alter table hg_ot_rule_assignment Add Constraint PK_hg_ot_rule_assignment Primary Key Clustered(Hg_Ot_Rule_Assignment_Id)
GO
Alter table hg_ot_rule_detail Add Constraint PK_hg_ot_rule_detail Primary Key Clustered(Hg_Ot_Rule_Detail_Id)
GO
Alter table hg_ot_rule_header Add Constraint PK_hg_ot_rule_header Primary Key Clustered(Hg_Ot_Rule_Header_Id)
GO
Alter table Hg_Prod_Fee_Assignment Add Constraint PK_Hg_Prod_Fee_Assignment Primary Key Clustered(Prod_Fee_Assignment_Id)
GO
Alter table Hg_Rest_Violation_Rule Add Constraint PK_Hg_Rest_Violation_Rule Primary Key Clustered(Hg_Rest_Violation_Rule_Id)
GO
Alter table Hg_Rest_Violation_Rule_Assignment Add Constraint PK_Hg_Rest_Violation_Rule_Assignment Primary Key Clustered(Hg_Rest_Violation_Rule_Assignment_Id)
GO
Alter table Hg_Rest_Violation_Rule_Detail Add Constraint PK_Hg_Rest_Violation_Rule_Detail Primary Key Clustered(Hg_Rest_Violation_Rule_Detail_Id)
GO
Alter table Hg_Rule_Long_Day Add Constraint PK_Hg_Rule_Long_Day Primary Key Clustered(Rule_Long_Day_Id)
GO
Alter table Hg_Rule_Long_Day_Detail Add Constraint PK_Hg_Rule_Long_Day_Detail Primary Key Clustered(Rule_Long_Day_Detail_Id)
GO
Alter table Hg_Scale_Rate Add Constraint PK_Hg_Scale_Rate Primary Key Clustered(Scale_Rate_Id)
GO
Alter table Hg_Schedule Add Constraint PK_Hg_Schedule Primary Key Clustered(Schedule_Id)
GO
Alter table Hg_Schedule_Occupation Add Constraint PK_Hg_Schedule_Occupation Primary Key Clustered(Schedule_Occupation_Id)
GO
Alter table Hg_State_Min_Wage Add Constraint PK_Hg_State_Min_Wage Primary Key Clustered(State_Min_Wage_Id)
GO
Alter table Hg_Union_Contract Add Constraint PK_Hg_Union_Contract Primary Key Clustered(Union_Contract_Id)
GO
Alter table Hg_Union_Contract_Benefit_Group Add Constraint PK_Hg_Union_Contract_Benefit_Group Primary Key Clustered(Union_Contract_Benefit_Group_Id)
GO
Alter table Hg_Union_Contract_Deduction Add Constraint PK_Hg_Union_Contract_Deduction Primary Key Clustered(Union_Contract_Deduction_Id)
GO
Alter table Mpiphp_Qualifying_Period Add Constraint PK_Mpiphp_Qualifying_Period Primary Key Clustered(Qualifying_Period_Id)
GO
Alter table Pa_Batch Add Constraint PK_Pa_Batch Primary Key Clustered(Batch_Id)
GO
Alter table Pa_Batch_Am_Tran Add Constraint PK_Pa_Batch_Am_Tran Primary Key Clustered(Batch_Am_Tran_Id)
GO
Alter table Pa_Batch_Billing Add Constraint PK_Pa_Batch_Billing Primary Key Clustered(Batch_Billing_Id)
GO
Alter table Pa_Batch_Deduction Add Constraint PK_Pa_Batch_Deduction Primary Key Clustered(Batch_Deduction_Id)
GO
Alter table Pa_Batch_Defaults Add Constraint PK_Pa_Batch_Defaults Primary Key Clustered(Batch_Defaults_Id)
GO
Alter table Pa_Batch_Expense_Costcode_Mapping Add Constraint PK_Pa_Batch_Expense_Costcode_Mapping Primary Key Clustered(Batch_Expense_Costcode_Mapping_Id)
GO
Alter table Pa_Batch_Fee Add Constraint PK_Pa_Batch_Fee Primary Key Clustered(Batch_Fee_Id)
GO
Alter table Pa_Batch_Gross_Costcode_Mapping Add Constraint PK_Pa_Batch_Gross_Costcode_Mapping Primary Key Clustered(Batch_Gross_Costcode_Mapping_Id)
GO
Alter table Pa_Batch_Other_Pay_Costcode_Mapping Add Constraint PK_Pa_Batch_Other_Pay_Costcode_Mapping Primary Key Clustered(Batch_Other_Pay_Costcode_Mapping_Id)
GO
Alter table Pr_Deduction_Class Add Constraint PK_Pr_Deduction_Class Primary Key Clustered(Deduction_Class_Id)
GO
Alter table Pr_Deduction_Limit Add Constraint PK_Pr_Deduction_Limit Primary Key Clustered(Deduction_Limit_Id)
GO
Alter table Pr_Deduction_Type Add Constraint PK_Pr_Deduction_Type Primary Key Clustered(Deduction_Type_Id)
GO
Alter table Pr_Futa_Credit_Reduction Add Constraint PK_Pr_Futa_Credit_Reduction Primary Key Clustered(Futa_Credit_Reduction_Id)
GO
Alter table Pr_Futa_Credit_Reduction_Billing Add Constraint PK_Pr_Futa_Credit_Reduction_Billing Primary Key Clustered(Futa_Credit_Reduction_Billing_Id)
GO
Alter table Pr_Garnishment_Type Add Constraint PK_Pr_Garnishment_Type Primary Key Clustered(Garnishment_Type)
GO
Alter table Pr_Gl_Acct Add Constraint PK_Pr_Gl_Acct Primary Key Clustered(Glacct_Id)
GO
Alter table Pr_Invoice Add Constraint PK_Pr_Invoice Primary Key Clustered(Invoice_Id)
GO
Alter table Pr_Invoice_Group Add Constraint PK_Pr_Invoice_Group Primary Key Clustered(Invoice_Group_Id)
GO
Alter table Pr_Invoice_Messages Add Constraint PK_Pr_Invoice_Messages Primary Key Clustered(Invoice_Messages_Id)
GO
Alter table Pr_Invoice_Sheet Add Constraint PK_Pr_Invoice_Sheet Primary Key Clustered(Invoice_Sheet_Id)
GO
Alter table Pr_Pay_Type Add Constraint PK_Pr_Pay_Type Primary Key Clustered(Pay_Type_Id)
GO
Alter table Pr_Pay_Type_Fee_Class Add Constraint PK_Pr_Pay_Type_Fee_Class Primary Key Clustered(Pay_Type_Fee_Class_Id)
GO
Alter table Pr_Tax_Non_Symmetry Add Constraint PK_Pr_Tax_Non_Symmetry Primary Key Clustered(Tax_Non_Symmetry_Id)
GO
Alter table Pr_Tax_Non_Symmetry_Client Add Constraint PK_Pr_Tax_Non_Symmetry_Client Primary Key Clustered(Tax_Non_Symmetry_Client_Id)
GO
Alter table Pr_Tax_Non_Symmetry_Location Add Constraint PK_Pr_Tax_Non_Symmetry_Location Primary Key Clustered(Tax_Non_Symmetry_Location_Id)
GO
Alter table Pr_Tax_Payment Add Constraint PK_Pr_Tax_Payment Primary Key Clustered(Tax_Payment_Id)
GO
Alter table Pr_Tax_States Add Constraint PK_Pr_Tax_States Primary Key Clustered(State_Num)
GO
Alter table Pr_Tax_States_Non_Res_Cert Add Constraint PK_Pr_Tax_States_Non_Res_Cert Primary Key Clustered(Tax_State_Non_Res_Cert_Id)
GO
Alter table Pr_Tax_Type Add Constraint PK_Pr_Tax_Type Primary Key Clustered(Tax_Type_Id)
GO
Alter table Pr_Tax_Type_Rate Add Constraint PK_Pr_Tax_Type_Rate Primary Key Clustered(Tax_Type_Rates_Id)
GO
Alter table Pr_Vendor Add Constraint PK_Pr_Vendor Primary Key Clustered(Pr_Vendor_Id)
GO
Alter table Ps_Deduction Add Constraint PK_Ps_Deduction Primary Key Clustered(Ps_Deduction_Id)
GO
Alter table Ps_Eor_Tax Add Constraint PK_Ps_Eor_Tax Primary Key Clustered(Ps_Eor_Tax_Id)
GO
Alter table Ps_Garnishment Add Constraint PK_Ps_Garnishment Primary Key Clustered(Ps_Garnishment_Id)
GO
Alter table Ps_Gtn_Messages Add Constraint PK_Ps_Gtn_Messages Primary Key Clustered(Gtn_Messages_Id)
GO
Alter table Ps_Pay_Sheet Add Constraint PK_Ps_Pay_Sheet Primary Key Clustered(Pay_Sheet_Id)
GO
Alter table Ps_Payment Add Constraint PK_Ps_Payment Primary Key Clustered(Ps_Payment_Id)
GO
Alter table Rp_Acaquery Add Constraint PK_Rp_Acaquery Primary Key Clustered(Rp_Acaquery_Id)
GO
Alter table Rp_Category Add Constraint PK_Rp_Category Primary Key Clustered(Category_Id)
GO
Alter table Rp_Param Add Constraint PK_Rp_Param Primary Key Clustered(Param_Id)
GO
Alter table Rp_Print_Audit Add Constraint PK_Rp_Print_Audit Primary Key Clustered(Print_Audit_Id)
GO
Alter table Rp_Report Add Constraint PK_Rp_Report Primary Key Clustered(Report_Id)
GO
Alter table Rp_Report_Audit Add Constraint PK_Rp_Report_Audit Primary Key Clustered(Report_Audit_Id)
GO
Alter table Rp_Report_Audit_Error Add Constraint PK_Rp_Report_Audit_Error Primary Key Clustered(Report_Audit_Error_Id)
GO
Alter table Rp_Report_Category Add Constraint PK_Rp_Report_Category Primary Key Clustered(Report_Category_Id)
GO
Alter table Rp_Report_Column Add Constraint PK_Rp_Report_Column Primary Key Clustered(Report_Column_Id)
GO
Alter table Rp_Report_Group Add Constraint PK_Rp_Report_Group Primary Key Clustered(Report_Group_Id)
GO
Alter table Rp_Report_Group_Detail Add Constraint PK_Rp_Report_Group_Detail Primary Key Clustered(Report_Group_Detail_Id)
GO
Alter table Rp_Report_Group_Detail_Project Add Constraint PK_Rp_Report_Group_Detail_Project Primary Key Clustered(Report_Group_Detail_Project_Id)
GO
Alter table Rp_Report_Param Add Constraint PK_Rp_Report_Param Primary Key Clustered(Report_Param_Id)
GO
Alter table Rp_Report_Securable Add Constraint PK_Rp_Report_Securable Primary Key Clustered(Report_Securable_Id)
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data Add Constraint PK_Sick_Time_Accrual_Caps_Weekly_Data Primary Key Clustered(Accrual_Data_Id)
GO
Alter table Sick_Time_Accrual_Processed_Data Add Constraint PK_Sick_Time_Accrual_Processed_Data Primary Key Clustered(Employee_Accrual_Id)
GO
Alter table Sick_Time_Accrual_Processed_History_Data Add Constraint PK_Sick_Time_Accrual_Processed_History_Data Primary Key Clustered(Processeed_History_Id)
GO
Alter table Sick_Time_Accrual_Rule Add Constraint PK_Sick_Time_Accrual_Rule Primary Key Clustered(Rule_Id)
GO
Alter table Sick_Time_City_Zip_Code_Mapping Add Constraint PK_Sick_Time_City_Zip_Code_Mapping Primary Key Clustered(Sick_Time_City_Zip_Code_Mapping_Id)
GO
Alter table Su_Gross_Mapping Add Constraint PK_Su_Gross_Mapping Primary Key Clustered(Gross_Mapping_Id)
GO
Alter table Su_Holiday_Date Add Constraint PK_Su_Holiday_Date Primary Key Clustered(Holiday_Date_Id)
GO
Alter table Su_Holiday_Def Add Constraint PK_Su_Holiday_Def Primary Key Clustered(Holiday_Def_Id)
GO
Alter table Su_Location Add Constraint PK_Su_Location Primary Key Clustered(Location_Id)
GO
Alter table Su_Lookup Add Constraint PK_Su_Lookup Primary Key Clustered(Lookup_Id)
GO
Alter table Su_Minor_Trust Add Constraint PK_Su_Minor_Trust Primary Key Clustered(Minor_Trust_Id)
GO
Alter table Su_Tax_Rate Add Constraint PK_Su_Tax_Rate Primary Key Clustered(Tax_Rate_Id)
GO
Alter table Su_Text Add Constraint PK_Su_Text Primary Key Clustered(Text_Id)
GO
Alter table Su_Tracking_Key_Set Add Constraint PK_Su_Tracking_Key_Set Primary Key Clustered(Tracking_Key_Set_Id)
GO
Alter table Su_Union_Jurisdiction Add Constraint PK_Su_Union_Jurisdiction Primary Key Clustered(Union_Jurisdiction_Id)
GO
Alter table Su_Versions Add Constraint PK_Su_Versions Primary Key Clustered(Version_Id)
GO
Alter table Su_Work_Status Add Constraint PK_Su_Work_Status Primary Key Clustered(Work_Status_Id)
GO
Alter table Su_Work_Zone Add Constraint PK_Su_Work_Zone Primary Key Clustered(Work_Zone_Id)
GO
Alter table Sys_Iso_Country Add Constraint PK_Sys_Iso_Country Primary Key Clustered(Iso_Country_Id)
GO
Alter table Sys_Printer Add Constraint PK_Sys_Printer Primary Key Clustered(Printer_Id)
GO
Alter table Sys_Security_Question Add Constraint PK_Sys_Security_Question Primary Key Clustered(Security_Question_Id)
GO
Alter table Sys_Security_Role Add Constraint PK_Sys_Security_Role Primary Key Clustered(Security_Role_Id)
GO
Alter table Sys_Security_Role_Securable Add Constraint PK_Sys_Security_Role_Securable Primary Key Clustered(Sys_Security_Role_Securable_Id)
GO
Alter table Sys_Security_Securable Add Constraint PK_Sys_Security_Securable Primary Key Clustered(Security_Securable_Id)
GO
Alter table Sys_Security_User Add Constraint PK_Sys_Security_User Primary Key Clustered(Security_User_Id)
GO
Alter table Sys_Security_User_History Add Constraint PK_Sys_Security_User_History Primary Key Clustered(Security_User_History_Id)
GO
Alter table Sys_Security_User_Role Add Constraint PK_Sys_Security_User_Role Primary Key Clustered(Security_User_Role_Id)
GO
Alter table Sys_System_Status Add Constraint PK_Sys_System_Status Primary Key Clustered(System_Status_Id)
GO
Alter table Tc_Expense Add Constraint PK_Tc_Expense Primary Key Clustered(Timecard_Expense_Id)
GO
Alter table Tc_Fringe Add Constraint PK_Tc_Fringe Primary Key Clustered(Tc_Fringe_Id)
GO
Alter table Tc_Other_Pay Add Constraint PK_Tc_Other_Pay Primary Key Clustered(Timecard_Other_Pay_Id)
GO
Alter table Tc_Timecard_Billing Add Constraint PK_Tc_Timecard_Billing Primary Key Clustered(Timecard_Billing_Id)
GO
Alter table Tc_Timecard_Day Add Constraint PK_Tc_Timecard_Day Primary Key Clustered(Timecard_Day_Id)
GO
Alter table Tc_Timecard_Day_Row Add Constraint PK_Tc_Timecard_Day_Row Primary Key Clustered(Timecard_Day_Row_Id)
GO
Alter table Tc_Timecard_Deduction Add Constraint PK_Tc_Timecard_Deduction Primary Key Clustered(Timecard_Deduction_Id)
GO
Alter table Tc_Timecard_Gross Add Constraint PK_Tc_Timecard_Gross Primary Key Clustered(Timecard_Gross_Id)
GO
Alter table Tc_Timecard_Header Add Constraint PK_Tc_Timecard_Header Primary Key Clustered(Timecard_Header_Id)
GO
Alter table Tc_Timecard_Msgs Add Constraint PK_Tc_Timecard_Msgs Primary Key Clustered(Message_Id)
GO
Alter table Tc_Timecard_Punch Add Constraint PK_Tc_Timecard_Punch Primary Key Clustered(Timecard_Punch_Id)
GO