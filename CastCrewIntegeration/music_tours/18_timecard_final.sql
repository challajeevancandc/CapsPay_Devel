SET NOCOUNT ON;

TRUNCATE TABLE dbo.timecard_final;

TRUNCATE TABLE dbo.timecard;

IF Object_id('tempdb..#generic_dates_stuff4') IS NOT NULL
  DROP TABLE #generic_dates_stuff4;

IF Object_id('tempdb..#generic_dates_stuff3') IS NOT NULL
  DROP TABLE #generic_dates_stuff3;

IF Object_id('tempdb..#generic_dates_stuff2') IS NOT NULL
  DROP TABLE #generic_dates_stuff2;

IF Object_id('tempdb..#generic_dates_stuff') IS NOT NULL
  DROP TABLE #generic_dates_stuff;

IF Object_id('tempdb..#generic_gross_dates_stuff') IS NOT NULL
  DROP TABLE #generic_gross_dates_stuff;

IF Object_id('tempdb..#tmp_tc_emp_work_dates') IS NOT NULL
  DROP TABLE #tmp_tc_emp_work_dates;

IF Object_id('tempdb..#zz_timecard') IS NOT NULL
  DROP TABLE #zz_timecard;

IF Object_id('tempdb..#zz_timecard_final') IS NOT NULL
  DROP TABLE #zz_timecard_final;

IF Object_id('tempdb..#zz_timecard_gross') IS NOT NULL
  DROP TABLE #zz_timecard_gross;

IF Object_id('tempdb..#tmp_all_tc') IS NOT NULL
  DROP TABLE #tmp_all_tc;

IF Object_id('tempdb..#tmp_adjustments') IS NOT NULL
  DROP TABLE #tmp_adjustments;

IF Object_id('tempdb..#zz_replaces') IS NOT NULL
  DROP TABLE #zz_replaces;

IF Object_id('tempdb..#zz_reverses') IS NOT NULL
  DROP TABLE #zz_reverses;

SELECT DISTINCT tch.Timecard_Header_Id
INTO   #tmp_all_tc
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
       INNER JOIN dbo.batch b ON b.batch_number = pb.Batch_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee eo ON eo.Eor_Employee_Id = sheet.Eor_Employee_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Master emast ON emast.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id
       INNER JOIN Dbo.Employee em ON Replace(em.ssn, '-', '') = emast.ssn
       LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Loan_Out_Corp eoc ON eoc.Eor_Loan_Out_Corp_Id = eo.Eor_Loan_Out_Corp_Id
                                                     AND eoc.Is_Deleted = 0
       INNER JOIN dbo.invoice inv ON inv.invoice_number = b.invoice_number
WHERE  pb.Is_Deleted = 0
       AND tch.Is_Deleted = 0;

SELECT tch.Timecard_Header_Id,
       tcg.Work_State,
       COALESCE(tcg.Occupation_Id, tch.Occupation_Id) AS occupation_id,
       Sum(tcg.G_Gross) AS gross
INTO   #zz_timecard_gross
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch
       INNER JOIN #tmp_all_tc t1 ON t1.Timecard_Header_Id = tch.Timecard_Header_Id
       JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                             AND tcg.Is_Deleted = 0
WHERE  tch.Is_Deleted = 0
GROUP  BY tch.Timecard_Header_Id,
          tcg.Work_State,
          COALESCE(tcg.Occupation_Id, tch.Occupation_Id);

