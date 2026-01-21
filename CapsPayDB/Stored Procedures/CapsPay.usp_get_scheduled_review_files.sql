SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_scheduled_review_files
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    BEGIN TRY
        DROP TABLE IF EXISTS #tmpbatches;
        SELECT DISTINCT
               b.Batch_Id
        INTO #tmpbatches
        FROM CapsPay.Cl_Client cl
            INNER JOIN CapsPay.Cl_Project pr WITH (NOLOCK)
                ON cl.Client_Id = pr.Client_Id
                   AND pr.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch b WITH (NOLOCK)
                ON b.Project_Id = pr.Project_Id
                   AND b.Is_Deleted = 0
            INNER JOIN CapsPay.File_Input fi WITH (NOLOCK)
                ON fi.Batch_Id = b.Batch_Id
				AND fi.Is_Deleted=0
        WHERE cl.Is_Deleted = 0
              AND b.Batch_Status = 'Submitted'
			  AND fi.File_Type='TIMECARD_REVIEW'
              AND fi.File_Reference_Id IS NULL
              AND ISNULL(fi.Is_Reviewed, 0) = 0
              AND ISNULL(cl.Is_Enabled_For_Automation, 0) = 1
			  AND ISNULL(pr.Is_Studio_Plus_Folder_Created, 0) = 1
              AND ISNULL(fi.Is_File_Upload_In_Progress, 0) = 0
        ORDER BY Batch_Id DESC OFFSET 0 ROWS FETCH NEXT 20 ROW ONLY;

		DROP TABLE IF EXISTS #firstcreatedfile
SELECT tp.Batch_Id,
       MIN(fi.Created_On) AS firstcreatedfile
	   INTO #firstcreatedfile
FROM #tmpbatches tp
    JOIN CapsPay.File_Input fi
        ON fi.Batch_Id = tp.Batch_Id
		WHERE ISNULL(fi.Is_Reviewed,0)=0
		AND fi.Is_Deleted=0
		AND fi.File_Type='TIMECARD_REVIEW'
		AND ISNULL(fi.Is_File_Upload_In_Progress,0)=0
		GROUP BY tp.Batch_Id



        DROP TABLE IF EXISTS #tmpfilerecords;
        SELECT cl.Client_Id AS clientId,
               cl.Client_Name AS clientName,
               ISNULL(cl.Is_Studio_Plus_Folder_Created, 0) AS isStudioPlusClientFolderCreated,
               pr.Project_Id AS projectId,
               pr.Proj_Name AS projectName,
               ISNULL(pr.Is_Studio_Plus_Folder_Created, 0) AS isStudioPlusProjectFolderCreated,
               b.Batch_Id AS batchId,
               b.Work_Start_Date AS workStartDate,
               fi.File_Input_Id AS fileInputId,
			   cl.Is_Enabled_For_Automation AS isEnabledForAutomation,
			   fi.Upload_File_Name AS fileName
        INTO #tmpfilerecords
        FROM CapsPay.Cl_Client cl
            INNER JOIN CapsPay.Cl_Project pr WITH (NOLOCK)
                ON cl.Client_Id = pr.Client_Id
                   AND pr.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch b WITH (NOLOCK)
                ON b.Project_Id = pr.Project_Id
                   AND b.Is_Deleted = 0
            JOIN #tmpbatches pb
                ON pb.Batch_Id = b.Batch_Id
            INNER JOIN CapsPay.File_Input fi WITH (NOLOCK)
                ON fi.Batch_Id = b.Batch_Id
				AND fi.Is_Deleted=0
        WHERE cl.Is_Deleted = 0
              AND b.Batch_Status = 'Submitted'
			  AND fi.File_Type='TIMECARD_REVIEW'
              AND fi.File_Reference_Id IS NULL
              AND ISNULL(fi.Is_Reviewed, 0) = 0
              AND ISNULL(cl.Is_Enabled_For_Automation, 0) = 1
			  AND ISNULL(pr.Is_Studio_Plus_Folder_Created, 0) = 1
              AND ISNULL(fi.Is_File_Upload_In_Progress, 0) = 0
			  AND EXISTS (SELECT 1 
			  FROM #firstcreatedfile fc WHERE b.Batch_Id=fc.Batch_Id
			AND fc.firstcreatedfile<=DATEADD(MINUTE,-5,GETDATE()))


        BEGIN TRAN inprogress;
        UPDATE fi
        SET fi.Is_File_Upload_In_Progress = 1,
		fi.Updated_On=GETDATE(),
		fi.Updated_By=37600
        FROM CapsPay.File_Input fi
            JOIN #tmpfilerecords tfi
                ON fi.File_Input_Id = tfi.fileInputId
				AND fi.Is_Deleted=0
			  AND fi.File_Type='TIMECARD_REVIEW'				;

		UPDATE tch
		SET tch.Is_Rework_Required=2
		FROM CapsPay.Tc_Timecard_Header tch
		JOIN #tmpbatches t ON t.Batch_Id = tch.Batch_Id
		WHERE tch.Is_Deleted=0

        COMMIT TRAN inprogress;
        SELECT *
        FROM #tmpfilerecords;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN inprogress;
        THROW;
    END CATCH;
END;