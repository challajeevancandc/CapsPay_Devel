IF Object_id('tempdb..#tmp_eor_tax_state') IS NOT NULL
  DROP TABLE #tmp_eor_tax_state

IF Object_id('tempdb..#tmp_eor_tax_fed') IS NOT NULL
  DROP TABLE #tmp_eor_tax_fed

IF Object_id('tempdb..#tmp_billing_tax_state') IS NOT NULL
  DROP TABLE #tmp_billing_tax_state

IF Object_id('tempdb..#tmp_billing_tax_fed') IS NOT NULL
  DROP TABLE #tmp_billing_tax_fed

IF Object_id('tempdb..#zz_tc_timecard_billing_tax') IS NOT NULL
  DROP TABLE #zz_tc_timecard_billing_tax

-- state and city tax calculation
SELECT t1.tc_row_number         AS tcRowNumber,
       tax.Timecard_Header_Id   AS timecardHeaderId,
       t1.actual_gross          AS actualGross,
       CASE
         WHEN tax.Taxable_Amount = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tax.Amount_Calculated_On ) / tax.Taxable_Amount ), 2)
       END                      AS correct_amount_calculated_on,
       tax.Taxable_Amount,
       tax.Amount_Calculated_On AS amountCalculatedOn,
       tax.Amount               AS amount,
       tax.Tax_Type_Id          AS taxTypeId,
       t1.work_state,
       tax.State,
       pt.Description,
       tax.Tax_Type,
       t1.Occupation_Id         AS occupationId,
       t1.ssn,
       CASE
         WHEN tax.Amount_Calculated_On = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tax.Amount ) / tax.Amount_Calculated_On ), 2)
       END                      AS correct_tax
INTO   #tmp_eor_tax_state
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Eor_Tax tax
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id
                                            AND pt.Is_Deleted = 0
       INNER JOIN dbo.timecard_final t1 ON t1.timecard_number = tax.Timecard_Header_Id
                                           AND t1.work_state = tax.State
WHERE  tax.Is_Deleted = 0
       AND tax.State IS NOT NULL
       AND tax.Is_Employee_Tax = 1
ORDER  BY tax.Timecard_Header_Id,
          tax.Tax_Type_Id;

UPDATE #tmp_eor_tax_state
SET    correct_tax = t.correct_tax + tax_amount_diff,
       correct_amount_calculated_on = t.correct_amount_calculated_on
                                      + tax_calculated_on_diff
FROM   #tmp_eor_tax_state t
       JOIN (SELECT timecardHeaderId,
                    taxTypeId,
                    Sum(correct_amount_calculated_on)                           AS correct_amount_calculated_on,
                    Max(amountCalculatedOn) - Sum(correct_amount_calculated_on) AS tax_calculated_on_diff,
                    Sum(correct_tax)                                            AS correct_tax,
                    Max(amount) - Sum(correct_tax)                              AS tax_amount_diff
             FROM   #tmp_eor_tax_state
             GROUP  BY timecardHeaderId,
                       taxTypeId) AS a ON a.timecardHeaderId = t.timecardHeaderId
                                          AND a.taxTypeId = t.taxTypeId
       JOIN (SELECT timecardHeaderId,
                    taxTypeId,
                    Max(tcRowNumber) AS tcRowNumber
             FROM   #tmp_eor_tax_state
             GROUP  BY timecardHeaderId,
                       taxTypeId) AS b ON b.tcRowNumber = t.tcRowNumber
                                          AND b.taxTypeId = a.taxTypeId
                                          AND b.taxTypeId = t.taxTypeId
                                          AND b.timecardHeaderId = a.timecardHeaderId
                                          AND b.timecardHeaderId = t.timecardHeaderId

-- fed tax calculation
SELECT t1.tc_row_number         AS tcRowNumber,
       tax.Timecard_Header_Id   AS timecardHeaderId,
       t1.actual_gross          AS actualGross,
       CASE
         WHEN tax.Taxable_Amount = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tax.Amount_Calculated_On ) / tax.Taxable_Amount ), 2)
       END                      AS correct_amount_calculated_on,
       tax.Taxable_Amount,
       tax.Amount_Calculated_On AS amountCalculatedOn,
       tax.Amount               AS amount,
       tax.Tax_Type_Id          AS taxTypeId,
       t1.work_state,
       tax.State,
       pt.Description,
       tax.Tax_Type,
       t1.Occupation_Id         AS occupationId,
       t1.ssn,
       CASE
         WHEN tax.Amount_Calculated_On = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tax.Amount ) / tax.Amount_Calculated_On ), 2)
       END                      AS correct_tax
