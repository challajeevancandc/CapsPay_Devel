--SELECT * FROM CapsPay.vw_data_migration_projects where project_number is null
--SELECT * FROM CapsPay.vw_data_migration_projects where org_company_id like '%'
--SELECT production_comp, count(*) FROM [CapsPay].[vw_data_migration_projects] 
--group by production_comp
--having count(*) > 1


CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_projects]
AS

SELECT DISTINCT 
C.production_comp,
P.CC_Project as project_number,
P.Proj_Name as title,
'NONE' as fringe_table_id,
NULL as agreement_number,  --CONVERT(VARCHAR, C.production_comp) + CONVERT(VARCHAR, P.CC_Project)
'MEDIA' as fee_schedule,
NULL as inv_form_code,
NULL as standard_reports,
NULL as std_reports_text,
NULL as fax_number,
NULL as edit_reports,
NULL as edit_reports_txt,
'N' as fax_edit_reports,
NULL as production_code,
NULL as client_prod_num,
NULL as last_episode_id,
NULL as production_type,
NULL as market_remarks,
NULL as handling_inst,
NULL as data_entry_inst,
NULL as ar_remarks,
NULL as coord_remarks,
'PR' as type_of_service,
NULL as pre_prod_date,
NULL as photography_date,
NULL as post_prod_date,
NULL as completion_date,
NULL as paymaster,
/*CASE WHEN P.Credit_Terms = 'COD ACH' THEN 'DD'
	WHEN P.Credit_Terms = 'COD CK' THEN 'CO'
	WHEN P.Credit_Terms = 'COD EFT' THEN 'CO'
	WHEN P.Credit_Terms = 'NET 00 ACH' THEN 'DD'
	WHEN P.Credit_Terms = 'NET 00 CK' THEN 'CO'
	WHEN P.Credit_Terms = 'NET 00 EFT' THEN 'DD'
	WHEN P.Credit_Terms = 'NET 00 W' THEN 'CO'
	WHEN P.Credit_Terms = 'NET 02 EFT' THEN '01'
	WHEN P.Credit_Terms = 'NET 03 ACH' THEN 'D3'
	WHEN P.Credit_Terms = 'NET 03 CK' THEN '03'
	WHEN P.Credit_Terms = 'NET 03 EFT' THEN '03'
	WHEN P.Credit_Terms = 'NET 03 W' THEN '03'
	WHEN P.Credit_Terms = 'NET 05 ACH' THEN 'D3'
	WHEN P.Credit_Terms = 'NET 05 CK' THEN '05'
	WHEN P.Credit_Terms = 'NET 05 W' THEN '05'
	WHEN P.Credit_Terms = 'NET 07 ACH' THEN 'D7'
	WHEN P.Credit_Terms = 'NET 07 CK' THEN '07'
	WHEN P.Credit_Terms = 'NET 07 EFT' THEN '07'
	WHEN P.Credit_Terms = 'NET 07 W' THEN '07'
	WHEN P.Credit_Terms = 'NET 10 ACH' THEN '10'
	WHEN P.Credit_Terms = 'NET 10 CK' THEN '10'
	WHEN P.Credit_Terms = 'NET 10 EFT' THEN '10'
	WHEN P.Credit_Terms = 'NET 10 W' THEN '10'
	WHEN P.Credit_Terms = 'NET 14 ACH' THEN 'D7'
	WHEN P.Credit_Terms = 'NET 14 CK' THEN '14'
	WHEN P.Credit_Terms = 'NET 14 EFT' THEN '14'
	WHEN P.Credit_Terms = 'NET 15 CK' THEN '15'
	WHEN P.Credit_Terms = 'NET 15 EFT' THEN '15'
	WHEN P.Credit_Terms = 'NET 21 CK' THEN '21'
	WHEN P.Credit_Terms = 'NET 30 CK' THEN '30'
	WHEN P.Credit_Terms = 'PPD DRAW' THEN 'PP'
	WHEN P.Credit_Terms = 'PREPY DRDN' THEN 'PP'
	WHEN P.Credit_Terms = 'NET 30 ACH' THEN 'N/A'
	ELSE 'N/A'*/
