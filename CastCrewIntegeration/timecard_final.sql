SET Nocount ON;

DELETE FROM Dbo.timecard_final;
DELETE FROM Dbo.timecard;

IF Object_id('tempdb..#generic_dates_stuff4') IS NOT NULL
  DROP TABLE #generic_dates_stuff4

IF Object_id('tempdb..#generic_dates_stuff3') IS NOT NULL
  DROP TABLE #generic_dates_stuff3

IF Object_id('tempdb..#generic_dates_stuff2') IS NOT NULL
  DROP TABLE #generic_dates_stuff2

IF Object_id('tempdb..#generic_dates_stuff') IS NOT NULL
  DROP TABLE #generic_dates_stuff

IF Object_id('tempdb..#generic_gross_dates_stuff') IS NOT NULL
  DROP TABLE #generic_gross_dates_stuff

IF Object_id('tempdb..#tmp_tc_emp_work_dates') IS NOT NULL
  DROP TABLE #tmp_tc_emp_work_dates

IF Object_id('tempdb..#zz_timecard') IS NOT NULL
  DROP TABLE #zz_timecard;

IF Object_id('tempdb..#zz_timecard_final') IS NOT NULL
  DROP TABLE #zz_timecard_final;

IF Object_id('tempdb..#zz_timecard_gross') IS NOT NULL
  DROP TABLE #zz_timecard_gross;

IF Object_id('tempdb..#tmp_all_tc') IS NOT NULL
  DROP TABLE #tmp_all_tc

SELECT DISTINCT tch.timecard_header_id
INTO   #tmp_all_tc
FROM   Capspay.Tc_Timecard_Header tch
       INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
       INNER JOIN Dbo.Batch b ON b.batch_number = pb.batch_id
       INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
       INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = sheet.eor_employee_id
       INNER JOIN Capspay.Eo_Eor_Employee_Master emast ON emast.eor_employee_master_id = eo.eor_employee_master_id
       -- INNER JOIN Dbo.Employee em ON REPLACE(em.ssn, '-', '') = emast.ssn
       LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp eoc ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                                     AND eoc.is_deleted = 0
       INNER JOIN Dbo.Invoice inv ON inv.invoice_number = b.invoice_number
WHERE  pb.is_deleted = 0
       AND tch.is_deleted = 0

SELECT tch.timecard_header_id,
       tcg.work_state,
       COALESCE(tcg.occupation_id, tch.occupation_id) AS occupation_id,
       Sum(tcg.g_gross)                               AS gross
INTO   #zz_timecard_gross
FROM   Capspay.Tc_Timecard_Header tch
       INNER JOIN #tmp_all_tc t1 ON t1.timecard_header_id = tch.timecard_header_id
       JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                             AND tcg.is_deleted = 0
WHERE  tch.is_deleted = 0
GROUP  BY tch.timecard_header_id,
          tcg.work_state,
          COALESCE(tcg.occupation_id, tch.occupation_id);

