CREATE PROCEDURE CapsPay.rp_timecard_review_log   @P_Batch_Id BIGINT,
@P_Report_Id BIT -- 0 -Review Log, 1 - DD Log
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
IF(@P_Report_Id=0)
BEGIN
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
              AND frl.Source_Id = @P_Batch_Id
			  AND (frl.Process_Type NOT LIKE ('%DD Comments%')
			  AND frl.Process_Type NOT LIKE ('%DD Review Required%')
			  AND  frl.Process_Type NOT LIKE ('%DD Skipped%')
			  AND  frl.Process_Type NOT LIKE ('%DD Validation%')
			  AND  frl.Process_Type NOT LIKE ('%Terminating DD%')
			  AND  frl.Process_Type NOT LIKE ('%DD Skipped%')
			  AND frl.Process_Type NOT LIKE ('%DD Started%')
			  AND frl.Process_Type NOT LIKE ('%DD Completed%')
			  )
			  )
			  
			  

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

	
	ELSE IF(@P_Report_Id=1)
	BEGIN
    DROP TABLE IF EXISTS #fileUploadLog
CREATE TABLE #fileUploadLog
(Source_Id BIGINT,
Process_Type VARCHAR(500),
SSN VARCHAR(10),
last_NAME VARCHAR(50)
)
INSERT INTO #fileUploadLog
(
    Source_Id,
    Process_Type,
    SSN,
    last_NAME
)
SELECT Source_Id,
       Process_Type,
       SUBSTRING(Process_Type, PATINDEX('%SSN : %', Process_Type) + 6, 4) AS SSN,
       SUBSTRING(
                    Process_Type,
                    PATINDEX('%LastName : %', Process_Type) + 11,
                    ((LEN(Process_Type) - (PATINDEX('%LastName : %', Process_Type) + 11)) + 1)
                ) AS last_NAME
FROM CapsPay.File_Review_Log
WHERE Source_Id = @P_Batch_Id
      AND
      (
          Process_Type LIKE ('%DD Comments%')
          OR Process_Type LIKE ('%DD Review Required%')
          OR Process_Type LIKE ('%DD Skipped%')
		  or Process_Type  LIKE ('Terminating DD%')
		  OR Process_Type  LIKE ('%DD Skipped%')
		  OR Process_Type  LIKE ('%DD Started%')
		  OR Process_Type  LIKE ('%DD Completed%')
      )
	
	INSERT INTO #fileUploadLog
(
    Source_Id,
    Process_Type,
    SSN,
    last_NAME
)
SELECT Source_Id,
	    Process_Type,
       SUBSTRING(Process_Type, PATINDEX('%SSN : %', Process_Type) + 6, 4) AS SSN,
       SUBSTRING(
                    Process_Type,
                    PATINDEX('%LastName : %', Process_Type) + 11,
                    ((PATINDEX('% | due to validation errors%', Process_Type))
                     - (PATINDEX('%LastName : %', Process_Type) + 11)
                    )
                ) AS last_NAME
FROM CapsPay.File_Review_Log
WHERE Source_Id = @P_Batch_Id
      AND Process_Type LIKE ('%DD Validation%')

	  SELECT  Source_Id AS Batch_id,
	  Process_Type AS step,
	  SSN,
	  last_NAME
	  FROM #fileUploadLog
	  ORDER BY SSN
	  END;

END;
GO

