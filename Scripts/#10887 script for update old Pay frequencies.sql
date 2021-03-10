
UPDATE Capspay.tc_timecard_header SET Pay_Freq='W' WHERE Pay_Freq='Weekly' AND is_deleted=0

UPDATE Capspay.tc_timecard_header SET Pay_Freq='BW' WHERE Pay_Freq='Bi-Weekly' AND is_deleted=0

UPDATE Capspay.tc_timecard_header SET Pay_Freq='SM' WHERE Pay_Freq='Semi-Mthly' AND is_deleted=0

UPDATE Capspay.tc_timecard_header SET Pay_Freq='M' WHERE Pay_Freq='Monthly' AND is_deleted=0