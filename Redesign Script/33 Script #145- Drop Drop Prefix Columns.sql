--SELECT t.name,c.name,'Alter table '++SCHEMA_NAME(schema_id)+'.'+t.name+' DROP Column '+c.name+CHAR(10)+'GO'
--FROM sys.tables t JOIN sys.columns c ON c.object_id = t.object_id
--WHERE c.name LIKE 'Drop%'
--AND t.name NOT LIKE 'Drop%'


Alter table CapsPay.Hg_Meal_Penalty_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.Hg_Meal_Penalty_Assignment DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Meal_Penalty_Assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.Hg_Meal_Penalty_Assignment DROP Column Drop_Project_Special_Rule
GO
Alter table CapsPay.Hg_Union_Contract_Deduction DROP Column Drop_bank_account
GO
Alter table CapsPay.Hg_Union_Contract_Deduction DROP Column Drop_bank_route
GO
Alter table CapsPay.Hg_Union_Contract_Deduction DROP Column Drop_zz_cdedcode
GO
Alter table CapsPay.Hg_Union_Contract_Deduction DROP Column Drop_zz_cdedtype
GO
Alter table CapsPay.Hg_Union_Contract_Deduction DROP Column Drop_zz_check_max
GO
Alter table CapsPay.Hg_Union_Contract_Deduction DROP Column Drop_zz_is_apply
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_birth_date
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_citizen_status
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_email
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_employee_number
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ethnicity
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_first_name
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_7
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_8
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_9
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_SSN_last_4
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_zz_am_last_worked
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_zz_employee_type
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_1
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_2
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_3
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_4
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_5
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_ssn_6
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_last_name
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_middle_initial
GO
--Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_nra_expiry_date
--GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_phone1
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_phone2
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_SSN
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_gender
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_home_department
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_home_division
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_home_venue
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_is_cfwt_exempt
GO
Alter table CapsPay.Eo_Eor_Employee DROP Column Drop_is_ssn_verified
GO
Alter table CapsPay.Ps_Pay_Sheet DROP Column Drop_status
GO
Alter table CapsPay.Cf_Wc_State DROP Column Drop_zz_wc_code
GO
Alter table CapsPay.Cf_Wc_State DROP Column Drop_zz_wc_group
GO
Alter table CapsPay.Pr_Tax_Non_Symmetry DROP Column Drop_idClient
GO
--Alter table CapsPay.Pr_Tax_Non_Symmetry DROP Column Drop_idEor
--GO
Alter table CapsPay.Su_Tax_Rate DROP Column Drop_idClient
GO
Alter table CapsPay.Aa_Bank DROP Column Drop_address_1
GO
Alter table CapsPay.Aa_Bank DROP Column Drop_address_2
GO
Alter table CapsPay.Aa_Bank DROP Column Drop_full_name
GO
Alter table CapsPay.Hg_Contract DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Contract DROP Column Drop_zz_time_rounding_code
GO
Alter table CapsPay.Hg_Contract DROP Column Drop_zz_time_rounding_mins
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk8_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk9_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_union_id
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_wcomp_type_code
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk2_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk3_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk4_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk5_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk6_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk7_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_occ_description
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_oldIdTracking_key
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_prev_timecard_type
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_timecard_type
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk1_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Tk10_Val
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_calc_error
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_contract_name
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_fringe_name
GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_idFringe
GO
--Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_Is_Deleted
--GO
Alter table CapsPay.Tc_Timecard_Header DROP Column Drop_occ_code
GO
Alter table CapsPay.Cl_Client_Benefit_Grp DROP Column Drop_zz_benefit_grp
GO
Alter table CapsPay.Su_Work_Status DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Min_Call_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.Hg_Min_Call_Assignment DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Min_Call_Assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.Hg_Min_Call_Assignment DROP Column Drop_Project_Special_Rule
GO
Alter table CapsPay.Pr_Deduction_Type DROP Column Drop_idw2_category
GO
Alter table CapsPay.Pr_Deduction_Type DROP Column Drop_zz_cdedcode
GO
Alter table CapsPay.Pr_Deduction_Type DROP Column Drop_zz_tax_type
GO
Alter table CapsPay.Su_Work_Zone DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Cl_Client_Billing_Contact DROP Column Drop_Client_Name
GO
Alter table CapsPay.Cl_Client_Billing_Contact DROP Column Drop_contact_dear
GO
Alter table CapsPay.Rp_Report_Audit DROP Column Drop_id_file_server
GO
Alter table CapsPay.Em_Project_Employee DROP Column Drop_Am_Dept
GO
Alter table CapsPay.Em_Project_Employee DROP Column Drop_zz_email
GO
Alter table CapsPay.Pr_Invoice_Group DROP Column Drop_zz_cinvno
GO
Alter table CapsPay.Pr_Invoice_Group DROP Column Drop_zz_custno
GO
Alter table CapsPay.Ax_Work_Comp_Def DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Night_Premium_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.Hg_Night_Premium_Assignment DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Night_Premium_Assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.Hg_Night_Premium_Assignment DROP Column Drop_Project_Special_Rule
GO
Alter table CapsPay.Hg_Schedule DROP Column Drop_timecard_type
GO
Alter table CapsPay.Fr_Fringe_Type DROP Column Drop_rev_gl_acct
GO
Alter table CapsPay.Cc_Benefit_Group DROP Column Drop_fax
GO
Alter table CapsPay.Cc_Benefit_Group DROP Column Drop_phone2
GO
Alter table CapsPay.Rp_Report_Param DROP Column Drop_zz_crptid
GO
Alter table CapsPay.Rp_Report_Param DROP Column Drop_zz_filter
GO
Alter table CapsPay.Rp_Report_Param DROP Column Drop_zz_param_type
GO
Alter table CapsPay.Rp_Report_Param DROP Column Drop_zz_source_display_value
GO
Alter table CapsPay.Rp_Report_Param DROP Column Drop_zz_source_report_value
GO
Alter table CapsPay.Rp_Report_Param DROP Column Drop_zz_source_table
GO
Alter table CapsPay.Aa_Bank_Check_Num DROP Column Drop_zz_last_check_num
GO
Alter table CapsPay.Hg_Prod_Fee_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.Hg_Prod_Fee_Assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.Hg_Prod_Fee_Assignment DROP Column Drop_project_special_rule
GO
Alter table CapsPay.Aa_Employee_Type DROP Column Drop_is_corp
GO
Alter table CapsPay.Tc_Fringe DROP Column Drop_episode_val
GO
Alter table CapsPay.Cl_Client_Fee DROP Column Drop_zz_ccostcode
GO
Alter table CapsPay.Cl_Client_Fee DROP Column Drop_zz_cfeetype
GO
Alter table CapsPay.Cl_Client_Fee DROP Column Drop_zz_cohtype
GO
Alter table CapsPay.Cl_Client_Fee DROP Column Drop_zz_idcost_code
GO
Alter table CapsPay.Cl_Client_Fee DROP Column Drop_zz_idoverhead_type
GO
Alter table CapsPay.Pr_Tax_Payment DROP Column Drop_Is_Send_To_Gl
GO
Alter table CapsPay.Rp_Report_Group_Detail DROP Column Drop_zz_crptgrpid
GO
Alter table CapsPay.Rp_Report_Group_Detail DROP Column Drop_zz_crptid
GO
Alter table CapsPay.Hg_Rest_Violation_Rule_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.Hg_Rest_Violation_Rule_Assignment DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Rest_Violation_Rule_Assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction DROP Column Drop_bank_account
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction DROP Column Drop_union_id
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction DROP Column Drop_zz_cdedcode
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction DROP Column Drop_zz_cdedtype
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction DROP Column Drop_zz_cempno
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction DROP Column Drop_zz_check_max
GO
Alter table CapsPay.Eo_Eor_Employee_Deduction DROP Column Drop_zz_is_apply
GO
Alter table CapsPay.Pa_Batch DROP Column Drop_idInvoice_group
GO
Alter table CapsPay.Pa_Batch DROP Column Drop_Project_Special_Rule
GO
Alter table CapsPay.Tc_Expense DROP Column Drop_Expense_Non_Taxable
GO
Alter table CapsPay.Tc_Expense DROP Column Drop_oldIdTracking_key
GO
Alter table CapsPay.Cl_Client_Fee_Loc DROP Column Drop_zz_ccustno
GO
Alter table CapsPay.Cl_Client_Fee_Loc DROP Column Drop_zz_cfeetype
GO
Alter table CapsPay.Cl_Client_Fee_Loc DROP Column Drop_zz_idEor
GO
Alter table CapsPay.Cl_Client_Fee_Loc DROP Column Drop_zz_state
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk1_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk10_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk2_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk3_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk4_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk5_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk6_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk7_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk8_Val
GO
Alter table CapsPay.Fr_Fringe_Line_Detail DROP Column Drop_Tk9_Val
GO
Alter table CapsPay.Cc_Cost_Group_Detail DROP Column Drop_zz_ccattype
GO
Alter table CapsPay.Cc_Cost_Group_Detail DROP Column Drop_zz_ccostcode
GO
Alter table CapsPay.Cc_Cost_Group_Detail DROP Column Drop_zz_ccostgrp
GO
Alter table CapsPay.As_Expense_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.As_Expense_Assignment DROP Column Drop_contract_type
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment DROP Column Drop_contract_type
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment DROP Column Drop_Project_Special_Rule
GO
Alter table CapsPay.Fr_Fringe_Rule_Assignment DROP Column Drop_sub_contract_type
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_calc_error
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_g_waive_150
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_g_waive_NP
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_idPremiumPay
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_occ_code
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_occ_description
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_oldIdTracking_key
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_startOfWeek
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_total_paid_hours
GO
Alter table CapsPay.Tc_Timecard_Day DROP Column Drop_total_work_hours
GO
Alter table CapsPay.Cc_Cost_Group_Overhead DROP Column Drop_zz_cat_type
GO
Alter table CapsPay.Cc_Cost_Group_Overhead DROP Column Drop_zz_cost_group
GO
Alter table CapsPay.Cc_Cost_Group_Overhead DROP Column Drop_zz_overhead_type
GO
Alter table CapsPay.Ax_Office DROP Column Drop_email
GO
Alter table CapsPay.Pa_Batch_Billing DROP Column Drop_line
GO
Alter table CapsPay.Pr_Invoice_Sheet DROP Column Drop_status
GO
--Alter table CapsPay.Tc_Expense_new DROP Column Drop_Expense_Non_Taxable
--GO
--Alter table CapsPay.Tc_Expense_new DROP Column Drop_oldIdTracking_key
--GO
--Alter table CapsPay.Rp_Report_Param_Old DROP Column Drop_zz_crptid
--GO
--Alter table CapsPay.Rp_Report_Param_Old DROP Column Drop_zz_filter
--GO
--Alter table CapsPay.Rp_Report_Param_Old DROP Column Drop_zz_param_type
--GO
--Alter table CapsPay.Rp_Report_Param_Old DROP Column Drop_zz_source_display_value
--GO
--Alter table CapsPay.Rp_Report_Param_Old DROP Column Drop_zz_source_report_value
--GO
--Alter table CapsPay.Rp_Report_Param_Old DROP Column Drop_zz_source_table
--GO
Alter table CapsPay.Tc_Timecard_Deduction DROP Column Drop_bank_account
GO
Alter table CapsPay.Tc_Timecard_Deduction DROP Column Drop_bank_route
GO
--Alter table CapsPay.Tc_Timecard_Deduction DROP Column Drop_idbatch_deduction
--GO
Alter table CapsPay.hg_change_of_day_rule_assignment DROP Column Drop_Budget
GO
Alter table CapsPay.hg_change_of_day_rule_assignment DROP Column Drop_contract_type
GO
Alter table CapsPay.hg_change_of_day_rule_assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.hg_change_of_day_rule_assignment DROP Column Drop_project_special_rule
GO
Alter table CapsPay.Tc_Timecard_Gross DROP Column drop_backup_before_split
GO
Alter table CapsPay.Tc_Timecard_Gross DROP Column drop_oldidtracking_key
GO
--Alter table CapsPay.Eo_Eor_Employee_Garnishment DROP Column Drop_Garnishment_Type
--GO
Alter table CapsPay.Hg_Ot_Rule_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.Hg_Ot_Rule_Assignment DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Ot_Rule_Assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.Hg_Ot_Rule_Assignment DROP Column Drop_Project_Special_Rule
GO
--Alter table CapsPay.Tc_Timecard_Gross_New DROP Column drop_backup_before_split
--GO
--Alter table CapsPay.Tc_Timecard_Gross_New DROP Column drop_oldidtracking_key
--GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping DROP Column Drop_Budget
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Pa_Batch_Expense_Costcode_Mapping DROP Column Drop_effective_date
GO
Alter table CapsPay.Tc_Timecard_Msgs DROP Column Drop_idInvoice_group
GO
Alter table CapsPay.Ps_Eor_Tax DROP Column Drop_calc_by
GO
Alter table CapsPay.Ps_Eor_Tax DROP Column Drop_ideor_employee_deduction
GO
Alter table CapsPay.Ps_Eor_Tax DROP Column Drop_idpay_sheet
GO
--Alter table CapsPay.Ps_Eor_Tax DROP Column Drop_state_W4_effective_date
--GO
--Alter table CapsPay.Ps_Eor_Tax DROP Column Drop_tax_type
--GO
Alter table CapsPay.Tc_Timecard_Punch DROP Column Drop_idProject
GO
Alter table CapsPay.Tc_Timecard_Punch DROP Column Drop_idTimecard_day
GO
Alter table CapsPay.Tc_Timecard_Punch DROP Column Drop_idTimecard_header
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_acct_id
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_fee_class
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_ideor
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_idfee_class
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_calc_cust
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_calc_flat_percent
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_union_contract_rate
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_wcomp_fee
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_overhead_type
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_calc_hand
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_calc_union
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_calc_wc
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_fees
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_local
GO
Alter table CapsPay.Cf_Fee_Type DROP Column Drop_zz_is_state
GO
Alter table CapsPay.Cl_Project DROP Column Drop_Am_Dept
GO
Alter table CapsPay.Cl_Project DROP Column Drop_Budget
GO
Alter table CapsPay.Cl_Project DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Cl_Project DROP Column Drop_is_calc_flat_percent
GO
Alter table CapsPay.Cl_Project DROP Column Drop_is_zip_reports
GO
Alter table CapsPay.Cl_Project DROP Column Drop_Project_Category
GO
Alter table CapsPay.Cl_Project DROP Column Drop_Project_Special_Rule
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_idContract
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_idUnionLocal
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_zz_cconttype
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_zz_cfeetype
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_zz_cjobno
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_zz_cohtype
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_zz_csource
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_zz_ctransno
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_zz_cunionno
GO
Alter table CapsPay.Pa_Batch_Fee DROP Column Drop_zz_decimals
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_gold_time_meal_ded_ind
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_midnight_change_in
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_midnight_change_out
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_r1_100x
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_R6_Hours
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_r6_mult
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_R7_Hours
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_r7_mult
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_R8_Hours
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_r8_mult
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_R2_150X
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_r3_200x
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_R4_Hours
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_r4_mult
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_R5_Hours
GO
Alter table CapsPay.Hg_Ot_Rule_Detail DROP Column Drop_r5_mult
GO
--Alter table CapsPay.Tc_Timecard_Gross_bkp_03152016 DROP Column drop_backup_before_split
--GO
--Alter table CapsPay.Tc_Timecard_Gross_bkp_03152016 DROP Column drop_oldidtracking_key
--GO
Alter table CapsPay.Hg_Consec_Day_Rule_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.Hg_Consec_Day_Rule_Assignment DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Hg_Consec_Day_Rule_Assignment DROP Column Drop_Project_Category
GO
Alter table CapsPay.Hg_Consec_Day_Rule_Assignment DROP Column Drop_Project_Special_Rule
GO
Alter table CapsPay.Pr_Pay_Type_Fee_Class DROP Column Drop_pay_type
GO
Alter table CapsPay.Cl_Project_Benefit_Grp DROP Column Drop_Benefit_Project
GO
Alter table CapsPay.Cl_Project_Benefit_Grp DROP Column Drop_Benefit_Sub_Project
GO
Alter table CapsPay.Cl_Project_Benefit_Grp DROP Column Drop_zz_benefit_grp
GO
Alter table CapsPay.Ps_Payment DROP Column Drop_check_prefix
GO
Alter table CapsPay.Eo_Eor_Employee_Payment DROP Column Drop_zz_cempno
GO
Alter table CapsPay.Cf_Fee_Gl DROP Column Drop_acct_id
GO
Alter table CapsPay.Cf_Fee_Gl DROP Column Drop_Overhead_Type
GO
Alter table CapsPay.Cf_Fee_Gl DROP Column Drop_zz_fee_type
GO
Alter table CapsPay.Sys_Security_User DROP Column Drop_phone
GO
Alter table CapsPay.Hg_Consec_Day_Rule_Detail DROP Column Drop_one_idle_breaks_wk
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping DROP Column Drop_Budget
GO
Alter table CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Cl_Client DROP Column Drop_allow_enter_tax_rates
GO
Alter table CapsPay.Cl_Client DROP Column Drop_Am_Dept
GO
Alter table CapsPay.Cl_Client DROP Column Drop_calc_fringes
GO
Alter table CapsPay.Cl_Client DROP Column Drop_caps_coordinator_idUser
GO
Alter table CapsPay.Cl_Client DROP Column Drop_caps_coordinator_idUser2
GO
Alter table CapsPay.Cl_Client DROP Column Drop_Client_Type
GO
Alter table CapsPay.Cl_Client DROP Column Drop_zz_cwcgr
GO
Alter table CapsPay.Cl_Client DROP Column Drop_Project_Special_Rule
GO
Alter table CapsPay.Cl_Client DROP Column Drop_wage_base_per_project
GO
Alter table CapsPay.Cl_Client DROP Column Drop_zz_ccostcoderpt
GO
Alter table CapsPay.Cl_Client DROP Column Drop_zz_ccostgrp
GO
Alter table CapsPay.Cl_Client DROP Column Drop_zz_cprodline
GO
Alter table CapsPay.Cl_Client DROP Column Drop_zz_crptgrpid
GO
Alter table CapsPay.Cl_Client DROP Column Drop_idDeduction_type_group
GO
Alter table CapsPay.Cl_Client DROP Column Drop_idFee_type_group
GO
Alter table CapsPay.Cl_Client DROP Column Drop_idPay_type_group
GO
Alter table CapsPay.Cl_Client DROP Column Drop_idTax_type_group
GO
Alter table CapsPay.Cl_Client DROP Column Drop_is_calc_flat_percent
GO
Alter table CapsPay.Cl_Client DROP Column Drop_is_use_show_maint
GO
Alter table CapsPay.Cl_Client DROP Column Drop_display_fringe
GO
Alter table CapsPay.Cl_Client DROP Column Drop_display_tax
GO
Alter table CapsPay.Cl_Client DROP Column Drop_idBank
GO
Alter table CapsPay.Cl_Client DROP Column Drop_idbenefit_group
GO
Alter table CapsPay.Cl_Client DROP Column Drop_idClient_HTG_Parent
GO
Alter table CapsPay.Cl_Client DROP Column Drop_idclient_r12
GO
Alter table CapsPay.Hg_Scale_Rate DROP Column Drop_Contract_Type
GO
Alter table CapsPay.Su_Paytype_Mapping DROP Column Drop_actual_work
GO
Alter table CapsPay.Su_Paytype_Mapping DROP Column Drop_on_prod
GO
Alter table CapsPay.Su_Paytype_Mapping DROP Column Drop_pensionable
GO
Alter table CapsPay.As_Other_Pay_Assignment DROP Column Drop_Budget
GO
Alter table CapsPay.As_Other_Pay_Assignment DROP Column Drop_contract_type
GO

