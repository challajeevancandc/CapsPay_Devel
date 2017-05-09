DELETE FROM tcdist;

IF Object_id('tempdb..#zz_tcdist_gross') IS NOT NULL
  DROP TABLE #zz_tcdist_gross;

IF Object_id('tempdb..#zz_tcdist_employee_tax') IS NOT NULL
  DROP TABLE #zz_tcdist_employee_tax;

IF Object_id('tempdb..#zz_tcdist_billing_tax') IS NOT NULL
  DROP TABLE #zz_tcdist_billing_tax;

IF Object_id('tempdb..#zz_tcdist_fees') IS NOT NULL
  DROP TABLE #zz_tcdist_fees;

IF Object_id('tempdb..#zz_tcdist_wc') IS NOT NULL
  DROP TABLE #zz_tcdist_wc;

IF Object_id('tempdb..#zz_tcdist_deductions') IS NOT NULL
  DROP TABLE #zz_tcdist_deductions;

IF Object_id('tempdb..#zz_distinct_deal_memo') IS NOT NULL
  DROP TABLE #zz_distinct_deal_memo;

IF Object_id('tempdb..#zz_distinct_deal_memo_final') IS NOT NULL
  DROP TABLE #zz_distinct_deal_memo_final;

SELECT t1.ssn,
       tcg.Timecard_Header_Id                      AS timecard_number,
       t2.cc_pay_type                              AS pay_code,
       CASE
         WHEN Datediff(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) = 0 THEN Upper(Format(tcg.Work_Start_Date, 'dd-MMM-yy')) 
         ELSE NULL
       END                                         AS date_worked,
       Sum(tcg.G_Hours)                            AS unlimited_basis,
       Sum(tcg.G_Hours)                            AS units,
       Cast(tcg.G_Calc_Pay_Rate AS DECIMAL(10, 4)) AS rate,
       Sum(tcg.G_Gross)                            AS distrib_amount,
       tcg.Tk1_Val                                 AS account_number,
       NULL                                        AS production_code,
       NULL                                        AS series_code,
       NULL                                        AS location_code,
       NULL                                        AS set_code,
       NULL                                        AS insurance_code,
       NULL                                        AS free_field_code,
       NULL                                        AS free_field_code2,
       NULL                                        AS free_field_code3,
       NULL                                        AS free_field_code4,
       NULL                                        AS free_field_code5,
       NULL                                        AS free_field_code6,
       NULL                                        AS free_field_code7,
       NULL                                        AS free_field_code8,
       t4.deal_memo_number                         AS deal_memo_number,
       NULL                                        AS episode_id,
       NULL                                        AS usage_type,
       NULL                                        AS usage_number,
       t3.cc_occ_code                              occupation_code,
       NULL                                        AS wcomp_code,
       'S'                                         AS on_location,
       NULL                                        AS date_calculated,
       NULL                                        AS on_production,
       'N'                                         AS status,
       'H'                                         AS unit_type,
       NULL                                        AS union_id,
       NULL                                        AS work_schedule,
       NULL                                        AS supplemental,
       0                                           AS ufringe_line,
       NULL                                        AS vendor_id,
       NULL                                        AS clc_sub_div_type,
       NULL                                        AS clc_sub_div_code,
       1                                           AS user_order,
       0                                           AS in_use
INTO   #zz_tcdist_gross
FROM   dbo.timecard t1
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON t1.timecard_number = tch.Timecard_Header_Id
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
       INNER JOIN CapsPay.Em_Occupation eo ON eo.Occupation_Id = tch.Occupation_Id
                                              AND eo.Is_Deleted = 0
       INNER JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = COALESCE(tcg.Schedule_Occupation_Id, eo.Schedule_Occupation_Id)
                                                        AND hso.Is_Deleted = 0
       INNER JOIN dbo.dealmemo t4 ON t4.ssn = t1.ssn
                                     AND t1.tc_proj_pj_prdco = t4.production_comp
                                     AND t1.tc_proj_pj_num = t4.project_number
       LEFT JOIN cc_pay_type_mapping t2 ON t2.pay_type = tcg.Pay_Type
       INNER JOIN cc_occ_code_mapping t3 ON t3.occ_code = hso.Occ_Code
                                            AND t4.occupation_code = t3.cc_occ_code
WHERE  tch.Is_Deleted = 0
       AND tcg.Is_Deleted = 0
 AND tcg.Timecard_Header_Id = 3933546
