SELECT t1.*, t2.actual_gross FROM 	#tmp_tax_amounts t1
INNER JOIN dbo.timecard_final t2 ON t1.tc_row_number = t2.tc_row_number
WHERE Tax_Type_Id = 4528;

SELECT * FROM CapsPay.Ps_Eor_Tax
WHERE Timecard_Header_Id  = 4229457 AND Tax_Type_Id =  4579 AND Is_Deleted = 0

SELECT * FROM dbo.timecard_final
WHERE timecard_number  = 4229457 AND work_state = 'CA'

SELECT t1.tc_row_number         AS tcRowNumber,
       tax.Timecard_Header_Id   AS timecardHeaderId,
       t1.actual_gross          AS actualGross,
       tax.Amount_Calculated_On AS amountCalculatedOn,
       tax.Amount               AS amount,
       tax.Tax_Type_Id          AS taxTypeId
FROM   CapsPay.Ps_Eor_Tax tax
       INNER JOIN dbo.timecard_final t1 ON t1.timecard_number = tax.Timecard_Header_Id
                                           AND t1.work_state = tax.State
WHERE  tax.Is_Deleted = 0
AND tax.Is_Employee_Tax = 1
ORDER  BY tax.Timecard_Header_Id,
          tax.Tax_Type_Id 