INTO   #tmp_eor_tax_fed
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Eor_Tax tax
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id
                                            AND pt.Is_Deleted = 0
       INNER JOIN dbo.timecard_final t1 ON t1.timecard_number = tax.Timecard_Header_Id
-- AND t1.work_state = tax.State
WHERE  tax.Is_Deleted = 0
       AND COALESCE(tax.State, '') = ''
       AND tax.Is_Employee_Tax = 1       
ORDER  BY tax.Timecard_Header_Id,
          tax.Tax_Type_Id;

UPDATE #tmp_eor_tax_fed
SET    correct_tax = t.correct_tax + tax_amount_diff,
       correct_amount_calculated_on = t.correct_amount_calculated_on
                                      + tax_calculated_on_diff
FROM   #tmp_eor_tax_fed t
       JOIN (SELECT timecardHeaderId, taxTypeId,
                    Sum(correct_amount_calculated_on)                           AS correct_amount_calculated_on,
                    Max(amountCalculatedOn) - Sum(correct_amount_calculated_on) AS tax_calculated_on_diff,
                    Sum(correct_tax)                                            AS correct_tax,
                    Max(amount) - Sum(correct_tax)                              AS tax_amount_diff
             FROM   #tmp_eor_tax_fed
             GROUP  BY timecardHeaderId,
                       taxTypeId) AS a ON a.timecardHeaderId = t.timecardHeaderId
                                          AND a.taxTypeId = t.taxTypeId
       JOIN (SELECT timecardHeaderId,
                    taxTypeId,
                    Max(tcRowNumber) AS tcRowNumber
             FROM   #tmp_eor_tax_fed
             GROUP  BY timecardHeaderId,
                       taxTypeId) AS b ON b.tcRowNumber = t.tcRowNumber
                                          AND b.taxTypeId = a.taxTypeId
                                          AND b.taxTypeId = t.taxTypeId
                                          AND b.timecardHeaderId = a.timecardHeaderId
                                          AND b.timecardHeaderId = t.timecardHeaderId

SELECT tax.Timecard_Header_Id,
       tax.Work_State,
       tax.Tax_Type_Id,
       Sum(Amount_Billed_On) AS Amount_Billed_On,
       Sum(Taxable_Amount)   AS taxable_amount,
       Sum(Amount)           AS amount
INTO   #zz_tc_timecard_billing_tax
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Billing_Tax tax
       INNER JOIN (SELECT DISTINCT timecard_number FROM dbo.timecard_final) t1 ON t1.timecard_number = tax.Timecard_Header_Id
WHERE  tax.Is_Deleted = 0
GROUP  BY tax.Timecard_Header_Id,
          tax.Work_State,
          tax.Tax_Type_Id
ORDER  BY tax.Timecard_Header_Id,
          tax.Work_State;

-- state and city tax calculation
SELECT t1.tc_row_number       AS tcRowNumber,
       tax.Timecard_Header_Id AS timecardHeaderId,
       t1.actual_gross        AS actualGross,
       CASE
         WHEN tax.taxable_amount = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tax.Amount_Billed_On ) / tax.taxable_amount ), 2)
       END                    AS correct_amount_billed_on,
       tax.Amount_Billed_On   AS Amount_Billed_On,
       tax.taxable_amount,
       tax.Amount             AS amount,
       tax.Tax_Type_Id        AS taxTypeId,
       t1.work_state,
       pt.Description,
       pt.Tax_Type,
       t1.Occupation_Id       AS occupationId,
       t1.ssn,
       CASE
         WHEN tax.Amount_Billed_On = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tax.Amount ) / tax.Amount_Billed_On ), 2)
       END                    AS correct_tax
INTO   #tmp_billing_tax_state
FROM   #zz_tc_timecard_billing_tax tax
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id
                                            AND pt.Is_Deleted = 0
       INNER JOIN dbo.timecard_final t1 ON t1.timecard_number = tax.Timecard_Header_Id
                                           AND t1.work_state = tax.Work_State
WHERE  tax.Work_State IS NOT NULL
ORDER  BY tax.Timecard_Header_Id,
          tax.Tax_Type_Id;

