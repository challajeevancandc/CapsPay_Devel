UPDATE CapsPay.Pr_Pay_Type 
SET Is_Sick_Pay=1
WHERE pay_type IN ('SICK', '91', '432', '328', '004','680','681','682','675','SICK1','704')
AND Is_Deleted=0

 UPDATE 
  CapsPay.Tc_Timecard_Gross
  SET Is_Sick_Pay=1
 WHERE pay_type IN ('SICK', '91', '432', '328', '004','680','681','682','675','SICK1','704')
 AND Is_Deleted=0


