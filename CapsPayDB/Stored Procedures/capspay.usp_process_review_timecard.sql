SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


CREATE PROCEDURE capspay.usp_process_review_timecard 
@P_Payroll_Input_Id BIGINT,
        @P_User_Id INT 
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        BEGIN TRANSACTION timecard;
        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT Payroll_Input
                    FROM CapsPay.Payroll_Input
                    WHERE Payroll_Input_Id = @P_Payroll_Input_Id
                );

        DROP TABLE IF EXISTS #timecard_details;
        SELECT timecardTrackingId AS Timecard_Header_Id,
               isReworkRequired AS Is_Rework_Required,
               comment,
               tcDocumentPageNumbers AS TcDocumentPageNumbers
        INTO #timecard_details
        FROM
            OPENJSON(@json, '$.capspayTimecards')
            WITH
            (
                capspayTimecardHeader NVARCHAR(MAX) '$.capspayTimecardHeader' AS JSON,
                capspayTimecardDetails NVARCHAR(MAX) '$.capspayTimecardDetails' AS JSON,
                isReworkRequired VARCHAR(10) '$.isReworkRequired'
            )
            CROSS APPLY
            OPENJSON(capspayTimecardHeader)
            WITH
            (
                timecardTrackingId VARCHAR(100) '$.timecardTrackingId',
                comment VARCHAR(100) '$.comment',
                tcDocumentPageNumbers VARCHAR(20) '$.tcDocumentPageNumbers'
            );


        UPDATE tch
        SET tch.Is_Rework_Required = tc.Is_Rework_Required,
            tch.Is_Calc_Error = 1,
            tch.Tc_Doc_Page_Num = TcDocumentPageNumbers,
            tch.Updated_By = @P_User_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN #timecard_details tc
                ON tc.Timecard_Header_Id = tch.Timecard_Header_Id;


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
               tc.comment,
               0,
               0,
               0,
               @P_User_Id
        FROM #timecard_details tc;

        COMMIT TRANSACTION timecard;

    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION timecard;
        THROW;
    END CATCH;

END;

