--SELECT t.NAME tablename,
--       c.NAME columnname,
--       tp.NAME datatype,
--       c.length size,
--       c.xprec prec,
--       c.xscale scl,
--	  --'Alter table CapsPay.'+t.name+' Alter Column '+c.name+' '
--'Alter table CapsPay.' + t.NAME
--       + ' Alter Column ' + c.NAME + ' '
--       + tp.NAME + CASE WHEN tp.NAME IN ('varchar', 'char', 'nvarchar') THEN '('+IIF(CONVERT(VARCHAR, c.length)='-1','Max',CONVERT(VARCHAR, c.length))+')' WHEN tp.NAME = 'decimal' THEN '('+CONVERT(VARCHAR, c.xprec)+','+CONVERT(VARCHAR,
--       c.xscale)+')'
--       ELSE '' END+' NULL'
--       + CHAR(10) + 'GO'
----INTO tbl_new_col_backup
--FROM   syscolumns c
--JOIN   sys.tables t ON t.object_id = c.id
--                       AND t.schema_id = 6
--JOIN   systypes tp ON tp.xusertype = c.xusertype
--WHERE  t.NAME NOT LIKE 'zz%'
--       AND t.NAME NOT LIKE 'etc%'
--       AND t.NAME NOT LIKE 'W2%'
--       AND t.NAME NOT LIKE 'vi%'
-- AND c.isnullable=0
--AND c.name LIKE 'Drop%'



ALTER table CapsPay.Hg_Meal_Penalty_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Drop_bank_account varchar(30) NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Drop_bank_route varchar(30) NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Drop_zz_cdedcode char(10) NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Drop_zz_cdedtype char(1) NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_last_name varchar(45) NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_first_name varchar(45) NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_middle_initial varchar(2) NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_SSN varchar(10) NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_is_ssn_verified smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_is_cfwt_exempt smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_1 smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_2 smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_3 smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_4 smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_5 smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_6 smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_7 smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_8 smallint NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Drop_ssn_9 smallint NULL
GO
Alter table CapsPay.Ps_Pay_Sheet Alter Column Drop_status varchar(20) NULL
GO
Alter table CapsPay.Hg_Contract Alter Column Drop_Contract_Type varchar(20) NULL
GO
Alter table CapsPay.Tc_Timecard_Header Alter Column Drop_calc_error varchar(5) NULL
GO
Alter table CapsPay.Tc_Timecard_Header Alter Column Drop_contract_name varchar(50) NULL
GO
Alter table CapsPay.Tc_Timecard_Header Alter Column Drop_idFringe bigint NULL
GO
Alter table CapsPay.Tc_Timecard_Header Alter Column Drop_fringe_name varchar(50) NULL
GO
Alter table CapsPay.Tc_Timecard_Header Alter Column Drop_occ_code varchar(20) NULL
GO
Alter table CapsPay.Tc_Timecard_Header Alter Column Drop_occ_description varchar(128) NULL
GO
Alter table CapsPay.Su_Work_Status Alter Column Drop_Contract_Type varchar(20) NULL
GO
Alter table CapsPay.Hg_Min_Call_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Su_Work_Zone Alter Column Drop_Contract_Type varchar(20) NULL
GO
Alter table CapsPay.Cl_Client_Billing_Contact Alter Column Drop_Client_Name varchar(40) NULL
GO
Alter table CapsPay.Cl_Client_Billing_Contact Alter Column Drop_contact_dear varchar(30) NULL
GO
Alter table CapsPay.Rp_Report_Audit Alter Column Drop_id_file_server varchar(45) NULL
GO
Alter table CapsPay.Em_Project_Employee Alter Column Drop_Am_Dept varchar(15) NULL
GO
Alter table CapsPay.Ax_Work_Comp_Def Alter Column Drop_Contract_Type varchar(20) NULL
GO
Alter table CapsPay.Hg_Night_Premium_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Cc_Benefit_Group Alter Column Drop_phone2 varchar(20) NULL
GO
Alter table CapsPay.Cc_Benefit_Group Alter Column Drop_fax varchar(20) NULL
GO
Alter table CapsPay.Hg_Prod_Fee_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Aa_Employee_Type Alter Column Drop_is_corp smallint NULL
GO
Alter table CapsPay.Tc_Fringe Alter Column Drop_episode_val varchar(15) NULL
GO
Alter table CapsPay.Pr_Tax_Payment Alter Column Drop_Is_Send_To_Gl smallint NULL
GO
Alter table CapsPay.Hg_Rest_Violation_Rule_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Drop_bank_account varchar(30) NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Drop_zz_cempno char(10) NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Drop_zz_cdedcode char(10) NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Drop_zz_cdedtype char(1) NULL
GO
Alter table CapsPay.Tc_Expense Alter Column Drop_Expense_Non_Taxable decimal(13,4) NULL
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Drop_Tk2_Val varchar(15) NULL
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Drop_Tk3_Val varchar(15) NULL
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Drop_Tk4_Val varchar(15) NULL
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Drop_Tk5_Val varchar(15) NULL
GO
Alter table CapsPay.Cc_Cost_Group_Detail Alter Column Drop_zz_ccostgrp varchar(10) NULL
GO
Alter table CapsPay.Cc_Cost_Group_Detail Alter Column Drop_zz_ccostcode varchar(20) NULL
GO
Alter table CapsPay.Cc_Cost_Group_Detail Alter Column Drop_zz_ccattype varchar(10) NULL
GO
Alter table CapsPay.As_Expense_Assignment Alter Column Drop_contract_type varchar(20) NULL
GO
Alter table CapsPay.As_Expense_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Tc_Timecard_Day Alter Column Drop_calc_error varchar(5) NULL
GO
Alter table CapsPay.Tc_Timecard_Day Alter Column Drop_occ_code varchar(20) NULL
GO
Alter table CapsPay.Tc_Timecard_Day Alter Column Drop_occ_description varchar(128) NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Drop_status varchar(20) NULL
GO
Alter table CapsPay.Hg_Change_Of_Day_Rule_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
--Alter table CapsPay.Eo_Eor_Employee_Garnishment Alter Column Drop_Garnishment_Type varchar(30) NULL
--GO
Alter table CapsPay.Hg_Ot_Rule_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Drop_effective_date date NULL
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Drop_Contract_Type varchar(20) NULL
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Ps_Eor_Tax Alter Column Drop_idpay_sheet bigint NULL
GO
Alter table CapsPay.Ps_Eor_Tax Alter Column Drop_ideor_employee_deduction bigint NULL
GO
Alter table CapsPay.Cl_Project Alter Column Drop_Contract_Type varchar(25) NULL
GO
Alter table CapsPay.Cl_Project Alter Column Drop_Am_Dept varchar(15) NULL
GO
Alter table CapsPay.Cl_Project Alter Column Drop_is_zip_reports smallint NULL
GO
Alter table CapsPay.Cl_Project Alter Column Drop_is_calc_flat_percent smallint NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R1_100X decimal(5,2) NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R2_150X decimal(5,2) NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R3_200X decimal(5,2) NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R4_Mult int NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R4_Hours decimal(5,2) NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R5_Mult int NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R5_Hours decimal(5,2) NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R6_Mult int NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R6_Hours decimal(5,2) NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R7_Mult int NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R7_Hours decimal(5,2) NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R8_Mult int NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Detail Alter Column Drop_R8_Hours decimal(5,2) NULL
GO
Alter table CapsPay.Hg_Consec_Day_Rule_Assignment Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Cl_Project_Benefit_Grp Alter Column Drop_Benefit_Project varchar(5) NULL
GO
Alter table CapsPay.Cl_Project_Benefit_Grp Alter Column Drop_Benefit_Sub_Project varchar(5) NULL
GO
Alter table CapsPay.Cf_Fee_Gl Alter Column Drop_acct_id varchar(30) NULL
GO
Alter table CapsPay.Sys_Security_User Alter Column Drop_phone varchar(20) NULL
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Drop_Contract_Type varchar(20) NULL
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Drop_Budget varchar(20) NULL
GO
Alter table CapsPay.Cl_Client Alter Column Drop_Client_Type varchar(20) NULL
GO
Alter table CapsPay.Cl_Client Alter Column Drop_Am_Dept varchar(15) NULL
GO
Alter table CapsPay.Cl_Client Alter Column Drop_calc_fringes smallint NULL
GO
Alter table CapsPay.Cl_Client Alter Column Drop_is_calc_flat_percent smallint NULL
GO
Alter table CapsPay.Cl_Client Alter Column Drop_wage_base_per_project smallint NULL
GO
Alter table CapsPay.Hg_Scale_Rate Alter Column Drop_Contract_Type varchar(20) NULL
GO
Alter table CapsPay.As_Other_Pay_Assignment Alter Column Drop_contract_type varchar(20) NULL
GO
Alter table CapsPay.As_Other_Pay_Assignment Alter Column Drop_Budget varchar(20) NULL
GO