SELECT t1.tc_row_number       AS tcRowNumber,
       tax.Timecard_Header_Id AS timecardHeaderId,
       t1.actual_gross        AS actualGross,
       CASE
         WHEN tax.Amount_Billed_On = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tax.Amount_Billed_On ) / tax.taxable_amount ), 2)
       END                    AS correct_amount_billed_on,
       tax.Amount_Billed_On   AS Amount_Billed_On,
       tax.taxable_amount,
       tax.Amount             AS amount,
       tax.Tax_Type_Id        AS taxTypeId,
       t1.work_state,
       pt.Description,
       pt.Tax_Type,
       t1.Occupation_Id       AS occupationId,
       t1.ssn,
       CASE
         WHEN tax.Amount_Billed_On = 0 THEN 0
         ELSE Round(( ( t1.actual_gross * tax.Amount ) / tax.Amount_Billed_On ), 2)
       END                    AS correct_tax
INTO   #tmp_billing_tax_fed
FROM   #zz_tc_timecard_billing_tax tax
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id
                                            AND pt.Is_Deleted = 0
       INNER JOIN dbo.timecard_final t1 ON t1.timecard_number = tax.Timecard_Header_Id
-- AND t1.work_state = tax.Work_State
WHERE  COALESCE(tax.Work_State, '') = ''
ORDER  BY tax.Timecard_Header_Id,
          tax.Tax_Type_Id;

UPDATE #tmp_billing_tax_state
SET    correct_amount_billed_on = t.correct_amount_billed_on
                                  + tax_billed_on_diff,
       correct_tax = t.correct_tax + tax_amount_diff
FROM   #tmp_billing_tax_state t
       JOIN (SELECT timecardHeaderId,
                    taxTypeId,
                    Sum(correct_amount_billed_on)                         AS correct_amount_billed_on,
                    Max(Amount_Billed_On) - Sum(correct_amount_billed_on) AS tax_billed_on_diff,
                    Sum(correct_tax)                                      AS correct_tax,
                    Max(amount) - Sum(correct_tax)                        AS tax_amount_diff
             FROM   #tmp_billing_tax_state
             GROUP  BY timecardHeaderId,
                       taxTypeId) AS a ON a.timecardHeaderId = t.timecardHeaderId
                                          AND a.taxTypeId = t.taxTypeId
       JOIN (SELECT timecardHeaderId,
                    taxTypeId,
                    Max(tcRowNumber) AS tcRowNumber
             FROM   #tmp_billing_tax_state
             GROUP  BY timecardHeaderId,
                       taxTypeId) AS b ON b.tcRowNumber = t.tcRowNumber
                                          AND b.taxTypeId = a.taxTypeId
                                          AND b.taxTypeId = t.taxTypeId
                                          AND b.timecardHeaderId = a.timecardHeaderId
                                          AND b.timecardHeaderId = t.timecardHeaderId;

UPDATE #tmp_billing_tax_fed
SET    correct_amount_billed_on = t.correct_amount_billed_on
                                  + tax_billed_on_diff,
       correct_tax = t.correct_tax + tax_amount_diff
FROM   #tmp_billing_tax_fed t
       JOIN (SELECT timecardHeaderId,
                    taxTypeId,
                    Sum(correct_amount_billed_on)                         AS correct_amount_billed_on,
                    Max(Amount_Billed_On) - Sum(correct_amount_billed_on) AS tax_billed_on_diff,
                    Sum(correct_tax)                                      AS correct_tax,
                    Max(amount) - Sum(correct_tax)                        AS tax_amount_diff
             FROM   #tmp_billing_tax_fed
             GROUP  BY timecardHeaderId,
                       taxTypeId) AS a ON a.timecardHeaderId = t.timecardHeaderId
                                          AND a.taxTypeId = t.taxTypeId
       JOIN (SELECT timecardHeaderId,
                    taxTypeId,
                    Max(tcRowNumber) AS tcRowNumber
             FROM   #tmp_billing_tax_fed
             GROUP  BY timecardHeaderId,
                       taxTypeId) AS b ON b.tcRowNumber = t.tcRowNumber
                                          AND b.taxTypeId = a.taxTypeId
                                          AND b.taxTypeId = t.taxTypeId
                                          AND b.timecardHeaderId = a.timecardHeaderId
                                          AND b.timecardHeaderId = t.timecardHeaderId;



-- Insert employee taxes
TRUNCATE TABLE dbo.ps_eor_tax_final;

DELETE FROM dbo.tcdist
WHERE  user_order = 3;

