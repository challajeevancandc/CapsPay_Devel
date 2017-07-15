IF Object_id('tempdb..#tmp_billing_fee') IS NOT NULL
  DROP TABLE #tmp_billing_fee

IF Object_id('tempdb..#zz_tc_timecard_billing_fee') IS NOT NULL
  DROP TABLE #zz_tc_timecard_billing_fee

DELETE FROM dbo.tcdist
WHERE user_order = 6;

SELECT fee.Timecard_Header_Id,
       fee.Fee_Type_Id,
       Sum(Amount_Billed_On) AS Amount_Billed_On,
       Sum(Amount)           AS amount
INTO   #zz_tc_timecard_billing_fee
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Billing_Fee fee
       INNER JOIN (SELECT DISTINCT timecard_number FROM dbo.timecard_final) t1 ON t1.timecard_number = fee.Timecard_Header_Id
WHERE  fee.Is_Deleted = 0 AND fee.Amount != 0 -- AND fee.Timecard_Header_Id  = 4160897
GROUP  BY fee.Timecard_Header_Id,
          fee.Fee_Type_Id
ORDER  BY fee.Timecard_Header_Id,
          fee.Fee_Type_Id;

SELECT MAX(t1.tc_row_number)       AS tcRowNumber,
       fee.Timecard_Header_Id AS timecardHeaderId,      
       MAX(fee.Amount_Billed_On)   AS Amount_Billed_On,
       MAX(fee.Amount)             AS amount,
       fee.Fee_Type_Id,
       pt.Fee_Type,
	  MAX(fee.Amount)                   AS correct_fee
INTO   #tmp_billing_fee
FROM   #zz_tc_timecard_billing_fee fee
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cf_Fee_Type pt ON pt.Fee_Type_Id = fee.Fee_Type_Id
                                            AND pt.Is_Deleted = 0
       INNER JOIN dbo.timecard_final t1 ON t1.timecard_number = fee.Timecard_Header_Id
GROUP BY fee.Timecard_Header_Id, fee.Fee_Type_Id, pt.Fee_Type
ORDER  BY fee.Timecard_Header_Id,
          fee.Fee_Type_Id;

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
SELECT DISTINCT t1.tcRowNumber                             AS timecard_number,
                tmap.cc_fee_code                           AS pay_code,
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
                6                                          AS user_order,
                0                                          AS in_use
FROM   #tmp_billing_fee t1
       INNER JOIN dbo.timecard_final t2 ON t2.tc_row_number = t1.tcRowNumber
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cf_Fee_Type pt ON pt.Fee_Type_Id = t1.Fee_Type_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t1.timecardHeaderId
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
       INNER JOIN dbo.cc_handling_fee_mapping tmap ON tmap.fee_code = pt.Fee_Type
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
WHERE  pt.Is_Deleted = 0
       AND tch.Is_Deleted = 0
       AND sheet.Is_Deleted = 0 
	  ;

	  