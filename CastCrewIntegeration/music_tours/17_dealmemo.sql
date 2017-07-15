DELETE FROM dbo.dealmemo;

-- 14344

IF Object_id('tempdb..#zz_deal_memo') IS NOT NULL
  DROP TABLE #zz_deal_memo;

IF Object_id('tempdb..#zz_deal_memo_final') IS NOT NULL
  DROP TABLE #zz_deal_memo_final;

IF Object_id('tempdb..#zz_caps_occupations') IS NOT NULL
  DROP TABLE #zz_caps_occupations;

SELECT DISTINCT hso.Occ_Code,
                hso.Description
INTO   #zz_caps_occupations
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Gross tcg
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation eo ON eo.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = eo.Schedule_Occupation_Id
WHERE  tcg.Is_Deleted = 0
       AND tch.Is_Deleted = 0
       AND ig.Is_Deleted = 0
       AND sheet.Is_Deleted = 0
       AND ig.Is_Sent_To_Accounting = 1
       AND ig.Eor_Id = 3
       AND Year(ig.Pay_Date) IN ( 2017, 2016 ); 

--SELECT * FROM #zz_caps_occupations t1
--LEFT JOIN cc_occ_code_mapping t2 ON t1.Description = t2.caps_job_title
--WHERE t2.id IS NULL;
	  