GROUP  BY t1.ssn,
          tcg.Timecard_Header_Id,
          t2.cc_pay_type,
          CASE
            WHEN Datediff(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) = 0 THEN Upper(Format(tcg.Work_Start_Date, 'dd-MMM-yy')) 
            ELSE NULL
          END,
          Cast(tcg.G_Calc_Pay_Rate AS DECIMAL(10, 4)),
          tcg.Tk1_Val,
          t3.cc_occ_code,
          t4.deal_memo_number;

SELECT DISTINCT t1.ssn,
                t1.timecard_number,
                t1.deal_memo_number
INTO   #zz_distinct_deal_memo
FROM   #zz_tcdist_gross t1;

SELECT *,
       Dense_rank()
         OVER(
           PARTITION BY ssn, timecard_number
           ORDER BY deal_memo_number) row_id
INTO   #zz_distinct_deal_memo_final
FROM   #zz_distinct_deal_memo;


-- SELECT * FROM #zz_tcdist_gross
--DELETE FROM #zz_distinct_deal_memo_final
--WHERE row_id > 1;
SELECT t1.ssn,
       t1.timecard_number,
       map1.cc_tax_code                                AS pay_code,
       NULL                                            AS date_worked,
       Sum(tax.Taxable_Amount)                         AS unlimited_basis,
       Sum(tax.Amount_Billed_On)                       AS units,
       0                                               AS rate,
       Sum(tax.Amount)                                 AS distrib_amount,
       NULL                                            AS account_number,
       NULL                                            AS production_code,
       NULL                                            AS series_code,
       NULL                                            AS location_code,
       NULL                                            AS set_code,
       NULL                                            AS insurance_code,
       NULL                                            AS free_field_code,
       NULL                                            AS free_field_code2,
       NULL                                            AS free_field_code3,
       NULL                                            AS free_field_code4,
       NULL                                            AS free_field_code5,
       NULL                                            AS free_field_code6,
       NULL                                            AS free_field_code7,
       NULL                                            AS free_field_code8,
       t1.deal_memo_number,
       NULL                                            AS episode_id,
       NULL                                            AS usage_type,
       NULL                                            AS usage_number,
       NULL                                            AS occupation_code,
       NULL                                            AS wcomp_code,
       'S'                                             AS on_location,
       Upper(Format(Max(sheet.Pay_Date), 'dd-MMM-yy')) AS date_calculated,
       NULL                                            AS on_production,
       'N'                                             AS status,
       'A'                                             AS unit_type,
       NULL                                            AS union_id,
       NULL                                            AS work_schedule,
       NULL                                            AS supplemental,
       0                                               AS ufringe_line,
       NULL                                            AS vendor_id,
       NULL                                            AS clc_sub_div_type,
       NULL                                            AS clc_sub_div_code,
       2                                               AS user_order,
       0                                               AS in_use
INTO   #zz_tcdist_billing_tax
FROM   CapsPay.Tc_Timecard_Billing_Tax tax
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                                    AND tch.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                AND sheet.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id
                                            AND pt.Is_Deleted = 0
       LEFT JOIN dbo.cc_tax_code_mapping map1 ON map1.description = pt.Description
       INNER JOIN dbo.timecard tc ON tc.timecard_number = tax.Timecard_Header_Id
       INNER JOIN #zz_distinct_deal_memo_final t1 ON t1.timecard_number = tax.Timecard_Header_Id
WHERE  tax.Is_Deleted = 0
GROUP  BY t1.ssn,
          t1.timecard_number,
          map1.cc_tax_code,
          t1.deal_memo_number;

SELECT t1.ssn,
       t1.timecard_number,
       map1.cc_tax_code                           AS pay_code,
       NULL                                       AS date_worked,
       tax.Taxable_Amount                         AS unlimited_basis,
       tax.Amount_Calculated_On                   AS units,
       0                                          AS rate,
       tax.Amount                                 AS distrib_amount,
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
       t1.deal_memo_number,
       NULL                                       AS episode_id,
       NULL                                       AS usage_type,
       NULL                                       AS usage_number,
       NULL                                       AS occupation_code,
       NULL                                       AS wcomp_code,
       'S'                                        AS on_location,
       Upper(Format(sheet.Pay_Date, 'dd-MMM-yy')) AS date_calculated,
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
       3                                          AS user_order,
       0                                          AS in_use
INTO   #zz_tcdist_employee_tax
FROM   CapsPay.Ps_Eor_Tax tax
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                                    AND tch.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                AND sheet.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = tax.Tax_Type_Id
                                            AND pt.Is_Deleted = 0
       LEFT JOIN dbo.cc_tax_code_mapping map1 ON map1.description = pt.Description
       INNER JOIN dbo.timecard tc ON tc.timecard_number = tax.Timecard_Header_Id
       INNER JOIN #zz_distinct_deal_memo_final t1 ON t1.timecard_number = tax.Timecard_Header_Id
