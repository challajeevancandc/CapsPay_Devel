SET NOCOUNT ON;

DELETE FROM dbo.timecard;

IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
  DROP TABLE #generic_dates_stuff4

IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
  DROP TABLE #generic_dates_stuff3

IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
  DROP TABLE #generic_dates_stuff2

IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
  DROP TABLE #generic_dates_stuff

IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
  DROP TABLE #generic_gross_dates_stuff

IF OBJECT_ID('tempdb..#tmp_tc_emp_work_dates') IS NOT NULL
  DROP TABLE #tmp_tc_emp_work_dates

IF OBJECT_ID('tempdb..#zz_timecard') IS NOT NULL
  DROP TABLE #zz_timecard;

IF OBJECT_ID('tempdb..#zz_timecard_final') IS NOT NULL
  DROP TABLE #zz_timecard_final;

IF OBJECT_ID('tempdb..#zz_timecard_gross') IS NOT NULL
  DROP TABLE #zz_timecard_gross;
  
IF OBJECT_ID('tempdb..#tmp_all_tc') IS NOT NULL
  DROP TABLE #tmp_all_tc
  
SELECT     DISTINCT
           tch.timecard_header_id
INTO #tmp_all_tc
FROM       Capspay.Tc_Timecard_Header tch
INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
INNER JOIN Dbo.Batch b ON b.batch_number = pb.batch_id
INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = sheet.eor_employee_id
INNER JOIN Capspay.Eo_Eor_Employee_Master emast ON emast.eor_employee_master_id = eo.eor_employee_master_id
-- INNER JOIN Dbo.Employee em ON REPLACE(em.ssn, '-', '') = emast.ssn
LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp eoc ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                               AND eoc.is_deleted = 0
INNER JOIN Dbo.Invoice inv ON inv.invoice_number = b.invoice_number

WHERE      pb.is_deleted = 0
           AND tch.is_deleted = 0
		 AND tch.Timecard_Header_Id = 4229432;

SELECT tch.timecard_header_id,
	  tcg.Work_State,
	  COALESCE(tcg.Occupation_Id, tch.Occupation_Id) AS occupation_id,
       Sum(tcg.G_Gross) AS gross
INTO   #zz_timecard_gross
FROM   Capspay.Tc_Timecard_Header tch
       INNER JOIN #tmp_all_tc t1 ON t1.Timecard_Header_Id = tch.Timecard_Header_Id
       JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                          AND tcg.is_deleted = 0
WHERE  tch.is_deleted = 0
GROUP  BY tch.timecard_header_id, tcg.Work_State,
	  COALESCE(tcg.Occupation_Id, tch.Occupation_Id);

SELECT * FROM #zz_timecard_gross

SELECT tch.timecard_header_id,
       isnull(tcg.work_start_date, tcd.g_date) AS min_work_date,
       isnull(tcg.work_end_date, tcd.g_date) AS max_work_date,
       row_number()
         OVER(
           ORDER BY tch.timecard_header_id) AS rownum
INTO   #tmp_tc_emp_work_dates
FROM   Capspay.Tc_Timecard_Header tch
INNER JOIN #tmp_all_tc t1 ON t1.Timecard_Header_Id = tch.Timecard_Header_Id
JOIN   Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                      AND tcd.is_deleted = 0
JOIN   Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                        AND tcg.is_deleted = 0
WHERE  tch.is_deleted = 0


SELECT     DISTINCT
           tch.timecard_header_id AS timecard_number,		 
           NULL AS htg_timecard_num,
           'A' AS verify_flag,
           inv.i_proj_pj_prdco AS tc_proj_pj_prdco,
           inv.i_proj_pj_num AS tc_proj_pj_num,
           inv.invoice_number,
           b.batch_number,
           NULL AS check_sequence,-- need to check
           em.ssn,
           eoc.fed_id AS tax_id_number,
           NULL AS cl_employer_id,-- as per gary, keeping it null. we still need to verify
           eo.pay_frequency AS pay_frequency,
           cpl.country AS work_country,
           cpl.state AS work_state,
           NULL AS work_county,
           COALESCE(t1.ABBREVIATION, 'XX') AS work_city,
           wd.returnval AS dates_worked,-- update in next sub query
           std.totdays AS total_days,-- update in next sub query
           std.totdays AS strght_time_days,-- update in next sub query
           'Y' AS calculate_wci,
           'N' AS pension_only,
           'Y' AS zero_check,
           'Y' AS combine_on_check,
           'N' AS on_camera,
           '' AS description,
           NULL AS extension_number,
           NULL AS reverses_tc,
           NULL AS reversed_by_tc,
           UPPER(format(sheet.pay_date, 'dd-MMM-yy')) AS posted_to_inv,
            UPPER(format(CAST(b.week_ending_date  AS DATE), 'dd-MMM-yy')) AS week_ending_date,
           UPPER(format(sheet.pay_date, 'dd-MMM-yy')) AS effective_date,
           UPPER(format(sheet.pay_date, 'dd-MMM-yy')) AS limit_date,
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
             WHEN eoc.fed_id IS NOT NULL THEN
               'C'
             ELSE
               NULL
           END AS corp_status,-- need to check 
           NULL AS foreign_corp,
           NULL AS sub_div_type,
           NULL AS res_sub_div_code,
           NULL AS wrk_sub_div_code,
           'US' AS currency_code,
           NULL AS currate_sequence,
           'caps' AS entry_login_name,
           UPPER(format(tch.updated_on, 'dd-MMM-yy')) AS date_entered,
           UPPER(format(tch.updated_on, 'hh:mm')) AS time_entered,
           0 AS in_use
INTO #zz_timecard
FROM       Capspay.Tc_Timecard_Header tch
INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = sheet.eor_employee_id
INNER JOIN Capspay.Eo_Eor_Employee_Master emast ON emast.eor_employee_master_id = eo.eor_employee_master_id
LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp eoc ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                               AND eoc.is_deleted = 0
INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
INNER JOIN Capspay.Cl_Project_Location cpl ON cpl.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
INNER JOIN Capspay.Su_Location loc ON loc.location_id = cpl.location_id

WHERE      pb.is_deleted = 0
           AND tch.is_deleted = 0
		 ;


--SELECT t1.timecard_number FROM #zz_timecard t1
--GROUP BY t1.timecard_number
--HAVING COUNT(1) > 2
;

SELECT 
DENSE_RANK() OVER (PARTITION BY t1.timecard_number ORDER BY t1.timecard_number, t1.work_state) AS timecard_number_seq,
t1.*
INTO #zz_timecard_final
FROM #zz_timecard t1;


-- time being delete
DELETE FROM #zz_timecard_final
WHERE timecard_number_seq > 1;
