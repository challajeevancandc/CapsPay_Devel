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

DECLARE @V_Tc INT
DECLARE @V_Min_Work_Date DATE
DECLARE @V_Max_Work_Date DATE
DECLARE @V_Date_Diff INT
DECLARE @I INT=0
DECLARE @J INT=0;



SELECT     DISTINCT
           tch.timecard_header_id
INTO #tmp_all_tc
FROM       Capspay.Tc_Timecard_Header tch
INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
INNER JOIN Dbo.Batch b ON b.batch_number = pb.batch_id
INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = sheet.eor_employee_id
INNER JOIN Capspay.Eo_Eor_Employee_Master emast ON emast.eor_employee_master_id = eo.eor_employee_master_id
INNER JOIN Dbo.Employee em ON REPLACE(em.ssn, '-', '') = emast.ssn
LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp eoc ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                               AND eoc.is_deleted = 0
INNER JOIN Dbo.Invoice inv ON inv.invoice_number = b.invoice_number

WHERE      pb.is_deleted = 0
           AND tch.is_deleted = 0;

SELECT tch.timecard_header_id,
       Sum(tcg.G_Gross) AS gross
INTO   #zz_timecard_gross
FROM   Capspay.Tc_Timecard_Header tch
       INNER JOIN #tmp_all_tc t1 ON t1.Timecard_Header_Id = tch.Timecard_Header_Id
       JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                          AND tcg.is_deleted = 0
WHERE  tch.is_deleted = 0
GROUP  BY tch.timecard_header_id; 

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

CREATE TABLE #generic_gross_dates_stuff
  (
     timecard_header_id BIGINT,
     work_start_date    DATE,
     dt                 INT,
     dm                 INT,
     dy                 INT
  )

SET @V_Tc=(SELECT COUNT(*)
           FROM   #tmp_tc_emp_work_dates)

WHILE @J <= @V_Tc
  BEGIN
      SELECT @V_Min_Work_Date = min_work_date,
             @V_Max_Work_Date = max_work_date
      FROM   #tmp_tc_emp_work_dates
      WHERE  rownum = @J

      SET @V_Date_Diff= DATEDIFF(Day, @V_Min_Work_Date, @V_Max_Work_Date)

      WHILE @I <= @V_Date_Diff
        BEGIN
            INSERT INTO #generic_gross_dates_stuff
            SELECT DISTINCT
                   timecard_header_id,
                   DATEADD(Day, @I, @V_Min_Work_Date),
                   DATENAME(Day, DATEADD(Day, @I, @V_Min_Work_Date)) AS dt,
                   MONTH(DATEADD(Day, @I, @V_Min_Work_Date)) AS dm,
                   YEAR(DATEADD(Day, @I, @V_Min_Work_Date)) AS dy
            FROM   #tmp_tc_emp_work_dates
            WHERE  rownum = @J

            SET @I=@I + 1
        END

      SET @I=0
      SET @J=@J + 1
  END

SELECT DISTINCT
       *
INTO   #generic_dates_stuff
FROM   #generic_gross_dates_stuff

SELECT DISTINCT
       t2.timecard_header_id,
       dense_rank()
         OVER(
           ORDER BY dy, dm) AS rk,
       dy,
       concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)
                                   FROM   #generic_dates_stuff AS t1
                                   WHERE  t1.timecard_header_id = t2.timecard_header_id
                                          AND t1.dm = t2.dm
                                          AND t1.dy = t2.dy
                                   GROUP  BY
                                    dt
                                   ORDER  BY
                                    CONVERT(INT, dt)
                                   FOR Xml Path('')), 1, 1, '')) AS returnval
INTO   #generic_dates_stuff2
FROM   #generic_dates_stuff AS t2

SELECT DISTINCT
       timecard_header_id,
       dense_rank()
         OVER(
           ORDER BY dy) AS rk,
       concat(STUFF((SELECT concat(',', t1.returnval)
                     FROM   #generic_dates_stuff2 t1
                     WHERE  t1.timecard_header_id = t2.timecard_header_id
                            AND t1.dy = t2.dy
                     ORDER  BY
                      rk
                     FOR Xml Path('')), 1, 1, ''), '/', dy) AS returnval
INTO   #generic_dates_stuff3
FROM   #generic_dates_stuff2 t2

SELECT DISTINCT
       t2.timecard_header_id,
       STUFF((SELECT concat(',', t1.returnval)
              FROM   #generic_dates_stuff3 t1
              WHERE  t1.timecard_header_id = t2.timecard_header_id
              ORDER  BY
               rk
              FOR Xml Path('')), 1, 1, '') AS returnval
INTO   #generic_dates_stuff4
FROM   #generic_dates_stuff3 t2

IF OBJECT_ID('tempdb..#tmp_days') IS NOT NULL
  DROP TABLE #tmp_days

SELECT tch.timecard_header_id,
       iif((tcg.pay_type = '10'
             OR tcg.pay_type_code = 'REG'), 1, 0) AS is_st_time,
       iif(isnull(tcg.work_start_date, tcd.g_date) = isnull(tcg.work_end_date, tcd.g_date), isnull(tcg.work_start_date, tcd.g_date), NULL) AS stdays1,
       iif(COALESCE(tcg.work_start_date, tcd.g_date, '') != COALESCE(tcg.work_end_date, tcd.g_date, ''), DATEDIFF(Day, isnull(tcg.work_start_date, tcd.g_date), tcg.work_end_date), 0) AS stdays2
INTO   #tmp_days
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
INNER JOIN Dbo.Batch b ON b.batch_number = pb.batch_id
INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = sheet.eor_employee_id
INNER JOIN Capspay.Eo_Eor_Employee_Master emast ON emast.eor_employee_master_id = eo.eor_employee_master_id
INNER JOIN Dbo.Employee em ON REPLACE(em.ssn, '-', '') = emast.ssn
LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp eoc ON eoc.eor_loan_out_corp_id = eo.eor_loan_out_corp_id
                                               AND eoc.is_deleted = 0
INNER JOIN Dbo.Invoice inv ON inv.invoice_number = b.invoice_number
INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
INNER JOIN Capspay.Cl_Project_Location cpl ON cpl.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
INNER JOIN Capspay.Su_Location loc ON loc.location_id = cpl.location_id
LEFT JOIN dbo.CITIES t1 ON t1.NAME  = COALESCE(cpl.City, loc.City) 
LEFT JOIN  (SELECT timecard_header_id,                   
                   COUNT(DISTINCT stdays1) + SUM(stdays2) AS totdays
            FROM   #tmp_days
            GROUP  BY
             timecard_header_id) std ON std.timecard_header_id = tch.timecard_header_id
LEFT JOIN  #generic_dates_stuff4 wd ON wd.timecard_header_id = tch.timecard_header_id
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
SELECT  timecard_number,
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
          CASE WHEN LEN(dates_worked) > 30 THEN 'NONE' ELSE dates_worked END dates_worked,
          total_days,
          strght_time_days,
          0 AS gross,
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
FROM #zz_timecard_final t1
INNER JOIN #zz_timecard_gross t2 ON t1.timecard_number = t2.Timecard_Header_Id;