Alter table CapsPay.Ps_Deduction DROP Column Drop_Pay_Card_Void_Id
 GO
Alter table CapsPay.Ps_Eor_Tax DROP Column Drop_Pay_Card_Void_Id
GO
Alter table CapsPay.Ps_Payment DROP Column Drop_Pay_Card_Void_Id
GO

Alter table CapsPay.Pr_Invoice_Group drop column Drop_Pay_Period_A
GO
Alter table capspay.Pr_Invoice_Group drop column Drop_Pay_Period_Bw
GO
Alter table capspay.Pr_Invoice_Group drop column Drop_Pay_Period_D
GO
Alter table capspay.Pr_Invoice_Group drop column Drop_Pay_Period_M
GO
Alter table capspay.Pr_Invoice_Group drop column Drop_Pay_Period_Q
GO
Alter table capspay.Pr_Invoice_Group drop column Drop_Pay_Period_Sa
GO
Alter table capspay.Pr_Invoice_Group drop column Drop_Pay_Period_Sm
GO
Alter table capspay.Pr_Invoice_Group drop column Drop_Pay_Period_W
GO
Alter table capspay.Aa_Eor_Sui drop column Drop_Is_Include_Other_State_Sui_Wages_In_Ytd
GO
Alter table capspay.Eo_Eor_Employee_Garnishment drop column Drop_Credit_Garnishment_Type
GO
Alter table capspay.Cl_Client_Sui drop column Drop_Is_Include_Other_State_Sui_Wages_In_Ytd
GO
