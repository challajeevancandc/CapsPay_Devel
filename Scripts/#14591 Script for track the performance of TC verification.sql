DECLARE @P_Batch_Id BIGINT ;
BEGIN;
    DROP TABLE IF EXISTS #tmp_batches;
    SELECT pb.Batch_Id,
           cl.Client_Id,
           cl.Client_Name,
           proj.Proj_Name,
           pb.Project_Id,
           CASE
               WHEN proj.IPCP_Assessment_Type = 1 THEN
                   'Timecard Creation'
               WHEN proj.IPCP_Assessment_Type = 2 THEN
                   'Timecard Review'
               ELSE
                   ''
           END AS Automation_Type,
           COUNT(tch.Timecard_Header_Id) AS total_timecard,
           SUM(ISNULL(
                         IIF(
                             pb.Batch_Status IN ( 'Submitted-ING', 'In Progress-ING', 'Error-ING', 'Open', 'Completed',
                                                  'Sent', 'InReview'
                                                )
                             AND tch.Is_Rework_Required = 2,
                             0,
                             IIF(tch.Is_Rework_Required = 2, 1, tch.Is_Rework_Required)),
                         0
                     )
              ) rework,
           CONVERT(
                      DECIMAL(5, 2),
                      IIF(COUNT(tch.Timecard_Header_Id) != 0,
                          CONVERT(
                                     DECIMAL(5, 2),
                                     SUM(ISNULL(
                                                   IIF(
                                                       pb.Batch_Status IN ( 'Submitted-ING', 'In Progress-ING',
                                                                            'Error-ING', 'Open', 'Completed', 'Sent',
                                                                            'InReview'
                                                                          )
                                                       AND tch.Is_Rework_Required = 2,
                                                       0,
                                                       IIF(tch.Is_Rework_Required = 2, 1, tch.Is_Rework_Required)),
                                                   0
                                               )
                                        ),
                                     0
                                 ) / CONVERT(DECIMAL(5, 2), COUNT(tch.Timecard_Header_Id)) * 100,
                          0)
                  ) AS reworkPercentage,
           pb.Submitted_Date_Time,
           CONCAT(
                     CASE
                         WHEN ofc.Office_Abrev = 'NY' THEN
                             FORMAT(
                                       DATEADD(
                                                  HOUR,
                                                  +3,
                                                  CONVERT(
                                                             DATETIME,
                                                             CONCAT(
                                                                       CONVERT(DATE, pb.Arrival_Date_Time),
                                                                       ' ',
                                                                       pb.Arrival_Time
                                                                   )
                                                         )
                                              ),
                                       'yyyy-MM-dd HH:mm:ss'
                                   )
                         ELSE
                             FORMAT(pb.Arrival_Date_Time, 'yyyy-MM-dd HH:mm:ss')
                     END,
                     ' ',
                     CASE
                         WHEN ofc.Office_Abrev = 'NY' THEN
                             FORMAT(DATEADD(HOUR, +3, CONVERT(DATETIME, pb.Arrival_Time)), 'HH:mm')
                         ELSE
                             pb.Arrival_Time
                     END
                 ) AS Arrival_Date_Time
    INTO #tmp_batches
    FROM CapsPay.Pa_Batch pb
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Ax_Office ofc
            ON ofc.Office_Id = pb.Invoice_Office_Id
               AND ofc.Is_Deleted = 0
    WHERE pb.Batch_Id = @P_Batch_Id
          AND proj.Is_Studio_Plus_Folder_Created = 1 -- AND cl.Is_Enabled_For_Automation=1
    GROUP BY pb.Batch_Id,
             cl.Client_Id,
             cl.Client_Name,
             proj.Proj_Name,
             CONCAT(
                       CASE
                           WHEN ofc.Office_Abrev = 'NY' THEN
                               FORMAT(
                                         DATEADD(
                                                    HOUR,
                                                    +3,
                                                    CONVERT(
                                                               DATETIME,
                                                               CONCAT(
                                                                         CONVERT(DATE, pb.Arrival_Date_Time),
                                                                         ' ',
                                                                         pb.Arrival_Time
                                                                     )
                                                           )
                                                ),
                                         'yyyy-MM-dd HH:mm:ss'
                                     )
                           ELSE
                               FORMAT(pb.Arrival_Date_Time, 'yyyy-MM-dd HH:mm:ss')
                       END,
                       ' ',
                       CASE
                           WHEN ofc.Office_Abrev = 'NY' THEN
                               FORMAT(DATEADD(HOUR, +3, CONVERT(DATETIME, pb.Arrival_Time)), 'HH:mm')
                           ELSE
                               pb.Arrival_Time
                       END
                   ),
             pb.Submitted_Date_Time,
             pb.Project_Id,
             proj.IPCP_Assessment_Type;

    DROP TABLE IF EXISTS #tmp_filereview_log;

    WITH fileUploadLog
    AS (SELECT batch.Batch_Id,
               frl.Process_Start_Time AS process_End_time,
               LAG(frl.Process_Start_Time) OVER (PARTITION BY batch.Batch_Id ORDER BY frl.File_Review_Log_Id) AS Process_Start_Time
        FROM CapsPay.File_Review_Log frl WITH (NOLOCK)
            JOIN #tmp_batches batch
                ON batch.Batch_Id = frl.Source_Id
        WHERE frl.Source_Type = 'batch'),
         loginandoutdetails
    AS (SELECT fl.Batch_Id,
               MIN(fl.Process_Start_Time) AS Process_Start_Time,
               MAX(fl.process_End_time) AS process_End_time
        FROM fileUploadLog fl
        GROUP BY fl.Batch_Id),
         ipcpsubmitted
    AS (SELECT batch.Batch_Id,
               MIN(pb.Created_On) AS submittoipcp
        FROM CapsPay.Pa_Batch pb
            JOIN #tmp_batches batch
                ON batch.Batch_Id = pb.Batch_Id
        GROUP BY batch.Batch_Id)
    SELECT lgodts.Batch_Id,
           MIN(lgodts.Process_Start_Time) AS Process_Start_Time,
           ipcp.submittoipcp,
          MAX(lgodts.process_End_time) AS process_End_time
    INTO #tmp_filereview_log
    FROM fileUploadLog lgodts
        JOIN ipcpsubmitted ipcp
            ON ipcp.Batch_Id = lgodts.Batch_Id
    GROUP BY lgodts.Batch_Id,
             ipcp.submittoipcp;


			
    SELECT batch.Batch_Id AS 'Batch Id',
           batch.Client_Id AS 'Client Id',
           batch.Client_Name AS 'Client Name',
           batch.Proj_Name AS 'Project Name',
           batch.Automation_Type AS 'Automation Type',
           ISNULL(DATEDIFF(SECOND, flog.Process_Start_Time, flog.process_End_time), 0) AS 'Cycle Time',
           batch.total_timecard AS 'Total Timecards',
           batch.rework AS 'Rework',
           batch.reworkPercentage AS '% of Rework',
           FORMAT(batch.Submitted_Date_Time, 'yyyy-MM-dd HH:MM:ss') AS 'Batch submited DT',
           batch.Arrival_Date_Time AS 'Batch Arrival DT',
           FORMAT(MIN(flog.Process_Start_Time), 'yyyy-MM-dd HH:MM:ss') AS 'Upload Capspay DT',
           FORMAT(flog.submittoipcp, 'yyyy-MM-dd HH:MM:ss') AS 'Submitted IPCP DT',
           FORMAT(MAX(flog.process_End_time), 'yyyy-MM-dd HH:MM:ss') AS 'Verification Completed DT'
    FROM #tmp_batches batch
        JOIN #tmp_filereview_log flog
            ON flog.Batch_Id = batch.Batch_Id
    GROUP BY batch.Batch_Id,
             batch.Client_Id,
             batch.Client_Name,
             batch.Proj_Name,
             batch.Automation_Type,
             batch.total_timecard,
             batch.rework,
             batch.reworkPercentage,
             batch.Arrival_Date_Time,
             flog.Process_Start_Time,
             flog.process_End_time,
             batch.Submitted_Date_Time,
             flog.submittoipcp;
END;
GO