CASE WHEN P.Credit_Terms = 'COD ACH' THEN 'Direct Debit'
	WHEN P.Credit_Terms = 'COD CK' THEN 'C.O.D'
	WHEN P.Credit_Terms = 'COD EFT' THEN 'C.O.D'
	WHEN P.Credit_Terms = 'NET 00 ACH' THEN 'Direct Debit'
	WHEN P.Credit_Terms = 'NET 00 CK' THEN 'C.O.D'
	WHEN P.Credit_Terms = 'NET 00 EFT' THEN 'Direct Debit'
	WHEN P.Credit_Terms = 'NET 00 W' THEN 'C.O.D'
	WHEN P.Credit_Terms = 'NET 02 EFT' THEN 'Net 1 day'
	WHEN P.Credit_Terms = 'NET 03 ACH' THEN 'DD Net 3 Days'
	WHEN P.Credit_Terms = 'NET 03 CK' THEN 'Net 3 Days'
	WHEN P.Credit_Terms = 'NET 03 EFT' THEN 'Net 3 Days'
	WHEN P.Credit_Terms = 'NET 03 W' THEN 'Net 3 Days'
	WHEN P.Credit_Terms = 'NET 05 ACH' THEN 'DD Net 3 Days'
	WHEN P.Credit_Terms = 'NET 05 CK' THEN 'Net 5 Days'
	WHEN P.Credit_Terms = 'NET 05 W' THEN 'Net 5 Days'
	WHEN P.Credit_Terms = 'NET 07 ACH' THEN 'DD Net 7 Days'
	WHEN P.Credit_Terms = 'NET 07 CK' THEN 'Net 7 Days'
	WHEN P.Credit_Terms = 'NET 07 EFT' THEN 'Net 7 Days'
	WHEN P.Credit_Terms = 'NET 07 W' THEN 'Net 7 Days'
	WHEN P.Credit_Terms = 'NET 10 ACH' THEN 'DD Net 7 Days'
	WHEN P.Credit_Terms = 'NET 10 CK' THEN 'Net 10 Days'
	WHEN P.Credit_Terms = 'NET 10 EFT' THEN 'Net 10 Days'
	WHEN P.Credit_Terms = 'NET 10 W' THEN 'Net 10 Days'
	WHEN P.Credit_Terms = 'NET 14 ACH' THEN 'DD Net 7 Days'
	WHEN P.Credit_Terms = 'NET 14 CK' THEN 'Net 14 Days'
	WHEN P.Credit_Terms = 'NET 14 EFT' THEN 'Net 14 Days'
	WHEN P.Credit_Terms = 'NET 15 CK' THEN 'Net 15 Days'
	WHEN P.Credit_Terms = 'NET 15 EFT' THEN 'Net 15 Days'
	WHEN P.Credit_Terms = 'NET 21 CK' THEN 'Net 21 Days'
	WHEN P.Credit_Terms = 'NET 30 ACH' THEN 'N/A'  --??
	WHEN P.Credit_Terms = 'NET 30 CK' THEN 'Net 30 Days'
	WHEN P.Credit_Terms = 'PPD DRAW' THEN 'Pre-Payment'
	WHEN P.Credit_Terms = 'PREPY DRDN' THEN 'Pre-Payment'
	ELSE C.payment_terms  -- default to client's term?
END as payment_terms,
COALESCE(P.Contact_Name, C.attention) as attention,  --default to client attention if contact is not in project
C.ar_contact,
C.ar_phone_number,
C.ar_fax_number,
'N' as negative_pickup,
NULL as studio,
NULL as studio_city,
NULL as shoot_location,
NULL as advertiser,
NULL as ad_agency,
NULL as ad_product,
NULL as picture_number,
NULL as profit_center,
NULL as account_mask,
NULL as allow_payroll,
NULL as accrue_vacation,
NULL as accrue_holiday,
NULL as accrue_vh_nonaff,
'N' as require_days,
NULL as collapse_ser,
NULL as collapse_loc,
NULL as collapse_set,
NULL as collapse_ins,
NULL as collapse_free,
NULL as collapse_free2,
NULL as collapse_free3,
NULL as collapse_free4,
NULL as collapse_free5,
NULL as collapse_free6,
NULL as collapse_free7,
NULL as collapse_free8,
NULL as collapse_dt_wrkd,
NULL as must_key_ser,
NULL as must_key_loc,
NULL as must_key_set,
NULL as must_key_ins,
NULL as must_key_free,
NULL as must_key_free2,
NULL as must_key_free3,
NULL as must_key_free4,
NULL as must_key_free5,
NULL as must_key_free6,
NULL as must_key_free7,
NULL as must_key_free8,
'N' as must_key_dt_wrkd,
NULL as must_key_account,
NULL as series_digits,
NULL as location_digits,
NULL as set_digits,
NULL as ins_digits,
NULL as ff_digits,
NULL as ff2_digits,
NULL as ff3_digits,
NULL as ff4_digits,
NULL as use_rec_rate,
NULL as afm_contract,
NULL as budget_high_low,
NULL as tier_code,
NULL as project_length,
'HD' as media_type,
'A' as project_status,
'N' as wci_self_only,
NULL as allow_work_dues,
NULL as check_desc,
NULL as clntpay_code,
NULL as reports_to,
NULL as ar_cust_number,
NULL as old_cust_number,
NULL as new_cust_number,
NULL as old_client,
NULL as old_job,
NULL as use_res_state,
NULL as show_master_id,
NULL as bank_code,
NULL as must_key_episode,
NULL as budget,
NULL as address_line_1,
NULL as address_line_2,
NULL as address_line_3,
NULL as address_line_4,
NULL as city,
NULL as county_code,
NULL as state,
NULL as zip_code,
CASE
	WHEN LEN(ISNULL(P.Contact_Phone, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(P.Contact_Phone, ''),1,3),') ', SUBSTRING(ISNULL(P.Contact_Phone, ''),4,3),'-', SUBSTRING(ISNULL(P.Contact_Phone, ''),7,4)) 
	WHEN LEN(ISNULL(P.Contact_Phone, '')) BETWEEN 4 AND 9 THEN ISNULL(P.Contact_Phone, '')
	ELSE ''
