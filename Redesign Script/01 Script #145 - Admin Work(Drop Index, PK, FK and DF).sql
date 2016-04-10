Drop INDEX ix1_cf_fee_wcomp ON dbo.cf_fee_wcomp
GO
Drop INDEX ix_union_contract_benefit_group_idUnionContract ON dbo.hg_union_contract_benefit_group
GO
Drop INDEX fk_union_contract_benefit_group_cc_benefit_group ON dbo.hg_union_contract_benefit_group
GO
Drop INDEX ix_eo_eor_loan_out_corp_ideor ON dbo.eo_eor_loan_out_corp
GO
Drop INDEX ix1_eo_eor_loan_out_corp ON dbo.eo_eor_loan_out_corp
GO
Drop INDEX ix2_eo_eor_loan_out_corp ON dbo.eo_eor_loan_out_corp
GO
Drop INDEX IX_eo_eor_loan_out_corp_fed_id_deleted ON dbo.eo_eor_loan_out_corp
GO
Drop INDEX IX_eo_eor_loan_out_corp_deleted ON dbo.eo_eor_loan_out_corp
GO
Drop INDEX IX_eo_eor_loan_out_corp_ideor_deleted ON dbo.eo_eor_loan_out_corp
GO
Drop INDEX IX_eo_eor_loan_out_corp_deleted_ideor_loan_out_corp ON dbo.eo_eor_loan_out_corp
GO
Drop INDEX ix1_preinv_batch ON dbo.pa_preInv_batch
GO
Drop INDEX ix2_preinv_batch ON dbo.pa_preInv_batch
GO
Drop INDEX ix3_preinv_batch ON dbo.pa_preInv_batch
GO
Drop INDEX fk_preinv_batch_pa_batch ON dbo.pa_preInv_batch
GO
Drop INDEX ix1_su_gross_mapping_one_day ON dbo.su_gross_mapping_one_day
GO
Drop INDEX fk_hg_meal_penalty_assignment_hg_union_contract ON dbo.hg_meal_penalty_assignment
GO
Drop INDEX fk_hg_meal_penalty_assignment_hg_contract ON dbo.hg_meal_penalty_assignment
GO
Drop INDEX fk_hg_meal_penalty_assignment_hg_schedule ON dbo.hg_meal_penalty_assignment
GO
Drop INDEX fk_hg_meal_penalty_assignment_hg_schedule_occupation ON dbo.hg_meal_penalty_assignment
GO
Drop INDEX ix1_rule_assignment ON dbo.hg_meal_penalty_assignment
GO
Drop INDEX fk_hg_meal_penalty_assignment_su_union_jurisdiction ON dbo.hg_meal_penalty_assignment
GO
Drop INDEX fk_hg_meal_penalty_assignment_hg_meal_penalty ON dbo.hg_meal_penalty_assignment
GO
Drop INDEX ix_union_contract_deduction_idUnionContract ON dbo.hg_union_contract_deduction
GO
Drop INDEX fk_union_contract_deduction_pr_deduction_type ON dbo.hg_union_contract_deduction
GO
Drop INDEX fk_union_contract_deduction_pr_vendor ON dbo.hg_union_contract_deduction
GO
Drop INDEX ix_eo_eor_employee_SSN1 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_employee_num1 ON dbo.eo_eor_employee
GO
Drop INDEX fk_eo_eor_employee_aa_eor1 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_last_name ON dbo.eo_eor_employee
GO
Drop INDEX fk_eo_eor_employee_aa_employee_type ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_4 ON dbo.eo_eor_employee
GO
Drop INDEX fk_eo_eor_employee_eo_eor_loan_out_corp ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_1 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_2 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_3 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_4 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_5 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_6 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_7 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_8 ON dbo.eo_eor_employee
GO
Drop INDEX ix_eo_eor_employee_ssn_digit_9 ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor_status_Deleted_ideor_employee ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor_Deleted_ideor_employee ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor_Deleted ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_Deleted ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor_status_email_Deleted ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor_Deleted_last_name ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_status_email_Deleted ON dbo.eo_eor_employee
GO
Drop INDEX ix_deleted_eo_eor_employee ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor_status_Deleted_last_name_first_name ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor_Deleted_hire_date ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_ideor_employee ON dbo.eo_eor_employee
GO
Drop INDEX IX_eo_eor_employee_deleted_ideor_employee_idemployee_type_idagent_ideor_loan_out_corp ON dbo.eo_eor_employee
GO
Drop INDEX fk_pr_pay_sheet_pr_invoice_group1 ON dbo.ps_pay_sheet
GO
Drop INDEX fk_ps_pay_sheet_eo_eor_employee1 ON dbo.ps_pay_sheet
GO
Drop INDEX ix_ps_pay_sheet_idpay_sheet_reprint ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_Deleted ON dbo.ps_pay_sheet
GO
Drop INDEX IX_idInvoice_group_ps_pay_sheet ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_pay_year_Deleted ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_SSN_Deleted ON dbo.ps_pay_sheet
GO
Drop INDEX IX1_ps_pay_sheet_Deleted ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_check_number ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_Deleted_idpay_sheet_reprint ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_deleted_idpay_sheet ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_idpay_sheet_ideor_employee ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_Deleted_idPay_sheet_ideor_employee ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_idPay_sheet_idinvoice_group_ideor_employee ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_ideor_employee_idpay_sheet_idInvoice_group_deleted_pay_date ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_deleted_ideor_employee_idInvoice_group_idpay_sheet ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_idinvoice_group_deleted_idpay_sheet_pay_date_ideor_employee_idproject_employee ON dbo.ps_pay_sheet
GO
Drop INDEX IX_ps_pay_sheet_idInvoice_group_deleted_idpay_sheet_ideor_employee_idproject_employee ON dbo.ps_pay_sheet
GO
Drop INDEX fk_su_holiday_dates_su_holiday_def ON dbo.su_holiday_date
GO
Drop INDEX ix1_su_holiday_date ON dbo.su_holiday_date
GO
Drop INDEX fk_rp_print_audit_rp_report_audit ON dbo.rp_print_audit
GO
Drop INDEX fk_rp_print_audit_sys_security_user1 ON dbo.rp_print_audit
GO
Drop INDEX rp_print_audit_file_name ON dbo.rp_print_audit
GO
Drop INDEX ix_rp_report_audit_idInvoice_group1 ON dbo.rp_print_audit
GO
Drop INDEX fk_rp_print_audit_sys_security_user ON dbo.rp_print_audit
GO
Drop INDEX fk_as_other_pay_scale_rate_as_other_pay_definition ON dbo.as_other_pay_scale_rate
GO
Drop INDEX fk_as_other_pay_scale_rate_hg_contract ON dbo.as_other_pay_scale_rate
GO
Drop INDEX ix1_su_lookup ON dbo.su_lookup
GO
Drop INDEX ix2_su_lookup ON dbo.su_lookup
GO
Drop INDEX fk_cf_wc_state_cf_wc_code1 ON dbo.cf_wc_state
GO
Drop INDEX fk_cf_wc_state_cf_wc_group1 ON dbo.cf_wc_state
GO
Drop INDEX ix2_cf_wc_state_wc_group2 ON dbo.cf_wc_state
GO
Drop INDEX ix3_cf_wc_state ON dbo.cf_wc_state
GO
Drop INDEX IX_cf_wc_state_Deleted ON dbo.cf_wc_state
GO
Drop INDEX fk_pr_tax_non_symmetry_pr_tax_type1 ON dbo.pr_tax_non_symmetry
GO
Drop INDEX fk_pr_tax_non_symmetry_pr_tax_type2 ON dbo.pr_tax_non_symmetry
GO
Drop INDEX fk_pr_tax_non_symmetry_aa_eor ON dbo.pr_tax_non_symmetry
GO
Drop INDEX fk_pr_tax_non_symmetry_cl_client ON dbo.pr_tax_non_symmetry
GO
Drop INDEX ix1_pr_tax_non_symmetry ON dbo.pr_tax_non_symmetry
GO
Drop INDEX ix_su_minor_trust ON dbo.su_minor_trust
GO
Drop INDEX fk_hg_meal_penalty_detail_hg_meal_penalty ON dbo.hg_meal_penalty_detail
GO
Drop INDEX ix_meal_penalty_detail ON dbo.hg_meal_penalty_detail
GO
Drop INDEX ix1_ax_agent_agent_num ON dbo.ax_agent
GO
Drop INDEX ix2_ax_agent_agent_name ON dbo.ax_agent
GO
Drop INDEX IX_ax_agent_Deleted_idagent ON dbo.ax_agent
GO
Drop INDEX fk_su_tax_rate_cl_client ON dbo.su_tax_rate
GO
Drop INDEX fk_su_tax_rate_idLocation ON dbo.su_tax_rate
GO
Drop INDEX arslpn_xname ON dbo.ax_salesperson
GO
Drop INDEX ix1_su_text ON dbo.su_text
GO
Drop INDEX IX_su_text_parent_key_Deleted ON dbo.su_text
GO
Drop INDEX IX_su_text_parent_table_Deleted ON dbo.su_text
GO
Drop INDEX aa_bank_num_disbursement ON dbo.aa_bank
GO
Drop INDEX aa_bank_xbank_no ON dbo.aa_bank
GO
Drop INDEX aa_bank_xbank_name ON dbo.aa_bank
GO
Drop INDEX fk_aa_bank_aa_eor ON dbo.aa_bank
GO
Drop INDEX ix1_hg_contract ON dbo.hg_contract
GO
Drop INDEX IX_hg_contract_Deleted ON dbo.hg_contract
GO
Drop INDEX IX2_hg_contract_Deleted ON dbo.hg_contract
GO
Drop INDEX IX3_hg_contract_Deleted ON dbo.hg_contract
GO
Drop INDEX IX4_hg_contract_Deleted ON dbo.hg_contract
GO
Drop INDEX IX_hg_contract_Deleted_contract_name_idContract ON dbo.hg_contract
GO
Drop INDEX ix1_hg_meal_penalty ON dbo.hg_meal_penalty_meal
GO
Drop INDEX fk_hg_meal_penalty_meal_hg_meal_penalty_detail ON dbo.hg_meal_penalty_meal
GO
Drop INDEX fk_tc_timecard_header_su_location ON dbo.tc_timecard_header
GO
Drop INDEX fk_tc_timecard_header_pr_pay_sheet1 ON dbo.tc_timecard_header
GO
Drop INDEX ix_tc_timecard_header_occ ON dbo.tc_timecard_header
GO
Drop INDEX ix_tc_timecard_header_idtemp ON dbo.tc_timecard_header
GO
Drop INDEX IX_tc_timecard_header_Deleted ON dbo.tc_timecard_header
GO
Drop INDEX IX_tc_timecard_header_deleted_idpay_sheet_idtimecard_header ON dbo.tc_timecard_header
GO
Drop INDEX IX_tc_timecard_header_idpay_sheet_idtimecard_header_union_id_idcontract_deleted ON dbo.tc_timecard_header
GO
Drop INDEX ix1_cl_client_benefit_grp ON dbo.cl_client_benefit_grp
GO
Drop INDEX ix2_cl_client_benefit_grp ON dbo.cl_client_benefit_grp
GO
Drop INDEX ix1_su_work_status ON dbo.su_work_status
GO
Drop INDEX ix2_su_work_status ON dbo.su_work_status
GO
Drop INDEX ix3_su_work_status ON dbo.su_work_status
GO
Drop INDEX fk_hg_min_call_assignment_hg_contract1 ON dbo.hg_min_call_assignment
GO
Drop INDEX fk_hg_min_call_assignment_hg_schedule1 ON dbo.hg_min_call_assignment
GO
Drop INDEX fk_hg_min_call_assignment_hg_schedule_occupation1 ON dbo.hg_min_call_assignment
GO
Drop INDEX fk_hg_min_call_assignment_hg_union_contract1 ON dbo.hg_min_call_assignment
GO
Drop INDEX ix_zz_cdedcode ON dbo.pr_deduction_type
GO
Drop INDEX IX_pr_deduction_type_Deleted_idDeduction_type ON dbo.pr_deduction_type
GO
Drop INDEX pr_deduction_type_iddeduction_class_idDeduction_type ON dbo.pr_deduction_type
GO
Drop INDEX fk_Employee_Client ON dbo.em_employee
GO
Drop INDEX ix2_em_employee ON dbo.em_employee
GO
Drop INDEX ix3_em_employee ON dbo.em_employee
GO
Drop INDEX ix1_em_employee ON dbo.em_employee
GO
Drop INDEX ix_em_employee_email ON dbo.em_employee
GO
Drop INDEX fk_em_employee_eo_eor_employee ON dbo.em_employee
GO
Drop INDEX ix_em_employee_last_name ON dbo.em_employee
GO
Drop INDEX IX_em_employee_Deleted_idClient_ideor_employee ON dbo.em_employee
GO
Drop INDEX IX_em_employee_Deleted_ideor_employee ON dbo.em_employee
GO
Drop INDEX IX_em_employee_idClient ON dbo.em_employee
GO
Drop INDEX IX_em_employee_idClient_Deleted ON dbo.em_employee
GO
Drop INDEX IX_em_employee_idClient_ideor_employee ON dbo.em_employee
GO
Drop INDEX IX_em_employee_Deleted ON dbo.em_employee
GO
Drop INDEX ix_em_employee_Deleted_idEmployee ON dbo.em_employee
GO
Drop INDEX IX_em_employee_idEmployee ON dbo.em_employee
GO
Drop INDEX ix1_su_holiday_def ON dbo.su_holiday_def
GO
Drop INDEX ix1_cl_client_billing_contact ON dbo.cl_client_billing_contact
GO
Drop INDEX fk_cl_client_billing_contact_cl_client1 ON dbo.cl_client_billing_contact
GO
Drop INDEX IX_cl_client_billing_contact_addr_type_Deleted_production_company ON dbo.cl_client_billing_contact
GO
Drop INDEX ix_eo_eor_employee_w4_state_idemployee_eff1 ON dbo.eo_eor_employee_w4_state
GO
Drop INDEX fk_eo_eor_employee_w4_state_eo_eor_employee1 ON dbo.eo_eor_employee_w4_state
GO
Drop INDEX IX_eo_eor_employee_w4_state_Deleted ON dbo.eo_eor_employee_w4_state
GO
Drop INDEX IX_eo_eor_employee_w4_state_effective_date_deleted ON dbo.eo_eor_employee_w4_state
GO
Drop INDEX IX_eo_eor_employee_w4_state_state_internalParmName_effective_date_deleted_ideor_employee ON dbo.eo_eor_employee_w4_state
GO
Drop INDEX fk_ax_union_holiday_su_holiday_def ON dbo.ax_union_holiday
GO
Drop INDEX fk_ax_union_holiday_hg_contract ON dbo.ax_union_holiday
GO
Drop INDEX fk_ax_union_holiday_ax_union_local ON dbo.ax_union_holiday
GO
Drop INDEX rp_report_audit_file_ext_name ON dbo.rp_report_audit
GO
Drop INDEX fk_rp_report_audit_rp_report1 ON dbo.rp_report_audit
GO
Drop INDEX fk_rp_report_audit_sys_security_user1 ON dbo.rp_report_audit
GO
Drop INDEX rp_report_audit_file_name ON dbo.rp_report_audit
GO
Drop INDEX ix_rp_report_audit_idReport_group1 ON dbo.rp_report_audit
GO
Drop INDEX ix_rp_report_audit_idInvoice_group ON dbo.rp_report_audit
GO
Drop INDEX ix_rp_report_audit_idbatch ON dbo.rp_report_audit
GO
Drop INDEX IX_rp_report_audit_create_datetime ON dbo.rp_report_audit
GO
Drop INDEX IX_rp_report_audit_idSecurity_user_user_viewable_remove_datetime_file_ext_create_datetime ON dbo.rp_report_audit
GO
Drop INDEX IX_rp_report_audit_remove_datetime ON dbo.rp_report_audit
GO
Drop INDEX IX1_rp_report_audit_idSecurity_user_user_viewable_remove_datetime_file_ext_create_datetime ON dbo.rp_report_audit
GO
Drop INDEX fk_em_project_employee_hg_union_contract ON dbo.em_project_employee
GO
Drop INDEX fk_em_project_employee_su_union_jurisdiction ON dbo.em_project_employee
GO
Drop INDEX fk_em_project_employee_cl_project ON dbo.em_project_employee
GO
Drop INDEX fk_em_project_employee_em_employee ON dbo.em_project_employee
GO
Drop INDEX fk_em_project_employee_hg_contract ON dbo.em_project_employee
GO
Drop INDEX fk_em_project_employee_hg_schedule ON dbo.em_project_employee
GO
Drop INDEX ix_em_project_employee_card_number ON dbo.em_project_employee
GO
Drop INDEX ix_em_project_employee_email ON dbo.em_project_employee
GO
Drop INDEX IX_em_project_employee_Deleted ON dbo.em_project_employee
GO
Drop INDEX ix_em_project_employee_Deleted_idProject_employee_idEmployee ON dbo.em_project_employee
GO
Drop INDEX ix_ax_union_local ON dbo.ax_union_local
GO
Drop INDEX fk_pr_invoice_group_aa_eor1 ON dbo.pr_invoice_group
GO
Drop INDEX ix_idClient ON dbo.pr_invoice_group
GO
Drop INDEX ix_idOffice ON dbo.pr_invoice_group
GO
Drop INDEX ix_idOffice_Invoice ON dbo.pr_invoice_group
GO
Drop INDEX ix_idProject ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_ideor_is_sent_to_accounting ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_ideor_Deleted ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_is_sent_to_accounting_Deleted ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_is_finalized_Deleted ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_is_finalized_Deleted_finalized_date ON dbo.pr_invoice_group
GO
Drop INDEX IX_idClient_pr_invoice_group ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_idClient_is_finalized_Deleted ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_is_error_is_sent_to_accounting_Deleted_idProject ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_is_finalized_is_sent_to_accounting_Deleted ON dbo.pr_invoice_group
GO
Drop INDEX IX1_pr_invoice_group_is_finalized_is_sent_to_accounting_Deleted ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_idClient_is_sent_to_accounting_Deleted ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_ideor_is_finalized_Deleted_idInvoice_group ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_Deleted ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_is_checks_printed_is_sent_to_accounting_Deleted_is_executive_pay ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_status_Deleted_idInvoice_group ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_ideor_idBank ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_deleted_idinvoice_group ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_deleted_idclient ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_deleted_idinvoice_group_idclient ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_deleted_ideor ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_ideor_deleted_idclient_idoffice_idinvoice_group_idproject ON dbo.pr_invoice_group
GO
Drop INDEX IX_pr_invoice_group_ideor_deleted_is_sent_to_accounting_idinvoice_group_pay_date_idclient_idproject_idoffice_invoice_idoffice ON dbo.pr_invoice_group
GO
Drop INDEX ix_eo_eor_loan_out_corp_state_ideor_loan_out_corp ON dbo.eo_eor_loan_out_corp_state
GO
Drop INDEX ix1_ax_work_comp_def ON dbo.ax_work_comp_def
GO
Drop INDEX fk_rp_report_audit ON dbo.rp_report_audit_error
GO
Drop INDEX ix_iso_country_display_order1 ON dbo.sys_iso_country
GO
Drop INDEX ix_iso_country_iso1 ON dbo.sys_iso_country
GO
Drop INDEX ix_iso_country_name1 ON dbo.sys_iso_country
GO
Drop INDEX ix_hg_night_premium ON dbo.hg_night_premium
GO
Drop INDEX fk_ax_work_comp_mapping_ax_work_comp_def ON dbo.ax_work_comp_mapping
GO
Drop INDEX ix1_ax_work_comp_mapping ON dbo.ax_work_comp_mapping
GO
Drop INDEX ix2_ax_work_comp_mapping ON dbo.ax_work_comp_mapping
GO
Drop INDEX ix3_ax_work_comp_mapping ON dbo.ax_work_comp_mapping
GO
Drop INDEX fk_idOffice_ax_idOffice ON dbo.sys_printer
GO
Drop INDEX fk_rp_report_category_rp_category1 ON dbo.rp_report_category
GO
Drop INDEX fk_rp_report_category_rp_report1 ON dbo.rp_report_category
GO
Drop INDEX fk_hg_night_premium_assignment_hg_night_premium ON dbo.hg_night_premium_assignment
GO
Drop INDEX fk_hg_night_premium_assignment_hg_contract ON dbo.hg_night_premium_assignment
GO
Drop INDEX fk_hg_night_premium_assignment_hg_union_contract ON dbo.hg_night_premium_assignment
GO
Drop INDEX fk_hg_night_premium_assignment_hg_schedule ON dbo.hg_night_premium_assignment
GO
Drop INDEX fk_hg_night_premium_assignment_hg_schedule_occupation ON dbo.hg_night_premium_assignment
GO
Drop INDEX fk_hg_night_premium_assignment_su_union_jurisdiction ON dbo.hg_night_premium_assignment
GO
Drop INDEX fk_hg_union_contract_hg_contract ON dbo.hg_union_contract
GO
Drop INDEX fk_hg_union_contract_ax_union_local ON dbo.hg_union_contract
GO
Drop INDEX fk_pc_pay_card_em_project_employee ON dbo.pc_pay_card
GO
Drop INDEX fk_pc_pay_card_tc_timecard_header ON dbo.pc_pay_card
GO
Drop INDEX fk_pc_pay_card_pa_batch ON dbo.pc_pay_card
GO
Drop INDEX fk_pc_pay_card_em_occupation ON dbo.pc_pay_card
GO
Drop INDEX ix_pc_pay_card_adjusted_from ON dbo.pc_pay_card
GO
Drop INDEX IX_idBatch_pc_pay_card ON dbo.pc_pay_card
GO
Drop INDEX IX_idPay_Card_adjusted_from_pc_pay_card ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_Deleted_idBatch ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_idBatch_Deleted ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_idBatch_flagged_Deleted ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_idBatch_is_negative_adjustment_Deleted ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_ideor_employee_Deleted ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_idProject_employee_Deleted ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_idTimecard_header_Deleted ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_Deleted ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_is_negative_adjustment_Deleted ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_deleted_idpay_card_idbatch ON dbo.pc_pay_card
GO
Drop INDEX IX_pc_pay_card_Deleted_idpay_card_idtimecard_header_idoccupation_idbatch ON dbo.pc_pay_card
GO
Drop INDEX ix1_fr_fringe_rule ON dbo.fr_fringe_rule
GO
Drop INDEX fk_em_occupation_cl_project_employee ON dbo.em_occupation
GO
Drop INDEX fk_em_occupation_hg_schedule_occupation ON dbo.em_occupation
GO
Drop INDEX IX_em_occupation_Deleted ON dbo.em_occupation
GO
Drop INDEX IX_em_occupation_idOccupation_idScheduleOccupation ON dbo.em_occupation
GO
Drop INDEX ix1_sys_security_role ON dbo.sys_security_role
GO
Drop INDEX fk_hg_schedule_hg_union_contract ON dbo.hg_schedule
GO
Drop INDEX IX_hg_schedule_schedule_code ON dbo.hg_schedule
GO
Drop INDEX IX_hg_schedule_Deleted ON dbo.hg_schedule
GO
Drop INDEX ix1_fr_fringe_rule ON dbo.fr_fringe_type
GO
Drop INDEX fk_sys_security_role_securable_sys_security_role ON dbo.sys_security_role_securable
GO
Drop INDEX fk_sys_security_role_securable_sys_security_securable ON dbo.sys_security_role_securable
GO
Drop INDEX fk_rp_report_column_rp_report1 ON dbo.rp_report_column
GO
Drop INDEX ix_pr_deduction_type_group_desc_iddeduction_type_group1 ON dbo.pr_deduction_type_group_desc
GO
Drop INDEX fk_pr_deduction_type_group_desc_pr_deduction_type1 ON dbo.pr_deduction_type_group_desc
GO
Drop INDEX fk_hg_night_premium_detail_hg_night_premium ON dbo.hg_night_premium_detail
GO
Drop INDEX fk_em_project_employee_expense_as_expense_definition ON dbo.em_project_employee_expense
GO
Drop INDEX fk_em_project_employee_expense_em_project_employee ON dbo.em_project_employee_expense
GO
Drop INDEX ix1_sys_security_user_role ON dbo.sys_security_user_role
GO
Drop INDEX fk_sys_security_user_role_sys_security_role ON dbo.sys_security_user_role
GO
Drop INDEX fk_sys_security_user_role_sys_security_user ON dbo.sys_security_user_role
GO
Drop INDEX IX_sys_security_user_role_idSecurity_role_Deleted ON dbo.sys_security_user_role
GO
Drop INDEX fk_cl_client_contract_hg_contract ON dbo.cl_client_contract
GO
Drop INDEX fk_cl_client_contract_cl_client ON dbo.cl_client_contract
GO
Drop INDEX IX_cl_client_contract_Deleted ON dbo.cl_client_contract
GO
Drop INDEX fk_pr_tax_non_symmetry_client_pr_tax_non_symmetry ON dbo.pr_tax_non_symmetry_client
GO
Drop INDEX fk_pr_tax_non_symmetry_client_cl_client ON dbo.pr_tax_non_symmetry_client
GO
Drop INDEX ix_aa_bank_check_num_idBank ON dbo.aa_bank_check_num
GO
Drop INDEX fk_fr_fringe_line_fr_fringe_rule ON dbo.fr_fringe_line
GO
Drop INDEX fk_fr_fringe_line_fr_fringe_type ON dbo.fr_fringe_line
GO
Drop INDEX IX_fr_fringe_line_pay_type_code ON dbo.fr_fringe_line
GO
Drop INDEX ix_eo_eor_employee_address_idemployee_eff1 ON dbo.eo_eor_employee_address
GO
Drop INDEX fk_eo_eor_employee_address_eo_eor_employee1 ON dbo.eo_eor_employee_address
GO
Drop INDEX ix1_eo_eor_employee_address_zip ON dbo.eo_eor_employee_address
GO
Drop INDEX IX_eo_eor_employee_address_address_type_Deleted ON dbo.eo_eor_employee_address
GO
Drop INDEX IX_eo_eor_employee_address_address_type_is_mailing_active_Deleted ON dbo.eo_eor_employee_address
GO
Drop INDEX IX_ideor_employee_eo_eor_employee_address ON dbo.eo_eor_employee_address
GO
Drop INDEX IX_eo_eor_employee_address_Deleted ON dbo.eo_eor_employee_address
GO
Drop INDEX IX_eo_eor_employee_address_address_type_Deleted_ideor_employee_address_geocode ON dbo.eo_eor_employee_address
GO
Drop INDEX IX_eo_eor_employee_address_effective_date_Deleted ON dbo.eo_eor_employee_address
GO
Drop INDEX IX_eo_eor_employee_address_effective_date_ideor_employee_deleted ON dbo.eo_eor_employee_address
GO
Drop INDEX IX_eo_eor_employee_address_Deleted_ideor_employee_effective_date ON dbo.eo_eor_employee_address
GO
Drop INDEX client_id ON dbo.cl_client_coordinators
GO
Drop INDEX coordinator_user_id ON dbo.cl_client_coordinators
GO
Drop INDEX fk_hg_prod_fee_assignment_hg_contract1 ON dbo.hg_prod_fee_assignment
GO
Drop INDEX fk_hg_prod_fee_assignment_hg_schedule1 ON dbo.hg_prod_fee_assignment
GO
Drop INDEX fk_hg_prod_fee_assignment_hg_schedule_occupation1 ON dbo.hg_prod_fee_assignment
GO
Drop INDEX fk_hg_prod_fee_assignment_hg_union_contract1 ON dbo.hg_prod_fee_assignment
GO
Drop INDEX ix1_aa_bank_check_num_audit ON dbo.aa_bank_check_num_audit
GO
Drop INDEX ix2_aa_bank_check_num_audit ON dbo.aa_bank_check_num_audit
GO
Drop INDEX fk_pr_tax_non_symmetry_location_pr_tax_non_symmetry ON dbo.pr_tax_non_symmetry_location
GO
Drop INDEX fk_pr_tax_non_symmetry_location_su_location ON dbo.pr_tax_non_symmetry_location
GO
Drop INDEX ix_aa_employee_type ON dbo.aa_employee_type
GO
Drop INDEX ix1_cl_client_costcode_mapping ON dbo.cl_client_costcode_mapping
GO
Drop INDEX ix1_cc_cat_type_eor ON dbo.cc_cat_type
GO
Drop INDEX fk_Employee ON dbo.eo_eor_employee_client_rehire
GO
Drop INDEX fk_Client ON dbo.eo_eor_employee_client_rehire
GO
Drop INDEX fk_tc_fringe_fr_fringe_line ON dbo.tc_fringe
GO
Drop INDEX fk_tc_fringe_tc_timecard_header ON dbo.tc_fringe
GO
Drop INDEX fk_tc_fringe_tc_timecard_day ON dbo.tc_fringe
GO
Drop INDEX IX_tc_fringe_Deleted ON dbo.tc_fringe
GO
Drop INDEX IX_tc_fringe_idfr_fringe_line_Deleted ON dbo.tc_fringe
GO
Drop INDEX IX_tc_fringe_idTimecard_header_idTimecard_day_Deleted ON dbo.tc_fringe
GO
Drop INDEX IX1_tc_fringe_Deleted ON dbo.tc_fringe
GO
Drop INDEX tc_fringe_tk1_val ON dbo.tc_fringe
GO
Drop INDEX IX_tc_fringe_Deleted_update_datetime ON dbo.tc_fringe
GO
Drop INDEX IX_tc_fringe_idTimecard_header_Deleted ON dbo.tc_fringe
GO
Drop INDEX IX_tc_fringe_idScheduleOccupation ON dbo.tc_fringe
GO
Drop INDEX ix1_pr_invoice_invoice_num ON dbo.pr_invoice
GO
Drop INDEX fk_pr_invoice_pr_invoice_group ON dbo.pr_invoice
GO
Drop INDEX IX_pr_invoice_Deleted ON dbo.pr_invoice
GO
Drop INDEX IX_pr_invoice_Deleted_idInvoice_invoice_num ON dbo.pr_invoice
GO
Drop INDEX IX_pr_invoice_Deleted_idInvoice_idInvoice_group ON dbo.pr_invoice
GO
Drop INDEX fk_cl_client_fee_cl_client1 ON dbo.cl_client_fee
GO
Drop INDEX fk_cl_client_fee_cf_fee_type1 ON dbo.cl_client_fee
GO
Drop INDEX IX_cl_client_fee_Deleted ON dbo.cl_client_fee
GO
Drop INDEX ix_pr_tax_payment_idTax_type ON dbo.pr_tax_payment
GO
Drop INDEX ix_pr_tax_payment_idTax_type_period ON dbo.pr_tax_payment
GO
Drop INDEX IX_pr_tax_payment_payment_comment ON dbo.pr_tax_payment
GO
Drop INDEX IX_pr_tax_payment_idTax_type_Deleted ON dbo.pr_tax_payment
GO
Drop INDEX IX_pr_tax_payment_check_number ON dbo.pr_tax_payment
GO
Drop INDEX ix_rp_report_group_detail_idReport_group1 ON dbo.rp_report_group_detail
GO
Drop INDEX fk_rp_report_group_detail_rp_report1 ON dbo.rp_report_group_detail
GO
Drop INDEX ix1_pr_gl_acct ON dbo.pr_gl_acct
GO
Drop INDEX ix2_pr_gl_acct ON dbo.pr_gl_acct
GO
Drop INDEX ix1_cc_cost_code ON dbo.cc_cost_code
GO
Drop INDEX ix1_cc_cost_code_eor ON dbo.cc_cost_code
GO
Drop INDEX IX_cc_cost_code_idEor_acct_type_Deleted ON dbo.cc_cost_code
GO
Drop INDEX IX_cc_cost_code_idEor_Deleted ON dbo.cc_cost_code
GO
Drop INDEX IX1_cc_cost_code_Deleted ON dbo.cc_cost_code
GO
Drop INDEX IX_cc_cost_code_Deleted ON dbo.cc_cost_code
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_rest_violation_rule ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_contract ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_union_contract ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_schedule ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_schedule_occupation ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_rest_violation_rule1 ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_contract1 ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_schedule1 ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_schedule_occupation1 ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_rest_violation_rule_assignment_hg_union_contract1 ON dbo.hg_rest_violation_rule_assignment
GO
Drop INDEX fk_hg_schedule_occupation_hg_schedule ON dbo.hg_schedule_occupation
GO
Drop INDEX ix1_hg_schedule_occupation ON dbo.hg_schedule_occupation
GO
Drop INDEX ix2_hg_schedule_occupation ON dbo.hg_schedule_occupation
GO
Drop INDEX IX_hg_schedule_occupation_Deleted ON dbo.hg_schedule_occupation
GO
Drop INDEX IX_hg_schedule_occupation_idSchedule_is_active_Deleted ON dbo.hg_schedule_occupation
GO
Drop INDEX IX_hg_schedule_occupation_idScheduleOccupation ON dbo.hg_schedule_occupation
GO
Drop INDEX ix_em_deduction_ideor_employee1 ON dbo.eo_eor_employee_deduction
GO
Drop INDEX fk_em_deduction_pr_deduction_type1 ON dbo.eo_eor_employee_deduction
GO
Drop INDEX fk_em_deduction_pr_vendor1 ON dbo.eo_eor_employee_deduction
GO
Drop INDEX IX_eo_eor_employee_deduction_idInvoice_group_Deleted ON dbo.eo_eor_employee_deduction
GO
Drop INDEX IX_eo_eor_employee_deduction_is_active_Deleted_idInvoice_group ON dbo.eo_eor_employee_deduction
GO
Drop INDEX IX_ideor_employee_eo_eor_employee_deduction ON dbo.eo_eor_employee_deduction
GO
Drop INDEX ix2_pa_batch ON dbo.pa_batch
GO
Drop INDEX ix1_pa_batch ON dbo.pa_batch
GO
Drop INDEX fk_pa_batch_cl_project ON dbo.pa_batch
GO
Drop INDEX fk_pa_batch_ax_office ON dbo.pa_batch
GO
Drop INDEX fk_pa_batch_su_location ON dbo.pa_batch
GO
Drop INDEX ix_pa_batch_Batch_Type ON dbo.pa_batch
GO
Drop INDEX ix_pa_batch_idInvoice ON dbo.pa_batch
GO
Drop INDEX ix_pa_batch_idInvoice_group ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_Deleted ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_Batch_Status_Deleted ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_idOffice_Deleted_Batch_Status ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_Batch_Status_Deleted_is_etc_batch ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_idProject_Deleted ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_Deleted_Batch_Status ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_Batch_Status_Deleted_create_datetime ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_Deleted_Batch_Type ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_idOffice_Deleted ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_Batch_Status_Deleted_update_user ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_idBarch_Deleted_idInvoice ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_deleted_idinvoice_idoffice_idbatch ON dbo.pa_batch
GO
Drop INDEX IX_pa_batch_Deleted_idbatch_idProject_idInvoice ON dbo.pa_batch
GO
Drop INDEX ix1_cc_cost_group_eor ON dbo.cc_cost_group
GO
Drop INDEX zx1_cc_cost_group ON dbo.cc_cost_group
GO
Drop INDEX fk_tc_tax_su_tax_rate ON dbo.tc_tax
GO
Drop INDEX fk_tc_tax_tc_timecard_header ON dbo.tc_tax
GO
Drop INDEX ix1_pr_tax_states ON dbo.pr_tax_states
GO
Drop INDEX ix2_pr_tax_states ON dbo.pr_tax_states
GO
Drop INDEX ix_pr_invoice_group_status_idinvoice_group ON dbo.pr_invoice_group_status
GO
Drop INDEX fk_tc_expense_as_expense_definition ON dbo.tc_expense
GO
Drop INDEX fk_tc_expense_tc_timecard_header ON dbo.tc_expense
GO
Drop INDEX ix1_cl_client_fee_loc ON dbo.cl_client_fee_loc
GO
Drop INDEX ix2_cl_client_fee_loc ON dbo.cl_client_fee_loc
GO
Drop INDEX fk_fr_fringe_line_detail_fr_fringe_line ON dbo.fr_fringe_line_detail
GO
Drop INDEX IX_fr_fringe_line_detail_Deleted ON dbo.fr_fringe_line_detail
GO
Drop INDEX ix1_pr_tax_states_non_res_cert ON dbo.pr_tax_states_non_res_cert
GO
Drop INDEX ix2_pr_tax_states_non_res_cert ON dbo.pr_tax_states_non_res_cert
GO
Drop INDEX fk_tc_timecard_billing_tc_timecard_header ON dbo.tc_timecard_billing
GO
Drop INDEX ix1_tc_timecard_billing ON dbo.tc_timecard_billing
GO
Drop INDEX ix2_tc_timecard_billing ON dbo.tc_timecard_billing
GO
Drop INDEX ix3_tc_timecard_billing ON dbo.tc_timecard_billing
GO
Drop INDEX ix4_tc_timecard_billing ON dbo.tc_timecard_billing
GO
Drop INDEX ix5_tc_timecard_billing ON dbo.tc_timecard_billing
GO
Drop INDEX ix6_tc_timecard_billing ON dbo.tc_timecard_billing
GO
Drop INDEX ix7_tc_timecard_billing ON dbo.tc_timecard_billing
GO
Drop INDEX IX_tc_timecard_billing_Deleted_line_type ON dbo.tc_timecard_billing
GO
Drop INDEX IX_tc_timecard_billing_idTimecard_header_line_type_Deleted ON dbo.tc_timecard_billing
GO
Drop INDEX IX_tc_timecard_billing_line_type_Deleted ON dbo.tc_timecard_billing
GO
Drop INDEX IX_idWc_code_tc_timecard_billing ON dbo.tc_timecard_billing
GO
Drop INDEX IX1_tc_timecard_billing_line_type_Deleted ON dbo.tc_timecard_billing
GO
Drop INDEX IX5_tc_timecard_billing_line_type_Deleted ON dbo.tc_timecard_billing
GO
Drop INDEX IX_tc_timecard_billing_idTax_type ON dbo.tc_timecard_billing
GO
Drop INDEX IX_tc_timecard_billing_idTimecard_header_line_type_description_Deleted ON dbo.tc_timecard_billing
GO
Drop INDEX IX_tc_timecard_billing_Deleted_create_datetime ON dbo.tc_timecard_billing
GO
Drop INDEX IX_tc_timecard_billing_idTimecard_header_Deleted ON dbo.tc_timecard_billing
GO
Drop INDEX IX_tc_timecard_billing_Deleted ON dbo.tc_timecard_billing
GO
Drop INDEX fk_cc_cost_group_detail_cc_cost_group1 ON dbo.cc_cost_group_detail
GO
Drop INDEX fk_cc_cost_group_detail_cc_cost_code1 ON dbo.cc_cost_group_detail
GO
Drop INDEX ix1_cc_cost_group_detail ON dbo.cc_cost_group_detail
GO
Drop INDEX IX_cc_cost_group_detail_Deleted ON dbo.cc_cost_group_detail
GO
Drop INDEX IX_cc_cost_group_detail_idcost_group_Deleted ON dbo.cc_cost_group_detail
GO
Drop INDEX IX1_cc_cost_group_detail_Deleted ON dbo.cc_cost_group_detail
GO
Drop INDEX IX_cc_cost_group_detail_idcost_group_idCat_type_Deleted ON dbo.cc_cost_group_detail
GO
Drop INDEX fk_as_expense_assignment_cl_client ON dbo.as_expense_assignment
GO
Drop INDEX fk_as_expense_assignment_as_expense_definition ON dbo.as_expense_assignment
GO
Drop INDEX fk_as_expense_assignment_hg_contract ON dbo.as_expense_assignment
GO
Drop INDEX fk_as_expense_assignment_hg_union_contract ON dbo.as_expense_assignment
GO
Drop INDEX fk_as_expense_assignment_hg_schedule ON dbo.as_expense_assignment
GO
Drop INDEX fk_as_expense_assignment_hg_schedule_occupation ON dbo.as_expense_assignment
GO
Drop INDEX fk_as_expense_assignment_su_union_jurisdiction ON dbo.as_expense_assignment
GO
Drop INDEX ix_rp_report_group_detail_project_idReport_group1 ON dbo.rp_report_group_detail_project
GO
Drop INDEX fk_rp_report_group_detail_project_rp_report1 ON dbo.rp_report_group_detail_project
GO
Drop INDEX fk_fr_fringe_mapping_fr_fringe_rule ON dbo.fr_fringe_mapping
GO
Drop INDEX fk_fr_fringe_mapping_fr_fringe_type ON dbo.fr_fringe_mapping
GO
Drop INDEX fk_fr_fringe_mapping_cl_client ON dbo.fr_fringe_mapping
GO
Drop INDEX IX_fr_fringe_mapping_Deleted ON dbo.fr_fringe_mapping
GO
Drop INDEX ix_aa_eor_invoice_num_ideor ON dbo.aa_eor_invoice_num
GO
Drop INDEX fk_tc_other_pay_as_expense_definition ON dbo.tc_other_pay
GO
Drop INDEX fk_tc_other_pay_tc_timecard_header ON dbo.tc_other_pay
GO
Drop INDEX fk_cl_client_ot_prem_mult_cl_client ON dbo.cl_client_ot_prem_mult
GO
Drop INDEX ix1_cl_client_ot_prem_mult ON dbo.cl_client_ot_prem_mult
GO
Drop INDEX fk_hg_rest_violation_rule_detail_hg_rest_violation_rule ON dbo.hg_rest_violation_rule_detail
GO
Drop INDEX fk_hg_rest_violation_rule_detail_hg_rest_violation_rule1 ON dbo.hg_rest_violation_rule_detail
GO
Drop INDEX aa_eor_state_id ON dbo.aa_eor_state_id
GO
Drop INDEX ix1_cl_client_prod_job_num ON dbo.cl_client_prod_job_num
GO
Drop INDEX ix1_pr_invoice_messages ON dbo.pr_invoice_messages
GO
Drop INDEX ix2_pr_invoice_messages ON dbo.pr_invoice_messages
GO
Drop INDEX ix_pr_tax_type_group_desc_idTax_type_group1 ON dbo.pr_tax_type_group_desc
GO
Drop INDEX fk_pr_tax_type_group_desc_pr_tax_type1 ON dbo.pr_tax_type_group_desc
GO
Drop INDEX fk_fr_fringe_rule_assignment_fr_fringe_rule ON dbo.fr_fringe_rule_assignment
GO
Drop INDEX fk_fr_fringe_rule_assignment_hg_contract1 ON dbo.fr_fringe_rule_assignment
GO
Drop INDEX fk_fr_fringe_rule_assignment_hg_schedule1 ON dbo.fr_fringe_rule_assignment
GO
Drop INDEX fk_fr_fringe_rule_assignment_hg_schedule_occupation1 ON dbo.fr_fringe_rule_assignment
GO
Drop INDEX fk_fr_fringe_rule_assignment_hg_union_contract1 ON dbo.fr_fringe_rule_assignment
GO
Drop INDEX fk_tc_timecard_day_tc_timecard_header ON dbo.tc_timecard_day
GO
Drop INDEX ix1_tc_timecard_day ON dbo.tc_timecard_day
GO
Drop INDEX fk_tc_timecard_day_su_location ON dbo.tc_timecard_day
GO
Drop INDEX fk_tc_timecard_day_em_occupation ON dbo.tc_timecard_day
GO
Drop INDEX IX_tc_timecard_day_idScheduleOccupation_Deleted ON dbo.tc_timecard_day
GO
Drop INDEX IX_tc_timecard_day_Deleted ON dbo.tc_timecard_day
GO
Drop INDEX IX_tc_timecard_day_g_time_in ON dbo.tc_timecard_day
GO
Drop INDEX IX_tc_timecard_day_g_time_in_g_time_out ON dbo.tc_timecard_day
GO
Drop INDEX IX_tc_timecard_day_Deleted_update_datetime ON dbo.tc_timecard_day
GO
Drop INDEX idBatch ON dbo.pa_batch_am_tran
GO
Drop INDEX ix1_cc_cost_group_overhead_eor ON dbo.cc_cost_group_overhead
GO
Drop INDEX ix2_cc_cost_group_overhead_mult ON dbo.cc_cost_group_overhead
GO
Drop INDEX ix3_cc_cost_group_overhead_mult ON dbo.cc_cost_group_overhead
GO
Drop INDEX ix4_cc_cost_group_overhead ON dbo.cc_cost_group_overhead
GO
Drop INDEX zx1_cc_cost_group_overhead ON dbo.cc_cost_group_overhead
GO
Drop INDEX zx2_cc_cost_group_overhead ON dbo.cc_cost_group_overhead
GO
Drop INDEX zx3_cc_cost_group_overhead ON dbo.cc_cost_group_overhead
GO
Drop INDEX zx4_cc_cost_group_overhead ON dbo.cc_cost_group_overhead
GO
Drop INDEX IX_cc_cost_group_overhead_Deleted ON dbo.cc_cost_group_overhead
GO
Drop INDEX IX_cc_cost_group_overhead_idoverhead_type_Deleted ON dbo.cc_cost_group_overhead
GO
Drop INDEX IX_cc_cost_group_overhead_idcost_group_idEor_idoverhead_type_Deleted ON dbo.cc_cost_group_overhead
GO
Drop INDEX IX_cc_cost_group_overhead_idEor_idCat_type_Deleted ON dbo.cc_cost_group_overhead
GO
Drop INDEX ix1_ax_office ON dbo.ax_office
GO
Drop INDEX fk_aa_eor_sui_aa_eor1 ON dbo.aa_eor_sui
GO
Drop INDEX fk_cl_client_salesperson_cl_client1 ON dbo.cl_client_salesperson
GO
Drop INDEX fk_cl_client_salesperson_ax_salesperson1 ON dbo.cl_client_salesperson
GO
Drop INDEX fk_tc_timecard_day_split_tc_timecard_day ON dbo.tc_timecard_day_split
GO
Drop INDEX ix1_tc_timecard_day_split ON dbo.tc_timecard_day_split
GO
Drop INDEX ix2_tc_timecard_day_split ON dbo.tc_timecard_day_split
GO
Drop INDEX fk_pa_batch_billing_pa_batch ON dbo.pa_batch_billing
GO
Drop INDEX IX_pa_batch_billing_Deleted ON dbo.pa_batch_billing
GO
Drop INDEX fk_pr_invoice_sheet_em_project_employee1 ON dbo.pr_invoice_sheet
GO
Drop INDEX fk_pr_invoice_sheet_eo_eor_employee1 ON dbo.pr_invoice_sheet
GO
Drop INDEX fk_pr_invoice_sheet_pr_invoice1 ON dbo.pr_invoice_sheet
GO
Drop INDEX ix_pr_invoice_sheet_ideor_employee_idInvoice_Deleted_idInvoice_sheet ON dbo.pr_invoice_sheet
GO
Drop INDEX IX_pr_invoice_sheet_Deleted ON dbo.pr_invoice_sheet
GO
Drop INDEX ix1_su_tracking_key_set ON dbo.su_tracking_key_set
GO
Drop INDEX fk_rp_report_param_rp_param1 ON dbo.rp_report_param
GO
Drop INDEX fk_rp_report_param_rp_report1 ON dbo.rp_report_param
GO
Drop INDEX ix_pr_tax_type_rates ON dbo.pr_tax_type_rate
GO
Drop INDEX ix1_pr_vendor_eor ON dbo.pr_vendor
GO
Drop INDEX ix_am_vendor_no ON dbo.pr_vendor
GO
Drop INDEX IX_pr_vendor_Deleted ON dbo.pr_vendor
GO
Drop INDEX ix1_cc_overhead_type ON dbo.cc_overhead_type
GO
Drop INDEX ix1_cc_overhead_type_eor ON dbo.cc_overhead_type
GO
Drop INDEX ix3_cc_overhead_type_mult ON dbo.cc_overhead_type
GO
Drop INDEX ix_tc_deduction_pr_deduction_type ON dbo.tc_timecard_deduction
GO
Drop INDEX ix_tc_deduction_eo_eor_employee_deduction ON dbo.tc_timecard_deduction
GO
Drop INDEX fk_tc_deduction_tc_timecard_header ON dbo.tc_timecard_deduction
GO
Drop INDEX fk_pa_batch_deduction_pa_batch_deduction ON dbo.tc_timecard_deduction
GO
Drop INDEX ix_tc_timecard_deduction_idunion_contract_deduction ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_is_not_taken_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_idDeduction_type_is_not_taken_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_idunion_contract_deduction_is_not_taken_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_idDeduction_type_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_idDeduction_type_idunion_contract_deduction_is_not_taken_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX1_tc_timecard_deduction_idDeduction_type_is_not_taken_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX1_tc_timecard_deduction_idunion_contract_deduction_is_not_taken_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX1_tc_timecard_deduction_is_not_taken_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_Deleted ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_Deleted_update_count ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_Deleted_tk1_val ON dbo.tc_timecard_deduction
GO
Drop INDEX tc_timecard_deduction_is_not_taken_deleted_idtimecard_header ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_is_not_taken_deleted_idtimecard_header_iddeduction_type ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_idDeduction_type_Deleted_is_not_taken_idtimecard_header ON dbo.tc_timecard_deduction
GO
Drop INDEX IX_tc_timecard_deduction_Deleted_is_not_taken_iddeduction_type_idtimecard_header ON dbo.tc_timecard_deduction
GO
Drop INDEX ix_tc_deduction_pr_deduction_type ON dbo.pa_batch_deduction
GO
Drop INDEX fk_pa_batch_deduction_pa_batch ON dbo.pa_batch_deduction
GO
Drop INDEX fk_hg_change_of_day_rule_assignment_hg_change_of_day_rule ON dbo.hg_change_of_day_rule_assignment
GO
Drop INDEX fk_hg_change_of_day_rule_assignment_hg_contract1 ON dbo.hg_change_of_day_rule_assignment
GO
Drop INDEX fk_hg_change_of_day_rule_assignment_hg_schedule1 ON dbo.hg_change_of_day_rule_assignment
GO
Drop INDEX fk_hg_change_of_day_rule_assignment_hg_schedule_occupation1 ON dbo.hg_change_of_day_rule_assignment
GO
Drop INDEX fk_hg_change_of_day_rule_assignment_hg_union_contract1 ON dbo.hg_change_of_day_rule_assignment
GO
Drop INDEX ix1_aa_signatory ON dbo.aa_signatory
GO
Drop INDEX ix2_aa_signatory ON dbo.aa_signatory
GO
Drop INDEX fk_ps_deduction_ps_pay_sheet1 ON dbo.ps_deduction
GO
Drop INDEX fk_ps_deduction_eor_employee_garnishment ON dbo.ps_deduction
GO
Drop INDEX fk_ps_deduction_eor_employee_minor_trust_fund ON dbo.ps_deduction
GO
Drop INDEX ix_ps_deduction_idPay_Card_Void ON dbo.ps_deduction
GO
Drop INDEX IX_ps_deduction_Deleted ON dbo.ps_deduction
GO
Drop INDEX IX_ps_deduction_is_not_taken_Deleted ON dbo.ps_deduction
GO
Drop INDEX IX_ps_deduction_ideor_employee_garnishment_ideor_employee_minor_trust_fund_Deleted ON dbo.ps_deduction
GO
Drop INDEX IX_ps_deduction_Deleted_ideor_employee_minor_trust_fund_amount ON dbo.ps_deduction
GO
Drop INDEX IX_ps_deduction_Deleted_ideor_employee_garnishment_amount ON dbo.ps_deduction
GO
Drop INDEX IX_ps_deduction_Deleted_idPay_Sheet ON dbo.ps_deduction
GO
Drop INDEX IX_ps_deduction_Deleted_idPay_Sheet_ideor_employee_garnishment_idps_deduction_idPay_Card_Void ON dbo.ps_deduction
GO
Drop INDEX IX_ps_deduction_Deleted_idPay_Sheet_ideor_employee_minor_trust_fund_idps_deduction_idPay_card_Void ON dbo.ps_deduction
GO
Drop INDEX ix2_pr_pay_type ON dbo.pr_pay_type
GO
Drop INDEX IX_pr_pay_type_Deleted ON dbo.pr_pay_type
GO
Drop INDEX IX_pr_pay_type_Deleted_idPay_Type ON dbo.pr_pay_type
GO
Drop INDEX ix_eo_eor_employee_garnishment_idemployee_eff1 ON dbo.eo_eor_employee_garnishment
GO
Drop INDEX fk_eo_eor_employee_garnishment_pr_vendor1 ON dbo.eo_eor_employee_garnishment
GO
Drop INDEX fk_eo_eor_employee_garnishment_eo_eor_priority_employee ON dbo.eo_eor_employee_garnishment
GO
Drop INDEX IX_eo_eor_employee_garnishment_is_active_Deleted ON dbo.eo_eor_employee_garnishment
GO
Drop INDEX fk_hg_rule_assignment_hg_rule ON dbo.hg_rule_assignment
GO
Drop INDEX fk_hg_rule_assignment_hg_union_contract ON dbo.hg_rule_assignment
GO
Drop INDEX fk_hg_rule_assignment_hg_contract ON dbo.hg_rule_assignment
GO
Drop INDEX fk_hg_rule_assignment_hg_schedule ON dbo.hg_rule_assignment
GO
Drop INDEX fk_hg_rule_assignment_hg_schedule_occupation ON dbo.hg_rule_assignment
GO
Drop INDEX ix1_rule_assignment ON dbo.hg_rule_assignment
GO
Drop INDEX fk_hg_rule_assignment_su_union_jurisdiction ON dbo.hg_rule_assignment
GO
Drop INDEX IX_hg_rule_assignment_budget ON dbo.hg_rule_assignment
GO
Drop INDEX IX_hg_rule_assignment_contract_type ON dbo.hg_rule_assignment
GO
Drop INDEX IX_hg_rule_assignment_prod ON dbo.hg_rule_assignment
GO
Drop INDEX IX_hg_rule_assignment_project_category ON dbo.hg_rule_assignment
GO
Drop INDEX IX_hg_rule_assignment_work_state ON dbo.hg_rule_assignment
GO
Drop INDEX IX_hg_rule_assignment_work_zone ON dbo.hg_rule_assignment
GO
Drop INDEX ix1_sys_security_securable ON dbo.sys_security_securable
GO
Drop INDEX ix1_pa_batch_defaults ON dbo.pa_batch_defaults
GO
Drop INDEX fk_pa_batch_defaults_pa_batch ON dbo.pa_batch_defaults
GO
Drop INDEX ix1_as_day_type_code ON dbo.as_day_type_code
GO
Drop INDEX fk_cl_client_sui_cl_client1 ON dbo.cl_client_sui
GO
Drop INDEX fk_rp_report_securable_rp_report1 ON dbo.rp_report_securable
GO
Drop INDEX fk_rp_report_securable_sys_security_securable1 ON dbo.rp_report_securable
GO
Drop INDEX ix1_as_expense_definition ON dbo.as_expense_definition
GO
Drop INDEX ix2_as_expense_definition ON dbo.as_expense_definition
GO
Drop INDEX fk_pa_batch_expense_costcode_mapping_pa_batch ON dbo.pa_batch_expense_costcode_mapping
GO
Drop INDEX fk_pa_batch_expense_costcode_mapping_as_expense_definition ON dbo.pa_batch_expense_costcode_mapping
GO
Drop INDEX fk_pa_batch_expense_costcode_mapping_hg_contract ON dbo.pa_batch_expense_costcode_mapping
GO
Drop INDEX fk_pa_batch_expense_costcode_mapping_hg_union_contract ON dbo.pa_batch_expense_costcode_mapping
GO
Drop INDEX fk_pa_batch_expense_costcode_mapping_hg_schedule ON dbo.pa_batch_expense_costcode_mapping
GO
Drop INDEX fk_pa_batch_expense_costcode_mapping_hg_schedule_occupation ON dbo.pa_batch_expense_costcode_mapping
GO
Drop INDEX fk_pa_batch_expense_costcode_mapping_su_union_jurisdiction ON dbo.pa_batch_expense_costcode_mapping
GO
Drop INDEX fk_hg_change_of_day_rule_detail_hg_change_of_day_rule1 ON dbo.hg_change_of_day_rule_detail
GO
Drop INDEX ix1_tc_timecard_msgs ON dbo.tc_timecard_msgs
GO
Drop INDEX ix2_tc_timecard_msgs ON dbo.tc_timecard_msgs
GO
Drop INDEX ix3_tc_timecard_msgs ON dbo.tc_timecard_msgs
GO
Drop INDEX IX_tc_timecard_msgs_severity_Deleted ON dbo.tc_timecard_msgs
GO
Drop INDEX IX_tc_timecard_msgs_Deleted ON dbo.tc_timecard_msgs
GO
Drop INDEX IX_tc_timecard_msgs_idInvoice_group_severity_Deleted ON dbo.tc_timecard_msgs
GO
Drop INDEX fk_ps_eor_tax_ps_pay_sheet1 ON dbo.ps_eor_tax
GO
Drop INDEX fk_ps_eor_tax_tc_timecard_header1 ON dbo.ps_eor_tax
GO
Drop INDEX ix1_ps_eor_tax ON dbo.ps_eor_tax
GO
Drop INDEX ix2_ps_eor_tax ON dbo.ps_eor_tax
GO
Drop INDEX ix3_ps_eor_tax ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_Deleted ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_is_employee_tax_Deleted ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_Deleted_pay_year_month ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_idTax_type_Deleted_pay_year_month ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_idtimecard_header_is_employee_tax_Deleted ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_idpay_sheet_idTax_type_Deleted ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_idTax_type_Deleted ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_idpay_sheet_is_employee_tax_Deleted ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_Deleted_create_datetime ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_is_employee_tax_deleted_idpay_sheet ON dbo.ps_eor_tax
GO
Drop INDEX IX_ps_eor_tax_idpay_sheet_is_employee_tax_deleted_idtax_type_idps_eor_tax_idpay_card_voice ON dbo.ps_eor_tax
GO
Drop INDEX ix_eo_eor_employee_garnishment_credit_idtimecard_deduction ON dbo.eo_eor_employee_garnishment_credit
GO
Drop INDEX fk_eo_eor_employee_garnishment_credit_employee_garnishment ON dbo.eo_eor_employee_garnishment_credit
GO
Drop INDEX ix_eo_eor_employee_garnishment_credit_idInvoice_group ON dbo.eo_eor_employee_garnishment_credit
GO
Drop INDEX ixhg_rule_long_day ON dbo.hg_rule_long_day
GO
Drop INDEX ixhg_consec_day_pay_band ON dbo.hg_consec_day_pay_band
GO
Drop INDEX ix1_ax_disk_format ON dbo.ax_disk_format
GO
Drop INDEX ix1_tc_timecard_punch ON dbo.tc_timecard_punch
GO
Drop INDEX ix2_tc_timecard_punch ON dbo.tc_timecard_punch
GO
Drop INDEX IX_tc_timecard_punch_Deleted ON dbo.tc_timecard_punch
GO
Drop INDEX ix1_cf_fee_type ON dbo.cf_fee_type
GO
Drop INDEX IX_sick_time_accrual_caps_weekly_data_client_id ON dbo.sick_time_accrual_caps_weekly_data
GO
Drop INDEX fk_cl_client_venue_load_date_cl_client ON dbo.cl_client_venue_load_date
GO
Drop INDEX ix1_cl_client_venue_load_date ON dbo.cl_client_venue_load_date
GO
Drop INDEX fk_hg_rule_header_hg_rule ON dbo.hg_rule_header
GO
Drop INDEX ix1_hg_rule_header ON dbo.hg_rule_header
GO
Drop INDEX fk_hg_rule_header_hg_rule_long_day1 ON dbo.hg_rule_header
GO
Drop INDEX fk_hg_consec_day_pay_band_detail_hg_consec_day_pay_band1 ON dbo.hg_consec_day_pay_band_detail
GO
Drop INDEX fk_tc_timecard_gross_tc_timecard_header ON dbo.tc_timecard_gross
GO
Drop INDEX fk_tc_timecard_gross_tc_timecard_day ON dbo.tc_timecard_gross
GO
Drop INDEX ix2_tc_timecard_gross ON dbo.tc_timecard_gross
GO
Drop INDEX ix_tc_timecard_gross_tc_fringe_payout ON dbo.tc_timecard_gross
GO
Drop INDEX ix_tc_timecard_gross_tc_timecard_day_hnw_payout ON dbo.tc_timecard_gross
GO
Drop INDEX IX_tc_timecard_gross_idTimecard_header ON dbo.tc_timecard_gross
GO
Drop INDEX IX_tc_timecard_gross_idTimecard_header_Deleted ON dbo.tc_timecard_gross
GO
Drop INDEX IX_tc_timecard_gross_Deleted_pay_type_code_g_Gross ON dbo.tc_timecard_gross
GO
Drop INDEX IX_tc_timecard_gross_idTimecard_header_Deleted_g_Mult ON dbo.tc_timecard_gross
GO
Drop INDEX IX_tc_timecard_gross_Deleted_idtc_fringe_payout ON dbo.tc_timecard_gross
GO
Drop INDEX ix1_ax_product_line ON dbo.ax_product_line
GO
Drop INDEX fk_eo_eor_employee_i9_eo_eor_employee1 ON dbo.eo_eor_employee_i9
GO
Drop INDEX fk_cl_project_batch_fee_cl_project1 ON dbo.cl_project_batch_fee
GO
Drop INDEX fk_cl_project_batch_fee_cf_fee_type1 ON dbo.cl_project_batch_fee
GO
Drop INDEX fk_cl_project_batch_fee_hg_contract1 ON dbo.cl_project_batch_fee
GO
Drop INDEX fk_cl_project_batch_fee_ax_union_local1 ON dbo.cl_project_batch_fee
GO
Drop INDEX ix1_cl_project ON dbo.cl_project
GO
Drop INDEX fk_cl_project_cl_client ON dbo.cl_project
GO
Drop INDEX fk_cl_project_su_tracking_key_set ON dbo.cl_project
GO
Drop INDEX ix2_cl_project ON dbo.cl_project
GO
Drop INDEX ix2_su_work_status ON dbo.cl_project
GO
Drop INDEX ix_cl_project_idReport_group ON dbo.cl_project
GO
Drop INDEX IX_cl_project_Deleted ON dbo.cl_project
GO
Drop INDEX IX_cl_project_is_active_Deleted ON dbo.cl_project
GO
Drop INDEX IX_cl_project_idClient_Deleted ON dbo.cl_project
GO
Drop INDEX IX_cl_project_idClient_job_number_idProject ON dbo.cl_project
GO
Drop INDEX IX1_cl_project_Deleted ON dbo.cl_project
GO
Drop INDEX IX_cl_project_idClient_is_active_Deleted ON dbo.cl_project
GO
Drop INDEX IX_cl_project_idProject_idClient_Proj_Name ON dbo.cl_project
GO
Drop INDEX IX_cl_project_Deleted_idProject_Proj_Name ON dbo.cl_project
GO
Drop INDEX fk_pa_batch_fee_pa_batch1 ON dbo.pa_batch_fee
GO
Drop INDEX fk_pa_batch_fee_cf_fee_type1 ON dbo.pa_batch_fee
GO
Drop INDEX fk_pa_batch_fee_hg_contract1 ON dbo.pa_batch_fee
GO
Drop INDEX fk_pa_batch_fee_ax_union_local1 ON dbo.pa_batch_fee
GO
Drop INDEX IX_sick_time_accrual_processed_data_client_id ON dbo.sick_time_accrual_processed_data
GO
Drop INDEX IX_sick_time_accrual_processed_data_eor_employee_id_is_eligible ON dbo.sick_time_accrual_processed_data
GO
Drop INDEX IX_sick_time_accrual_processed_data_is_eligible ON dbo.sick_time_accrual_processed_data
GO
Drop INDEX ix_eo_eor_employee_minor_trust_fund_idemployee_eff1 ON dbo.eo_eor_employee_minor_trust_fund
GO
Drop INDEX fk_eo_eor_employee_minor_trust_fund_eo_eor_employee1 ON dbo.eo_eor_employee_minor_trust_fund
GO
Drop INDEX fk_eo_eor_employee_minor_trust_fund_pr_vendor1 ON dbo.eo_eor_employee_minor_trust_fund
GO
Drop INDEX IX_eo_eor_employee_minor_trust_fund_Deleted ON dbo.eo_eor_employee_minor_trust_fund
GO
Drop INDEX fk_ps_garnishment_ps_pay_sheet1 ON dbo.ps_garnishment
GO
Drop INDEX ix1_hg_rule_detail ON dbo.hg_rule_detail
GO
Drop INDEX fk_hg_rule_detail_hg_rule_header ON dbo.hg_rule_detail
GO
Drop INDEX fk_pc_pay_card_gross_pa_batch ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_pc_pay_card ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_tc_timecard_header ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_tc_timecard_gross ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_tc_expense ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_tc_other_pay ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_hg_contract ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_su_union_jurisdiction ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_su_location ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_em_occupation ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_hg_schedule_occupation ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_pr_pay_type ON dbo.pc_pay_card_gross
GO
Drop INDEX fk_pc_pay_card_gross_ps_pay_sheet ON dbo.pc_pay_card_gross
GO
Drop INDEX ix_pc_pay_card_gross_idclient ON dbo.pc_pay_card_gross
GO
Drop INDEX ix_pc_pay_card_gross_ideor_employee ON dbo.pc_pay_card_gross
GO
Drop INDEX ix_pc_pay_card_gross_idproject_employee ON dbo.pc_pay_card_gross
GO
Drop INDEX ix_pc_pay_card_gross_idTimecard_day ON dbo.pc_pay_card_gross
GO
Drop INDEX ix_duplicate_payments ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_Deleted_actual_work_hours ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idproject ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_ideor_employee_idPay_type_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_idBatch_pc_pay_card_gross ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_idpay_card_pc_pay_card_gross ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_idpay_sheet_pc_pay_card_gross ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_idTimecard_header_pc_pay_card_gross ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idBatch_is_fringeable_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idclient_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idPay_type_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_ideor_employee_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idproject_idLocation_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX ix_occ_code_deleted_pc_pay_card_gross ON dbo.pc_pay_card_gross
GO
Drop INDEX ix_idPay_type_occ_code_deleted_pc_pay_card_gross ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idPay_type_Deleted_occ_code ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_Deleted_occ_code ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idTimecard_header_pay_type_code_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idTimecard_header_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idTimecard_header ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idPay_card_is_fringeable_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idBatch_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_ideor_employee_idLocation_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idclient_work_start_date_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_Deleted_create_datetime ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idTimecard_header_is_feesable_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idTimecard_header_is_taxable_is_feesable_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_idPay_card_Deleted ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_pc_pay_card_gross_deleted_idpay_card_idpay_card_gross_idpay_type_ideor_employee_idpay_sheet ON dbo.pc_pay_card_gross
GO
Drop INDEX ix_pc_pay_card_gross_deleted_idunionlocal_ideor_employee_idproject_employee_idpay_sheet_idpay_card ON dbo.pc_pay_card_gross
GO
Drop INDEX IX_sick_time_accrual_processed_history_data_client_id ON dbo.sick_time_accrual_processed_history_data
GO
Drop INDEX IX_sick_time_accrual_processed_history_data_eor_employee_id_is_eligible_last_run_date ON dbo.sick_time_accrual_processed_history_data
GO
Drop INDEX fk_hg_consec_day_rule_assignment_hg_consec_day_rule ON dbo.hg_consec_day_rule_assignment
GO
Drop INDEX fk_hg_consec_day_rule_assignment_hg_contract1 ON dbo.hg_consec_day_rule_assignment
GO
Drop INDEX fk_hg_consec_day_rule_assignment_hg_schedule1 ON dbo.hg_consec_day_rule_assignment
GO
Drop INDEX fk_hg_consec_day_rule_assignment_hg_schedule_occupation1 ON dbo.hg_consec_day_rule_assignment
GO
Drop INDEX fk_hg_consec_day_rule_assignment_hg_union_contract1 ON dbo.hg_consec_day_rule_assignment
GO
Drop INDEX ix1_ps_gtn_messages ON dbo.ps_gtn_messages
GO
Drop INDEX fk_ps_gtn_pr_invoice_group ON dbo.ps_gtn_messages
GO
Drop INDEX fk_pr_pay_type_fee_class_pr_pay_type ON dbo.pr_pay_type_fee_class
GO
Drop INDEX fk_pr_pay_type_fee_class_cl_fee_class ON dbo.pr_pay_type_fee_class
GO
Drop INDEX ix_eo_eor_employee_minor_trust_fund_credit_idtimecard_deduction ON dbo.eo_eor_employee_minor_trust_fund_credit
GO
Drop INDEX fk_eo_eor_employee_minor_trust_fund_credit_minor_trust_fund ON dbo.eo_eor_employee_minor_trust_fund_credit
GO
Drop INDEX ix_eo_eor_employee_minor_trust_fund_credit_idInvoice_group ON dbo.eo_eor_employee_minor_trust_fund_credit
GO
Drop INDEX ix1_cl_project_benefit_grp ON dbo.cl_project_benefit_grp
GO
Drop INDEX ix2_cl_project_benefit_grp ON dbo.cl_project_benefit_grp
GO
Drop INDEX ix1_pa_batch_gross_costcode_mapping ON dbo.pa_batch_gross_costcode_mapping
GO
Drop INDEX fk_pa_batch_gross_costcode_mapping_pa_batch ON dbo.pa_batch_gross_costcode_mapping
GO
Drop INDEX fk_pa_batch_gross_costcode_mapping_hg_contract ON dbo.pa_batch_gross_costcode_mapping
GO
Drop INDEX fk_pa_batch_gross_costcode_mapping_hg_union_contract ON dbo.pa_batch_gross_costcode_mapping
GO
Drop INDEX fk_pa_batch_gross_costcode_mapping_hg_schedule ON dbo.pa_batch_gross_costcode_mapping
GO
Drop INDEX fk_pa_batch_gross_costcode_mapping_hg_schedule_occupation ON dbo.pa_batch_gross_costcode_mapping
GO
Drop INDEX fk_ps_payment_ps_pay_sheet1 ON dbo.ps_payment
GO
Drop INDEX ix2_ps_payment_void_from ON dbo.ps_payment
GO
Drop INDEX ix2_ps_payment_reissue_from ON dbo.ps_payment
GO
Drop INDEX ix3_ps_payment_check_number ON dbo.ps_payment
GO
Drop INDEX IX_ps_payment_Deleted ON dbo.ps_payment
GO
Drop INDEX IX_ps_payment_payment_status_Deleted ON dbo.ps_payment
GO
Drop INDEX IX_ps_payment_payment_type_Deleted ON dbo.ps_payment
GO
Drop INDEX IX_ps_payment_idpay_sheet_Deleted ON dbo.ps_payment
GO
Drop INDEX IX_ps_payment_is_sep_expense_Deleted_payment_status_amount ON dbo.ps_payment
GO
Drop INDEX IX_ps_payment_deleted_idps_payment_idpay_sheet ON dbo.ps_payment
GO
Drop INDEX IX_ps_payment_deleted_idpay_sheet ON dbo.ps_payment
GO
Drop INDEX ix1_aa_eor_employee_payment ON dbo.eo_eor_employee_payment
GO
Drop INDEX fk_eo_eor_employee_payment_eo_eor_employee ON dbo.eo_eor_employee_payment
GO
Drop INDEX fk_cl_project_contract_hg_contract ON dbo.cl_project_contract
GO
Drop INDEX fk_cl_project_contract_cl_project ON dbo.cl_project_contract
GO
Drop INDEX fk_cf_fee_gl_idfee_type ON dbo.cf_fee_gl
GO
Drop INDEX fk_cl_client_billing_pool_aa_eor1 ON dbo.cl_client_billing_pool
GO
Drop INDEX fk_sys_security_user_ax_office ON dbo.sys_security_user
GO
Drop INDEX fk_sys_security_user_cl_client ON dbo.sys_security_user
GO
Drop INDEX fk_sys_security_user_cl_project ON dbo.sys_security_user
GO
Drop INDEX IX_sys_security_user_idClient_is_active_Deleted_first_name_last_name_email ON dbo.sys_security_user
GO
Drop INDEX IX_sys_security_user_Deleted ON dbo.sys_security_user
GO
Drop INDEX IX_sys_security_user_is_client_coordinator_Deleted ON dbo.sys_security_user
GO
Drop INDEX IX_sys_security_user_user_id ON dbo.sys_security_user
GO
Drop INDEX IX1_sys_security_user_Deleted ON dbo.sys_security_user
GO
Drop INDEX IX_sys_security_user_idClient_last_pwd_updated_date ON dbo.sys_security_user
GO
Drop INDEX fk_hg_consec_day_rule_detail_hg_consec_day_rule1 ON dbo.hg_consec_day_rule_detail
GO
Drop INDEX fk_hg_consec_day_rule_detail_hg_consec_day_pay_band1 ON dbo.hg_consec_day_rule_detail
GO
Drop INDEX ix1_su_location ON dbo.su_location
GO
Drop INDEX fk_pa_batch_other_pay_costcode_mapping_pa_batch ON dbo.pa_batch_other_pay_costcode_mapping
GO
Drop INDEX fk_pa_batch_other_pay_costcode_mapping_as_other_pay_definition ON dbo.pa_batch_other_pay_costcode_mapping
GO
Drop INDEX fk_pa_batch_other_pay_costcode_mapping_hg_contract ON dbo.pa_batch_other_pay_costcode_mapping
GO
Drop INDEX fk_pa_batch_other_pay_costcode_mapping_hg_union_contract ON dbo.pa_batch_other_pay_costcode_mapping
GO
Drop INDEX fk_pa_batch_other_pay_costcode_mapping_hg_schedule ON dbo.pa_batch_other_pay_costcode_mapping
GO
Drop INDEX fk_pa_batch_other_pay_costcode_mapping_hg_schedule_occupation ON dbo.pa_batch_other_pay_costcode_mapping
GO
Drop INDEX fk_pa_batch_other_pay_costcode_mapping_su_union_jurisdiction ON dbo.pa_batch_other_pay_costcode_mapping
GO
Drop INDEX fk_hg_rule_long_day_detail_hg_rule_long_day1 ON dbo.hg_rule_long_day_detail
GO
Drop INDEX ix1_cl_client ON dbo.cl_client
GO
Drop INDEX fk_cl_client_aa_eor1 ON dbo.cl_client
GO
Drop INDEX fk_cl_client_ax_disk_format1 ON dbo.cl_client
GO
Drop INDEX fk_cl_client_ax_product_line1 ON dbo.cl_client
GO
Drop INDEX fk_cl_client_cf_wc_group1 ON dbo.cl_client
GO
Drop INDEX fk_cl_client_cl_client_billing_pool1 ON dbo.cl_client
GO
Drop INDEX fk_cl_client_idClient ON dbo.cl_client
GO
Drop INDEX ix1_cl_client_am_customer_num ON dbo.cl_client
GO
Drop INDEX ix1_cl_client_idwc_group ON dbo.cl_client
GO
Drop INDEX ix_cl_client_idcost_group ON dbo.cl_client
GO
Drop INDEX ix_cl_client_idwc_group ON dbo.cl_client
GO
Drop INDEX IX_cl_client_is_use_show_maint_Deleted_idcost_group ON dbo.cl_client
GO
Drop INDEX IX_cl_client_Deleted ON dbo.cl_client
GO
Drop INDEX IX_cl_client_ideor_Deleted ON dbo.cl_client
GO
Drop INDEX IX_cl_client_ideor_is_active_Deleted ON dbo.cl_client
GO
Drop INDEX IX_cl_client_is_active ON dbo.cl_client
GO
Drop INDEX IX_cl_client_time_card_sow ON dbo.cl_client
GO
Drop INDEX IX1_cl_client_Deleted ON dbo.cl_client
GO
Drop INDEX IX1_cl_client_ideor_is_active_Deleted ON dbo.cl_client
GO
Drop INDEX IX_cl_client_idClient_Deleted ON dbo.cl_client
GO
Drop INDEX IX_cl_client_Deleted_idClient_am_customer_num ON dbo.cl_client
GO
Drop INDEX ix_pr_pay_type_group_desc_idpay_type_group1 ON dbo.pr_pay_type_group_desc
GO
Drop INDEX fk_pr_pay_type_group_desc_pr_pay_type1 ON dbo.pr_pay_type_group_desc
GO
Drop INDEX fk_cl_project_location_su_location ON dbo.cl_project_location
GO
Drop INDEX fk_cl_project_location_cl_project ON dbo.cl_project_location
GO
Drop INDEX IX_cl_project_location_idLocation_Deleted ON dbo.cl_project_location
GO
Drop INDEX IX_cl_project_location_Deleted ON dbo.cl_project_location
GO
Drop INDEX ix_hg_scale_rate_3 ON dbo.hg_scale_rate
GO
Drop INDEX ix_hg_scale_rate_4 ON dbo.hg_scale_rate
GO
Drop INDEX fk_hg_scale_rate_hg_schedule_occupation ON dbo.hg_scale_rate
GO
Drop INDEX fk_as_expense_scale_rate_as_expense_definition ON dbo.as_expense_scale_rate
GO
Drop INDEX fk_as_expense_scale_rate_hg_contract ON dbo.as_expense_scale_rate
GO
Drop INDEX fk_hg_contract_hire_location_su_union_jurisdiction ON dbo.hg_contract_hire_location
GO
Drop INDEX fk_hg_contract_hire_location_hg_contract ON dbo.hg_contract_hire_location
GO
Drop INDEX ix_cf_fee_type_group_desc_idFee_type_group1 ON dbo.cf_fee_type_group_desc
GO
Drop INDEX fk_cf_fee_type_group_desc_cf_fee_type1 ON dbo.cf_fee_type_group_desc
GO
Drop INDEX ix1_su_text ON dbo.su_change_request
GO
Drop INDEX ix_eo_eor_employee_w4_fed_idemployee_eff1 ON dbo.eo_eor_employee_w4_fed
GO
Drop INDEX fk_eo_eor_employee_w4_fed_eo_eor_employee1 ON dbo.eo_eor_employee_w4_fed
GO
Drop INDEX IX_ideor_employee_eo_eor_employee_w4_fed ON dbo.eo_eor_employee_w4_fed
GO
Drop INDEX IX_eo_eor_employee_w4_fed_Deleted ON dbo.eo_eor_employee_w4_fed
GO
Drop INDEX IX_eo_eor_employee_w4_fed_effective_date_ideor_employee ON dbo.eo_eor_employee_w4_fed
GO
Drop INDEX IX_eo_eor_employee_w4_fed_Deleted_res_state_filing_status_ideor_employee_effective_date ON dbo.eo_eor_employee_w4_fed
GO
Drop INDEX ix1_su_change_request_history ON dbo.su_change_request_history
GO
Drop INDEX ix1_as_other_pay ON dbo.as_other_pay_definition
GO
Drop INDEX fk_hg_contract_work_location_su_location ON dbo.hg_contract_work_location
GO
Drop INDEX fk_hg_contract_work_location_hg_contract ON dbo.hg_contract_work_location
GO
Drop INDEX IX_hg_contract_work_location_Deleted ON dbo.hg_contract_work_location
GO
Drop INDEX IX_hg_contract_work_location_idLocation_Deleted ON dbo.hg_contract_work_location
GO
Drop INDEX ix1_pr_tax_type ON dbo.pr_tax_type
GO
Drop INDEX ix2_pr_tax_type ON dbo.pr_tax_type
GO
Drop INDEX ix3_pr_tax_type ON dbo.pr_tax_type
GO
Drop INDEX IX_pr_tax_type_Deleted ON dbo.pr_tax_type
GO
Drop INDEX IX_pr_tax_type_exclude_eor_Deleted ON dbo.pr_tax_type
GO
Drop INDEX IX_pr_tax_type_is_employer_exclude_billing_Deleted ON dbo.pr_tax_type
GO
Drop INDEX IX_pr_tax_type_state ON dbo.pr_tax_type
GO
Drop INDEX IX_pr_tax_type_is_fed ON dbo.pr_tax_type
GO
Drop INDEX ix_pa_batch_status_idBatch ON dbo.pa_batch_status
GO
Drop INDEX ix_hg_state_min_wage ON dbo.hg_state_min_wage
GO
Drop INDEX ix1_hg_state_min_wage ON dbo.hg_state_min_wage
GO
Drop INDEX project_id ON dbo.cl_project_show
GO
Drop INDEX su_gross_mapping ON dbo.su_gross_mapping
GO
Drop INDEX ix2_su_gross_mapping ON dbo.su_gross_mapping
GO
Drop INDEX ix4_su_gross_mapping ON dbo.su_gross_mapping
GO
Drop INDEX fk_as_other_pay_assignment_cl_client ON dbo.as_other_pay_assignment
GO
Drop INDEX fk_as_other_pay_assignment_as_other_pay_definition ON dbo.as_other_pay_assignment
GO
Drop INDEX fk_as_other_pay_assignment_hg_contract ON dbo.as_other_pay_assignment
GO
Drop INDEX fk_as_other_pay_assignment_hg_union_contract ON dbo.as_other_pay_assignment
GO
Drop INDEX fk_as_other_pay_assignment_hg_schedule ON dbo.as_other_pay_assignment
GO
Drop INDEX fk_as_other_pay_assignment_hg_schedule_occupation ON dbo.as_other_pay_assignment
GO
Drop INDEX fk_as_other_pay_assignment_su_union_jurisdiction ON dbo.as_other_pay_assignment
GO