SELECT DISTINCT tch.Timecard_Header_Id AS timecard_number,
                NULL AS htg_timecard_num,
                'A' AS verify_flag,
                inv.i_proj_pj_prdco AS tc_proj_pj_prdco,
                inv.i_proj_pj_num AS tc_proj_pj_num,
                b.invoice_number AS invoice_number,
                -- Concat('9', RIGHT(b.invoice_number, 7)) AS invoice_number,
                b.batch_number,
                c.check_sequence AS check_sequence,-- need to check
                em.ssn,
                eoc.Fed_Id AS tax_id_number,
                NULL AS cl_employer_id,-- as per gary, keeping it null. we still need to verify
                sheet.Pay_Frequency AS pay_frequency,
                cpl.Country AS work_country,
                cpl.State AS work_state,
                NULL AS work_county,
                COALESCE(t1.ABBREVIATION, 'XX') AS work_city,
                'NONE' AS dates_worked,-- update in next sub query
                0 AS total_days,-- update in next sub query
                0 AS strght_time_days,-- update in next sub query
                0 AS gross,
                'Y' AS calculate_wci,
                'N' AS pension_only,
                'Y' AS zero_check,
                'Y' AS combine_on_check,
                'N' AS on_camera,
                '' AS description,
                NULL AS extension_number,
                NULL AS reverses_tc,
                NULL AS reversed_by_tc,
                Upper(Format(sheet.Pay_Date, 'MM/dd/yyyy')) AS posted_to_inv,
                Upper(Format(Cast(b.week_ending_date AS DATE), 'MM/dd/yyyy')) AS week_ending_date,
                Upper(Format(sheet.Pay_Date, 'MM/dd/yyyy')) AS effective_date,
                Upper(Format(sheet.Pay_Date, 'MM/dd/yyyy')) AS limit_date,
                NULL AS p45_sequence,
                NULL AS pay_date,
                NULL AS pay_year,
                NULL AS pay_week,
                NULL AS pay_month,
                'N' AS empr_pays_pen,-- need to check
                NULL AS adjustment_type,-- as per Gary.
                NULL AS adjustments_done,-- need to check
                NULL AS replaces_tc,-- need to check
                NULL AS calculation_seq,-- need to check
                NULL AS replaced_by_tc,-- need to check
                NULL AS gst_number,
                NULL AS companion_tc_num,-- need to check
                NULL AS number_of_spots,
                NULL AS tc_cmu_cmu_cmv_cmv_cmr,
                NULL AS tc_cmu_cmu_cmv_cmv_num,
                NULL AS tc_cmu_cmu_cycl,
                NULL AS tc_rprd_rsp_mast,-- as per gary
                NULL AS tc_rprd_rsp_id,-- as per gary
                NULL AS wgacontract_code,-- as per gary
                NULL AS rate_group,-- as per gary. need to check
                NULL AS cast_member_num,
                em.home_city AS resident_city,
                NULL AS resident_county,
                em.state AS resident_state,
                em.home_country AS resident_country,
                em.resident_status AS resident_status,
                NULL AS is_a_prenote,
                NULL AS afm_contract_id,
                CASE
                  WHEN eoc.Fed_Id IS NOT NULL THEN 'C'
                  ELSE NULL
                END AS corp_status,-- need to check 
                NULL AS foreign_corp,
                em.home_sub_div_typ AS sub_div_type,
                em.home_sub_div_cod AS res_sub_div_code,
                cpl.Psd_Code AS wrk_sub_div_code,
                'US' AS currency_code,
                NULL AS currate_sequence,
                'caps' AS entry_login_name,
                Upper(Format(tch.Updated_On, 'MM/dd/yyyy')) AS date_entered,
                Upper(Format(tch.Updated_On, 'hh:mm')) AS time_entered,
                0 AS in_use,
                occ.Occupation_Id AS Occupation_Id,
                tgross.gross actual_gross
INTO   #zz_timecard
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch
       INNER JOIN #tmp_all_tc tch1 ON tch1.Timecard_Header_Id = tch.Timecard_Header_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                         AND pb.Is_Deleted = 0
       INNER JOIN dbo.batch b ON b.batch_number = pb.Batch_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                AND tch.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                                                 AND ig.Is_Deleted = 0
                                                 AND ig.Is_Sent_To_Accounting = 1
                                                 -- AND ig.Client_Id = 9040 
                                                 AND Year(b.pay_date) = 2017
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee eo ON eo.Eor_Employee_Id = sheet.Eor_Employee_Id
                                                AND eo.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Master emast ON emast.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id
                                                          AND emast.Is_Deleted = 0
       INNER JOIN checks_final c ON c.pay_sheet_id = sheet.Pay_Sheet_Id
                                    AND c.check_number = sheet.Check_Number
       INNER JOIN dbo.employee em ON Replace(em.ssn, '-', '') = emast.SSN
       LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Loan_Out_Corp eoc ON eoc.Eor_Loan_Out_Corp_Id = eo.Eor_Loan_Out_Corp_Id
                                                     AND eoc.Is_Deleted = 0
       INNER JOIN dbo.invoice inv ON inv.invoice_number = b.invoice_number
       -- CONCAT('9', RIGHT(b.invoice_number, 7))
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project_Location cpl ON cpl.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Su_Location loc ON loc.Location_Id = cpl.Location_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation occ ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                               AND occ.Is_Deleted = 0
       INNER JOIN #zz_timecard_gross tgross ON tgross.Timecard_Header_Id = tcg.Timecard_Header_Id
                                               AND tgross.occupation_id = occ.Occupation_Id
                                               AND tgross.Work_State = tcg.Work_State
       LEFT JOIN dbo.CITIES t1 ON t1.NAME = COALESCE(cpl.City, loc.City)
                                  AND t1.STATE = loc.State