ALTER table CapsPay.Rp_Print_Audit Alter Column Invoice_Group_Id bigint NULL
GO
Alter table CapsPay.Aa_Eor Alter Column Last_Invoice_Num bigint NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment_Credit Alter Column Invoice_Group_Id bigint NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment_Credit Alter Column Timecard_Deduction_Id bigint NULL
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Batch_Id bigint NULL
GO
Alter table CapsPay.Ps_Gtn_Messages Alter Column Pay_Sheet_Id bigint NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Invoice_Group_Id bigint NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Timecard_Deduction_Id bigint NULL
GO
Alter table CapsPay.Pr_Tax_Type Alter Column Symmetry_Id bigint NULL
GO



Alter table CapsPay.Ps_Pay_Sheet Alter Column Pay_Date date NULL
GO
Alter table CapsPay.Pr_Tax_Non_Symmetry Alter Column Effective_Date date NULL
GO

Alter table CapsPay.Cl_Client_Salesperson Alter Column Effective_Date date NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Pay_Date date NULL
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Deduction_Date date NULL
GO
Alter table CapsPay.Ps_Deduction Alter Column Deduction_Date date NULL
GO
Alter table CapsPay.Pa_Batch_Defaults Alter Column Shoot_Date date NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Caps_Weekly_Data Alter Column Last_Paid_Date date NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Caps_Weekly_Data Alter Column Last_Run_Date date NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund Alter Column Effective_Date date NULL
GO
Alter table CapsPay.Ps_Garnishment Alter Column Garnishment_Date date NULL
GO
Alter table CapsPay.Rp_Acaquery Alter Column Wk_End_Date date NULL
GO
Alter table CapsPay.Rp_Acaquery Alter Column Work_Start_Date date NULL
GO
Alter table CapsPay.Rp_Acaquery Alter Column Work_End_Date date NULL
GO



