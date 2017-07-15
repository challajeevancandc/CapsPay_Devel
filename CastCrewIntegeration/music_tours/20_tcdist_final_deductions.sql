DELETE FROM dbo.tcdist
WHERE  user_order = 2;

IF Object_id('tempdb..#tmp_deductions') IS NOT NULL
  DROP TABLE #tmp_deductions

SELECT t1.tc_row_number AS tcRowNumber,
       tcd.Timecard_Header_Id AS timecardHeaderId,
       t1.actual_gross AS actualGross,
       tcd.Amount_Calculated_On AS Amount_Billed_On,
       tcd.Amount AS amount,
       tcd.Deduction_Type_Id,
       pt.Deduction_Type,
       t1.Occupation_Id AS occupationId,
       t1.ssn,
       CASE
         WHEN tcd.Amount_Calculated_On = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tcd.Amount ) / tcd.Amount_Calculated_On ), 2)
       END AS correct_deduction_amount
INTO   #tmp_deductions
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Deduction tcd
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Deduction_Type pt ON pt.Deduction_Type_Id = tcd.Deduction_Type_Id
                                                  AND pt.Is_Deleted = 0
       INNER JOIN dbo.timecard_final t1 ON t1.timecard_number = tcd.Timecard_Header_Id
WHERE  tcd.Amount != 0
       AND tcd.Is_Deleted = 0
ORDER  BY tcd.Timecard_Header_Id,
          tcd.Deduction_Type_Id;

UPDATE #tmp_deductions
SET    correct_deduction_amount = t.correct_deduction_amount
                                  + deduction_amount_diff
FROM   #tmp_deductions t
       JOIN (SELECT timecardHeaderId,
                    Deduction_Type_Id,
                    Sum(correct_deduction_amount) AS correct_deduction_amount,
                    Max(amount) - Sum(correct_deduction_amount) AS deduction_amount_diff
             FROM   #tmp_deductions
             GROUP  BY timecardHeaderId,
                       Deduction_Type_Id) AS a ON a.timecardHeaderId = t.timecardHeaderId
                                                  AND a.Deduction_Type_Id = t.Deduction_Type_Id
       JOIN (SELECT timecardHeaderId,
                    Deduction_Type_Id,
                    Max(tcRowNumber) AS tcRowNumber
             FROM   #tmp_deductions
             GROUP  BY timecardHeaderId,
                       Deduction_Type_Id) AS b ON b.tcRowNumber = t.tcRowNumber
                                                  AND b.Deduction_Type_Id = a.Deduction_Type_Id
                                                  AND b.Deduction_Type_Id = t.Deduction_Type_Id
                                                  AND b.timecardHeaderId = a.timecardHeaderId
                                                  AND b.timecardHeaderId = t.timecardHeaderId;

UPDATE #tmp_deductions
SET    Deduction_Type = 'OVPYDED'
WHERE  Deduction_Type IN ( 'RECCS', 'REC', 'RECST' )

UPDATE #tmp_deductions
SET    Deduction_Type = 'IRACAPS'
WHERE  Deduction_Type IN ( 'IRA', 'IRAF' );

UPDATE #tmp_deductions
SET    Deduction_Type = 'ADV'
WHERE  Deduction_Type = 'ADV1';

UPDATE #tmp_deductions
SET    Deduction_Type = 'WIR'
WHERE  Deduction_Type = 'WIRE';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CAABTAX'
WHERE  Deduction_Type = 'CAN-AB';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CABCTAX'
WHERE  Deduction_Type = 'CAN-BC';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CAFEDTAX'
WHERE  Deduction_Type = 'CANADA';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CAMBTAX'
WHERE  Deduction_Type = 'CAN-MB';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CANBTAX'
WHERE  Deduction_Type = 'CAN-NB';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CANSTAX'
WHERE  Deduction_Type = 'CAN-NS';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CAONTAX'
WHERE  Deduction_Type = 'CAN-ON';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CAPETAX'
WHERE  Deduction_Type = 'CAN-PE';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CAQCTAX'
WHERE  Deduction_Type = 'CAN-QC';

UPDATE #tmp_deductions
SET    Deduction_Type = 'CASKTAX'
WHERE  Deduction_Type = 'CAN-SK';

UPDATE #tmp_deductions
SET    Deduction_Type = 'GARNMISC'
WHERE  Deduction_Type = 'OSETGARN';

UPDATE #tmp_deductions
SET    Deduction_Type = 'GARNMISC'
WHERE  Deduction_Type = 'OSET';

UPDATE #tmp_deductions
SET    Deduction_Type = 'GARNMIS1'
WHERE  Deduction_Type = 'OSETGARN2';