--LEFT JOIN #tmp_adjustments tchadj ON tchadj.Timecard_Header_Id = tch.Timecard_Header_Id
SELECT --ROW_NUMBER() OVER (ORDER BY t1.timecard_number) AS tc_row_number, 
Dense_rank()
  OVER (
    PARTITION BY t1.timecard_number
    ORDER BY t1.timecard_number, t1.work_state, t1.Occupation_Id ) AS timecard_number_seq,
t1.*
INTO   #zz_timecard_final
FROM   #zz_timecard t1
ORDER  BY t1.timecard_number;

---- time being delete
--DELETE FROM #zz_timecard_final
--WHERE  timecard_number_seq > 1; 
INSERT INTO dbo.timecard_final
            (timecard_number_seq,
             timecard_number,
             htg_timecard_num,
             verify_flag,
             tc_proj_pj_prdco,
             tc_proj_pj_num,
             invoice_number,
             batch_number,
             check_sequence,
             ssn,
             tax_id_number,
             cl_employer_id,
             pay_frequency,
             work_country,
             work_state,
             work_county,
             work_city,
             dates_worked,
             total_days,
             strght_time_days,
             gross,
             calculate_wci,
             pension_only,
             zero_check,
             combine_on_check,
             on_camera,
             description,
             extension_number,
             reverses_tc,
             reversed_by_tc,
             posted_to_inv,
             week_ending_date,
             effective_date,
             limit_date,
             p45_sequence,
             pay_date,
             pay_year,
             pay_week,
             pay_month,
             empr_pays_pen,
             adjustment_type,
             adjustments_done,
             replaces_tc,
             calculation_seq,
             replaced_by_tc,
             gst_number,
             companion_tc_num,
             number_of_spots,
             tc_cmu_cmu_cmv_cmv_cmr,
             tc_cmu_cmu_cmv_cmv_num,
             tc_cmu_cmu_cycl,
             tc_rprd_rsp_mast,
             tc_rprd_rsp_id,
             wgacontract_code,
             rate_group,
             cast_member_num,
             resident_city,
             resident_county,
             resident_state,
             resident_country,
             resident_status,
             is_a_prenote,
             afm_contract_id,
             corp_status,
             foreign_corp,
             sub_div_type,
             res_sub_div_code,
             wrk_sub_div_code,
             currency_code,
             currate_sequence,
             entry_login_name,
             date_entered,
             time_entered,
             in_use,
             Occupation_Id,
             actual_gross)
SELECT timecard_number_seq,
       timecard_number,
       htg_timecard_num,
       verify_flag,
       tc_proj_pj_prdco,
       tc_proj_pj_num,
       invoice_number,
       batch_number,
       check_sequence,
       ssn,
       tax_id_number,
       cl_employer_id,
       pay_frequency,
       work_country,
       work_state,
       work_county,
       work_city,
       dates_worked,
       total_days,
       strght_time_days,
       gross,
       calculate_wci,
       pension_only,
       zero_check,
       combine_on_check,
       on_camera,
       description,
       extension_number,
       reverses_tc,
       reversed_by_tc,
       posted_to_inv,
       week_ending_date,
       effective_date,
       limit_date,
       p45_sequence,
       pay_date,
       pay_year,
       pay_week,
       pay_month,
       empr_pays_pen,
       adjustment_type,
       adjustments_done,
       replaces_tc,
       calculation_seq,
       replaced_by_tc,
       gst_number,
       companion_tc_num,
       number_of_spots,
       tc_cmu_cmu_cmv_cmv_cmr,
       tc_cmu_cmu_cmv_cmv_num,
       tc_cmu_cmu_cycl,
       tc_rprd_rsp_mast,
       tc_rprd_rsp_id,
       wgacontract_code,
       rate_group,
       cast_member_num,
       resident_city,
       resident_county,
       resident_state,
       resident_country,
       resident_status,
       is_a_prenote,
       afm_contract_id,
       corp_status,
       foreign_corp,
       sub_div_type,
       res_sub_div_code,
       wrk_sub_div_code,
       currency_code,
       currate_sequence,
       entry_login_name,
       date_entered,
       time_entered,
       in_use,
       Occupation_Id,
       actual_gross
