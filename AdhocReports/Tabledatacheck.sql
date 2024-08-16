USE Caps_Pay_Payroll_History;
----------Tablewithdata------------
SELECT t.name AS Tablewithdata,
       p.rows AS RowCounts
FROM sys.tables t
    INNER JOIN sys.partitions p
        ON t.object_id = p.object_id
WHERE t.name NOT LIKE 'dt%'
      AND t.is_ms_shipped = 0
      AND p.rows > 0
GROUP BY t.name,
         p.rows
ORDER BY t.name;
SELECT @@ROWCOUNT AS Tablewithdatacount;


----------Tablewithoutdata------------
SELECT t.name AS Tablewithoutdata,
       p.rows AS RowCounts
FROM sys.tables t
    INNER JOIN sys.partitions p
        ON t.object_id = p.object_id
WHERE t.name NOT LIKE 'dt%'
      AND t.name NOT LIKE 'zz%'
      AND t.is_ms_shipped = 0
      AND p.rows = 0
      AND t.name NOT IN ( 'Aa_Eor_Invoice_Num', 'API_Error_Log', 'API_Log', 'Audit_Trail', 'Cf_Wc_Code_Bkp',
                          'Cf_Wc_Code_New_Old_Id', 'Cf_Wc_State_Bkp', 'Cl_Client_History', 'Em_Employee_History',
                          'Em_Project_Employee_History', 'etc_occopation_group_code',
                          'Pool_Sick_Time_Accrual_Processed_Data_Repair',
                          'Pool_Sick_Time_Accrual_Processed_History_Data_Repair', 'Pr_Gtn_Invoice_Log',
                          'prodco_mapping_06_16_2017', 'Rp_Print_Audit', 'Schedule_Error_Log', 'Schedule_Job_Log',
                          'Sick_Time_Accrual_Caps_Weekly_Data_Repair', 'Sick_Time_Accrual_Processed_Data_Repair',
                          'Sick_Time_Accrual_Processed_History_Data_Repair',
                          'Sick_Time_Accrual_Processed_History_Data_Revised', 'Sick_Time_Audit', 'Tc_Htg_Log',
                          'temp_project_ids', 'tResultFinal', 'w2_static', 'w2_static_2016', 'zz_adjustment_pairs',
                          'zz_adjustment_pay_sheets_mult_psa', 'zz_adjustment_pay_sheets_with_adj_pc',
                          'zz_adjustment_skip_pay_sheets', 'zz_adjustment_tax_rows_before_pym_change',
                          'zz_adjustment_tax_rows_before_pym_change_004', 'zz_adjustment_voids_before_pym_change',
                          'zz_cost_group_details_dup_acct_type', 'zz_sick_time_history', 'zz_tax_dept_updates$',
                          'zz_tax_type_updates_070214', 'zz_temp_dup_occupation_1', 'zz_temp_dup_occupation_2',
                          'Zzz_02_Paydtl', 'zzz_ar', 'zzz_cl_client_cc_prodco_20170616',
                          'zzz_cl_client_cc_prodco_20170617', 'zzz_cl_project_cc_project_20170616',
                          'zzz_cl_project_cc_project_20170617', 'zzz_federal_tax_deposit_tmpTax_Error_tmpKeys',
                          'zzz_federal_tax_deposit_tmpTax_Error_tmpPSTax', 'zzz_mpip_fringe_data',
                          'zzz_ssnvs_results_code', 'zzz_tjcustbene', 'zzz_tjmastbene', 'zzz_tjsigntry', 'Zzz_Tmpchk',
                          'Zzz_Tmpkeys', 'Zzz_Tmpkeysps', 'Zzz_Tmppstax', 'Zzz_Tmpqtr', 'Zzz_Tmpsum', 'Zzz_Tmptax',
                          'Zzz_Tmptaxagg', 'zzz_vi_workdivmap', 'zzz_w2_ee_list', 'zzz_w2_export',
                          'zzz_w2_export_20150121_caps', 'zzz_w2_export_20150121_pallc', 'Rp_Category',
                          'Rp_Report_Category', 'Rp_Report_Column'
                        )
GROUP BY t.name,
         p.rows
ORDER BY t.name;

SELECT @@ROWCOUNT AS Tablewithoutdatacount;

----query to check the table

/*
	SELECT TOP 222
	       *
	FROM HIST.Ax_Work_Comp_Def
	*/


