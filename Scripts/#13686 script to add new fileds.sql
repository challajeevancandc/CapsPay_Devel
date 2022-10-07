
UPDATE CapsPay.Pr_Garnishment_Type
SET Garnishment_Type = 'CHILD SUPPORT',
    Garnishment_Type_Description = 'Child Support'
WHERE Garnishment_Type = 'SUPPORT';
----------------------------------------------------------------------------------------

INSERT INTO CapsPay.Pr_Garnishment_Type
(
    Garnishment_Type,
    Garnishment_Type_Description,
    Value_Number,
    Gl_Acct,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By
)
VALUES
(   'SPOUSE SUPPORT', -- Garnishment_Type - varchar(30)
    'Spouse Support', -- Garnishment_Type_Description - varchar(255)
    NULL,             -- Value_Number - decimal(12, 6)
    '2530-00-00',     -- Gl_Acct - varchar(30)
    0,                -- Is_Deleted - bit
    NULL,             -- Update_Count - int
    GETDATE(),        -- Updated_On - datetime
    10347             -- Updated_By - int
    );

INSERT INTO CapsPay.Pr_Garnishment_Type
(
    Garnishment_Type,
    Garnishment_Type_Description,
    Value_Number,
    Gl_Acct,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By
)
VALUES
(   'VEHICLE',    -- Garnishment_Type - varchar(30)
    'VEHICLE',    -- Garnishment_Type_Description - varchar(255)
    NULL,         -- Value_Number - decimal(12, 6)
    '2510-00-00', -- Gl_Acct - varchar(30)
    0,            -- Is_Deleted - bit
    NULL,         -- Update_Count - int
    GETDATE(),    -- Updated_On - datetime
    10347         -- Updated_By - int
    );

INSERT INTO CapsPay.Pr_Garnishment_Type
(
    Garnishment_Type,
    Garnishment_Type_Description,
    Value_Number,
    Gl_Acct,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By
)
VALUES
(   'EDUCATION',  -- Garnishment_Type - varchar(30)
    'Education',  -- Garnishment_Type_Description - varchar(255)
    NULL,         -- Value_Number - decimal(12, 6)
    '2510-00-00', -- Gl_Acct - varchar(30)
    0,            -- Is_Deleted - bit
    NULL,         -- Update_Count - int
    GETDATE(),    -- Updated_On - datetime
    10347         -- Updated_By - int
    );

INSERT INTO CapsPay.Pr_Garnishment_Type
(
    Garnishment_Type,
    Garnishment_Type_Description,
    Value_Number,
    Gl_Acct,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By
)
VALUES
(   'SHERIFF',   -- Garnishment_Type - varchar(30)
    'SHERIFF',   -- Garnishment_Type_Description - varchar(255)
    NULL,         -- Value_Number - decimal(12, 6)
    '2510-00-00', -- Gl_Acct - varchar(30)
    0,            -- Is_Deleted - bit
    NULL,         -- Update_Count - int
    GETDATE(),    -- Updated_On - datetime
    10347         -- Updated_By - int
    );


INSERT INTO CapsPay.Pr_Garnishment_Type
(
    Garnishment_Type,
    Garnishment_Type_Description,
    Value_Number,
    Gl_Acct,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By
)
VALUES
(   'DEBT',       -- Garnishment_Type - varchar(30)
    'Debt',       -- Garnishment_Type_Description - varchar(255)
    NULL,         -- Value_Number - decimal(12, 6)
    '2510-00-00', -- Gl_Acct - varchar(30)
    0,            -- Is_Deleted - bit
    NULL,         -- Update_Count - int
    GETDATE(),    -- Updated_On - datetime
    10347         -- Updated_By - int
    );



	
INSERT INTO CapsPay.Pr_Garnishment_Type
(
    Garnishment_Type,
    Garnishment_Type_Description,
    Value_Number,
    Gl_Acct,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By
)
VALUES
(   'CHILD_SUPPORT',       -- Garnishment_Type - varchar(30)
    'CHILD_SUPPORT',       -- Garnishment_Type_Description - varchar(255)
    NULL,         -- Value_Number - decimal(12, 6)
    '2530-00-00', -- Gl_Acct - varchar(30)
    0,            -- Is_Deleted - bit
    NULL,         -- Update_Count - int
    GETDATE(),    -- Updated_On - datetime
    10347         -- Updated_By - int
    );