SELECT DISTINCT emp.ssn,
                5000 + DENSE_RANK()
                  OVER(
                    Partition BY emp.ssn
                    ORDER BY cl.cc_prodco, cp.CC_Project, emp.ssn, hso.Occ_Code) AS deal_memo_number,-- Need to find 
                cl.cc_prodco                                                     AS production_comp,
                cp.cc_project                                                    AS project_number,
                cp.project_id                                                    AS projectId,
                NULL                                                             AS payroll_company,
                CASE
                  WHEN eoc.fed_id IS NOT NULL THEN Concat(Substring(eoc.fed_id, 0, 3), '-', Substring(eoc.fed_id, 3, Len(eoc.fed_id)))
                  ELSE NULL
                END AS tax_id_number,
                NULL                                                             AS agent_number,
                NULL                                                             AS address_number,
                'NONE'                                                           AS pension_union_id,
                'NONE'                                                           AS pen_contract_id,
                'NONE'                                                           AS vh_union_id,
                'NONE'                                                           AS vh_contract_id,
                'NONE'                                                           AS wkd_union_id,
                'NONE'                                                           AS wkd_contract_id,
                NULL                                                             AS htg_union_id,
                NULL                                                             AS htg_contract_id,
                t3.cc_occ_code                                                   AS occupation_code,
                LEFT(hso.Description, 40)                                                  AS job_description,
                NULL                                                             AS department_code,
                NULL                                                             AS hire_state,
                NULL                                                             AS hire_city,
                NULL                                                             AS htg_hire_state,
                NULL                                                             AS override_state,
                NULL                                                             AS aquisition_date,
                Upper(Format(eo.eor_hire_date, 'MM/dd/yyyy'))                    AS hire_date,
                NULL                                                             AS end_date,
                NULL                                                             AS termination_date,
                NULL                                                             AS termination_stat,
                NULL                                                             AS term_date_added,
                'A'                                                              AS work_schedule,
                eo.Pay_Frequency                                                 AS pay_frequency,
                NULL                                                             AS guarantee_pay,
                eo.Pay_Frequency                                                 AS guarantee_unit,
                NULL                                                             AS guarantee_st_hr,
                NULL                                                             AS guarantee_ot_hr,
                NULL                                                             AS guarantee_rate,
                NULL                                                             AS wage_account,
                NULL                                                             AS fringe_account,
                NULL                                                             AS normal_daily_hrs,
                NULL                                                             AS deal_description,
                NULL                                                             AS comments,
                ''                                                               AS wcomp_code,-- Need to add wcomp code 
                'N'                                                              AS self_insured,
                'N'                                                              AS accrue_vacation,
                'N'                                                              AS accrue_holiday,
                'B'                                                              AS worker_type,
                'N'                                                              AS allow_work_dues,
                NULL                                                             AS replaced_by_deal,
                NULL                                                             AS replaces_deal,
                NULL                                                             AS effective_date,
                NULL                                                             AS expiration_date,
                'Y'                                                              AS valid_deal_memo,
                NULL                                                             AS found_on_roster,
                NULL                                                             AS bal_fwd_acc_vac,
                NULL                                                             AS bal_fwd_acc_hol,
                NULL                                                             AS roe_flag,
                NULL                                                             AS laborer,
                NULL                                                             AS box_rental_date,
                NULL                                                             AS indian_status,
                NULL                                                             AS gst_number,
                NULL                                                             AS dist_guar_pay,
                NULL                                                             AS dist_guar_unit,
                NULL                                                             AS dist_guar_st_hr,
                NULL                                                             AS dist_guar_ot_hr,
                NULL                                                             AS dist_guar_rate,
                NULL                                                             AS base_salary,
                NULL                                                             AS series_code,
                NULL                                                             AS location_code,
                NULL                                                             AS set_code,
                NULL                                                             AS insurance_code,
                NULL                                                             AS free_field_code,
                NULL                                                             AS free_field_code2,
                NULL                                                             AS free_field_code3,
                NULL                                                             AS free_field_code4,
                NULL                                                             AS free_field_code5,
                NULL                                                             AS free_field_code6,
                NULL                                                             AS free_field_code7,
                NULL                                                             AS free_field_code8,
                NULL                                                             AS address_style_id,
                NULL                                                             AS product_master,
                NULL                                                             AS product_id,
                NULL                                                             AS internal_id,
                NULL                                                             AS version_number,
                NULL                                                             AS cast_member_num,
                NULL                                                             AS wgacontract_code,
                NULL                                                             AS direct_deposit,
                NULL                                                             AS dd_delivery_meth,
                'Y'                                                              AS use_gst,
                NULL                                                             AS fee_schedule,
                NULL                                                             AS otp_exempt,
                NULL                                                             AS overtime_exempt,
                NULL                                                             AS member_type,
                NULL                                                             AS employee_type,
                NULL                                                             AS id_number,
                NULL                                                             AS vcom_wbselement,
                NULL                                                             AS vcom_costcenter,
                NULL                                                             AS vcom_string1,
                NULL                                                             AS vcom_string2,
                NULL                                                             AS status_code,
                NULL                                                             AS benefit_status,
                NULL                                                             AS p45_job_name,
                NULL                                                             AS site_code,
                NULL                                                             AS building_code,
                NULL                                                             AS employee_status,
                NULL                                                             AS user_string_1,
                NULL                                                             AS user_string_2,
                NULL                                                             AS user_date_1,
                NULL                                                             AS user_date_2,
                NULL                                                             AS user_text_1,
                NULL                                                             AS user_text_2,
                NULL                                                             AS special_options,
                'caps'                                                           AS entry_login_name,
                Upper(Format(epe.Updated_On, 'MM/dd/yyyy'))                      AS date_entered,
                Upper(Format(epe.Updated_On, 'hh:mm'))                           AS time_entered,
                0                                                                AS in_use,
                eo.Eor_Employee_Id,
                hso.Schedule_Occupation_Id
INTO   #zz_deal_memo
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Project_Employee epe
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Employee em ON em.Employee_Id = epe.Employee_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Project_Id = epe.Project_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee eo ON eo.Eor_Employee_Id = em.Eor_Employee_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Master emast ON emast.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id
       INNER JOIN dbo.employee emp ON emast.SSN = Replace(emp.ssn, '-', '')
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation occ ON occ.Project_Employee_Id = epe.Project_Employee_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = occ.Schedule_Occupation_Id	 
	  INNER JOIN #zz_caps_occupations t1 ON t1.Description = hso.Description AND t1.Occ_Code = hso.Occ_Code 
       LEFT JOIN cc_occ_code_mapping t3 ON t3.occ_code = hso.Occ_Code
	  LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Loan_Out_Corp eoc WITH (Nolock) ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                                                   AND eoc.is_deleted = 0
