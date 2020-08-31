BEGIN
    IF NOT EXISTS (   SELECT 1
                      FROM   CapsPay.Sys_Security_Securable
                      WHERE  Securable_Name = 'ClClientCOI_RO' )
    BEGIN
        INSERT INTO CapsPay.Sys_Security_Securable ( Securable_Name,
                                                        Description,
                                                        Is_Deleted,
                                                        Update_Count,
                                                        Updated_On,
                                                        Updated_By )
        VALUES ( 'ClClientCOI_RO',  -- Securable_Name - varchar(45)
                 'Client COI**READ ONLY**', -- Description - varchar(255)
                 0,           -- Is_Deleted - bit
                 0,           -- Update_Count - int
                 GETDATE(),   -- Updated_On - datetime
                 15201        -- Updated_By - int
        );
    END;
    
    DECLARE @Sys_Security_Securable_Id INT = (SELECT TOP 1 Security_Securable_Id
                                              FROM   CapsPay.Sys_Security_Securable
                                              WHERE  Securable_Name = 'ClClientCOI_RO');
    
    IF NOT EXISTS (SELECT 1
                   FROM   CapsPay.Sys_Security_Securable_API_URL
                   WHERE  API_URL_Id IN (54)
    					  AND Sys_Security_Securable_Id = @Sys_Security_Securable_Id)
    BEGIN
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
    VALUES
    (   54,         -- API_URL_Id - int
        @Sys_Security_Securable_Id,         -- Sys_Security_Securable_Id - int
        0,      -- Is_Deleted - bit
        GETDATE(), -- Created_On - datetime
        15201,         -- Created_By - int
        GETDATE(), -- Updated_On - datetime
        15201          -- Updated_By - int
        )
    END;
END