IF Object_id('tempdb..#zz_tc_timecard_billing_wc') IS NOT NULL
  DROP TABLE #zz_tc_timecard_billing_wc

IF Object_id('tempdb..#zz_tc_timecard_wc') IS NOT NULL
  DROP TABLE #zz_tc_timecard_wc;

SELECT wc.Timecard_Header_Id,
       wc.Work_State,
       Sum(Amount_Billed_On) AS Amount_Billed_On,
       Sum(Amount_Billed_On) AS taxable_amount,
       Sum(Amount)           AS amount
INTO   #zz_tc_timecard_billing_wc
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Billing_Workers_Comp wc
       INNER JOIN (SELECT DISTINCT timecard_number,
                                   work_state
                   FROM   dbo.timecard_final) t1 ON t1.timecard_number = wc.Timecard_Header_Id
                                                    AND t1.work_state = wc.Work_State
WHERE  wc.Is_Deleted = 0
GROUP  BY wc.Timecard_Header_Id,
          wc.Work_State
ORDER  BY wc.Timecard_Header_Id,
          wc.Work_State;

SELECT t1.tc_row_number,
       wc.Timecard_Header_Id,
       t1.actual_gross     AS actualGross,
       CASE
         WHEN wc.Amount_Billed_On = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * wc.Amount_Billed_On ) / wc.taxable_amount ), 2)
       END                 AS correct_amount_billed_on,
       wc.Amount_Billed_On AS Amount_Billed_On,
       wc.taxable_amount,
       wc.Amount           AS amount,
       t1.work_state,
       t1.Occupation_Id    AS occupationId,
       t1.ssn,
       CASE
         WHEN wc.Amount_Billed_On = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * wc.Amount ) / wc.Amount_Billed_On ), 2)
       END                 AS correct_tax
INTO   #zz_tc_timecard_wc
FROM   #zz_tc_timecard_billing_wc wc
       INNER JOIN dbo.timecard_final t1 ON t1.timecard_number = wc.Timecard_Header_Id
                                           AND t1.work_state = wc.Work_State
ORDER  BY wc.Timecard_Header_Id;

INSERT INTO dbo.tcdist
            (timecard_number,
             pay_code,
             date_worked,
             unlimited_basis,
             units,
             rate,
             distrib_amount,
             account_number,
             production_code,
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
             deal_memo_number,
             episode_id,
             usage_type,
             usage_number,
             occupation_code,
             wcomp_code,
             on_location,
             date_calculated,
             on_production,
             status,
             unit_type,
             union_id,
             work_schedule,
             supplemental,
             ufringe_line,
             vendor_id,
             clc_sub_div_type,
             clc_sub_div_code,
             user_order,
             in_use)
SELECT DISTINCT t1.tc_row_number                           AS timecard_number,
                Concat('WCI', t1.work_state)               AS pay_code,
                NULL                                       AS date_worked,
                t1.Amount_Billed_On                        AS unlimited_basis,
                t1.Amount_Billed_On                        AS units,
                0                                          AS rate,
                t1.Amount                                  AS distrib_amount,
                NULL                                       AS account_number,
                NULL                                       AS production_code,
                NULL                                       AS series_code,
                NULL                                       AS location_code,
                NULL                                       AS set_code,
                NULL                                       AS insurance_code,
                NULL                                       AS free_field_code,
                NULL                                       AS free_field_code2,
                NULL                                       AS free_field_code3,
                NULL                                       AS free_field_code4,
                NULL                                       AS free_field_code5,
                NULL                                       AS free_field_code6,
                NULL                                       AS free_field_code7,
                NULL                                       AS free_field_code8,
                dm.deal_memo_number                        AS deal_memo_number,
                NULL                                       AS episode_id,
                NULL                                       AS usage_type,
                NULL                                       AS usage_number,
                NULL                                       AS occupation_code,
                NULL                                       AS wcomp_code,
                'S'                                        AS on_location,
                Upper(Format(sheet.Pay_Date, 'MM/dd/yyyy')) AS date_calculated,
                NULL                                       AS on_production,
                'N'                                        AS status,
                'A'                                        AS unit_type,
                NULL                                       AS union_id,
                NULL                                       AS work_schedule,
                NULL                                       AS supplemental,
                0                                          AS ufringe_line,
                NULL                                       AS vendor_id,
                NULL                                       AS clc_sub_div_type,
                NULL                                       AS clc_sub_div_code,
                5                                          AS user_order,
                0                                          AS in_use
FROM   #zz_tc_timecard_wc t1
       INNER JOIN dbo.timecard_final t2 ON t2.tc_row_number = t1.tc_row_number
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t1.Timecard_Header_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation eo ON eo.Occupation_Id = t2.Occupation_Id
                                              AND eo.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = eo.Schedule_Occupation_Id
                                                        AND hso.Is_Deleted = 0
       INNER JOIN dbo.cc_occ_code_mapping omap ON omap.occ_code = hso.Occ_Code
                                                  AND omap.caps_job_title = hso.Description
       INNER JOIN dbo.batch b ON b.batch_number = t2.batch_number
       INNER JOIN dbo.dealmemo dm ON t2.ssn = dm.ssn
                                     AND dm.occupation_code = omap.cc_occ_code
                                     AND dm.production_comp = t2.tc_proj_pj_prdco
                                     AND dm.project_number = t2.tc_proj_pj_num
WHERE  tch.Is_Deleted = 0
       AND sheet.Is_Deleted = 0 