--Foreign Keys

Alter table cl_client_coordinators DROP Constraint cl_client_coordinators_ibfk_1
GO
Alter table cl_client_coordinators DROP Constraint cl_client_coordinators_ibfk_2
GO
Alter table cl_project_show DROP Constraint cl_project_show_ibfk_1
GO
Alter table aa_bank DROP Constraint fk_aa_bank_aa_eor
GO
Alter table aa_bank_check_num DROP Constraint fk_aa_bank_check_num_aa_Bank1
GO
Alter table aa_eor_invoice_num DROP Constraint fk_aa_eor_invoice_num_aa_eor1
GO
Alter table aa_eor_sui DROP Constraint fk_aa_eor_sui_aa_eor1
GO
Alter table aa_signatory DROP Constraint fk_aa_signatory_aa_eor
GO
Alter table as_expense_assignment DROP Constraint fk_as_expense_assignment_as_expense_definition
GO
Alter table as_expense_assignment DROP Constraint fk_as_expense_assignment_cl_client
GO
Alter table as_expense_assignment DROP Constraint fk_as_expense_assignment_hg_contract
GO
Alter table as_expense_assignment DROP Constraint fk_as_expense_assignment_hg_schedule
GO
Alter table as_expense_assignment DROP Constraint fk_as_expense_assignment_hg_schedule_occupation
GO
Alter table as_expense_assignment DROP Constraint fk_as_expense_assignment_hg_union_contract
GO
Alter table as_expense_assignment DROP Constraint fk_as_expense_assignment_su_union_jurisdiction
GO
Alter table as_expense_scale_rate DROP Constraint fk_as_expense_scale_rate_as_expense_definition
GO
Alter table as_expense_scale_rate DROP Constraint fk_as_expense_scale_rate_hg_contract
GO
Alter table as_other_pay_assignment DROP Constraint fk_as_other_pay_assignment_as_other_pay_definition
GO
Alter table as_other_pay_assignment DROP Constraint fk_as_other_pay_assignment_cl_client
GO
Alter table as_other_pay_assignment DROP Constraint fk_as_other_pay_assignment_hg_contract
GO
Alter table as_other_pay_assignment DROP Constraint fk_as_other_pay_assignment_hg_schedule
GO
Alter table as_other_pay_assignment DROP Constraint fk_as_other_pay_assignment_hg_schedule_occupation
GO
Alter table as_other_pay_assignment DROP Constraint fk_as_other_pay_assignment_hg_union_contract
GO
Alter table as_other_pay_assignment DROP Constraint fk_as_other_pay_assignment_su_union_jurisdiction
GO
Alter table as_other_pay_scale_rate DROP Constraint fk_as_other_pay_scale_rate_as_other_pay_definition
GO
Alter table as_other_pay_scale_rate DROP Constraint fk_as_other_pay_scale_rate_hg_contract
GO
Alter table ax_union_holiday DROP Constraint fk_ax_union_holiday_ax_union_local
GO
Alter table ax_union_holiday DROP Constraint fk_ax_union_holiday_hg_contract
GO
Alter table ax_union_holiday DROP Constraint fk_ax_union_holiday_su_holiday_def
GO
Alter table ax_work_comp_mapping DROP Constraint fk_ax_work_comp_mapping_ax_work_comp_def
GO
Alter table cc_cost_group_detail DROP Constraint fk_cc_cost_group_detail_cc_cost_code1
GO
Alter table cc_cost_group_detail DROP Constraint fk_cc_cost_group_detail_cc_cost_group1
GO
Alter table cf_fee_gl DROP Constraint fk_cf_fee_gl_idfee_type
GO
Alter table cf_fee_type_group_desc DROP Constraint fk_cf_fee_type_group_desc_cf_fee_type_group1
GO
Alter table cf_fee_type_group_desc DROP Constraint fk_cf_fee_type_group_desc_cf_fee_type1
GO
Alter table cf_fee_wcomp DROP Constraint fk_cf_fee_wcomp_cf_fee_type1
GO
Alter table cf_wc_state DROP Constraint fk_cf_wc_state_cf_wc_code1
GO
Alter table cf_wc_state DROP Constraint fk_cf_wc_state_cf_wc_group1
GO
Alter table cl_client DROP Constraint fk_cl_client_aa_eor1
GO
Alter table cl_client DROP Constraint fk_cl_client_ax_disk_format1
GO
Alter table cl_client DROP Constraint fk_cl_client_ax_product_line1
GO
Alter table cl_client_benefit_grp DROP Constraint fk_cl_client_benefit_grp_cl_client
GO
Alter table cl_client_billing_pool DROP Constraint fk_cl_client_billing_pool_aa_eor1
GO
Alter table cl_client DROP Constraint fk_cl_client_cf_wc_group1
GO
Alter table cl_client DROP Constraint fk_cl_client_cl_client_billing_pool1
GO
Alter table cl_client_contract DROP Constraint fk_cl_client_contract_cl_client
GO
Alter table cl_client_contract DROP Constraint fk_cl_client_contract_hg_contract
GO
Alter table cl_client_fee DROP Constraint fk_cl_client_fee_cf_fee_type1
GO
Alter table cl_client_fee DROP Constraint fk_cl_client_fee_cl_client1
GO
Alter table cl_client_fee_loc DROP Constraint fk_cl_client_fee_loc_cf_fee_type1
GO
Alter table cl_client_fee_loc DROP Constraint fk_cl_client_fee_loc_cl_client1
GO
Alter table cl_client DROP Constraint fk_cl_client_idClient
GO
Alter table cl_client DROP Constraint fk_cl_client_idSecurity_user
GO
Alter table cl_client_prod_job_num DROP Constraint fk_cl_client_prod_job_num_cl_client
GO
Alter table cl_client_salesperson DROP Constraint fk_cl_client_salesperson_ax_salesperson1
GO
Alter table cl_client_salesperson DROP Constraint fk_cl_client_salesperson_cl_client1
GO
Alter table cl_client_sui DROP Constraint fk_cl_client_sui_cl_client1
GO
Alter table cl_client_venue_load_date DROP Constraint fk_cl_client_venue_load_date_cl_client
GO
Alter table cl_project_batch_fee DROP Constraint fk_cl_project_batch_fee_ax_union_local1
GO
Alter table cl_project_batch_fee DROP Constraint fk_cl_project_batch_fee_cf_fee_type1
GO
Alter table cl_project_batch_fee DROP Constraint fk_cl_project_batch_fee_cl_project1
GO
Alter table cl_project_batch_fee DROP Constraint fk_cl_project_batch_fee_hg_contract1
GO
Alter table cl_project_benefit_grp DROP Constraint fk_cl_project_benefit_grp_cl_project
GO
Alter table cl_project DROP Constraint fk_cl_project_cl_client
GO
Alter table cl_project_contract DROP Constraint fk_cl_project_contract_cl_project
GO
Alter table cl_project_contract DROP Constraint fk_cl_project_contract_hg_contract
GO
Alter table cl_project_location DROP Constraint fk_cl_project_location_cl_project
GO
Alter table cl_project_location DROP Constraint fk_cl_project_location_su_location
GO
Alter table cl_project DROP Constraint fk_cl_project_su_tracking_key_set
GO
Alter table eo_eor_employee_client_rehire DROP Constraint fk_Client
GO
Alter table em_employee DROP Constraint fk_em_employee_eo_eor_employee
GO
Alter table em_occupation DROP Constraint fk_em_occupation_cl_project_employee
GO
Alter table em_occupation DROP Constraint fk_em_occupation_hg_schedule_occupation
GO
Alter table em_project_employee DROP Constraint fk_em_project_employee_cl_project
GO
Alter table em_project_employee DROP Constraint fk_em_project_employee_em_employee
GO
Alter table em_project_employee_expense DROP Constraint fk_em_project_employee_expense_as_expense_definition
GO
Alter table em_project_employee_expense DROP Constraint fk_em_project_employee_expense_em_project_employee
GO
Alter table em_project_employee DROP Constraint fk_em_project_employee_hg_contract
GO
Alter table em_project_employee DROP Constraint fk_em_project_employee_hg_schedule
GO
Alter table em_project_employee DROP Constraint fk_em_project_employee_hg_union_contract
GO
Alter table em_project_employee DROP Constraint fk_em_project_employee_su_union_jurisdiction
GO
Alter table eo_eor_employee_client_rehire DROP Constraint fk_Employee
GO
Alter table em_employee DROP Constraint fk_Employee_Client
GO
Alter table eo_eor_employee DROP Constraint fk_eo_eor_employee_aa_employee_type
GO
Alter table eo_eor_employee DROP Constraint fk_eo_eor_employee_aa_eor1
GO
Alter table eo_eor_employee_address DROP Constraint fk_eo_eor_employee_address_eo_eor_employee1
GO
Alter table eo_eor_employee DROP Constraint fk_eo_eor_employee_eo_eor_loan_out_corp
GO
Alter table eo_eor_employee_garnishment_credit DROP Constraint fk_eo_eor_employee_garnishment_credit_employee_garnishment
GO
Alter table eo_eor_employee_garnishment DROP Constraint fk_eo_eor_employee_garnishment_eo_eor_employee1
GO
Alter table eo_eor_employee_garnishment DROP Constraint fk_eo_eor_employee_garnishment_pr_vendor1
GO
Alter table eo_eor_employee_i9 DROP Constraint fk_eo_eor_employee_i9_eo_eor_employee1
GO
Alter table eo_eor_employee_minor_trust_fund_credit DROP Constraint fk_eo_eor_employee_minor_trust_fund_credit_minor_trust_fund
GO
Alter table eo_eor_employee_minor_trust_fund DROP Constraint fk_eo_eor_employee_minor_trust_fund_eo_eor_employee1
GO
Alter table eo_eor_employee_minor_trust_fund DROP Constraint fk_eo_eor_employee_minor_trust_fund_pr_vendor1
GO
Alter table eo_eor_employee_payment DROP Constraint fk_eo_eor_employee_payment_eo_eor_employee
GO
Alter table eo_eor_employee_w4_fed DROP Constraint fk_eo_eor_employee_w4_fed_eo_eor_employee1
GO
Alter table eo_eor_employee_w4_state DROP Constraint fk_eo_eor_employee_w4_state_eo_eor_employee1
GO
Alter table eo_eor_loan_out_corp DROP Constraint fk_eo_eor_loan_out_corp_aa_eor
GO
Alter table eo_eor_loan_out_corp_state DROP Constraint fk_eo_eor_loan_out_corp_state_eo_eor_loan_out_corp
GO
Alter table fr_fringe_line DROP Constraint fk_fr_fringe_line_fr_fringe_rule
GO
Alter table fr_fringe_line DROP Constraint fk_fr_fringe_line_fr_fringe_type
GO
Alter table fr_fringe_line_detail DROP Constraint fk_fr_fringe_linedetail_fr_fringe_line
GO
Alter table fr_fringe_mapping DROP Constraint fk_fr_fringe_mapping_cl_client
GO
Alter table fr_fringe_mapping DROP Constraint fk_fr_fringe_mapping_fr_fringe_rule
GO
Alter table fr_fringe_mapping DROP Constraint fk_fr_fringe_mapping_fr_fringe_type
GO
Alter table fr_fringe_rule_assignment DROP Constraint fk_fr_fringe_rule_assignment_fr_fringe_rule
GO
Alter table fr_fringe_rule_assignment DROP Constraint fk_fr_fringe_rule_assignment_hg_contract1
GO
Alter table fr_fringe_rule_assignment DROP Constraint fk_fr_fringe_rule_assignment_hg_schedule_occupation1
GO
Alter table fr_fringe_rule_assignment DROP Constraint fk_fr_fringe_rule_assignment_hg_schedule1
GO
Alter table fr_fringe_rule_assignment DROP Constraint fk_fr_fringe_rule_assignment_hg_union_contract1
GO
Alter table hg_change_of_day_rule_assignment DROP Constraint fk_hg_change_of_day_rule_assignment_hg_change_of_day_rule
GO
Alter table hg_change_of_day_rule_assignment DROP Constraint fk_hg_change_of_day_rule_assignment_hg_contract1
GO
Alter table hg_change_of_day_rule_assignment DROP Constraint fk_hg_change_of_day_rule_assignment_hg_schedule_occupation1
GO
Alter table hg_change_of_day_rule_assignment DROP Constraint fk_hg_change_of_day_rule_assignment_hg_schedule1
GO
Alter table hg_change_of_day_rule_assignment DROP Constraint fk_hg_change_of_day_rule_assignment_hg_union_contract1
GO
Alter table hg_change_of_day_rule_detail DROP Constraint fk_hg_change_of_day_rule_detail_hg_change_of_day_rule1
GO
Alter table hg_consec_day_pay_band_detail DROP Constraint fk_hg_consec_day_pay_band_detail_hg_consec_day_pay_band1
GO
Alter table hg_consec_day_rule_assignment DROP Constraint fk_hg_consec_day_rule_assignment_hg_consec_day_rule
GO
Alter table hg_consec_day_rule_assignment DROP Constraint fk_hg_consec_day_rule_assignment_hg_contract1
GO
Alter table hg_consec_day_rule_assignment DROP Constraint fk_hg_consec_day_rule_assignment_hg_schedule_occupation1
GO
Alter table hg_consec_day_rule_assignment DROP Constraint fk_hg_consec_day_rule_assignment_hg_schedule1
GO
Alter table hg_consec_day_rule_assignment DROP Constraint fk_hg_consec_day_rule_assignment_hg_union_contract1
GO
Alter table hg_consec_day_rule_detail DROP Constraint fk_hg_consec_day_rule_detail_hg_consec_day_pay_band1
GO
Alter table hg_consec_day_rule_detail DROP Constraint fk_hg_consec_day_rule_detail_hg_consec_day_rule1
GO
Alter table hg_contract_hire_location DROP Constraint fk_hg_contract_hire_location_hg_contract
GO
Alter table hg_contract_hire_location DROP Constraint fk_hg_contract_hire_location_su_union_jurisdiction
GO
Alter table hg_contract_work_location DROP Constraint fk_hg_contract_work_location_hg_contract
GO
Alter table hg_contract_work_location DROP Constraint fk_hg_contract_work_location_su_location
GO
Alter table hg_meal_penalty_assignment DROP Constraint fk_hg_meal_penalty_assignment_hg_contract
GO
Alter table hg_meal_penalty_assignment DROP Constraint fk_hg_meal_penalty_assignment_hg_meal_penalty
GO
Alter table hg_meal_penalty_assignment DROP Constraint fk_hg_meal_penalty_assignment_hg_schedule
GO
Alter table hg_meal_penalty_assignment DROP Constraint fk_hg_meal_penalty_assignment_hg_schedule_occupation
GO
Alter table hg_meal_penalty_assignment DROP Constraint fk_hg_meal_penalty_assignment_hg_union_contract
GO
Alter table hg_meal_penalty_assignment DROP Constraint fk_hg_meal_penalty_assignment_su_union_jurisdiction
GO
Alter table hg_meal_penalty_detail DROP Constraint fk_hg_meal_penalty_detail_hg_meal_penalty
GO
Alter table hg_meal_penalty_meal DROP Constraint fk_hg_meal_penalty_meal_hg_meal_penalty_detail
GO
Alter table hg_min_call_assignment DROP Constraint fk_hg_min_call_assignment_hg_contract1
GO
Alter table hg_min_call_assignment DROP Constraint fk_hg_min_call_assignment_hg_schedule_occupation1
GO
Alter table hg_min_call_assignment DROP Constraint fk_hg_min_call_assignment_hg_schedule1
GO
Alter table hg_min_call_assignment DROP Constraint fk_hg_min_call_assignment_hg_union_contract1
GO
Alter table hg_night_premium_assignment DROP Constraint fk_hg_night_premium_assignment_hg_contract
GO
Alter table hg_night_premium_assignment DROP Constraint fk_hg_night_premium_assignment_hg_night_premium
GO
Alter table hg_night_premium_assignment DROP Constraint fk_hg_night_premium_assignment_hg_schedule
GO
Alter table hg_night_premium_assignment DROP Constraint fk_hg_night_premium_assignment_hg_schedule_occupation
GO
Alter table hg_night_premium_assignment DROP Constraint fk_hg_night_premium_assignment_hg_union_contract
GO
Alter table hg_night_premium_assignment DROP Constraint fk_hg_night_premium_assignment_su_union_jurisdiction
GO
Alter table hg_night_premium_detail DROP Constraint fk_hg_night_premium_detail_hg_night_premium
GO
Alter table hg_prod_fee_assignment DROP Constraint fk_hg_prod_fee_assignment_hg_contract1
GO
Alter table hg_prod_fee_assignment DROP Constraint fk_hg_prod_fee_assignment_hg_schedule_occupation1
GO
Alter table hg_prod_fee_assignment DROP Constraint fk_hg_prod_fee_assignment_hg_schedule1
GO
Alter table hg_prod_fee_assignment DROP Constraint fk_hg_prod_fee_assignment_hg_union_contract1
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_contract
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_contract1
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_rest_violation_rule
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_rest_violation_rule1
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_schedule
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_schedule_occupation
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_schedule_occupation1
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_schedule1
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_union_contract
GO
Alter table hg_rest_violation_rule_assignment DROP Constraint fk_hg_rest_violation_rule_assignment_hg_union_contract1
GO
Alter table hg_rest_violation_rule_detail DROP Constraint fk_hg_rest_violation_rule_detail_hg_rest_violation_rule
GO
Alter table hg_rest_violation_rule_detail DROP Constraint fk_hg_rest_violation_rule_detail_hg_rest_violation_rule1
GO
Alter table hg_rule_assignment DROP Constraint fk_hg_rule_assignment_hg_contract
GO
Alter table hg_rule_assignment DROP Constraint fk_hg_rule_assignment_hg_rule
GO
Alter table hg_rule_assignment DROP Constraint fk_hg_rule_assignment_hg_schedule
GO
Alter table hg_rule_assignment DROP Constraint fk_hg_rule_assignment_hg_schedule_occupation
GO
Alter table hg_rule_assignment DROP Constraint fk_hg_rule_assignment_hg_union_contract
GO
Alter table hg_rule_assignment DROP Constraint fk_hg_rule_assignment_su_union_jurisdiction
GO
Alter table hg_rule_detail DROP Constraint fk_hg_rule_detail_hg_rule_header
GO
Alter table hg_rule_header DROP Constraint fk_hg_rule_header_hg_rule
GO
Alter table hg_rule_header DROP Constraint fk_hg_rule_header_hg_rule_long_day1
GO
Alter table hg_rule_long_day_detail DROP Constraint fk_hg_rule_long_day_detail_hg_rule_long_day1
GO
Alter table hg_scale_rate DROP Constraint fk_hg_scale_rate_hg_schedule_occupation
GO
Alter table hg_schedule DROP Constraint fk_hg_schedule_hg_union_contract
GO
Alter table hg_schedule_occupation DROP Constraint fk_hg_schedule_occupation_hg_schedule
GO
Alter table hg_union_contract DROP Constraint fk_hg_union_contract_ax_union_local
GO
Alter table hg_union_contract DROP Constraint fk_hg_union_contract_hg_contract
GO
Alter table sys_printer DROP Constraint fk_idOffice_ax_idOffice
GO
Alter table pa_batch DROP Constraint fk_pa_batch_ax_office
GO
Alter table pa_batch_billing DROP Constraint fk_pa_batch_billing_pa_batch
GO
Alter table pa_batch DROP Constraint fk_pa_batch_cl_project
GO
Alter table pa_batch_deduction DROP Constraint fk_pa_batch_deduction_pa_batch
GO
Alter table tc_timecard_deduction DROP Constraint fk_pa_batch_deduction_pa_batch_deduction
GO
Alter table pa_batch_defaults DROP Constraint fk_pa_batch_defaults_pa_batch
GO
Alter table pa_batch_expense_costcode_mapping DROP Constraint fk_pa_batch_expense_costcode_mapping_as_expense_definition
GO
Alter table pa_batch_expense_costcode_mapping DROP Constraint fk_pa_batch_expense_costcode_mapping_hg_contract
GO
Alter table pa_batch_expense_costcode_mapping DROP Constraint fk_pa_batch_expense_costcode_mapping_hg_schedule
GO
Alter table pa_batch_expense_costcode_mapping DROP Constraint fk_pa_batch_expense_costcode_mapping_hg_schedule_occupation
GO
Alter table pa_batch_expense_costcode_mapping DROP Constraint fk_pa_batch_expense_costcode_mapping_hg_union_contract
GO
Alter table pa_batch_expense_costcode_mapping DROP Constraint fk_pa_batch_expense_costcode_mapping_pa_batch
GO
Alter table pa_batch_expense_costcode_mapping DROP Constraint fk_pa_batch_expense_costcode_mapping_su_union_jurisdiction
GO
Alter table pa_batch_fee DROP Constraint fk_pa_batch_fee_ax_union_local1
GO
Alter table pa_batch_fee DROP Constraint fk_pa_batch_fee_cf_fee_type1
GO
Alter table pa_batch_fee DROP Constraint fk_pa_batch_fee_hg_contract1
GO
Alter table pa_batch_fee DROP Constraint fk_pa_batch_fee_pa_batch1
GO
Alter table pa_batch_gross_costcode_mapping DROP Constraint fk_pa_batch_gross_costcode_mapping_hg_contract
GO
Alter table pa_batch_gross_costcode_mapping DROP Constraint fk_pa_batch_gross_costcode_mapping_hg_schedule
GO
Alter table pa_batch_gross_costcode_mapping DROP Constraint fk_pa_batch_gross_costcode_mapping_hg_schedule_occupation
GO
Alter table pa_batch_gross_costcode_mapping DROP Constraint fk_pa_batch_gross_costcode_mapping_hg_union_contract
GO
Alter table pa_batch_gross_costcode_mapping DROP Constraint fk_pa_batch_gross_costcode_mapping_pa_batch
GO
Alter table pa_batch_other_pay_costcode_mapping DROP Constraint fk_pa_batch_other_pay_costcode_mapping_as_other_pay_definition
GO
Alter table pa_batch_other_pay_costcode_mapping DROP Constraint fk_pa_batch_other_pay_costcode_mapping_hg_contract
GO
Alter table pa_batch_other_pay_costcode_mapping DROP Constraint fk_pa_batch_other_pay_costcode_mapping_hg_schedule
GO
Alter table pa_batch_other_pay_costcode_mapping DROP Constraint fk_pa_batch_other_pay_costcode_mapping_hg_schedule_occupation
GO
Alter table pa_batch_other_pay_costcode_mapping DROP Constraint fk_pa_batch_other_pay_costcode_mapping_hg_union_contract
GO
Alter table pa_batch_other_pay_costcode_mapping DROP Constraint fk_pa_batch_other_pay_costcode_mapping_pa_batch
GO
Alter table pa_batch_other_pay_costcode_mapping DROP Constraint fk_pa_batch_other_pay_costcode_mapping_su_union_jurisdiction
GO
Alter table pa_batch DROP Constraint fk_pa_batch_pr_invoice1
GO
Alter table pa_batch DROP Constraint fk_pa_batch_su_location
GO
Alter table pc_pay_card DROP Constraint fk_pc_pay_card_em_occupation
GO
Alter table pc_pay_card DROP Constraint fk_pc_pay_card_em_project_employee
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_em_occupation
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_hg_contract
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_hg_schedule_occupation
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_pa_batch
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_pc_pay_card
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_ps_pay_sheet
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_su_location
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_su_union_jurisdiction
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_tc_expense
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_tc_other_pay
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_tc_timecard_gross
GO
Alter table pc_pay_card_gross DROP Constraint fk_pc_pay_card_gross_tc_timecard_header
GO
Alter table pc_pay_card DROP Constraint fk_pc_pay_card_pa_batch
GO
Alter table pc_pay_card DROP Constraint fk_pc_pay_card_pc_pay_card
GO
Alter table pc_pay_card DROP Constraint fk_pc_pay_card_tc_timecard_header
GO
Alter table pr_deduction_type_group_desc DROP Constraint fk_pr_deduction_type_group_desc_pr_deduction_type_group1
GO
Alter table pr_deduction_type_group_desc DROP Constraint fk_pr_deduction_type_group_desc_pr_deduction_type1
GO
Alter table pr_invoice_group DROP Constraint fk_pr_invoice_group_aa_eor1
GO
Alter table pr_invoice_messages DROP Constraint fk_pr_invoice_messages_pr_invoice
GO
Alter table pr_invoice DROP Constraint fk_pr_invoice_pr_invoice_group
GO
Alter table pr_invoice_sheet DROP Constraint fk_pr_invoice_sheet_pr_invoice1
GO
Alter table ps_pay_sheet DROP Constraint fk_pr_pay_sheet_pr_invoice_group1
GO
Alter table pr_pay_type_fee_class DROP Constraint fk_pr_pay_type_fee_class_cl_fee_class
GO
Alter table pr_pay_type_fee_class DROP Constraint fk_pr_pay_type_fee_class_pr_pay_type
GO
Alter table pr_pay_type_group_desc DROP Constraint fk_pr_pay_type_group_desc_pr_pay_type_group1
GO
Alter table pr_pay_type_group_desc DROP Constraint fk_pr_pay_type_group_desc_pr_pay_type1
GO
Alter table Pr_Tax_Limits DROP Constraint FK_Pr_Tax_Limits_Tax_Type_Id_Pr_Tax_Type
GO
Alter table pr_tax_type_group_desc DROP Constraint fk_pr_tax_type_group_desc_pr_tax_type_group1
GO
Alter table pr_tax_type_group_desc DROP Constraint fk_pr_tax_type_group_desc_pr_tax_type1
GO
Alter table pa_preInv_batch DROP Constraint fk_preinv_batch_pa_batch
GO
Alter table ps_deduction DROP Constraint fk_ps_deduction_eor_employee_garnishment
GO
Alter table ps_deduction DROP Constraint fk_ps_deduction_eor_employee_minor_trust_fund
GO
Alter table ps_deduction DROP Constraint fk_ps_deduction_ps_pay_sheet1
GO
Alter table ps_eor_tax DROP Constraint fk_ps_eor_tax_ps_pay_sheet1
GO
Alter table ps_eor_tax DROP Constraint fk_ps_eor_tax_tc_timecard_header1
GO
Alter table ps_garnishment DROP Constraint fk_ps_garnishment_ps_pay_sheet1
GO
Alter table ps_gtn_messages DROP Constraint fk_ps_gtn_pr_invoice_group
GO
Alter table ps_pay_sheet DROP Constraint fk_ps_pay_sheet_eo_eor_employee1
GO
Alter table ps_payment DROP Constraint fk_ps_payment_ps_pay_sheet1
GO
Alter table rp_report_category DROP Constraint fk_rp_report_category_rp_report1
GO
Alter table rp_report_column DROP Constraint fk_rp_report_column_rp_report1
GO
Alter table rp_report_group_detail_project DROP Constraint fk_rp_report_group_detail_project_rp_report_group1
GO
Alter table rp_report_group_detail_project DROP Constraint fk_rp_report_group_detail_project_rp_report1
GO
Alter table rp_report_group_detail DROP Constraint fk_rp_report_group_detail_rp_report_group1
GO
Alter table rp_report_group_detail DROP Constraint fk_rp_report_group_detail_rp_report1
GO
Alter table rp_report_param DROP Constraint fk_rp_report_param_rp_report1
GO
Alter table rp_report_securable DROP Constraint fk_rp_report_securable_rp_report1
GO
Alter table rp_report_securable DROP Constraint fk_rp_report_securable_sys_security_securable1
GO
Alter table sys_security_user DROP Constraint fk_Security_question_1_id
GO
Alter table sys_security_user DROP Constraint fk_Security_question_2_id
GO
Alter table sys_security_user DROP Constraint fk_Security_question_3_id
GO
Alter table su_holiday_date DROP Constraint fk_su_holiday_dates_su_holiday_def
GO
Alter table su_tax_rate DROP Constraint fk_su_tax_rate_cl_client
GO
Alter table su_tax_rate DROP Constraint fk_su_tax_rate_idLocation
GO
Alter table sys_security_role_securable DROP Constraint fk_sys_security_role_securable_sys_security_role
GO
Alter table sys_security_role_securable DROP Constraint fk_sys_security_role_securable_sys_security_securable
GO
Alter table sys_security_user DROP Constraint fk_sys_security_user_ax_office
GO
Alter table sys_security_user DROP Constraint fk_sys_security_user_cl_client
GO
Alter table sys_security_user DROP Constraint fk_sys_security_user_cl_project
GO
Alter table sys_security_user_history DROP Constraint FK_sys_security_user_history_sys_security_user
GO
Alter table sys_security_user_role DROP Constraint fk_sys_security_user_role_sys_security_role
GO
Alter table sys_security_user_role DROP Constraint fk_sys_security_user_role_sys_security_user
GO
Alter table tc_timecard_deduction DROP Constraint fk_tc_deduction_tc_timecard_header
GO
Alter table tc_expense DROP Constraint fk_tc_expense_as_expense_definition
GO
Alter table tc_expense DROP Constraint fk_tc_expense_tc_timecard_header
GO
Alter table tc_fringe DROP Constraint fk_tc_fringe_fr_fringe_line
GO
Alter table tc_fringe DROP Constraint fk_tc_fringe_tc_timecard_day
GO
Alter table tc_fringe DROP Constraint fk_tc_fringe_tc_timecard_header
GO
Alter table tc_other_pay DROP Constraint fk_tc_other_pay_as_expense_definition
GO
Alter table tc_other_pay DROP Constraint fk_tc_other_pay_tc_timecard_header
GO
Alter table tc_tax DROP Constraint fk_tc_tax_su_tax_rate
GO
Alter table tc_tax DROP Constraint fk_tc_tax_tc_timecard_header
GO
Alter table tc_timecard_billing DROP Constraint fk_tc_timecard_billing_tc_timecard_header
GO
Alter table tc_timecard_day DROP Constraint fk_tc_timecard_day_em_occupation
GO
Alter table tc_timecard_day_split DROP Constraint fk_tc_timecard_day_split_tc_timecard_day
GO
Alter table tc_timecard_day DROP Constraint fk_tc_timecard_day_su_location
GO
Alter table tc_timecard_day DROP Constraint fk_tc_timecard_day_tc_timecard_header
GO
Alter table tc_timecard_gross DROP Constraint fk_tc_timecard_gross_tc_timecard_day
GO
Alter table tc_timecard_gross DROP Constraint fk_tc_timecard_gross_tc_timecard_header
GO
Alter table tc_timecard_header DROP Constraint fk_tc_timecard_header_pr_pay_sheet1
GO
Alter table tc_timecard_header DROP Constraint fk_tc_timecard_header_su_location
GO
Alter table pr_tax_non_symmetry_client DROP Constraint pr_tax_non_symmetry_client_ibfk_1
GO
Alter table pr_tax_non_symmetry_client DROP Constraint pr_tax_non_symmetry_client_ibfk_2
GO
Alter table pr_tax_non_symmetry DROP Constraint pr_tax_non_symmetry_ibfk_1
GO
Alter table pr_tax_non_symmetry DROP Constraint pr_tax_non_symmetry_ibfk_2
GO
Alter table pr_tax_non_symmetry DROP Constraint pr_tax_non_symmetry_ibfk_3
GO
Alter table pr_tax_non_symmetry DROP Constraint pr_tax_non_symmetry_ibfk_4
GO
Alter table pr_tax_non_symmetry DROP Constraint pr_tax_non_symmetry_ibfk_5
GO
Alter table pr_tax_non_symmetry_location DROP Constraint pr_tax_non_symmetry_location_ibfk_1
GO
Alter table pr_tax_non_symmetry_location DROP Constraint pr_tax_non_symmetry_location_ibfk_2
GO