END as phone_number,
NULL as studio_type,
NULL as combine_checks,
NULL as resid_agreement,
NULL as pslone_agreement,
NULL as work_comp_policy,
C.gen_liab_exp_dt,
C.gen_liab_eff_dt,
C.sales_type as sales_type,
NULL as episode_default,
NULL as signatory_entity,
NULL as native_currency,
NULL as conversion_rate,
NULL as account_prefix,
NULL as account_suffix,
NULL as pr_cost_percent,
NULL as pen_cost_percent,
NULL as handling_percent,
NULL as handling_flat,
NULL as handling_freq,
NULL as initial_market,
NULL as pre_approved_by,
NULL as pre_approved_dt,
NULL as urgent_remarks,
NULL as check_num_digits,
NULL as show_budget_code,
NULL as interface_corps,
NULL as stuff_checks,
NULL as fox_backlot,
NULL as collapse_episode,
NULL as no_clps_ep_basis,
NULL as box_rental_basis,
NULL as supervisor_basis,
NULL as supervisor_ovtyp,
NULL as print_hours,
NULL as direct_deposit,
NULL as dd_delivery_meth,
NULL as self_insured,
NULL as print_prdco_name,
NULL as sat_week_ending,
NULL as normal_pay_day,
NULL as copy_episode_id,
'S' as prnt_episode_num,
NULL as charge_flat_rate,
NULL as interface_accrue,
NULL as gets_use_notice,
NULL as email_address,
NULL as requires_job_num,
NULL as requires_po_num,
NULL as requires_est_num,
NULL as aicp_budget,
NULL as shoot_days,
NULL as num_of_episodes,
NULL as distributor,
NULL as compl_bond_cmpny,
NULL as payroll_types,
NULL as number_of_minors,
NULL as requires_trust,
NULL as stunts_descript,
NULL as foreign_location,
NULL as date_of_qa,
NULL as qa_login_name,
NULL as approved_by,
NULL as date_approved,
NULL as psl_cost,
NULL as psl_terms,
NULL as send_forms,
NULL as date_forms_sent,
NULL as deal_entry_rmks,
NULL as must_key_season,
NULL as default_season,
NULL as last_inv_date,
NULL as print_std_rpts,
NULL as billing_office,
NULL as billing_company,
NULL as print_location,
NULL as dirdep_count,
NULL as dirdep_amount,
NULL as use_reciprocity,
NULL as show_free_field,
NULL as carry_to_next_yr,
NULL as checks_signed,
NULL as disney_studio_pr,
NULL as incl_in_invwrks,
NULL as always_ded_trust,
'N' as arl_staff_pyrl,
NULL as poet_output,
NULL as wci_talent_dga,
NULL as default_due_date,
NULL as intf_size_limit,
NULL as comb_attachments,
NULL as one_mail_per_inv,
NULL as override_jbdsc,
NULL as on_site_checks,
NULL as auto_terminate,
NULL as project_id,
NULL as otp_exempt,
NULL as vcom_wbselement,
NULL as vcom_costcenter,
NULL as vcom_string1,
NULL as vcom_string2,
NULL as wrk_sub_div_type,
NULL as wrk_sub_div_code,
NULL as dept_table_id,
NULL as garn_start_date,
NULL as garnish_pay_freq,
NULL as hazardous_actvty,
NULL as req_vcom_coding,
NULL as fill_wage_acct,
NULL as stha_basis_type,
NULL as swha_basis_type,
NULL as show_dates_wrkd,
NULL as show_vac_accrual,
NULL as show_hol_accrual,
NULL as show_sck_accrual,
NULL as use_ccia_address,
NULL as forty_hour_week,
NULL as print_prenotes,
NULL as loanout_tax_okay,
NULL as calc_supp_wci,
NULL as print_priority,
NULL as ser_report_width,
NULL as loc_report_width,
NULL as set_report_width,
NULL as ins_report_width,
NULL as ff1_report_width,
NULL as ff2_report_width,
NULL as ff3_report_width,
NULL as ff4_report_width,
NULL as labor_relations,
NULL as special_options,
NULL as entry_login_name,
CONVERT(DATE, GETDATE()) as date_entered,
CONVERT(VARCHAR(8), GETDATE(), 108) as time_entered,
NULL as in_use,
'CAPS' as external_source,
NULL as delivery_method,
NULL as delivery_inst,
NULL as delivery_addr_1,
NULL as delivery_addr_2,
NULL as delivery_addr_3,
NULL as delivery_city,
NULL as delivery_state,
NULL as delivery_zip,
NULL as check_sort_meth,
NULL as site_address_1,
NULL as site_address_2,
NULL as site_address_3,
NULL as site_city,
NULL as site_state,
NULL as site_zip_code,
NULL as occ_map_code,
NULL as paycode_map_code,
NULL as union_map_code,
NULL as cust_acct_code,
NULL as pay_day,
NULL as ff5_digits,
NULL as ff6_digits,
NULL as ff7_digits,
NULL as ff8_digits,
NULL as ser_col_label,
NULL as loc_col_label,
NULL as set_col_label,
NULL as ins_col_label,
NULL as ff_col_label,
NULL as ff2_col_label,
NULL as ff3_col_label,
NULL as ff4_col_label,
NULL as ff5_col_label,
NULL as ff6_col_label,
NULL as ff7_col_label,
NULL as ff8_col_label,
NULL as ser_inline_label,
NULL as loc_inline_label,
NULL as set_inline_label,
NULL as ins_inline_label,
NULL as ff_inline_label,
NULL as ff2_inline_label,
NULL as ff3_inline_label,
NULL as ff4_inline_label,
NULL as ff5_inline_label,
NULL as ff6_inline_label,
NULL as ff7_inline_label,
NULL as ff8_inline_label,
NULL as allow_ser,
NULL as allow_loc,
NULL as allow_set,
NULL as allow_ins,
NULL as allow_free,
NULL as allow_free2,
NULL as allow_free3,
NULL as allow_free4,
NULL as allow_free5,
NULL as allow_free6,
NULL as allow_free7,
NULL as allow_free8,
NULL as ext_project_id,
CASE WHEN L.Description = 'COMMERCIAL' THEN 'COMM'
	WHEN L.Description = 'FEATURES' THEN 'FEATURE'
	WHEN L.Description = 'TELEVISION' THEN 'TV'
	WHEN L.Description = 'LIVE VENUES' THEN 'LEV'
	WHEN L.Description = 'MUSIC TOUR' THEN 'MUSIC'
	WHEN L.Description = 'OVER THE TOP' THEN 'OTT'
	WHEN L.Description = 'LIVE THEATRE' THEN 'THEATRE'
	ELSE 'OTHER'
