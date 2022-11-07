IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name IN ('ProjectOnBoardToStudioPlusFlag_RW'))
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
	(   'ProjectOnBoardToStudioPlusFlag_RW',
		'Project On board to studio plus flag permission',
		0,
		0,
		GETDATE(),
		10347
	)
END
Else 
Begin 
Print 'Already Exists'
return
end