WHERE  cl.Is_Deleted = 0
       AND cp.Is_Deleted = 0
       AND em.Is_Deleted = 0
       AND epe.Is_Deleted = 0
       AND eo.Is_Deleted = 0
       AND emast.Is_Deleted = 0
       AND eo.Is_Deleted = 0
       AND hso.Is_Deleted = 0
	  AND cl.Eor_Id = 3
	  AND eo.Eor_Id = 3
	  --AND emp.ssn = '194-56-4616'
       -- AND Len(hso.Occ_Code) < 6
       -- AND Len(hso.Description) <= 40
       -- AND cl.Client_Id = 9040;
       --AND cl.Client_Id IN ( 9927, 9243, 9472, 11273,
       --                      11789, 11591, 9925, 11039,
       --                      11325, 9041, 9270, 9187,
       --                      9359, 10135, 10229, 11715,
       --                      11716, 10688, 10788, 10940,
       --                      10422, 10322 )

UPDATE #zz_deal_memo
SET    hire_date = Upper(Format(t2.project_hire_date, 'MM/dd/yyyy'))
FROM   #zz_deal_memo t1
       INNER JOIN (SELECT t1.projectId,
                          tch.Eor_Employee_Id,
                          Min(tcg.Work_Start_Date) AS project_hire_date
                   FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Gross tcg
                          INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                          INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id					 
                          INNER JOIN #zz_deal_memo t1 ON t1.projectId = pb.Project_Id
                                                         AND t1.Eor_Employee_Id = tch.Eor_Employee_Id
                   GROUP  BY t1.projectId,
                             tch.Eor_Employee_Id) t2 ON t1.Eor_Employee_Id = t2.Eor_Employee_Id
                                                        AND t1.projectId = t2.projectId;

SELECT *, ROW_NUMBER()
         OVER(
           PARTITION BY production_comp, project_number, ssn, occupation_code
           ORDER BY production_comp, project_number, ssn, occupation_code) AS extra_row
INTO   #zz_deal_memo_final
FROM   #zz_deal_memo
-- WHERE  ssn = '194-56-4616'; 


DELETE FROM #zz_deal_memo_final
WHERE  extra_row > 1
;

DELETE FROM #zz_deal_memo_final
WHERE LEN(production_comp) > 4;