--SELECT *
--FROM   #zz_timecard_gross
SELECT DISTINCT tch.timecard_header_id                                       AS timecard_number,
                NULL                                                         AS htg_timecard_num,
                'A'                                                          AS verify_flag,
                inv.i_proj_pj_prdco                                          AS tc_proj_pj_prdco,
                inv.i_proj_pj_num                                            AS tc_proj_pj_num,
                b.invoice_number AS invoice_number,
			 -- Concat('9', RIGHT(b.invoice_number, 7)) AS invoice_number,
                b.batch_number,
                CONCAT(LEFT(sheet.check_number, 1),  RIGHT(sheet.check_number, 7))                                                        AS check_sequence,-- need to check
                em.ssn,
                eoc.fed_id                                                   AS tax_id_number,
                NULL                                                         AS cl_employer_id,-- as per gary, keeping it null. we still need to verify
                sheet.pay_frequency                                             AS pay_frequency,
                cpl.country                                                  AS work_country,
                cpl.state                                                    AS work_state,
                NULL                                                         AS work_county,
                COALESCE(t1.abbreviation, 'XX')                              AS work_city,
                'NONE'                                                       AS dates_worked,-- update in next sub query
                0                                                            AS total_days,-- update in next sub query
                0                                                            AS strght_time_days,-- update in next sub query
                0                                                            AS gross,
                'Y'                                                          AS calculate_wci,
                'N'                                                          AS pension_only,
                'Y'                                                          AS zero_check,
                'Y'                                                          AS combine_on_check,
                'N'                                                          AS on_camera,
                ''                                                           AS description,
                NULL                                                         AS extension_number,
                NULL                                                         AS reverses_tc,
                NULL                                                         AS reversed_by_tc,
                Upper(Format(sheet.pay_date, 'dd-MMM-yy'))                   AS posted_to_inv,
                Upper(Format(Cast(b.week_ending_date AS DATE), 'dd-MMM-yy')) AS week_ending_date,
                Upper(Format(sheet.pay_date, 'dd-MMM-yy'))                   AS effective_date,
                Upper(Format(sheet.pay_date, 'dd-MMM-yy'))                   AS limit_date,
                NULL                                                         AS p45_sequence,
                NULL                                                         AS pay_date,
                NULL                                                         AS pay_year,
                NULL                                                         AS pay_week,
                NULL                                                         AS pay_month,
                'N'                                                          AS empr_pays_pen,-- need to check
                NULL                                                         AS adjustment_type,-- as per Gary.
                NULL                                                         AS adjustments_done,-- need to check
                NULL                                                         AS replaces_tc,-- need to check
                NULL                                                         AS calculation_seq,-- need to check
                NULL                                                         AS replaced_by_tc,-- need to check
                NULL                                                         AS gst_number,
                NULL                                                         AS companion_tc_num,-- need to check
                NULL                                                         AS number_of_spots,
                NULL                                                         AS tc_cmu_cmu_cmv_cmv_cmr,
                NULL                                                         AS tc_cmu_cmu_cmv_cmv_num,
                NULL                                                         AS tc_cmu_cmu_cycl,
                NULL                                                         AS tc_rprd_rsp_mast,-- as per gary
                NULL                                                         AS tc_rprd_rsp_id,-- as per gary
                NULL                                                         AS wgacontract_code,-- as per gary
                NULL                                                         AS rate_group,-- as per gary. need to check
                NULL                                                         AS cast_member_num,
                em.home_city                                                 AS resident_city,
                NULL                                                         AS resident_county,
                em.state                                                     AS resident_state,
                em.home_country                                              AS resident_country,
                em.resident_status                                           AS resident_status,
                NULL                                                         AS is_a_prenote,
                NULL                                                         AS afm_contract_id,
                CASE
                  WHEN eoc.fed_id IS NOT NULL THEN 'C'
                  ELSE NULL
                END                                                          AS corp_status,-- need to check 
                NULL                                                         AS foreign_corp,
                NULL                                                         AS sub_div_type,
                NULL                                                         AS res_sub_div_code,
                NULL                                                         AS wrk_sub_div_code,
                'US'                                                         AS currency_code,
                NULL                                                         AS currate_sequence,
                'caps'                                                       AS entry_login_name,
                Upper(Format(tch.updated_on, 'dd-MMM-yy'))                   AS date_entered,
                Upper(Format(tch.updated_on, 'hh:mm'))                       AS time_entered,
                0                                                            AS in_use,
                occ.occupation_id                                            AS Occupation_Id,
                tgross.gross                                                 actual_gross
INTO   #zz_timecard
FROM   Capspay.Tc_Timecard_Header tch
       INNER JOIN #tmp_all_tc tch1 ON tch1.timecard_header_id = tch.timecard_header_id
       INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
       INNER JOIN Dbo.Batch b ON b.batch_number = pb.batch_id
       INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
       INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = sheet.eor_employee_id
       INNER JOIN Capspay.Eo_Eor_Employee_Master emast ON emast.eor_employee_master_id = eo.eor_employee_master_id
       INNER JOIN Dbo.Employee em ON Replace(em.ssn, '-', '') = emast.ssn
       LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp eoc ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                                     AND eoc.is_deleted = 0
       INNER JOIN Dbo.Invoice inv ON inv.invoice_number =  b.invoice_number
							  -- CONCAT('9', RIGHT(b.invoice_number, 7))
       INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
       INNER JOIN Capspay.Cl_Project_Location cpl ON cpl.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
       INNER JOIN Capspay.Su_Location loc ON loc.location_id = cpl.location_id
       INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
                                               AND occ.is_deleted = 0
       INNER JOIN #zz_timecard_gross tgross ON tgross.timecard_header_id = tcg.timecard_header_id
                                               AND tgross.occupation_id = occ.occupation_id
                                               AND tgross.work_state = tcg.work_state
       LEFT JOIN Dbo.Cities t1 ON t1.NAME = COALESCE(cpl.city, loc.city)
WHERE  pb.is_deleted = 0
       AND tch.is_deleted = 0;

--SELECT t1.timecard_number FROM #zz_timecard t1
--GROUP BY t1.timecard_number
--HAVING COUNT(1) > 2
;
SELECT --ROW_NUMBER() OVER (ORDER BY t1.timecard_number) AS tc_row_number, 
Dense_rank()
  OVER (
    Partition BY t1.timecard_number
    ORDER BY t1.timecard_number, t1.work_state, t1.occupation_id) AS timecard_number_seq,
t1.*
INTO   #zz_timecard_final
FROM   #zz_timecard t1
ORDER  BY t1.timecard_number;

---- time being delete
--DELETE FROM #zz_timecard_final
--WHERE  timecard_number_seq > 1; 
INSERT INTO Dbo.Timecard_Final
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
             occupation_id,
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
       occupation_id,
       actual_gross
FROM   #zz_timecard_final ;


INSERT INTO dbo.timecard
        ( timecard_number,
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
          in_use
        )
SELECT tc_row_number,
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
FROM dbo.timecard_final;