FROM   #zz_timecard_final;

SELECT DISTINCT tchf.tc_row_number,
                tchf.timecard_number,
                tchreversed_by.tc_row_number AS reversed_by,
                tchreversed_by.Timecard_Header_Id AS reversed_by_tc,
                tchreplaced_by.tc_row_number AS replaced_by,
                tchreplaced_by.Timecard_Header_Id AS replaced_by_tc,
                pb.Batch_Id,
                pb.Batch_Type
INTO   #tmp_adjustments
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch
       INNER JOIN dbo.timecard_final tchf ON tchf.timecard_number = tch.Timecard_Header_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
       LEFT JOIN (SELECT tch.Timecard_Header_Adjusted_From_Id,
                         tch.Timecard_Header_Id,
                         tchf.tc_row_number,
                         tchf.work_state,
                         tchf.work_country,
                         tchf.Occupation_Id
                  FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch
                         INNER JOIN dbo.timecard_final tchf ON tchf.timecard_number = tch.Timecard_Header_Id
                         LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                  WHERE  tch.Is_Deleted = 0
                         AND tch.Total_Gross > 0) tchreplaced_by ON tchreplaced_by.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
                                                                    AND tchreplaced_by.Occupation_Id = tchf.Occupation_Id
                                                                    AND COALESCE(tchreplaced_by.work_state, '') = COALESCE(tchf.work_state, '')
                                                                    AND tchreplaced_by.work_country = tchf.work_country
       INNER JOIN (SELECT tch.Timecard_Header_Adjusted_From_Id,
                          tch.Timecard_Header_Id,
                          tchf.tc_row_number,
                          tchf.work_state,
                          tchf.work_country,
                          tchf.Occupation_Id
                   FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch
                          INNER JOIN dbo.timecard_final tchf ON tchf.timecard_number = tch.Timecard_Header_Id
                          LEFT JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   WHERE  tch.Is_Deleted = 0
                          AND tch.Total_Gross < 0) tchreversed_by ON tchreversed_by.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
                                                                     AND tchreversed_by.Occupation_Id = tchf.Occupation_Id
                                                                     AND COALESCE(tchreversed_by.work_state, '') = COALESCE(tchf.work_state, '')
                                                                     AND tchreversed_by.work_country = tchf.work_country
WHERE  tch.Is_Deleted = 0
       AND pb.Is_Deleted = 0
-- AND tch.Timecard_Header_Id IN ( 3942088, 3947429, 3947430 )
-- AND tch.Timecard_Header_Id = 3983741 
ORDER  BY tchf.tc_row_number;

UPDATE dbo.timecard_final
SET    reversed_by_tc = t2.reversed_by,
       replaced_by_tc = t2.replaced_by
FROM   dbo.timecard_final t1
       INNER JOIN #tmp_adjustments t2 ON t2.tc_row_number = t1.tc_row_number;

SELECT t1.reversed_by_tc AS tc_row_number,
       t1.tc_row_number AS reverses
INTO   #zz_reverses
FROM   dbo.timecard_final t1
WHERE  t1.reversed_by_tc IS NOT NULL
ORDER  BY reversed_by_tc;

SELECT t1.replaced_by_tc AS tc_row_number,
       t1.tc_row_number AS replaces
INTO   #zz_replaces
FROM   dbo.timecard_final t1
WHERE  t1.replaced_by_tc IS NOT NULL
ORDER  BY replaced_by_tc;

