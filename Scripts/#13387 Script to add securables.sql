IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name IN ('AdjustTaxes_RW'))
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
	(   'AdjustTaxes_RW',
		'Adjust ''Amount'' AND ''Calculated ON'' on EorTaxes Screen',
		0,
		0,
		GETDATE(),
		10347
	)
END;

IF NOT EXISTS (   SELECT 1
                  FROM   CapsPay.Sys_Security_Securable
                  WHERE  Securable_Name IN ('AdjustBilling_RW'))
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
	(   'AdjustBilling_RW',
		' Adjust ''Billed on'' on Billing Adjustment Screen',
		0,
		0,
		GETDATE(),
		10347
	)
END;


