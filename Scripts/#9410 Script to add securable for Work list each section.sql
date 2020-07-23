IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name IN ('WorkList_Masterfiled',
											'WorkList_Checked_Keyed',
											'WorkList_QC_QA',
											'WorkList_Audit_Sent',
											'WorkList_Followed_Up',
											'WorkList_Notes' ))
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
	(   'WorkList_Masterfiled',
		'Work List Masterfiled Column',
		0,
		0,
		GETDATE(),
		15201
	),
	(   'WorkList_Checked_Keyed',
		'Work List Checked Keyed Column',
		0,
		0,
		GETDATE(),
		15201
	),
	(   'WorkList_QC_QA',
		'Work List QC QA Column',
		0,
		0,
		GETDATE(),
		15201
	),
	(   'WorkList_Audit_Sent',
		'Work List Audit Sent Column',
		0,
		0,
		GETDATE(),
		15201
	),
	(   'WorkList_Followed_Up',
		'Work List Followed Up Column',
		0,
		0,
		GETDATE(),
		15201
	),
	(   'WorkList_Notes',
		'Work List Notes Column',
		0,
		0,
		GETDATE(),
		15201
	)
END;