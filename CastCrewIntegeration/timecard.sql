SELECT DISTINCT tch.Timecard_Header_Id                       AS timecard_number,
                NULL                                         AS htg_timecard_num,
                'A'                                          AS verify_flag,
                inv.i_proj_pj_prdco                          AS tc_proj_pj_prdco,
                inv.i_proj_pj_num                            AS tc_proj_pj_num,
                inv.invoice_number,
                b.batch_number,
                NULL                                         AS check_sequence,-- need to check
                em.SSN,
                eoc.Fed_Id                                   AS tax_id_number,
                NULL                                         AS cl_employer_id, -- as per gary, keeping it null. we still need to verify
                eo.pay_frequency                             AS pay_frequency,
                cpl.Country                                  AS work_country,
                cpl.State                                    AS work_state,
                NULL                                         AS work_county,
                COALESCE(cpl.Zip, loc.Zip)                   AS work_city,
                NULL                                         AS dates_worked,-- update in next sub query
                NULL                                         AS total_days,-- update in next sub query
                NULL                                         AS strght_time_days,-- update in next sub query
                'Y'                                         AS calculate_wci,
                'N'                                          AS pension_only,
                'Y'                                          AS zero_check,
                'Y'                                          AS combine_on_check,
                'N'                                          AS on_camera,
                ''                                         AS description,                
                NULL                                         AS extension_number,
                NULL                                         AS reverses_tc,
                NULL                                         AS reversed_by_tc,
                Upper(Format(sheet.pay_date, 'dd-MMM-yyyy')) AS posted_to_inv,
                b.week_ending_date,
                Upper(Format(sheet.pay_date, 'dd-MMM-yyyy')) AS effective_date,
                Upper(Format(sheet.pay_date, 'dd-MMM-yyyy')) AS limit_date,
                NULL                                         AS p45_sequence,
                null AS pay_date,
                NULL                                         AS pay_year,
                NULL                                         AS pay_week,
                NULL                                         AS pay_month,
                'N'                                          AS empr_pays_pen,-- need to check
                NULL                                         AS adjustment_type, -- as per Gary.
                NULL                                         AS adjustments_done, -- need to check
                NULL                                         AS replaces_tc, -- need to check
                NULL                                         AS calculation_seq, -- need to check
                NULL                                         AS replaced_by_tc, -- need to check
                NULL                                         AS gst_number,
                NULL                                         AS companion_tc_num, -- need to check
                NULL                                         AS number_of_spots,
                NULL                                         AS tc_cmu_cmu_cmv_cmv_cmr, 
                NULL                                         AS tc_cmu_cmu_cmv_cmv_num,
                NULL                                         AS tc_cmu_cmu_cycl,
                NULL                                         AS tc_rprd_rsp_mast, -- as per gary
                NULL                                         AS tc_rprd_rsp_id, -- as per gary
                NULL                                         AS wgacontract_code, -- as per gary
                NULL                                         AS rate_group, -- as per gary. need to check
                NULL                                         AS cast_member_num,
                em.home_city                                         AS resident_city,
                NULL                                         AS resident_county,
                em.state                                         AS resident_state,
                em.home_country                                         AS resident_country,
                em.resident_status                                         AS resident_status,
                NULL                                         AS is_a_prenote,
                NULL                                         AS afm_contract_id,
                CASE WHEN eoc.Fed_Id IS NOT NULL THEN 'C' ELSE NULL END AS corp_status, -- need to check 
                NULL                                         AS foreign_corp,
                NULL                                         AS sub_div_type,
                NULL                                         AS res_sub_div_code,
                NULL                                         AS wrk_sub_div_code,
                'US'                                         AS currency_code,
                NULL                                         AS currate_sequence,
                'caps'                                       AS entry_login_name,
                Upper(Format(tch.Updated_On, 'MM/dd/yyyy'))  AS date_entered,
                Upper(Format(tch.Updated_On, 'hh:mm'))       AS time_entered,
                0                                            AS in_use
FROM   CapsPay.Tc_Timecard_Header tch
       INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
       INNER JOIN dbo.batch b ON b.batch_number = pb.Batch_Id
       INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
       INNER JOIN CapsPay.Eo_Eor_Employee eo ON eo.Eor_Employee_Id = sheet.Eor_Employee_Id
       INNER JOIN CapsPay.Eo_Eor_Employee_Master emast ON emast.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id
       INNER JOIN dbo.employee em ON Replace(em.ssn, '-', '') = emast.SSN
       LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp eoc ON eoc.Eor_Loan_Out_Corp_Id = eo.Eor_Loan_Out_Corp_Id
                                                     AND eoc.Is_Deleted = 0
       INNER JOIN dbo.invoice inv ON inv.invoice_number = b.invoice_number
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
       INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
       INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = cpl.Location_Id
WHERE  pb.Is_Deleted = 0
       AND tch.Is_Deleted = 0; 
