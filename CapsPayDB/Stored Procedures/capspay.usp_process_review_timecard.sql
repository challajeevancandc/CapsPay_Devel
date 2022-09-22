SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_process_review_timecard
    @P_Payroll_Input_Id BIGINT,
    @P_User_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        IF NOT EXISTS
        (
            SELECT 1
            FROM CapsPay.Pa_Batch
            WHERE Payroll_Input_Id = @P_Payroll_Input_Id
                  AND Batch_Status = 'In Progress-ING'
        )
        BEGIN
            SELECT 4 AS valid;
            RETURN;
        END;
        BEGIN TRANSACTION timecard;

        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT Payroll_Input
                    FROM CapsPay.Payroll_Input
                    WHERE Payroll_Input_Id = @P_Payroll_Input_Id
                          AND Is_Deleted = 0
                          AND Is_Errored = 0
                          AND Is_Processed = 0
                );
        DECLARE @fileKeys VARCHAR(250);
        SELECT @fileKeys = Value
        FROM
            OPENJSON(@json, '$.fileKeys')           

        DECLARE @isPendingFiles BIT = 0;
        SELECT @isPendingFiles = 1
        FROM CapsPay.File_Input finp
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = finp.Batch_Id
        WHERE pb.Payroll_Input_Id = @P_Payroll_Input_Id
              AND finp.Is_Deleted = 0
              AND finp.Is_Reviewed = 0
              AND ISNULL(finp.File_Reference_Id, '') != @fileKeys;

        DROP TABLE IF EXISTS #timecard_details;
        SELECT timecardHeaderId AS Timecard_Header_Id,
               IIF(isReworkRequired = 'true', 1, IIF(isReworkRequired = 'false', 0, ISNULL(isReworkRequired,0))) AS Is_Rework_Required,
               REPLACE(REPLACE(comment, '[', ''), ']', '') AS comment,
               tcDocumentPageNumbers AS TcDocumentPageNumbers,
               batchId AS Batch_Id
        INTO #timecard_details
        FROM
            OPENJSON(@json, '$.capspayTimecards')
            WITH
            (
                capspayTimecardHeader NVARCHAR(MAX) '$.capspayTimecardHeader' AS JSON,
                capspayTimecardDetails NVARCHAR(MAX) '$.capspayTimecardDetails' AS JSON,
                isReworkRequired VARCHAR(10) '$.isReworkRequired',
                batchId BIGINT '$.batchId'
            )
            CROSS APPLY
            OPENJSON(capspayTimecardHeader)
            WITH
            (
                timecardHeaderId VARCHAR(100) '$.timecardHeaderId',
                comment NVARCHAR(MAX) '$.comment' AS JSON,
                tcDocumentPageNumbers VARCHAR(20) '$.tcDocumentPageNumbers'
            );

        UPDATE tch
        SET tch.Is_Rework_Required = tc.Is_Rework_Required,
            tch.Is_Calc_Error = tc.Is_Rework_Required,
            tch.Tc_Doc_Page_Num = TcDocumentPageNumbers,
            tch.Updated_By = @P_User_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN #timecard_details tc
                ON tc.Timecard_Header_Id = tch.Timecard_Header_Id
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
                   AND pb.Batch_Status = 'In Progress-ING'

        INSERT INTO CapsPay.Su_Text
        (
            Parent_Table,
            Parent_Key,
            Updated_On,
            Comment,
            Is_Show_On_Invoice,
            Is_Deleted,
            Update_Count,
            Updated_By
        )
        SELECT DISTINCT
               'TCH',
               tc.Timecard_Header_Id,
               GETDATE(),
               CONCAT(tc.comment,CHAR(10),'Timecard page number ',tc.TcDocumentPageNumbers,' in payroll file'),
               0,
               0,
               0,
               @P_User_Id
        FROM #timecard_details tc;


        UPDATE fi
        SET fi.Is_Reviewed = 1,
            fi.Updated_By = @P_User_Id,
            fi.Updated_On = GETDATE(),
            File_Input_Received = @json
        FROM CapsPay.File_Input fi
            JOIN #timecard_details tc
                ON tc.Batch_Id = fi.Batch_Id
        WHERE fi.File_Reference_Id = @fileKeys;




        IF (@isPendingFiles = 1)
        BEGIN
            INSERT INTO CapsPay.File_Review_Log
            (
                Source_Id,
                Source_Type,
                File_Input_Id,
                Process_Type,
                Process_Start_Time,
                Updated_By
            )
            SELECT tc.Batch_Id,
                   'Batch',
                   fi.File_Input_Id,
                   CONCAT(
                             'Review completed for ',
                             SUBSTRING(
                                          SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9),
                                          1,
                                          CHARINDEX(
                                                       CONVERT(VARCHAR(100), tc.Batch_Id),
                                                       SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9),
                                                       1
                                                   ) - 2
                                      )
                         ),
                   GETDATE(),
                   @P_User_Id
            FROM #timecard_details tc
                JOIN CapsPay.File_Input fi
                    ON fi.Batch_Id = tc.Batch_Id
            WHERE fi.File_Reference_Id = @fileKeys;
        END;
        ELSE
        BEGIN
            UPDATE pinp
            SET pinp.Is_Processed = 1,
                pinp.Updated_By = @P_User_Id,
                pinp.Updated_On = GETDATE()
            FROM CapsPay.Payroll_Input pinp
            WHERE Payroll_Input_Id = @P_Payroll_Input_Id
                  AND pinp.Is_Deleted = 0;


            UPDATE pb
            SET pb.Batch_Status = 'Completed-ING',
                pb.Updated_By = @P_User_Id,
                pb.Updated_On = GETDATE()
            FROM CapsPay.Pa_Batch pb
                JOIN #timecard_details tc
                    ON tc.Batch_Id = pb.Batch_Id;

            INSERT INTO CapsPay.File_Review_Log
            (
                Source_Id,
                Source_Type,
                File_Input_Id,
                Process_Type,
                Process_Start_Time,
                Updated_By
            )
            SELECT tc.Batch_Id,
                   'Batch',
                   fi.File_Input_Id,
                   CONCAT('Finished Processing',
				          SUBSTRING(
                                          SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9),
                                          1,
                                          CHARINDEX(
                                                       CONVERT(VARCHAR(100), tc.Batch_Id),
                                                       SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9),
                                                       1
                                                   ) - 2
                                      )),
                   GETDATE(),
                   @P_User_Id
            FROM #timecard_details tc
                JOIN CapsPay.File_Input fi
                    ON fi.Batch_Id = tc.Batch_Id;


            INSERT INTO CapsPay.File_Review_Log
            (
                Source_Id,
                Source_Type,
                File_Input_Id,
                Process_Type,
                Process_Start_Time,
                Updated_By
            )
            SELECT tc.Batch_Id,
                   'Batch',
                   fi.File_Input_Id,
                   CONCAT(
                             'Review completed for ',
                             SUBSTRING(
                                          SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9),
                                          1,
                                          CHARINDEX(
                                                       CONVERT(VARCHAR(100), tc.Batch_Id),
                                                       SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9),
                                                       1
                                                   ) - 2
                                      )
                         ),
                   GETDATE(),
                   @P_User_Id
            FROM #timecard_details tc
                JOIN CapsPay.File_Input fi
                    ON fi.Batch_Id = tc.Batch_Id
            WHERE fi.File_Reference_Id = @fileKeys;

        END;
        SELECT IIF(@isPendingFiles > 0, 1, 2) AS valid;

        COMMIT TRANSACTION timecard;

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION timecard;

        IF (@isPendingFiles = 1)
        BEGIN
            UPDATE fi
            SET fi.Is_Reviewed = 1,
                fi.Updated_By = @P_User_Id,
                fi.Updated_On = GETDATE(),
                File_Input_Received = @json
            FROM CapsPay.File_Input fi
                JOIN #timecard_details tc
                    ON tc.Batch_Id = fi.Batch_Id
            WHERE fi.File_Reference_Id = @fileKeys;

            INSERT INTO CapsPay.File_Review_Log
            (
                Source_Id,
                Source_Type,
                File_Input_Id,
                Process_Type,
                Process_Start_Time,
                Updated_By
            )
            SELECT tc.Batch_Id,
                   'Batch',
                   fi.File_Input_Id,
                   CONCAT(
                             'File processing Errored - ',
                             SUBSTRING(
                                          SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9),
                                          1,
                                          CHARINDEX(
                                                       CONVERT(VARCHAR(100), tc.Batch_Id),
                                                       SUBSTRING(fi.Upload_File_Name, 1, LEN(fi.Upload_File_Name) - 9),
                                                       1
                                                   ) - 2
                                      )
                         ),
                   GETDATE(),
                   @P_User_Id
            FROM #timecard_details tc
                JOIN CapsPay.File_Input fi
                    ON fi.Batch_Id = tc.Batch_Id
            WHERE fi.File_Reference_Id = @fileKeys;
        END;
        ELSE
        BEGIN
            UPDATE pinp
            SET pinp.Is_Processed = 0,
                pinp.Is_Errored = 1,
                pinp.Updated_By = @P_User_Id,
                pinp.Updated_On = GETDATE()
            FROM CapsPay.Payroll_Input pinp
            WHERE Payroll_Input_Id = @P_Payroll_Input_Id
                  AND pinp.Is_Deleted = 0;

            UPDATE fi
            SET fi.Is_Reviewed = 1,
                fi.Updated_By = @P_User_Id,
                fi.Updated_On = GETDATE(),
                File_Input_Received = @json
            FROM CapsPay.File_Input fi
                JOIN #timecard_details tc
                    ON tc.Batch_Id = fi.Batch_Id
            WHERE fi.File_Reference_Id = @fileKeys;

            UPDATE pb
            SET pb.Batch_Status = 'Error-ING',
                pb.Updated_By = @P_User_Id,
                pb.Updated_On = GETDATE()
            FROM CapsPay.Pa_Batch pb
                JOIN #timecard_details tc
                    ON tc.Batch_Id = pb.Batch_Id;

            INSERT INTO CapsPay.File_Review_Log
            (
                Source_Id,
                Source_Type,
                File_Input_Id,
                Process_Type,
                Process_Start_Time,
                Updated_By
            )
            SELECT tc.Batch_Id,
                   'Batch',
                   fi.File_Input_Id,
                   'Errored',
                   GETDATE(),
                   @P_User_Id
            FROM #timecard_details tc
                JOIN CapsPay.File_Input fi
                    ON fi.Batch_Id = tc.Batch_Id;
        END;
        SELECT 0 AS valid;
        THROW;
    END CATCH;

END;

