IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name IN ('EorEmployeePaperlessW2OptIn_RW'))
BEGIN
    INSERT INTO CapsPay.Sys_Security_Securable
	(
		Securable_Name,
		Description,
		Is_Deleted,
		Update_Count,
		Updated_On,
		Updated_By
	)
	VALUES
	(   'EorEmployeePaperlessW2OptIn_RW',
		'To read/Write Paperless w2 flag ',
		0,
		0,
		GETDATE(),
		10347
	)
END;

