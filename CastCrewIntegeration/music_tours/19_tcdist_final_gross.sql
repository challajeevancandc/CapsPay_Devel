IF Object_id('tempdb..#zz_tcdist_gross') IS NOT NULL
  DROP TABLE #zz_tcdist_gross;

SELECT t1.tc_row_number,
       t4.ssn,
       tcg.Timecard_Header_Id                      AS timecard_number,
       t2.cc_pay_type                              AS pay_code,
       CASE
         WHEN Datediff(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) = 0 THEN Upper(Format(tcg.Work_Start_Date, 'MM/dd/yyyy'))
         ELSE NULL
       END                                         AS date_worked,
       Sum(tcg.G_Hours)                            AS unlimited_basis,
       Sum(tcg.G_Hours)                            AS units,
       ABS(tcg.G_Calc_Pay_Rate) AS rate,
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
FROM   dbo.timecard_final t1
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON t1.timecard_number = tch.Timecard_Header_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Work_State = t1.work_state
                                                   AND t1.Occupation_Id = tcg.Occupation_Id
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Em_Occupation eo ON t1.Occupation_Id = eo.Occupation_Id
                                              AND eo.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Hg_Schedule_Occupation hso ON hso.Schedule_Occupation_Id = eo.Schedule_Occupation_Id
                                                        AND hso.Is_Deleted = 0
       LEFT JOIN cc_pay_type_mapping t2 ON t2.pay_type = tcg.Pay_Type
       INNER JOIN cc_occ_code_mapping t3 ON t3.occ_code = hso.Occ_Code AND t3.caps_job_title = hso.Description
       INNER JOIN dbo.dealmemo t4 ON t4.ssn = t1.ssn
                                     AND t1.tc_proj_pj_prdco = t4.production_comp
                                     AND t1.tc_proj_pj_num = t4.project_number
							  AND t4.occupation_code  = t3.cc_occ_code
WHERE  tch.Is_Deleted = 0
       AND tcg.Is_Deleted = 0
-- AND tcg.Timecard_Header_Id = 4229457
GROUP  BY t4.ssn,
          t1.tc_row_number,
          tcg.Timecard_Header_Id,
          t2.cc_pay_type,
          CASE
            WHEN Datediff(DAY, tcg.Work_Start_Date, tcg.Work_End_Date) = 0 THEN Upper(Format(tcg.Work_Start_Date, 'MM/dd/yyyy'))
            ELSE NULL
          END,
          ABS(tcg.G_Calc_Pay_Rate),
          tcg.Tk1_Val,
          t3.cc_occ_code,
          t4.deal_memo_number;


TRUNCATE TABLE dbo.tcdist;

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
SELECT tc_row_number,
       pay_code,
       date_worked,
       unlimited_basis,
       units,
       CAST(rate AS DECIMAL(12, 4)),
	  CAST(distrib_amount AS DECIMAL(12, 2)),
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
