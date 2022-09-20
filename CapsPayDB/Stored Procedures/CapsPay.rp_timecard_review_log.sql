CREATE PROCEDURE CapsPay.rp_timecard_review_log @P_Batch_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN;
    WITH fileUploadLog
    AS (SELECT frl.Source_Id AS batchId,
               fi.Upload_File_Name,
               frl.Process_Type AS step,
               frl.Process_Start_Time AS process_End_time,
               LAG(frl.Process_Start_Time) OVER (PARTITION BY fi.Batch_Id ORDER BY frl.File_Review_Log_Id) AS Process_Start_Time,
               fi.Created_by,
               frl.File_Review_Log_Id
        FROM CapsPay.File_Review_Log frl WITH (NOLOCK)
            JOIN CapsPay.File_Input fi WITH (NOLOCK)
                ON fi.File_Input_Id = frl.File_Input_Id
        WHERE frl.Source_Type = 'batch'
              AND frl.Source_Id = @P_Batch_Id)
    SELECT SUBSTRING(
                        SUBSTRING(fl.Upload_File_Name, 1, LEN(fl.Upload_File_Name) - 9),
                        1,
                        CHARINDEX(
                                     CONVERT(VARCHAR(100), @P_Batch_Id),
                                     SUBSTRING(fl.Upload_File_Name, 1, LEN(fl.Upload_File_Name) - 9),
                                     1
                                 ) - 2
                    ) AS Upload_File_Name,
           fl.step,
           fl.Process_Start_Time,
           fl.process_End_time,
           ISNULL(DATEDIFF(SECOND, fl.Process_Start_Time, fl.process_End_time), 0) AS elapsedTimeInSec,
           fl.Created_by,
           sysusr.User_Id
    FROM fileUploadLog fl
        LEFT JOIN CapsPay.Sys_Security_User sysusr WITH (NOLOCK)
            ON sysusr.Security_User_Id = fl.Created_by
    ORDER BY fl.File_Review_Log_Id;
END;