Alter table CapsPay.Cf_Fee_Wcomp Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Cf_Fee_Wcomp Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Hg_Union_Contract_Benefit_Group Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Hg_Union_Contract_Benefit_Group Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Effective_Date datetime NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Ps_Pay_Sheet Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Ps_Pay_Sheet Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Ax_Agent Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Rp_Report Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Aa_Eor Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Deduction_Class Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Pr_Deduction_Class Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Ax_Sales_Person Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Ax_Sales_Person Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Deduction_Limit Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Cl_Client_Benefit_Grp Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_W4_State Alter Column Effective_Date datetime NULL
GO
Alter table CapsPay.Rp_Report_Audit Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Mpiphp_Qualifying_Period Alter Column Qualifying_Period_Start_Date datetime NULL
GO
Alter table CapsPay.Mpiphp_Qualifying_Period Alter Column Qualifying_Period_End_Date datetime NULL
GO
Alter table CapsPay.Mpiphp_Qualifying_Period Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Mpiphp_Qualifying_Period Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Invoice_Group Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp_State Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Futa_Credit_Reduction Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column Effective_Date datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Cl_Client_Coordinators Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Aa_Bank_Check_Num_Audit Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Pr_Futa_Credit_Reduction_Billing Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Aa_Employee_Type Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Aa_Employee_Type Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Client_Rehire Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Invoice Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Tax_Payment Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Rp_Report_Group_Detail Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Gl_Acct Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Effective_Date datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pa_Batch Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Cl_Client_Fee_Loc Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Cl_Client_Fee_Loc Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Cc_Cost_Group_Detail Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Rp_Report_Group_Detail_Project Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Aa_Eor_Invoice_Num Alter Column Lock_Datetime datetime NULL
GO
Alter table CapsPay.Aa_Eor_Status Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Invoice_Messages Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Aa_Eor_Sui Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pa_Batch_Billing Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Pa_Batch_Billing Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Tax_Type_Rate Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Tc_Timecard_Deduction Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Tc_Timecard_Deduction Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Aa_Signatory Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Ps_Deduction Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Ps_Deduction Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Pay_Type Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Cl_Client_Sui Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Rp_Report_Securable Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Ps_Eor_Tax Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment_Credit Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment_Credit Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Ax_Product_Line Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Ps_Garnishment Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Ps_Garnishment Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Ps_Gtn_Messages Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Cl_Project_Benefit_Grp Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Payment Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Payment Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Eo_Eor_Employee_W4_Fed Alter Column Updated_On datetime NULL
GO
Alter table CapsPay.Pr_Tax_Type Alter Column Created_On datetime NULL
GO
Alter table CapsPay.Pr_Tax_Type Alter Column Updated_On datetime NULL
GO




Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Cap_Ytd_Catchup_Amt decimal(16,2)
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Emp_Match_Pct decimal(16,4)
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Emp_Match_Amt decimal(16,2)
GO
Alter table CapsPay.Su_Lookup Alter Column Value_Number decimal(12,6)
GO
Alter table CapsPay.Aa_Eor Alter Column Max_Pmt_Amt decimal(18,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Rate decimal(16,4)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Not_Before_Client_Total_Gross decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Min_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Min_Person_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Cap_Person_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Min_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Cap_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Min_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Cap_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Cap_Total_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Cap_Ytd_Limit_Amt decimal(16,2)
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Emp_Match_Pct decimal(16,4)
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Emp_Match_Amt decimal(16,2)
GO
Alter table CapsPay.Cl_Client_Fee_Loc Alter Column Limit decimal(16,2)
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Amount decimal(9,6)
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Cap_Daily decimal(9,2)
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Cap_Episode decimal(9,2)
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Cap_Project decimal(9,2)
GO
Alter table CapsPay.Fr_Fringe_Line_Detail Alter Column Cap_Annual decimal(9,2)
GO
Alter table CapsPay.Cl_Client_Ot_Prem_Mult Alter Column Ot_Prem_Mult_Dec decimal(9,6)
GO
Alter table CapsPay.Tc_Timecard_Day Alter Column Sag_Makeup_Ward_To_Out decimal(9,2)
GO
Alter table CapsPay.Tc_Timecard_Day Alter Column Sag_Makeup_Ward_From_In decimal(9,2)
GO
Alter table CapsPay.Aa_Eor_Sui Alter Column Rate decimal(11,6)
GO
Alter table CapsPay.Pr_Pay_Type Alter Column Scale decimal(16,4)
GO
Alter table CapsPay.Cl_Client_Sui Alter Column Rate decimal(11,6)
GO
Alter table CapsPay.Hg_Rule_Long_Day Alter Column Penalty_Start_Hours decimal(9,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Rate decimal(16,4)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Not_Before_Client_Total_Gross decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Min_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Min_Person_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Cap_Person_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Min_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Cap_Person_Day_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Min_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Cap_Person_Period_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Cap_Total_Invoice_Amt decimal(16,2)
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Cap_Ytd_Limit_Amt decimal(16,2)
GO
Alter table CapsPay.Hg_Ot_Rule_Header Alter Column Daily_Unpaid_Travel decimal(9,2)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Rate decimal(16,4)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Actual_Work_Hours decimal(9,2)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Pay_Units decimal(9,2)
GO


Alter table CapsPay.Cf_Fee_Wcomp Alter Column Fee_Type_Id int NULL
GO
Alter table CapsPay.Cf_Fee_Wcomp Alter Column Updated_By int NULL
GO
Alter table CapsPay.Hg_Union_Contract_Benefit_Group Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp Alter Column Update_Count int NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp Alter Column Updated_By int NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Updated_By int NULL
GO
Alter table CapsPay.Ps_Pay_Sheet Alter Column Pay_Year int NULL
GO
Alter table CapsPay.Ps_Pay_Sheet Alter Column Pay_Year_Month int NULL
GO
Alter table CapsPay.Ps_Pay_Sheet Alter Column Project_Employee_Id int NULL
GO
Alter table CapsPay.Ps_Pay_Sheet Alter Column Updated_By int NULL
GO
Alter table CapsPay.Rp_Print_Audit Alter Column Report_Audit_Id int NULL
GO
Alter table CapsPay.Hg_Meal_Penalty_Detail Alter Column Grace_Period_2 int NULL
GO
Alter table CapsPay.Ax_Agent Alter Column Updated_By int NULL
GO
Alter table CapsPay.Rp_Report Alter Column Updated_By int NULL
GO
Alter table CapsPay.Aa_Eor Alter Column Update_Count int NULL
GO
Alter table CapsPay.Aa_Eor Alter Column Updated_By int NULL
GO
Alter table CapsPay.Su_Tax_Rate Alter Column Print_Order int NULL
GO
Alter table CapsPay.Pr_Deduction_Class Alter Column Updated_By int NULL
GO
Alter table CapsPay.Pr_Deduction_Limit Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_W4_State Alter Column Eor_Employee_Id int NULL
GO
Alter table CapsPay.Rp_Report_Audit Alter Column Report_Id int NULL
GO
Alter table CapsPay.Mpiphp_Qualifying_Period Alter Column Update_Count int NULL
GO
Alter table CapsPay.Mpiphp_Qualifying_Period Alter Column Updated_By int NULL
GO
Alter table CapsPay.Pr_Invoice_Group Alter Column Project_Id int NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp_State Alter Column Eor_Loan_Out_Corp_Id int NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp_State Alter Column Update_Count int NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp_State Alter Column Updated_By int NULL
GO
Alter table CapsPay.Rp_Report_Column Alter Column Report_Id int NULL
GO
Alter table CapsPay.Pr_Futa_Credit_Reduction Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column Eor_Employee_Id int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cl_Client_Coordinators Alter Column Client_Id int NULL
GO
Alter table CapsPay.Cl_Client_Coordinators Alter Column Coordinator_User_Id int NULL
GO
Alter table CapsPay.Cl_Client_Coordinators Alter Column Updated_By int NULL
GO
Alter table CapsPay.Aa_Bank_Check_Num_Audit Alter Column Updated_By int NULL
GO
Alter table CapsPay.Rp_Report_Group Alter Column Updated_By int NULL
GO
Alter table CapsPay.Pr_Futa_Credit_Reduction_Billing Alter Column Updated_By int NULL
GO
Alter table CapsPay.Aa_Employee_Type Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Client_Rehire Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Client_Id int NULL
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Fee_Type_Id int NULL
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Not_Before_Client_Payroll_Weeks int NULL
GO
Alter table CapsPay.Rp_Report_Group_Detail Alter Column Updated_By int NULL
GO
Alter table CapsPay.Pr_Gl_Acct Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cl_Client_Fee_Loc Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cc_Cost_Group_Detail Alter Column Updated_By int NULL
GO
Alter table CapsPay.Rp_Report_Group_Detail_Project Alter Column Updated_By int NULL
GO
Alter table CapsPay.Aa_Eor_Invoice_Num Alter Column Lock_User int NULL
GO
Alter table CapsPay.Cl_Client_Prod_Job_Num Alter Column Updated_By int NULL
GO
Alter table CapsPay.Aa_Eor_Status Alter Column Update_Count int NULL
GO
Alter table CapsPay.Aa_Eor_Status Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cc_Cost_Group_Overhead Alter Column Cat_Type_Id int NULL
GO
Alter table CapsPay.Aa_Eor_Sui Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cl_Client_Salesperson Alter Column Client_Id int NULL
GO
Alter table CapsPay.Pa_Batch_Billing Alter Column Fee_Type_Id int NULL
GO
Alter table CapsPay.Pa_Batch_Billing Alter Column Updated_By int NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Pay_Year int NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Pay_Year_Month int NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Project_Employee_Id int NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Eor_Employee_Id int NULL
GO
Alter table CapsPay.Pr_Invoice_Sheet Alter Column Updated_By int NULL
GO
Alter table CapsPay.Tc_Timecard_Deduction Alter Column Updated_By int NULL
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Updated_By int NULL
GO
Alter table CapsPay.Aa_Signatory Alter Column Updated_By int NULL
GO
Alter table CapsPay.Ps_Deduction Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cl_Client_Sui Alter Column Updated_By int NULL
GO
Alter table CapsPay.Rp_Report_Securable Alter Column Updated_By int NULL
GO
Alter table CapsPay.Ps_Eor_Tax Alter Column Pay_Year_Month int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment_Credit Alter Column Eor_Employee_Garnishment_Id int NULL
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Overhead_Type_Cc_Id SMALLINT NULL
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Overhead_Type_Uf_Id SMALLINT NULL
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Project_Id int NULL
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Fee_Type_Id int NULL
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Fee_Type_Id int NULL
GO
Alter table CapsPay.Hg_Consec_Day_Rule Alter Column Rounding_Mins int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund Alter Column Updated_By int NULL
GO
Alter table CapsPay.Ps_Garnishment Alter Column Eor_Employee_Garnishment_Id int NULL
GO
Alter table CapsPay.Ps_Garnishment Alter Column Updated_By int NULL
GO
Alter table CapsPay.Pr_Pay_Type_Fee_Class Alter Column Pay_Type_Id int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit Alter Column Eor_Employee_Minor_Trust_Fund_Id int NULL
GO
Alter table CapsPay.Cl_Project_Benefit_Grp Alter Column Updated_By int NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Rule Alter Column Min_Employees_Count int NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Rule Alter Column Max_Employee_Count int NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Rule Alter Column Rehired_Months int NULL
GO
Alter table CapsPay.Ps_Payment Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Payment Alter Column Eor_Employee_Id int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Payment Alter Column Updated_By int NULL
GO
Alter table CapsPay.Cf_Fee_Gl Alter Column Fee_Type_Id int NULL
GO
Alter table CapsPay.Cf_Fee_Gl Alter Column Glacct_Id int NULL
GO
Alter table CapsPay.Cl_Client Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_W4_Fed Alter Column Eor_Employee_Id int NULL
GO
Alter table CapsPay.Eo_Eor_Employee_W4_Fed Alter Column Updated_By int NULL
GO
Alter table CapsPay.Pr_Tax_Type Alter Column Updated_By int NULL
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Employee_Type_Id smallint NULL
GO
Alter table CapsPay.Rp_Report_Audit Alter Column Viewed_Count smallint NULL
GO
Alter table CapsPay.Cc_Cost_Group_Overhead Alter Column Overhead_Type_Id smallint NULL
GO
Alter table CapsPay.Cl_Client_Salesperson Alter Column Sales_Person_Id smallint NULL
GO
Alter table CapsPay.Cf_Fee_Type Alter Column Overhead_Type_Id smallint NULL
GO
Alter table CapsPay.Cl_Project Alter Column Tracking_Key_Set_Id smallint NULL
GO
Alter table CapsPay.Hg_Consec_Day_Rule Alter Column Must_Work_Before smallint NULL
GO
Alter table CapsPay.Hg_Consec_Day_Rule Alter Column Must_Work_After smallint NULL
GO
Alter table CapsPay.Su_Paytype_Mapping Alter Column Meal_Penalty smallint NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Ps_Pay_Sheet Alter Column Is_Paper_Less tinyint NULL
GO
Alter table CapsPay.Pr_Invoice_Group Alter Column Office_Id tinyint NULL
GO
Alter table CapsPay.Cc_Cat_Type Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Cc_Cost_Code Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Cc_Cost_Group Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Aa_Eor_Status Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Cc_Cost_Group_Overhead Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Pr_Vendor Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Cc_Overhead_Type Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Cl_Client_Sui Alter Column Eor_Id tinyint NULL
GO
Alter table CapsPay.Pr_Pay_Type_Fee_Class Alter Column Fee_Class_Id tinyint NULL
GO
Alter table CapsPay.Cl_Client Alter Column Eor_Id tinyint NULL
GO


Alter table CapsPay.Cf_Fee_Wcomp Alter Column Work_Comp_Type varchar(20)
GO
Alter table CapsPay.Hg_Union_Contract_Benefit_Group Alter Column Union_Code varchar(20)
GO
Alter table CapsPay.Hg_Union_Contract_Benefit_Group Alter Column Rate_Group varchar(20)
GO
Alter table CapsPay.Hg_Union_Contract_Benefit_Group Alter Column Production_Code varchar(20)
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp Alter Column Corp_Name varchar(45)
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp Alter Column Fed_Id varchar(11)
GO
Alter table CapsPay.Eo_Eor_Employee Alter Column Status varchar(2)
GO
Alter table CapsPay.Rp_Print_Audit Alter Column Report_Name_Id varchar(200)
GO
Alter table CapsPay.Rp_Print_Audit Alter Column Err_Msg varchar(255)
GO
Alter table CapsPay.Sys_Security_Question Alter Column Security_Question_Text varchar(100)
GO
Alter table CapsPay.Su_Minor_Trust Alter Column Gl_Acct varchar(30)
GO
Alter table CapsPay.Ax_Agent Alter Column Addr_Line_1 varchar(40)
GO
Alter table CapsPay.Ax_Agent Alter Column City varchar(20)
GO
Alter table CapsPay.Ax_Agent Alter Column State varchar(15)
GO
Alter table CapsPay.Ax_Agent Alter Column Zip varchar(10)
GO
Alter table CapsPay.Ax_Agent Alter Column Country varchar(25)
GO
Alter table CapsPay.Aa_Eor Alter Column Corp_Code varchar(8)
GO
Alter table CapsPay.Aa_Eor Alter Column Corp_Name varchar(45)
GO
Alter table CapsPay.Aa_Eor Alter Column Dba_Name varchar(45)
GO
Alter table CapsPay.Aa_Eor Alter Column Fed_Id varchar(10)
GO
Alter table CapsPay.Aa_Eor Alter Column Sui_Id varchar(20)
GO
Alter table CapsPay.Aa_Eor Alter Column Accountmate_Db varchar(45)
GO
Alter table CapsPay.Aa_Eor Alter Column Addr_Line_1 varchar(45)
GO
Alter table CapsPay.Aa_Eor Alter Column City varchar(45)
GO
Alter table CapsPay.Aa_Eor Alter Column State varchar(15)
GO
Alter table CapsPay.Aa_Eor Alter Column Zip varchar(10)
GO
Alter table CapsPay.Aa_Eor Alter Column Country varchar(25)
GO
Alter table CapsPay.Aa_Eor Alter Column Logo_Path varchar(200)
GO
Alter table CapsPay.Aa_Eor Alter Column Employer_Number varchar(10)
GO
Alter table CapsPay.Aa_Bank Alter Column Gl_Acct varchar(30)
GO
Alter table CapsPay.Aa_Bank Alter Column Country varchar(25)
GO
Alter table CapsPay.Hg_Contract Alter Column Am_Contract_Type varchar(45)
GO
Alter table CapsPay.Pr_Deduction_Type Alter Column Gl_Acct varchar(30)
GO
Alter table CapsPay.Cl_Client_Billing_Contact Alter Column Am_Customer_Num varchar(10)
GO
Alter table CapsPay.Pr_Invoice_Group Alter Column Status varchar(15)
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp_State Alter Column State varchar(2)
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp_State Alter Column State_Registration_Id varchar(45)
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp_State Alter Column Status varchar(3)
GO
Alter table CapsPay.Fr_Fringe_Rule Alter Column Fringe_Description varchar(255)
GO
Alter table CapsPay.Fr_Fringe_Type Alter Column Fringe_Sub_Type varchar(50)
GO
Alter table CapsPay.Fr_Fringe_Type Alter Column Lia_Gl_Acct varchar(30)
GO
Alter table CapsPay.Fr_Fringe_Type Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Cc_Benefit_Group Alter Column Email varchar(90)
GO
Alter table CapsPay.Em_Project_Employee_Expense Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Em_Project_Employee_Expense Alter Column Tk2_Val varchar(15)
GO
Alter table CapsPay.Em_Project_Employee_Expense Alter Column Tk3_Val varchar(15)
GO
Alter table CapsPay.Em_Project_Employee_Expense Alter Column Tk4_Val varchar(15)
GO
Alter table CapsPay.Em_Project_Employee_Expense Alter Column Tk5_Val varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Line Alter Column Pay_Type_Code varchar(15)
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column Addr_Line_1 varchar(50)
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column City varchar(50)
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column State varchar(2)
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column Zip varchar(10)
GO
Alter table CapsPay.Eo_Eor_Employee_Address Alter Column Country varchar(2)
GO
Alter table CapsPay.Cl_Client_Costcode_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Tc_Fringe Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Cl_Client_Fee Alter Column Am_Customer_Num varchar(10)
GO
Alter table CapsPay.Cc_Cost_Code Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Cc_Cost_Code Alter Column Description varchar(250)
GO
Alter table CapsPay.Cc_Cost_Code Alter Column Acct_Type varchar(10)
GO
Alter table CapsPay.Cc_Cost_Group Alter Column Cost_Group varchar(20)
GO
Alter table CapsPay.Cc_Cost_Group Alter Column Description varchar(60)
GO
Alter table CapsPay.Tc_Expense Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Tc_Expense Alter Column Tk2_Val varchar(15)
GO
Alter table CapsPay.Tc_Expense Alter Column Tk3_Val varchar(15)
GO
Alter table CapsPay.Tc_Expense Alter Column Tk4_Val varchar(15)
GO
Alter table CapsPay.Tc_Expense Alter Column Tk5_Val varchar(15)
GO
Alter table CapsPay.Cc_Cost_Group_Detail Alter Column Description varchar(250)
GO
Alter table CapsPay.As_Expense_Assignment Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Day_Keys varchar(10)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk1_From varchar(20)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk2_From varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk3_From varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk4_From varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk5_From varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk1_To varchar(20)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk2_To varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk3_To varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk4_To varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk5_To varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Map_Type varchar(10)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk2_Val varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk3_Val varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk4_Val varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Mapping Alter Column Tk5_Val varchar(15)
GO
Alter table CapsPay.Tc_Other_Pay Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Aa_Eor_State Alter Column State varchar(2)
GO
Alter table CapsPay.Aa_Eor_State Alter Column Employer_State_Id_Number varchar(25)
GO
Alter table CapsPay.Aa_Eor_State Alter Column State_Unemployment_Number varchar(25)
GO
Alter table CapsPay.Aa_Eor_State Alter Column Accountmate_Db varchar(45)
GO
Alter table CapsPay.Aa_Eor_Status Alter Column Eor_Year varchar(4)
GO
Alter table CapsPay.Aa_Eor_Status Alter Column Eor_Status varchar(20)
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment Alter Column Day_Type varchar(15)
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment Alter Column Day_Number varchar(10)
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment Alter Column Day_Of_Week varchar(10)
GO
Alter table CapsPay.Cc_Cost_Group_Overhead Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Ax_Office Alter Column Addr_Line_2 varchar(45)
GO
Alter table CapsPay.Ax_Office Alter Column Office_Abrev varchar(10)
GO
Alter table CapsPay.Ax_Office Alter Column Phone varchar(20)
GO
Alter table CapsPay.Ax_Office Alter Column Fax varchar(20)
GO
Alter table CapsPay.Ax_Office Alter Column Check_Memo varchar(255)
GO
Alter table CapsPay.Cl_Client_Salesperson Alter Column Am_Customer_Num varchar(10)
GO
Alter table CapsPay.Pa_Batch_Billing Alter Column Calc_By varchar(5)
GO
Alter table CapsPay.Pr_Vendor Alter Column Addr_Line_1 varchar(45)
GO
Alter table CapsPay.Pr_Vendor Alter Column Addr_Line_2 varchar(45)
GO
Alter table CapsPay.Pr_Vendor Alter Column City varchar(45)
GO
Alter table CapsPay.Pr_Vendor Alter Column State varchar(15)
GO
Alter table CapsPay.Pr_Vendor Alter Column Zip varchar(10)
GO
Alter table CapsPay.Pr_Vendor Alter Column Country varchar(25)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk2_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk3_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk4_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk5_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk6_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk7_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk8_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk9_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Tk10_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Deduction Alter Column Note varchar(255)
GO
Alter table CapsPay.Ps_Deduction Alter Column Calc_By varchar(5)
GO
Alter table CapsPay.Pr_Pay_Type Alter Column Rev_Mask varchar(30)
GO
Alter table CapsPay.Pr_Pay_Type Alter Column Exp_Mask varchar(30)
GO
Alter table CapsPay.Eo_Eor_Employee_Garnishment Alter Column Pay_Cycle varchar(2)
GO
Alter table CapsPay.As_Expense_Definition Alter Column Expense_Description varchar(255)
GO
Alter table CapsPay.As_Expense_Definition Alter Column Am_Pay_Code varchar(5)
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Tk6_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Tk7_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Tk8_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Tk9_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping Alter Column Tk10_Val varchar(15)
GO
Alter table CapsPay.Ps_Eor_Tax Alter Column Country varchar(2)
GO
Alter table CapsPay.Ax_Disk_Format Alter Column Disk_Format varchar(20)
GO
Alter table CapsPay.Ax_Disk_Format Alter Column Am_Customer_Num varchar(10)
GO
Alter table CapsPay.Sick_Time_Accrual_Caps_Weekly_Data Alter Column City varchar(100)
GO
Alter table CapsPay.Hg_Ot_Rule_Header Alter Column Wk_Tot_Days_To_Count varchar(5)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column A_Document varchar(3)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column A_Issuing_Authority varchar(128)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column A_Document_Num varchar(45)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column B_Document varchar(3)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column B_Issuing_Authority varchar(128)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column B_Document_Num varchar(45)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column C_Document varchar(3)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column C_Issuing_Authority varchar(128)
GO
Alter table CapsPay.Eo_Eor_Employee_I9 Alter Column C_Document_Num varchar(45)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk2_Val varchar(15)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk3_Val varchar(15)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk4_Val varchar(15)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk5_Val varchar(15)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk6_Val varchar(15)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk7_Val varchar(15)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk8_Val varchar(15)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk9_Val varchar(15)
GO
Alter table CapsPay.Cl_Project_Batch_Fee Alter Column Tk10_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk2_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk3_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk4_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk5_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk6_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk7_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk8_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk9_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Fee Alter Column Tk10_Val varchar(15)
GO
Alter table CapsPay.Sick_Time_Accrual_Processed_Data Alter Column City varchar(100)
GO
Alter table CapsPay.Sick_Time_Accrual_Processed_History_Data Alter Column City varchar(100)
GO
Alter table CapsPay.Cf_Wc_Group Alter Column Rev_Gl_Acct varchar(30)
GO
Alter table CapsPay.Pr_Pay_Type_Fee_Class Alter Column Fee_Class varchar(10)
GO
Alter table CapsPay.Pa_Batch_Gross_Costcode_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Pa_Batch_Gross_Costcode_Mapping Alter Column Tk6_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Gross_Costcode_Mapping Alter Column Tk7_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Gross_Costcode_Mapping Alter Column Tk8_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Gross_Costcode_Mapping Alter Column Tk9_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Gross_Costcode_Mapping Alter Column Tk10_Val varchar(15)
GO
Alter table CapsPay.Sys_Security_User Alter Column Last_Name varchar(200)
GO
Alter table CapsPay.Su_Location Alter Column Zip varchar(10)
GO
Alter table CapsPay.Su_Location Alter Column Country varchar(25)
GO
Alter table CapsPay.Su_Location Alter Column Geocode varchar(40)
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk1_Val varchar(20)
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk6_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk7_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk8_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk9_Val varchar(15)
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping Alter Column Tk10_Val varchar(15)
GO
Alter table CapsPay.Cl_Client Alter Column Client_Name varchar(100)
GO
Alter table CapsPay.Cl_Client Alter Column Client_Coordinator_Email varchar(150)
GO
Alter table CapsPay.Cl_Client Alter Column Am_Customer_Num varchar(15)
GO
Alter table CapsPay.Cl_Client Alter Column Home_Venue varchar(10)
GO
Alter table CapsPay.Cl_Project_Location Alter Column Country varchar(25)
GO
Alter table CapsPay.Sick_Time_City_Zip_Code_Mapping Alter Column City varchar(100)
GO
Alter table CapsPay.Sick_Time_City_Zip_Code_Mapping Alter Column Zip varchar(10)
GO
Alter table CapsPay.Sick_Time_City_Zip_Code_Mapping Alter Column County varchar(100)
GO
Alter table CapsPay.Rp_Acaquery Alter Column First_Name varchar(50)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Last_Name varchar(50)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Gender varchar(50)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Zip varchar(50)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Ssn varchar(11)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Parent_Client_Name varchar(50)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Occ_Description varchar(128)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Union_Ind varchar(10)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Phbp_Ind varchar(50)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Rate_Units varchar(3)
GO
Alter table CapsPay.Rp_Acaquery Alter Column Location varchar(50)
GO
Alter table CapsPay.Pr_Tax_Type Alter Column Tax_Type varchar(50)
GO
Alter table CapsPay.Pr_Tax_Type Alter Column Description varchar(255)
GO
Alter table CapsPay.Pr_Tax_Type Alter Column State varchar(2)
GO
Alter table CapsPay.Pr_Tax_Type Alter Column Rev_Gl_Acct varchar(30)
GO
Alter table CapsPay.As_Other_Pay_Assignment Alter Column Tk1_Val varchar(20)
GO



Alter table CapsPay.Aa_Eor Alter Column Is_Active bit NULL
GO
Alter table CapsPay.Aa_Eor Alter Column Is_Deleted bit NULL
GO
Alter table CapsPay.Ax_Office Alter Column Is_Virtual_Office bit NULL
GO
Alter table CapsPay.Cl_Client Alter Column Is_Hide_Gross_From_Project_User bit NULL
GO
Alter table CapsPay.Cl_Client Alter Column Is_Unlock_Comm_Occ_Pay_Rates bit NULL
GO
Alter table CapsPay.Cl_Client_Coordinators Alter Column Is_Deleted bit NULL
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction Alter Column Is_Zero_Net bit NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp Alter Column Is_Active bit NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp Alter Column Is_Deleted bit NULL
GO
Alter table CapsPay.Eo_Eor_Loan_Out_Corp_State Alter Column Is_Deleted bit NULL
GO
Alter table CapsPay.Hg_Consec_Day_Rule Alter Column Is_Must_Be_Day_1_5 bit NULL
GO
Alter table CapsPay.Hg_Consec_Day_Rule_Detail Alter Column Is_Include_In_Wkly_Ot_Total bit NULL
GO
Alter table CapsPay.Hg_Contract Alter Column Is_Prev_Wk_Consec_Days bit NULL
GO
Alter table CapsPay.Hg_Contract Alter Column Is_Ndb_Allowed bit NULL
GO
Alter table CapsPay.Hg_Contract Alter Column Is_Non_Union bit NULL
GO
Alter table CapsPay.Hg_Meal_Penalty_Detail Alter Column Is_Grace_Period_2_Diff bit NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Header Alter Column Is_Prev_Wk_Consec_Days bit NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Header Alter Column Is_Sunday_Is_Day_7 bit NULL
GO
Alter table CapsPay.Hg_Ot_Rule_Header Alter Column Is_Wk_Tot_Include_Travel bit NULL
GO
Alter table CapsPay.Hg_Rule_Long_Day Alter Column Is_Replace_Hours_After_Penalty bit NULL
GO
Alter table CapsPay.Hg_Schedule_Occupation Alter Column Is_Calc_Prod_Fee bit NULL
GO
Alter table CapsPay.Hg_Union_Contract_Deduction Alter Column Is_Zero_Net bit NULL
GO
Alter table CapsPay.Mpiphp_Qualifying_Period Alter Column Is_Deleted bit NULL
GO
Alter table CapsPay.Pr_Pay_Type Alter Column Is_Artist bit NULL
GO
Alter table CapsPay.Pr_Pay_Type Alter Column Is_Show_Hours bit NULL
GO
Alter table CapsPay.Pr_Pay_Type Alter Column Is_Show_Location bit NULL
GO
Alter table CapsPay.Pr_Vendor Alter Column Is_Active bit NULL
GO
Alter table CapsPay.Rp_Param Alter Column Is_Ignore_If_Empty bit NULL
GO
Alter table CapsPay.Rp_Report Alter Column Is_Check bit NULL
GO
Alter table CapsPay.Rp_Report Alter Column Is_Run_By_Invoice bit NULL
GO
Alter table CapsPay.Rp_Report_Audit Alter Column Is_Crystal bit NULL
GO
Alter table CapsPay.Rp_Report_Audit Alter Column Is_Pdf_Only bit NULL
GO
Alter table CapsPay.Rp_Report_Audit Alter Column Is_User_Viewable bit NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Caps_Weekly_Data Alter Column Is_Processed bit NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Processed_Data Alter Column Is_Eligible bit NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Processed_History_Data Alter Column Is_Eligible bit NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Rule Alter Column Is_Balance_Carry_Over bit NULL
GO
Alter table CapsPay.Sick_Time_Accrual_Rule Alter Column Is_Carry_On_Rehire bit NULL
GO
Alter table CapsPay.Tc_Fringe Alter Column Is_Payout_Pending bit NULL
GO
Alter table CapsPay.Tc_Timecard_Header Alter Column Is_Allow_Partial_Work_Week bit NULL
GO