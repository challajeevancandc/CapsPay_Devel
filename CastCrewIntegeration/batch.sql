IF Object_id('tempdb..#tmp_batch') IS NOT NULL
  DROP TABLE #tmp_batch;

IF Object_id('tempdb..#tmp_batch_max_work_date') IS NOT NULL
  DROP TABLE #tmp_batch_max_work_date;

SELECT batch_id                                  AS BATCH_NUMBER,
       NULL                                      AS HTG_BATCH_NUMBER,
       Concat('9', RIGHT(invc.invoice_num, 7))   AS INVOICE_NUMBER,
       loc.country                               AS WORK_COUNTRY,
       loc.state                                 AS WORK_STATE,
       CONVERT(VARCHAR, NULL)                    AS WORK_COUNTY,
       CONVERT(VARCHAR, NULL)                    AS WORK_CITY,/*work city in cnc tables have abbreviation where as capspay has full name of the city, currently making it null until further clarification*/
       'S'                                       AS ON_LOCATION,/*Required Column - Hard coded as 'S' for Music tours*/
       Upper(Format(invg.pay_date, 'MM/dd/yyyy')) AS PAY_DATE,
       Year(invg.pay_date)                       AS PAY_YEAR,
       Datepart(WEEK, invg.pay_date)             AS PAY_WEEK,
       Month(invg.pay_date)                      AS PAY_MONTH,
       CONVERT(VARCHAR, NULL)                    AS WEEK_ENDING_DATE,
       CONVERT(VARCHAR, NULL)                    AS SERIES_CODE,
       CONVERT(VARCHAR, NULL)                    AS LOCATION_CODE,
       CONVERT(VARCHAR, NULL)                    AS SET_CODE,/*No defaults provided, Need to understand what this column is?*/
       CONVERT(VARCHAR, NULL)                    AS INSURANCE_CODE,/*No defaults provided, Need to understand what this column is?*/
       CONVERT(VARCHAR, NULL)                    AS FREE_FIELD_CODE,/*No defaults provided, Need to understand what this column is? */
       CONVERT(VARCHAR, NULL)                    AS FREE_FIELD_CODE2,/*No defaults provided, Need to understand what this column is? */
       CONVERT(VARCHAR, NULL)                    AS FREE_FIELD_CODE3,/*No defaults provided, Need to understand what this column is? */
       CONVERT(VARCHAR, NULL)                    AS FREE_FIELD_CODE4,/*No defaults provided, Need to understand what this column is? */
       CONVERT(VARCHAR, NULL)                    AS FREE_FIELD_CODE5,/*Found all NULL in C&C table, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS FREE_FIELD_CODE6,/*Found all NULL in C&C table, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS FREE_FIELD_CODE7,/*Found all NULL in C&C table, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS FREE_FIELD_CODE8,/*Found all NULL in C&C table, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS EPISODE_ID,/*No idea what column is this. ?*/
       CONVERT(VARCHAR, NULL)                    AS USAGE_TYPE,/*Found all NULL in C&C table, No default value is given in Provided Excel, For now leaving as NULL*/
       NULL                                      AS USAGE_NUMBER,/*Found all NULL in C&C table, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS DATES_WORKED,/**/
       'N'                                       AS ON_PRODUCTION,/*Required Column - No relevant column found in Capspay- Loading Default, as per the excel sheet*/
       CONVERT(VARCHAR, NULL)                    AS PAY_FREQUENCY,/*Please confirm how to get payFrequency at batch_level*/
       'N'                                       AS PENSION_ONLY,/*Required Column - No relevant column found in Capspay- Loading Default, as per the excel sheet*/
       'N'                                       AS USE_RESIDENT,/*Required Column - No relevant column found in Capspay- Loading Default, as per the excel sheet*/
       'N'                                       AS ON_CAMERA,/*Required Column - No relevant column found in Capspay- Loading Default, as per the excel sheet*/
       NULL                                      AS EXPECT_TIMECARDS,/*no relevant column found, No default value is given in Provided Excel, For now leaving as NULL*/
       NULL                                      AS ACCEPT_TIMECARDS,/*no relevant column found, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS SEPARATE_CHECKS,/*no relevant column found, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS HTG_BATCH_STATUS,/*C&C column has 'C'/'O'/NULL as its distinct values- what should be loaded into this column.? Please suggest.*/
       CASE
         WHEN pb.batch_status IN ( 'Approved', 'Invoiced', 'Invoiced-cp', 'Pre-Invoiced', 'Sent to GL' ) THEN 'A'
         ELSE 'N'
       END                                       AS APPROVED,/*Required Column -  Assigning 'A' for 'Approved', 'Invoiced', 'Invoiced-cp', 'Pre-Invoiced', 'Sent', 'Sent to GL' batch status*/
       CONVERT(VARCHAR, NULL)                    AS APPROVED_BY,/*no relevant column found, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS DATE_APPROVED,/*no relevant column found, For now leaving as NULL*/
       'N'                                       AS EMPR_PAYS_PEN,/*Required Column - No relevant column found in Capspay- Loading Default, as per the excel sheet*/
       NULL                                      AS ERROR_COUNT,
       CONVERT(VARCHAR, NULL)                    AS ERROR_MESSAGE,/*No data Found in C&C table, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS DESCRIPTION,/*Found all NULL in C&C table, For now leaving as NULL*/
       pb.batch_description                      AS TC_DESCRIPTION,
       NULL                                      AS AFM_CONTRACT_ID,/*Found all NULL in C&C table, No default value is given in Provided Excel, For now leaving as NULL*/
       CONVERT(VARCHAR, NULL)                    AS WRK_SUB_DIV_TYPE,
       /*Found 'PSD' and null as values for distinct records in C&C table, no relevant column found in Capspay. Should it be hard coded for all records.? Please confirm. */
       CONVERT(VARCHAR, NULL)                    AS WRK_SUB_DIV_CODE,/*No clue what this column is for, No default value is given in Provided Excel,  For now leaving as null*/
       'N'                                       AS SPECIAL_OPTIONS,/*Hard coded 'N' as found 'N' as Distinct value in C&C table*/
       'CAPS'                                    AS ENTRY_LOGIN_NAME,
       Upper(Format(pb.created_on, 'MM/dd/yyyy')) AS DATE_ENTERED,
       Upper(Format(pb.created_on, 'hh:mm'))     AS TIME_ENTERED,
       0                                         AS IN_USE
