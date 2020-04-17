UPDATE CapsPay.Eo_Eor_Employee_W4_State
SET    Internal_Param_Name = 'REDUCED_WH_AMT'
WHERE  State = 'CT'
       AND Is_Deleted = 0
       AND Internal_Param_Name = 'REDUCEDWITHHOLDING';

UPDATE CapsPay.Eo_Eor_Employee_W4_State
SET    Value = 'H'
WHERE  State = 'GU'
       AND Is_Deleted = 0
       AND Internal_Param_Name = 'FILINGSTATUS'
	   AND Value = 'MH';

UPDATE CapsPay.Eo_Eor_Employee_W4_State
SET    Value = 'H'
WHERE  State = 'MP'
       AND Is_Deleted = 0
       AND Internal_Param_Name = 'FILINGSTATUS'
	   AND Value = 'MH';

UPDATE CapsPay.Eo_Eor_Employee_W4_State
SET    Value = 'MJ'
WHERE  State = 'VT'
       AND Is_Deleted = 0
       AND Internal_Param_Name = 'FILINGSTATUS'
	   AND Value IN ('M', 'CU');

UPDATE CapsPay.Eo_Eor_Employee_W4_State
SET    Value = 'MH'
WHERE  State = 'VT'
       AND Is_Deleted = 0
       AND Internal_Param_Name = 'FILINGSTATUS'
	   AND Value IN ('CUH');

UPDATE CapsPay.Eo_Eor_Employee_W4_State
SET    Value = 'H'
WHERE  State = 'VI'
       AND Is_Deleted = 0
       AND Internal_Param_Name = 'FILINGSTATUS'
	   AND Value = 'MH';