IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name IN ('WorkList_Client_Approved_On'))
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
	(   'WorkList_Client_Approved_On',
		'Work List Client Approved On Column',
		0,
		0,
		GETDATE(),
		15201
	)
END;