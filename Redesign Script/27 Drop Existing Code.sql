--Views

Drop view vw_gross_pay
GO
Drop view vw_lookup
GO
Drop view vw_project
GO
Drop view vwCostGroupFringeDetails
GO
Drop view vwDoNotTransferTheseGroupsToAccounting
GO
Drop view vwIF_GetOccupationList
GO
Drop view vwtb_InvoiceListAggregateConcatenated
GO
Drop view vwtb_InvoiceWorkDetail
GO
Drop view vw_employee_address_lookup
GO
Drop view vw_wccode
GO
Drop view vwIF_BarryFialkTiers
GO
Drop view vwIF_BarryFialkContractTypes
GO
Drop view vw_clientparent
GO
Drop view vw_hiredate
GO
Drop view vw_acareport
GO
Drop view timecard_pivot
GO
Drop view vw_aicpclients
GO
Drop view vw_espn
GO
Drop view vw_fringe_rule
GO
Drop view vw_garnishments
GO

--Procedures

DROP Procedure rp_invoice_details_by_show_ids
GO
Drop Procedure usp_gtn_get_state_withholding_certificate_by_state_list
GO
Drop Procedure rp_register_to_am2
GO
Drop Procedure rp_cost_code_export_need_staff
GO
Drop Procedure usp_gtn_get_state_withholding_certificate_list
GO
Drop Procedure rp_revenue
GO
Drop Procedure rp_cost_code_export_need_staff1_sum
GO
Drop Procedure usp_gtn_get_sum_401k_deduction_ytd_list
GO
Drop Procedure rp_revenue_parent_param
GO
Drop Procedure rp_cost_code_export_need37
GO
Drop Procedure usp_gtn_get_sum_401k_deduction_ytd_list_v2
GO
Drop Procedure rp_sagpphp
GO
Drop Procedure rp_cost_code_export_peachtree
GO
Drop Procedure usp_gtn_get_sum_deduction_current_period_list
GO
Drop Procedure rp_sagpphp_contribution
GO
Drop Procedure rp_cost_code_export_psl
GO
Drop Procedure usp_gtn_get_sum_deduction_current_period_list_v2
GO
Drop Procedure rp_sagpphp_file_summary
GO
Drop Procedure rp_cost_code_export_psl3
GO
Drop Procedure usp_gtn_get_sum_deduction_ltd_list
GO
Drop Procedure rp_sales_commission
GO
Drop Procedure rp_cost_code_export_psl7
GO
Drop Procedure usp_gtn_get_sum_deduction_ltd_list_v2
GO
Drop Procedure rp_scale_wage_union
GO
Drop Procedure rp_cost_code_export_pt1
GO
Drop Procedure usp_gtn_get_sum_deduction_mtd_list
GO
Drop Procedure rp_sick_time_accrual_data
GO
Drop Procedure rp_cost_code_export_qbtab
GO
Drop Procedure usp_gtn_get_sum_deduction_mtd_list_v2
GO
Drop Procedure rp_simple_check_register
GO
Drop Procedure rp_cost_code_export_quickbooks
GO
Drop Procedure rp_cost_code1
GO
Drop Procedure usp_gtn_get_sum_deduction_ytd_list
GO
Drop Procedure rp_simple_check_register_BMP
GO
Drop Procedure rp_cost_code_export_quickbooks2
GO
Drop Procedure usp_gtn_get_sum_deduction_ytd_list_v2
GO
Drop Procedure rp_simple_check_register_tmp
GO
Drop Procedure rp_cost_code_export_quickbooks3
GO
Drop Procedure rp_cost_code_excel
GO
Drop Procedure usp_gtn_get_sum_garnishment_current_period_list
GO
Drop Procedure rp_state_tax_deposit
GO
Drop Procedure rp_cost_code_export_quickbooks4
GO
Drop Procedure usp_gtn_get_sum_garnishment_current_period_list_v2
GO
Drop Procedure rp_state_tax_deposit_temp
GO
Drop Procedure rp_cost_code_export_quickbooks5
GO
Drop Procedure rp_fringe_recap_timecard
GO
Drop Procedure usp_gtn_get_sum_garnishment_current_period_list_v3
GO
Drop Procedure rp_stt_batch_billings
GO
Drop Procedure usp_gtn_get_sum_garnishment_disposable_income_list
GO
Drop Procedure rp_stt_batch_billings_v2
GO
Drop Procedure rp_cost_code_export_telesis
GO
Drop Procedure usp_gtn_get_sum_garnishment_ltd_list
GO
Drop Procedure rp_stt_batch_billings_v4
GO
Drop Procedure rp_cost_code_export_ultrawin
GO
Drop Procedure usp_gtn_get_sum_garnishment_ltd_list_v2
GO
Drop Procedure rp_stt_billings
GO
Drop Procedure rp_cost_code_fringe
GO
Drop Procedure usp_gtn_get_sum_garnishment_taken_since_668d_list
GO
Drop Procedure rp_cost_code_fringe_1
GO
Drop Procedure usp_gtn_get_sum_minor_trust_fund_ltd_list
GO
Drop Procedure rp_stt_billings_v4
GO
Drop Procedure rp_cost_code_fringe_excel
GO
Drop Procedure usp_gtn_get_taxable_gross_list
GO
Drop Procedure rp_stt_cost_code_export
GO
Drop Procedure rp_cost_code_fringe_labor
GO
Drop Procedure rp_payroll_check_register_to_am_tmp
GO
Drop Procedure usp_gtn_update_invoice_group_errors
GO
Drop Procedure rp_stt_cost_code_export_v4
GO
Drop Procedure rp_cost_code_fringes
GO
Drop Procedure usp_gtn_update_pay_sheet_ids
GO
Drop Procedure rp_stt_cost_codes
GO
Drop Procedure rp_cost_code_frng_V2
GO
Drop Procedure usp_gtn_update_paycards_by_invoice_group
GO
Drop Procedure rp_stt_deductions
GO
Drop Procedure rp_cost_code_summary
GO
Drop Procedure usp_gtn_update_paydate_for_check_print
GO
Drop Procedure rp_stt_deductions_class_v2
GO
Drop Procedure rp_cost_code_temp
GO
Drop Procedure usp_gtn_update_paydate_for_check_print_v2
GO
Drop Procedure rp_stt_deductions_v2
GO
Drop Procedure rp_consecutive_day_grouping
GO
Drop Procedure usp_gtn_update_tax_ids_by_invg
GO
Drop Procedure rp_stt_deductions_v4
GO
Drop Procedure rp_create_cost_code_report_temporary_tables
GO
Drop Procedure usp_hrc_delete_unused_timecard_days
GO
Drop Procedure rp_stt_earnings
GO
Drop Procedure rp_mpiphp_validation_report
GO
Drop Procedure rp_custemp
GO
Drop Procedure usp_hrc_update_rows
GO
Drop Procedure rp_customer_revenue
GO
Drop Procedure usp_htg_delete_1_time_deductions
GO
Drop Procedure rp_stt_earnings_v4
GO
Drop Procedure rp_customer_revenue_parent_param
GO
Drop Procedure usp_htg_get_all_deduction_list_by_batch
GO
Drop Procedure rp_stt_fringes
GO
Drop Procedure rp_custperf
GO
Drop Procedure usp_htg_get_all_deduction_list_by_timecard
GO
Drop Procedure rp_stt_fringes_CC
GO
Drop Procedure rp_deduction_liability
GO
Drop Procedure usp_htg_get_batch_defaults_for_venue_list
GO
Drop Procedure rp_stt_fringes_v2
GO
Drop Procedure rp_deduction_transactions
GO
Drop Procedure usp_htg_get_batch_defaults_list
GO
Drop Procedure rp_stt_fringes_v2_tmp
GO
Drop Procedure rp_deduction_transactions_BMP
GO
Drop Procedure usp_htg_get_contract_list
GO
Drop Procedure rp_stt_fringes_v3
GO
Drop Procedure rp_deduction_transactions_export
GO
Drop Procedure usp_htg_get_contract_with_hire_location_list
GO
Drop Procedure rp_stt_fringes_v4
GO
Drop Procedure rp_dektor
GO
Drop Procedure usp_htg_get_pay_card_details_list
GO
Drop Procedure rp_stt_garnishments
GO
Drop Procedure rp_dektor_powerbid
GO
Drop Procedure usp_htg_get_time_card_day_list
GO
Drop Procedure rp_stt_get_dates_list
GO
Drop Procedure rp_denver_occ
GO
Drop Procedure usp_htg_get_union_id_list
GO
Drop Procedure rp_stt_payments
GO
Drop Procedure rp_detail_earning_report
GO
Drop Procedure rp_mpiphp_tmp
GO
Drop Procedure usp_invoicing_list_v2
GO
Drop Procedure rp_stt_taxes
GO
Drop Procedure rp_dga_vacation
GO
Drop Procedure usp_IqDuplicatePaymentsList
GO
Drop Procedure rp_stt_taxes_v4
GO
Drop Procedure rp_empdetail
GO
Drop Procedure rp_stt_billings_v2
GO
Drop Procedure usp_IqEmployeeCheck
GO
Drop Procedure rp_tax_breakage_analysis
GO
Drop Procedure rp_employee_deductions
GO
Drop Procedure usp_IqEmployeeCheck_v2
GO
Drop Procedure rp_tax_deposit
GO
Drop Procedure rp_employee_earnings_tax_withholding
GO
Drop Procedure usp_IqEmployeeList
GO
Drop Procedure rp_tax_liabilities_to_am
GO
Drop Procedure rp_employee_generic
GO
Drop Procedure usp_IqEmployeeWorkedByStateList
GO
Drop Procedure rp_taxdeposit
GO
Drop Procedure rp_employee_listing
GO
Drop Procedure usp_IqEmpPayHistDeduction
GO
Drop Procedure rp_transaction_audit
GO
Drop Procedure rp_empyepay
GO
Drop Procedure usp_IqEmpPayHistDeductionGrid
GO
Drop Procedure rp_transaction_audit_fees
GO
Drop Procedure rp_expense
GO
Drop Procedure rp_cost_code_bmp
GO
Drop Procedure usp_IqEmpPayHistEFTDetail
GO
Drop Procedure rp_tt_fringes
GO
Drop Procedure rp_fed_tax_deposit
GO
Drop Procedure rp_cost_code
GO
Drop Procedure usp_IqEmpPayHistFedEmpContrib
GO
Drop Procedure rp_union
GO
Drop Procedure rp_fee_types
GO
Drop Procedure vi_interface_fix_zip_codes
GO
Drop Procedure usp_IqEmpPayHistFedTax
GO
Drop Procedure rp_union_report_dga
GO
Drop Procedure rp_fee_types_locations
GO
Drop Procedure usp_IqEmpPayHistHourWage
GO
Drop Procedure rp_vendor_and_deduction_to_am
GO
Drop Procedure rp_fringe_recap
GO
Drop Procedure usp_iqemppayhistlocal
GO
Drop Procedure rp_w2_tax_export2
GO
Drop Procedure rp_fringe_recap_aeg
GO
Drop Procedure rp_cost_code_export_cpas_bmp
GO
Drop Procedure usp_IqEmpPayHistState
GO
Drop Procedure rp_wagebrk
GO
Drop Procedure rp_fringe_recap_temp
GO
Drop Procedure usp_IqEmpPayHistW4Detail
GO
Drop Procedure rp_wagedailybrk
GO
Drop Procedure rp_FUTA_supplemental_wage
GO
Drop Procedure usp_IqTransactionList
GO
Drop Procedure rp_wc_codes
GO
Drop Procedure rp_garnishment_transactions
GO
Drop Procedure usp_IqTransactionTotalsList
GO
Drop Procedure rp_wc_groups
GO
Drop Procedure rp_generic_union
GO
Drop Procedure usp_new_project_defaults
GO
Drop Procedure rp_workmans_comp
GO
Drop Procedure rp_generic_union_V2
GO
Drop Procedure rp_cost_code_export_psyop
GO
Drop Procedure usp_oktoupdate_eor_tax_rate
GO
Drop Procedure rp_workmans_comp_common
GO
Drop Procedure rp_get_allowances_for_states
GO
Drop Procedure usp_pay_periods
GO
Drop Procedure rp_workmans_comp_state
GO
Drop Procedure rp_get_allowances_for_states_records
GO
Drop Procedure usp_pc_point_zero
GO
Drop Procedure tc_employee_fringe_to_pc_pay_card_gross_insert
GO
Drop Procedure rp_get_days_worked_for_ssn
GO
Drop Procedure usp_post_gtn_by_invg
GO
Drop Procedure test_sproc_1
GO
Drop Procedure rp_get_days_worked_for_ssn_st
GO
Drop Procedure usp_pr_tax_payments
GO
Drop Procedure test_sproc_2
GO
Drop Procedure rp_get_days_worked_for_ssn_st_temp
GO
Drop Procedure usp_pre_gtn_by_invg
GO
Drop Procedure testing_temp
GO
Drop Procedure rp_get_days_worked_from_dates_table
GO
Drop Procedure rp_stt_earnings_v2
GO
Drop Procedure usp_pre_gtn_by_invg_temp
GO
Drop Procedure usp_accept_batch
GO
Drop Procedure rp_get_days_worked_from_string
GO
Drop Procedure usp_pre_gtn_update_denormalized
GO
Drop Procedure usp_adjust_billing_list
GO
Drop Procedure rp_get_occ_code_from_description
GO
Drop Procedure usp_preinvoice_list_v2
GO
Drop Procedure rp_w2_tax_export_2_wide
GO
Drop Procedure usp_adjust_inv_group_negatives
GO
Drop Procedure rp_get_recent_projects
GO
Drop Procedure rp_401kaudit
GO
Drop Procedure usp_preprint_invoice_group
GO
Drop Procedure usp_adjust_pay_card_v6
GO
Drop Procedure rp_gl_posting
GO
Drop Procedure rp_401kloan_payment_aeg
GO
Drop Procedure usp_remap_tk1_val_fringe
GO
Drop Procedure rp_sick_time_accrual_data_excel
GO
Drop Procedure usp_adjust_wage_move_v6
GO
Drop Procedure rp_insurance_work_dates
GO
Drop Procedure rp_401ksummary
GO
Drop Procedure rp_payroll_check_register_to_am2a
GO
Drop Procedure usp_rpt_Test_CR_Linux
GO
Drop Procedure usp_accr_payout_batch
GO
Drop Procedure usp_batch_created
GO
Drop Procedure rp_invoice
GO
Drop Procedure rp_accounting_check_register
GO
Drop Procedure usp_send_to_am_housekeeping
GO
Drop Procedure usp_calc_billing_end
GO
Drop Procedure rp_invoice_BMP
GO
Drop Procedure usp_post_gtn_by_invg_tmp
GO
Drop Procedure rp_cost_code_export_telemax2
GO
Drop Procedure rp_accounting_check_register_bank
GO
Drop Procedure usp_send_to_am_undelete_recoup_deds
GO
Drop Procedure usp_combo_batch_list_open_batches_diff_proj
GO
Drop Procedure rp_invoice_detail_to_am
GO
Drop Procedure rp_accrual_reconciliation
GO
Drop Procedure rp_cost_code_export_quickbooks7
GO
Drop Procedure usp_split_billing_by_invg_v2
GO
Drop Procedure usp_consol_existing_invoice_group
GO
Drop Procedure rp_invoice_details
GO
Drop Procedure rp_aeg401k
GO
Drop Procedure usp_unconsol_invoice_group
GO
Drop Procedure usp_copy_assignments
GO
Drop Procedure rp_invoice_export
GO
Drop Procedure rp_aegempdedlim
GO
Drop Procedure usp_unfinalize_executive_invoice_group
GO
Drop Procedure usp_copy_batch
GO
Drop Procedure rp_invoice_fee_detail
GO
Drop Procedure rp_aegempqtrsum
GO
Drop Procedure usp_unfinalize_invoice_group
GO
Drop Procedure usp_copy_contract
GO
Drop Procedure rp_invoice_fee_summary
GO
Drop Procedure rp_aegempytdsum
GO
Drop Procedure usp_unsend_to_am_delete_recoup_deds
GO
Drop Procedure usp_copy_costcode
GO
Drop Procedure rp_invoice_fee_summary_BMP
GO
Drop Procedure rp_monthly_union_export_600
GO
Drop Procedure rp_aegtermemp
GO
Drop Procedure rp_new_bmp_empl_data
GO
Drop Procedure usp_unsend_to_am_housekeeping
GO
Drop Procedure usp_copy_locations
GO
Drop Procedure rp_invoice_ledger
GO
Drop Procedure rp_alpha_ded_reg_aeg
GO
Drop Procedure usp_update_show_id
GO
Drop Procedure usp_copy_report_group
GO
Drop Procedure rp_invoice_summary
GO
Drop Procedure rp_arcustomer_to_am
GO
Drop Procedure usp_update_symmetry_address_error_email
GO
Drop Procedure usp_copy_union
GO
Drop Procedure rp_invoice_summary_detail
GO
Drop Procedure rp_audit
GO
Drop Procedure usp_venue_cols_split_fringes
GO
Drop Procedure usp_delete_pay_card
GO
Drop Procedure rp_invoice_to_am
GO
Drop Procedure rp_batch_entry_audit
GO
Drop Procedure usp_venue_cols_to_split_day
GO
Drop Procedure usp_delete_temp_batch_timecardheader
GO
Drop Procedure rp_invoice_to_am2
GO
Drop Procedure usp_void_get_adjustment_list
GO
Drop Procedure usp_eor_employee_ssn_match
GO
Drop Procedure rp_invoice_to_am3a
GO
Drop Procedure rp_batch_entry_audit_features_BMP
GO
Drop Procedure usp_WA_II_Adjustment_for_AEGL47_Showbox
GO
Drop Procedure usp_eor_tax_get_net_and_recoup
GO
Drop Procedure rp_labor_distribution
GO
Drop Procedure rp_caps_batch_audit_venue
GO
Drop Procedure usp_xi_accountmate7_gross_interface
GO
Drop Procedure usp_etc_production_report
GO
Drop Procedure rp_lcdres
GO
Drop Procedure rp_caps_tc_batch
GO
Drop Procedure vi_interface_batch_header_backfill_other_ids
GO
Drop Procedure usp_finalize_invoice_group
GO
Drop Procedure rp_local_21_contribution
GO
Drop Procedure rp_caps_tc_batch_crew
GO
Drop Procedure vi_interface_employee_backfill_other_ids
GO
Drop Procedure usp_get_sick_time_data
GO
Drop Procedure rp_local_tax_deposit
GO
Drop Procedure rp_caps_tc_batch_sag
GO
Drop Procedure vi_interface_transfer_deduction
GO
Drop Procedure usp_get_symmetry_address_error_email_list
GO
Drop Procedure rp_micr_line
GO
Drop Procedure rp_caps_tc_batch_venue
GO
Drop Procedure vi_interface_transfer_deduction_to_tc_timecard_deduction
GO
Drop Procedure usp_get_timecard_punch_by_employee
GO
Drop Procedure rp_monthly_union
GO
Drop Procedure rp_caps_tc_detail_1
GO
Drop Procedure zz_find_unused_occs
GO
Drop Procedure usp_getClientDiskReport
GO
Drop Procedure rp_monthly_union_13
GO
Drop Procedure rp_caps_tc_detail_1_crew
GO
Drop Procedure usp_gtn_apply_check_numbers_to_ps
GO
Drop Procedure rp_monthly_union_164
GO
Drop Procedure rp_caps_tc_detail_1_sag
GO
Drop Procedure usp_gtn_check_payment_net
GO
Drop Procedure rp_monthly_union_21
GO
Drop Procedure rp_caps_tc_detail_1_venue
GO
Drop Procedure usp_gtn_delete_1_time_deductions
GO
Drop Procedure rp_monthly_union_47
GO
Drop Procedure rp_caps_tc_detail_2
GO
Drop Procedure usp_gtn_delete_tc_billing_by_invg
GO
Drop Procedure rp_monthly_union_720
GO
Drop Procedure rp_caps_tc_detail_2_crew
GO
Drop Procedure usp_gtn_employee_totals_for_period
GO
Drop Procedure rp_monthly_union_84
GO
Drop Procedure rp_caps_tc_detail_2_sag
GO
Drop Procedure usp_gtn_employee_totals_for_period_for_batch
GO
Drop Procedure rp_monthly_union_export
GO
Drop Procedure rp_caps_tc_detail_2_venue
GO
Drop Procedure usp_gtn_get_adjustment_list
GO
Drop Procedure rp_monthly_union_export_employee
GO
Drop Procedure rp_cartel
GO
Drop Procedure usp_gtn_get_all_deduction_list
GO
Drop Procedure rp_monthly_union_export_summary
GO
Drop Procedure rp_cartel_aggregate
GO
Drop Procedure usp_gtn_get_batch_level_fees_list
GO
Drop Procedure rp_mpiphp
GO
Drop Procedure rp_cartel_interface
GO
Drop Procedure usp_gtn_get_billing_employee_current_period_list
GO
Drop Procedure rp_newhire
GO
Drop Procedure rp_casting_audit
GO
Drop Procedure usp_gtn_get_billing_employee_mtd_list
GO
Drop Procedure rp_newhire_aeg
GO
Drop Procedure rp_check_register
GO
Drop Procedure usp_gtn_get_billing_employee_qtd_list
GO
Drop Procedure rp_newhire_export
GO
Drop Procedure rp_check_register_aeg
GO
Drop Procedure usp_gtn_get_billing_employee_ytd_for_adjustments_list
GO
Drop Procedure rp_nothing
GO
Drop Procedure rp_check_register_BMP
GO
Drop Procedure usp_gtn_get_billing_employee_ytd_list
GO
Drop Procedure rp_payroll_check_payment_register_to_am
GO
Drop Procedure rp_check_register_copy
GO
Drop Procedure usp_gtn_get_billing_fcr_state_rates
GO
Drop Procedure rp_payroll_check_register
GO
Drop Procedure rp_check_register_summary
GO
Drop Procedure usp_gtn_get_billing_fees_ytd_list
GO
Drop Procedure rp_payroll_check_register_to_am
GO
Drop Procedure rp_check_register_summary_BMP
GO
Drop Procedure usp_gtn_get_billing_sui_rate_list
GO
Drop Procedure rp_payroll_check_register_to_am2
GO
Drop Procedure rp_caps_tc_expense_alloc
GO
Drop Procedure rp_check_register_test
GO
Drop Procedure usp_gtn_get_client_payroll_weeks_list
GO
Drop Procedure rp_payroll_register_aeg
GO
Drop Procedure rp_caps_tc_detail_alloc
GO
Drop Procedure rp_checks_oc
GO
Drop Procedure usp_gtn_get_client_total_gross_list
GO
Drop Procedure rp_payroll_register_aeg_deductions
GO
Drop Procedure usp_get_eor_employee_mtd_local_tax_limit_list
GO
Drop Procedure rp_checks_voided
GO
Drop Procedure usp_gtn_get_compable_gross_list
GO
Drop Procedure rp_payroll_register_aeg_gross
GO
Drop Procedure rp_chkrosaeg
GO
Drop Procedure usp_gtn_get_deduction_list
GO
Drop Procedure rp_payroll_register_aeg_taxes
GO
Drop Procedure rp_client_batch_entry_audit
GO
Drop Procedure usp_gtn_get_employee_address_list
GO
Drop Procedure rp_payroll_register_to_am
GO
Drop Procedure rp_client_batch_entry_audit_features
GO
Drop Procedure usp_gtn_get_eor_employee_current_period_list
GO
Drop Procedure rp_payroll_summary
GO
Drop Procedure rp_commission_audit
GO
Drop Procedure usp_gtn_get_eor_employee_mtd_list
GO
Drop Procedure rp_pence_extras
GO
Drop Procedure usp_gtn_get_eor_employee_qtd_list
GO
Drop Procedure rp_pennsylvania_act_32_export
GO
Drop Procedure usp_GTN_GET_EOR_EMPLOYEE_YTD_FOR_ADJUSTMENTS_LIST
GO
Drop Procedure rp_phbp_aso_report
GO
Drop Procedure usp_update_tracking_keys
GO
Drop Procedure rp_cost_code_detail
GO
Drop Procedure usp_gtn_get_eor_employee_ytd_list
GO
Drop Procedure rp_print_pr_checks
GO
Drop Procedure usp_gtn_get_eor_sui_rate_list
GO
Drop Procedure rp_print_pr_checks_deductions
GO
Drop Procedure rp_cost_code_export
GO
Drop Procedure usp_gtn_get_federal_withholding_certificate_list_v2
GO
Drop Procedure rp_print_pr_checks_dlee
GO
Drop Procedure usp_gtn_get_feesable_fringe_list
GO
Drop Procedure rp_print_pr_checks_earnings
GO
Drop Procedure rp_cost_code_export_cpas2
GO
Drop Procedure usp_gtn_get_feesable_gross_non_flat_list
GO
Drop Procedure rp_print_pr_checks_earnings_BMP
GO
Drop Procedure rp_cost_code_export_crossroads
GO
Drop Procedure usp_gtn_get_feesable_tax_list
GO
Drop Procedure rp_print_pr_checks_earnings_features
GO
Drop Procedure rp_cost_code_export_datafaction
GO
Drop Procedure usp_gtn_get_feesable_wcomp_list
GO
Drop Procedure rp_production_tax_credit
GO
Drop Procedure rp_cost_code_export_datafaction1
GO
Drop Procedure usp_gtn_get_fringe_rule_list_v2
GO
Drop Procedure rp_production_tax_credit_STATE
GO
Drop Procedure rp_cost_code_export_datafaction2
GO
Drop Procedure usp_gtn_get_garnishment_credit_list
GO
Drop Procedure rp_prudential
GO
Drop Procedure rp_cost_code_export_datafaction4
GO
Drop Procedure usp_gtn_get_garnishment_list
GO
Drop Procedure rp_cost_code_export_quickbooks6
GO
Drop Procedure rp_qtd_tax_withholding
GO
Drop Procedure rp_cost_code_export_ep
GO
Drop Procedure usp_gtn_get_invoice_level_fees_list
GO
Drop Procedure rp_cost_code_export_cpas_bmp_test
GO
Drop Procedure rp_qtd_tx_withholding
GO
Drop Procedure rp_cost_code_export_lajit
GO
Drop Procedure usp_gtn_get_minor_trust_fund_credit_list
GO
Drop Procedure rp_recoup
GO
Drop Procedure rp_cost_code_export_lajit3
GO
Drop Procedure usp_gtn_get_minor_trust_fund_list
GO
Drop Procedure rp_register
GO
Drop Procedure rp_cost_code_export_lajit4
GO
Drop Procedure usp_gtn_get_negative_list
GO
Drop Procedure rp_register_detail
GO
Drop Procedure rp_cost_code_export_lajitf
GO
Drop Procedure usp_gtn_get_non_symmetry_billing_tax_list
GO
Drop Procedure rp_register_generic
GO
Drop Procedure rp_cost_code_export_lajitweekly
GO
Drop Procedure usp_gtn_get_non_symmetry_tax_list
GO
Drop Procedure rp_register_header
GO
Drop Procedure rp_cost_code_export_media
GO
Drop Procedure usp_gtn_get_ohio_jedd_list
GO
Drop Procedure rp_register_state_summary
GO
Drop Procedure rp_cost_code_export_media2
GO
Drop Procedure usp_gtn_get_original_pay_date_for_adjustment_list
GO
Drop Procedure rp_register_summary
GO
Drop Procedure rp_cost_code_export_media2_tmp
GO
Drop Procedure usp_gtn_get_payment_list
GO
Drop Procedure rp_register_to_am
GO
Drop Procedure rp_cost_code_export_need_job_sum
GO