UPDATE #tmp_deductions
SET    Deduction_Type = 'MISC2'
WHERE  Deduction_Type IN ( 'MISC3', 'MISC4' );

UPDATE #tmp_deductions
SET    Deduction_Type = 'GARNMIS1'
WHERE  Deduction_Type = 'OSETGARN2';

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
SELECT DISTINCT t1.tcRowNumber AS timecard_number,
                t1.deduction_type AS pay_code,
                NULL AS date_worked,
                t1.Amount_Billed_On AS unlimited_basis,
                t1.Amount_Billed_On AS units,
                0 AS rate,
                t1.Amount AS distrib_amount,
                NULL AS account_number,
                NULL AS production_code,
                NULL AS series_code,
                NULL AS location_code,
                NULL AS set_code,
                NULL AS insurance_code,
                NULL AS free_field_code,
                NULL AS free_field_code2,
                NULL AS free_field_code3,
                NULL AS free_field_code4,
                NULL AS free_field_code5,
                NULL AS free_field_code6,
                NULL AS free_field_code7,
                NULL AS free_field_code8,
                dm.deal_memo_number AS deal_memo_number,
                NULL AS episode_id,
                NULL AS usage_type,
                NULL AS usage_number,
                NULL AS occupation_code,
                NULL AS wcomp_code,
                'S' AS on_location,
                Upper(Format(sheet.Pay_Date, 'MM/dd/yyyy')) AS date_calculated,
                NULL AS on_production,
                'N' AS status,
                'A' AS unit_type,
                NULL AS union_id,
                NULL AS work_schedule,
                NULL AS supplemental,
                0 AS ufringe_line,
                NULL AS vendor_id,
                NULL AS clc_sub_div_type,
                NULL AS clc_sub_div_code,
                2 AS user_order,
                0 AS in_use
FROM   #tmp_deductions t1
       INNER JOIN dbo.timecard_final t2 ON t2.tc_row_number = t1.tcRowNumber
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Deduction_Type pt ON pt.Deduction_Type_Id = t1.Deduction_Type_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t1.timecardHeaderId
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation eo ON eo.Occupation_Id = t1.occupationId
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

IF Object_id('tempdb..#zz_ps_deductions') IS NOT NULL
  DROP TABLE #zz_ps_deductions

SELECT pd.Ps_Deduction_Id,
       pd.Pay_Sheet_Id,
       pd.Eor_Employee_Garnishment_Id,
       pd.Eor_Employee_Minor_Trust_Fund_Id,
       Max(tf.timecard_number) AS timecard_number
INTO   #zz_ps_deductions
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Deduction pd
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = pd.Pay_Sheet_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
       INNER JOIN dbo.timecard tf ON tf.htg_timecard_num = tch.Timecard_Header_Id
WHERE  pd.Is_Deleted = 0
       AND sheet.Is_Deleted = 0
       AND ig.Is_Deleted = 0
       AND tch.Is_Deleted = 0
       AND ig.Eor_Id = 3
       AND Year(ig.Pay_Date) = 2017
       AND ig.Is_Sent_To_Accounting = 1
GROUP  BY pd.Ps_Deduction_Id,
          pd.Pay_Sheet_Id,
          pd.Eor_Employee_Garnishment_Id,
          pd.Eor_Employee_Minor_Trust_Fund_Id;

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
SELECT t1.timecard_number AS timecard_number,
       CASE
         WHEN eog.Garnishment_Type_Id = 1
               OR eog.Garnishment_Type_Id = 3 THEN 'GARNMISC'
         WHEN eog.Garnishment_Type_Id = 2 THEN 'GARNIRS'
         WHEN eog.Garnishment_Type_Id = 4 THEN 'GARNST'
         WHEN eog.Garnishment_Type_Id = 5 THEN 'GARNCS'
         ELSE 'Invalid'
       END AS pay_code,
       NULL AS date_worked,
       pd.Amount_Calculated_On AS unlimited_basis,
       pd.Amount_Calculated_On AS units,
       0 AS rate,
       pd.Amount AS distrib_amount,
       NULL AS account_number,
       NULL AS production_code,
       NULL AS series_code,
       NULL AS location_code,
       NULL AS set_code,
       NULL AS insurance_code,
       NULL AS free_field_code,
       NULL AS free_field_code2,
       NULL AS free_field_code3,
       NULL AS free_field_code4,
       NULL AS free_field_code5,
       NULL AS free_field_code6,
       NULL AS free_field_code7,
       NULL AS free_field_code8,
       dm.deal_memo_number AS deal_memo_number,
       NULL AS episode_id,
       NULL AS usage_type,
       NULL AS usage_number,
       NULL AS occupation_code,
       NULL AS wcomp_code,
       'S' AS on_location,
       Upper(Format(sheet.Pay_Date, 'MM/dd/yyyy')) AS date_calculated,
       NULL AS on_production,
       'N' AS status,
       'A' AS unit_type,
       NULL AS union_id,
       NULL AS work_schedule,
       NULL AS supplemental,
       0 AS ufringe_line,
       NULL AS vendor_id,
       NULL AS clc_sub_div_type,
       NULL AS clc_sub_div_code,
       2 AS user_order,
       0 AS in_use
