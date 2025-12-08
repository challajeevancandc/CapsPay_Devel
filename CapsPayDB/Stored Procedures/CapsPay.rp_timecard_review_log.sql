SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[rp_timecard_review_log]
    @P_Batch_Id BIGINT,
    @P_Report_Id INT -- 0 -Review Log, 1 - DD Log, 2 - Log
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    IF (@P_Report_Id = 0)
    BEGIN
        WITH fileUploadLog
        AS (SELECT frl.Source_Id AS batchId,
                   SUBSTRING(
                                fi.Upload_File_Name,
                                1,
                                LEN(fi.Upload_File_Name) - 9 - LEN(CONVERT(VARCHAR(100), @P_Batch_Id)) - 1
                            ) AS Upload_File_Name,
                   frl.Process_Type AS step,
                   frl.Process_Start_Time AS process_End_time,
                   LAG(frl.Process_Start_Time) OVER (PARTITION BY fi.Batch_Id,
                                                                  SUBSTRING(
                                                                               fi.Upload_File_Name,
                                                                               1,
                                                                               LEN(fi.Upload_File_Name) - 9
                                                                               - LEN(CONVERT(VARCHAR(100), @P_Batch_Id))
                                                                               - 1
                                                                           ),
                                                                  fi.File_Input_Id
                                                     ORDER BY frl.File_Review_Log_Id
                                                    ) AS Process_Start_Time,
                   frl.Updated_By AS Created_by,
                   frl.File_Review_Log_Id,
                   fi.File_Input_Id,
                   fi.File_Type
            FROM CapsPay.File_Review_Log frl WITH (NOLOCK)
                JOIN CapsPay.File_Input fi WITH (NOLOCK)
                    ON fi.File_Input_Id = frl.File_Input_Id
            WHERE frl.Source_Type = 'batch'
                  AND fi.File_Type = 'TIMECARD_REVIEW'
                  AND frl.Source_Id = @P_Batch_Id
                  AND
                  (frl.Process_Type NOT LIKE ('%DD Comments%')
                  AND frl.Process_Type NOT LIKE ('%DD Review Required%')
                  AND frl.Process_Type NOT LIKE ('%DD Skipped%')
                  AND frl.Process_Type NOT LIKE ('%DD Validation%')
                  AND frl.Process_Type NOT LIKE ('%Terminating DD%')
                  AND frl.Process_Type NOT LIKE ('%DD Skipped%')
                  AND frl.Process_Type NOT LIKE ('%DD Completed%')
                  AND frl.Process_Type NOT LIKE ('%W9 Create Comments%')
                  AND frl.Process_Type NOT LIKE ('%W9 Create Skipped:%')
                  AND frl.Process_Type NOT LIKE ('%W9 Create Validation%')
                  AND frl.Process_Type NOT LIKE ('%W9 Update Comments%')
                  AND frl.Process_Type NOT LIKE ('%W9 Update Skipped:%')
				  AND frl.Process_Type NOT LIKE ('%W9 Update Validation%')
                  ))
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
        ORDER BY fl.Upload_File_Name,
                 fl.File_Input_Id,
                 fl.File_Review_Log_Id;
    END;


    ELSE IF (@P_Report_Id = 1)
    BEGIN
        DROP TABLE IF EXISTS #tmp_fileUploadDDLog;
        CREATE TABLE #tmp_fileUploadDDLog
        (
            Source_Id VARCHAR(200),
            Process_Type VARCHAR(8000),
            SSN VARCHAR(12),
			fedid VARCHAR(12),
            last_NAME VARCHAR(50),
            First_Name VARCHAR(50)
        );
        INSERT INTO #tmp_fileUploadDDLog
        (
            Source_Id,
            Process_Type,
            SSN,
			fedid,
            last_NAME,
            First_Name
        )
        SELECT fl.Source_Id,
               IIF(fl.Process_Type LIKE '%SSN%',SUBSTRING(fl.Process_Type, 1, PATINDEX('%| SSN : %', fl.Process_Type)),SUBSTRING(fl.Process_Type, 1, PATINDEX('%| FedId : %', fl.Process_Type))) AS Process_Type,
               IIF(fl.Process_Type LIKE '%SSN%', RTRIM(SUBSTRING(fl.Process_Type, PATINDEX('%SSN : %', fl.Process_Type) + 6, CHARINDEX('|', fl.Process_Type, PATINDEX('%SSN : %', fl.Process_Type) + 6) - PATINDEX('%SSN : %', fl.Process_Type) - 6)), '') AS SSN,
			   IIF(fl.Process_Type LIKE '%FedId%', RTRIM(SUBSTRING(fl.Process_Type, PATINDEX('%FedId : %', fl.Process_Type) + 8, CHARINDEX('|', fl.Process_Type, PATINDEX('%FedId : %', fl.Process_Type) + 8) - PATINDEX('%FedId : %', fl.Process_Type) - 8)), '') AS fedid,
               SUBSTRING(
                            fl.Process_Type,
                            (PATINDEX('%LastName : %', fl.Process_Type) + 11),
                            (PATINDEX('%| FirstName%', fl.Process_Type)
                             - (PATINDEX('%LastName : %', fl.Process_Type) + 11)
                            )
                        ) AS last_NAME,
               SUBSTRING(
                            fl.Process_Type,
                            PATINDEX('%FirstName%', fl.Process_Type) + 11,
                            (LEN(fl.Process_Type) - PATINDEX('% FirstName%', fl.Process_Type))
                        ) AS First_Name
        FROM CapsPay.File_Review_Log fl
        WHERE fl.Source_Id = CONVERT(VARCHAR(200),@P_Batch_Id)
              AND
              (
                  fl.Process_Type LIKE ('%DD Comments%')
                  OR fl.Process_Type LIKE ('%DD Review Required%')
                  OR fl.Process_Type LIKE ('%DD Skipped%')
                  OR fl.Process_Type LIKE ('%DD Validation%')
                  OR fl.Process_Type LIKE ('%Terminating DD%')
                  OR fl.Process_Type LIKE ('%DD Skipped%')
                  OR fl.Process_Type LIKE ('%DD Completed%')
              )
        ORDER BY Process_Start_Time;

        SELECT Source_Id AS Batch_id,
               Process_Type AS step,
			   CASE WHEN SSN =''
               THEN 
               fedid
			   WHEN fedid =''
               THEN SSN
			   ELSE 
               CONCAT(ssn ,' / ',fedid)
			   END
			   AS SSN,
               last_NAME,
               First_Name
        FROM #tmp_fileUploadDDLog
        ORDER BY SSN;
    END;

    ELSE IF (@P_Report_Id = 2)
    BEGIN
        DROP TABLE IF EXISTS #tmp_fileUploadw9Log;
        CREATE TABLE #tmp_fileUploadw9Log
        (
            Source_Id VARCHAR(200),
            Process_Type VARCHAR(8000),
            SSN VARCHAR(12),
            last_NAME VARCHAR(50),
            First_Name VARCHAR(50)
        );
        INSERT INTO #tmp_fileUploadw9Log
        (
            Source_Id,
            Process_Type,
            SSN,
            last_NAME,
            First_Name
        )
        SELECT DISTINCT
               fl.Source_Id,
               SUBSTRING(fl.Process_Type, 1, PATINDEX('%| SSN : %', fl.Process_Type)) AS Process_Type,
			   RTRIM(SUBSTRING(fl.Process_Type, PATINDEX('%SSN : %', fl.Process_Type) + 6, CHARINDEX('|', fl.Process_Type, PATINDEX('%SSN : %', fl.Process_Type) + 6) - PATINDEX('%SSN : %', fl.Process_Type) - 6)) AS SSN,
               SUBSTRING(
                            fl.Process_Type,
                            (PATINDEX('%LastName : %', fl.Process_Type) + 11),
                            (PATINDEX('%| FirstName%', fl.Process_Type)
                             - (PATINDEX('%LastName : %', fl.Process_Type) + 11)
                            )
                        ) AS last_NAME,
               SUBSTRING(
                            fl.Process_Type,
                            PATINDEX('%FirstName%', fl.Process_Type) + 11,
                            (LEN(fl.Process_Type) - PATINDEX('% FirstName%', fl.Process_Type))
                        ) AS First_Name
        FROM CapsPay.File_Review_Log fl
        WHERE fl.Source_Id = CONVERT(VARCHAR(200),@P_Batch_Id)
              AND
              (
                  fl.Process_Type LIKE ('%W9 Create Comments%')
                  OR fl.Process_Type LIKE ('%W9 Create Skipped:%')
                  OR fl.Process_Type LIKE ('%W9 Create Validation%')
                  OR fl.Process_Type LIKE ('%W9 Update Comments%')
                  OR fl.Process_Type LIKE ('%W9 Update Skipped:%')
				  OR fl.Process_Type LIKE ('%W9 Update Validation%')
              );

        SELECT Source_Id AS Batch_id,
               Process_Type AS step,
               SSN,
               last_NAME,
               First_Name
        FROM #tmp_fileUploadw9Log
        ORDER BY SSN;
    END;

END;
GO