--Default Constraints

Alter table cl_client Drop Constraint DF__cl_client__use_c__00200768
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__is_fe__002AF460
GO
Alter table eo_eor_employee_w4_fed Drop Constraint DF__eo_eor_em__is_fw__004002F9
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__payAm__005FFE8A
GO
Alter table pa_batch_status Drop Constraint DF__pa_batch___updat__009508B4
GO
Alter table su_gross_mapping Drop Constraint DF__su_gross___htg_p__00B50445
GO
Alter table rp_category Drop Constraint DF__rp_catego__updat__00EA0E6F
GO
Alter table cl_client Drop Constraint DF__cl_client__allow__01142BA1
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__is_st__011F1899
GO
Alter table eo_eor_employee_w4_fed Drop Constraint DF__eo_eor_em__is_su__01342732
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__Delet__015422C3
GO
Alter table pa_batch_status Drop Constraint DF__pa_batch___updat__01892CED
GO
Alter table cf_fee_wcomp Drop Constraint DF__cf_fee_wc__Delet__019E3B86
GO
Alter table su_gross_mapping Drop Constraint DF__su_gross___sort___01A9287E
GO
Alter table hg_union_contract_benefit_group Drop Constraint DF__hg_union___Delet__01BE3717
GO
Alter table cl_client Drop Constraint DF__cl_client__is_al__02084FDA
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__is_lo__02133CD2
GO
Alter table eo_eor_employee_w4_fed Drop Constraint DF__eo_eor_em__is_sp__02284B6B
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__updat__024846FC
GO
Alter table cf_fee_wcomp Drop Constraint DF__cf_fee_wc__updat__02925FBF
GO
Alter table hg_union_contract_benefit_group Drop Constraint DF__hg_union___updat__02B25B50
GO
Alter table cl_client Drop Constraint DF__cl_client__is_fo__02FC7413
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__is_sy__0307610B
GO
Alter table eo_eor_employee_w4_fed Drop Constraint DF__eo_eor_em__is_ir__031C6FA4
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_hi__033C6B35
GO
Alter table rp_param Drop Constraint DF__rp_param__ignore__03C67B1A
GO
Alter table cl_client Drop Constraint DF__cl_client__is_fo__03F0984C
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__is_ra__03FB8544
GO
Alter table eo_eor_employee_w4_fed Drop Constraint DF__eo_eor_em__Delet__041093DD
GO
Alter table su_gross_mapping_one_day Drop Constraint DF__su_gross___htg_p__04859529
GO
Alter table rp_param Drop Constraint DF__rp_param__Delete__04BA9F53
GO
Alter table cl_client Drop Constraint DF__cl_client__is_fo__04E4BC85
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__exclu__04EFA97D
GO
Alter table eo_eor_employee_w4_fed Drop Constraint DF__eo_eor_em__updat__0504B816
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___is_bi__058EC7FB
GO
Alter table rp_param Drop Constraint DF__rp_param__update__05AEC38C
GO
Alter table cl_client Drop Constraint DF__cl_client__is_no__05D8E0BE
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__exclu__05E3CDB6
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__is_pa__062DE679
GO
Alter table cf_wc_code Drop Constraint DF__cf_wc_cod__descr__0662F0A3
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___is_re__0682EC34
GO
Alter table cl_client Drop Constraint DF__cl_client__is_no__06CD04F7
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__sort___06D7F1EF
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__is_di__07220AB2
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__pay_p__07420643
GO
Alter table cf_wc_code Drop Constraint DF__cf_wc_cod__Delet__075714DC
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___is_ex__0777106D
GO
Alter table cl_client Drop Constraint DF__cl_client__is_se__07C12930
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__Delet__07CC1628
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__is_ex__08162EEB
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__pay_p__08362A7C
GO
Alter table cf_wc_code Drop Constraint DF__cf_wc_cod__updat__084B3915
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___is_ex__086B34A6
GO
Alter table rp_print_audit Drop Constraint DF__rp_print___isErr__088B3037
GO
Alter table cl_client Drop Constraint DF__cl_client__is_ca__08B54D69
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__updat__08C03A61
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__ideor__08D548FA
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__is_pa__08E10149
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__is_ss__090A5324
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__pay_p__092A4EB5
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___cap_l__095F58DF
GO
Alter table rp_print_audit Drop Constraint DF__rp_print___err_m__097F5470
GO
Alter table cl_client Drop Constraint DF__cl_client__max_i__09A971A2
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__num_a__09C96D33
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__is_cf__09FE775D
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__pay_p__0A1E72EE
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___cap_y__0A537D18
GO
Alter table cl_client Drop Constraint DF__cl_client__wage___0A9D95DB
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__addit__0ABD916C
GO
Alter table cl_client Drop Constraint DF__cl_client__is_eg__0AC949BB
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_1__0AF29B96
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__pay_p__0B129727
GO
Alter table cf_wc_state Drop Constraint DF__cf_wc_sta__state__0B27A5C0
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___cap_w__0B47A151
GO
Alter table cl_client Drop Constraint DF__cl_client__wage___0B91BA14
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_al__0B9CA70C
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__is_fw__0BB1B5A5
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_2__0BE6BFCF
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__pay_p__0C06BB60
GO
Alter table cf_wc_state Drop Constraint DF__cf_wc_sta__effec__0C1BC9F9
GO
Alter table su_minor_trust Drop Constraint DF__su_minor___minim__0C26B6F1
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___cap_m__0C3BC58A
GO
Alter table hg_meal_penalty_detail Drop Constraint DF__hg_meal_p__max_m__0C70CFB4
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__calc___0C90CB45
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__is_su__0CA5D9DE
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_3__0CDAE408
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__pay_p__0CFADF99
GO
Alter table cf_wc_state Drop Constraint DF__cf_wc_sta__is_ba__0D0FEE32
GO
Alter table su_minor_trust Drop Constraint DF__su_minor___is_ta__0D1ADB2A
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___cap_c__0D2FE9C3
GO
Alter table ax_agent Drop Constraint DF__ax_agent__email__0D44F85C
GO
Alter table rp_report Drop Constraint DF__rp_report__repor__0D4FE554
GO
Alter table hg_meal_penalty_detail Drop Constraint DF__hg_meal_p__meals__0D64F3ED
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__calc___0D84EF7E
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__is_sp__0D99FE17
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_4__0DCF0841
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__net_a__0DEF03D2
GO
Alter table cf_wc_state Drop Constraint DF__cf_wc_sta__is_ex__0E04126B
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___net_c__0E240DFC
GO
Alter table ax_agent Drop Constraint DF__ax_agent__is_act__0E391C95
GO
Alter table rp_report Drop Constraint DF__rp_report__is_us__0E44098D
GO
Alter table hg_meal_penalty_detail Drop Constraint DF__hg_meal_p__subtr__0E591826
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_fl__0E7913B7
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__is_ir__0E8E2250
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_5__0EC32C7A
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__statu__0EE3280B
GO
Alter table cf_wc_state Drop Constraint DF__cf_wc_stat__rate__0EF836A4
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___prior__0F183235
GO
Alter table ax_agent Drop Constraint DF__ax_agent__Delete__0F2D40CE
GO
Alter table rp_report Drop Constraint DF__rp_report__is_ko__0F382DC6
GO
Alter table hg_meal_penalty_detail Drop Constraint DF__hg_meal_p__incl___0F4D3C5F
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_eo__0F6D37F0
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__Delet__0F824689
GO
Alter table aa_eor Drop Constraint DF__aa_eor__masterta__0F975522
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_6__0FB750B3
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__is_er__0FD74C44
GO
Alter table cf_wc_state Drop Constraint DF__cf_wc_sta__limit__0FEC5ADD
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___cap_y__100C566E
GO
Alter table ax_agent Drop Constraint DF__ax_agent__update__10216507
GO
Alter table rp_report Drop Constraint DF__rp_report__is_ex__102C51FF
GO
Alter table hg_meal_penalty_detail Drop Constraint DF__hg_meal_p__incl___10416098
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_bi__10615C29
GO
Alter table eo_eor_employee_w4_fed_backup Drop Constraint DF__eo_eor_em__updat__10766AC2
GO
Alter table aa_eor Drop Constraint DF__aa_eor__export_p__108B795B
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_7__10AB74EC
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__Delet__10CB707D
GO
Alter table cf_wc_state Drop Constraint DF__cf_wc_sta__Delet__10E07F16
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___zero___11007AA7
GO
Alter table rp_report Drop Constraint DF__rp_report__is_ch__11207638
GO
Alter table hg_meal_penalty_detail Drop Constraint DF__hg_meal_p__incl___113584D1
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_ex__11558062
GO
Alter table aa_eor Drop Constraint DF__aa_eor__is_force__117F9D94
GO
Alter table pr_deduction_class Drop Constraint DF__pr_deduct__Delet__118A8A8C
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_8__119F9925
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__updat__11BF94B6
GO
Alter table cf_wc_state Drop Constraint DF__cf_wc_sta__updat__11D4A34F
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___emp_m__11F49EE0
GO
Alter table rp_report Drop Constraint DF__rp_report__is_ru__12149A71
GO
Alter table hg_meal_penalty_detail Drop Constraint DF__hg_meal_p__incl___1229A90A
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__tax_r__1249A49B
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__ideor__125EB334
GO
Alter table pr_deduction_class Drop Constraint DF__pr_deduct__updat__127EAEC5
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__ssn_9__1293BD5E
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___emp_m__12E8C319
GO
Alter table ax_salesperson Drop Constraint DF__ax_salesp__sales__12FDD1B2
GO
Alter table rp_report Drop Constraint DF__rp_report__is_ru__1308BEAA
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___133DC8D4
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__num_a__1352D76D
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__Delet__1387E197
GO
Alter table su_text Drop Constraint DF__su_text__is_show__13C7D8B9
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___is_ac__13DCE752
GO
Alter table ax_salesperson Drop Constraint DF__ax_salespe__name__13F1F5EB
GO
Alter table rp_report Drop Constraint DF__rp_report__is_ge__13FCE2E3
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___1431ED0D
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__addit__1446FBA6
GO
Alter table aa_bank Drop Constraint DF__aa_bank__ideor__145C0A3F
GO
Alter table eo_eor_employee Drop Constraint DF__eo_eor_em__updat__147C05D0
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___zz_is__14D10B8B
GO
Alter table ax_salesperson Drop Constraint DF__ax_salesp__is_ac__14E61A24
GO
Alter table rp_report Drop Constraint DF__rp_report__Delet__14F1071C
GO
Alter table hg_contract Drop Constraint DF__hg_contra__time___151B244E
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___15261146
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__is_fw__153B1FDF
GO
Alter table aa_bank Drop Constraint DF__aa_bank__bank_no__15502E78
GO
Alter table pr_deduction_limit Drop Constraint DF__pr_deduct__Delet__155B1B70
GO
Alter table hg_schedule_occupation Drop Constraint DF__hg_schedu__is_NY__15BBD97A
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___zz_cd__15C52FC4
GO
Alter table ax_salesperson Drop Constraint DF__ax_salesp__Delet__15DA3E5D
GO
Alter table rp_report Drop Constraint DF__rp_report__updat__15E52B55
GO
Alter table hg_contract Drop Constraint DF__hg_contra__time___160F4887
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___161A357F
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__is_su__162F4418
GO
Alter table aa_bank Drop Constraint DF__aa_bank__disburs__164452B1
GO
Alter table pr_deduction_limit Drop Constraint DF__pr_deduct__updat__164F3FA9
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__calc___168449D3
GO
Alter table cl_client_benefit_grp Drop Constraint DF__cl_client__Delet__1699586C
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___zz_cd__16B953FD
GO
Alter table ax_salesperson Drop Constraint DF__ax_salesp__updat__16CE6296
GO
Alter table rp_report Drop Constraint DF__rp_report__is_cr__16D94F8E
GO
Alter table hg_contract Drop Constraint DF__hg_contra__calc___17036CC0
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___170E59B8
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__is_sp__17236851
GO
Alter table aa_bank Drop Constraint DF__aa_bank__bank_na__173876EA
GO
Alter table ps_pay_sheet Drop Constraint DF__ps_pay_sh__Is_Pa__175AD480
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__is_no__17786E0C
GO
Alter table cl_client_benefit_grp Drop Constraint DF__cl_client__updat__178D7CA5
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___Delet__17AD7836
GO
Alter table ax_salesperson Drop Constraint DF__ax_salesp__updat__17C286CF
GO
Alter table rp_report Drop Constraint DF__rp_report__outpu__17CD73C7
GO
Alter table hg_contract Drop Constraint DF__hg_contra__does___17F790F9
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___18027DF1
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__is_ir__18178C8A
GO
Alter table aa_bank Drop Constraint DF__aa_bank__bank_ac__182C9B23
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__rate___186C9245
GO
Alter table hg_union_contract_deduction Drop Constraint DF__hg_union___updat__18A19C6F
GO
Alter table rp_report Drop Constraint DF__rp_report__datab__18C19800
GO
Alter table hg_min_call_assignment Drop Constraint DF__hg_min_ca__day_n__18D6A699
GO
Alter table hg_contract Drop Constraint DF__hg_contra__same___18EBB532
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___18F6A22A
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__Delet__190BB0C3
GO
Alter table aa_bank Drop Constraint DF__aa_bank__descrip__1920BF5C
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__cap_l__192BAC54
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__pay_p__1960B67E
GO
Alter table rp_report Drop Constraint DF__rp_report__repor__19B5BC39
GO
Alter table hg_min_call_assignment Drop Constraint DF__hg_min_ca__day_o__19CACAD2
GO
Alter table hg_contract Drop Constraint DF__hg_contra__is_ha__19DFD96B
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___19EAC663
GO
Alter table eo_eor_employee_w4_fed_back_up_2_26 Drop Constraint DF__eo_eor_em__updat__19FFD4FC
GO
Alter table aa_bank Drop Constraint DF__aa_bank__bank_ro__1A14E395
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__cap_y__1A1FD08D
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__ot_pr__1A54DAB7
GO
Alter table hg_min_call_assignment Drop Constraint DF__hg_min_ca__rpv_m__1ABEEF0B
GO
Alter table hg_contract Drop Constraint DF__hg_contra__is_hi__1AD3FDA4
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___1ADEEA9C
GO
Alter table aa_bank Drop Constraint DF__aa_bank__acct_ty__1B0907CE
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__cap_w__1B13F4C6
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__total__1B48FEF0
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__addr___1B5E0D89
GO
Alter table los_cul_location_tbl Drop Constraint DF__los_cul_l__delet__1B7E091A
GO
Alter table hg_min_call_assignment Drop Constraint DF__hg_min_ca__rpv_m__1BB31344
GO
Alter table hg_contract Drop Constraint DF__hg_contra__is_no__1BC821DD
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___1BD30ED5
GO
Alter table eo_eor_employee_w4_state Drop Constraint DF__eo_eor_em__Delet__1BE81D6E
GO
Alter table aa_bank Drop Constraint DF__aa_bank__curr_co__1BFD2C07
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__cap_m__1C0818FF
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__total__1C3D2329
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__Clien__1C5231C2
GO
Alter table Symmetry_Tax_Ids Drop Constraint DF__Symmetry___idtax__1C5D1EBA
GO
Alter table rp_report_audit Drop Constraint DF__rp_report__viewe__1C9228E4
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___1CC7330E
GO
Alter table eo_eor_employee_w4_state Drop Constraint DF__eo_eor_em__updat__1CDC41A7
GO
Alter table aa_bank Drop Constraint DF__aa_bank__next_co__1CF15040
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__cap_c__1CFC3D38
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__estim__1D314762
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__addre__1D4655FB
GO
Alter table Symmetry_Tax_Ids Drop Constraint DF__Symmetry___tax_c__1D5142F3
GO
Alter table rp_report_audit Drop Constraint DF__rp_report__isErr__1D864D1D
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___1DBB5747
GO
Alter table aa_bank Drop Constraint DF__aa_bank__next_ha__1DE57479
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__is_un__1DF06171
GO
Alter table em_project_employee Drop Constraint DF__em_projec__accru__1E05700A
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__new_c__1E256B9B
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__addre__1E3A7A34
GO
Alter table Symmetry_Tax_Ids Drop Constraint DF__Symmetry___descr__1E45672C
GO
Alter table ax_union_local Drop Constraint DF__ax_union___union__1EA48E88
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___1EAF7B80
GO
Alter table aa_bank Drop Constraint DF__aa_bank__next_tr__1ED998B2
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__is_al__1EE485AA
GO
Alter table em_project_employee Drop Constraint DF__em_projec__is_ac__1EF99443
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__allow__1F198FD4
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client___city__1F2E9E6D
GO
Alter table ax_union_local Drop Constraint DF__ax_union___paren__1F98B2C1
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___1FA39FB9
GO
Alter table aa_bank Drop Constraint DF__aa_bank__next_de__1FCDBCEB
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__is_al__1FD8A9E3
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__is_de__200DB40D
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__state__2022C2A6
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__pay_p__2042BE37
GO
Alter table ax_union_local Drop Constraint DF__ax_union___non_u__208CD6FA
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___2097C3F2
GO
Alter table eo_eor_loan_out_corp_state Drop Constraint DF__eo_eor_lo__statu__20ACD28B
GO
Alter table aa_bank Drop Constraint DF__aa_bank__is_auto__20C1E124
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__is_bi__20CCCE1C
GO
Alter table tc_timecard_header Drop Constraint DF__tc_timeca__is_fr__2101D846
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client_b__zip__2116E6DF
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__pay_p__2136E270
GO
Alter table ax_union_local Drop Constraint DF__ax_union___allow__2180FB33
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__wage___218BE82B
GO
Alter table aa_bank Drop Constraint DF__aa_bank__is_shar__21B6055D
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__is_dg__21C0F255
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__count__220B0B18
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__pay_p__222B06A9
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_ba__22800C64
GO
Alter table aa_bank Drop Constraint DF__aa_bank__is_use___22AA2996
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__deduc__22B5168E
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__conta__22FF2F51
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__pay_p__231F2AE2
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_cr__2374309D
GO
Alter table aa_bank Drop Constraint DF__aa_bank__is_use___239E4DCF
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__Delet__23A93AC7
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__conta__23F3538A
GO
Alter table sys_printer Drop Constraint DF__sys_print__Delet__23FE4082
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__pay_p__24134F1B
GO
Alter table rp_report_category Drop Constraint DF__rp_report__displ__24334AAC
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_re__246854D6
GO
Alter table aa_bank Drop Constraint DF__aa_bank__is_use___24927208
GO
Alter table pr_deduction_type Drop Constraint DF__pr_deduct__updat__249D5F00
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__conta__24E777C3
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__pay_p__25077354
GO
Alter table rp_report_category Drop Constraint DF__rp_report__Delet__25276EE5
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__count__255C790F
GO
Alter table aa_bank Drop Constraint DF__aa_bank__max_com__25869641
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_ne__25C68D63
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__conta__25DB9BFC
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__pay_p__25FB978D
GO
Alter table cc_acct_type Drop Constraint DF__cc_acct_t__descr__2610A626
GO
Alter table rp_report_category Drop Constraint DF__rp_report__updat__261B931E
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__state__26509D48
GO
Alter table aa_bank Drop Constraint DF__aa_bank__max_han__267ABA7A
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_ad__26BAB19C
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__phone__26CFC035
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__pay_p__26EFBBC6
GO
Alter table cc_acct_type Drop Constraint DF__cc_acct_t__Delet__2704CA5F
GO
Alter table pr_tax_non_symmetry Drop Constraint DF__pr_tax_no__is_ac__2744C181
GO
Alter table aa_bank Drop Constraint DF__aa_bank__next_ba__276EDEB3
GO
Alter table pr_deduction_type_group Drop Constraint DF__pr_deduct__Delet__2779CBAB
GO
Alter table em_occupation Drop Constraint DF__em_occupa__pay_p__278EDA44
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_ad__27AED5D5
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__phone__27C3E46E
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_gt__27E3DFFF
GO
Alter table cc_acct_type Drop Constraint DF__cc_acct_t__updat__27F8EE98
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__dista__282DF8C2
GO
Alter table fr_fringe_type Drop Constraint DF__fr_fringe__descr__284DF453
GO
Alter table aa_bank Drop Constraint DF__aa_bank__is_ach___286302EC
GO
Alter table pr_deduction_type_group Drop Constraint DF__pr_deduct__updat__286DEFE4
GO
Alter table em_occupation Drop Constraint DF__em_occupa__ot_pr__2882FE7D
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_vo__28A2FA0E
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client_b__fax__28B808A7
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_er__28D80438
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__dista__29221CFB
GO
Alter table fr_fringe_type Drop Constraint DF__fr_fringe__calc___2942188C
GO
Alter table aa_bank Drop Constraint DF__aa_bank__is_ach___29572725
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_ne__29971E47
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__email__29AC2CE0
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_fi__29CC2871
GO
Alter table rp_report_column Drop Constraint DF__rp_report__colum__29EC2402
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__weekl__2A164134
GO
Alter table fr_fringe_type Drop Constraint DF__fr_fringe__is_ho__2A363CC5
GO
Alter table aa_bank Drop Constraint DF__aa_bank__Deleted__2A4B4B5E
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_ad__2A8B4280
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__produ__2AA05119
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_ch__2AC04CAA
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__descr__2AD55B43
GO
Alter table rp_report_column Drop Constraint DF__rp_report__colum__2AE0483B
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__pay_p__2B0A656D
GO
Alter table fr_fringe_type Drop Constraint DF__fr_fringe__is_va__2B2A60FE
GO
Alter table aa_bank Drop Constraint DF__aa_bank__update___2B3F6F97
GO
Alter table pr_deduction_type_group_desc Drop Constraint DF__pr_deduct__Delet__2B4A5C8F
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_ad__2B7F66B9
GO
Alter table cl_client_billing_contact Drop Constraint DF__cl_client__am_cu__2B947552
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_ch__2BB470E3
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__addre__2BC97F7C
GO
Alter table rp_report_column Drop Constraint DF__rp_report__is_pa__2BD46C74
GO
Alter table hg_night_premium_detail Drop Constraint DF__hg_night___pay_a__2BE97B0D
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__pay_s__2BFE89A6
GO
Alter table fr_fringe_type Drop Constraint DF__fr_fringe__is_pe__2C1E8537
GO
Alter table aa_bank Drop Constraint DF__aa_bank__update___2C3393D0
GO
Alter table pr_deduction_type_group_desc Drop Constraint DF__pr_deduct__updat__2C3E80C8
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_ad__2C738AF2
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_ch__2CA8951C
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__addre__2CBDA3B5
GO
Alter table rp_report_column Drop Constraint DF__rp_report__is_fe__2CC890AD
GO
Alter table hg_night_premium_detail Drop Constraint DF__hg_night___incl___2CDD9F46
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__on_ca__2CF2ADDF
GO
Alter table fr_fringe_type Drop Constraint DF__fr_fringe__is_we__2D12A970
GO
Alter table em_project_employee_expense Drop Constraint DF__em_projec__expen__2D47B39A
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_ch__2D67AF2B
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_dd__2D9CB955
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefit__city__2DB1C7EE
GO
Alter table rp_report_column Drop Constraint DF__rp_report__is_de__2DBCB4E6
GO
Alter table hg_night_premium_detail Drop Constraint DF__hg_night___incl___2DD1C37F
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__on_ca__2DE6D218
GO
Alter table fr_fringe_type Drop Constraint DF__fr_fringe__is_an__2E06CDA9
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_fo__2E5BD364
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_se__2E90DD8E
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__state__2EA5EC27
GO
Alter table rp_report_column Drop Constraint DF__rp_report__is_pe__2EB0D91F
GO
Alter table hg_night_premium_detail Drop Constraint DF__hg_night___incl___2EC5E7B8
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__on_ca__2EDAF651
GO
Alter table pr_tax_non_symmetry_client Drop Constraint DF__pr_tax_no__Delet__2EE5E349
GO
Alter table fr_fringe_type Drop Constraint DF__fr_fringe__is_40__2EFAF1E2
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_re__2F4FF79D
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_on__2F8501C7
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefit___zip__2F9A1060
GO
Alter table rp_report_column Drop Constraint DF__rp_report__Delet__2FA4FD58
GO
Alter table hg_night_premium_detail Drop Constraint DF__hg_night___incl___2FBA0BF1
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__on_ca__2FCF1A8A
GO
Alter table pr_tax_non_symmetry_client Drop Constraint DF__pr_tax_no__updat__2FDA0782
GO
Alter table aa_bank_check_num Drop Constraint DF__aa_bank_c__next___300424B4
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_re__30441BD6
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__Delet__30792600
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__count__308E3499
GO
Alter table rp_report_column Drop Constraint DF__rp_report__updat__30992191
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_ov__30B91D22
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__on_ca__30C33EC3
GO
Alter table pr_futa_credit_reduction Drop Constraint DF__pr_futa_c__effec__310335E5
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__work___3138400F
GO
Alter table sys_system_status Drop Constraint DF__sys_syste__is_sy__31583BA0
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__updat__316D4A39
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__phone__318258D2
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__on_ca__31B762FC
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__pay_t__31D75E8D
GO
Alter table pr_futa_credit_reduction Drop Constraint DF__pr_futa_c__Delet__31F75A1E
GO
Alter table eo_eor_employee_address Drop Constraint DF__eo_eor_em__count__320C68B7
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__work___322C6448
GO
Alter table cl_client_coordinators Drop Constraint DF__cl_client__delet__324172E1
GO
Alter table sys_system_status Drop Constraint DF__sys_syste__syste__324C5FD9
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__updat__32616E72
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__phone__32767D0B
GO
Alter table cl_client Drop Constraint DF__cl_client__is_si__0C85DE4D
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__max_m__32AB8735
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__bill___32CB82C6
GO
Alter table pr_futa_credit_reduction Drop Constraint DF__pr_futa_c__updat__32EB7E57
GO
Alter table eo_eor_employee_address Drop Constraint DF__eo_eor_em__is_ma__33008CF0
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__work___33208881
GO
Alter table sys_system_status Drop Constraint DF__sys_syste__Delet__33408412
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_ex__335592AB
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefit___fax__336AA144
GO
Alter table hg_prod_fee_assignment Drop Constraint DF__hg_prod_f__day_n__338A9CD5
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_si__6FB49575
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__scale__339FAB6E
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__send___33BFA6FF
GO
Alter table aa_bank_check_num_audit Drop Constraint DF__aa_bank_c__delet__33D4B598
GO
Alter table eo_eor_employee_address Drop Constraint DF__eo_eor_em__Delet__33F4B129
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__work___3414ACBA
GO
Alter table sys_system_status Drop Constraint DF__sys_syste__updat__3434A84B
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_pr__3449B6E4
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__Delet__345EC57D
GO
Alter table rp_report_group Drop Constraint DF__rp_report__descr__3469B275
GO
Alter table hg_prod_fee_assignment Drop Constraint DF__hg_prod_f__day_o__347EC10E
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_si__31AD415B
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__hide___3493CFA7
GO
Alter table pr_tax_non_symmetry_location Drop Constraint DF__pr_tax_no__locat__349EBC9F
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__inclu__34B3CB38
GO
Alter table eo_eor_employee_address Drop Constraint DF__eo_eor_em__updat__34E8D562
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__work___3508D0F3
GO
Alter table pr_invoice_group Drop Constraint DF__pr_invoic__is_ad__353DDB1D
GO
Alter table cc_benefit_group Drop Constraint DF__cc_benefi__updat__3552E9B6
GO
Alter table rp_report_group Drop Constraint DF__rp_report__edit___355DD6AE
GO
Alter table sys_security_user Drop Constraint DF__sys_secur__is_en__357DD23F
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__disal__3587F3E0
GO
Alter table pr_tax_non_symmetry_location Drop Constraint DF__pr_tax_no__Delet__3592E0D8
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__inclu__35A7EF71
GO
Alter table pr_futa_credit_reduction_billing Drop Constraint DF__pr_futa_c__effec__35C7EB02
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__work___35FCF52C
GO
Alter table rp_report_group Drop Constraint DF__rp_report__invoi__3651FAE7
GO
Alter table sys_security_user Drop Constraint DF__sys_secur__is_in__3671F678
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__disal__367C1819
GO
Alter table pr_tax_non_symmetry_location Drop Constraint DF__pr_tax_no__updat__36870511
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__inclu__369C13AA
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__idemp__36B12243
GO
Alter table pr_futa_credit_reduction_billing Drop Constraint DF__pr_futa_c__Delet__36BC0F3B
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__work___36F11965
GO
Alter table cl_client_costcode_mapping Drop Constraint DF__cl_client__htg_p__370627FE
GO
Alter table rp_report_group Drop Constraint DF__rp_report__is_br__37461F20
GO
Alter table sys_security_user Drop Constraint DF__sys_secur__is_lo__37661AB1
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__disal__37703C52
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__inclu__379037E3
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__is_co__37A5467C
GO
Alter table pr_futa_credit_reduction_billing Drop Constraint DF__pr_futa_c__updat__37B03374
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__work___37E53D9E
GO
Alter table cc_cat_type Drop Constraint DF__cc_cat_ty__descr__382F5661
GO
Alter table rp_report_group Drop Constraint DF__rp_report__Delet__383A4359
GO
Alter table sys_security_user Drop Constraint DF__sys_secur__num_o__385A3EEA
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__disal__3864608B
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__inclu__38845C1C
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__exemp__38996AB5
GO
Alter table eo_eor_employee_client_rehire Drop Constraint DF__eo_eor_em__delet__38B96646
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_co__38D961D7
GO
Alter table tc_fringe Drop Constraint DF__tc_fringe__multi__38F95D68
GO
Alter table pr_invoice Drop Constraint DF__pr_invoic__Delet__390E6C01
GO
Alter table cc_cat_type Drop Constraint DF__cc_cat_ty__Delet__39237A9A
GO
Alter table rp_report_group Drop Constraint DF__rp_report__updat__392E6792
GO
Alter table hg_schedule Drop Constraint DF__hg_schedu__is_hi__395884C4
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__incl___39788055
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__exemp__398D8EEE
GO
Alter table pc_pay_card Drop Constraint DF__pc_pay_ca__is_cf__39CD8610
GO
Alter table cl_client_fee Drop Constraint DF__cl_client__is_de__39E294A9
GO
Alter table tc_fringe Drop Constraint DF__tc_fringe__fring__39ED81A1
GO
Alter table pr_invoice Drop Constraint DF__pr_invoic__updat__3A02903A
GO
Alter table cc_cat_type Drop Constraint DF__cc_cat_ty__updat__3A179ED3
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__incl___3A6CA48E
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__exemp__3A81B327
GO
Alter table cl_client_fee Drop Constraint DF__cl_client__Delet__3AD6B8E2
GO
Alter table tc_fringe Drop Constraint DF__tc_fringe__episo__3AE1A5DA
GO
Alter table pr_invoice Drop Constraint DF__pr_invoic__updat__3AF6B473
GO
Alter table pr_tax_payment Drop Constraint DF__pr_tax_pa__payme__3B4BBA2E
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__incl___3B60C8C7
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__exemp__3B75D760
GO
Alter table cl_client_fee Drop Constraint DF__cl_client__updat__3BCADD1B
GO
Alter table tc_fringe Drop Constraint DF__tc_fringe__payou__3BD5CA13
GO
Alter table rp_report_group_detail Drop Constraint DF__rp_report__repor__3C0AD43D
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__sick___3C2ACFCE
GO
Alter table pr_tax_payment Drop Constraint DF__pr_tax_pa__send___3C3FDE67
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__incl___3C54ED00
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__exemp__3C69FB99
GO
Alter table pr_gl_acct Drop Constraint DF__pr_gl_acc__ideor__3C74E891
GO
Alter table cl_client_fee Drop Constraint DF__cl_client__updat__3CBF0154
GO
Alter table cc_cost_code Drop Constraint DF__cc_cost_c__Delet__3CF40B7E
GO
Alter table rp_report_group_detail Drop Constraint DF__rp_report__is_br__3CFEF876
GO
Alter table hg_schedule_occupation Drop Constraint DF__hg_schedu__is_ta__3D2915A8
GO
Alter table pr_tax_payment Drop Constraint DF__pr_tax_pa__sent___3D3402A0
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__incl___3D491139
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__exemp__3D5E1FD2
GO
Alter table pr_gl_acct Drop Constraint DF__pr_gl_acc__descr__3D690CCA
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__is_bi__3D7E1B63
GO
Alter table cl_client_fee Drop Constraint DF__cl_client__am_cu__3DB3258D
GO
Alter table cc_cost_code Drop Constraint DF__cc_cost_c__updat__3DE82FB7
GO
Alter table rp_report_group_detail Drop Constraint DF__rp_report__edit___3DF31CAF
GO
Alter table hg_schedule_occupation Drop Constraint DF__hg_schedu__is_al__3E1D39E1
GO
Alter table pr_tax_payment Drop Constraint DF__pr_tax_pa__Delet__3E2826D9
GO
Alter table fr_fringe_line Drop Constraint DF__fr_fringe__inclu__3E3D3572
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__exemp__3E52440B
GO
Alter table pr_gl_acct Drop Constraint DF__pr_gl_acc__Delet__3E5D3103
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__cap_l__3E723F9C
GO
Alter table pa_batch Drop Constraint DF__pa_batch__allow___3EC74557
GO
Alter table rp_report_group_detail Drop Constraint DF__rp_report__invoi__3EE740E8
GO
Alter table hg_schedule_occupation Drop Constraint DF__hg_schedu__is_ac__3F115E1A
GO
Alter table pr_tax_payment Drop Constraint DF__pr_tax_pa__updat__3F1C4B12
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__exemp__3F466844
GO
Alter table pr_gl_acct Drop Constraint DF__pr_gl_acc__updat__3F51553C
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__cap_y__3F6663D5
GO
Alter table pa_batch Drop Constraint DF__pa_batch__travel__3FBB6990
GO
Alter table rp_report_group_detail Drop Constraint DF__rp_report__batch__3FDB6521
GO
Alter table hg_schedule_occupation Drop Constraint DF__hg_schedu__is_ex__40058253
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__symme__403A8C7D
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__cap_w__405A880E
GO
Alter table pa_batch Drop Constraint DF__pa_batch__ignore__40AF8DC9
GO
Alter table cc_cost_group Drop Constraint DF__cc_cost_g__acct___40C49C62
GO
Alter table rp_report_group_detail Drop Constraint DF__rp_report__Delet__40CF895A
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__allow__412EB0B6
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__cap_m__414EAC47
GO
Alter table pa_batch Drop Constraint DF__pa_batch__suppre__41A3B202
GO
Alter table cc_cost_group Drop Constraint DF__cc_cost_g__Delet__41B8C09B
GO
Alter table rp_report_group_detail Drop Constraint DF__rp_report__updat__41C3AD93
GO
Alter table pr_tax_states Drop Constraint DF__pr_tax_st__defau__41F8B7BD
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__displ__4222D4EF
GO
Alter table pr_invoice_group_status Drop Constraint DF__pr_invoic__is_er__422DC1E7
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__cap_c__4242D080
GO
Alter table tc_expense Drop Constraint DF__tc_expens__expen__4262CC11
GO
Alter table cl_client_fee_loc Drop Constraint DF__cl_client__Delet__4277DAAA
GO
Alter table pa_batch Drop Constraint DF__pa_batch__is_int__4297D63B
GO
Alter table cc_cost_group Drop Constraint DF__cc_cost_g__updat__42ACE4D4
GO
Alter table fr_fringe_line_detail Drop Constraint DF__fr_fringe__max_u__4301EA8F
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__Delet__4316F928
GO
Alter table pr_invoice_group_status Drop Constraint DF__pr_invoic__is_fi__4321E620
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__net_c__4336F4B9
GO
Alter table tc_expense Drop Constraint DF__tc_expens__expen__4356F04A
GO
Alter table cl_client_fee_loc Drop Constraint DF__cl_client__updat__436BFEE3
GO
Alter table pa_batch Drop Constraint DF__pa_batch__is_rxd__438BFA74
GO
Alter table pr_tax_states_non_res_cert Drop Constraint DF__pr_tax_st__res_s__43E1002F
GO
Alter table aa_employee_type Drop Constraint DF__aa_employ__updat__440B1D61
GO
Alter table pr_invoice_group_status Drop Constraint DF__pr_invoic__is_ch__44160A59
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__prior__442B18F2
GO
Alter table pa_batch Drop Constraint DF__pa_batch__is_etc__44801EAD
GO
Alter table pr_tax_states_non_res_cert Drop Constraint DF__pr_tax_st__Delet__44D52468
GO
Alter table pr_invoice_group_status Drop Constraint DF__pr_invoic__is_se__450A2E92
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__cap_y__451F3D2B
GO
Alter table tc_timecard_billing Drop Constraint DF__tc_timeca__is_fl__455F344D
GO
Alter table pa_batch Drop Constraint DF__pa_batch__is_rev__457442E6
GO
Alter table cc_cost_group_detail Drop Constraint DF__cc_cost_g__zz_cc__4589517F
GO
Alter table pr_invoice_group_status Drop Constraint DF__pr_invoic__Delet__45FE52CB
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__zero___46136164
GO
Alter table tc_timecard_billing Drop Constraint DF__tc_timeca__count__46535886
GO
Alter table pa_batch Drop Constraint DF__pa_batch__is_cfw__4668671F
GO
Alter table cc_cost_group_detail Drop Constraint DF__cc_cost_g__zz_cc__467D75B8
GO
Alter table rp_report_group_detail_project Drop Constraint DF__rp_report__repor__468862B0
GO
Alter table pr_invoice_group_status Drop Constraint DF__pr_invoic__updat__46F27704
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__emp_m__4707859D
GO
Alter table tc_timecard_billing Drop Constraint DF__tc_timeca__tk_wo__47477CBF
GO
Alter table cc_cost_group_detail Drop Constraint DF__cc_cost_g__zz_cc__477199F1
GO
Alter table rp_report_group_detail_project Drop Constraint DF__rp_report__is_br__477C86E9
GO
Alter table pr_tax_type_group Drop Constraint DF__pr_tax_ty__Delet__47B19113
GO
Alter table pr_invoice_group_status Drop Constraint DF__pr_invoic__updat__47E69B3D
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__emp_m__47FBA9D6
GO
Alter table tc_timecard_billing Drop Constraint DF__tc_timeca__Delet__483BA0F8
GO
Alter table cc_cost_group_detail Drop Constraint DF__cc_cost_g__Delet__4865BE2A
GO
Alter table rp_report_group_detail_project Drop Constraint DF__rp_report__edit___4870AB22
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__AM_ad__4885B9BB
GO
Alter table pr_tax_type_group Drop Constraint DF__pr_tax_ty__updat__48A5B54C
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__is_ac__48EFCE0F
GO
Alter table tc_timecard_billing Drop Constraint DF__tc_timeca__updat__492FC531
GO
Alter table cc_cost_group_detail Drop Constraint DF__cc_cost_g__updat__4959E263
GO
Alter table rp_report_group_detail_project Drop Constraint DF__rp_report__invoi__4964CF5B
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__PM_ad__4979DDF4
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__zz_is__49E3F248
GO
Alter table cl_client_prod_job_num Drop Constraint DF__cl_client__Delet__4A18FC72
GO
Alter table rp_report_group_detail_project Drop Constraint DF__rp_report__batch__4A58F394
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__is_mu__4A6E022D
GO
Alter table pr_invoice_messages Drop Constraint DF__pr_invoic__Delet__4AC307E8
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__zz_ce__4AD81681
GO
Alter table cl_client_prod_job_num Drop Constraint DF__cl_client__updat__4B0D20AB
GO
Alter table rp_report_group_detail_project Drop Constraint DF__rp_report__Delet__4B4D17CD
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__incl___4B622666
GO
Alter table pr_tax_type_group_desc Drop Constraint DF__pr_tax_ty__Delet__4B8221F7
GO
Alter table pr_invoice_messages Drop Constraint DF__pr_invoic__creat__4BB72C21
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__zz_cd__4BCC3ABA
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__calc___4BEC364B
GO
Alter table rp_report_group_detail_project Drop Constraint DF__rp_report__updat__4C413C06
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__incl___4C564A9F
GO
Alter table pr_tax_type_group_desc Drop Constraint DF__pr_tax_ty__updat__4C764630
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__zz_cd__4CC05EF3
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__ot_pr__4CE05A84
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__incl___4D4A6ED8
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__Delet__4DB4832C
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_app__4DD47EBD
GO
Alter table cc_cost_group_overhead Drop Constraint DF__cc_cost_g__Delet__4E1E9780
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__incl___4E3E9311
GO
Alter table aa_eor_sui Drop Constraint DF__aa_eor_su__inclu__4E88ABD4
GO
Alter table eo_eor_employee_deduction Drop Constraint DF__eo_eor_em__updat__4EA8A765
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_app__4EC8A2F6
GO
Alter table cl_client_salesperson Drop Constraint DF__cl_client__sales__4EDDB18F
GO
Alter table tc_timecard_day_split Drop Constraint DF__tc_timeca__from___4EE89E87
GO
Alter table pa_batch_billing Drop Constraint DF__pa_batch___Delet__4EFDAD20
GO
Alter table cc_cost_group_overhead Drop Constraint DF__cc_cost_g__updat__4F12BBB9
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__allow__4F32B74A
GO
Alter table aa_eor_sui Drop Constraint DF__aa_eor_su__effec__4F7CD00D
GO
Alter table pr_invoice_sheet Drop Constraint DF__pr_invoic__statu__4F87BD05
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_app__4FBCC72F
GO
Alter table cl_client_salesperson Drop Constraint DF__cl_client__am_cu__4FD1D5C8
GO
Alter table tc_timecard_day_split Drop Constraint DF__tc_timeca__g_gro__4FDCC2C0
GO
Alter table pa_batch_billing Drop Constraint DF__pa_batch___updat__4FF1D159
GO
Alter table hg_rest_violation_rule_detail Drop Constraint DF__hg_rest_v__calc___5026DB83
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK2_n__503BEA1C
GO
Alter table aa_eor_sui Drop Constraint DF__aa_eor_su__Delet__5070F446
GO
Alter table pr_invoice_sheet Drop Constraint DF__pr_invoic__is_er__507BE13E
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__OT_ru__50B0EB68
GO
Alter table cl_client_salesperson Drop Constraint DF__cl_client__rate___50C5FA01
GO
Alter table rp_report_param Drop Constraint DF__rp_report__displ__5105F123
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK3_n__51300E55
GO
Alter table pr_tax_type_rate Drop Constraint DF__pr_tax_ty__tax_r__513AFB4D
GO
Alter table aa_eor_sui Drop Constraint DF__aa_eor_su__updat__5165187F
GO
Alter table pr_invoice_sheet Drop Constraint DF__pr_invoic__Delet__51700577
GO
Alter table pr_vendor Drop Constraint DF__pr_vendor__is_ac__51851410
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__MP_ru__51A50FA1
GO
Alter table cl_client_salesperson Drop Constraint DF__cl_client__rate___51BA1E3A
GO
Alter table cc_overhead_type Drop Constraint DF__cc_overhe__descr__51EF2864
GO
Alter table rp_report_param Drop Constraint DF__rp_report__is_re__51FA155C
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK4_n__5224328E
GO
Alter table pr_tax_type_rate Drop Constraint DF__pr_tax_ty__tax_n__522F1F86
GO
Alter table pr_invoice_sheet Drop Constraint DF__pr_invoic__updat__526429B0
GO
Alter table pr_vendor Drop Constraint DF__pr_vendor__Delet__52793849
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__rv_ho__529933DA
GO
Alter table cl_client_salesperson Drop Constraint DF__cl_client__rate___52AE4273
GO
Alter table cc_overhead_type Drop Constraint DF__cc_overhe__Delet__52E34C9D
GO
Alter table rp_report_param Drop Constraint DF__rp_report__ignor__52EE3995
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK5_n__531856C7
GO
Alter table pr_tax_type_rate Drop Constraint DF__pr_tax_ty__Delet__532343BF
GO
Alter table pr_vendor Drop Constraint DF__pr_vendor__updat__536D5C82
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__rv_ho__538D5813
GO
Alter table cl_client_salesperson Drop Constraint DF__cl_client__Delet__53A266AC
GO
Alter table tc_timecard_deduction Drop Constraint DF__tc_timeca__amoun__53AD53A4
GO
Alter table pa_batch_deduction Drop Constraint DF__pa_batch___is_bi__53C2623D
GO
Alter table cc_overhead_type Drop Constraint DF__cc_overhe__updat__53D770D6
GO
Alter table rp_report_param Drop Constraint DF__rp_report__Delet__53E25DCE
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK6_n__540C7B00
GO
Alter table hg_change_of_day_rule_assignment Drop Constraint DF__hg_change__day_n__542C7691
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__NP_ru__54817C4C
GO
Alter table cl_client_salesperson Drop Constraint DF__cl_client__updat__54968AE5
GO
Alter table tc_timecard_deduction Drop Constraint DF__tc_timeca__is_no__54A177DD
GO
Alter table pa_batch_deduction Drop Constraint DF__pa_batch___Delet__54B68676
GO
Alter table rp_report_param Drop Constraint DF__rp_report__updat__54D68207
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK7_n__55009F39
GO
Alter table hg_change_of_day_rule_assignment Drop Constraint DF__hg_change__day_o__55209ACA
GO
Alter table aa_signatory Drop Constraint DF__aa_signat__Delet__5535A963
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_mak__5575A085
GO
Alter table cl_client_salesperson Drop Constraint DF__cl_client__updat__558AAF1E
GO
Alter table tc_timecard_deduction Drop Constraint DF__tc_timeca__is_on__55959C16
GO
Alter table pa_batch_deduction Drop Constraint DF__pa_batch___updat__55AAAAAF
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK8_n__55F4C372
GO
Alter table ps_deduction Drop Constraint DF__ps_deduct__is_no__55FFB06A
GO
Alter table aa_signatory Drop Constraint DF__aa_signat__updat__5629CD9C
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__sort___5634BA94
GO
Alter table eo_eor_employee_garnishment Drop Constraint DF__eo_eor_em__prior__5649C92D
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_add__5669C4BE
GO
Alter table tc_timecard_deduction Drop Constraint DF__tc_timeca__zero___5689C04F
GO
Alter table cf_fee_class Drop Constraint DF__cf_fee_cl__descr__56B3DD81
GO
Alter table hg_rule_assignment Drop Constraint DF__hg_rule_a__budge__56D3D912
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK9_n__56E8E7AB
GO
Alter table ps_deduction Drop Constraint DF__ps_deduct__Delet__56F3D4A3
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_se__5728DECD
GO
Alter table eo_eor_employee_garnishment Drop Constraint DF__eo_eor_em__is_ac__573DED66
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_pho__575DE8F7
GO
Alter table tc_timecard_deduction Drop Constraint DF__tc_timeca__Delet__577DE488
GO
Alter table cf_fee_class Drop Constraint DF__cf_fee_cl__is_wc__57A801BA
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK10___57DD0BE4
GO
Alter table ps_deduction Drop Constraint DF__ps_deduct__updat__57E7F8DC
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__scale__581D0306
GO
Alter table eo_eor_employee_garnishment Drop Constraint DF__eo_eor_em__Delet__5832119F
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_int__58520D30
GO
Alter table tc_timecard_deduction Drop Constraint DF__tc_timeca__updat__587208C1
GO
Alter table cf_fee_class Drop Constraint DF__cf_fee_cl__is_pe__589C25F3
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK6_A__58D1301D
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_va__5911273F
GO
Alter table eo_eor_employee_garnishment Drop Constraint DF__eo_eor_em__updat__592635D8
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_for__59463169
GO
Alter table cf_fee_class Drop Constraint DF__cf_fee_cl__is_ta__59904A2C
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK7_A__59C55456
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_ho__5A054B78
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__g_cal__5A3A55A2
GO
Alter table cl_client_sui Drop Constraint DF__cl_client__inclu__5A4F643B
GO
Alter table cf_fee_class Drop Constraint DF__cf_fee_cl__is_co__5A846E65
GO
Alter table rp_report_securable Drop Constraint DF__rp_report__Delet__5A8F5B5D
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK8_A__5AB9788F
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_mi__5AF96FB1
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__unwor__5B2E79DB
GO
Alter table cl_client_sui Drop Constraint DF__cl_client__effec__5B438874
GO
Alter table cf_fee_class Drop Constraint DF__cf_fee_cl__is_ha__5B78929E
GO
Alter table rp_report_securable Drop Constraint DF__rp_report__updat__5B837F96
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK9_A__5BAD9CC8
GO
Alter table as_expense_definition Drop Constraint DF__as_expens__taxab__5BE2A6F2
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_ex__5BED93EA
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__is_ho__5C229E14
GO
Alter table cl_client_sui Drop Constraint DF__cl_client__Delet__5C37ACAD
GO
Alter table cf_fee_class Drop Constraint DF__cf_fee_cl__Delet__5C6CB6D7
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK10___5CA1C101
GO
Alter table as_expense_definition Drop Constraint DF__as_expens__fring__5CD6CB2B
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_ta__5CE1B823
GO
Alter table cl_client_sui Drop Constraint DF__cl_client__updat__5D2BD0E6
GO
Alter table tc_timecard_msgs Drop Constraint DF__tc_timeca__Delet__5D36BDDE
GO
Alter table cf_fee_class Drop Constraint DF__cf_fee_cl__updat__5D60DB10
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK6_R__5D95E53A
GO
Alter table ps_eor_tax Drop Constraint DF__ps_eor_ta__is_su__5DA0D232
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_co__5DD5DC5C
GO
Alter table eo_eor_employee_garnishment_credit Drop Constraint DF__eo_eor_em__Delet__5DEAEAF5
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK7_R__5E8A0973
GO
Alter table ps_eor_tax Drop Constraint DF__ps_eor_ta__is_pe__5E94F66B
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_fr__5ECA0095
GO
Alter table eo_eor_employee_garnishment_credit Drop Constraint DF__eo_eor_em__updat__5EDF0F2E
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK8_R__5F7E2DAC
GO
Alter table ps_eor_tax Drop Constraint DF__ps_eor_ta__ideor__5F891AA4
GO
Alter table ax_disk_format Drop Constraint DF__ax_disk_f__am_cu__5FB337D6
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_co__5FBE24CE
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__descr__603D47BB
GO
Alter table sick_time_accrual_caps_weekly_data Drop Constraint DF__sick_time__worke__604834B3
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK9_R__607251E5
GO
Alter table ps_eor_tax Drop Constraint DF__ps_eor_ta__count__607D3EDD
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_fe__60B24907
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_gl__61316BF4
GO
Alter table sick_time_accrual_caps_weekly_data Drop Constraint DF__sick_time__sick___613C58EC
GO
Alter table hg_rule_header Drop Constraint DF__hg_rule_h__prev___61516785
GO
Alter table su_tracking_key_set Drop Constraint DF__su_tracki__TK10___6166761E
GO
Alter table ps_eor_tax Drop Constraint DF__ps_eor_ta__taxab__61716316
GO
Alter table hg_consec_day_pay_band_detail Drop Constraint DF__hg_consec__band___618671AF
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_re__61A66D40
GO
Alter table tc_timecard_gross Drop Constraint DF__tc_timeca__pay_t__61DB776A
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ba__6225902D
GO
Alter table sick_time_accrual_caps_weekly_data Drop Constraint DF__sick_time__clien__62307D25
GO
Alter table hg_rule_header Drop Constraint DF__hg_rule_h__sunda__62458BBE
GO
Alter table ps_eor_tax Drop Constraint DF__ps_eor_ta__Delet__6265874F
GO
Alter table hg_consec_day_pay_band_detail Drop Constraint DF__hg_consec__elaps__627A95E8
GO
Alter table ax_product_line Drop Constraint DF__ax_produc__produ__628FA481
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_ov__629A9179
GO
Alter table eo_eor_employee_i9 Drop Constraint DF__eo_eor_em__delet__62AFA012
GO
Alter table tc_timecard_gross Drop Constraint DF__tc_timeca__pay_t__62CF9BA3
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ex__6319B466
GO
Alter table sick_time_accrual_caps_weekly_data Drop Constraint DF__sick_time__emplo__6324A15E
GO
Alter table hg_rule_header Drop Constraint DF__hg_rule_h__wk_to__6339AFF7
GO
Alter table ps_eor_tax Drop Constraint DF__ps_eor_ta__updat__6359AB88
GO
Alter table ax_product_line Drop Constraint DF__ax_produc__descr__6383C8BA
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_su__638EB5B2
GO
Alter table eo_eor_employee_i9 Drop Constraint DF__eo_eor_em__updat__63A3C44B
GO
Alter table tc_timecard_day Drop Constraint DF__tc_timeca__sick___63AF7C9A
GO
Alter table tc_timecard_gross Drop Constraint DF__tc_timeca__g_pen__63C3BFDC
GO
Alter table cl_project_batch_fee Drop Constraint DF__cl_projec__is_fl__63D8CE75
GO
Alter table temp_project_ids Drop Constraint DF__temp_project__id__63E3BB6D
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_re__640DD89F
GO
Alter table sick_time_accrual_caps_weekly_data Drop Constraint DF__sick_time__is_pr__6418C597
GO
Alter table hg_rule_header Drop Constraint DF__hg_rule_h__wk_to__642DD430
GO
Alter table cl_project Drop Constraint DF__cl_projec__job_n__6442E2C9
GO
Alter table ax_product_line Drop Constraint DF__ax_produc__acct___6477ECF3
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__statu__6482D9EB
GO
Alter table tc_timecard_gross Drop Constraint DF__tc_timeca__from___64B7E415
GO
Alter table cl_project_batch_fee Drop Constraint DF__cl_projec__is_de__64CCF2AE
GO
Alter table pa_batch_fee Drop Constraint DF__pa_batch___is_fl__64ECEE3F
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ba__6501FCD8
GO
Alter table cl_project Drop Constraint DF__cl_projec__optio__65370702
GO
Alter table ax_product_line Drop Constraint DF__ax_produc__statu__656C112C
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__Delet__6576FE24
GO
Alter table tc_timecard_gross Drop Constraint DF__tc_timeca__backu__65AC084E
GO
Alter table cl_project_batch_fee Drop Constraint DF__cl_projec__Delet__65C116E7
GO
Alter table pa_batch_fee Drop Constraint DF__pa_batch___is_de__65E11278
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ca__65F62111
GO
Alter table cl_project Drop Constraint DF__cl_projec__trave__662B2B3B
GO
Alter table hg_consec_day_rule Drop Constraint DF__hg_consec__must___664B26CC
GO
Alter table ax_product_line Drop Constraint DF__ax_produc__Delet__66603565
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__updat__666B225D
GO
Alter table cl_project_batch_fee Drop Constraint DF__cl_projec__updat__66B53B20
GO
Alter table pa_batch_fee Drop Constraint DF__pa_batch___Delet__66D536B1
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ca__66EA454A
GO
Alter table sick_time_accrual_processed_data Drop Constraint DF__sick_time__num_w__66F53242
GO
Alter table cl_project Drop Constraint DF__cl_projec__use_c__671F4F74
GO
Alter table hg_consec_day_rule Drop Constraint DF__hg_consec__must___673F4B05
GO
Alter table ax_product_line Drop Constraint DF__ax_produc__updat__6754599E
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__updat__675F4696
GO
Alter table eo_eor_employee_minor_trust_fund Drop Constraint DF__eo_eor_em__is_ac__6774552F
GO
Alter table cl_project_batch_fee Drop Constraint DF__cl_projec__updat__67A95F59
GO
Alter table pa_batch_fee Drop Constraint DF__pa_batch___updat__67C95AEA
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ca__67DE6983
GO
Alter table sick_time_accrual_processed_data Drop Constraint DF__sick_time__is_el__67E9567B
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_no__681373AD
GO
Alter table ps_garnishment Drop Constraint DF__ps_garnis__is_no__681E60A5
GO
Alter table hg_consec_day_rule Drop Constraint DF__hg_consec__must___68336F3E
GO
Alter table ax_product_line Drop Constraint DF__ax_produc__updat__68487DD7
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_ar__68536ACF
GO
Alter table eo_eor_employee_minor_trust_fund Drop Constraint DF__eo_eor_em__Delet__68687968
GO
Alter table pa_batch_fee Drop Constraint DF__pa_batch___updat__68BD7F23
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ca__68D28DBC
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__r1_10__68F2894D
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_se__690797E6
GO
Alter table ps_garnishment Drop Constraint DF__ps_garnis__Delet__691284DE
GO
Alter table hg_consec_day_rule Drop Constraint DF__hg_consec__round__69279377
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_sh__69478F08
GO
Alter table eo_eor_employee_minor_trust_fund Drop Constraint DF__eo_eor_em__updat__695C9DA1
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ca__69C6B1F5
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__r2_15__69E6AD86
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_em__69FBBC1F
GO
Alter table ps_garnishment Drop Constraint DF__ps_garnis__updat__6A06A917
GO
Alter table hg_consec_day_rule Drop Constraint DF__hg_consec__is_wo__6A1BB7B0
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_sh__6A3BB341
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__idcli__6A70BD6B
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ca__6ABAD62E
GO
Alter table sick_time_accrual_processed_history_data Drop Constraint DF__sick_time__num_w__6AC5C326
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__r3_20__6ADAD1BF
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_zi__6AEFE058
GO
Alter table cf_wc_group Drop Constraint DF__cf_wc_gro__descr__6B24EA82
GO
Alter table pr_pay_type Drop Constraint DF__pr_pay_ty__is_si__6B2FD77A
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__idpro__6B64E1A4
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ca__6BAEFA67
GO
Alter table sick_time_accrual_processed_history_data Drop Constraint DF__sick_time__is_el__6BB9E75F
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__r4_ho__6BCEF5F8
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_ca__6BE40491
GO
Alter table cf_wc_group Drop Constraint DF__cf_wc_gro__is_ot__6C190EBB
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__idpro__6C5905DD
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_ca__6CA31EA0
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__r5_ho__6CC31A31
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_in__6CD828CA
GO
Alter table hg_consec_day_rule_assignment Drop Constraint DF__hg_consec__day_n__6CF8245B
GO
Alter table cf_wc_group Drop Constraint DF__cf_wc_gro__is_ex__6D0D32F4
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__calc___6D4D2A16
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__is_al__6D9742D9
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__r6_ho__6DB73E6A
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_se__6DCC4D03
GO
Alter table ps_gtn_messages Drop Constraint DF__ps_gtn_me__Delet__6DD739FB
GO
Alter table hg_consec_day_rule_assignment Drop Constraint DF__hg_consec__day_o__6DEC4894
GO
Alter table cf_wc_group Drop Constraint DF__cf_wc_gro__exp_r__6E01572D
GO
Alter table pr_pay_type_fee_class Drop Constraint DF__pr_pay_ty__is_ac__6E0C4425
GO
Alter table eo_eor_employee_minor_trust_fund_credit Drop Constraint DF__eo_eor_em__Delet__6E2152BE
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__pay_u__6E414E4F
GO
Alter table cl_project_benefit_grp Drop Constraint DF__cl_projec__Delet__6E565CE8
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__statu__6E8B6712
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__emplo__6E96540A
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__r7_ho__6EAB62A3
GO
Alter table cl_project Drop Constraint DF__cl_projec__is_cf__6EC0713C
GO
Alter table ps_gtn_messages Drop Constraint DF__ps_gtn_me__creat__6ECB5E34
GO
Alter table cf_wc_group Drop Constraint DF__cf_wc_gro__is_ac__6EF57B66
GO
Alter table pr_pay_type_fee_class Drop Constraint DF__pr_pay_ty__Delet__6F00685E
GO
Alter table eo_eor_employee_minor_trust_fund_credit Drop Constraint DF__eo_eor_em__updat__6F1576F7
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__pay_a__6F357288
GO
Alter table cl_project_benefit_grp Drop Constraint DF__cl_projec__updat__6F4A8121
GO
Alter table pa_batch_gross_costcode_mapping Drop Constraint DF__pa_batch___htg_p__6F6A7CB2
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__Delet__6F7F8B4B
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__emplo__6F8A7843
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__r8_ho__6F9F86DC
GO
Alter table cf_wc_group Drop Constraint DF__cf_wc_gro__Delet__6FE99F9F
GO
Alter table pr_pay_type_fee_class Drop Constraint DF__pr_pay_ty__updat__6FF48C97
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__actua__702996C1
GO
Alter table cf_fee_type Drop Constraint DF__cf_fee_ty__updat__7073AF84
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__emplo__707E9C7C
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__gold___7093AB15
GO
Alter table cf_wc_group Drop Constraint DF__cf_wc_gro__updat__70DDC3D8
GO
Alter table pr_pay_type_fee_class Drop Constraint DF__pr_pay_ty__updat__70E8B0D0
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__pensi__711DBAFA
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__is_ba__7172C0B5
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__ot_pr__7187CF4E
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__hourl__7211DF33
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__is_pa__7266E4EE
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__short__727BF387
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__is_se__729BEF18
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__bank___72E607DB
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__benef__7306036C
GO
Alter table cf_fee_gl Drop Constraint DF__cf_fee_gl__Delet__73501C2F
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__is_ca__735B0927
GO
Alter table hg_rule_detail Drop Constraint DF__hg_rule_d__has_m__737017C0
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__payme__73901351
GO
Alter table cl_client_billing_pool Drop Constraint DF__cl_client__pool___73BA3083
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__bank___73DA2C14
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__sort___73FA27A5
GO
Alter table cf_fee_gl Drop Constraint DF__cf_fee_gl__updat__74444068
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__rehir__744F2D60
GO
Alter table sys_security_user Drop Constraint DF__sys_secur__is_cl__74794A92
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__bank___7484378A
GO
Alter table cl_client_billing_pool Drop Constraint DF__cl_client__descr__74AE54BC
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__acct___74CE504D
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_se__74EE4BDE
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__wait___75435199
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__bank___75785BC3
GO
Alter table hg_consec_day_rule_detail Drop Constraint DF__hg_consec__inclu__758D6A5C
GO
Alter table pr_pay_type_group Drop Constraint DF__pr_pay_ty__Delet__75AD65ED
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__bank___75C27486
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__scale__75E27017
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__rule___763775D2
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__acct___766C7FFC
GO
Alter table hg_consec_day_rule_detail Drop Constraint DF__hg_consec__ot_pr__76818E95
GO
Alter table pr_pay_type_group Drop Constraint DF__pr_pay_ty__updat__76A18A26
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__limit__76B698BF
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_va__76D69450
GO
Alter table su_location Drop Constraint DF__su_locati__is_hi__76EBA2E9
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__is_ac__772B9A0B
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__bank___7760A435
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__seque__77AABCF8
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_ho__77CAB889
GO
Alter table cf_fee_type_group Drop Constraint DF__cf_fee_ty__Delet__7814D14C
GO
Alter table sick_time_accrual_rule Drop Constraint DF__sick_time__delet__781FBE44
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__limit__7854C86E
GO
Alter table cl_client Drop Constraint DF__cl_client__clien__787EE5A0
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__zz_ce__789EE131
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_mi__78BEDCC2
GO
Alter table cf_fee_type_group Drop Constraint DF__cf_fee_ty__updat__7908F585
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__Delet__7948ECA7
GO
Alter table cl_client Drop Constraint DF__cl_client__am_de__797309D9
GO
Alter table pr_pay_type_group_desc Drop Constraint DF__pr_pay_ty__Delet__797DF6D1
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__Delet__7993056A
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_ex__79B300FB
GO
Alter table hg_scale_rate Drop Constraint DF__hg_scale___hourl__7A1D154F
GO
Alter table ps_payment Drop Constraint DF__ps_paymen__updat__7A3D10E0
GO
Alter table cl_client Drop Constraint DF__cl_client__user___7A672E12
GO
Alter table pr_pay_type_group_desc Drop Constraint DF__pr_pay_ty__updat__7A721B0A
GO
Alter table eo_eor_employee_payment Drop Constraint DF__eo_eor_em__updat__7A8729A3
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_ta__7AA72534
GO
Alter table hg_scale_rate Drop Constraint DF__hg_scale___scale__7B113988
GO
Alter table cl_client Drop Constraint DF__cl_client__time___7B5B524B
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_co__7B9B496D
GO
Alter table cf_fee_type_group_desc Drop Constraint DF__cf_fee_ty__Delet__7BE56230
GO
Alter table hg_scale_rate Drop Constraint DF__hg_scale___scale__7C055DC1
GO
Alter table cl_client Drop Constraint DF_cl_client_has_outstanding_balance
GO
Alter table cl_client Drop Constraint DF__cl_client__produ__7C4F7684
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_fr__7C8F6DA6
GO
Alter table cf_fee_type_group_desc Drop Constraint DF__cf_fee_ty__updat__7CD98669
GO
Alter table cl_client Drop Constraint DF__cl_client__incl___7D439ABD
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_co__7D8391DF
GO
Alter table cl_project_payfreq_override Drop Constraint DF__cl_projec__delet__7D98A078
GO
Alter table cl_client Drop Constraint DF__cl_client__calc___7E37BEF6
GO
Alter table eo_eor_employee_w4_fed Drop Constraint DF__eo_eor_em__num_a__7E57BA87
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__is_fe__7E77B618
GO
Alter table rp_category Drop Constraint DF__rp_catego__displ__7F01C5FD
GO
Alter table cl_client Drop Constraint DF__cl_client__calc___7F2BE32F
GO
Alter table pr_tax_type Drop Constraint DF__pr_tax_ty__is_em__7F36D027
GO
Alter table eo_eor_employee_w4_fed Drop Constraint DF__eo_eor_em__addit__7F4BDEC0
GO
Alter table pc_pay_card_gross Drop Constraint DF__pc_pay_ca__on_pr__7F6BDA51
GO
Alter table pa_batch_status Drop Constraint DF__pa_batch___Delet__7FA0E47B
GO
Alter table rp_category Drop Constraint DF__rp_catego__Delet__7FF5EA36
GO

