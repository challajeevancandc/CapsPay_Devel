IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name IN ('EorEmployeeIsW9Fields'))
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
	(   'EorEmployeeIsW9Fields',
		'Securable For W9 Fields',
		0,
		0,
		GETDATE(),
		10347
	)
END;