INTO   #tmp_batch
FROM   CapsPay.Pa_Batch pb
       LEFT JOIN CapsPay.Pr_Invoice invc ON invc.invoice_id = pb.invoice_id
                                            AND invc.is_deleted = 0
       LEFT JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = invc.invoice_group_id
                                                  AND invg.is_deleted = 0
       INNER JOIN dbo.invoice t1 ON t1.invoice_number = Concat('9', RIGHT(invc.invoice_num, 7))
       JOIN CapsPay.Su_Location loc ON loc.location_id = pb.location_id
                                       AND loc.is_deleted = 0
WHERE  pb.is_deleted = 0

-- ERROR_COUNT
UPDATE T_Batch
SET    t_batch.error_count = a.errorcount
FROM   #tmp_batch t_batch
       JOIN (SELECT Count(tch.timecard_header_id) AS errorCount,
                    tch.batch_id
             FROM   CapsPay.Tc_Timecard_Header tch
             WHERE  is_calc_error = 1
                    AND tch.is_deleted = 0
             GROUP  BY tch.batch_id) a ON a.batch_id = t_batch.batch_number

-- WEEK_ENDING_DATE
SELECT tch.batch_id,
       Max(tcg.work_start_date) AS work_start_date
INTO   #tmp_batch_max_work_date
FROM   Capspay.Tc_Timecard_Header tch
       INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                   AND tcg.is_deleted = 0
       INNER JOIN #tmp_batch tbat ON tbat.batch_number = tch.batch_id