--Primary Key Constraints

Alter table aa_bank Drop Constraint PK__aa_bank__DCE603C03A1AD3BF
GO
Alter table aa_bank_check_num Drop Constraint PK__aa_bank___8A17ACECD0FFB1F0
GO
Alter table aa_bank_check_num_audit Drop Constraint PK__aa_bank___05C7D28BF326848E
GO
Alter table aa_employee_type Drop Constraint PK__aa_emplo__47C3DA049891A91F
GO
Alter table aa_eor Drop Constraint PK__aa_eor__07C7825AD8014332
GO
Alter table aa_eor_invoice_num Drop Constraint PK__aa_eor_i__A81D1D84D998907F
GO
Alter table aa_eor_state_id Drop Constraint PK_aa_eor_state_id
GO
Alter table aa_eor_status Drop Constraint PK__aa_eor_s__88A8EBBEADA52247
GO
Alter table aa_eor_status_history Drop Constraint PK__aa_eor_s__CFB6BE18842893A4
GO
Alter table aa_eor_sui Drop Constraint PK__aa_eor_s__96E0D34505D6672F
GO
Alter table aa_sequence Drop Constraint PK__aa_seque__DDDFBCBEB7BC9116
GO
Alter table aa_signatory Drop Constraint PK__aa_signa__D70DA6433FED11D0
GO
Alter table as_day_type_code Drop Constraint PK__as_day_t__F9D9ECC0C4B5741E
GO
Alter table as_expense_assignment Drop Constraint PK__as_expen__F94310C0F6E2A8A0
GO
Alter table as_expense_definition Drop Constraint PK__as_expen__2114AC675ED1DB5B
GO
Alter table as_expense_scale_rate Drop Constraint PK__as_expen__A753A1B314A93F88
GO
Alter table as_other_pay_assignment Drop Constraint PK__as_other__03495E096554ACBF
GO
Alter table as_other_pay_definition Drop Constraint PK__as_other__03F44E5B4DBE8ABB
GO
Alter table as_other_pay_scale_rate Drop Constraint PK__as_other__4C50E57CFC2CA045
GO
Alter table ax_agent Drop Constraint PK__ax_agent__804FB71B078499C9
GO
Alter table ax_disk_format Drop Constraint PK__ax_disk___62A4BC00AEEDDCC4
GO
Alter table ax_office Drop Constraint PK__ax_offic__6BC7F7829405DC73
GO
Alter table ax_product_line Drop Constraint PK__ax_produ__F0DFFD50802D7B00
GO
Alter table ax_salesperson Drop Constraint PK__ax_sales__FF53E9B6927704B7
GO
Alter table ax_union_holiday Drop Constraint PK__ax_union__6B823DF597414F25
GO
Alter table ax_union_local Drop Constraint PK__ax_union__6A421C190A3EC88B
GO
Alter table ax_work_comp_def Drop Constraint PK__ax_work___3761DDF1D6CA00D2
GO
Alter table ax_work_comp_mapping Drop Constraint PK__ax_work___5918E8B4FA4DFDD5
GO
Alter table cc_acct_type Drop Constraint PK__cc_acct___B48F64FA9D7DBD36
GO
Alter table cc_benefit_group Drop Constraint PK__cc_benef__82A37015F6DD72B6
GO
Alter table cc_cat_type Drop Constraint PK__cc_cat_t__F795887ACC2661E5
GO
Alter table cc_cost_code Drop Constraint PK__cc_cost___145A89F43E5F9BBF
GO
Alter table cc_cost_group Drop Constraint PK__cc_cost___7DDEE8088BDEEB36
GO
Alter table cc_cost_group_detail Drop Constraint PK__cc_cost___C2B379D3ABF095CD
GO
Alter table cc_cost_group_overhead Drop Constraint PK__cc_cost___C3D71A74F9046791
GO
Alter table cc_overhead_type Drop Constraint PK__cc_overh__234E5F52CB531ADE
GO
Alter table cf_fee_class Drop Constraint PK__cf_fee_c__60BD4D72599F3AB3
GO
Alter table cf_fee_gl Drop Constraint PK__cf_fee_g__E412B9E1C6D5E379
GO
Alter table cf_fee_type Drop Constraint PK__cf_fee_t__3990EDE1C3D1E82B
GO
Alter table cf_fee_type_group Drop Constraint PK__cf_fee_t__0A16C814FC9B2621
GO
Alter table cf_fee_type_group_desc Drop Constraint PK__cf_fee_t__BC65338D5C1FAC92
GO
Alter table cf_fee_wcomp Drop Constraint PK__cf_fee_w__95BCA35FBC1B5AFF
GO
Alter table cf_wc_code Drop Constraint PK__cf_wc_co__90CA7A6746AEDB6B
GO
Alter table cf_wc_group Drop Constraint PK__cf_wc_gr__873A410ECD93F2E1
GO
Alter table cf_wc_state Drop Constraint PK__cf_wc_st__CA47508CDD30F765
GO
Alter table cl_client Drop Constraint PK__cl_clien__A6A610D468018BA8
GO
Alter table cl_client_benefit_grp Drop Constraint PK__cl_clien__6F246B99B5F40AB6
GO
Alter table cl_client_billing_contact Drop Constraint PK__cl_clien__0745B8A0C912F146
GO
Alter table cl_client_billing_pool Drop Constraint PK__cl_clien__E368E30B126259FD
GO
Alter table cl_client_contract Drop Constraint PK__cl_clien__8E2936B72B52EA42
GO
Alter table cl_client_coordinators Drop Constraint PK__cl_clien__0622227B493B9BDB
GO
Alter table cl_client_costcode_mapping Drop Constraint PK__cl_clien__6B52D608CD396939
GO
Alter table cl_client_fee Drop Constraint PK__cl_clien__ECEE5963343056B0
GO
Alter table cl_client_fee_loc Drop Constraint PK__cl_clien__ACCBE544A72C56A2
GO
Alter table cl_client_ot_prem_mult Drop Constraint PK__cl_clien__09231EBC97EFDED3
GO
Alter table cl_client_prod_job_num Drop Constraint PK__cl_clien__C1B8E1100A099AA3
GO
Alter table cl_client_salesperson Drop Constraint PK__cl_clien__9F29552512C31B3B
GO
Alter table cl_client_sui Drop Constraint PK__cl_clien__318140466493A378
GO
Alter table cl_client_venue_load_date Drop Constraint PK__cl_clien__E50C948235D47D6B
GO
Alter table cl_project Drop Constraint PK__cl_proje__8FCE7AD823AD7F80
GO
Alter table cl_project_batch_fee Drop Constraint PK__cl_proje__91A15CEA5DC8286D
GO
Alter table cl_project_benefit_grp Drop Constraint PK__cl_proje__AE9A6FE43E40B8BF
GO
Alter table cl_project_contract Drop Constraint PK__cl_proje__EE860BD256B800F3
GO
Alter table cl_project_location Drop Constraint PK__cl_proje__D843D9B0E3165E6D
GO
Alter table cl_project_payfreq_override Drop Constraint PK__cl_proje__D31F042A991F41B7
GO
Alter table cl_project_show Drop Constraint PK__cl_proje__3213E83FF816FCE4
GO
Alter table em_employee Drop Constraint PK__em_emplo__227F26A564D5E335
GO
Alter table em_occupation Drop Constraint PK__em_occup__50C2581F0F7E190E
GO
Alter table em_project_employee Drop Constraint PK__em_proje__8432E61AB4072483
GO
Alter table em_project_employee_expense Drop Constraint PK__em_proje__875A98036197638C
GO
Alter table eo_eor_employee Drop Constraint PK__eo_eor_e__BD439DA463A5E012
GO
Alter table eo_eor_employee_address Drop Constraint PK__eo_eor_e__E4D22256081ABD44
GO
Alter table eo_eor_employee_client_rehire Drop Constraint PK__eo_eor_e__DD92748DC1C0E4D3
GO
Alter table eo_eor_employee_deduction Drop Constraint PK__eo_eor_e__1A6A012ED61E58A5
GO
Alter table eo_eor_employee_garnishment Drop Constraint PK__eo_eor_e__4D5D129A7C986E13
GO
Alter table eo_eor_employee_garnishment_credit Drop Constraint PK__eo_eor_e__C0053FA6AED80239
GO
Alter table eo_eor_employee_i9 Drop Constraint PK__eo_eor_e__3056B7756BDC6E4A
GO
Alter table eo_eor_employee_minor_trust_fund Drop Constraint PK__eo_eor_e__B0800472A9AE9DD4
GO
Alter table eo_eor_employee_minor_trust_fund_credit Drop Constraint PK__eo_eor_e__D654E734685ED71F
GO
Alter table eo_eor_employee_payment Drop Constraint PK__eo_eor_e__A8657B2701B22278
GO
Alter table eo_eor_employee_w4_fed Drop Constraint PK__eo_eor_e__212FA31962579B73
GO
Alter table eo_eor_employee_w4_state Drop Constraint PK__eo_eor_e__2BF03245C52D399D
GO
Alter table eo_eor_loan_out_corp Drop Constraint PK__eo_eor_l__56D69EC5E1A6AD0C
GO
Alter table eo_eor_loan_out_corp_state Drop Constraint PK__eo_eor_l__7F28DDEECCCEB3DD
GO
Alter table fr_fringe_line Drop Constraint PK__fr_fring__B6D7905E1A3CEB5B
GO
Alter table fr_fringe_line_detail Drop Constraint PK__fr_fring__4DFDB42D15DD222E
GO
Alter table fr_fringe_mapping Drop Constraint PK__fr_fring__A76F7060BC5F4A03
GO
Alter table fr_fringe_rule Drop Constraint PK__fr_fring__8DDF39CD47163FF7
GO
Alter table fr_fringe_rule_assignment Drop Constraint PK__fr_fring__F13991151821B6FE
GO
Alter table fr_fringe_type Drop Constraint PK__fr_fring__802D38CBC8D1DCA5
GO
Alter table hg_change_of_day_rule Drop Constraint PK__hg_chang__4DBB3134CA6E7A36
GO
Alter table hg_change_of_day_rule_assignment Drop Constraint PK__hg_chang__0237D6C2C1B2D9F6
GO
Alter table hg_change_of_day_rule_detail Drop Constraint PK__hg_chang__0B7395EA8D423166
GO
Alter table hg_consec_day_pay_band Drop Constraint PK__hg_conse__FBFB219AC3099ED5
GO
Alter table hg_consec_day_pay_band_detail Drop Constraint PK__hg_conse__EF12ADAFBF446A97
GO
Alter table hg_consec_day_rule Drop Constraint PK__hg_conse__1225B5E8BF9C96A6
GO
Alter table hg_consec_day_rule_assignment Drop Constraint PK__hg_conse__F59539E399D87F4A
GO
Alter table hg_consec_day_rule_detail Drop Constraint PK__hg_conse__0AA19E16A919DBDC
GO
Alter table hg_contract Drop Constraint PK__hg_contr__9145BAA37C6415F5
GO
Alter table hg_contract_hire_location Drop Constraint PK__hg_contr__36E16E468E686803
GO
Alter table hg_contract_work_location Drop Constraint PK__hg_contr__B0252F5FBFFDC3AD
GO
Alter table hg_meal_penalty Drop Constraint PK__hg_meal___4873CB8583789B61
GO
Alter table hg_meal_penalty_assignment Drop Constraint PK__hg_meal___3D4396105713858C
GO
Alter table hg_meal_penalty_detail Drop Constraint PK__hg_meal___9D84EDFE835ECF01
GO
Alter table hg_meal_penalty_meal Drop Constraint PK__hg_meal___FBB2FAF3C9D77DBA
GO
Alter table hg_min_call_assignment Drop Constraint PK__hg_min_c__91F925E14E157274
GO
Alter table hg_night_premium Drop Constraint PK__hg_night__16FB59AD0ED71BC3
GO
Alter table hg_night_premium_assignment Drop Constraint PK__hg_night__77647A81C673737E
GO
Alter table hg_night_premium_detail Drop Constraint PK__hg_night__462BF35A326651AC
GO
Alter table hg_prod_fee_assignment Drop Constraint PK__hg_prod___15E3C01D238642F9
GO
Alter table hg_rest_violation_rule Drop Constraint PK__hg_rest___9014BDB8501E12A0
GO
Alter table hg_rest_violation_rule_assignment Drop Constraint PK__hg_rest___65EE6CEDCABF0A34
GO
Alter table hg_rest_violation_rule_detail Drop Constraint PK__hg_rest___95F18CEFC226EC89
GO
Alter table hg_rule Drop Constraint PK__hg_rule__C74C0706C357833E
GO
Alter table hg_rule_assignment Drop Constraint PK__hg_rule___F1F7B742B31F3FB2
GO
Alter table hg_rule_detail Drop Constraint PK__hg_rule___385944439383C047
GO
Alter table hg_rule_header Drop Constraint PK__hg_rule___73DF9FE6129B72D3
GO
Alter table hg_rule_long_day Drop Constraint PK__hg_rule___0F5460BBF3E7CBA9
GO
Alter table hg_rule_long_day_detail Drop Constraint PK__hg_rule___41A742707797C66A
GO
Alter table hg_scale_rate Drop Constraint PK__hg_scale__B27891C170B5DF76
GO
Alter table hg_schedule Drop Constraint PK__hg_sched__5717CA94C9826992
GO
Alter table hg_schedule_occupation Drop Constraint PK__hg_sched__6750220A8CD30742
GO
Alter table hg_state_min_wage Drop Constraint PK__hg_state__34929C4B5ACC8739
GO
Alter table hg_union_contract Drop Constraint PK__hg_union__2332E839B3306E7B
GO
Alter table hg_union_contract_benefit_group Drop Constraint PK__hg_union__E847F7F2E4E167F7
GO
Alter table hg_union_contract_deduction Drop Constraint PK__hg_union__162CB33C125A2A9E
GO
Alter table los_cul_location_tbl Drop Constraint PK__los_cul___771831EAAAB7A430
GO
Alter table mpiphp_qualifying_period Drop Constraint PK__mpiphp_q__584BE096430C3916
GO
Alter table pa_batch Drop Constraint PK__pa_batch__432BBA048707D60B
GO
Alter table pa_batch_am_tran Drop Constraint PK__pa_batch__0C03FF52A6B70312
GO
Alter table pa_batch_billing Drop Constraint PK__pa_batch__71DB3FB0B68F32D9
GO
Alter table pa_batch_deduction Drop Constraint PK__pa_batch__820305F8F6E98348
GO
Alter table pa_batch_defaults Drop Constraint PK__pa_batch__9A268B55C34348A3
GO
Alter table pa_batch_expense_costcode_mapping Drop Constraint PK__pa_batch__B7E530B127B42372
GO
Alter table pa_batch_fee Drop Constraint PK__pa_batch__98491BFA1BD986B0
GO
Alter table pa_batch_gross_costcode_mapping Drop Constraint PK__pa_batch__CB165D3400D6499F
GO
Alter table pa_batch_other_pay_costcode_mapping Drop Constraint PK__pa_batch__E692BEE3E7A6BDA0
GO
Alter table pa_batch_status Drop Constraint PK__pa_batch__8C868467C25EA292
GO
Alter table pa_preInv_batch Drop Constraint PK__pa_preIn__5CE94BF90481C3DE
GO
Alter table pc_pay_card Drop Constraint PK__pc_pay_c__DC7D8A91A857FB94
GO
Alter table pc_pay_card_gross Drop Constraint PK__pc_pay_c__A353FF54D2512777
GO
Alter table pr_deduction_class Drop Constraint PK__pr_deduc__6A0D80950AB6AD6D
GO
Alter table pr_deduction_limit Drop Constraint PK__pr_deduc__7D33EB2EC57A8417
GO
Alter table pr_deduction_type Drop Constraint PK__pr_deduc__17054846435B8EBA
GO
Alter table pr_deduction_type_group Drop Constraint PK__pr_deduc__EDBD10F0367B27C9
GO
Alter table pr_deduction_type_group_desc Drop Constraint PK__pr_deduc__D395137D147EE11F
GO
Alter table pr_futa_credit_reduction Drop Constraint PK__pr_futa___EC4505866D6F3802
GO
Alter table pr_futa_credit_reduction_billing Drop Constraint PK__pr_futa___945D6787C6B7E5CF
GO
Alter table pr_garnishment_type Drop Constraint PK__pr_garni__C31A1C715BC24942
GO
Alter table pr_gl_acct Drop Constraint PK__pr_gl_ac__C079DDAAF52EA587
GO
Alter table pr_invoice Drop Constraint PK__pr_invoi__D3631FCEE197E143
GO
Alter table pr_invoice_group Drop Constraint PK__pr_invoi__43D784A24D7833A0
GO
Alter table pr_invoice_group_status Drop Constraint PK__pr_invoi__45BC868BBB5B454F
GO
Alter table pr_invoice_messages Drop Constraint PK__pr_invoi__212587FB3EE79218
GO
Alter table pr_invoice_sheet Drop Constraint PK__pr_invoi__79702B159D732535
GO
Alter table pr_pay_type Drop Constraint PK__pr_pay_t__29A8B47C14A91692
GO
Alter table pr_pay_type_fee_class Drop Constraint PK__pr_pay_t__A82A8E7658B376E6
GO
Alter table pr_pay_type_group Drop Constraint PK__pr_pay_t__01E59C7073061C7D
GO
Alter table pr_pay_type_group_desc Drop Constraint PK__pr_pay_t__7A2ED8713136BE48
GO
Alter table Pr_Tax_Limits Drop Constraint PK__Pr_Tax_L__1A51AC5132947039
GO
Alter table pr_tax_non_symmetry Drop Constraint PK__pr_tax_n__27895A72137B00FB
GO
Alter table pr_tax_non_symmetry_client Drop Constraint PK__pr_tax_n__A2F81C034376EB56
GO
Alter table pr_tax_non_symmetry_location Drop Constraint PK__pr_tax_n__F9B90162975FA9AD
GO
Alter table pr_tax_payment Drop Constraint PK__pr_tax_p__7F4AFC4E47691059
GO
Alter table pr_tax_states Drop Constraint PK_pr_tax_states
GO
Alter table pr_tax_states_non_res_cert Drop Constraint PK__pr_tax_s__4AED1C92DA622921
GO
Alter table pr_tax_type Drop Constraint PK__pr_tax_t__BDEE852CC2920CBA
GO
Alter table pr_tax_type_group Drop Constraint PK__pr_tax_t__11731159DAF91B73
GO
Alter table pr_tax_type_group_desc Drop Constraint PK__pr_tax_t__34C154F7F9ADD35C
GO
Alter table pr_tax_type_rate Drop Constraint PK__pr_tax_t__AE822FA963BA3F68
GO
Alter table pr_vendor Drop Constraint PK__pr_vendo__06C4D8054FC4EB4C
GO
Alter table ps_deduction Drop Constraint PK__ps_deduc__FF6E46A74AEC618C
GO
Alter table ps_eor_tax Drop Constraint PK__ps_eor_t__2C2B396E7F27510E
GO
Alter table ps_garnishment Drop Constraint PK__ps_garni__0EB0867941A7A26F
GO
Alter table ps_gtn_messages Drop Constraint PK__ps_gtn_m__5BFC190E86ADF9E7
GO
Alter table ps_pay_sheet Drop Constraint PK__ps_pay_s__E7C77B3DE87A8671
GO
Alter table ps_payment Drop Constraint PK__ps_payme__68562FF40A39919A
GO
Alter table rp_acaquery Drop Constraint PK__rp_acaqu__46072F5BA946757E
GO
Alter table rp_category Drop Constraint PK__rp_categ__79D361B63AD18B7B
GO
Alter table rp_param Drop Constraint PK__rp_param__9E459592A33F6F05
GO
Alter table rp_print_audit Drop Constraint PK__rp_print__A1B301D26315EC0F
GO
Alter table rp_report Drop Constraint PK__rp_repor__8E858FE8E23612F0
GO
Alter table rp_report_audit Drop Constraint PK__rp_repor__B2392D9AF332CA7D
GO
Alter table rp_report_audit_error Drop Constraint PK__rp_repor__1329B8DCAE67C27D
GO
Alter table rp_report_category Drop Constraint PK__rp_repor__A1B5D11013E47F37
GO
Alter table rp_report_column Drop Constraint PK__rp_repor__6E0D9AB08372DEC6
GO
Alter table rp_report_group Drop Constraint PK__rp_repor__A9C382A090DBD390
GO
Alter table rp_report_group_detail Drop Constraint PK__rp_repor__5A1318D6BBEECDCD
GO
Alter table rp_report_group_detail_project Drop Constraint PK__rp_repor__05EBCBF72A8F7949
GO
Alter table rp_report_param Drop Constraint PK__rp_repor__7144D41D89B249A5
GO
Alter table rp_report_securable Drop Constraint PK__rp_repor__6BD22C5F479C6577
GO
Alter table sick_time_accrual_caps_weekly_data Drop Constraint PK__sick_tim__36C0DCC523B736DC
GO
Alter table sick_time_accrual_processed_data Drop Constraint PK__sick_tim__EE56234F36C0943B
GO
Alter table sick_time_accrual_processed_history_data Drop Constraint PK__sick_tim__71EBB79497A2ADAD
GO
Alter table sick_time_accrual_rule Drop Constraint PK__sick_tim__E92A92962E723329
GO
Alter table sick_time_city_zip_code_mapping Drop Constraint PK__sick_tim__3213E83F4142C123
GO
Alter table su_change_request Drop Constraint PK__su_chang__DCBDF69F681FF9FD
GO
Alter table su_change_request_history Drop Constraint PK__su_chang__EAA569FE95716F5B
GO
Alter table su_gross_mapping Drop Constraint PK__su_gross__DE977DC8EF18CC21
GO
Alter table su_gross_mapping_one_day Drop Constraint PK__su_gross__814E2796BF924112
GO
Alter table su_holiday_date Drop Constraint PK__su_holid__6130B2C39C0EDA2E
GO
Alter table su_holiday_def Drop Constraint PK__su_holid__DEF50C2F79960B03
GO
Alter table su_location Drop Constraint PK__su_locat__76F46EFC551B68D4
GO
Alter table su_lookup Drop Constraint PK__su_looku__400113C0EA176E13
GO
Alter table su_minor_trust Drop Constraint PK__su_minor__765ECCAE5208ECC1
GO
Alter table su_tax_rate Drop Constraint PK__su_tax_r__CD6C60E18E89BD5F
GO
Alter table su_text Drop Constraint PK__su_text__BCD95D33294C26D4
GO
Alter table su_tracking_key_set Drop Constraint PK__su_track__A5D3F94B19FE5294
GO
Alter table su_union_jurisdiction Drop Constraint PK__su_union__E797251FD43FFC6D
GO
Alter table su_versions Drop Constraint PK__su_versi__271EDFFA88AE3262
GO
Alter table su_work_status Drop Constraint PK__su_work___0823DA002137BA3F
GO
Alter table su_work_zone Drop Constraint PK__su_work___08109EE4D021DD4A
GO
Alter table Symmetry_Tax_Ids Drop Constraint PK__Symmetry__A3FA8AE7A212EAD6
GO
Alter table sys_htg_day_type Drop Constraint PK__sys_htg___55552EC056B86F8B
GO
Alter table sys_iso_country Drop Constraint PK__sys_iso___BCBC547F9CE2CFF3
GO
Alter table sys_printer Drop Constraint PK__sys_prin__312BD570094D290C
GO
Alter table sys_security_question Drop Constraint PK__sys_secu__16F7AD77EF27767A
GO
Alter table sys_security_role Drop Constraint PK__sys_secu__8B012E6D79D13C02
GO
Alter table sys_security_role_securable Drop Constraint PK__sys_secu__77640EF73D62F3AD
GO
Alter table sys_security_securable Drop Constraint PK__sys_secu__4592C1E35FDE1FBF
GO
Alter table sys_security_user Drop Constraint PK__sys_secu__E7D1A6CE85B11491
GO
Alter table sys_security_user_history Drop Constraint PK_sys_security_user_history
GO
Alter table sys_security_user_role Drop Constraint PK__sys_secu__A3A6974A33730E90
GO
Alter table sys_system_status Drop Constraint PK__sys_syst__A02C0C891497AD12
GO
Alter table sys_user_preference Drop Constraint PK__sys_user__E7D1A6CEBDE5E310
GO
Alter table tc_expense Drop Constraint PK__tc_expen__920F69CB1E64E8CD
GO
Alter table tc_fringe Drop Constraint PK__tc_fring__4EAE169DF8DA316E
GO
Alter table tc_other_pay Drop Constraint PK__tc_other__B0C603164FE7A809
GO
Alter table tc_tax Drop Constraint PK__tc_tax__EC24E378DBDCA21C
GO
Alter table tc_timecard_billing Drop Constraint PK__tc_timec__0DA8B6728E0B4BFD
GO
Alter table tc_timecard_day Drop Constraint PK__tc_timec__4F7B3817B94DC339
GO
Alter table tc_timecard_day_row Drop Constraint PK__tc_timec__980C4ECFED5E068A
GO
Alter table tc_timecard_day_split Drop Constraint PK__tc_timec__605D136C03B7F882
GO
Alter table tc_timecard_deduction Drop Constraint PK__tc_timec__91D8E924A2011223
GO
Alter table Tc_Timecard_Deduction_Alloc Drop Constraint PK_Timecard_Deduction_Alloc_Id
GO
Alter table Tc_Timecard_Expense_Alloc Drop Constraint PK_Timecard_Expense_Alloc_Id
GO
Alter table tc_timecard_gross Drop Constraint PK__tc_timec__8D23577393F9D59F
GO
Alter table Tc_Timecard_Gross_Alloc Drop Constraint PK__Tc_Timecard_Gross_Alloc
GO
Alter table tc_timecard_header Drop Constraint PK__tc_timec__4D98CFFDAAB19B52
GO
Alter table tc_timecard_msgs Drop Constraint PK__tc_timec__A10EF59E01A60119
GO
Alter table tc_timecard_punch Drop Constraint PK__tc_timec__370456E42D40BCDF
GO