END as profile_class,
NULL as occlist_id,
NULL as budget_max,
NULL as airing_time,
NULL as type_of_script,
NULL as number_cameras,
NULL as prod_sub_cat,
NULL as network,
NULL as platform_code,
NULL as current_season,
'N' as accrue_wci,
'NA' as partner_id,
'N' as round_to_100th,
NULL as aca_status_code,
NULL as ach_dest_code,
NULL as rt_number_8,
NULL as rt_chk_digit,
NULL as acct_number,
NULL as ach_email_to,
'N' as allow_non_res,
NULL as ehtbc_registered,
'CAPS' as created_by,
GETDATE() as created_ts,
NULL as updated_by,
NULL as updated_ts,
NULL as project_pkey,
NULL as mpi_prod_code,
'Y' as use_rollback,
NULL as ach_cons_email,
NULL as pr_priority_ovrd,
'NONE' as firm_number,
'N' as escrow_payment
FROM CapsPay.Cl_Project P WITH (NOLOCK)  
INNER JOIN CapsPay.vw_data_migration_clients C ON C.Client_Id = P.Client_Id
INNER JOIN Capspay.Pr_Invoice_Group I WITH (NOLOCK) ON I.Project_Id = P.Project_Id AND I.Is_Deleted = 0 AND I.Is_Sent_To_Accounting = 1 AND YEAR(I.Pay_Date) >= 2024
INNER JOIN CapsPay.Cl_Client A WITH (NOLOCK) ON A.Client_Id = C.Client_Id
INNER JOIN CapsPay.Ax_Product_Line L WITH (NOLOCK) ON L.Product_Line_Id = A.Product_Line_Id AND L.Is_Deleted = 0
WHERE 1=1
AND P.Is_Deleted = 0
AND P.Is_Active = 1
AND P.Proj_Name NOT LIKE '%TEST%'


GO