INSERT INTO dbo.dealmemo
            (ssn,
             deal_memo_number,
             production_comp,
             project_number,
             payroll_company,
             tax_id_number,
             agent_number,
             address_number,
             pension_union_id,
             pen_contract_id,
             vh_union_id,
             vh_contract_id,
             wkd_union_id,
             wkd_contract_id,
             htg_union_id,
             htg_contract_id,
             occupation_code,
             job_description,
             department_code,
             hire_state,
             hire_city,
             htg_hire_state,
             override_state,
             aquisition_date,
             hire_date,
             end_date,
             termination_date,
             termination_stat,
             term_date_added,
             work_schedule,
             pay_frequency,
             guarantee_pay,
             guarantee_unit,
             guarantee_st_hr,
             guarantee_ot_hr,
             guarantee_rate,
             wage_account,
             fringe_account,
             normal_daily_hrs,
             deal_description,
             comments,
             wcomp_code,
             self_insured,
             accrue_vacation,
             accrue_holiday,
             worker_type,
             allow_work_dues,
             replaced_by_deal,
             replaces_deal,
             effective_date,
             expiration_date,
             valid_deal_memo,
             found_on_roster,
             bal_fwd_acc_vac,
             bal_fwd_acc_hol,
             roe_flag,
             laborer,
             box_rental_date,
             indian_status,
             gst_number,
             dist_guar_pay,
             dist_guar_unit,
             dist_guar_st_hr,
             dist_guar_ot_hr,
             dist_guar_rate,
             base_salary,
             series_code,
             location_code,
             set_code,
             insurance_code,
             free_field_code,
             free_field_code2,
             free_field_code3,
             free_field_code4,
             free_field_code5,
             free_field_code6,
             free_field_code7,
             free_field_code8,
             address_style_id,
             product_master,
             product_id,
             internal_id,
             version_number,
             cast_member_num,
             wgacontract_code,
             direct_deposit,
             dd_delivery_meth,
             use_gst,
             fee_schedule,
             otp_exempt,
             overtime_exempt,
             member_type,
             employee_type,
             id_number,
             vcom_wbselement,
             vcom_costcenter,
             vcom_string1,
             vcom_string2,
             status_code,
             benefit_status,
             p45_job_name,
             site_code,
             building_code,
             employee_status,
             user_string_1,
             user_string_2,
             user_date_1,
             user_date_2,
             user_text_1,
             user_text_2,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT DISTINCT ssn,
                deal_memo_number,
                production_comp,
                project_number,
                payroll_company,
                tax_id_number,
                agent_number,
                address_number,
                pension_union_id,
                pen_contract_id,
                vh_union_id,
                vh_contract_id,
                wkd_union_id,
                wkd_contract_id,
                htg_union_id,
                htg_contract_id,
                occupation_code,
                job_description,
                department_code,
                hire_state,
                hire_city,
                htg_hire_state,
                override_state,
                aquisition_date,
                hire_date,
                end_date,
                termination_date,
                termination_stat,
                term_date_added,
                work_schedule,
                pay_frequency,
                guarantee_pay,
                guarantee_unit,
                guarantee_st_hr,
                guarantee_ot_hr,
                guarantee_rate,
                wage_account,
                fringe_account,
                normal_daily_hrs,
                deal_description,
                comments,
                wcomp_code,
                self_insured,
                accrue_vacation,
                accrue_holiday,
                worker_type,
                allow_work_dues,
                replaced_by_deal,
                replaces_deal,
                effective_date,
                expiration_date,
                valid_deal_memo,
                found_on_roster,
                bal_fwd_acc_vac,
                bal_fwd_acc_hol,
                roe_flag,
                laborer,
                box_rental_date,
                indian_status,
                gst_number,
                dist_guar_pay,
                dist_guar_unit,
                dist_guar_st_hr,
                dist_guar_ot_hr,
                dist_guar_rate,
                base_salary,
                series_code,
                location_code,
                set_code,
                insurance_code,
                free_field_code,
                free_field_code2,
                free_field_code3,
                free_field_code4,
                free_field_code5,
                free_field_code6,
                free_field_code7,
                free_field_code8,
                address_style_id,
                product_master,
                product_id,
                internal_id,
                version_number,
                cast_member_num,
                wgacontract_code,
                direct_deposit,
                dd_delivery_meth,
                use_gst,
                fee_schedule,
                otp_exempt,
                overtime_exempt,
                member_type,
                employee_type,
                id_number,
                vcom_wbselement,
                vcom_costcenter,
                vcom_string1,
                vcom_string2,
                status_code,
                benefit_status,
                p45_job_name,
                site_code,
                building_code,
                employee_status,
                user_string_1,
                user_string_2,
                user_date_1,
                user_date_2,
                user_text_1,
                user_text_2,
                special_options,
                entry_login_name,
                date_entered,
                time_entered,
                in_use
FROM   #zz_deal_memo_final; 



UPDATE dbo.dealmemo
SET pay_frequency = 'B', guarantee_unit = 'B'
WHERE pay_frequency = 'BW';


UPDATE dbo.dealmemo
SET pay_frequency = 'S', guarantee_unit = 'S'
WHERE pay_frequency = 'SM';

UPDATE dbo.dealmemo
SET pay_frequency = 'Y', guarantee_unit = 'Y'
WHERE pay_frequency = 'A';