FROM   #zz_ps_deductions t1
       INNER JOIN dbo.timecard_final t2 ON t2.tc_row_number = t1.timecard_number
                                           AND COALESCE(t1.Eor_Employee_Minor_Trust_Fund_Id, '') = ''
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Deduction pd ON pd.Ps_Deduction_Id = t1.Ps_Deduction_Id
                                             AND pd.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = pd.Pay_Sheet_Id
                                                AND sheet.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Garnishment eog ON eog.Eor_Employee_Garnishment_Id = pd.Eor_Employee_Garnishment_Id
                                                             AND eog.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation eo ON eo.Occupation_Id = t2.Occupation_Id
                                              AND eo.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = eo.Schedule_Occupation_Id
                                                        AND hso.Is_Deleted = 0
       INNER JOIN dbo.cc_occ_code_mapping omap ON omap.occ_code = hso.Occ_Code
                                                  AND omap.caps_job_title = hso.Description
       INNER JOIN dbo.dealmemo dm ON dm.ssn = t2.ssn
                                     AND dm.occupation_code = omap.cc_occ_code
                                     AND dm.production_comp = t2.tc_proj_pj_prdco
                                     AND dm.project_number = t2.tc_proj_pj_num

-- OSETMTF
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
SELECT t1.timecard_number AS timecard_number,
       'OSETMTF' AS pay_code,
       NULL AS date_worked,
       pd.Amount_Calculated_On AS unlimited_basis,
       pd.Amount_Calculated_On AS units,
       0 AS rate,
       pd.Amount AS distrib_amount,
       NULL AS account_number,
       NULL AS production_code,
       NULL AS series_code,
       NULL AS location_code,
       NULL AS set_code,
       NULL AS insurance_code,
       NULL AS free_field_code,
       NULL AS free_field_code2,
       NULL AS free_field_code3,
       NULL AS free_field_code4,
       NULL AS free_field_code5,
       NULL AS free_field_code6,
       NULL AS free_field_code7,
       NULL AS free_field_code8,
       dm.deal_memo_number AS deal_memo_number,
       NULL AS episode_id,
       NULL AS usage_type,
       NULL AS usage_number,
       NULL AS occupation_code,
       NULL AS wcomp_code,
       'S' AS on_location,
       Upper(Format(sheet.Pay_Date, 'MM/dd/yyyy')) AS date_calculated,
       NULL AS on_production,
       'N' AS status,
       'A' AS unit_type,
       NULL AS union_id,
       NULL AS work_schedule,
       NULL AS supplemental,
       0 AS ufringe_line,
       NULL AS vendor_id,
       NULL AS clc_sub_div_type,
       NULL AS clc_sub_div_code,
       2 AS user_order,
       0 AS in_use
FROM   #zz_ps_deductions t1
       INNER JOIN dbo.timecard_final t2 ON t2.tc_row_number = t1.timecard_number
                                           AND COALESCE(t1.Eor_Employee_Minor_Trust_Fund_Id, '') != ''
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Deduction pd ON pd.Ps_Deduction_Id = t1.Ps_Deduction_Id
                                             AND pd.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = pd.Pay_Sheet_Id
                                                AND sheet.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Employee_Minor_Trust_Fund eog ON eog.Eor_Employee_Minor_Trust_Fund_Id = pd.Eor_Employee_Minor_Trust_Fund_Id
                                                                  AND eog.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation eo ON eo.Occupation_Id = t2.Occupation_Id
                                              AND eo.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = eo.Schedule_Occupation_Id
                                                        AND hso.Is_Deleted = 0
       INNER JOIN dbo.cc_occ_code_mapping omap ON omap.occ_code = hso.Occ_Code
                                                  AND omap.caps_job_title = hso.Description
       INNER JOIN dbo.dealmemo dm ON dm.ssn = t2.ssn
                                     AND dm.occupation_code = omap.cc_occ_code
                                     AND dm.production_comp = t2.tc_proj_pj_prdco
                                     AND dm.project_number = t2.tc_proj_pj_num 
