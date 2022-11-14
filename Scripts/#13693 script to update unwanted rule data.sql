UPDATE sp SET sp.is_deleted=1
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE rule_id IN (29,30) AND Work_State!='CA'



UPDATE sp SET sp.is_deleted=1
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
WHERE rule_id IN (29,30) AND Work_State!='CA'



UPDATE sp SET sp.is_deleted=1
FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp
WHERE rule_id IN (29,30) AND Work_State!='CA'



UPDATE sp SET sp.is_deleted=1
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE rule_id IN (29,30) AND Work_State!='CA'



UPDATE sp SET sp.is_deleted=1
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sp
WHERE rule_id IN (29,30) AND Work_State!='CA'


UPDATE sp set is_deleted =1
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp 
WHERE rule_id IN (29,30) AND is_deleted=0 AND Is_Covid_Sick_Time=0 

UPDATE sp set is_deleted =1
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp 
WHERE rule_id IN (29,30) AND is_deleted=0 AND Is_Covid_Sick_Time=0 
