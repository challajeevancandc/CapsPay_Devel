Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Disbursement_Type DEFAULT(('B')) FOR Disbursement_Type
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Eor_Id DEFAULT(((0))) FOR Eor_Id
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Is_Ach_Offset DEFAULT(((0))) FOR Is_Ach_Offset
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Is_Ach_Zero_Debit DEFAULT(((0))) FOR Is_Ach_Zero_Debit
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Is_Auto_Dep_No DEFAULT(((0))) FOR Is_Auto_Dep_No
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Is_Share DEFAULT(((0))) FOR Is_Share
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Is_Use_Ap DEFAULT(((0))) FOR Is_Use_Ap
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Is_Use_Ar_So DEFAULT(((0))) FOR Is_Use_Ar_So
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Is_Use_Pr DEFAULT(((0))) FOR Is_Use_Pr
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Max_Comp DEFAULT(((0.0000))) FOR Max_Comp
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Max_Hand DEFAULT(((0.0000))) FOR Max_Hand
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Next_Batch DEFAULT(((0))) FOR Next_Batch
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Next_Comp DEFAULT(((0))) FOR Next_Comp
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Next_Dep_No DEFAULT(((0))) FOR Next_Dep_No
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Next_Hand DEFAULT(((0))) FOR Next_Hand
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Next_Trs_No DEFAULT(((0))) FOR Next_Trs_No
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Aa_Bank WITH NOCHECK Add Constraint DF_Aa_Bank_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Aa_Bank_Check_Num WITH NOCHECK Add Constraint DF_Aa_Bank_Check_Num_Next_Check_Num DEFAULT(((0))) FOR Next_Check_Num
GO
Alter table Aa_Bank_Check_Num_Audit WITH NOCHECK Add Constraint DF_Aa_Bank_Check_Num_Audit_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Display_Order DEFAULT(((0))) FOR Display_Order
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Employee_Type_Id DEFAULT(((0))) FOR Employee_Type_Id
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Allow_Fed_W4_Override DEFAULT(((0))) FOR Is_Allow_Fed_W4_Override
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Exempt_Fica DEFAULT(((0))) FOR Is_Exempt_Fica
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Exempt_Futa DEFAULT(((0))) FOR Is_Exempt_Futa
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Exempt_Fwt DEFAULT(((0))) FOR Is_Exempt_Fwt
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Exempt_Lwt DEFAULT(((0))) FOR Is_Exempt_Lwt
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Exempt_Medi DEFAULT(((0))) FOR Is_Exempt_Medi
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Exempt_Sdi DEFAULT(((0))) FOR Is_Exempt_Sdi
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Exempt_Suta DEFAULT(((0))) FOR Is_Exempt_Suta
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Exempt_Swt DEFAULT(((0))) FOR Is_Exempt_Swt
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Is_Symmetry_Nra DEFAULT(((0))) FOR Is_Symmetry_Nra
GO
Alter table Aa_Employee_Type WITH NOCHECK Add Constraint DF_Aa_Employee_Type_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Aa_Eor WITH NOCHECK Add Constraint DF_Aa_Eor_Is_Force_Sui_On_Res DEFAULT(((0))) FOR Is_Force_Sui_On_Res
GO
Alter table Aa_Eor_Sui WITH NOCHECK Add Constraint DF_Aa_Eor_Sui_Effective_Date DEFAULT(('2001-01-01')) FOR Effective_Date
GO
Alter table Aa_Eor_Sui WITH NOCHECK Add Constraint DF_Aa_Eor_Sui_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Aa_Eor_Sui WITH NOCHECK Add Constraint DF_Aa_Eor_Sui_Is_Include_Other_State_Sui_Wages_In_Ytd DEFAULT(((0))) FOR Is_Include_Other_State_Sui_Wages_In_Ytd
GO
Alter table Aa_Eor_Sui WITH NOCHECK Add Constraint DF_Aa_Eor_Sui_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Aa_Signatory WITH NOCHECK Add Constraint DF_Aa_Signatory_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Aa_Signatory WITH NOCHECK Add Constraint DF_Aa_Signatory_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table As_Expense_Definition WITH NOCHECK Add Constraint DF_As_Expense_Definition_Is_Fringeable DEFAULT(((0))) FOR Is_Fringeable
GO
Alter table As_Expense_Definition WITH NOCHECK Add Constraint DF_As_Expense_Definition_Is_Taxable DEFAULT(((0))) FOR Is_Taxable
GO
Alter table Ax_Agent WITH NOCHECK Add Constraint DF_Ax_Agent_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Ax_Agent WITH NOCHECK Add Constraint DF_Ax_Agent_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Ax_Agent WITH NOCHECK Add Constraint DF_Ax_Agent_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Ax_Product_Line WITH NOCHECK Add Constraint DF_Ax_Product_Line_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Ax_Product_Line WITH NOCHECK Add Constraint DF_Ax_Product_Line_Status DEFAULT(('A')) FOR Status
GO
Alter table Ax_Product_Line WITH NOCHECK Add Constraint DF_Ax_Product_Line_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Ax_Product_Line WITH NOCHECK Add Constraint DF_Ax_Product_Line_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table ax_sales_person WITH NOCHECK Add Constraint DF_ax_sales_person_Is_Active DEFAULT(((0))) FOR Is_Active
GO
Alter table ax_sales_person WITH NOCHECK Add Constraint DF_ax_sales_person_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table ax_sales_person WITH NOCHECK Add Constraint DF_ax_sales_person_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table ax_sales_person WITH NOCHECK Add Constraint DF_ax_sales_person_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Ax_Union_Local WITH NOCHECK Add Constraint DF_Ax_Union_Local_Is_Allow_Ot_Premium DEFAULT(((0))) FOR Is_Allow_Ot_Premium
GO
Alter table Ax_Union_Local WITH NOCHECK Add Constraint DF_Ax_Union_Local_Is_Non_Union DEFAULT(((0))) FOR Is_Non_Union
GO
Alter table Cc_Acct_Type WITH NOCHECK Add Constraint DF_Cc_Acct_Type_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cc_Acct_Type WITH NOCHECK Add Constraint DF_Cc_Acct_Type_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cc_Benefit_Group WITH NOCHECK Add Constraint DF_Cc_Benefit_Group_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cc_Benefit_Group WITH NOCHECK Add Constraint DF_Cc_Benefit_Group_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cc_Cat_Type WITH NOCHECK Add Constraint DF_Cc_Cat_Type_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cc_Cat_Type WITH NOCHECK Add Constraint DF_Cc_Cat_Type_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cc_Cost_Code WITH NOCHECK Add Constraint DF_Cc_Cost_Code_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cc_Cost_Code WITH NOCHECK Add Constraint DF_Cc_Cost_Code_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cc_Cost_Group WITH NOCHECK Add Constraint DF_Cc_Cost_Group_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cc_Cost_Group WITH NOCHECK Add Constraint DF_Cc_Cost_Group_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cc_Cost_Group_Detail WITH NOCHECK Add Constraint DF_Cc_Cost_Group_Detail_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cc_Cost_Group_Detail WITH NOCHECK Add Constraint DF_Cc_Cost_Group_Detail_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cc_Cost_Group_Overhead WITH NOCHECK Add Constraint DF_Cc_Cost_Group_Overhead_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cc_Cost_Group_Overhead WITH NOCHECK Add Constraint DF_Cc_Cost_Group_Overhead_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cc_Overhead_Type WITH NOCHECK Add Constraint DF_Cc_Overhead_Type_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cc_Overhead_Type WITH NOCHECK Add Constraint DF_Cc_Overhead_Type_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cf_Fee_Class WITH NOCHECK Add Constraint DF_Cf_Fee_Class_Is_Commission DEFAULT(((0))) FOR Is_Commission
GO
Alter table Cf_Fee_Class WITH NOCHECK Add Constraint DF_Cf_Fee_Class_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cf_Fee_Class WITH NOCHECK Add Constraint DF_Cf_Fee_Class_Is_Handle DEFAULT(((0))) FOR Is_Handle
GO
Alter table Cf_Fee_Class WITH NOCHECK Add Constraint DF_Cf_Fee_Class_Is_Pension DEFAULT(((0))) FOR Is_Pension
GO
Alter table Cf_Fee_Class WITH NOCHECK Add Constraint DF_Cf_Fee_Class_Is_Taxable DEFAULT(((0))) FOR Is_Taxable
GO
Alter table Cf_Fee_Class WITH NOCHECK Add Constraint DF_Cf_Fee_Class_Is_Wc DEFAULT(((0))) FOR Is_Wc
GO
Alter table Cf_Fee_Class WITH NOCHECK Add Constraint DF_Cf_Fee_Class_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cf_Fee_Gl WITH NOCHECK Add Constraint DF_Cf_Fee_Gl_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cf_Fee_Gl WITH NOCHECK Add Constraint DF_Cf_Fee_Gl_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Allow_For_Batch DEFAULT(((0))) FOR Is_Allow_For_Batch
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Based_On_Location DEFAULT(((0))) FOR Is_Based_On_Location
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Based_On_Wcomp DEFAULT(((0))) FOR Is_Based_On_Wcomp
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Calc_On_Expense_Nontaxable DEFAULT(((0))) FOR Is_Calc_On_Expense_Nontaxable
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Calc_On_Expense_Taxable DEFAULT(((0))) FOR Is_Calc_On_Expense_Taxable
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Calc_On_Fringes DEFAULT(((0))) FOR Is_Calc_On_Fringes
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Calc_On_Gross_Nontaxable DEFAULT(((0))) FOR Is_Calc_On_Gross_Nontaxable
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Calc_On_Gross_Taxable DEFAULT(((0))) FOR Is_Calc_On_Gross_Taxable
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Calc_On_Invoice_Total DEFAULT(((0))) FOR Is_Calc_On_Invoice_Total
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Calc_On_Taxes DEFAULT(((0))) FOR Is_Calc_On_Taxes
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Calc_On_Wcomp DEFAULT(((0))) FOR Is_Calc_On_Wcomp
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Exclude_Wcomp DEFAULT(((0))) FOR Is_Exclude_Wcomp
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Gl_Breakdown DEFAULT(((0))) FOR Is_Gl_Breakdown
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Is_Replace_Billing_Taxes DEFAULT(((0))) FOR Is_Replace_Billing_Taxes
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Status DEFAULT(('A')) FOR Status
GO
Alter table Cf_Fee_Type WITH NOCHECK Add Constraint DF_Cf_Fee_Type_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cf_Fee_Wcomp WITH NOCHECK Add Constraint DF_Cf_Fee_Wcomp_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cf_Fee_Wcomp WITH NOCHECK Add Constraint DF_Cf_Fee_Wcomp_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cf_Wc_Code WITH NOCHECK Add Constraint DF_Cf_Wc_Code_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cf_Wc_Code WITH NOCHECK Add Constraint DF_Cf_Wc_Code_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cf_Wc_Group WITH NOCHECK Add Constraint DF_Cf_Wc_Group_Exp_Ratio DEFAULT(((0.0000))) FOR Exp_Ratio
GO
Alter table Cf_Wc_Group WITH NOCHECK Add Constraint DF_Cf_Wc_Group_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Cf_Wc_Group WITH NOCHECK Add Constraint DF_Cf_Wc_Group_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cf_Wc_Group WITH NOCHECK Add Constraint DF_Cf_Wc_Group_Is_Exclude_Corp DEFAULT(((0))) FOR Is_Exclude_Corp
GO
Alter table Cf_Wc_Group WITH NOCHECK Add Constraint DF_Cf_Wc_Group_Is_Ot_Premium DEFAULT(((0))) FOR Is_Ot_Premium
GO
Alter table Cf_Wc_Group WITH NOCHECK Add Constraint DF_Cf_Wc_Group_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cf_Wc_State WITH NOCHECK Add Constraint DF_Cf_Wc_State_Effective_Date DEFAULT(('2010-01-01')) FOR Effective_Date
GO
Alter table Cf_Wc_State WITH NOCHECK Add Constraint DF_Cf_Wc_State_Is_Based_On_Hours DEFAULT(((0))) FOR Is_Based_On_Hours
GO
Alter table Cf_Wc_State WITH NOCHECK Add Constraint DF_Cf_Wc_State_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cf_Wc_State WITH NOCHECK Add Constraint DF_Cf_Wc_State_Is_Exclude_Corp DEFAULT(((0))) FOR Is_Exclude_Corp
GO
Alter table Cf_Wc_State WITH NOCHECK Add Constraint DF_Cf_Wc_State_Limit DEFAULT(((0.0000))) FOR Limit
GO
Alter table Cf_Wc_State WITH NOCHECK Add Constraint DF_Cf_Wc_State_Rate DEFAULT(((0.0000))) FOR Rate
GO
Alter table Cf_Wc_State WITH NOCHECK Add Constraint DF_Cf_Wc_State_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Calc_Fringes DEFAULT(((0))) FOR Calc_Fringes
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Allow_Client_Use DEFAULT(((0))) FOR Is_Allow_Client_Use
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Allow_Employee_Punches DEFAULT(((0))) FOR Is_Allow_Employee_Punches
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Calc_Taxes DEFAULT(((0))) FOR Is_Calc_Taxes
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Egnyte DEFAULT(((0))) FOR Is_Egnyte
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Force_No_Fringe_Calc DEFAULT(((0))) FOR Is_Force_No_Fringe_Calc
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Force_Sui_On_Res DEFAULT(((0))) FOR Is_Force_Sui_On_Res
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Force_Wc_On_Res DEFAULT(((0))) FOR Is_Force_Wc_On_Res
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_No_Bill_Futa_Cr DEFAULT(((0))) FOR Is_No_Bill_Futa_Cr
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_No_Billing_Cutoffs DEFAULT(((0))) FOR Is_No_Billing_Cutoffs
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Send_Check_To_Client DEFAULT(((0))) FOR Is_Send_Check_To_Client
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Sick_Time_Accrual DEFAULT(((1))) FOR Is_Sick_Time_Accrual
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Use_Costcode_Mapping DEFAULT(((0))) FOR Is_Use_Costcode_Mapping
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Wage_Base_Per_Client DEFAULT(((0))) FOR Is_Wage_Base_Per_Client
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Is_Wage_Base_Per_Project DEFAULT(((0))) FOR Is_Wage_Base_Per_Project
GO
Alter table Cl_Client WITH NOCHECK Add Constraint DF_Cl_Client_Max_Invoice_Amt DEFAULT(((0.00))) FOR Max_Invoice_Amt
GO
Alter table Cl_Client_Benefit_Grp WITH NOCHECK Add Constraint DF_Cl_Client_Benefit_Grp_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Client_Benefit_Grp WITH NOCHECK Add Constraint DF_Cl_Client_Benefit_Grp_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Client_Coordinators WITH NOCHECK Add Constraint DF_Cl_Client_Coordinators_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Client_Fee WITH NOCHECK Add Constraint DF_Cl_Client_Fee_Is_Default DEFAULT(((0))) FOR Is_Default
GO
Alter table Cl_Client_Fee WITH NOCHECK Add Constraint DF_Cl_Client_Fee_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Client_Fee WITH NOCHECK Add Constraint DF_Cl_Client_Fee_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Client_Fee WITH NOCHECK Add Constraint DF_Cl_Client_Fee_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Cl_Client_Fee_Loc WITH NOCHECK Add Constraint DF_Cl_Client_Fee_Loc_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Client_Fee_Loc WITH NOCHECK Add Constraint DF_Cl_Client_Fee_Loc_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Client_Prod_Job_Num WITH NOCHECK Add Constraint DF_Cl_Client_Prod_Job_Num_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Client_Prod_Job_Num WITH NOCHECK Add Constraint DF_Cl_Client_Prod_Job_Num_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Client_Salesperson WITH NOCHECK Add Constraint DF_Cl_Client_Salesperson_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Client_Salesperson WITH NOCHECK Add Constraint DF_Cl_Client_Salesperson_Rate_Year_1 DEFAULT(((0.0000))) FOR Rate_Year_1
GO
Alter table Cl_Client_Salesperson WITH NOCHECK Add Constraint DF_Cl_Client_Salesperson_Rate_Year_2 DEFAULT(((0.0000))) FOR Rate_Year_2
GO
Alter table Cl_Client_Salesperson WITH NOCHECK Add Constraint DF_Cl_Client_Salesperson_Rate_Year_3 DEFAULT(((0.0000))) FOR Rate_Year_3
GO
Alter table Cl_Client_Salesperson WITH NOCHECK Add Constraint DF_Cl_Client_Salesperson_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Client_Salesperson WITH NOCHECK Add Constraint DF_Cl_Client_Salesperson_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Cl_Client_Sui WITH NOCHECK Add Constraint DF_Cl_Client_Sui_Effective_Date DEFAULT(('2001-01-01')) FOR Effective_Date
GO
Alter table Cl_Client_Sui WITH NOCHECK Add Constraint DF_Cl_Client_Sui_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Client_Sui WITH NOCHECK Add Constraint DF_Cl_Client_Sui_Is_Include_Other_State_Sui_Wages_In_Ytd DEFAULT(((0))) FOR Is_Include_Other_State_Sui_Wages_In_Ytd
GO
Alter table Cl_Client_Sui WITH NOCHECK Add Constraint DF_Cl_Client_Sui_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Cfwt_Exempt DEFAULT(((0))) FOR Is_Cfwt_Exempt
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Email_Reports_To_Client DEFAULT(((0))) FOR Is_Email_Reports_To_Client
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Internal_Use DEFAULT(((0))) FOR Is_Internal_Use
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_No_Billing_Cutoffs DEFAULT(((0))) FOR Is_No_Billing_Cutoffs
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Option_To_Waive_Mp DEFAULT(((0))) FOR Is_Option_To_Waive_Mp
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Send_Check_To_Client DEFAULT(((0))) FOR Is_Send_Check_To_Client
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Session DEFAULT(((1))) FOR Is_Session
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Sick_Time_Accrual DEFAULT(((1))) FOR Is_Sick_Time_Accrual
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Travel_At_Ot_Prem_Rate DEFAULT(((0))) FOR Is_Travel_At_Ot_Prem_Rate
GO
Alter table Cl_Project WITH NOCHECK Add Constraint DF_Cl_Project_Is_Use_Costcode_Mapping DEFAULT(((0))) FOR Is_Use_Costcode_Mapping
GO
Alter table Cl_Project_Batch_Fee WITH NOCHECK Add Constraint DF_Cl_Project_Batch_Fee_Is_Default DEFAULT(((0))) FOR Is_Default
GO
Alter table Cl_Project_Batch_Fee WITH NOCHECK Add Constraint DF_Cl_Project_Batch_Fee_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Project_Batch_Fee WITH NOCHECK Add Constraint DF_Cl_Project_Batch_Fee_Is_Flat_Fee_For_Batch DEFAULT(((0))) FOR Is_Flat_Fee_For_Batch
GO
Alter table Cl_Project_Batch_Fee WITH NOCHECK Add Constraint DF_Cl_Project_Batch_Fee_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Project_Batch_Fee WITH NOCHECK Add Constraint DF_Cl_Project_Batch_Fee_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Cl_Project_Benefit_Grp WITH NOCHECK Add Constraint DF_Cl_Project_Benefit_Grp_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Cl_Project_Benefit_Grp WITH NOCHECK Add Constraint DF_Cl_Project_Benefit_Grp_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Cl_Project_Payfreq_Override WITH NOCHECK Add Constraint DF_Cl_Project_Payfreq_Override_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Em_Occupation WITH NOCHECK Add Constraint DF_Em_Occupation_Is_Pay_Premium_Ot DEFAULT(((0))) FOR Is_Pay_Premium_Ot
GO
Alter table Em_Occupation WITH NOCHECK Add Constraint DF_Em_Occupation_Ot_Premium_Based_On DEFAULT(((0.0000))) FOR Ot_Premium_Based_On
GO
Alter table Em_Project_Employee WITH NOCHECK Add Constraint DF_Em_Project_Employee_Accrual_Paid_Unworked_Hol DEFAULT(((0.00))) FOR Accrual_Paid_Unworked_Hol
GO
Alter table Em_Project_Employee WITH NOCHECK Add Constraint DF_Em_Project_Employee_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Em_Project_Employee_Expense WITH NOCHECK Add Constraint DF_Em_Project_Employee_Expense_Expense_Rate DEFAULT(((1.0000))) FOR Expense_Rate
GO
Alter table Eo_Eor_Employee WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Is_Direct_Deposit DEFAULT(((0))) FOR Is_Direct_Deposit
GO
Alter table Eo_Eor_Employee WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Is_Expense_On_Sep_Check DEFAULT(((0))) FOR Is_Expense_On_Sep_Check
GO
Alter table Eo_Eor_Employee WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Is_Pay_To_Agent DEFAULT(((0))) FOR Is_Pay_To_Agent
GO
Alter table Eo_Eor_Employee WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_Address WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Address_Country DEFAULT(('US')) FOR Country
GO
Alter table Eo_Eor_Employee_Address WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Address_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_Address WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Address_Is_Mailing_Active DEFAULT(((0))) FOR Is_Mailing_Active
GO
Alter table Eo_Eor_Employee_Address WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Address_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_Client_Rehire WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Client_Rehire_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Cap_Check_Amt DEFAULT(((0.00))) FOR Cap_Check_Amt
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Cap_Lifetime_Amt DEFAULT(((0.00))) FOR Cap_Lifetime_Amt
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Cap_Month_Amt DEFAULT(((0.00))) FOR Cap_Month_Amt
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Cap_Work_Period_Amt DEFAULT(((0.00))) FOR Cap_Work_Period_Amt
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Cap_Ytd_Amt DEFAULT(((0.00))) FOR Cap_Ytd_Amt
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Cap_Ytd_Catchup_Amt DEFAULT(((0.00))) FOR Cap_Ytd_Catchup_Amt
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Emp_Match_Amt DEFAULT(((0.00))) FOR Emp_Match_Amt
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Emp_Match_Pct DEFAULT(((0.0000))) FOR Emp_Match_Pct
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Is_Billable_Deduction DEFAULT(((0))) FOR Is_Billable_Deduction
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Net_Check_Min DEFAULT(((0.00))) FOR Net_Check_Min
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Priority DEFAULT(((10))) FOR Priority
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_Deduction WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Deduction_Zero_Net DEFAULT(((0))) FOR Zero_Net
GO
Alter table Eo_Eor_Employee_Garnishment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Garnishment_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Eo_Eor_Employee_Garnishment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Garnishment_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_Garnishment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Garnishment_Priority DEFAULT(((10))) FOR Priority
GO
Alter table Eo_Eor_Employee_Garnishment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Garnishment_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_Garnishment_Credit WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Garnishment_Credit_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_Garnishment_Credit WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Garnishment_Credit_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_I9 WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_I9_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_I9 WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_I9_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Minor_Trust_Fund_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Minor_Trust_Fund_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Minor_Trust_Fund_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Minor_Trust_Fund_Credit_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_Minor_Trust_Fund_Credit WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Minor_Trust_Fund_Credit_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_Payment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Payment_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_Payment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Payment_Is_Paperless_Check_Stub DEFAULT(((0))) FOR Is_Paperless_Check_Stub
GO
Alter table Eo_Eor_Employee_Payment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Payment_Limit_Amount DEFAULT(((0.00))) FOR Limit_Amount
GO
Alter table Eo_Eor_Employee_Payment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Payment_Sequence DEFAULT(((0))) FOR Sequence
GO
Alter table Eo_Eor_Employee_Payment WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_Payment_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_W4_Fed WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_Fed_Additional_Wh DEFAULT(((0.00))) FOR Additional_Wh
GO
Alter table Eo_Eor_Employee_W4_Fed WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_Fed_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_W4_Fed WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_Fed_Is_Fwt_Exempt DEFAULT(((0))) FOR Is_Fwt_Exempt
GO
Alter table Eo_Eor_Employee_W4_Fed WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_Fed_Is_Irs_Status_Lock DEFAULT(((0))) FOR Is_Irs_Status_Lock
GO
Alter table Eo_Eor_Employee_W4_Fed WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_Fed_Is_Specify_Sui_State DEFAULT(((0))) FOR Is_Specify_Sui_State
GO
Alter table Eo_Eor_Employee_W4_Fed WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_Fed_Is_Sui_Res_State DEFAULT(((0))) FOR Is_Sui_Res_State
GO
Alter table Eo_Eor_Employee_W4_Fed WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_Fed_Num_Allowances DEFAULT(((0))) FOR Num_Allowances
GO
Alter table Eo_Eor_Employee_W4_Fed WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_Fed_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Employee_W4_State WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_State_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Eo_Eor_Employee_W4_State WITH NOCHECK Add Constraint DF_Eo_Eor_Employee_W4_State_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Eo_Eor_Loan_Out_Corp_State WITH NOCHECK Add Constraint DF_Eo_Eor_Loan_Out_Corp_State_Status DEFAULT(('ACT')) FOR Status
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Bill_To_Client DEFAULT(((0))) FOR Is_Bill_To_Client
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Incl_Gross DEFAULT(((1))) FOR Is_Incl_Gross
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Incl_Holiday DEFAULT(((0))) FOR Is_Incl_Holiday
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Incl_Idle_Day DEFAULT(((0))) FOR Is_Incl_Idle_Day
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Incl_Travel_Day DEFAULT(((0))) FOR Is_Incl_Travel_Day
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Incl_Vacation DEFAULT(((0))) FOR Is_Incl_Vacation
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Include_Expenses DEFAULT(((0))) FOR Is_Include_Expenses
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Include_Ld DEFAULT(((0))) FOR Is_Include_Ld
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Include_Mp DEFAULT(((0))) FOR Is_Include_Mp
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Include_Np DEFAULT(((0))) FOR Is_Include_Np
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Include_Pf DEFAULT(((0))) FOR Is_Include_Pf
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Include_Rv DEFAULT(((0))) FOR Is_Include_Rv
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Pay_To_Employee DEFAULT(((0))) FOR Is_Pay_To_Employee
GO
Alter table Fr_Fringe_Line WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Is_Send_To_Am DEFAULT(((0))) FOR Is_Send_To_Am
GO
Alter table Fr_Fringe_Line_Detail WITH NOCHECK Add Constraint DF_Fr_Fringe_Line_Detail_Max_Units_Daily DEFAULT(((0.0000))) FOR Max_Units_Daily
GO
Alter table Fr_Fringe_Type WITH NOCHECK Add Constraint DF_Fr_Fringe_Type_Calc_Order DEFAULT(((0))) FOR Calc_Order
GO
Alter table Fr_Fringe_Type WITH NOCHECK Add Constraint DF_Fr_Fringe_Type_Is_401K DEFAULT(((0))) FOR Is_401K
GO
Alter table Fr_Fringe_Type WITH NOCHECK Add Constraint DF_Fr_Fringe_Type_Is_Annuity DEFAULT(((0))) FOR Is_Annuity
GO
Alter table Fr_Fringe_Type WITH NOCHECK Add Constraint DF_Fr_Fringe_Type_Is_Holiday DEFAULT(((0))) FOR Is_Holiday
GO
Alter table Fr_Fringe_Type WITH NOCHECK Add Constraint DF_Fr_Fringe_Type_Is_Pension DEFAULT(((0))) FOR Is_Pension
GO
Alter table Fr_Fringe_Type WITH NOCHECK Add Constraint DF_Fr_Fringe_Type_Is_Vacation DEFAULT(((0))) FOR Is_Vacation
GO
Alter table Fr_Fringe_Type WITH NOCHECK Add Constraint DF_Fr_Fringe_Type_Is_Welfare DEFAULT(((0))) FOR Is_Welfare
GO
Alter table Hg_Consec_Day_Pay_Band_Detail WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Pay_Band_Detail_Band_Repeat_Count DEFAULT(((0))) FOR Band_Repeat_Count
GO
Alter table Hg_Consec_Day_Pay_Band_Detail WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Pay_Band_Detail_Elapsed_Hrs DEFAULT(((0.00))) FOR Elapsed_Hrs
GO
Alter table Hg_Consec_Day_Rule WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Rule_Is_Must_Be_Day_1_5 DEFAULT(((0))) FOR Is_Must_Be_Day_1_5
GO
Alter table Hg_Consec_Day_Rule WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Rule_Is_Must_Work_After DEFAULT(((0))) FOR Is_Must_Work_After
GO
Alter table Hg_Consec_Day_Rule WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Rule_Is_Work DEFAULT(((0))) FOR Is_Work
GO
Alter table Hg_Consec_Day_Rule WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Rule_Must_Work_Before DEFAULT(((0))) FOR Must_Work_Before
GO
Alter table Hg_Consec_Day_Rule WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Rule_Rounding_Mins DEFAULT(((0))) FOR Rounding_Mins
GO
Alter table Hg_Consec_Day_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Rule_Detail_Is_Include_Day_In_Wkly_Guar DEFAULT(((0))) FOR Is_Include_Day_In_Wkly_Guar
GO
Alter table Hg_Consec_Day_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Consec_Day_Rule_Detail_Ot_Premium DEFAULT(((0.000000))) FOR Ot_Premium
GO
Alter table Hg_Contract WITH NOCHECK Add Constraint DF_Hg_Contract_Calc_Fringes DEFAULT(((0))) FOR Calc_Fringes
GO
Alter table Hg_Contract WITH NOCHECK Add Constraint DF_Hg_Contract_Is_Half_Day_Allowed DEFAULT(((1))) FOR Is_Half_Day_Allowed
GO
Alter table Hg_Contract WITH NOCHECK Add Constraint DF_Hg_Contract_Is_Hide_Drive_Time DEFAULT(((0))) FOR Is_Hide_Drive_Time
GO
Alter table Hg_Contract WITH NOCHECK Add Constraint DF_Hg_Contract_Is_Hire_Locations_Not_Required DEFAULT(((0))) FOR Is_Hire_Locations_Not_Required
GO
Alter table Hg_Contract WITH NOCHECK Add Constraint DF_Hg_Contract_Is_Non_Union DEFAULT(((0))) FOR Is_Non_Union
GO
Alter table Hg_Contract WITH NOCHECK Add Constraint DF_Hg_Contract_Is_Same_Bump_On_Premium_Day DEFAULT(((0))) FOR Is_Same_Bump_On_Premium_Day
GO
Alter table Hg_Contract WITH NOCHECK Add Constraint DF_Hg_Contract_Time_Rounding_Day_Mins DEFAULT(((0))) FOR Time_Rounding_Day_Mins
GO
Alter table Hg_Contract WITH NOCHECK Add Constraint DF_Hg_Contract_Time_Rounding_Punch_Mins DEFAULT(((0))) FOR Time_Rounding_Punch_Mins
GO
Alter table Hg_Meal_Penalty_Detail WITH NOCHECK Add Constraint DF_Hg_Meal_Penalty_Detail_Incl_Mkup_Am DEFAULT(((0))) FOR Incl_Mkup_Am
GO
Alter table Hg_Meal_Penalty_Detail WITH NOCHECK Add Constraint DF_Hg_Meal_Penalty_Detail_Incl_Mkup_Pm DEFAULT(((0))) FOR Incl_Mkup_Pm
GO
Alter table Hg_Meal_Penalty_Detail WITH NOCHECK Add Constraint DF_Hg_Meal_Penalty_Detail_Is_Incl_Travel_Am DEFAULT(((0))) FOR Is_Incl_Travel_Am
GO
Alter table Hg_Meal_Penalty_Detail WITH NOCHECK Add Constraint DF_Hg_Meal_Penalty_Detail_Is_Incl_Travel_Pm DEFAULT(((0))) FOR Is_Incl_Travel_Pm
GO
Alter table Hg_Meal_Penalty_Detail WITH NOCHECK Add Constraint DF_Hg_Meal_Penalty_Detail_Is_Meals_Nd DEFAULT(((0))) FOR Is_Meals_Nd
GO
Alter table Hg_Meal_Penalty_Detail WITH NOCHECK Add Constraint DF_Hg_Meal_Penalty_Detail_Is_Subtract_Meal_In_Gold_Time DEFAULT(((1))) FOR Is_Subtract_Meal_In_Gold_Time
GO
Alter table Hg_Meal_Penalty_Detail WITH NOCHECK Add Constraint DF_Hg_Meal_Penalty_Detail_Max_Meals_With_Penalty DEFAULT(((0))) FOR Max_Meals_With_Penalty
GO
Alter table Hg_Min_Call_Assignment WITH NOCHECK Add Constraint DF_Hg_Min_Call_Assignment_Rpv_Min_Call_Hours DEFAULT(((0.00))) FOR Rpv_Min_Call_Hours
GO
Alter table Hg_Min_Call_Assignment WITH NOCHECK Add Constraint DF_Hg_Min_Call_Assignment_Rpv_Min_Call_Mult DEFAULT(((0))) FOR Rpv_Min_Call_Mult
GO
Alter table Hg_Night_Premium_Detail WITH NOCHECK Add Constraint DF_Hg_Night_Premium_Detail_Incl_Mkup_Am DEFAULT(((0))) FOR Incl_Mkup_Am
GO
Alter table Hg_Night_Premium_Detail WITH NOCHECK Add Constraint DF_Hg_Night_Premium_Detail_Incl_Mkup_Pm DEFAULT(((0))) FOR Incl_Mkup_Pm
GO
Alter table Hg_Night_Premium_Detail WITH NOCHECK Add Constraint DF_Hg_Night_Premium_Detail_Is_Incl_Travel_Am DEFAULT(((0))) FOR Is_Incl_Travel_Am
GO
Alter table Hg_Night_Premium_Detail WITH NOCHECK Add Constraint DF_Hg_Night_Premium_Detail_Is_Incl_Travel_Pm DEFAULT(((0))) FOR Is_Incl_Travel_Pm
GO
Alter table Hg_Night_Premium_Detail WITH NOCHECK Add Constraint DF_Hg_Night_Premium_Detail_Is_Pay_At_1X_Only DEFAULT(((0))) FOR Is_Pay_At_1X_Only
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_Has_Multi_Gold_Time_Rule DEFAULT(((0))) FOR Has_Multi_Gold_Time_Rule
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_Ot_Premium DEFAULT(((0.000000))) FOR Ot_Premium
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_R1_100X DEFAULT(((0.00))) FOR R1_100X
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_R2_150X DEFAULT(((0.00))) FOR R2_150X
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_R3_200X DEFAULT(((0.00))) FOR R3_200X
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_R4_Hours DEFAULT(((0.00))) FOR R4_Hours
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_R5_Hours DEFAULT(((0.00))) FOR R5_Hours
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_R6_Hours DEFAULT(((0.00))) FOR R6_Hours
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_R7_Hours DEFAULT(((0.00))) FOR R7_Hours
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_R8_Hours DEFAULT(((0.00))) FOR R8_Hours
GO
Alter table hg_ot_rule_detail WITH NOCHECK Add Constraint DF_hg_ot_rule_detail_Short_Week_Proration_Percent DEFAULT(((0.000000))) FOR Short_Week_Proration_Percent
GO
Alter table hg_ot_rule_header WITH NOCHECK Add Constraint DF_hg_ot_rule_header_Is_Prev_Wk_Consec_Days DEFAULT(((0))) FOR Is_Prev_Wk_Consec_Days
GO
Alter table hg_ot_rule_header WITH NOCHECK Add Constraint DF_hg_ot_rule_header_Is_Sunday_Is_Day_7 DEFAULT(((0))) FOR Is_Sunday_Is_Day_7
GO
Alter table hg_ot_rule_header WITH NOCHECK Add Constraint DF_hg_ot_rule_header_Is_Wk_Tot_Include_Travel DEFAULT(((0))) FOR Is_Wk_Tot_Include_Travel
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Am_Adjustment_Hrs DEFAULT(((0.00))) FOR Am_Adjustment_Hrs
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Incl_Mkup_Am DEFAULT(((0))) FOR Incl_Mkup_Am
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Incl_Mkup_Pm DEFAULT(((0))) FOR Incl_Mkup_Pm
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Is_Allow_Overrides DEFAULT(((0))) FOR Is_Allow_Overrides
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Is_Calc_On_Elapsed DEFAULT(((0))) FOR Is_Calc_On_Elapsed
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Is_Incl_Travel_Am DEFAULT(((0))) FOR Is_Incl_Travel_Am
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Is_Incl_Travel_Pm DEFAULT(((0))) FOR Is_Incl_Travel_Pm
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Is_Multi_Band DEFAULT(((0))) FOR Is_Multi_Band
GO
Alter table Hg_Rest_Violation_Rule_Detail WITH NOCHECK Add Constraint DF_Hg_Rest_Violation_Rule_Detail_Pm_Adjustment_Hrs DEFAULT(((0.00))) FOR Pm_Adjustment_Hrs
GO
Alter table Hg_Scale_Rate WITH NOCHECK Add Constraint DF_Hg_Scale_Rate_Hourly_Scale_Ot_Rate DEFAULT(((0.00))) FOR Hourly_Scale_Ot_Rate
GO
Alter table Hg_Scale_Rate WITH NOCHECK Add Constraint DF_Hg_Scale_Rate_Scale_Prod_Fee DEFAULT(((0.00))) FOR Scale_Prod_Fee
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Distant_Guarantee_Days DEFAULT(((0))) FOR Distant_Guarantee_Days
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Distant_Guarantee_Hrs DEFAULT(((0.00))) FOR Distant_Guarantee_Hrs
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Disallow_Hourly_Guarantee DEFAULT(((0))) FOR Is_Disallow_Hourly_Guarantee
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Disallow_Pay_Daily DEFAULT(((0))) FOR Is_Disallow_Pay_Daily
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Disallow_Pay_Hourly DEFAULT(((0))) FOR Is_Disallow_Pay_Hourly
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Disallow_Pay_Weekly DEFAULT(((0))) FOR Is_Disallow_Pay_Weekly
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Hide_Drive_Time DEFAULT(((0))) FOR Is_Hide_Drive_Time
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Hide_Guarantee_Hrs DEFAULT(((0))) FOR Is_Hide_Guarantee_Hrs
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_On_Call_Pay_Gold_Ot_Only DEFAULT(((0))) FOR Is_On_Call_Pay_Gold_Ot_Only
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_On_Call_Pay_Ld DEFAULT(((0))) FOR Is_On_Call_Pay_Ld
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_On_Call_Pay_Mp DEFAULT(((0))) FOR Is_On_Call_Pay_Mp
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_On_Call_Pay_Rv DEFAULT(((0))) FOR Is_On_Call_Pay_Rv
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_On_Call_Pay_Same_As_Non_Exempt DEFAULT(((0))) FOR Is_On_Call_Pay_Same_As_Non_Exempt
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Pay_Prod_Fee DEFAULT(((0))) FOR Is_Pay_Prod_Fee
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Pay_Short_Week_Studio DEFAULT(((0))) FOR Is_Pay_Short_Week_Studio
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Scale_Ot_Ind DEFAULT(((0))) FOR Is_Scale_Ot_Ind
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Is_Weekly_Ot DEFAULT(((0))) FOR Is_Weekly_Ot
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_Max_Mult_When_Ot_Cap_Reached DEFAULT(((0.00))) FOR Max_Mult_When_Ot_Cap_Reached
GO
Alter table Hg_Schedule WITH NOCHECK Add Constraint DF_Hg_Schedule_On_Call_Pay_Np DEFAULT(((0))) FOR On_Call_Pay_Np
GO
Alter table Hg_Schedule_Occupation WITH NOCHECK Add Constraint DF_Hg_Schedule_Occupation_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Hg_Schedule_Occupation WITH NOCHECK Add Constraint DF_Hg_Schedule_Occupation_Is_Allowed_For_Corp DEFAULT(((0))) FOR Is_Allowed_For_Corp
GO
Alter table Hg_Schedule_Occupation WITH NOCHECK Add Constraint DF_Hg_Schedule_Occupation_Is_Executive DEFAULT(((0))) FOR Is_Executive
GO
Alter table Hg_Schedule_Occupation WITH NOCHECK Add Constraint DF_Hg_Schedule_Occupation_Is_Nymtf DEFAULT(((0))) FOR Is_Nymtf
GO
Alter table Hg_Schedule_Occupation WITH NOCHECK Add Constraint DF_Hg_Schedule_Occupation_Is_Talent DEFAULT(((0))) FOR Is_Talent
GO
Alter table Hg_Union_Contract_Benefit_Group WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Benefit_Group_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Hg_Union_Contract_Benefit_Group WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Benefit_Group_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Cap_Check_Amt DEFAULT(((0.00))) FOR Cap_Check_Amt
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Cap_Lifetime_Amt DEFAULT(((0.00))) FOR Cap_Lifetime_Amt
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Cap_Month_Amt DEFAULT(((0.00))) FOR Cap_Month_Amt
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Cap_Work_Period_Amt DEFAULT(((0.00))) FOR Cap_Work_Period_Amt
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Cap_Ytd_Amt DEFAULT(((0.00))) FOR Cap_Ytd_Amt
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Cap_Ytd_Catchup_Amt DEFAULT(((0.00))) FOR Cap_Ytd_Catchup_Amt
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Emp_Match_Amt DEFAULT(((0.00))) FOR Emp_Match_Amt
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Emp_Match_Pct DEFAULT(((0.0000))) FOR Emp_Match_Pct
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Is_Billable_Deduction DEFAULT(((0))) FOR Is_Billable_Deduction
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Is_Exclude_Hol DEFAULT(((0))) FOR Is_Exclude_Hol
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Is_Exclude_Vac DEFAULT(((0))) FOR Is_Exclude_Vac
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Is_Reduce_Pensionable_Wages DEFAULT(((0))) FOR Is_Reduce_Pensionable_Wages
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Net_Check_Min DEFAULT(((0.00))) FOR Net_Check_Min
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Priority DEFAULT(((10))) FOR Priority
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Hg_Union_Contract_Deduction WITH NOCHECK Add Constraint DF_Hg_Union_Contract_Deduction_Zero_Net DEFAULT(((0))) FOR Zero_Net
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Is_Allow_Premium_Ot DEFAULT(((0))) FOR Is_Allow_Premium_Ot
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Is_Cfwt_Exempt DEFAULT(((0))) FOR Is_Cfwt_Exempt
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Is_Etc_Batch DEFAULT(((0))) FOR Is_Etc_Batch
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Is_Ignore_Producers_Week DEFAULT(((0))) FOR Is_Ignore_Producers_Week
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Is_Internal_Use DEFAULT(((0))) FOR Is_Internal_Use
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Is_Reviewed DEFAULT(((0))) FOR Is_Reviewed
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Is_Rxd_From_Client DEFAULT(((0))) FOR Is_Rxd_From_Client
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Is_Travel_At_Ot_Prem_Rate DEFAULT(((0))) FOR Is_Travel_At_Ot_Prem_Rate
GO
Alter table Pa_Batch WITH NOCHECK Add Constraint DF_Pa_Batch_Suppress_Reg_Pay DEFAULT(((0))) FOR Suppress_Reg_Pay
GO
Alter table Pa_Batch_Billing WITH NOCHECK Add Constraint DF_Pa_Batch_Billing_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pa_Batch_Billing WITH NOCHECK Add Constraint DF_Pa_Batch_Billing_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pa_Batch_Deduction WITH NOCHECK Add Constraint DF_Pa_Batch_Deduction_Is_Billable_Deduction DEFAULT(((0))) FOR Is_Billable_Deduction
GO
Alter table Pa_Batch_Deduction WITH NOCHECK Add Constraint DF_Pa_Batch_Deduction_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pa_Batch_Deduction WITH NOCHECK Add Constraint DF_Pa_Batch_Deduction_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pa_Batch_Fee WITH NOCHECK Add Constraint DF_Pa_Batch_Fee_Is_Default DEFAULT(((0))) FOR Is_Default
GO
Alter table Pa_Batch_Fee WITH NOCHECK Add Constraint DF_Pa_Batch_Fee_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pa_Batch_Fee WITH NOCHECK Add Constraint DF_Pa_Batch_Fee_Is_Flat_Fee_For_Batch DEFAULT(((0))) FOR Is_Flat_Fee_For_Batch
GO
Alter table Pa_Batch_Fee WITH NOCHECK Add Constraint DF_Pa_Batch_Fee_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pa_Batch_Fee WITH NOCHECK Add Constraint DF_Pa_Batch_Fee_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Pr_Deduction_Class WITH NOCHECK Add Constraint DF_Pr_Deduction_Class_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Deduction_Class WITH NOCHECK Add Constraint DF_Pr_Deduction_Class_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Deduction_Limit WITH NOCHECK Add Constraint DF_Pr_Deduction_Limit_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Deduction_Limit WITH NOCHECK Add Constraint DF_Pr_Deduction_Limit_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Cap_Check_Amt DEFAULT(((0.00))) FOR Cap_Check_Amt
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Cap_Lifetime_Amt DEFAULT(((0.00))) FOR Cap_Lifetime_Amt
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Cap_Month_Amt DEFAULT(((0.00))) FOR Cap_Month_Amt
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Cap_Work_Period_Amt DEFAULT(((0.00))) FOR Cap_Work_Period_Amt
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Cap_Ytd_Amt DEFAULT(((0.00))) FOR Cap_Ytd_Amt
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Deduction_Limit DEFAULT(((0.00))) FOR Deduction_Limit
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Is_Allow_For_Batch DEFAULT(((0))) FOR Is_Allow_For_Batch
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Is_Allow_For_Tc DEFAULT(((0))) FOR Is_Allow_For_Tc
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Is_Billable_Deduction DEFAULT(((0))) FOR Is_Billable_Deduction
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Is_Dga_Ee_Pension DEFAULT(((0))) FOR Is_Dga_Ee_Pension
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Is_Union_Deduction DEFAULT(((0))) FOR Is_Union_Deduction
GO
Alter table Pr_Deduction_Type WITH NOCHECK Add Constraint DF_Pr_Deduction_Type_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Futa_Credit_Reduction WITH NOCHECK Add Constraint DF_Pr_Futa_Credit_Reduction_Effective_Date DEFAULT(('2001-01-01')) FOR Effective_Date
GO
Alter table Pr_Futa_Credit_Reduction WITH NOCHECK Add Constraint DF_Pr_Futa_Credit_Reduction_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Futa_Credit_Reduction WITH NOCHECK Add Constraint DF_Pr_Futa_Credit_Reduction_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Futa_Credit_Reduction_Billing WITH NOCHECK Add Constraint DF_Pr_Futa_Credit_Reduction_Billing_Effective_Date DEFAULT(('2001-01-01')) FOR Effective_Date
GO
Alter table Pr_Futa_Credit_Reduction_Billing WITH NOCHECK Add Constraint DF_Pr_Futa_Credit_Reduction_Billing_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Futa_Credit_Reduction_Billing WITH NOCHECK Add Constraint DF_Pr_Futa_Credit_Reduction_Billing_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Gl_Acct WITH NOCHECK Add Constraint DF_Pr_Gl_Acct_Eor_Id DEFAULT(((1))) FOR Eor_Id
GO
Alter table Pr_Gl_Acct WITH NOCHECK Add Constraint DF_Pr_Gl_Acct_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Gl_Acct WITH NOCHECK Add Constraint DF_Pr_Gl_Acct_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Invoice WITH NOCHECK Add Constraint DF_Pr_Invoice_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Invoice WITH NOCHECK Add Constraint DF_Pr_Invoice_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Invoice WITH NOCHECK Add Constraint DF_Pr_Invoice_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Adjusted_Pre_Close_W2 DEFAULT(((0))) FOR Is_Adjusted_Pre_Close_W2
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Check_Numbers_Assigned DEFAULT(((0))) FOR Is_Check_Numbers_Assigned
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Check_Reissue DEFAULT(((0))) FOR Is_Check_Reissue
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Checks_Printed DEFAULT(((0))) FOR Is_Checks_Printed
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Dd_Created DEFAULT(((0))) FOR Is_Dd_Created
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Error DEFAULT(((0))) FOR Is_Error
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Executive_Pay DEFAULT(((0))) FOR Is_Executive_Pay
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Finalized DEFAULT(((0))) FOR Is_Finalized
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Gtn_Ran DEFAULT(((0))) FOR Is_Gtn_Ran
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_On_Hold DEFAULT(((1))) FOR Is_On_Hold
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Prior_Year_W2 DEFAULT(((0))) FOR Is_Prior_Year_W2
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Is_Sent_To_Accounting DEFAULT(((0))) FOR Is_Sent_To_Accounting
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Pay_Period_A DEFAULT(((0))) FOR Pay_Period_A
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Pay_Period_Bw DEFAULT(((0))) FOR Pay_Period_Bw
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Pay_Period_D DEFAULT(((0))) FOR Pay_Period_D
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Pay_Period_M DEFAULT(((0))) FOR Pay_Period_M
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Pay_Period_Q DEFAULT(((0))) FOR Pay_Period_Q
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Pay_Period_Sa DEFAULT(((0))) FOR Pay_Period_Sa
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Pay_Period_Sm DEFAULT(((0))) FOR Pay_Period_Sm
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Pay_Period_W DEFAULT(((0))) FOR Pay_Period_W
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Invoice_Group WITH NOCHECK Add Constraint DF_Pr_Invoice_Group_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Pr_Invoice_Messages WITH NOCHECK Add Constraint DF_Pr_Invoice_Messages_Created_On DEFAULT(((0))) FOR Created_On
GO
Alter table Pr_Invoice_Messages WITH NOCHECK Add Constraint DF_Pr_Invoice_Messages_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Invoice_Sheet WITH NOCHECK Add Constraint DF_Pr_Invoice_Sheet_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Invoice_Sheet WITH NOCHECK Add Constraint DF_Pr_Invoice_Sheet_Is_Error DEFAULT(((0))) FOR Is_Error
GO
Alter table Pr_Invoice_Sheet WITH NOCHECK Add Constraint DF_Pr_Invoice_Sheet_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Artist DEFAULT(((0))) FOR Is_Artist
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Commissionable DEFAULT(((0))) FOR Is_Commissionable
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Compable DEFAULT(((0))) FOR Is_Compable
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Expense DEFAULT(((0))) FOR Is_Expense
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Feesable DEFAULT(((0))) FOR Is_Feesable
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Fringeable DEFAULT(((0))) FOR Is_Fringeable
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Holiday DEFAULT(((0))) FOR Is_Holiday
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Misc DEFAULT(((0))) FOR Is_Misc
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Overtime_Pay DEFAULT(((0))) FOR Is_Overtime_Pay
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Regular_Pay DEFAULT(((0))) FOR Is_Regular_Pay
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Session DEFAULT(((0))) FOR Is_Session
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Show_Hours DEFAULT(((0))) FOR Is_Show_Hours
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Show_Location DEFAULT(((0))) FOR Is_Show_Location
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Sicktime_Accrual DEFAULT(((0))) FOR Is_Sicktime_Accrual
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Supplemental_Pay DEFAULT(((0))) FOR Is_Supplemental_Pay
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Taxable DEFAULT(((0))) FOR Is_Taxable
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Is_Vacation DEFAULT(((0))) FOR Is_Vacation
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Scale DEFAULT(((1.0000))) FOR Scale
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Sort_Order DEFAULT(((0))) FOR Sort_Order
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Status DEFAULT(('A')) FOR Status
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Pay_Type WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Pr_Pay_Type_Fee_Class WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Fee_Class_Is_Active DEFAULT(((0))) FOR Is_Active
GO
Alter table Pr_Pay_Type_Fee_Class WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Fee_Class_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Pay_Type_Fee_Class WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Fee_Class_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Pay_Type_Fee_Class WITH NOCHECK Add Constraint DF_Pr_Pay_Type_Fee_Class_Updated_By DEFAULT(((0))) FOR Updated_By
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_Active DEFAULT(((1))) FOR Is_Active
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_All_Employee_Types_Except_Corps DEFAULT(((0))) FOR Is_All_Employee_Types_Except_Corps
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_Based_On_Location DEFAULT(((0))) FOR Is_Based_On_Location
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_Billing_Tax DEFAULT(((0))) FOR Is_Billing_Tax
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_Credit_Fwt DEFAULT(((0))) FOR Is_Credit_Fwt
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_Eor_Tax DEFAULT(((0))) FOR Is_Eor_Tax
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_Exclude_Client DEFAULT(((0))) FOR Is_Exclude_Client
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_Flat DEFAULT(((0))) FOR Is_Flat
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Is_Replace_Other_Local_Tax DEFAULT(((0))) FOR Is_Replace_Other_Local_Tax
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Tax_Rate DEFAULT(((0.000000))) FOR Tax_Rate
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Base_A DEFAULT(((0.00))) FOR Wage_Base_A
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Base_Bw DEFAULT(((0.00))) FOR Wage_Base_Bw
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Base_D DEFAULT(((0.00))) FOR Wage_Base_D
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Base_M DEFAULT(((0.00))) FOR Wage_Base_M
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Base_Q DEFAULT(((0.00))) FOR Wage_Base_Q
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Base_Sa DEFAULT(((0.00))) FOR Wage_Base_Sa
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Base_Sm DEFAULT(((0.00))) FOR Wage_Base_Sm
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Base_W DEFAULT(((0.00))) FOR Wage_Base_W
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Min_A DEFAULT(((0.00))) FOR Wage_Min_A
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Min_Bw DEFAULT(((0.00))) FOR Wage_Min_Bw
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Min_D DEFAULT(((0.00))) FOR Wage_Min_D
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Min_M DEFAULT(((0.00))) FOR Wage_Min_M
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Min_Q DEFAULT(((0.00))) FOR Wage_Min_Q
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Min_Sa DEFAULT(((0.00))) FOR Wage_Min_Sa
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Min_Sm DEFAULT(((0.00))) FOR Wage_Min_Sm
GO
Alter table Pr_Tax_Non_Symmetry WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Wage_Min_W DEFAULT(((0.00))) FOR Wage_Min_W
GO
Alter table Pr_Tax_Non_Symmetry_Client WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Client_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Tax_Non_Symmetry_Client WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Client_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Tax_Non_Symmetry_Location WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Location_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Tax_Non_Symmetry_Location WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Location_Location_Level DEFAULT(((0))) FOR Location_Level
GO
Alter table Pr_Tax_Non_Symmetry_Location WITH NOCHECK Add Constraint DF_Pr_Tax_Non_Symmetry_Location_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Tax_Payment WITH NOCHECK Add Constraint DF_Pr_Tax_Payment_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Tax_Payment WITH NOCHECK Add Constraint DF_Pr_Tax_Payment_Is_Send_To_Gl DEFAULT(((0))) FOR Is_Send_To_Gl
GO
Alter table Pr_Tax_Payment WITH NOCHECK Add Constraint DF_Pr_Tax_Payment_Is_Sent_To_Gl DEFAULT(((0))) FOR Is_Sent_To_Gl
GO
Alter table Pr_Tax_Payment WITH NOCHECK Add Constraint DF_Pr_Tax_Payment_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Tax_States WITH NOCHECK Add Constraint DF_Pr_Tax_States_Is_Default_Fed_W4 DEFAULT(((0))) FOR Is_Default_Fed_W4
GO
Alter table Pr_Tax_States_Non_Res_Cert WITH NOCHECK Add Constraint DF_Pr_Tax_States_Non_Res_Cert_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_Employer DEFAULT(((0))) FOR Is_Employer
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_Exclude_Billing DEFAULT(((0))) FOR Is_Exclude_Billing
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_Exclude_Eor DEFAULT(((0))) FOR Is_Exclude_Eor
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_Fed DEFAULT(((0))) FOR Is_Fed
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_Local DEFAULT(((0))) FOR Is_Local
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_Rate_Available DEFAULT(((0))) FOR Is_Rate_Available
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_State DEFAULT(((0))) FOR Is_State
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Is_Symmetry DEFAULT(((1))) FOR Is_Symmetry
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Sort_Order DEFAULT(((0))) FOR Sort_Order
GO
Alter table Pr_Tax_Type WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Pr_Tax_Type_Rate WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Rate_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Tax_Type_Rate WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Rate_Tax_Nonres_Rate DEFAULT(((0.000000))) FOR Tax_Nonres_Rate
GO
Alter table Pr_Tax_Type_Rate WITH NOCHECK Add Constraint DF_Pr_Tax_Type_Rate_Tax_Res_Rate DEFAULT(((0.000000))) FOR Tax_Res_Rate
GO
Alter table Pr_Vendor WITH NOCHECK Add Constraint DF_Pr_Vendor_Is_Active DEFAULT(((0))) FOR Is_Active
GO
Alter table Pr_Vendor WITH NOCHECK Add Constraint DF_Pr_Vendor_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Pr_Vendor WITH NOCHECK Add Constraint DF_Pr_Vendor_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Ps_Deduction WITH NOCHECK Add Constraint DF_Ps_Deduction_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Ps_Deduction WITH NOCHECK Add Constraint DF_Ps_Deduction_Is_Not_Taken DEFAULT(((0))) FOR Is_Not_Taken
GO
Alter table Ps_Deduction WITH NOCHECK Add Constraint DF_Ps_Deduction_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Ps_Eor_Tax WITH NOCHECK Add Constraint DF_Ps_Eor_Tax_Country DEFAULT(('US')) FOR Country
GO
Alter table Ps_Eor_Tax WITH NOCHECK Add Constraint DF_Ps_Eor_Tax_Eor_Employee_Deduction_Id DEFAULT(((0))) FOR Eor_Employee_Deduction_Id
GO
Alter table Ps_Eor_Tax WITH NOCHECK Add Constraint DF_Ps_Eor_Tax_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Ps_Eor_Tax WITH NOCHECK Add Constraint DF_Ps_Eor_Tax_Is_Pending DEFAULT(((0))) FOR Is_Pending
GO
Alter table Ps_Eor_Tax WITH NOCHECK Add Constraint DF_Ps_Eor_Tax_Is_Supplemental_Pay DEFAULT(((0))) FOR Is_Supplemental_Pay
GO
Alter table Ps_Eor_Tax WITH NOCHECK Add Constraint DF_Ps_Eor_Tax_Taxable_Amount DEFAULT(((0.00))) FOR Taxable_Amount
GO
Alter table Ps_Eor_Tax WITH NOCHECK Add Constraint DF_Ps_Eor_Tax_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Ps_Garnishment WITH NOCHECK Add Constraint DF_Ps_Garnishment_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Ps_Garnishment WITH NOCHECK Add Constraint DF_Ps_Garnishment_Is_Not_Taken DEFAULT(((0))) FOR Is_Not_Taken
GO
Alter table Ps_Garnishment WITH NOCHECK Add Constraint DF_Ps_Garnishment_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Ps_Gtn_Messages WITH NOCHECK Add Constraint DF_Ps_Gtn_Messages_Created_On DEFAULT(((0))) FOR Created_On
GO
Alter table Ps_Gtn_Messages WITH NOCHECK Add Constraint DF_Ps_Gtn_Messages_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Is_Error DEFAULT(((0))) FOR Is_Error
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Net_Amount DEFAULT(((0.00))) FOR Net_Amount
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Pay_Period_Bw DEFAULT(((0))) FOR Pay_Period_Bw
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Pay_Period_D DEFAULT(((0))) FOR Pay_Period_D
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Pay_Period_M DEFAULT(((0))) FOR Pay_Period_M
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Pay_Period_Q DEFAULT(((0))) FOR Pay_Period_Q
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Pay_Period_Sa DEFAULT(((0))) FOR Pay_Period_Sa
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Pay_Period_Sm DEFAULT(((0))) FOR Pay_Period_Sm
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Pay_Period_W DEFAULT(((0))) FOR Pay_Period_W
GO
Alter table Ps_Pay_Sheet WITH NOCHECK Add Constraint DF_Ps_Pay_Sheet_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Ps_Payment WITH NOCHECK Add Constraint DF_Ps_Payment_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Ps_Payment WITH NOCHECK Add Constraint DF_Ps_Payment_Is_Sep_Expense DEFAULT(((0))) FOR Is_Sep_Expense
GO
Alter table Ps_Payment WITH NOCHECK Add Constraint DF_Ps_Payment_Limit_Amount DEFAULT(((0.00))) FOR Limit_Amount
GO
Alter table Ps_Payment WITH NOCHECK Add Constraint DF_Ps_Payment_Payment_Number DEFAULT(((0))) FOR Payment_Number
GO
Alter table Ps_Payment WITH NOCHECK Add Constraint DF_Ps_Payment_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Category WITH NOCHECK Add Constraint DF_Rp_Category_Display_Order DEFAULT(((0))) FOR Display_Order
GO
Alter table Rp_Category WITH NOCHECK Add Constraint DF_Rp_Category_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Category WITH NOCHECK Add Constraint DF_Rp_Category_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Param WITH NOCHECK Add Constraint DF_Rp_Param_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Param WITH NOCHECK Add Constraint DF_Rp_Param_Is_Ignore_If_Empty DEFAULT(((0))) FOR Is_Ignore_If_Empty
GO
Alter table Rp_Param WITH NOCHECK Add Constraint DF_Rp_Param_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Print_Audit WITH NOCHECK Add Constraint DF_Rp_Print_Audit_Is_Error DEFAULT(((0))) FOR Is_Error
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Check DEFAULT(((0))) FOR Is_Check
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Crystal DEFAULT(((1))) FOR Is_Crystal
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Database_Connection DEFAULT(((0))) FOR Is_Database_Connection
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Exportpdf DEFAULT(((0))) FOR Is_Exportpdf
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Generic_Disk_Export DEFAULT(((0))) FOR Is_Generic_Disk_Export
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Kodak_Report DEFAULT(((0))) FOR Is_Kodak_Report
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Run_By_Cpjn DEFAULT(((0))) FOR Is_Run_By_Cpjn
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Run_By_Invoice DEFAULT(((0))) FOR Is_Run_By_Invoice
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Is_Usercol DEFAULT(((0))) FOR Is_Usercol
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Output_File_Name_Style DEFAULT(((0))) FOR Output_File_Name_Style
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Reportformats DEFAULT(('PDF')) FOR Reportformats
GO
Alter table Rp_Report WITH NOCHECK Add Constraint DF_Rp_Report_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Report_Audit WITH NOCHECK Add Constraint DF_Rp_Report_Audit_Is_Error DEFAULT(((0))) FOR Is_Error
GO
Alter table Rp_Report_Audit WITH NOCHECK Add Constraint DF_Rp_Report_Audit_Viewed_Count DEFAULT(((0))) FOR Viewed_Count
GO
Alter table Rp_Report_Category WITH NOCHECK Add Constraint DF_Rp_Report_Category_Display_Order DEFAULT(((0))) FOR Display_Order
GO
Alter table Rp_Report_Category WITH NOCHECK Add Constraint DF_Rp_Report_Category_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Report_Category WITH NOCHECK Add Constraint DF_Rp_Report_Category_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Report_Column WITH NOCHECK Add Constraint DF_Rp_Report_Column_Is_Deduct DEFAULT(((0))) FOR Is_Deduct
GO
Alter table Rp_Report_Column WITH NOCHECK Add Constraint DF_Rp_Report_Column_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Report_Column WITH NOCHECK Add Constraint DF_Rp_Report_Column_Is_Fee DEFAULT(((0))) FOR Is_Fee
GO
Alter table Rp_Report_Column WITH NOCHECK Add Constraint DF_Rp_Report_Column_Is_Payment DEFAULT(((0))) FOR Is_Payment
GO
Alter table Rp_Report_Column WITH NOCHECK Add Constraint DF_Rp_Report_Column_Is_Perf DEFAULT(((0))) FOR Is_Perf
GO
Alter table Rp_Report_Column WITH NOCHECK Add Constraint DF_Rp_Report_Column_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Report_Group WITH NOCHECK Add Constraint DF_Rp_Report_Group_Invoice_Copies DEFAULT(((0))) FOR Invoice_Copies
GO
Alter table Rp_Report_Group WITH NOCHECK Add Constraint DF_Rp_Report_Group_Is_Break_On_Cpjn DEFAULT(((0))) FOR Is_Break_On_Cpjn
GO
Alter table Rp_Report_Group WITH NOCHECK Add Constraint DF_Rp_Report_Group_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Report_Group WITH NOCHECK Add Constraint DF_Rp_Report_Group_Is_Edit_Copies DEFAULT(((0))) FOR Is_Edit_Copies
GO
Alter table Rp_Report_Group WITH NOCHECK Add Constraint DF_Rp_Report_Group_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Report_Group_Detail WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Invoice_Copies DEFAULT(((1))) FOR Invoice_Copies
GO
Alter table Rp_Report_Group_Detail WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Is_Batch_Copies DEFAULT(((0))) FOR Is_Batch_Copies
GO
Alter table Rp_Report_Group_Detail WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Report_Group_Detail WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Is_Edit_Copies DEFAULT(((1))) FOR Is_Edit_Copies
GO
Alter table Rp_Report_Group_Detail WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Report_Order DEFAULT(((0))) FOR Report_Order
GO
Alter table Rp_Report_Group_Detail WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Report_Group_Detail_Project WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Project_Invoice_Copies DEFAULT(((0))) FOR Invoice_Copies
GO
Alter table Rp_Report_Group_Detail_Project WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Project_Is_Batch_Copies DEFAULT(((0))) FOR Is_Batch_Copies
GO
Alter table Rp_Report_Group_Detail_Project WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Project_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Report_Group_Detail_Project WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Project_Is_Edit_Copies DEFAULT(((0))) FOR Is_Edit_Copies
GO
Alter table Rp_Report_Group_Detail_Project WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Project_Report_Order DEFAULT(((0))) FOR Report_Order
GO
Alter table Rp_Report_Group_Detail_Project WITH NOCHECK Add Constraint DF_Rp_Report_Group_Detail_Project_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Report_Param WITH NOCHECK Add Constraint DF_Rp_Report_Param_Display_Order DEFAULT(((0))) FOR Display_Order
GO
Alter table Rp_Report_Param WITH NOCHECK Add Constraint DF_Rp_Report_Param_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Report_Param WITH NOCHECK Add Constraint DF_Rp_Report_Param_Is_Ignore_If_Empty DEFAULT(((0))) FOR Is_Ignore_If_Empty
GO
Alter table Rp_Report_Param WITH NOCHECK Add Constraint DF_Rp_Report_Param_Is_Required DEFAULT(((0))) FOR Is_Required
GO
Alter table Rp_Report_Param WITH NOCHECK Add Constraint DF_Rp_Report_Param_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Rp_Report_Securable WITH NOCHECK Add Constraint DF_Rp_Report_Securable_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Rp_Report_Securable WITH NOCHECK Add Constraint DF_Rp_Report_Securable_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Caps_Weekly_Data_Client_Employee_Count DEFAULT(((0))) FOR Client_Employee_Count
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Caps_Weekly_Data_Employee_Work_Days DEFAULT(((0))) FOR Employee_Work_Days
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Caps_Weekly_Data_Is_Processed DEFAULT(((0))) FOR Is_Processed
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Caps_Weekly_Data_Sick_Time_Applied_Hours DEFAULT(((0.00))) FOR Sick_Time_Applied_Hours
GO
Alter table Sick_Time_Accrual_Caps_Weekly_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Caps_Weekly_Data_Worked_Hours DEFAULT(((0.00))) FOR Worked_Hours
GO
Alter table Sick_Time_Accrual_Processed_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Processed_Data_Is_Eligible DEFAULT(((0))) FOR Is_Eligible
GO
Alter table Sick_Time_Accrual_Processed_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Processed_Data_Num_Worked_Days DEFAULT(((0))) FOR Num_Worked_Days
GO
Alter table Sick_Time_Accrual_Processed_History_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Processed_History_Data_Is_Eligible DEFAULT(((0))) FOR Is_Eligible
GO
Alter table Sick_Time_Accrual_Processed_History_Data WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Processed_History_Data_Num_Worked_Days DEFAULT(((0))) FOR Num_Worked_Days
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Employee_Min_Weekly_Work_Hours DEFAULT(((0))) FOR Employee_Min_Weekly_Work_Hours
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Employee_Min_Work_Days DEFAULT(((0))) FOR Employee_Min_Work_Days
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Employee_Min_Work_Hours DEFAULT(((0))) FOR Employee_Min_Work_Hours
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Is_Active DEFAULT(((0))) FOR Is_Active
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Is_Balance_Carry_Over DEFAULT(((0))) FOR Is_Balance_Carry_Over
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Is_Carry_On_Rehire DEFAULT(((0))) FOR Is_Carry_On_Rehire
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Is_Payout DEFAULT(((1))) FOR Is_Payout
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Rehired_Months DEFAULT(((0))) FOR Rehired_Months
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Rule_Order DEFAULT(((0))) FOR Rule_Order
GO
Alter table Sick_Time_Accrual_Rule WITH NOCHECK Add Constraint DF_Sick_Time_Accrual_Rule_Wait_Period_Days DEFAULT(((0))) FOR Wait_Period_Days
GO
Alter table Su_Gross_Mapping WITH NOCHECK Add Constraint DF_Su_Gross_Mapping_Sort_Order DEFAULT(((0))) FOR Sort_Order
GO
Alter table Su_Location WITH NOCHECK Add Constraint DF_Su_Location_Is_Hide_On_External DEFAULT(((0))) FOR Is_Hide_On_External
GO
Alter table Su_Minor_Trust WITH NOCHECK Add Constraint DF_Su_Minor_Trust_Is_Talent_Only DEFAULT(((0))) FOR Is_Talent_Only
GO
Alter table Su_Minor_Trust WITH NOCHECK Add Constraint DF_Su_Minor_Trust_Minimum_Contract_Amount DEFAULT(((0.00))) FOR Minimum_Contract_Amount
GO
Alter table Su_Text WITH NOCHECK Add Constraint DF_Su_Text_Is_Show_On_Invoice DEFAULT(((0))) FOR Is_Show_On_Invoice
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk10_Allow DEFAULT(((0))) FOR Is_Tk10_Allow
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk10_Req DEFAULT(((0))) FOR Is_Tk10_Req
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk6_Allow DEFAULT(((0))) FOR Is_Tk6_Allow
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk6_Req DEFAULT(((0))) FOR Is_Tk6_Req
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk7_Allow DEFAULT(((0))) FOR Is_Tk7_Allow
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk7_Req DEFAULT(((0))) FOR Is_Tk7_Req
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk8_Allow DEFAULT(((0))) FOR Is_Tk8_Allow
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk8_Req DEFAULT(((0))) FOR Is_Tk8_Req
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk9_Allow DEFAULT(((0))) FOR Is_Tk9_Allow
GO
Alter table Su_Tracking_Key_Set WITH NOCHECK Add Constraint DF_Su_Tracking_Key_Set_Is_Tk9_Req DEFAULT(((0))) FOR Is_Tk9_Req
GO
Alter table Sys_Printer WITH NOCHECK Add Constraint DF_Sys_Printer_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Sys_Security_User WITH NOCHECK Add Constraint DF_Sys_Security_User_Is_Client_Coordinator DEFAULT(((0))) FOR Is_Client_Coordinator
GO
Alter table Sys_Security_User WITH NOCHECK Add Constraint DF_Sys_Security_User_Is_Enforce_Password_Expire DEFAULT(((0))) FOR Is_Enforce_Password_Expire
GO
Alter table Sys_Security_User WITH NOCHECK Add Constraint DF_Sys_Security_User_Is_Internal_Ops DEFAULT(((0))) FOR Is_Internal_Ops
GO
Alter table Sys_Security_User WITH NOCHECK Add Constraint DF_Sys_Security_User_Is_Locked DEFAULT(((0))) FOR Is_Locked
GO
Alter table Sys_Security_User WITH NOCHECK Add Constraint DF_Sys_Security_User_Num_Of_Failed_Attempts DEFAULT(((0))) FOR Num_Of_Failed_Attempts
GO
Alter table Sys_System_Status WITH NOCHECK Add Constraint DF_Sys_System_Status_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Sys_System_Status WITH NOCHECK Add Constraint DF_Sys_System_Status_Is_System_Down DEFAULT(((0))) FOR Is_System_Down
GO
Alter table Sys_System_Status WITH NOCHECK Add Constraint DF_Sys_System_Status_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Tc_Expense WITH NOCHECK Add Constraint DF_Tc_Expense_Expense_Date DEFAULT(('2009-04-01')) FOR Expense_Date
GO
Alter table Tc_Expense WITH NOCHECK Add Constraint DF_Tc_Expense_Expense_Rate DEFAULT(((1.0000))) FOR Expense_Rate
GO
Alter table Tc_Fringe WITH NOCHECK Add Constraint DF_Tc_Fringe_Fringe_Rate DEFAULT(((0.000000))) FOR Fringe_Rate
GO
Alter table Tc_Fringe WITH NOCHECK Add Constraint DF_Tc_Fringe_Payout_Pending DEFAULT(((0))) FOR Payout_Pending
GO
Alter table Tc_Timecard_Billing WITH NOCHECK Add Constraint DF_Tc_Timecard_Billing_Country DEFAULT(('US')) FOR Country
GO
Alter table Tc_Timecard_Billing WITH NOCHECK Add Constraint DF_Tc_Timecard_Billing_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Tc_Timecard_Billing WITH NOCHECK Add Constraint DF_Tc_Timecard_Billing_Is_Flat DEFAULT(((0))) FOR Is_Flat
GO
Alter table Tc_Timecard_Billing WITH NOCHECK Add Constraint DF_Tc_Timecard_Billing_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_G_Additional_Spot DEFAULT(((0))) FOR G_Additional_Spot
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_G_Calc_Prod_Fee DEFAULT(((0))) FOR G_Calc_Prod_Fee
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_G_Foreign_Use DEFAULT(((0))) FOR G_Foreign_Use
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_G_Integration DEFAULT(((0))) FOR G_Integration
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_G_Photodouble DEFAULT(((0))) FOR G_Photodouble
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Is_G_Apply_Grace_Period_1 DEFAULT(((0))) FOR Is_G_Apply_Grace_Period_1
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Is_G_Apply_Grace_Period_2 DEFAULT(((0))) FOR Is_G_Apply_Grace_Period_2
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Is_G_Apply_Wrap_Period DEFAULT(((0))) FOR Is_G_Apply_Wrap_Period
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Is_G_Makeup DEFAULT(((0))) FOR Is_G_Makeup
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Is_Hourcard_Day DEFAULT(((0))) FOR Is_Hourcard_Day
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Ot_Premium_Based_On DEFAULT(((0.0000))) FOR Ot_Premium_Based_On
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Rv_Hours DEFAULT(((0.00))) FOR Rv_Hours
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Rv_Hours_Override DEFAULT(((0.00))) FOR Rv_Hours_Override
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Sick_Or_Vacation_Hrs DEFAULT(('0.00')) FOR Sick_Or_Vacation_Hrs
GO
Alter table Tc_Timecard_Day WITH NOCHECK Add Constraint DF_Tc_Timecard_Day_Unworked_Paid_Hrs DEFAULT(((0.00))) FOR Unworked_Paid_Hrs
GO
Alter table Tc_Timecard_Deduction WITH NOCHECK Add Constraint DF_Tc_Timecard_Deduction_Amount DEFAULT(((0.00))) FOR Amount
GO
Alter table Tc_Timecard_Deduction WITH NOCHECK Add Constraint DF_Tc_Timecard_Deduction_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
Alter table Tc_Timecard_Deduction WITH NOCHECK Add Constraint DF_Tc_Timecard_Deduction_Is_Not_Taken DEFAULT(((0))) FOR Is_Not_Taken
GO
Alter table Tc_Timecard_Deduction WITH NOCHECK Add Constraint DF_Tc_Timecard_Deduction_Is_One_Time_Deduction DEFAULT(((0))) FOR Is_One_Time_Deduction
GO
Alter table Tc_Timecard_Deduction WITH NOCHECK Add Constraint DF_Tc_Timecard_Deduction_Update_Count DEFAULT(((0))) FOR Update_Count
GO
Alter table Tc_Timecard_Deduction WITH NOCHECK Add Constraint DF_Tc_Timecard_Deduction_Zero_Net DEFAULT(((0))) FOR Zero_Net
GO
Alter table Tc_Timecard_Gross WITH NOCHECK Add Constraint DF_Tc_Timecard_Gross_G_Pension_Hours DEFAULT(((0.00))) FOR G_Pension_Hours
GO
Alter table Tc_Timecard_Gross WITH NOCHECK Add Constraint DF_Tc_Timecard_Gross_Is_From_Calc DEFAULT(((0))) FOR Is_From_Calc
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Estimated_Gross DEFAULT(((0.00))) FOR Estimated_Gross
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Is_Allow_Partial_Work_Week DEFAULT(((0))) FOR Is_Allow_Partial_Work_Week
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Is_Deductions_Calced DEFAULT(((0))) FOR Is_Deductions_Calced
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Is_Fringes_Calced DEFAULT(((0))) FOR Is_Fringes_Calced
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Is_New_Commercial DEFAULT(((0))) FOR Is_New_Commercial
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Is_No_Pension DEFAULT(((0))) FOR Is_No_Pension
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Is_Pay_Premium_Ot DEFAULT(((0))) FOR Is_Pay_Premium_Ot
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Ot_Premium_Based_On DEFAULT(((0.0000))) FOR Ot_Premium_Based_On
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Total_Expenses DEFAULT(((0.00))) FOR Total_Expenses
GO
Alter table Tc_Timecard_Header WITH NOCHECK Add Constraint DF_Tc_Timecard_Header_Total_Gross DEFAULT(((0.00))) FOR Total_Gross
GO
Alter table Tc_Timecard_Msgs WITH NOCHECK Add Constraint DF_Tc_Timecard_Msgs_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO