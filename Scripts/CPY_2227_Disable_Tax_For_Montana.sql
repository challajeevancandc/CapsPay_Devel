
--  CPY-2227
--  Montana Administrative fund tax. 30-000-0000-ER_SUTA_SC-022 deactivated.



/*  

SELECT * 
FROM CapsPay.Pr_Tax_Type AS ptt
WHERE ptt.State = 'MT'

*/


UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 1,
    Is_Exclude_Eor = 1,
    Updated_By = 10347,
    Updated_On = GETDATE()
--  select * from  CAPSPAY.Pr_Tax_Type 
WHERE Tax_Type = '30-000-0000-ER_SUTA_SC-022';