WHERE  tax.Is_Deleted = 0
       AND tax.Is_Employee_Tax = 1

-- cc_handling_fee_mapping
SELECT t1.ssn,
       t1.timecard_number,
       map1.cc_fee_code                                AS pay_code,
       NULL                                            AS date_worked,
       Sum(fee.Amount_Billed_On)                       AS unlimited_basis,
       Sum(fee.Amount_Billed_On)                       AS units,
       0                                               AS rate,
       Sum(fee.Amount)                                 AS distrib_amount,
       NULL                                            AS account_number,
       NULL                                            AS production_code,
       NULL                                            AS series_code,
       NULL                                            AS location_code,
       NULL                                            AS set_code,
       NULL                                            AS insurance_code,
       NULL                                            AS free_field_code,
       NULL                                            AS free_field_code2,
       NULL                                            AS free_field_code3,
       NULL                                            AS free_field_code4,
       NULL                                            AS free_field_code5,
       NULL                                            AS free_field_code6,
       NULL                                            AS free_field_code7,
       NULL                                            AS free_field_code8,
       t1.deal_memo_number,
       NULL                                            AS episode_id,
       NULL                                            AS usage_type,
       NULL                                            AS usage_number,
       NULL                                            AS occupation_code,
       NULL                                            AS wcomp_code,
       'S'                                             AS on_location,
       Upper(Format(Max(sheet.Pay_Date), 'dd-MMM-yy')) AS date_calculated,
       NULL                                            AS on_production,
       'N'                                             AS status,
       'A'                                             AS unit_type,
       NULL                                            AS union_id,
       NULL                                            AS work_schedule,
       NULL                                            AS supplemental,
       0                                               AS ufringe_line,
       NULL                                            AS vendor_id,
       NULL                                            AS clc_sub_div_type,
       NULL                                            AS clc_sub_div_code,
       3                                               AS user_order,
       0                                               AS in_use
INTO   #zz_tcdist_fees
FROM   CapsPay.Tc_Timecard_Billing_Fee fee
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = fee.Timecard_Header_Id
                                                    AND tch.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                AND sheet.Is_Deleted = 0
       INNER JOIN CapsPay.Cf_Fee_Type ftype ON ftype.Fee_Type_Id = fee.Fee_Type_Id
                                               AND ftype.Is_Deleted = 0
       INNER JOIN dbo.cc_handling_fee_mapping map1 ON map1.fee_code = ftype.Fee_Type
       INNER JOIN dbo.timecard tc ON tc.timecard_number = fee.Timecard_Header_Id
       INNER JOIN #zz_distinct_deal_memo_final t1 ON t1.timecard_number = fee.Timecard_Header_Id
WHERE  fee.Is_Deleted = 0
GROUP  BY t1.ssn,
          t1.timecard_number,
          map1.cc_fee_code,
          t1.deal_memo_number;

SELECT t1.ssn,
       t1.timecard_number,
       Concat('WCI', wc.State)                         AS pay_code,
       NULL                                            AS date_worked,
       Sum(wc.Amount_Billed_On)                        AS unlimited_basis,
       Sum(wc.Amount_Billed_On)                        AS units,
       0                                               AS rate,
       Sum(wc.Amount)                                  AS distrib_amount,
       NULL                                            AS account_number,
       NULL                                            AS production_code,
       NULL                                            AS series_code,
       NULL                                            AS location_code,
       NULL                                            AS set_code,
       NULL                                            AS insurance_code,
       NULL                                            AS free_field_code,
       NULL                                            AS free_field_code2,
       NULL                                            AS free_field_code3,
       NULL                                            AS free_field_code4,
       NULL                                            AS free_field_code5,
       NULL                                            AS free_field_code6,
       NULL                                            AS free_field_code7,
       NULL                                            AS free_field_code8,
       t1.deal_memo_number,
       NULL                                            AS episode_id,
       NULL                                            AS usage_type,
       NULL                                            AS usage_number,
       NULL                                            AS occupation_code,
       NULL                                            AS wcomp_code,
       'S'                                             AS on_location,
       Upper(Format(Max(sheet.Pay_Date), 'dd-MMM-yy')) AS date_calculated,
       NULL                                            AS on_production,
       'N'                                             AS status,
       'A'                                             AS unit_type,
       NULL                                            AS union_id,
       NULL                                            AS work_schedule,
       NULL                                            AS supplemental,
       0                                               AS ufringe_line,
       NULL                                            AS vendor_id,
       NULL                                            AS clc_sub_div_type,
       NULL                                            AS clc_sub_div_code,
       3                                               AS user_order,
       0                                               AS in_use
