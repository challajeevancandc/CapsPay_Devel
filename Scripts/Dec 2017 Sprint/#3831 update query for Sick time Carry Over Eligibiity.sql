UPDATE Capspay.Sick_Time_Accrual_Processed_Data
SET    is_eligible = 1,
       Total_Sick_Time_Availble = 0.00
       
FROM   Capspay.Sick_Time_Accrual_Processed_Data prodata
       JOIN Capspay.Sick_Time_Accrual_Rule sickRule ON sickRule.rule_id = prodata.rule_id
													   AND sickRule.State =prodata.Work_State
													   AND sickRule.City = prodata.City
                                                       AND sickRule.is_deleted = 0
WHERE  sickRule.max_accrual_per_year <= prodata.prev_year_sick_time_available
       AND prodata.is_deleted = 0 

UPDATE Capspay.Sick_Time_Accrual_Processed_History_Data
SET    is_eligible = 1,
       Total_Sick_Time_Availble = 0.00
FROM   Capspay.Sick_Time_Accrual_Processed_History_Data prodata
       JOIN Capspay.Sick_Time_Accrual_Rule sickRule ON sickRule.rule_id = prodata.rule_id
	                                                   AND sickRule.State =prodata.Work_State
													   AND sickRule.City = prodata.City
                                                       AND sickRule.is_deleted = 0
WHERE  sickRule.max_accrual_per_year <= prodata.prev_year_sick_time_available
       AND prodata.is_deleted = 0 