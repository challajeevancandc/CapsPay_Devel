--update is_deleted = 1 and is_latest = 0 for the employees with a null mailing address (Eo_Eor_Employee_Address)

UPDATE eor_add
SET eor_add.Is_Deleted = 1,
	eor_add.Is_Latest = 0,
	eor_add.Updated_By = 10347,
	eor_add.Updated_On = GETDATE()
FROM CapsPay.Eo_Eor_Employee_Address eor_add
LEFT JOIN CapsPay.Ps_Pay_Sheet ps ON eor_add.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Mail_Id
WHERE eor_add.Addr_Line_1 is null
AND eor_add.City IS NULL
AND eor_add.State IS NULL
AND eor_add.Zip IS NULL
AND eor_add.Country IS NULL
AND eor_add.Is_Deleted = 0
AND eor_add.Is_Latest = 1
AND eor_add.Addr_Type = 'M'
AND ps.Eor_Employee_Address_Mail_Id IS NULL