INTO   #zz_tcdist_wc
FROM   CapsPay.Tc_Timecard_Billing_Workers_Comp wc
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = wc.Timecard_Header_Id
                                                    AND tch.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                AND sheet.Is_Deleted = 0
       INNER JOIN dbo.timecard tc ON tc.timecard_number = wc.Timecard_Header_Id
       INNER JOIN #zz_distinct_deal_memo_final t1 ON t1.timecard_number = wc.Timecard_Header_Id
WHERE  wc.Is_Deleted = 0
GROUP  BY t1.ssn,
          t1.timecard_number,
          Concat('WCI', wc.State),
          t1.deal_memo_number;

SELECT t1.ssn,
       t1.timecard_number,
       pdt.Deduction_Type                              AS pay_code,
       NULL                                            AS date_worked,
       Sum(tcd.Amount_Calculated_On)                   AS unlimited_basis,
       Sum(tcd.Amount_Calculated_On)                   AS units,
       0                                               AS rate,
       Sum(tcd.Amount)                                 AS distrib_amount,
       NULL                                            AS account_number,
       NULL                                            AS production_code,
       NULL                                            AS series_code,
       NULL                                            AS location_code,
       NULL                                            AS set_code,
       NULL                                            AS insurance_code,
       NULL                                            AS free_field_code,
       NULL                                            AS free_field_code2,
       NULL                                            AS free_field_code3,
       NULL                                            AS free_field_code4,
       NULL                                            AS free_field_code5,
       NULL                                            AS free_field_code6,
       NULL                                            AS free_field_code7,
       NULL                                            AS free_field_code8,
       t1.deal_memo_number,
       NULL                                            AS episode_id,
       NULL                                            AS usage_type,
       NULL                                            AS usage_number,
       NULL                                            AS occupation_code,
       NULL                                            AS wcomp_code,
       'S'                                             AS on_location,
       Upper(Format(Max(sheet.Pay_Date), 'dd-MMM-yy')) AS date_calculated,
       NULL                                            AS on_production,
       'N'                                             AS status,
       'A'                                             AS unit_type,
       NULL                                            AS union_id,
       NULL                                            AS work_schedule,
       NULL                                            AS supplemental,
       0                                               AS ufringe_line,
       NULL                                            AS vendor_id,
       NULL                                            AS clc_sub_div_type,
       NULL                                            AS clc_sub_div_code,
       3                                               AS user_order,
       0                                               AS in_use
INTO   #zz_tcdist_deductions
FROM   CapsPay.Tc_Timecard_Deduction tcd
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                                                    AND tch.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Deduction_Type pdt ON pdt.Deduction_Type_Id = tcd.Deduction_Type_Id
                                                   AND pdt.Is_Deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                AND sheet.Is_Deleted = 0
       INNER JOIN dbo.timecard tc ON tc.timecard_number = tcd.Timecard_Header_Id
       INNER JOIN #zz_distinct_deal_memo_final t1 ON t1.timecard_number = tcd.Timecard_Header_Id
WHERE  tcd.Is_Deleted = 0
GROUP  BY t1.ssn,
          t1.timecard_number,
          pdt.Deduction_Type,
          t1.deal_memo_number;

UPDATE #zz_tcdist_deductions
SET    PAY_CODE = 'OVPYDED'
WHERE  PAY_CODE IN ( 'RECCS', 'REC', 'RECST' )

UPDATE #zz_tcdist_deductions
SET    PAY_CODE = 'IRACAPS'
WHERE  PAY_CODE = 'IRA';

UPDATE #zz_tcdist_deductions
SET    PAY_CODE = 'ADV'
WHERE  PAY_CODE = 'ADV1';

UPDATE #zz_tcdist_deductions
SET    PAY_CODE = 'WIR'
WHERE  PAY_CODE = 'WIRE';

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
SELECT timecard_number,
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
       in_use
FROM   #zz_tcdist_gross;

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
SELECT timecard_number,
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
       in_use
FROM   #zz_tcdist_billing_tax;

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
SELECT timecard_number,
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
       in_use
FROM   #zz_tcdist_employee_tax;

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
SELECT timecard_number,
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
       in_use
FROM   #zz_tcdist_fees; 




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
SELECT timecard_number,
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
       in_use
FROM   #zz_tcdist_wc; 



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
SELECT timecard_number,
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
       in_use
FROM   #zz_tcdist_deductions; 

