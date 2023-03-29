IF NOT EXISTS (SELECT * FROM CapsPay.Rp_Param WHERE Param_Name='p_Batch' AND Is_Deleted=0)
BEGIN

INSERT INTO CapsPay.Rp_Param
(
   
    [Param_Name],
    [Param_Prompt],
    [Param_Type],
    [Param_Java_Type],
    [Filter],
    [Source_Sql],
    [Source_Table],
    [Source_Display_Value],
    [Source_Report_Value],
    [Default_Sql],
    [Param_Dependent],
    [Is_Fixed_Dependent],
    [Is_Ignore_If_Empty],
    [Is_Deleted],
    [Update_Count],
    [Updated_On],
    [Updated_By]
)
VALUES
( 'p_Batch', 'Batch Id', 'GENERICTEXT', 'java.lang.Long', 'pa_batch.batch_id', NULL, 'pa_batch',
 'batch_id', 'batch_id', NULL, 'pClient', 0, 0, 0, 0, GETDATE(), 10347);


 DECLARE @P_Report_id INT =(SELECT Report_Id FROM capspay.rp_report WHERE Report_Code='BATCH_COVER_SHEET' AND Is_Deleted=0)

 DECLARE @p_Param_Id INT =( SELECT Param_Id FROM CapsPay.Rp_Param WHERE Param_Name='p_Batch' AND Is_Deleted=0)


 DECLARE @P_param_invoice INT =(SELECT Param_Id FROM CapsPay.Rp_Param WHERE Param_Name='pInvoice_Group' AND Is_Deleted=0)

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
 (   @P_Report_id,    -- Report_Id - int
     @P_param_invoice,    -- Param_Id - smallint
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
     10347     -- Updated_By - int
     )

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
 (   @P_Report_id,    -- Report_Id - int
     @p_Param_Id,    -- Param_Id - smallint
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
     10347     -- Updated_By - int
     )

END 
ELSE 
BEGIN
SELECT 'Already exists'
END 