INSERT INTO dbo.ps_eor_tax_final
            (tc_row_number,
             timecard_header_id,
             occupation_id,
             ssn,
             tax_type_id,
             amount_calculated_on,
             amount,
		   state)
SELECT tcRowNumber,
       timecardheaderid,
       occupationId,
       ssn,
       taxTypeId,
       correct_amount_calculated_on,
       correct_tax,
	  work_state
FROM   #tmp_eor_tax_fed
UNION ALL 
SELECT tcRowNumber,
       timecardheaderid,
       occupationId,
       ssn,
       taxTypeId,
       correct_amount_calculated_on,
       correct_tax,
	  work_state
FROM   #tmp_eor_tax_state
;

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
                CASE WHEN tmap.cc_tax_code IS NOT NULL THEN tmap.cc_tax_code 
				 WHEN pt.tax_type LIKE '%EIT%' THEN 'PAPSD' 
				 WHEN pt.tax_type LIKE '%LST%' THEN 'LSTVAR'
				 WHEN pt.Tax_Type_Id = 9069 THEN CONCAT(t1.state, 'FUTA')
				 ELSE null END AS pay_code,
                NULL                                       AS date_worked,
                t1.Amount_Calculated_On                    AS unlimited_basis,
                t1.Amount_Calculated_On                    AS units,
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
                CASE WHEN pt.tax_type LIKE '%EIT%' THEN 'PSD' ELSE NULL END  AS clc_sub_div_type,
                pt.Psd_Code                                       AS clc_sub_div_code,
                3                                          AS user_order,
                0                                          AS in_use
FROM   ps_eor_tax_final t1
       INNER JOIN dbo.timecard_final t2 ON t2.tc_row_number = t1.tc_row_number
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Tax_Type pt ON pt.Tax_Type_Id = t1.Tax_Type_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t1.Timecard_Header_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
       LEFT JOIN dbo.cc_tax_code_mapping tmap ON tmap.description = pt.Description
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation eo ON eo.Occupation_Id = t1.Occupation_Id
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
	  -- AND t1.tc_row_number = 26411





TRUNCATE TABLE dbo.ps_eor_tax_final;

DELETE FROM dbo.tcdist
WHERE  user_order = 4;

INSERT INTO dbo.ps_eor_tax_final
            (tc_row_number,
             timecard_header_id,
             occupation_id,
             ssn,
             tax_type_id,
             amount_calculated_on,
             amount,
		   state)
SELECT tcRowNumber,
       timecardheaderid,
       occupationId,
       ssn,
       taxTypeId,
       correct_amount_billed_on,
       correct_tax,
	  work_state
FROM   #tmp_billing_tax_fed
UNION ALL 
SELECT tcRowNumber,
       timecardheaderid,
       occupationId,
       ssn,
       taxTypeId,
       correct_amount_billed_on,
       correct_tax,
	  work_state
FROM   #tmp_billing_tax_state
;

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
                CASE WHEN tmap.cc_tax_code IS NOT NULL THEN tmap.cc_tax_code 
				 WHEN pt.tax_type LIKE '%EIT%' THEN 'PAPSD' 
				 WHEN pt.tax_type LIKE '%LST%' THEN 'LSTVAR'
				 WHEN pt.Tax_Type_Id = 9069 THEN CONCAT(t1.state, 'FUTA')
				 ELSE null END AS pay_code,
                NULL                                       AS date_worked,
                t1.Amount_Calculated_On                    AS unlimited_basis,
                t1.Amount_Calculated_On                    AS units,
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
                CASE WHEN pt.tax_type LIKE '%EIT%' THEN 'PSD' ELSE NULL END AS clc_sub_div_type,
                pt.Psd_Code                                       AS clc_sub_div_code,
                4                                          AS user_order,
                0                                          AS in_use
FROM   ps_eor_tax_final t1
       INNER JOIN dbo.timecard_final t2 ON t2.tc_row_number = t1.tc_row_number
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Tax_Type pt ON pt.Tax_Type_Id = t1.Tax_Type_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = t1.Timecard_Header_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
       LEFT JOIN dbo.cc_tax_code_mapping tmap ON tmap.description = pt.Description
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation eo ON eo.Occupation_Id = t1.Occupation_Id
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
	   
UPDATE dbo.tcdist
SET pay_code = 'ORTRIMET'
WHERE pay_code = 'TRIMET';	   