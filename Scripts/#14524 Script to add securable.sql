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
    (
        'ClProctocolFrFollowUpHour_RW',   -- Securable_Name - varchar(45)
        'Client protocols FR follow up hours read & write',   -- Description - varchar(255)
        0,   -- Is_Deleted - bit
        0,   -- Update_Count - int
        GETDATE(),   -- Updated_On - datetime
        10347    -- Updated_By - int
    )


