SET QUOTED_IDENTIFIER OFF
SET ANSI_NULLS ON
GO
CREATE PROCEDURE CapsPay.rp_auto_timecard_review_report
 @P_Batch_Id BIGINT 
 AS
 BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
WITH fileUploadLog
AS (SELECT frl.Source_Id AS batchId,
           fi.Upload_File_Name,
           frl.Process_Type AS step,
           frl.Process_Start_Time,
           LEAD(frl.Process_Start_Time) OVER (PARTITION BY fi.Batch_Id ORDER BY frl.File_Review_Log_Id) AS process_End_time
    FROM CapsPay.File_Review_Log frl
        JOIN CapsPay.File_Input fi
            ON fi.File_Input_Id = frl.File_Input_Id
    WHERE frl.Source_Type = 'batch'
          AND frl.Source_Id = @P_Batch_Id)

SELECT fl.batchId,
       fl.Upload_File_Name,
       fl.step,
       proj.Project_Id,
       proj.Proj_Name,
       cl.Client_Id,
       cl.Client_Name,
       tch.Timecard_Header_Id,
       inc.Invoice_Group_Id,
	   empm.SSN,
	   eor.Eor_Employee_Id,
	   fl.Process_Start_Time,
       fl.process_End_time,
       DATEDIFF(SECOND, fl.Process_Start_Time, fl.process_End_time) AS elapsedTimeInSec
FROM fileUploadLog fl
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = fl.batchId
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Batch_Id = pb.Batch_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice inc
        ON inc.Invoice_Id = pb.Invoice_Id
           AND inc.Is_Deleted = 0
		JOIN CapsPay.Eo_Eor_Employee eor ON eor.Eor_Employee_Id = tch.Eor_Employee_Id
		AND eor.Is_Deleted=0
		JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id
		AND empm.Is_Deleted=0;

		END;