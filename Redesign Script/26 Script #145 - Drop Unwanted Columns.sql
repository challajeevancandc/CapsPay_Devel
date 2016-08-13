sp_rename 'dbo.Aa_Bank.address_1','Drop_address_1','Column'
GO
sp_rename 'dbo.Aa_Bank.address_2','Drop_address_2','Column'
GO
sp_rename 'dbo.Aa_Bank.full_name','Drop_full_name','Column'
GO
sp_rename 'dbo.Aa_Bank_Check_Num.zz_last_check_num','Drop_zz_last_check_num','Column'
GO
sp_rename 'dbo.Aa_Employee_Type.is_corp','Drop_is_corp','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.As_Expense_Assignment.contract_type','Drop_contract_type','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.As_Other_Pay_Assignment.contract_type','Drop_contract_type','Column'
GO
sp_rename 'dbo.Ax_Office.email','Drop_email','Column'
GO
sp_rename 'dbo.Ax_Work_Comp_Def.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.fax','Drop_fax','Column'
GO
sp_rename 'dbo.Cc_Benefit_Group.phone2','Drop_phone2','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.zz_ccattype','Drop_zz_ccattype','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.zz_ccostcode','Drop_zz_ccostcode','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Detail.zz_ccostgrp','Drop_zz_ccostgrp','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.zz_cat_type','Drop_zz_cat_type','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.zz_cost_group','Drop_zz_cost_group','Column'
GO
sp_rename 'dbo.Cc_Cost_Group_Overhead.zz_overhead_type','Drop_zz_overhead_type','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.acct_id','Drop_acct_id','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.overhead_type','Drop_Overhead_Type','Column'
GO
sp_rename 'dbo.Cf_Fee_Gl.zz_fee_type','Drop_zz_fee_type','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.acct_id','Drop_acct_id','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_fee_class','Drop_zz_fee_class','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_ideor','Drop_zz_ideor','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_idfee_class','Drop_zz_idfee_class','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_calc_cust','Drop_zz_is_calc_cust','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_calc_flat_percent','Drop_zz_is_calc_flat_percent','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_calc_hand','Drop_zz_is_calc_hand','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_calc_union','Drop_zz_is_calc_union','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_calc_wc','Drop_zz_is_calc_wc','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_fees','Drop_zz_is_fees','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_local','Drop_zz_is_local','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_state','Drop_zz_is_state','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_union_contract_rate','Drop_zz_is_union_contract_rate','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_is_wcomp_fee','Drop_zz_is_wcomp_fee','Column'
GO
sp_rename 'dbo.Cf_Fee_Type.zz_overhead_type','Drop_zz_overhead_type','Column'
GO
sp_rename 'dbo.Cf_Wc_State.zz_wc_code','Drop_zz_wc_code','Column'
GO
sp_rename 'dbo.Cf_Wc_State.zz_wc_group','Drop_zz_wc_group','Column'
GO
sp_rename 'dbo.Cl_Client.allow_enter_tax_rates','Drop_allow_enter_tax_rates','Column'
GO
sp_rename 'dbo.Cl_Client.am_dept','Drop_Am_Dept','Column'
GO
sp_rename 'dbo.Cl_Client.calc_fringes','Drop_calc_fringes','Column'
GO
sp_rename 'dbo.Cl_Client.caps_coordinator_idUser','Drop_caps_coordinator_idUser','Column'
GO
sp_rename 'dbo.Cl_Client.caps_coordinator_idUser2','Drop_caps_coordinator_idUser2','Column'
GO
sp_rename 'dbo.Cl_Client.Client_Type','Drop_Client_Type','Column'
GO
sp_rename 'dbo.Cl_Client.display_fringe','Drop_display_fringe','Column'
GO
sp_rename 'dbo.Cl_Client.display_tax','Drop_display_tax','Column'
GO
sp_rename 'dbo.Cl_Client.idBank','Drop_idBank','Column'
GO
sp_rename 'dbo.Cl_Client.idbenefit_group','Drop_idbenefit_group','Column'
GO
sp_rename 'dbo.Cl_Client.idClient_HTG_Parent','Drop_idClient_HTG_Parent','Column'
GO
sp_rename 'dbo.Cl_Client.idclient_r12','Drop_idclient_r12','Column'
GO
sp_rename 'dbo.Cl_Client.idDeduction_type_group','Drop_idDeduction_type_group','Column'
GO
sp_rename 'dbo.Cl_Client.idFee_type_group','Drop_idFee_type_group','Column'
GO
sp_rename 'dbo.Cl_Client.idPay_type_group','Drop_idPay_type_group','Column'
GO
sp_rename 'dbo.Cl_Client.idTax_type_group','Drop_idTax_type_group','Column'
GO
sp_rename 'dbo.Cl_Client.is_calc_flat_percent','Drop_is_calc_flat_percent','Column'
GO
sp_rename 'dbo.Cl_Client.is_use_show_maint','Drop_is_use_show_maint','Column'
GO
sp_rename 'dbo.Cl_Client.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Cl_Client.wage_base_per_project','Drop_wage_base_per_project','Column'
GO
sp_rename 'dbo.Cl_Client.zz_ccostcoderpt','Drop_zz_ccostcoderpt','Column'
GO
sp_rename 'dbo.Cl_Client.zz_ccostgrp','Drop_zz_ccostgrp','Column'
GO
sp_rename 'dbo.Cl_Client.zz_cprodline','Drop_zz_cprodline','Column'
GO
sp_rename 'dbo.Cl_Client.zz_crptgrpid','Drop_zz_crptgrpid','Column'
GO
sp_rename 'dbo.Cl_Client.zz_cwcgr','Drop_zz_cwcgr','Column'
GO
sp_rename 'dbo.Cl_Client_Benefit_Grp.zz_benefit_grp','Drop_zz_benefit_grp','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.Client_Name','Drop_Client_Name','Column'
GO
sp_rename 'dbo.Cl_Client_Billing_Contact.contact_dear','Drop_contact_dear','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.zz_ccostcode','Drop_zz_ccostcode','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.zz_cfeetype','Drop_zz_cfeetype','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.zz_cohtype','Drop_zz_cohtype','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.zz_idcost_code','Drop_zz_idcost_code','Column'
GO
sp_rename 'dbo.Cl_Client_Fee.zz_idoverhead_type','Drop_zz_idoverhead_type','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.zz_ccustno','Drop_zz_ccustno','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.zz_cfeetype','Drop_zz_cfeetype','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.zz_idEor','Drop_zz_idEor','Column'
GO
sp_rename 'dbo.Cl_Client_Fee_Loc.zz_state','Drop_zz_state','Column'
GO
sp_rename 'dbo.Cl_Project.am_dept','Drop_Am_Dept','Column'
GO
sp_rename 'dbo.Cl_Project.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Cl_Project.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Cl_Project.is_calc_flat_percent','Drop_is_calc_flat_percent','Column'
GO
sp_rename 'dbo.Cl_Project.is_zip_reports','Drop_is_zip_reports','Column'
GO
sp_rename 'dbo.Cl_Project.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Cl_Project.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.Benefit_Project','Drop_Benefit_Project','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.Benefit_Sub_Project','Drop_Benefit_Sub_Project','Column'
GO
sp_rename 'dbo.Cl_Project_Benefit_Grp.zz_benefit_grp','Drop_zz_benefit_grp','Column'
GO
sp_rename 'dbo.Em_Project_Employee.am_dept','Drop_Am_Dept','Column'
GO
sp_rename 'dbo.Em_Project_Employee.zz_email','Drop_zz_email','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.birth_date','Drop_birth_date','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.citizen_status','Drop_citizen_status','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.email','Drop_email','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.employee_number','Drop_employee_number','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ethnicity','Drop_ethnicity','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.first_name','Drop_first_name','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.gender','Drop_gender','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.home_department','Drop_home_department','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.home_division','Drop_home_division','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.home_venue','Drop_home_venue','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.is_cfwt_exempt','Drop_is_cfwt_exempt','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.is_ssn_verified','Drop_is_ssn_verified','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.last_name','Drop_last_name','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.middle_initial','Drop_middle_initial','Column'
GO
--sp_rename 'dbo.Eo_Eor_Employee.nra_expiry_date','Drop_nra_expiry_date','Column'
--GO
sp_rename 'dbo.Eo_Eor_Employee.phone1','Drop_phone1','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.phone2','Drop_phone2','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.SSN','Drop_SSN','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_1','Drop_ssn_1','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_2','Drop_ssn_2','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_3','Drop_ssn_3','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_4','Drop_ssn_4','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_5','Drop_ssn_5','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_6','Drop_ssn_6','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_7','Drop_ssn_7','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_8','Drop_ssn_8','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.ssn_9','Drop_ssn_9','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.SSN_last_4','Drop_SSN_last_4','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.zz_am_last_worked','Drop_zz_am_last_worked','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee.zz_employee_type','Drop_zz_employee_type','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.bank_account','Drop_bank_account','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.union_id','Drop_union_id','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.zz_cdedcode','Drop_zz_cdedcode','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.zz_cdedtype','Drop_zz_cdedtype','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.zz_cempno','Drop_zz_cempno','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.zz_check_max','Drop_zz_check_max','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Deduction.zz_is_apply','Drop_zz_is_apply','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Garnishment.Garnishment_Type','Drop_Garnishment_Type','Column'
GO
sp_rename 'dbo.Eo_Eor_Employee_Payment.zz_cempno','Drop_zz_cempno','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk1_val','Drop_Tk1_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk10_val','Drop_Tk10_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk2_val','Drop_Tk2_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk3_val','Drop_Tk3_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk4_val','Drop_Tk4_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk5_val','Drop_Tk5_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk6_val','Drop_Tk6_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk7_val','Drop_Tk7_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk8_val','Drop_Tk8_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Line_Detail.tk9_val','Drop_Tk9_Val','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.contract_type','Drop_contract_type','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Fr_Fringe_Rule_Assignment.sub_contract_type','Drop_sub_contract_type','Column'
GO
sp_rename 'dbo.Fr_Fringe_Type.rev_gl_acct','Drop_rev_gl_acct','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.contract_type','Drop_contract_type','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.project_special_rule','Drop_project_special_rule','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Hg_Consec_Day_Rule_Detail.one_idle_breaks_wk','Drop_one_idle_breaks_wk','Column'
GO
sp_rename 'dbo.Hg_Contract.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Contract.zz_time_rounding_code','Drop_zz_time_rounding_code','Column'
GO
sp_rename 'dbo.Hg_Contract.zz_time_rounding_mins','Drop_zz_time_rounding_mins','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Hg_Min_Call_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Hg_Night_Premium_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Hg_Prod_Fee_Assignment.project_special_rule','Drop_project_special_rule','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.gold_time_meal_ded_ind','Drop_gold_time_meal_ded_ind','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.midnight_change_in','Drop_midnight_change_in','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.midnight_change_out','Drop_midnight_change_out','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R1_100X','Drop_R1_100X','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R2_150X','Drop_R2_150X','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R3_200X','Drop_R3_200X','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R4_Hours','Drop_R4_Hours','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R4_Mult','Drop_R4_Mult','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R5_Hours','Drop_R5_Hours','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R5_Mult','Drop_R5_Mult','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R6_Hours','Drop_R6_Hours','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R6_Mult','Drop_R6_Mult','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R7_Hours','Drop_R7_Hours','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R7_Mult','Drop_R7_Mult','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R8_Hours','Drop_R8_Hours','Column'
GO
sp_rename 'dbo.Hg_Ot_Rule_Detail.R8_Mult','Drop_R8_Mult','Column'
GO
sp_rename 'dbo.Hg_Scale_Rate.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Hg_Schedule.timecard_type','Drop_timecard_type','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.bank_account','Drop_bank_account','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.bank_route','Drop_bank_route','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.zz_cdedcode','Drop_zz_cdedcode','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.zz_cdedtype','Drop_zz_cdedtype','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.zz_check_max','Drop_zz_check_max','Column'
GO
sp_rename 'dbo.Hg_Union_Contract_Deduction.zz_is_apply','Drop_zz_is_apply','Column'
GO
sp_rename 'dbo.Pa_Batch.idInvoice_group','Drop_idInvoice_group','Column'
GO
sp_rename 'dbo.Pa_Batch.Project_Special_Rule','Drop_Project_Special_Rule','Column'
GO
sp_rename 'dbo.Pa_Batch_Billing.line','Drop_line','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.effective_date','Drop_effective_date','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.idContract','Drop_idContract','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.idUnionLocal','Drop_idUnionLocal','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.zz_cconttype','Drop_zz_cconttype','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.zz_cfeetype','Drop_zz_cfeetype','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.zz_cjobno','Drop_zz_cjobno','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.zz_cohtype','Drop_zz_cohtype','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.zz_csource','Drop_zz_csource','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.zz_ctransno','Drop_zz_ctransno','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.zz_cunionno','Drop_zz_cunionno','Column'
GO
sp_rename 'dbo.Pa_Batch_Fee.zz_decimals','Drop_zz_decimals','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.Budget','Drop_Budget','Column'
GO
sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.idw2_category','Drop_idw2_category','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.zz_cdedcode','Drop_zz_cdedcode','Column'
GO
sp_rename 'dbo.Pr_Deduction_Type.zz_tax_type','Drop_zz_tax_type','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.zz_cinvno','Drop_zz_cinvno','Column'
GO
sp_rename 'dbo.Pr_Invoice_Group.zz_custno','Drop_zz_custno','Column'
GO
sp_rename 'dbo.Pr_Invoice_Sheet.status','Drop_status','Column'
GO
sp_rename 'dbo.Pr_Pay_Type_Fee_Class.pay_type','Drop_pay_type','Column'
GO
sp_rename 'dbo.Pr_Tax_Non_Symmetry.idClient','Drop_idClient','Column'
GO
--sp_rename 'dbo.Pr_Tax_Non_Symmetry.idEor','Drop_idEor','Column'
--GO
sp_rename 'dbo.Pr_Tax_Payment.send_to_gl','Drop_Is_Send_To_Gl','Column'
GO
--sp_rename 'dbo.Ps_Deduction.idPay_Card_Void','Drop_Pay_Card_Void_Id','Column'
--GO
sp_rename 'dbo.Ps_Eor_Tax.calc_by','Drop_calc_by','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.ideor_employee_deduction','Drop_ideor_employee_deduction','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.idPay_Card_Void','Drop_Pay_Card_Void_Id','Column'
GO
sp_rename 'dbo.Ps_Eor_Tax.idpay_sheet','Drop_idpay_sheet','Column'
GO
--sp_rename 'dbo.Ps_Eor_Tax.state_W4_effective_date','Drop_state_W4_effective_date','Column'
--GO
--sp_rename 'dbo.Ps_Eor_Tax.tax_type','Drop_tax_type','Column'
--GO
sp_rename 'dbo.Ps_Pay_Sheet.status','Drop_status','Column'
GO
sp_rename 'dbo.Ps_Payment.check_prefix','Drop_check_prefix','Column'
GO
sp_rename 'dbo.Ps_Payment.idPay_Card_Void','Drop_Pay_Card_Void_Id','Column'
GO
sp_rename 'dbo.Rp_Report_Audit.id_file_server','Drop_id_file_server','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.zz_crptgrpid','Drop_zz_crptgrpid','Column'
GO
sp_rename 'dbo.Rp_Report_Group_Detail.zz_crptid','Drop_zz_crptid','Column'
GO
sp_rename 'dbo.Rp_Report_Param.zz_crptid','Drop_zz_crptid','Column'
GO
sp_rename 'dbo.Rp_Report_Param.zz_filter','Drop_zz_filter','Column'
GO
sp_rename 'dbo.Rp_Report_Param.zz_param_type','Drop_zz_param_type','Column'
GO
sp_rename 'dbo.Rp_Report_Param.zz_source_display_value','Drop_zz_source_display_value','Column'
GO
sp_rename 'dbo.Rp_Report_Param.zz_source_report_value','Drop_zz_source_report_value','Column'
GO
sp_rename 'dbo.Rp_Report_Param.zz_source_table','Drop_zz_source_table','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.actual_work','Drop_actual_work','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.on_prod','Drop_on_prod','Column'
GO
sp_rename 'dbo.Su_Paytype_Mapping.pensionable','Drop_pensionable','Column'
GO
sp_rename 'dbo.Su_Tax_Rate.idClient','Drop_idClient','Column'
GO
sp_rename 'dbo.Su_Work_Status.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Su_Work_Zone.Contract_Type','Drop_Contract_Type','Column'
GO
sp_rename 'dbo.Sys_Security_User.phone','Drop_phone','Column'
GO
sp_rename 'dbo.Tc_Expense.Expense_Non_Taxable','Drop_Expense_Non_Taxable','Column'
GO
sp_rename 'dbo.Tc_Expense.oldIdTracking_key','Drop_oldIdTracking_key','Column'
GO
sp_rename 'dbo.Tc_Fringe.episode_val','Drop_episode_val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.calc_error','Drop_calc_error','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_waive_150','Drop_g_waive_150','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.g_waive_NP','Drop_g_waive_NP','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.idPremiumPay','Drop_idPremiumPay','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.occ_code','Drop_occ_code','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.occ_description','Drop_occ_description','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.oldIdTracking_key','Drop_oldIdTracking_key','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.startOfWeek','Drop_startOfWeek','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.total_paid_hours','Drop_total_paid_hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Day.total_work_hours','Drop_total_work_hours','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.bank_account','Drop_bank_account','Column'
GO
sp_rename 'dbo.Tc_Timecard_Deduction.bank_route','Drop_bank_route','Column'
GO
--sp_rename 'dbo.Tc_Timecard_Deduction.idbatch_deduction','Drop_idbatch_deduction','Column'
--GO
sp_rename 'dbo.Tc_Timecard_Header.calc_error','Drop_calc_error','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.contract_name','Drop_contract_name','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.fringe_name','Drop_fringe_name','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.idFringe','Drop_idFringe','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.occ_code','Drop_occ_code','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.occ_description','Drop_occ_description','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.oldIdTracking_key','Drop_oldIdTracking_key','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.prev_timecard_type','Drop_prev_timecard_type','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.timecard_type','Drop_timecard_type','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk1_Val','Drop_Tk1_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk10_Val','Drop_Tk10_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk2_Val','Drop_Tk2_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk3_Val','Drop_Tk3_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk4_Val','Drop_Tk4_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk5_Val','Drop_Tk5_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk6_Val','Drop_Tk6_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk7_Val','Drop_Tk7_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk8_Val','Drop_Tk8_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.Tk9_Val','Drop_Tk9_Val','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.union_id','Drop_union_id','Column'
GO
sp_rename 'dbo.Tc_Timecard_Header.wcomp_type_code','Drop_wcomp_type_code','Column'
GO
sp_rename 'dbo.Tc_Timecard_Msgs.idInvoice_group','Drop_idInvoice_group','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.idProject','Drop_idProject','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.idTimecard_day','Drop_idTimecard_day','Column'
GO
sp_rename 'dbo.Tc_Timecard_Punch.idTimecard_header','Drop_idTimecard_header','Column'
GO
sp_rename 'dbo.eo_eor_employee_garnishment.Credit_Garnishment_Type','Drop_Credit_Garnishment_Type','Column'
GO
Sp_rename 'dbo.Pr_Invoice_Group.Pay_Period_D','Drop_Pay_Period_D','Column'
GO
Sp_rename 'dbo.Pr_Invoice_Group.Pay_Period_W','Drop_Pay_Period_W','Column'
GO
Sp_rename 'dbo.Pr_Invoice_Group.Pay_Period_Bw','Drop_Pay_Period_Bw','Column'
GO
Sp_rename 'dbo.Pr_Invoice_Group.Pay_Period_Sm','Drop_Pay_Period_Sm','Column'
GO
Sp_rename 'dbo.Pr_Invoice_Group.Pay_Period_M','Drop_Pay_Period_M','Column'
GO
Sp_rename 'dbo.Pr_Invoice_Group.Pay_Period_Q','Drop_Pay_Period_Q','Column'
GO
Sp_rename 'dbo.Pr_Invoice_Group.Pay_Period_Sa','Drop_Pay_Period_Sa','Column'
GO
Sp_rename 'dbo.Pr_Invoice_Group.Pay_Period_A','Drop_Pay_Period_A','Column'
GO
sp_rename 'dbo.Cl_Client_Sui.Is_Include_Other_State_Sui_Wages_In_Ytd','Drop_Is_Include_Other_State_Sui_Wages_In_Ytd','Column'
GO
sp_rename 'dbo.Aa_Eor_Sui.Is_Include_Other_State_Sui_Wages_In_Ytd','Drop_Is_Include_Other_State_Sui_Wages_In_Ytd','Column'
GO