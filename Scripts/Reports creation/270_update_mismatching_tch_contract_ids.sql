SELECT     DISTINCT
           tch.timecard_header_id
INTO       #tmp
FROM       CapsPay.Tc_Timecard_Gross tcg
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                             AND tch.is_deleted = 0
INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                      AND ps.is_deleted = 0
WHERE      tcg.is_deleted = 0
           AND tch.timecard_type_id = 5
GROUP      BY
  tch.timecard_header_id
HAVING
  COUNT(tcg.timecard_gross_id) = 1

UPDATE tch
SET    tch.Contract_Id = tcg.contract_id
FROM   #tmp
       JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = #tmp.timecard_header_id
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                    AND tch.is_deleted = 0
       INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                             AND ps.is_deleted = 0
WHERE  tcg.is_deleted = 0
       AND isnull(tch.contract_id, 0) <> isnull(tcg.contract_id, 0)

IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
  DROP TABLE #tmp 
