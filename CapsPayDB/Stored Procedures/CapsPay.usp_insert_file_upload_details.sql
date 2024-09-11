SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_insert_file_upload_details 
@P_Batch_Id BIGINT,
@P_File_Name VARCHAR(300),
@P_File_Type VARCHAR(50),
@P_Created_By INT,
@P_Source_Type VARCHAR(5),
@P_Process_Type VARCHAR(8000),
@P_Exception_Message VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN TRY
DECLARE @fileInputId TABLE (fileInputId int);
DECLARE @filipId INT;

BEGIN TRAN fileinput
INSERT INTO CapsPay.File_Input
(
    Batch_Id,
    Upload_File_Name,
    File_Reference_Id,
    Is_Reviewed,
    File_Type,
    Created_On,
    Created_by,
    Updated_On,
    Updated_By,
	Is_Deleted
) OUTPUT Inserted.File_Input_Id AS fileInputId INTO @fileInputId
VALUES
(   @P_Batch_Id,    -- Batch_Id - bigint
    @P_File_Name,    -- Upload_File_Name - varchar(300)
    NULL,    -- File_Reference_Id - varchar(200)
    0, -- Is_Reviewed - bit
    @P_File_Type,    -- File_Type - varchar(10)
    GETDATE(), -- Created_On - datetime
    @P_Created_By,    -- Created_by - int
    NULL,    -- Updated_On - datetime
    NULL,     -- Updated_By - int
	0     -- Is_Deleted - smallint
    )

COMMIT TRAN fileinput

SELECT @filipId=fileInputId
FROM @fileInputId

BEGIN TRAN filereviewlog
INSERT INTO CapsPay.File_Review_Log
(
    Source_Id,
    Source_Type,
    File_Input_Id,
    Process_Type,
    Process_Start_Time,
    Updated_By,
	Exception_Message
)
VALUES
(   @P_Batch_Id,      -- Source_Id - bigint
    @P_Source_Type,      -- Source_Type - varchar(5)
    @filipId,         -- File_Input_Id - bigint
    @P_Process_Type,      -- Process_Type - varchar(50)
    GETDATE(), -- Process_Start_Time - datetime
    @P_Created_By,       -- Updated_By - int
	@P_Exception_Message
    )
COMMIT TRAN filereviewlog

SELECT * FROM @fileInputId;
END TRY
BEGIN CATCH
ROLLBACK TRAN fileinput;
ROLLBACK TRAN filereviewlog;
SELECT 0 AS fileInputId;
			THROW;
		END CATCH;
END;
GO
