
INSERT INTO CapsPay.Sys_Security_Securable_API_URL
(
    API_URL_Id,
    Sys_Security_Securable_Id,
    Is_Deleted,
    Created_On,
    Created_By,
    Updated_On,
    Updated_By
)

	SELECT  API_URL_Id,
    114 AS Sys_Security_Securable_Id,
    Is_Deleted,
    Created_On,
    Created_By,
    Updated_On,
    Updated_By
	FROM CapsPay.Sys_Security_Securable_API_URL WHERE Sys_Security_Securable_Id=78

