IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable
               WHERE  Securable_Name IN ('HgRuleSpreadOfHoursAssignment','HgRuleSpreadOfHoursAssignment_RO'))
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
(   'HgRuleSpreadOfHoursAssignment',        -- Securable_Name - varchar(45)
    'Spread Of Hours Rules Assignment',        -- Description - varchar(255)
    0,      -- Is_Deleted - bit
    0,         -- Update_Count - int
    GETDATE(), -- Updated_On - datetime
    0          -- Updated_By - int
),
(   'HgRuleSpreadOfHoursAssignment_RO',        -- Securable_Name - varchar(45)
    'Spread Of Hours Rules Assignment **READ ONLY**',        -- Description - varchar(255)
    0,      -- Is_Deleted - bit
    0,         -- Update_Count - int
    GETDATE(), -- Updated_On - datetime
    0          -- Updated_By - int
)
END;