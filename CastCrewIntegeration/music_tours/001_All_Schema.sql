SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[altaddr](
	[ssn] [nvarchar](11) NULL,
	[address_number] [numeric](4, 0) NULL,
	[address_date] [nvarchar](10) NULL,
	[name] [nvarchar](102) NULL,
	[address_line_1] [nvarchar](50) NULL,
	[address_line_2] [nvarchar](50) NULL,
	[address_line_3] [nvarchar](30) NULL,
	[address_line_4] [nvarchar](30) NULL,
	[city] [nvarchar](50) NULL,
	[county_code] [nvarchar](4) NULL,
	[state] [nvarchar](2) NULL,
	[zip_code] [nvarchar](10) NULL,
	[country_code] [nvarchar](2) NULL,
	[reason] [nvarchar](60) NULL,
	[address_style_id] [nvarchar](4) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY]

GO
/****** Object:  Table [dbo].[batch]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[batch](
	[batch_number] [numeric](8, 0) NOT NULL,
	[htg_batch_number] [nvarchar](22) NULL,
	[invoice_number] [numeric](10, 0) NULL,
	[work_country] [nvarchar](2) NULL,
	[work_state] [nvarchar](2) NULL,
	[work_county] [nvarchar](4) NULL,
	[work_city] [nvarchar](2) NULL,
	[on_location] [nvarchar](1) NULL,
	[pay_date] [nvarchar](10) NULL,
	[pay_year] [numeric](4, 0) NULL,
	[pay_week] [numeric](2, 0) NULL,
	[pay_month] [numeric](2, 0) NULL,
	[week_ending_date] [nvarchar](10) NULL,
	[series_code] [nvarchar](8) NULL,
	[location_code] [nvarchar](8) NULL,
	[set_code] [nvarchar](8) NULL,
	[insurance_code] [nvarchar](8) NULL,
	[free_field_code] [nvarchar](8) NULL,
	[free_field_code2] [nvarchar](8) NULL,
	[free_field_code3] [nvarchar](8) NULL,
	[free_field_code4] [nvarchar](8) NULL,
	[free_field_code5] [nvarchar](8) NULL,
	[free_field_code6] [nvarchar](8) NULL,
	[free_field_code7] [nvarchar](8) NULL,
	[free_field_code8] [nvarchar](8) NULL,
	[episode_id] [nvarchar](8) NULL,
	[usage_type] [nvarchar](2) NULL,
	[usage_number] [numeric](4, 0) NULL,
	[dates_worked] [nvarchar](30) NULL,
	[on_production] [nvarchar](1) NULL,
	[pay_frequency] [nvarchar](2) NULL,
	[pension_only] [nvarchar](1) NULL,
	[use_resident] [nvarchar](1) NULL,
	[on_camera] [nvarchar](1) NULL,
	[expect_timecards] [numeric](6, 0) NULL,
	[accept_timecards] [numeric](6, 0) NULL,
	[separate_checks] [nvarchar](1) NULL,
	[htg_batch_status] [nvarchar](1) NULL,
	[approved] [nvarchar](1) NULL,
	[approved_by] [nvarchar](8) NULL,
	[date_approved] [nvarchar](10) NULL,
	[empr_pays_pen] [nvarchar](1) NULL,
	[error_count] [numeric](4, 0) NULL,
	[error_message] [nvarchar](max) NULL,
	[description] [nvarchar](50) NULL,
	[tc_description] [nvarchar](50) NULL,
	[afm_contract_id] [nvarchar](20) NULL,
	[wrk_sub_div_type] [nvarchar](4) NULL,
	[wrk_sub_div_code] [nvarchar](10) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL,
PRIMARY KEY CLUSTERED 
(
	[batch_number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
/****** Object:  Table [dbo].[checks]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[checks](
	[check_sequence] [numeric](8, 0) NULL,
	[cl_employer_id] [nvarchar](10) NULL,
	[payroll_company] [nvarchar](4) NULL,
	[bank_code] [nvarchar](4) NULL,
	[check_number] [numeric](10, 0) NULL,
	[ssn] [nvarchar](11) NULL,
	[tax_id_number] [nvarchar](10) NULL,
	[name] [nvarchar](100) NULL,
	[gross] [numeric](13, 2) NULL,
	[net] [numeric](13, 2) NULL,
	[check_date] [nvarchar](10) NULL,
	[date_of_printing] [nvarchar](10) NULL,
	[processing_date] [nvarchar](10) NULL,
	[pay_date] [nvarchar](10) NULL,
	[effective_date] [nvarchar](10) NULL,
	[pay_year] [numeric](4, 0) NULL,
	[pay_week] [numeric](2, 0) NULL,
	[pay_month] [numeric](2, 0) NULL,
	[check_status] [nvarchar](2) NULL,
	[status_date] [nvarchar](10) NULL,
	[valid] [nvarchar](1) NULL,
	[p45_sequence] [numeric](8, 0) NULL,
	[payroll_id] [nvarchar](10) NULL,
	[uk_tax_code] [nvarchar](7) NULL,
	[week_1_month_1] [nvarchar](1) NULL,
	[uk_pay_frequency] [nvarchar](2) NULL,
	[ni_letter] [nvarchar](1) NULL,
	[late_reason] [nvarchar](1) NULL,
	[marital_status] [nvarchar](1) NULL,
	[exemptions] [numeric](3, 0) NULL,
	[combine_on_check] [nvarchar](1) NULL,
	[reverses_seq] [numeric](8, 0) NULL,
	[reversed_by_seq] [numeric](8, 0) NULL,
	[clear_date] [nvarchar](10) NULL,
	[clear_status] [nvarchar](2) NULL,
	[last_years_check] [nvarchar](1) NULL,
	[check_run] [numeric](8, 0) NULL,
	[empr_of_record] [nvarchar](1) NULL,
	[cashable] [nvarchar](1) NULL,
	[ap_check_num] [numeric](8, 0) NULL,
	[returned] [nvarchar](1) NULL,
	[printed_address] [nvarchar](max) NULL,
	[remarks] [nvarchar](max) NULL,
	[print_time] [numeric](10, 0) NULL,
	[num_cont_forms] [numeric](3, 0) NULL,
	[direct_deposit] [nvarchar](1) NULL,
	[blank_check] [nvarchar](1) NULL,
	[on_site_check] [nvarchar](1) NULL,
	[orig_ck_status] [nvarchar](2) NULL,
	[direct_dep_type] [nvarchar](1) NULL,
	[tax_county] [nvarchar](4) NULL,
	[work_country] [nvarchar](2) NULL,
	[work_state] [nvarchar](2) NULL,
	[work_county] [nvarchar](4) NULL,
	[work_city] [nvarchar](2) NULL,
	[resident_country] [nvarchar](2) NULL,
	[resident_state] [nvarchar](2) NULL,
	[resident_county] [nvarchar](4) NULL,
	[resident_city] [nvarchar](2) NULL,
	[resident_addr_1] [nvarchar](45) NULL,
	[resident_addr_2] [nvarchar](45) NULL,
	[resident_addr_3] [nvarchar](45) NULL,
	[resident_addr_4] [nvarchar](45) NULL,
	[resident_city_nm] [nvarchar](40) NULL,
	[resident_zip] [nvarchar](10) NULL,
	[dd_transmit_date] [nvarchar](10) NULL,
	[state_exempts] [numeric](3, 0) NULL,
	[state_mar_status] [nvarchar](1) NULL,
	[waiver_exempts] [numeric](3, 0) NULL,
	[waivr_mar_status] [nvarchar](1) NULL,
	[ct_withhold_code] [nvarchar](1) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
/****** Object:  Table [dbo].[checks_final]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[checks_final](
	[check_sequence] [numeric](8, 0) IDENTITY(1,1) NOT NULL,
	[check_number] [numeric](10, 0) NULL,
	[pay_sheet_id] [bigint] NULL,
PRIMARY KEY CLUSTERED 
(
	[check_sequence] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO
/****** Object:  Table [dbo].[CITIES]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[CITIES](
	[ABBREVIATION] [varchar](2) NULL,
	[NAME] [varchar](20) NULL,
	[STATE] [varchar](2) NULL,
	[COUNTY] [varchar](4) NULL,
	[SPECIAL_OPTIONS] [varchar](10) NULL,
	[ENTRY_LOGIN_NAME] [varchar](8) NULL,
	[DATE_ENTERED] [date] NULL,
	[TIME_ENTERED] [varchar](5) NULL,
	[IN_USE] [decimal](11, 0) NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[corp]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[corp](
	[tax_id_number] [nvarchar](11) NULL,
	[name] [nvarchar](45) NULL,
	[address_line_1] [nvarchar](50) NULL,
	[address_line_2] [nvarchar](50) NULL,
	[address_line_3] [nvarchar](30) NULL,
	[address_line_4] [nvarchar](30) NULL,
	[city] [nvarchar](50) NULL,
	[state] [nvarchar](2) NULL,
	[zip_code] [nvarchar](10) NULL,
	[resident_county] [nvarchar](4) NULL,
	[tax_county] [nvarchar](4) NULL,
	[country_code] [nvarchar](2) NULL,
	[tax_city] [nvarchar](2) NULL,
	[phone_number] [nvarchar](20) NULL,
	[comments] [nvarchar](max) NULL,
	[date_w9_received] [nvarchar](10) NULL,
	[indemnification] [nvarchar](10) NULL,
	[last_name_change] [nvarchar](10) NULL,
	[corp_status] [nvarchar](2) NULL,
	[status_date] [nvarchar](10) NULL,
	[ten99_name] [nvarchar](30) NULL,
	[ten99_address_1] [nvarchar](30) NULL,
	[ten99_address_2] [nvarchar](30) NULL,
	[ten99_address_3] [nvarchar](30) NULL,
	[ten99_address_4] [nvarchar](30) NULL,
	[ten99_city] [nvarchar](20) NULL,
	[ten99_county] [nvarchar](30) NULL,
	[ten99_state] [nvarchar](2) NULL,
	[ten99_zip_code] [nvarchar](10) NULL,
	[ten99_country] [nvarchar](2) NULL,
	[foreign_corp] [nvarchar](1) NULL,
	[no_fso_on_check] [nvarchar](1) NULL,
	[address_style_id] [nvarchar](4) NULL,
	[last_garnish] [numeric](4, 0) NULL,
	[oth_tax_id] [nvarchar](10) NULL,
	[national_tax_id] [nvarchar](20) NULL,
	[home_country] [nvarchar](2) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
/****** Object:  Table [dbo].[corpres]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[corpres](
	[tax_id_number] [nvarchar](10) NULL,
	[state] [nvarchar](2) NULL,
	[state_id_number] [nvarchar](45) NULL,
	[validate_date] [nvarchar](10) NULL,
	[validate_status] [nvarchar](1) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY]

GO
/****** Object:  Table [dbo].[dealmemo]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[dealmemo](
	[ssn] [varchar](11) NULL,
	[deal_memo_number] [decimal](5, 0) NULL,
	[production_comp] [decimal](4, 0) NULL,
	[project_number] [decimal](4, 0) NULL,
	[payroll_company] [varchar](4) NULL,
	[tax_id_number] [varchar](10) NULL,
	[agent_number] [decimal](8, 0) NULL,
	[address_number] [decimal](4, 0) NULL,
	[pension_union_id] [varchar](6) NULL,
	[pen_contract_id] [varchar](10) NULL,
	[vh_union_id] [varchar](6) NULL,
	[vh_contract_id] [varchar](10) NULL,
	[wkd_union_id] [varchar](6) NULL,
	[wkd_contract_id] [varchar](10) NULL,
	[htg_union_id] [varchar](6) NULL,
	[htg_contract_id] [varchar](20) NULL,
	[occupation_code] [varchar](6) NULL,
	[job_description] [varchar](40) NULL,
	[department_code] [varchar](20) NULL,
	[hire_state] [varchar](2) NULL,
	[hire_city] [varchar](2) NULL,
	[htg_hire_state] [varchar](2) NULL,
	[override_state] [varchar](2) NULL,
	[aquisition_date] [varchar](10) NULL,
	[hire_date] [varchar](10) NULL,
	[end_date] [varchar](10) NULL,
	[termination_date] [varchar](10) NULL,
	[termination_stat] [varchar](6) NULL,
	[term_date_added] [varchar](10) NULL,
	[work_schedule] [varchar](2) NULL,
	[pay_frequency] [varchar](2) NULL,
	[guarantee_pay] [decimal](10, 2) NULL,
	[guarantee_unit] [varchar](2) NULL,
	[guarantee_st_hr] [decimal](10, 2) NULL,
	[guarantee_ot_hr] [decimal](10, 2) NULL,
	[guarantee_rate] [decimal](18, 0) NULL,
	[wage_account] [varchar](26) NULL,
	[fringe_account] [varchar](26) NULL,
	[normal_daily_hrs] [decimal](10, 2) NULL,
	[deal_description] [varchar](30) NULL,
	[comments] [varchar](max) NULL,
	[wcomp_code] [varchar](4) NULL,
	[self_insured] [varchar](1) NULL,
	[accrue_vacation] [varchar](1) NULL,
	[accrue_holiday] [varchar](1) NULL,
	[worker_type] [varchar](2) NULL,
	[allow_work_dues] [varchar](1) NULL,
	[replaced_by_deal] [decimal](4, 0) NULL,
	[replaces_deal] [decimal](4, 0) NULL,
	[effective_date] [varchar](10) NULL,
	[expiration_date] [varchar](10) NULL,
	[valid_deal_memo] [varchar](1) NULL,
	[found_on_roster] [varchar](1) NULL,
	[bal_fwd_acc_vac] [decimal](10, 2) NULL,
	[bal_fwd_acc_hol] [decimal](10, 2) NULL,
	[roe_flag] [varchar](1) NULL,
	[laborer] [varchar](1) NULL,
	[box_rental_date] [varchar](10) NULL,
	[indian_status] [varchar](1) NULL,
	[gst_number] [varchar](15) NULL,
	[dist_guar_pay] [decimal](10, 2) NULL,
	[dist_guar_unit] [varchar](2) NULL,
	[dist_guar_st_hr] [decimal](10, 2) NULL,
	[dist_guar_ot_hr] [decimal](10, 2) NULL,
	[dist_guar_rate] [decimal](18, 0) NULL,
	[base_salary] [decimal](10, 2) NULL,
	[series_code] [varchar](8) NULL,
	[location_code] [varchar](8) NULL,
	[set_code] [varchar](8) NULL,
	[insurance_code] [varchar](8) NULL,
	[free_field_code] [varchar](8) NULL,
	[free_field_code2] [varchar](8) NULL,
	[free_field_code3] [varchar](8) NULL,
	[free_field_code4] [varchar](8) NULL,
	[free_field_code5] [varchar](8) NULL,
	[free_field_code6] [varchar](8) NULL,
	[free_field_code7] [varchar](8) NULL,
	[free_field_code8] [varchar](8) NULL,
	[address_style_id] [varchar](4) NULL,
	[product_master] [varchar](10) NULL,
	[product_id] [varchar](10) NULL,
	[internal_id] [varchar](20) NULL,
	[version_number] [decimal](4, 0) NULL,
	[cast_member_num] [decimal](4, 0) NULL,
	[wgacontract_code] [varchar](8) NULL,
	[direct_deposit] [varchar](1) NULL,
	[dd_delivery_meth] [varchar](1) NULL,
	[use_gst] [varchar](1) NULL,
	[fee_schedule] [varchar](10) NULL,
	[otp_exempt] [varchar](1) NULL,
	[overtime_exempt] [varchar](1) NULL,
	[member_type] [varchar](2) NULL,
	[employee_type] [varchar](4) NULL,
	[id_number] [varchar](10) NULL,
	[vcom_wbselement] [varchar](30) NULL,
	[vcom_costcenter] [varchar](30) NULL,
	[vcom_string1] [varchar](30) NULL,
	[vcom_string2] [varchar](30) NULL,
	[status_code] [varchar](2) NULL,
	[benefit_status] [varchar](2) NULL,
	[p45_job_name] [varchar](10) NULL,
	[site_code] [varchar](10) NULL,
	[building_code] [varchar](10) NULL,
	[employee_status] [varchar](2) NULL,
	[user_string_1] [varchar](30) NULL,
	[user_string_2] [varchar](30) NULL,
	[user_date_1] [varchar](10) NULL,
	[user_date_2] [varchar](10) NULL,
	[user_text_1] [varchar](max) NULL,
	[user_text_2] [varchar](max) NULL,
	[special_options] [varchar](10) NULL,
	[entry_login_name] [varchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [varchar](5) NULL,
	[in_use] [decimal](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[dirdist]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[dirdist](
	[check_sequence] [numeric](8, 0) NULL,
	[account_type] [nvarchar](1) NULL,
	[deposit_amount] [numeric](10, 2) NULL,
	[dfi_account_num] [nvarchar](17) NULL,
	[aba_number] [numeric](9, 0) NULL,
	[dd_account_num] [nvarchar](34) NULL,
	[dd_bank_code] [nvarchar](11) NULL,
	[bacs_random_val] [nvarchar](4) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY]

GO
/****** Object:  Table [dbo].[empdd]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[empdd](
	[ssn] [varchar](11) NULL,
	[aba_number] [numeric](9, 0) NULL,
	[dfi_account_num] [varchar](20) NULL,
	[activation_date] [varchar](10) NULL,
	[expiration_date] [varchar](10) NULL,
	[production_comp] [numeric](4, 0) NULL,
	[project_number] [numeric](4, 0) NULL,
	[direct_deposit] [varchar](1) NULL,
	[dd_delivery_meth] [varchar](1) NULL,
	[pay_code] [varchar](8) NULL,
	[account_type] [varchar](1) NULL,
	[flat_amount] [numeric](10, 2) NULL,
	[rate] [numeric](18, 0) NULL,
	[payroll_company] [varchar](4) NULL,
	[deal_memo_number] [numeric](5, 0) NULL,
	[for_corps] [varchar](1) NULL,
	[tax_id_number] [varchar](10) NULL,
	[producer_number] [numeric](4, 0) NULL,
	[dd_account_num] [varchar](34) NULL,
	[dd_bank_code] [varchar](11) NULL,
	[account_name] [varchar](28) NULL,
	[building_soc_ref] [varchar](35) NULL,
	[special_options] [varchar](10) NULL,
	[entry_login_name] [varchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [varchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[empi9]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[empi9](
	[ssn] [nvarchar](11) NULL,
	[production_comp] [numeric](4, 0) NULL,
	[i9_status] [nvarchar](2) NULL,
	[i9_date] [nvarchar](10) NULL,
	[i9_end_date] [nvarchar](10) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY]

GO
/****** Object:  Table [dbo].[employee]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[employee](
	[ssn] [varchar](11) NULL,
	[name] [varchar](102) NULL,
	[address_line_1] [varchar](50) NULL,
	[address_line_2] [varchar](50) NULL,
	[address_line_3] [varchar](30) NULL,
	[address_line_4] [varchar](30) NULL,
	[city] [varchar](50) NULL,
	[state] [varchar](2) NULL,
	[zip_code] [varchar](10) NULL,
	[resident_county] [varchar](4) NULL,
	[tax_county] [varchar](4) NULL,
	[country_code] [varchar](2) NULL,
	[foreign_province] [varchar](30) NULL,
	[phone_number] [varchar](20) NULL,
	[mobile_phone] [varchar](20) NULL,
	[comments] [varchar](max) NULL,
	[over_payment] [numeric](10, 2) NULL,
	[overpay_history] [varchar](max) NULL,
	[birth_date] [varchar](10) NULL,
	[home_country] [varchar](2) NULL,
	[home_state] [varchar](2) NULL,
	[home_city] [varchar](2) NULL,
	[home_sub_div_typ] [varchar](4) NULL,
	[home_sub_div_cod] [varchar](10) NULL,
	[lock_out] [varchar](1) NULL,
	[marital_status] [varchar](1) NULL,
	[sex] [varchar](1) NULL,
	[ethnic_code] [varchar](2) NULL,
	[last_dealmemo] [numeric](5, 0) NULL,
	[last_address] [numeric](4, 0) NULL,
	[direct_deposit] [varchar](1) NULL,
	[dd_delivery_meth] [varchar](1) NULL,
	[date_i9_received] [varchar](10) NULL,
	[i9_end_date] [varchar](10) NULL,
	[indemnification] [varchar](10) NULL,
	[lock_exemptions] [varchar](1) NULL,
	[tax_id_number] [varchar](10) NULL,
	[agent_number] [numeric](8, 0) NULL,
	[address_number] [numeric](4, 0) NULL,
	[last_name_change] [varchar](10) NULL,
	[bal_fwd_overpay] [numeric](10, 2) NULL,
	[internal_overpay] [numeric](10, 2) NULL,
	[bal_fwd_iover] [numeric](10, 2) NULL,
	[last_name] [varchar](50) NULL,
	[first_name] [varchar](50) NULL,
	[middle_initial] [varchar](2) NULL,
	[title] [varchar](4) NULL,
	[w2_name] [varchar](30) NULL,
	[w2_address_1] [varchar](30) NULL,
	[w2_address_2] [varchar](30) NULL,
	[w2_address_3] [varchar](30) NULL,
	[w2_address_4] [varchar](30) NULL,
	[w2_city] [varchar](20) NULL,
	[w2_county_code] [varchar](4) NULL,
	[w2_state] [varchar](2) NULL,
	[w2_zip_code] [varchar](10) NULL,
	[w2_country] [varchar](2) NULL,
	[i9_status] [varchar](2) NULL,
	[tax_as_resident] [varchar](1) NULL,
	[gst_number] [varchar](15) NULL,
	[date_gst_entered] [varchar](10) NULL,
	[deduct_gst] [varchar](1) NULL,
	[gst_year_end] [varchar](10) NULL,
	[last_addr_change] [varchar](10) NULL,
	[resident_status] [varchar](2) NULL,
	[deceased] [varchar](1) NULL,
	[qst_number] [varchar](15) NULL,
	[hr_remark] [varchar](max) NULL,
	[address_style_id] [varchar](4) NULL,
	[dir_dep_number] [varchar](6) NULL,
	[hst_number] [varchar](15) NULL,
	[last_payment] [varchar](10) NULL,
	[last_commgpay] [numeric](4, 0) NULL,
	[last_garnish] [numeric](4, 0) NULL,
	[middle_name] [varchar](30) NULL,
	[oth_tax_id] [varchar](11) NULL,
	[employee_id_num] [varchar](11) NULL,
	[employee_id_type] [varchar](2) NULL,
	[fake_ein] [varchar](1) NULL,
	[valid_ein_status] [varchar](1) NULL,
	[mm_letter_sent] [varchar](10) NULL,
	[mm_letter_number] [numeric](1, 0) NULL,
	[dirdep_schedule] [varchar](1) NULL,
	[name_suffix] [varchar](4) NULL,
	[verified_date] [varchar](10) NULL,
	[verified_by] [varchar](8) NULL,
	[email_address] [varchar](100) NULL,
	[original_ssn] [varchar](11) NULL,
	[ssn_change_date] [varchar](10) NULL,
	[attribute] [varchar](10) NULL,
	[separated_vet] [varchar](1) NULL,
	[discharge_date] [varchar](10) NULL,
	[passport_number] [varchar](45) NULL,
	[passport_expiry] [varchar](10) NULL,
	[nationality] [varchar](20) NULL,
	[country_of_res] [varchar](2) NULL,
	[expat_status] [varchar](1) NULL,
	[eea_citizen] [varchar](1) NULL,
	[partner_ssn] [varchar](11) NULL,
	[partner_last] [varchar](30) NULL,
	[partner_first] [varchar](30) NULL,
	[partner_initial] [varchar](1) NULL,
	[partner_middle] [varchar](30) NULL,
	[special_options] [varchar](10) NULL,
	[entry_login_name] [varchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [varchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[emptax]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[emptax](
	[ssn] [nvarchar](11) NULL,
	[pay_code] [nvarchar](8) NULL,
	[payroll_company] [nvarchar](4) NULL,
	[production_comp] [numeric](4, 0) NULL,
	[project_number] [numeric](4, 0) NULL,
	[deal_memo_number] [numeric](5, 0) NULL,
	[rcvd_state_form] [nvarchar](1) NULL,
	[added_amount] [numeric](10, 2) NULL,
	[added_percent] [numeric](18, 0) NULL,
	[exemptions] [numeric](3, 0) NULL,
	[override_amount] [numeric](10, 2) NULL,
	[override_percent] [numeric](18, 0) NULL,
	[exemption_amount] [numeric](10, 2) NULL,
	[override_exempt] [nvarchar](1) NULL,
	[remarks] [nvarchar](max) NULL,
	[override_status] [nvarchar](1) NULL,
	[spouse_works] [nvarchar](1) NULL,
	[basis_type] [nvarchar](6) NULL,
	[amount_frequency] [nvarchar](2) NULL,
	[corp_or_indiv] [nvarchar](1) NULL,
	[remaining_bal] [numeric](10, 2) NULL,
	[deduct_from_bal] [nvarchar](1) NULL,
	[lmt_limit_on] [nvarchar](1) NULL,
	[lmt_amount] [numeric](10, 2) NULL,
	[lmt_frequency] [nvarchar](2) NULL,
	[lmt_use_day] [nvarchar](1) NULL,
	[lmt_1st_day] [numeric](2, 0) NULL,
	[start_eff_date] [nvarchar](10) NULL,
	[end_eff_date] [nvarchar](10) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
/****** Object:  Table [dbo].[garnish]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[garnish](
	[ssn] [nvarchar](11) NULL,
	[tax_id_number] [nvarchar](10) NULL,
	[pay_code] [nvarchar](8) NULL,
	[basis_type] [nvarchar](6) NULL,
	[garn_priority] [numeric](2, 0) NULL,
	[garnish_amount] [numeric](10, 2) NULL,
	[limit_amount] [numeric](10, 2) NULL,
	[limit_frequency] [nvarchar](2) NULL,
	[min_limit_amount] [numeric](10, 2) NULL,
	[allow_percent] [numeric](5, 2) NULL,
	[weekly_exemption] [numeric](10, 2) NULL,
	[add_weekly_exm] [numeric](10, 2) NULL,
	[max_total_pcnt] [numeric](5, 2) NULL,
	[deduct_from_bal] [nvarchar](1) NULL,
	[remaining_gbal] [numeric](10, 2) NULL,
	[comments] [nvarchar](max) NULL,
	[vendor_id] [nvarchar](10) NULL,
	[release_code] [nvarchar](2) NULL,
	[release_date] [nvarchar](10) NULL,
	[case_number] [nvarchar](60) NULL,
	[effective_date] [nvarchar](10) NULL,
	[ending_date] [nvarchar](10) NULL,
	[production_comp] [numeric](4, 0) NULL,
	[producer_number] [numeric](4, 0) NULL,
	[client_number] [numeric](4, 0) NULL,
	[payroll_company] [nvarchar](4) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
/****** Object:  Table [dbo].[htgpdju]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[htgpdju](
	[production_comp] [numeric](4, 0) NULL,
	[hju_proj_pj_prdco] [numeric](4, 0) NULL,
	[hju_proj_pj_num] [numeric](4, 0) NULL,
	[htg_contract_id] [nvarchar](20) NULL,
	[union_id] [nvarchar](6) NULL,
	[effective_date] [varchar](10) NULL,
	[expiration_date] [varchar](10) NULL,
	[valid] [nvarchar](1) NULL,
	[comments] [nvarchar](max) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[invchrg]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[invchrg](
	[invoice_number] [numeric](10, 0) NULL,
	[pay_code] [nvarchar](8) NULL,
	[description] [nvarchar](40) NULL,
	[rate_description] [nvarchar](40) NULL,
	[charge_amount] [numeric](10, 2) NULL,
	[account_number] [nvarchar](26) NULL,
	[series_code] [nvarchar](8) NULL,
	[location_code] [nvarchar](8) NULL,
	[set_code] [nvarchar](8) NULL,
	[insurance_code] [nvarchar](8) NULL,
	[free_field_code] [nvarchar](8) NULL,
	[free_field_code2] [nvarchar](8) NULL,
	[free_field_code3] [nvarchar](8) NULL,
	[free_field_code4] [nvarchar](8) NULL,
	[free_field_code5] [nvarchar](8) NULL,
	[free_field_code6] [nvarchar](8) NULL,
	[free_field_code7] [nvarchar](8) NULL,
	[free_field_code8] [nvarchar](8) NULL,
	[episode_id] [nvarchar](8) NULL,
	[date_calculated] [varchar](10) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[invoice]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[invoice](
	[invoice_number] [numeric](10, 0) NULL,
	[i_proj_pj_prdco] [numeric](4, 0) NULL,
	[i_proj_pj_num] [numeric](4, 0) NULL,
	[invoice_type] [nvarchar](1) NULL,
	[system_location] [nvarchar](10) NULL,
	[inv_form_code] [nvarchar](4) NULL,
	[payroll_company] [nvarchar](4) NULL,
	[profit_center] [nvarchar](4) NULL,
	[work_country] [nvarchar](2) NULL,
	[work_state] [nvarchar](2) NULL,
	[work_county] [nvarchar](4) NULL,
	[work_city] [nvarchar](2) NULL,
	[on_location] [nvarchar](1) NULL,
	[pay_date] [nvarchar](10) NULL,
	[pay_year] [numeric](4, 0) NULL,
	[pay_week] [numeric](2, 0) NULL,
	[pay_month] [numeric](2, 0) NULL,
	[is_final_pr_4_yr] [nvarchar](1) NULL,
	[eyu_submission] [nvarchar](1) NULL,
	[week_ending_date] [nvarchar](10) NULL,
	[invoice_date] [nvarchar](10) NULL,
	[invoice_total] [numeric](10, 2) NULL,
	[bank_code] [nvarchar](4) NULL,
	[charge_descript] [nvarchar](50) NULL,
	[date_posted] [nvarchar](10) NULL,
	[time_posted] [nvarchar](5) NULL,
	[approved] [nvarchar](1) NULL,
	[print_priority] [numeric](2, 0) NULL,
	[combine_checks] [nvarchar](1) NULL,
	[reimburse_only] [nvarchar](1) NULL,
	[remarks] [nvarchar](max) NULL,
	[handling_type] [nvarchar](2) NULL,
	[interface_status] [nvarchar](1) NULL,
	[posted_to_ar] [nvarchar](10) NULL,
	[exported_to_ar] [nvarchar](10) NULL,
	[reference_inv] [numeric](8, 0) NULL,
	[separate_checks] [nvarchar](1) NULL,
	[session_date] [nvarchar](10) NULL,
	[invoice_memo] [nvarchar](max) NULL,
	[approved_by] [nvarchar](8) NULL,
	[date_approved] [nvarchar](10) NULL,
	[tax_schedule] [nvarchar](1) NULL,
	[pen_schedule] [nvarchar](1) NULL,
	[wci_schedule] [nvarchar](1) NULL,
	[wkd_schedule] [nvarchar](1) NULL,
	[grn_schedule] [nvarchar](1) NULL,
	[fwc_schedule] [nvarchar](1) NULL,
	[empr_of_record] [nvarchar](1) NULL,
	[dont_comp_deds] [nvarchar](1) NULL,
	[check_desc] [nvarchar](40) NULL,
	[market_type] [nvarchar](2) NULL,
	[run_number] [numeric](2, 0) NULL,
	[product_master] [nvarchar](10) NULL,
	[product_id] [nvarchar](10) NULL,
	[posted_to_ap] [nvarchar](10) NULL,
	[exported_to_ap] [nvarchar](10) NULL,
	[i_cmu_cmu_cmv_cmv_cmr] [nvarchar](20) NULL,
	[i_cmu_cmu_cmv_cmv_num] [numeric](4, 0) NULL,
	[i_cmu_cmu_cycl] [numeric](4, 0) NULL,
	[po_number] [nvarchar](20) NULL,
	[union_id] [nvarchar](6) NULL,
	[pr_cost_percent] [numeric](5, 2) NULL,
	[pen_cost_percent] [numeric](5, 2) NULL,
	[handling_percent] [numeric](5, 2) NULL,
	[handling_flat] [numeric](10, 2) NULL,
	[hold_cycle_num] [numeric](4, 0) NULL,
	[fax_rtn_receipt] [nvarchar](max) NULL,
	[master_invoice] [numeric](8, 0) NULL,
	[invoice_due_date] [nvarchar](10) NULL,
	[checks_due_date] [nvarchar](10) NULL,
	[use_weeks_num] [numeric](4, 0) NULL,
	[old_estimate_num] [numeric](6, 0) NULL,
	[client_job_num] [nvarchar](20) NULL,
	[date_of_printing] [nvarchar](10) NULL,
	[client_print_dt] [nvarchar](10) NULL,
	[i_cmu2_cmu_cmv_cmv_cmr] [nvarchar](20) NULL,
	[i_cmu2_cmu_cmv_cmv_num] [numeric](4, 0) NULL,
	[i_cmu2_cmu_cycl] [numeric](4, 0) NULL,
	[division_code] [nvarchar](4) NULL,
	[show_number] [numeric](2, 0) NULL,
	[show_name] [nvarchar](40) NULL,
	[show_date] [nvarchar](10) NULL,
	[show_times] [numeric](2, 0) NULL,
	[union_office_cty] [nvarchar](20) NULL,
	[union_office_st] [nvarchar](2) NULL,
	[estimate_number] [nvarchar](12) NULL,
	[use_weeks_num2] [numeric](4, 0) NULL,
	[show_number2] [numeric](2, 0) NULL,
	[season_code] [nvarchar](4) NULL,
	[alt_clnt_name] [nvarchar](40) NULL,
	[process_office] [nvarchar](4) NULL,
	[on_site_checks] [nvarchar](1) NULL,
	[wrk_sub_div_type] [nvarchar](4) NULL,
	[wrk_sub_div_code] [nvarchar](10) NULL,
	[related_invoice] [numeric](8, 0) NULL,
	[off_cycle_ach] [nvarchar](1) NULL,
	[special_options] [nvarchar](10) NULL,
	[entered_by_user] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
/****** Object:  Table [dbo].[permded]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[permded](
	[ssn] [nvarchar](11) NULL,
	[production_comp] [numeric](4, 0) NULL,
	[project_number] [numeric](4, 0) NULL,
	[pay_code] [nvarchar](20) NULL,
	[basis_type] [nvarchar](6) NULL,
	[unit_type] [nvarchar](1) NULL,
	[percent] [numeric](18, 0) NULL,
	[flat_amount] [numeric](10, 2) NULL,
	[date_added] [nvarchar](10) NULL,
	[remaining_bal] [numeric](10, 2) NULL,
	[deduct_from_bal] [nvarchar](1) NULL,
	[lmt_limit_on] [nvarchar](1) NULL,
	[lmt_amount] [numeric](10, 2) NULL,
	[lmt_frequency] [nvarchar](2) NULL,
	[lmt_use_day] [nvarchar](2) NULL,
	[lmt_1st_day] [numeric](2, 0) NULL,
	[deal_memo_number] [numeric](5, 0) NULL,
	[priority] [numeric](2, 0) NULL,
	[loan_number] [nvarchar](10) NULL,
	[orig_balance] [numeric](10, 2) NULL,
	[earnings_limit] [numeric](10, 2) NULL,
	[vendor_id] [nvarchar](10) NULL,
	[earnings_minimum] [numeric](10, 2) NULL,
	[expire_date] [nvarchar](10) NULL,
	[activation_date] [nvarchar](10) NULL,
	[union_id] [nvarchar](6) NULL,
	[geo_basis] [nvarchar](10) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL,
	[payroll_company] [nvarchar](4) NULL
) ON [PRIMARY]

GO
/****** Object:  Table [dbo].[project]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[project](
	[production_comp] [numeric](4, 0) NULL,
	[project_number] [numeric](4, 0) NULL,
	[title] [nvarchar](40) NULL,
	[fringe_table_id] [nvarchar](8) NULL,
	[agreement_number] [numeric](8, 0) NULL,
	[fee_schedule] [nvarchar](10) NULL,
	[inv_form_code] [nvarchar](4) NULL,
	[standard_reports] [nvarchar](40) NULL,
	[std_reports_text] [nvarchar](max) NULL,
	[fax_number] [nvarchar](20) NULL,
	[edit_reports] [nvarchar](40) NULL,
	[edit_reports_txt] [nvarchar](max) NULL,
	[fax_edit_reports] [nvarchar](1) NULL,
	[production_code] [nvarchar](6) NULL,
	[client_prod_num] [nvarchar](10) NULL,
	[last_episode_id] [numeric](8, 0) NULL,
	[production_type] [nvarchar](4) NULL,
	[market_remarks] [nvarchar](max) NULL,
	[handling_inst] [nvarchar](max) NULL,
	[data_entry_inst] [nvarchar](max) NULL,
	[ar_remarks] [nvarchar](max) NULL,
	[coord_remarks] [nvarchar](max) NULL,
	[type_of_service] [nvarchar](4) NULL,
	[pre_prod_date] [nvarchar](10) NULL,
	[photography_date] [nvarchar](10) NULL,
	[post_prod_date] [nvarchar](10) NULL,
	[completion_date] [nvarchar](10) NULL,
	[paymaster] [nvarchar](10) NULL,
	[payment_terms] [nvarchar](20) NULL,
	[attention] [nvarchar](30) NULL,
	[ar_contact] [nvarchar](102) NULL,
	[ar_phone_number] [nvarchar](20) NULL,
	[ar_fax_number] [nvarchar](20) NULL,
	[negative_pickup] [nvarchar](1) NULL,
	[studio] [nvarchar](30) NULL,
	[studio_city] [nvarchar](20) NULL,
	[shoot_location] [nvarchar](30) NULL,
	[advertiser] [nvarchar](30) NULL,
	[ad_agency] [nvarchar](30) NULL,
	[ad_product] [nvarchar](30) NULL,
	[picture_number] [nvarchar](30) NULL,
	[profit_center] [nvarchar](4) NULL,
	[account_mask] [nvarchar](26) NULL,
	[allow_payroll] [nvarchar](1) NULL,
	[accrue_vacation] [nvarchar](1) NULL,
	[accrue_holiday] [nvarchar](1) NULL,
	[accrue_vh_nonaff] [nvarchar](1) NULL,
	[require_days] [nvarchar](1) NULL,
	[collapse_ser] [nvarchar](1) NULL,
	[collapse_loc] [nvarchar](1) NULL,
	[collapse_set] [nvarchar](1) NULL,
	[collapse_ins] [nvarchar](1) NULL,
	[collapse_free] [nvarchar](1) NULL,
	[collapse_free2] [nvarchar](1) NULL,
	[collapse_free3] [nvarchar](1) NULL,
	[collapse_free4] [nvarchar](1) NULL,
	[collapse_free5] [nvarchar](1) NULL,
	[collapse_free6] [nvarchar](1) NULL,
	[collapse_free7] [nvarchar](1) NULL,
	[collapse_free8] [nvarchar](1) NULL,
	[collapse_dt_wrkd] [nvarchar](1) NULL,
	[must_key_ser] [nvarchar](1) NULL,
	[must_key_loc] [nvarchar](1) NULL,
	[must_key_set] [nvarchar](1) NULL,
	[must_key_ins] [nvarchar](1) NULL,
	[must_key_free] [nvarchar](1) NULL,
	[must_key_free2] [nvarchar](1) NULL,
	[must_key_free3] [nvarchar](1) NULL,
	[must_key_free4] [nvarchar](1) NULL,
	[must_key_free5] [nvarchar](1) NULL,
	[must_key_free6] [nvarchar](1) NULL,
	[must_key_free7] [nvarchar](1) NULL,
	[must_key_free8] [nvarchar](1) NULL,
	[must_key_dt_wrkd] [nvarchar](1) NULL,
	[must_key_account] [nvarchar](1) NULL,
	[series_digits] [numeric](1, 0) NULL,
	[location_digits] [numeric](1, 0) NULL,
	[set_digits] [numeric](1, 0) NULL,
	[ins_digits] [numeric](1, 0) NULL,
	[ff_digits] [numeric](1, 0) NULL,
	[ff2_digits] [numeric](1, 0) NULL,
	[ff3_digits] [numeric](1, 0) NULL,
	[ff4_digits] [numeric](1, 0) NULL,
	[use_rec_rate] [nvarchar](1) NULL,
	[afm_contract] [nvarchar](20) NULL,
	[budget_high_low] [nvarchar](1) NULL,
	[tier_code] [nvarchar](2) NULL,
	[project_length] [numeric](3, 0) NULL,
	[media_type] [nvarchar](2) NULL,
	[project_status] [nvarchar](2) NULL,
	[wci_self_only] [nvarchar](1) NULL,
	[allow_work_dues] [nvarchar](1) NULL,
	[check_desc] [nvarchar](40) NULL,
	[clntpay_code] [nvarchar](8) NULL,
	[reports_to] [nvarchar](8) NULL,
	[ar_cust_number] [nvarchar](8) NULL,
	[old_cust_number] [nvarchar](6) NULL,
	[new_cust_number] [nvarchar](6) NULL,
	[old_client] [numeric](6, 0) NULL,
	[old_job] [numeric](6, 0) NULL,
	[use_res_state] [nvarchar](1) NULL,
	[show_master_id] [nvarchar](8) NULL,
	[bank_code] [nvarchar](4) NULL,
	[must_key_episode] [nvarchar](1) NULL,
	[budget] [numeric](10, 2) NULL,
	[address_line_1] [nvarchar](50) NULL,
	[address_line_2] [nvarchar](50) NULL,
	[address_line_3] [nvarchar](30) NULL,
	[address_line_4] [nvarchar](30) NULL,
	[city] [nvarchar](20) NULL,
	[county_code] [nvarchar](4) NULL,
	[state] [nvarchar](2) NULL,
	[zip_code] [nvarchar](10) NULL,
	[phone_number] [nvarchar](20) NULL,
	[studio_type] [nvarchar](1) NULL,
	[combine_checks] [nvarchar](1) NULL,
	[resid_agreement] [numeric](6, 0) NULL,
	[pslone_agreement] [numeric](6, 0) NULL,
	[work_comp_policy] [nvarchar](20) NULL,
	[gen_liab_exp_dt] [nvarchar](10) NULL,
	[gen_liab_eff_dt] [nvarchar](10) NULL,
	[sales_type] [nvarchar](2) NULL,
	[episode_default] [nvarchar](1) NULL,
	[signatory_entity] [nvarchar](6) NULL,
	[native_currency] [nvarchar](2) NULL,
	[conversion_rate] [numeric](18, 0) NULL,
	[account_prefix] [nvarchar](20) NULL,
	[account_suffix] [nvarchar](20) NULL,
	[pr_cost_percent] [numeric](5, 2) NULL,
	[pen_cost_percent] [numeric](5, 2) NULL,
	[handling_percent] [numeric](5, 2) NULL,
	[handling_flat] [numeric](10, 2) NULL,
	[handling_freq] [nvarchar](2) NULL,
	[initial_market] [nvarchar](2) NULL,
	[pre_approved_by] [nvarchar](8) NULL,
	[pre_approved_dt] [nvarchar](10) NULL,
	[urgent_remarks] [nvarchar](max) NULL,
	[check_num_digits] [numeric](2, 0) NULL,
	[show_budget_code] [nvarchar](2) NULL,
	[interface_corps] [nvarchar](1) NULL,
	[stuff_checks] [nvarchar](1) NULL,
	[fox_backlot] [nvarchar](1) NULL,
	[collapse_episode] [nvarchar](1) NULL,
	[no_clps_ep_basis] [nvarchar](6) NULL,
	[box_rental_basis] [nvarchar](6) NULL,
	[supervisor_basis] [nvarchar](6) NULL,
	[supervisor_ovtyp] [nvarchar](2) NULL,
	[print_hours] [nvarchar](1) NULL,
	[direct_deposit] [nvarchar](1) NULL,
	[dd_delivery_meth] [nvarchar](1) NULL,
	[self_insured] [nvarchar](1) NULL,
	[print_prdco_name] [nvarchar](1) NULL,
	[sat_week_ending] [nvarchar](1) NULL,
	[normal_pay_day] [numeric](1, 0) NULL,
	[copy_episode_id] [nvarchar](2) NULL,
	[prnt_episode_num] [nvarchar](2) NULL,
	[charge_flat_rate] [nvarchar](1) NULL,
	[interface_accrue] [nvarchar](2) NULL,
	[gets_use_notice] [nvarchar](1) NULL,
	[email_address] [nvarchar](76) NULL,
	[requires_job_num] [nvarchar](1) NULL,
	[requires_po_num] [nvarchar](1) NULL,
	[requires_est_num] [nvarchar](1) NULL,
	[aicp_budget] [nvarchar](1) NULL,
	[shoot_days] [numeric](4, 0) NULL,
	[num_of_episodes] [numeric](4, 0) NULL,
	[distributor] [nvarchar](30) NULL,
	[compl_bond_cmpny] [nvarchar](30) NULL,
	[payroll_types] [nvarchar](30) NULL,
	[number_of_minors] [numeric](4, 0) NULL,
	[requires_trust] [nvarchar](1) NULL,
	[stunts_descript] [nvarchar](max) NULL,
	[foreign_location] [nvarchar](60) NULL,
	[date_of_qa] [nvarchar](10) NULL,
	[qa_login_name] [nvarchar](8) NULL,
	[approved_by] [nvarchar](8) NULL,
	[date_approved] [nvarchar](10) NULL,
	[psl_cost] [numeric](10, 2) NULL,
	[psl_terms] [nvarchar](30) NULL,
	[send_forms] [nvarchar](30) NULL,
	[date_forms_sent] [nvarchar](10) NULL,
	[deal_entry_rmks] [nvarchar](max) NULL,
	[division_code] [nvarchar](4) NULL,
	[union_office_cty] [nvarchar](20) NULL,
	[union_office_st] [nvarchar](2) NULL,
	[must_key_season] [nvarchar](1) NULL,
	[default_season] [nvarchar](4) NULL,
	[last_inv_date] [nvarchar](10) NULL,
	[print_std_rpts] [nvarchar](2) NULL,
	[billing_office] [nvarchar](4) NULL,
	[billing_company] [nvarchar](4) NULL,
	[print_location] [nvarchar](2) NULL,
	[dirdep_count] [numeric](4, 0) NULL,
	[dirdep_amount] [numeric](10, 2) NULL,
	[use_reciprocity] [nvarchar](1) NULL,
	[show_free_field] [nvarchar](1) NULL,
	[carry_to_next_yr] [nvarchar](1) NULL,
	[checks_signed] [nvarchar](1) NULL,
	[disney_studio_pr] [nvarchar](1) NULL,
	[incl_in_invwrks] [nvarchar](1) NULL,
	[always_ded_trust] [nvarchar](1) NULL,
	[arl_staff_pyrl] [nvarchar](1) NULL,
	[poet_output] [nvarchar](1) NULL,
	[wci_talent_dga] [nvarchar](1) NULL,
	[default_due_date] [nvarchar](1) NULL,
	[intf_size_limit] [numeric](6, 0) NULL,
	[comb_attachments] [nvarchar](1) NULL,
	[one_mail_per_inv] [nvarchar](1) NULL,
	[override_jbdsc] [nvarchar](1) NULL,
	[on_site_checks] [nvarchar](1) NULL,
	[auto_terminate] [nvarchar](1) NULL,
	[project_id] [numeric](9, 0) NULL,
	[otp_exempt] [nvarchar](1) NULL,
	[vcom_wbselement] [nvarchar](30) NULL,
	[vcom_costcenter] [nvarchar](30) NULL,
	[vcom_string1] [nvarchar](30) NULL,
	[vcom_string2] [nvarchar](30) NULL,
	[wrk_sub_div_type] [nvarchar](4) NULL,
	[wrk_sub_div_code] [nvarchar](10) NULL,
	[dept_table_id] [nvarchar](8) NULL,
	[garn_start_date] [nvarchar](10) NULL,
	[garnish_pay_freq] [nvarchar](2) NULL,
	[hazardous_actvty] [nvarchar](1) NULL,
	[req_vcom_coding] [nvarchar](1) NULL,
	[fill_wage_acct] [nvarchar](1) NULL,
	[stha_basis_type] [nvarchar](6) NULL,
	[swha_basis_type] [nvarchar](6) NULL,
	[show_dates_wrkd] [nvarchar](1) NULL,
	[show_vac_accrual] [nvarchar](1) NULL,
	[show_hol_accrual] [nvarchar](1) NULL,
	[show_sck_accrual] [nvarchar](1) NULL,
	[use_ccia_address] [nvarchar](1) NULL,
	[forty_hour_week] [nvarchar](1) NULL,
	[print_prenotes] [nvarchar](1) NULL,
	[loanout_tax_okay] [nvarchar](1) NULL,
	[calc_supp_wci] [nvarchar](1) NULL,
	[print_priority] [numeric](2, 0) NULL,
	[ser_report_width] [numeric](1, 0) NULL,
	[loc_report_width] [numeric](1, 0) NULL,
	[set_report_width] [numeric](1, 0) NULL,
	[ins_report_width] [numeric](1, 0) NULL,
	[ff1_report_width] [numeric](1, 0) NULL,
	[ff2_report_width] [numeric](1, 0) NULL,
	[ff3_report_width] [numeric](1, 0) NULL,
	[ff4_report_width] [numeric](1, 0) NULL,
	[labor_relations] [nvarchar](30) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
/****** Object:  Table [dbo].[ps_eor_tax_final]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[ps_eor_tax_final](
	[id] [bigint] IDENTITY(1,1) NOT NULL,
	[tc_row_number] [bigint] NULL,
	[Timecard_Header_Id] [bigint] NULL,
	[Occupation_Id] [bigint] NULL,
	[ssn] [varchar](12) NULL,
	[Tax_Type_Id] [bigint] NULL,
	[Amount_Calculated_On] [decimal](16, 2) NULL,
	[Amount] [decimal](16, 2) NULL,
	[state] [varchar](10) null 
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[tcdist]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[tcdist](
	[timecard_number] [decimal](8, 0) NULL,
	[pay_code] [varchar](8) NULL,
	[date_worked] [varchar](10) NULL,
	[unlimited_basis] [decimal](18, 2) NULL,
	[units] [decimal](10, 2) NULL,
	[rate] [decimal](18, 6) NULL,
	[distrib_amount] [decimal](18, 2) NULL,
	[account_number] [varchar](26) NULL,
	[production_code] [varchar](6) NULL,
	[series_code] [varchar](8) NULL,
	[location_code] [varchar](8) NULL,
	[set_code] [varchar](8) NULL,
	[insurance_code] [varchar](8) NULL,
	[free_field_code] [varchar](8) NULL,
	[free_field_code2] [varchar](8) NULL,
	[free_field_code3] [varchar](8) NULL,
	[free_field_code4] [varchar](8) NULL,
	[free_field_code5] [varchar](8) NULL,
	[free_field_code6] [varchar](8) NULL,
	[free_field_code7] [varchar](8) NULL,
	[free_field_code8] [varchar](8) NULL,
	[deal_memo_number] [decimal](5, 0) NULL,
	[episode_id] [varchar](8) NULL,
	[usage_type] [varchar](2) NULL,
	[usage_number] [decimal](4, 0) NULL,
	[occupation_code] [varchar](6) NULL,
	[wcomp_code] [varchar](4) NULL,
	[on_location] [varchar](1) NULL,
	[date_calculated] [varchar](10) NULL,
	[on_production] [varchar](1) NULL,
	[status] [varchar](2) NULL,
	[unit_type] [varchar](1) NULL,
	[union_id] [varchar](6) NULL,
	[work_schedule] [varchar](2) NULL,
	[supplemental] [varchar](1) NULL,
	[ufringe_line] [decimal](4, 0) NULL,
	[vendor_id] [varchar](10) NULL,
	[clc_sub_div_type] [varchar](4) NULL,
	[clc_sub_div_code] [varchar](10) NULL,
	[user_order] [decimal](5, 0) NULL,
	[in_use] [decimal](11, 0) NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[timecard]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[timecard](
	[timecard_number] [decimal](8, 0) NULL,
	[htg_timecard_num] [varchar](22) NULL,
	[verify_flag] [varchar](1) NULL,
	[tc_proj_pj_prdco] [decimal](4, 0) NULL,
	[tc_proj_pj_num] [decimal](4, 0) NULL,
	[invoice_number] [decimal](10, 0) NULL,
	[batch_number] [decimal](8, 0) NULL,
	[check_sequence] [decimal](8, 0) NULL,
	[ssn] [varchar](11) NULL,
	[tax_id_number] [varchar](10) NULL,
	[cl_employer_id] [varchar](10) NULL,
	[pay_frequency] [varchar](2) NULL,
	[work_country] [varchar](2) NULL,
	[work_state] [varchar](2) NULL,
	[work_county] [varchar](4) NULL,
	[work_city] [varchar](2) NULL,
	[dates_worked] [varchar](30) NULL,
	[total_days] [decimal](3, 0) NULL,
	[strght_time_days] [decimal](3, 0) NULL,
	[gross] [decimal](10, 2) NULL,
	[calculate_wci] [varchar](1) NULL,
	[pension_only] [varchar](1) NULL,
	[zero_check] [varchar](1) NULL,
	[combine_on_check] [varchar](1) NULL,
	[on_camera] [varchar](1) NULL,
	[description] [varchar](50) NULL,
	[extension_number] [decimal](4, 0) NULL,
	[reverses_tc] [decimal](8, 0) NULL,
	[reversed_by_tc] [decimal](8, 0) NULL,
	[posted_to_inv] [varchar](10) NULL,
	[week_ending_date] [varchar](10) NULL,
	[effective_date] [varchar](10) NULL,
	[limit_date] [varchar](10) NULL,
	[p45_sequence] [decimal](8, 0) NULL,
	[pay_date] [varchar](10) NULL,
	[pay_year] [decimal](4, 0) NULL,
	[pay_week] [decimal](2, 0) NULL,
	[pay_month] [decimal](2, 0) NULL,
	[empr_pays_pen] [varchar](1) NULL,
	[adjustment_type] [varchar](2) NULL,
	[adjustments_done] [decimal](4, 0) NULL,
	[replaces_tc] [decimal](8, 0) NULL,
	[calculation_seq] [decimal](8, 0) NULL,
	[replaced_by_tc] [decimal](8, 0) NULL,
	[gst_number] [varchar](15) NULL,
	[companion_tc_num] [decimal](8, 0) NULL,
	[number_of_spots] [decimal](4, 0) NULL,
	[tc_cmu_cmu_cmv_cmv_cmr] [varchar](20) NULL,
	[tc_cmu_cmu_cmv_cmv_num] [decimal](4, 0) NULL,
	[tc_cmu_cmu_cycl] [decimal](4, 0) NULL,
	[tc_rprd_rsp_mast] [varchar](10) NULL,
	[tc_rprd_rsp_id] [varchar](10) NULL,
	[wgacontract_code] [varchar](8) NULL,
	[rate_group] [decimal](2, 0) NULL,
	[cast_member_num] [decimal](4, 0) NULL,
	[resident_city] [varchar](2) NULL,
	[resident_county] [varchar](4) NULL,
	[resident_state] [varchar](2) NULL,
	[resident_country] [varchar](2) NULL,
	[resident_status] [varchar](2) NULL,
	[is_a_prenote] [varchar](1) NULL,
	[afm_contract_id] [varchar](20) NULL,
	[corp_status] [varchar](2) NULL,
	[foreign_corp] [varchar](2) NULL,
	[sub_div_type] [varchar](4) NULL,
	[res_sub_div_code] [varchar](10) NULL,
	[wrk_sub_div_code] [varchar](10) NULL,
	[currency_code] [varchar](2) NULL,
	[currate_sequence] [decimal](8, 0) NULL,
	[entry_login_name] [varchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [varchar](5) NULL,
	[in_use] [decimal](11, 0) NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[timecard_final]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[timecard_final](
	[tc_row_number] [bigint] IDENTITY(5000,1) NOT NULL,
	[timecard_number_seq] [int] NULL,
	[timecard_number] [decimal](8, 0) NULL,
	[htg_timecard_num] [varchar](22) NULL,
	[verify_flag] [varchar](1) NULL,
	[tc_proj_pj_prdco] [decimal](4, 0) NULL,
	[tc_proj_pj_num] [decimal](4, 0) NULL,
	[invoice_number] [decimal](10, 0) NULL,
	[batch_number] [decimal](8, 0) NULL,
	[check_sequence] [decimal](8, 0) NULL,
	[ssn] [varchar](11) NULL,
	[tax_id_number] [varchar](10) NULL,
	[cl_employer_id] [varchar](10) NULL,
	[pay_frequency] [varchar](2) NULL,
	[work_country] [varchar](2) NULL,
	[work_state] [varchar](2) NULL,
	[work_county] [varchar](4) NULL,
	[work_city] [varchar](2) NULL,
	[dates_worked] [varchar](30) NULL,
	[total_days] [decimal](3, 0) NULL,
	[strght_time_days] [decimal](3, 0) NULL,
	[gross] [decimal](10, 2) NULL,
	[calculate_wci] [varchar](1) NULL,
	[pension_only] [varchar](1) NULL,
	[zero_check] [varchar](1) NULL,
	[combine_on_check] [varchar](1) NULL,
	[on_camera] [varchar](1) NULL,
	[description] [varchar](50) NULL,
	[extension_number] [decimal](4, 0) NULL,
	[reverses_tc] [decimal](8, 0) NULL,
	[reversed_by_tc] [decimal](8, 0) NULL,
	[posted_to_inv] [varchar](10) NULL,
	[week_ending_date] [varchar](10) NULL,
	[effective_date] [varchar](10) NULL,
	[limit_date] [varchar](10) NULL,
	[p45_sequence] [decimal](8, 0) NULL,
	[pay_date] [varchar](10) NULL,
	[pay_year] [decimal](4, 0) NULL,
	[pay_week] [decimal](2, 0) NULL,
	[pay_month] [decimal](2, 0) NULL,
	[empr_pays_pen] [varchar](1) NULL,
	[adjustment_type] [varchar](2) NULL,
	[adjustments_done] [decimal](4, 0) NULL,
	[replaces_tc] [decimal](8, 0) NULL,
	[calculation_seq] [decimal](8, 0) NULL,
	[replaced_by_tc] [decimal](8, 0) NULL,
	[gst_number] [varchar](15) NULL,
	[companion_tc_num] [decimal](8, 0) NULL,
	[number_of_spots] [decimal](4, 0) NULL,
	[tc_cmu_cmu_cmv_cmv_cmr] [varchar](20) NULL,
	[tc_cmu_cmu_cmv_cmv_num] [decimal](4, 0) NULL,
	[tc_cmu_cmu_cycl] [decimal](4, 0) NULL,
	[tc_rprd_rsp_mast] [varchar](10) NULL,
	[tc_rprd_rsp_id] [varchar](10) NULL,
	[wgacontract_code] [varchar](8) NULL,
	[rate_group] [decimal](2, 0) NULL,
	[cast_member_num] [decimal](4, 0) NULL,
	[resident_city] [varchar](2) NULL,
	[resident_county] [varchar](4) NULL,
	[resident_state] [varchar](2) NULL,
	[resident_country] [varchar](2) NULL,
	[resident_status] [varchar](2) NULL,
	[is_a_prenote] [varchar](1) NULL,
	[afm_contract_id] [varchar](20) NULL,
	[corp_status] [varchar](2) NULL,
	[foreign_corp] [varchar](2) NULL,
	[sub_div_type] [varchar](4) NULL,
	[res_sub_div_code] [varchar](10) NULL,
	[wrk_sub_div_code] [varchar](10) NULL,
	[currency_code] [varchar](2) NULL,
	[currate_sequence] [decimal](8, 0) NULL,
	[entry_login_name] [varchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [varchar](5) NULL,
	[in_use] [decimal](11, 0) NULL,
	[Occupation_Id] [int] NULL,
	[actual_gross] [decimal](20, 6) NULL
) ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[unionagr]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[unionagr](
	[production_comp] [numeric](4, 0) NULL,
	[ua_proj_pj_prdco] [numeric](4, 0) NULL,
	[ua_proj_pj_num] [numeric](4, 0) NULL,
	[assume_type] [nvarchar](10) NULL,
	[union_id] [nvarchar](6) NULL,
	[client_signator] [nvarchar](1) NULL,
	[comments] [nvarchar](max) NULL,
	[date_sent] [varchar](10) NULL,
	[date_received] [varchar](10) NULL,
	[memorandum_used] [nvarchar](1) NULL,
	[group_id] [nvarchar](8) NULL,
	[contract_id] [nvarchar](10) NULL,
	[studio_type] [nvarchar](1) NULL,
	[fringe_cat] [nvarchar](4) NULL,
	[valid] [nvarchar](1) NULL,
	[entity_id] [nvarchar](6) NULL,
	[signator_code] [nvarchar](6) NULL,
	[signator_number] [nvarchar](20) NULL,
	[signator_name] [nvarchar](40) NULL,
	[sig_request_sent] [varchar](10) NULL,
	[con_letter_sent] [varchar](10) NULL,
	[con_letter_rcvd] [varchar](10) NULL,
	[sig_letter_sent] [varchar](10) NULL,
	[sig_letter_rcvd] [varchar](10) NULL,
	[sig_number_rcvd] [varchar](10) NULL,
	[effective_date] [varchar](10) NULL,
	[expiration_date] [varchar](10) NULL,
	[starting_year] [numeric](2, 0) NULL,
	[ending_year] [numeric](2, 0) NULL,
	[starting_episode] [nvarchar](8) NULL,
	[ending_episode] [nvarchar](8) NULL,
	[has_bond] [nvarchar](1) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO
SET ANSI_PADDING OFF
GO
/****** Object:  Table [dbo].[w4]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[w4](
	[ssn] [nvarchar](11) NULL,
	[payroll_company] [nvarchar](4) NULL,
	[production_comp] [numeric](4, 0) NULL,
	[marital_status] [nvarchar](1) NULL,
	[numb_of_exempts] [numeric](3, 0) NULL,
	[w4_on_file] [nvarchar](1) NULL,
	[hire_date] [nvarchar](10) NULL,
	[termination_date] [nvarchar](10) NULL,
	[ct_withhold_code] [nvarchar](1) NULL,
	[special_options] [nvarchar](10) NULL,
	[entry_login_name] [nvarchar](8) NULL,
	[date_entered] [nvarchar](10) NULL,
	[time_entered] [nvarchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY]

GO
/****** Object:  Table [dbo].[wageform]    Script Date: 6/2/2017 9:48:59 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING OFF
GO
CREATE TABLE [dbo].[wageform](
	[wf_dm_dm_ssn] [varchar](11) NULL,
	[wf_dm_dm_num] [numeric](5, 0) NULL,
	[state_code] [varchar](2) NULL,
	[receipt_status] [varchar](1) NULL,
	[receipt_date] [varchar](10) NULL,
	[special_options] [varchar](10) NULL,
	[entry_login_name] [varchar](8) NULL,
	[date_entered] [varchar](10) NULL,
	[time_entered] [varchar](5) NULL,
	[in_use] [numeric](11, 0) NULL
) ON [PRIMARY]


create table pragr
(	agreement_number numeric(8), 
	description varchar(40), 
	special_options varchar(10 ), 
	entry_login_name varchar(8 ), 
	date_entered nvarchar(10),
	time_entered nvarchar(5),
	in_use numeric(11)
)


 create table fringel 
 (	
	fringe_table_id varchar(8), 
	clearing_or_exp varchar(1), 
	starting_account varchar(26), 
	ending_account varchar(26), 
	fringe_account varchar(26), 
	collapse_emp varchar(1), 
	basis_type varchar(6), 
	pay_code varchar(8), 
	major_type varchar(2), 
	sub_type varchar(2), 
	sub_class varchar(4), 
	accrue varchar(1), 
	vac_or_hol varchar(1), 
	use_wage_account varchar(1), 
	override_ser varchar(1), 
	override_loc varchar(1), 
	override_set varchar(1), 
	override_ins varchar(1), 
	override_free varchar(1), 
	override_free2 varchar(1), 
	override_free3 varchar(1), 
	override_free4 varchar(1), 
	override_free5 varchar(1), 
	override_free6 varchar(1), 
	override_free7 varchar(1), 
	override_free8 varchar(1), 
	series_code varchar(8), 
	location_code varchar(8), 
	set_code varchar(8), 
	insurance_code varchar(8), 
	free_field_code varchar(8), 
	free_field_code2 varchar(8), 
	free_field_code3 varchar(8), 
	free_field_code4 varchar(8), 
	free_field_code5 varchar(8), 
	free_field_code6 varchar(8), 
	free_field_code7 varchar(8), 
	free_field_code8 varchar(8), 
	compute_type varchar(2), 
	union_id varchar(6), 
	work_state varchar(2), 
	res_state varchar(2), 
	work_country varchar(2), 
	res_country varchar(2), 
	match_series varchar(8), 
	match_location varchar(8), 
	match_set varchar(8), 
	match_insurance varchar(8), 
	match_free_fld1 varchar(8), 
	match_free_fld2 varchar(8), 
	match_free_fld3 varchar(8), 
	match_free_fld4 varchar(8), 
	match_free_fld5 varchar(8), 
	match_free_fld6 varchar(8), 
	match_free_fld7 varchar(8), 
	match_free_fld8 varchar(8), 
	start_date varchar(10), 
	end_date varchar(10), 
	special_options varchar(10), 
	entry_login_name varchar(8), 
	date_entered varchar(10), 
	time_entered varchar(5), 
	in_use numeric(11,0)
) 
	
	
create table fringet 
(	fringe_table_id varchar(8), 
	description varchar(30), 
	account_mask varchar(26), 
	collapse_fringe varchar(1), 
	summarize_by_cat varchar(1), 
	summarize_by_fng varchar(1), 
	col_clearing_ser varchar(1), 
	locked varchar(1), 
	remarks varchar(MAX), 
	next_table_id varchar(8), 
	special_options varchar(10), 
	entry_login_name varchar(8), 
	date_entered varchar(10), 
	time_entered varchar(5), 
	in_use NUMERIC(11,0)
);	

CREATE TABLE dbo.emp_ssn (
	id BIGINT IDENTITY(1,1) NOT NULL,
	ssn VARCHAR(10) NULL,
);

CREATE TABLE cc_occ_code_mapping
  (
     id          INT PRIMARY KEY IDENTITY (1, 1),
     occ_code    VARCHAR(20),
     cc_occ_code VARCHAR(20),
	 caps_job_title VARCHAR(200) NULL 
  );

CREATE TABLE cc_handling_fee_mapping
  (
     id          INT PRIMARY KEY IDENTITY (1, 1),
     fee_code    VARCHAR(20),
     cc_fee_code VARCHAR(20)
  );

CREATE TABLE cc_tax_code_mapping
  (
     id          INT IDENTITY (1, 1),
     description VARCHAR(200),     
     cc_tax_code VARCHAR(10)
  );

CREATE TABLE cc_payment_term_mapping
(
pay_term VARCHAR(50),
cc_pay_term VARCHAR(50)
);

CREATE TABLE cc_pay_type_mapping
  (
     id          INT PRIMARY KEY IDENTITY (1, 1),
     pay_type    VARCHAR(20),
     cc_pay_type VARCHAR(20)
  );
GO
SET ANSI_PADDING OFF
GO


ALTER TABLE Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project_Location 
ADD Psd_Code VARCHAR(6), Psd_Rate DECIMAL(10, 4);

ALTER TABLE Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Address 
ADD Psd_Code VARCHAR(6), Psd_Rate DECIMAL(10, 4);

ALTER TABLE Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Tax_Type 
ADD Psd_Code VARCHAR(6), Psd_Rate DECIMAL(10, 4);

UPDATE Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project
SET Credit_Terms = NULL 
WHERE Credit_Terms = ''