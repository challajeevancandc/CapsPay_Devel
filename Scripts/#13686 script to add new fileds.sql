---------------------------------------------------------------------------------------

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
(   'VECHICLE',    -- Garnishment_Type - varchar(30)
    'Vehicle',    -- Garnishment_Type_Description - varchar(255)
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
(   'SHERRIFF',   -- Garnishment_Type - varchar(30)
    'Sherriff',   -- Garnishment_Type_Description - varchar(255)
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




