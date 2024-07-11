

DECLARE @Report_Id INT
SET @Report_Id = (SELECT DISTINCT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_QUICKBOOKS10')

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
VALUES
(   @Report_Id,    -- Report_Id - int
    98,    -- Param_Id - smallint
    DEFAULT, -- Display_Order - smallint
    NULL,    -- Param_Code - varchar(255)
    NULL,    -- Param_Prompt - varchar(255)
    NULL,    -- Source_Sql - varchar(4000)
    NULL,    -- Default_Sql - varchar(4000)
    DEFAULT, -- Is_Required - bit
    DEFAULT, -- Is_Ignore_If_Empty - bit
    DEFAULT, -- Is_Deleted - bit
    DEFAULT, -- Update_Count - int
    GETDATE(),    -- Updated_On - datetime
    30819     -- Updated_By - int
    )

GO