UPDATE dbo.timecard_final
SET    reverses_tc = t2.reverses
FROM   dbo.timecard_final t1
       INNER JOIN #zz_reverses t2 ON t2.tc_row_number = t1.tc_row_number;

UPDATE dbo.timecard_final
SET    replaces_tc = t2.replaces
FROM   dbo.timecard_final t1
       INNER JOIN #zz_replaces t2 ON t2.tc_row_number = t1.tc_row_number

INSERT INTO dbo.timecard
            (timecard_number,
             htg_timecard_num,
             verify_flag,
             tc_proj_pj_prdco,
             tc_proj_pj_num,
             invoice_number,
             batch_number,
             check_sequence,
             ssn,
             tax_id_number,
             cl_employer_id,
             pay_frequency,
             work_country,
             work_state,
             work_county,
             work_city,
             dates_worked,
             total_days,
             strght_time_days,
             gross,
             calculate_wci,
             pension_only,
             zero_check,
             combine_on_check,
             on_camera,
             description,
             extension_number,
             reverses_tc,
             reversed_by_tc,
             posted_to_inv,
             week_ending_date,
             effective_date,
             limit_date,
             p45_sequence,
             pay_date,
             pay_year,
             pay_week,
             pay_month,
             empr_pays_pen,
             adjustment_type,
             adjustments_done,
             replaces_tc,
             calculation_seq,
             replaced_by_tc,
             gst_number,
             companion_tc_num,
             number_of_spots,
             tc_cmu_cmu_cmv_cmv_cmr,
             tc_cmu_cmu_cmv_cmv_num,
             tc_cmu_cmu_cycl,
             tc_rprd_rsp_mast,
             tc_rprd_rsp_id,
             wgacontract_code,
             rate_group,
             cast_member_num,
             resident_city,
             resident_county,
             resident_state,
             resident_country,
             resident_status,
             is_a_prenote,
             afm_contract_id,
             corp_status,
             foreign_corp,
             sub_div_type,
             res_sub_div_code,
             wrk_sub_div_code,
             currency_code,
             currate_sequence,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT tc_row_number,
       timecard_number AS htg_timecard_num,
       verify_flag,
       tc_proj_pj_prdco,
       tc_proj_pj_num,
       invoice_number,
       batch_number,
       check_sequence,
       ssn,
       tax_id_number,
       cl_employer_id,
       pay_frequency,
       work_country,
       work_state,
       work_county,
       work_city,
       dates_worked,
       total_days,
       strght_time_days,
       actual_gross,
       calculate_wci,
       pension_only,
       zero_check,
       combine_on_check,
       on_camera,
       description,
       extension_number,
       reverses_tc,
       reversed_by_tc,
       posted_to_inv,
       week_ending_date,
       effective_date,
       limit_date,
       p45_sequence,
       pay_date,
       pay_year,
       pay_week,
       pay_month,
       empr_pays_pen,
       adjustment_type,
       adjustments_done,
       replaces_tc,
       calculation_seq,
       replaced_by_tc,
       gst_number,
       companion_tc_num,
       number_of_spots,
       tc_cmu_cmu_cmv_cmv_cmr,
       tc_cmu_cmu_cmv_cmv_num,
       tc_cmu_cmu_cycl,
       tc_rprd_rsp_mast,
       tc_rprd_rsp_id,
       wgacontract_code,
       rate_group,
       cast_member_num,
       resident_city,
       resident_county,
       resident_state,
       resident_country,
       resident_status,
       is_a_prenote,
       afm_contract_id,
       corp_status,
       foreign_corp,
       sub_div_type,
       res_sub_div_code,
       wrk_sub_div_code,
       currency_code,
       currate_sequence,
       entry_login_name,
       date_entered,
       time_entered,
       in_use
FROM   dbo.timecard_final;

UPDATE dbo.timecard
SET    pay_frequency = 'B'
WHERE  pay_frequency = 'BW';

UPDATE dbo.timecard
SET    pay_frequency = 'S'
WHERE  pay_frequency = 'SM';

UPDATE dbo.timecard
SET    pay_frequency = 'Y'
WHERE  pay_frequency = 'A';

UPDATE dbo.timecard
SET    pay_frequency = 'SY'
WHERE  pay_frequency = 'SA'; 