--Functions
Drop function fn_routing_code_check_digit
GO
Drop function gb_aeg_wcstate
GO
Drop function gb_aeg_wcrate
GO
Drop function gb_aeg_wcbilledon
GO
Drop function gb_aeg_wcamount
GO
Drop function gb_aeg_suistate
GO
Drop function gb_aeg_suiamount
GO
Drop function gb_aeg_sdistate
GO
Drop function gb_aeg_sdiamount
GO
Drop function gb_aeg_otherstateamt
GO
Drop function gb_aeg_localamt
GO
Drop function fn_get_fringe_effective_date
GO
Drop function CQUARTER
GO
Drop function fn_days_worked
GO
Drop function fn_days_worked_date_range
GO
Drop function Fn_get_ep_episode
GO
Drop function fn_get_idcat_type
GO
Drop function fn_get_psl_episode
GO
Drop function fn_get_scale_rate_by_idScheduleOccupation
GO
Drop function fn_Greatest
GO
Drop function fn_GreatestDate
GO
Drop function fn_group_concat_batches_by_invoice
GO
Drop function fn_mask_tk
GO
Drop function fn_paysheet_days_worked
GO
Drop function fn_regex_replace
GO
Drop function fn_rpt_number_to_word
GO
Drop function fn_split_string
GO
Drop function fn_w4_state_tax_info
GO
Drop function fn_zip_to_geocode
GO
Drop function Greatest
GO
Drop function group_concat_batches
GO
Drop function group_concat_invoices
GO
Drop function group_concat_invoices_am
GO
Drop function group_concat_invoices_tmp
GO
Drop function group_concat_invoices_to_am
GO
Drop function group_concat_projects
GO
Drop function LPAD
GO
Drop function [QUARTER]
GO
Drop function regex_replace
GO
Drop function regex_replace_gl_posting
GO
Drop function RPAD
GO
Drop function str_numtowords
GO
Drop function SWF_FORMAT
GO
Drop function gb_aeg_sditaxrate
GO
Drop function SWF_FORMAT_2
GO
Drop function gb_aeg_suiwages
GO
Drop function TO_QUARTER
GO
Drop function gb_aeg_suirate
GO
Drop function [WEEKDAY]
GO

DROP FUNCTION [dbo].[fnSplitString]
GO
DROP PROCEDURE rp_batch_entry_audit_features
GO
DROP PROCEDURE rp_cost_code_export_cpas_cons
GO
DROP PROCEDURE rp_cost_code_export_lajit8
GO
DROP PROCEDURE rp_cost_code_export_lajit9
GO
DROP PROCEDURE rp_cost_code_export_qbtab2
GO
DROP PROCEDURE rp_print_pr_checks_features_earnings
GO
DROP PROCEDURE rp_stt_billings_ftv_cpas
GO
DROP PROCEDURE rp_stt_cost_code_export_ftv_cpas
GO
DROP PROCEDURE rp_stt_earnings_ftv_cpas
GO
DROP PROCEDURE zzz_rp_generic_union
GO