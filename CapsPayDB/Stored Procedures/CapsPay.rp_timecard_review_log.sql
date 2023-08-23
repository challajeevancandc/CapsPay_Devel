CREATE PROCEDURE CapsPay.rp_timecard_review_log 
  @P_Batch_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN;
    WITH fileUploadLog
    AS (SELECT frl.Source_Id AS batchId,
               SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9 - LEN(CONVERT(VARCHAR(100), @P_Batch_Id)) - 1) AS Upload_File_Name,
               frl.Process_Type AS step,
               frl.Process_Start_Time AS process_End_time,
               LAG(frl.Process_Start_Time) OVER (PARTITION BY fi.Batch_Id, SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9 - LEN(CONVERT(VARCHAR(100), @P_Batch_Id)) - 1),fi.File_Input_Id ORDER BY frl.File_Review_Log_Id) AS Process_Start_Time,
               frl.Updated_By AS Created_by,
               frl.File_Review_Log_Id,
			   fi.File_Input_Id 
        FROM CapsPay.File_Review_Log frl WITH (NOLOCK)
            JOIN CapsPay.File_Input fi WITH (NOLOCK)
                ON fi.File_Input_Id = frl.File_Input_Id
        WHERE frl.Source_Type = 'batch'
			  AND fi.File_Type='TIMECARD_REVIEW'
              AND frl.Source_Id = @P_Batch_Id)
    SELECT fl.Upload_File_Name AS Upload_File_Name,
           fl.step,
           fl.Process_Start_Time,
           fl.process_End_time,
           ISNULL(DATEDIFF(SECOND, fl.Process_Start_Time, fl.process_End_time), 0) AS elapsedTimeInSec,
           fl.Created_by,
           sysusr.User_Id
    FROM fileUploadLog fl
        LEFT JOIN CapsPay.Sys_Security_User sysusr WITH (NOLOCK)
            ON sysusr.Security_User_Id = fl.Created_by
    ORDER BY fl.Upload_File_Name,fl.File_Input_Id,fl.File_Review_Log_Id;
END;


--SELECT * FROM CapsPay.File_Input WHERE Batch_Id=1455284