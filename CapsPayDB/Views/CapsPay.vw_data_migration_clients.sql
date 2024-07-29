--SELECT * FROM CapsPay.vw_data_migration_clients where Client_Id = 14009
--SELECT * FROM CapsPay.vw_data_migration_clients where org_company_id like 'ESPN%'
--select Client_Id, Client_Name, Am_Customer_Num, Is_Deleted, Parent_Client_Org_Id, Client_Parent_Id, Is_Active from capspay.Cl_Client where Am_Customer_Num IN ('TEST01','ANON01','CMSP02','HUNG01','PULC01','RADM01','RSAU01')
--SELECT org_company_id, count(*) FROM [CapsPay].[vw_data_migration_clients] 
--group by org_company_id
--having count(*) > 1


CREATE OR ALTER VIEW [CapsPay].[vw_data_migration_clients]
AS

SELECT DISTINCT 
C.Client_Id,
C.CC_ProdCo as production_comp,
C.Client_Name as [name],
T.Producer_Number as producer_number,
B.Addr_Line_1 as address_line_1,
B.Addr_Line_2 as address_line_2,
NULL as address_line_3,
NULL as address_line_4,
B.City as city,
NULL as county_code,
B.State as [state],
B.Zip as zip_code,
ISNULL(B.Contact_Last_Name,'') + ',' + ISNULL(B.Contact_First_Name,'') as attention,  
CASE
	WHEN LEN(ISNULL(COALESCE(B.Phone1, B.Phone2), '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(COALESCE(B.Phone1, B.Phone2), ''),1,3),') ', SUBSTRING(ISNULL(COALESCE(B.Phone1, B.Phone2), ''),4,3),'-', SUBSTRING(ISNULL(COALESCE(B.Phone1, B.Phone2), ''),7,4)) 
	WHEN LEN(ISNULL(COALESCE(B.Phone1, B.Phone2), '')) BETWEEN 4 AND 9 THEN ISNULL(COALESCE(B.Phone1, B.Phone2), '')
	ELSE ''
END as phone_number,
CASE 
	WHEN LEN(ISNULL(B.Fax, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(B.Fax, ''),1,3),') ', SUBSTRING(ISNULL(B.Fax, ''),4,3),'-', SUBSTRING(ISNULL(B.Fax, ''),7,4)) 
	WHEN LEN(ISNULL(B.Fax, '')) BETWEEN 4 AND 9 THEN ISNULL(B.Fax, '')
	ELSE ''
END as fax_number,
ISNULL(B.Contact_Last_Name,'') + ',' + ISNULL(B.Contact_First_Name,'') as ar_contact,
CASE
	WHEN LEN(ISNULL(COALESCE(B.Phone1, B.Phone2), '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(COALESCE(B.Phone1, B.Phone2), ''),1,3),') ', SUBSTRING(ISNULL(COALESCE(B.Phone1, B.Phone2), ''),4,3),'-', SUBSTRING(ISNULL(COALESCE(B.Phone1, B.Phone2), ''),7,4)) 
	WHEN LEN(ISNULL(COALESCE(B.Phone1, B.Phone2), '')) BETWEEN 4 AND 9 THEN ISNULL(COALESCE(B.Phone1, B.Phone2), '')
	ELSE ''
END as ar_phone_number,
CASE 
	WHEN LEN(ISNULL(B.Fax, '')) = 10 THEN CONCAT('(',SUBSTRING(ISNULL(B.Fax, ''),1,3),') ', SUBSTRING(ISNULL(B.Fax, ''),4,3),'-', SUBSTRING(ISNULL(B.Fax, ''),7,4)) 
	WHEN LEN(ISNULL(B.Fax, '')) BETWEEN 4 AND 9 THEN ISNULL(B.Fax, '')
	ELSE ''
END as ar_fax_number,
NULL as production_type,
IIF(LEN(ISNULL(C.Fein_Number, '')) > 2, CONCAT(LEFT(C.Fein_Number, 2), '-', RIGHT(C.Fein_Number, 7)), C.Fein_Number) as federal_tax_id,
NULL as cl_employer_id,
NULL as is_cle,
NULL as fringe_table_id,
NULL as agreement_number,
NULL as fee_schedule,
NULL as inv_form_code,
NULL as standard_reports,
NULL as std_reports_text,
NULL as edit_reports,
NULL as edit_reports_txt,
NULL as billing_office,
NULL as billing_company,
NULL as print_location,
'N' as print_std_rpts,
'N' as require_days,
CASE WHEN C.Credit_Terms = 'COD ACH' THEN 'Direct Debit'
	WHEN C.Credit_Terms = 'COD CK' THEN 'C.O.D'
	WHEN C.Credit_Terms = 'COD EFT' THEN 'C.O.D'
	WHEN C.Credit_Terms = 'NET 00 ACH' THEN 'Direct Debit'
	WHEN C.Credit_Terms = 'NET 00 CK' THEN 'C.O.D'
	WHEN C.Credit_Terms = 'NET 00 EFT' THEN 'Direct Debit'
	WHEN C.Credit_Terms = 'NET 00 W' THEN 'C.O.D'
	WHEN C.Credit_Terms = 'NET 02 EFT' THEN 'Net 1 day'
	WHEN C.Credit_Terms = 'NET 03 ACH' THEN 'DD Net 3 Days'
	WHEN C.Credit_Terms = 'NET 03 CK' THEN 'Net 3 Days'
	WHEN C.Credit_Terms = 'NET 03 EFT' THEN 'Net 3 Days'
	WHEN C.Credit_Terms = 'NET 03 W' THEN 'Net 3 Days'
	WHEN C.Credit_Terms = 'NET 05 ACH' THEN 'DD Net 3 Days'
	WHEN C.Credit_Terms = 'NET 05 CK' THEN 'Net 5 Days'
	WHEN C.Credit_Terms = 'NET 05 W' THEN 'Net 5 Days'
	WHEN C.Credit_Terms = 'NET 07 ACH' THEN 'DD Net 7 Days'
	WHEN C.Credit_Terms = 'NET 07 CK' THEN 'Net 7 Days'
	WHEN C.Credit_Terms = 'NET 07 EFT' THEN 'Net 7 Days'
	WHEN C.Credit_Terms = 'NET 07 W' THEN 'Net 7 Days'
	WHEN C.Credit_Terms = 'NET 10 ACH' THEN 'DD Net 7 Days'
	WHEN C.Credit_Terms = 'NET 10 CK' THEN 'Net 10 Days'
	WHEN C.Credit_Terms = 'NET 10 EFT' THEN 'Net 10 Days'
	WHEN C.Credit_Terms = 'NET 10 W' THEN 'Net 10 Days'
	WHEN C.Credit_Terms = 'NET 14 ACH' THEN 'DD Net 7 Days'
	WHEN C.Credit_Terms = 'NET 14 CK' THEN 'Net 14 Days'
	WHEN C.Credit_Terms = 'NET 14 EFT' THEN 'Net 14 Days'
	WHEN C.Credit_Terms = 'NET 15 CK' THEN 'Net 15 Days'
	WHEN C.Credit_Terms = 'NET 15 EFT' THEN 'Net 15 Days'
	WHEN C.Credit_Terms = 'NET 21 CK' THEN 'Net 21 Days'
	WHEN C.Credit_Terms = 'NET 30 ACH' THEN 'N/A'  --??
	WHEN C.Credit_Terms = 'NET 30 CK' THEN 'Net 30 Days'
	WHEN C.Credit_Terms = 'PPD DRAW' THEN 'Pre-Payment'
	WHEN C.Credit_Terms = 'PREPY DRDN' THEN 'Pre-Payment'
	ELSE 'N/A'
END as payment_terms,
'A' as client_status,
NULL as client_prod_num,
'N' as dead_beat,
NULL as collapse_project,
'N' as combine_checks,
NULL as labor_relations,
NULL as account_mask,
NULL as last_project_num,
'N' as accrue_vacation,
NULL as accrue_holiday,
NULL as accrue_vh_nonaff,
NULL as use_rec_rate,
NULL as market_remarks,
NULL as handling_inst,
NULL as data_entry_inst,
NULL as ar_remarks,
NULL as coord_remarks,
NULL as allow_work_dues,
NULL as check_desc,
NULL as clntpay_code,
NULL as credit_limit,
NULL as last_inv_date,
NULL as reports_to,
NULL as work_country,
NULL as work_state,
NULL as work_city,
NULL as old_cust_number,
NULL as new_cust_number,
NULL as coord_add_proj,
NULL as use_res_state,
'U' as business_type,
NULL as tax_schedule,
NULL as pen_schedule,
NULL as wci_schedule,
NULL as fwc_schedule,
NULL as wkd_schedule,
NULL as grn_schedule,
NULL as payroll_blocked,
NULL as reason_blocked,
NULL as tax_link_client,
NULL as empr_of_record,
NULL as bank_code,
NULL as tax_dept_rep,
NULL as studio_type,
NULL as check_name,
NULL as resid_agreement,
NULL as pslone_agreement,
NULL as must_key_clprdnm,
NULL as work_comp_policy,
D.GL_Expiration_Date as gen_liab_exp_dt,
D.GL_Expiration_Start_Date as gen_liab_eff_dt,
NULL as tcc_number,
CASE WHEN SP.Sales_Person_Name LIKE '%Jodi Steagall%' THEN 'JS'
	WHEN SP.Sales_Person_Name = 'JESSE PEREZ' THEN 'JZ'	
	ELSE 'NA' 
END as sales_type,
NULL as episode_default,
NULL as employer_code,
NULL as signatory_entity,
NULL as native_currency,
NULL as conversion_rate,
NULL as roster_file_id,
NULL as account_prefix,
NULL as account_suffix,
NULL as pr_cost_percent,
NULL as pen_cost_percent,
NULL as handling_percent,
NULL as handling_flat,
NULL as handling_freq,
NULL as pre_approved_by,
NULL as pre_approved_dt,
NULL as next_master_inv,
NULL as check_num_digits,
NULL as show_budget_code,
'N' as interface_corps,
'N' as stuff_checks,
NULL as fox_backlot,
'N' as collapse_episode,
NULL as no_clps_ep_basis,
NULL as box_rental_basis,
NULL as supervisor_basis,
NULL as supervisor_ovtyp,
NULL as print_hours,
'N' as direct_deposit,
NULL as dd_delivery_meth,
'N' as self_insured,
'Y' as print_prdco_name,
NULL as sat_week_ending,
'S' as copy_episode_id,
NULL as prnt_episode_num,
'N' as charge_flat_rate,
NULL as interface_accrue,
NULL as gets_use_notice,
NULL as email_address,
NULL as dba_number,
NULL as approved_by,
NULL as date_approved,
NULL as btl_rate_percent,
NULL as ext_rate_percent,
NULL as afm_rate_percent,
NULL as atl_rate_amount,
NULL as reimbursmnt_amnt,
NULL as residual_rates,
NULL as workcomp_rates,
NULL as gen_liab_policy,
NULL as cert_insr_policy,
NULL as wci_cap_basis,
NULL as wci_cap_code,
NULL as deal_entry_rmks,
NULL as division_code,
NULL as affil_prodco,
NULL as use_reciprocity,
NULL as show_free_field,
NULL as carry_to_next_yr,
NULL as checks_signed,
NULL as disney_studio_pr,
NULL as incl_in_invwrks,
NULL as always_ded_trust,
NULL as arl_staff_pyrl,
NULL as poet_output,
NULL as wci_talent_dga,
NULL as default_due_date,
NULL as intf_size_limit,
NULL as comb_attachments,
NULL as one_mail_per_inv,
NULL as override_jbdsc,
NULL as auto_terminate,
NULL as otp_exempt,
NULL as vcom_wbselement,
NULL as vcom_costcenter,
NULL as vcom_string1,
NULL as vcom_string2,
NULL as uk_paye_ref,
NULL as uk_ao_ref,
NULL as uk_sautr,
NULL as uk_co_tax_ref,
NULL as payroll_ceased,
'N' as free_of_tax_pymt,
'N' as others_paid_exps,
'N' as non_uk_citizens,
'N' as paid_others,
'N' as p11d_due,
'N' as service_comp,
'NONE' as dept_table_id,
NULL as garn_start_date,
NULL as garnish_pay_freq,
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
NULL as special_options,
NULL as entry_login_name,
CONVERT(DATE, GETDATE()) as date_entered,
CONVERT(VARCHAR(8), GETDATE(), 108) as time_entered,
NULL as in_use,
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
NULL as htg_direct,
NULL as occ_map_code,
NULL as paycode_map_code,
NULL as union_map_code,
NULL as cust_acct_code,
NULL as pay_day,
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
NULL as must_key_dt_wrkd,
NULL as must_key_account,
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
NULL as series_digits,
NULL as location_digits,
NULL as set_digits,
NULL as ins_digits,
NULL as ff_digits,
NULL as ff2_digits,
NULL as ff3_digits,
NULL as ff4_digits,
NULL as ff5_digits,
NULL as ff6_digits,
NULL as ff7_digits,
NULL as ff8_digits,
NULL as occlist_id,
NULL as ach_dest_code,
NULL as rt_number_8,
NULL as rt_chk_digit,
NULL as acct_number,
NULL as ach_email_to,
'N' as ehtbc_registered,
'CAPS' as orgtype_id,
'CAPS' as created_by,
GETDATE() as created_ts,
NULL as updated_by,
NULL as updated_ts,
C.Am_Customer_Num as org_company_id,
NULL as ach_cons_email,
NULL as pr_priority_ovrd
FROM CapsPay.Cl_Client C WITH (NOLOCK)  
LEFT JOIN CapsPay.Cl_Client_Billing_Contact B WITH (NOLOCK) ON B.Client_Id = C.Client_Id and B.Is_Deleted = 0 AND B.Addr_Type = 'P' 
LEFT JOIN CapsPay.Cl_Client_Coi D WITH (NOLOCK) ON D.Client_Id = C.Client_Id and D.Is_Deleted = 0
INNER JOIN Capspay.Pr_Invoice_Group I WITH (NOLOCK) ON I.Client_Id = C.Client_Id AND I.Is_Deleted = 0 AND I.Is_Sent_To_Accounting = 1 AND YEAR(I.Pay_Date) >= 2024
INNER JOIN CapsPay.Aa_Tca_Hierarchy T WITH (NOLOCK) ON T.cc_prodco = C.cc_prodco and T.Is_Deleted = 0
INNER JOIN CapsPay.Ax_Product_Line P WITH (NOLOCK) ON P.Product_Line_Id = C.Product_Line_Id AND P.Is_Deleted = 0
LEFT JOIN Capspay.Cl_Client C1 WITH (NOLOCK) ON C1.Client_ID = C.Client_Parent_ID AND C1.Is_Deleted = 0  -- child clients
LEFT JOIN Capspay.Cl_Client_Salesperson S WITH (NOLOCK) ON S.Client_Id = C.Client_Id AND S.Is_Deleted = 0
LEFT JOIN Capspay.Ax_Sales_Person SP WITH (NOLOCK) ON SP.Sales_Person_Id = S.Sales_Person_Id AND SP.Is_Deleted = 0
WHERE 1=1
AND C.Is_Deleted = 0
AND C.Is_Active = 1
AND P.Product_Line IN ('ff','tv','ott')	-- FTVS clients only
--Exclude these parent clients and their child clients 
AND ISNULL(C1.Am_Customer_Num, C.Am_Customer_Num) NOT IN ('TEST01','ANON01','CMSP02','HUNG01','PULC01','RADM01','RSAU01')
--Not all child clients have the Client_Parent_ID populated so this will filter those out
AND C.Am_Customer_Num NOT LIKE ('TEST%')
AND C.Am_Customer_Num NOT LIKE ('ANON%')
AND C.Am_Customer_Num NOT LIKE ('CMSP%')
AND C.Am_Customer_Num NOT LIKE ('HUNG%')
AND C.Am_Customer_Num NOT LIKE ('PULC%')
AND C.Am_Customer_Num NOT LIKE ('RSAU%')
AND C.Am_Customer_Num NOT LIKE ('RADM%')
AND C.Am_Customer_Num NOT LIKE ('LERY%')

GO

