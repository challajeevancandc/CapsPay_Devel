/*query executed in 3 min in Stage environment*/
IF OBJECT_ID('tempdb..#tmp_aggrt') IS NOT NULL
  DROP TABLE #tmp_aggrt;

IF OBJECT_ID('tempdb..#tmp_impacted_tcg') IS NOT NULL
  DROP TABLE #tmp_impacted_tcg;

SELECT     tcg.work_start_date,
           tch.eor_employee_id,
           cc.client_id,
           cc.eor_id,
           SUM(tcg.g_hours) AS G_Hours,
           SUM(tcg.sick_time_hours) AS Sick_Time_Hours
INTO       #tmp_aggrt
FROM       CapsPay.Tc_Timecard_Gross tcg
JOIN       CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                             AND tch.is_deleted = 0
JOIN       CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                     AND pt.is_deleted = 0
                                     AND pt.is_sicktime_accrual = 1
JOIN       CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                  AND pb.is_deleted = 0
JOIN       CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                    AND cp.is_deleted = 0
                                    AND cp.is_sick_time_accrual = 1
JOIN       CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
                                   AND cc.is_deleted = 0
                                   AND cc.is_sick_time_accrual = 1
INNER JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.schedule_occupation_id = tcg.schedule_occupation_id
                                                 AND hso.is_deleted = 0
JOIN       CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                      AND ps.is_deleted = 0
JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                          AND ig.is_deleted = 0
WHERE      tcg.is_deleted = 0
           AND ig.is_sent_to_accounting = 1
           AND tch.is_sick_time_processed = 1
           AND tch.eor_employee_id IS NOT NULL
           AND ((hso.[description] LIKE '%EXEMPT%'
                 AND hso.[description] NOT LIKE '%NON EXEMPT%')
                 OR cc.eor_id = 3)
GROUP      BY
  tcg.work_start_date,
  tch.eor_employee_id,
  cc.client_id,
  cc.eor_id
HAVING
  SUM(tcg.g_hours) > 1
  AND SUM(tcg.g_hours) != SUM(tcg.sick_time_hours)

SELECT     DISTINCT
           tcg.timecard_gross_id
INTO       #tmp_impacted_tcg
FROM       #tmp_aggrt aggrt
JOIN       CapsPay.Pr_Invoice_Group ig ON ig.client_id = aggrt.client_id
                                          AND ig.is_deleted = 0
                                          AND ig.eor_id = aggrt.eor_id
                                          AND ig.is_sent_to_accounting = 1
JOIN       CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = aggrt.eor_employee_id
                                      AND ps.invoice_group_id = ig.invoice_group_id
                                      AND ps.is_deleted = 0
                                      AND ig.eor_id = aggrt.eor_id
JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                             AND tch.is_deleted = 0
                                             AND tch.is_sick_time_processed = 1
JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                            AND tcg.is_deleted = 0
                                            AND tcg.work_start_date = aggrt.work_start_date
INNER JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.schedule_occupation_id = tcg.schedule_occupation_id
                                                 AND hso.is_deleted = 0
JOIN       CapsPay.Cl_Client cc ON cc.client_id = ig.client_id
                                   AND cc.is_deleted = 0

UPDATE tcg
SET    tcg.Sick_Time_Hours = G_Hours
FROM   CapsPay.Tc_Timecard_Gross tcg
       JOIN #tmp_impacted_tcg itcg ON itcg.timecard_gross_id = tcg.timecard_gross_id
                                      AND tcg.is_deleted = 0
WHERE  tcg.is_deleted = 0 