WHERE  tch.is_deleted = 0
       AND Datename(Dw, ( tcg.work_start_date )) = 'Saturday'
GROUP  BY tch.batch_id

UPDATE #tmp_batch
SET    week_ending_date = Upper(Format(a.week_ending_date, 'MM/dd/yyyy'))
FROM   #tmp_batch t_bat
       JOIN (SELECT CASE
                      WHEN Max(timw.work_start_date) IS NULL THEN ( CASE
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Saturday' THEN Max(tcg.work_start_date)
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Friday' THEN Dateadd(Dd, 1, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Thursday' THEN Dateadd(Dd, 2, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Wednesday' THEN Dateadd(Dd, 3, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Tuesday' THEN Dateadd(Dd, 4, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Monday' THEN Dateadd(Dd, 5, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Sunday' THEN Dateadd(Dd, 6, Max(tcg.work_start_date))
                                                                    END )
                      ELSE Max(tcg.work_start_date)
                    END AS week_ending_date,
                    tch.batch_id
             FROM   Capspay.Tc_Timecard_Header tch
                    INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.is_deleted = 0
                    INNER JOIN #tmp_batch tbat ON tbat.batch_number = tch.batch_id
                    LEFT JOIN #tmp_batch_max_work_date timw ON timw.batch_id = tch.batch_id
             WHERE  tch.is_deleted = 0
             GROUP  BY tch.batch_id) a ON a.batch_id = t_bat.batch_number

--SELECT * FROM #tmp_batch
--SELECT STUFF((SELECT DISTINCT
--                     concat(';', MIN(tcd.g_date), ' - ', MAX(tcd.G_Date))
--              FROM   CapsPay.Tc_Timecard_Header tch
--              JOIN   CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
--                                                    AND tcd.is_deleted = 0
--			WHERE tch.Batch_Id  = 249155
--			--JOIN #tmp_batch tbatch ON tbatch.BATCH_NUMBER = tch.Batch_Id 							  
--              ORDER  BY
--              concat(';', MIN(tcd.g_date), ' - ', MAX(tcd.G_Date))
--              FOR Xml Path ('')), 1, 1, '') AS datesWorked 
DELETE FROM dbo.batch;

INSERT INTO dbo.Batch
            (batch_number,
             htg_batch_number,
             invoice_number,
             work_country,
             work_state,
             work_county,
             work_city,
             on_location,
             pay_date,
             pay_year,
             pay_week,
             pay_month,
             week_ending_date,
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
             episode_id,
             usage_type,
             usage_number,
             dates_worked,
             on_production,
             pay_frequency,
             pension_only,
             use_resident,
             on_camera,
             expect_timecards,
             accept_timecards,
             separate_checks,
             htg_batch_status,
             approved,
             approved_by,
             date_approved,
             empr_pays_pen,
             error_count,
             error_message,
             description,
             tc_description,
             afm_contract_id,
             wrk_sub_div_type,
             wrk_sub_div_code,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT batch_number,
       htg_batch_number,
       invoice_number,
       work_country,
       work_state,
       work_county,
       work_city,
       on_location,
       pay_date,
       pay_year,
       pay_week,
       pay_month,
       week_ending_date,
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
       episode_id,
       usage_type,
       usage_number,
       dates_worked,
       on_production,
       pay_frequency,
       pension_only,
       use_resident,
       on_camera,
       expect_timecards,
       accept_timecards,
       separate_checks,
       htg_batch_status,
       approved,
       approved_by,
       date_approved,
       empr_pays_pen,
       error_count,
       error_message,
       description,
       Substring(tc_description, 0, 50) AS tc_description,
       afm_contract_id,
       wrk_sub_div_type,
       wrk_sub_div_code,
       special_options,
       entry_login_name,
       date_entered,
       time_entered,
       in_use
FROM   #tmp_batch 
