UPDATE CapsPay.Sys_Security_Securable_API_URL SET Is_Deleted = 1 WHERE API_URL_Id IN (652,653);
UPDATE CapsPay.API_URLs SET Is_Deleted = 1  WHERE API_URL_Id IN (652,653);
UPDATE CapsPay.Sys_Security_Securable SET Is_Deleted = 1 WHERE Securable_Name = 'AutomationIngestion'
