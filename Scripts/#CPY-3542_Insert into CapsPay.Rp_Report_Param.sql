IF NOT EXISTS (
    SELECT 1
    FROM CapsPay.Rp_Report_Param
    WHERE Report_Id = 1138
)
BEGIN
INSERT INTO CapsPay.Rp_Report_Param
(
    Report_Id,
    Param_Id,
    Display_Order,
    Param_Code,
    Param_Prompt,
    Source_Sql,
    Default_Sql,
    Is_Required,
    Is_Ignore_If_Empty,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By
)
SELECT 1138,
       Param_Id,
       Display_Order,
       Param_Code,
       Param_Prompt,
       Source_Sql,
       Default_Sql,
       Is_Required,
       Is_Ignore_If_Empty,
       Is_Deleted,
       Update_Count,
       GETDATE(),
       30819
	FROM CapsPay.Rp_Report_Param
	WHERE Report_Id = 1076;
END;