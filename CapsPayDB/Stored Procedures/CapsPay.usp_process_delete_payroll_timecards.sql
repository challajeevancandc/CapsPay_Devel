SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_process_delete_payroll_timecards
(
    @P_Payroll_Input_Id BIGINT,
    @P_Batch_Id BIGINT,
    @P_User_Id INT
)
AS
--CapsPay.usp_process_delete_payroll_timecards 84016,1479652,null
--DECLARE @P_Payroll_Input_Id BIGINT = 84016,
--        @P_Batch_Id BIGINT = 1479652,
--        @P_User_Id INT;
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @Json NVARCHAR(MAX),
            @batchId BIGINT,
            @UpdateUser INT;

    -- Retrieve JSON data and user information
    SELECT @Json = Payroll_Input,
           @UpdateUser = ISNULL(JSON_VALUE(Payroll_Input, '$.updateUser'), @P_User_Id),
           @batchId = ISNULL(JSON_VALUE(Payroll_Input, '$.batchId'), @P_Batch_Id)
    FROM CapsPay.Payroll_Input
    WHERE Payroll_Input_Id = @P_Payroll_Input_Id;


    DROP TABLE IF EXISTS #TimecardDetails;
    CREATE TABLE #TimecardDetails
    (
        timecardHeaderId BIGINT,
        timecardDayId BIGINT,
        timecardTrackingId VARCHAR(100)
    );

    -- Insert relevant timecard details into the temporary table
    INSERT INTO #TimecardDetails
    (
        timecardHeaderId,
        timecardDayId,
        timecardTrackingId
    )
    SELECT DISTINCT
           timecardHeaderId,
           timecardDayId,
           timecardTrackingId
    FROM
        OPENJSON(@Json, '$.tcPayrollInput.timecards')
        WITH
        (
            timecardHeaderId BIGINT,
            timecardTrackingId VARCHAR(100) '$.headerItemId',
            timecardDetails NVARCHAR(MAX) '$.timecardDetails' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecardDetails)
        WITH
        (
            timecardDayId BIGINT '$.timecardDayId'
        );


    DROP TABLE IF EXISTS #TimecardExpensesDetails;
    CREATE TABLE #TimecardExpensesDetails
    (
        id INT IDENTITY(1, 1),
        timecardHeaderId BIGINT,
        timecardExpenseId BIGINT NULL
    );
    INSERT INTO #TimecardExpensesDetails
    (
        timecardHeaderId,
        timecardExpenseId
    )
    SELECT tc.timecardHeaderId,
           ted.timecardExpenseId
    FROM
        OPENJSON(@Json, '$.tcPayrollInput.timecards')
        WITH
        (
            timecardHeaderId BIGINT '$.timecardHeaderId',
            reimbursements NVARCHAR(MAX) '$.reimbursements' AS JSON
        ) AS tc
        CROSS APPLY
        OPENJSON(tc.reimbursements)
        WITH
        (
            timecardExpenseId BIGINT '$.timecardExpenseId'
        ) AS ted;


    BEGIN TRY
        BEGIN TRANSACTION deletion;

        -- Delete records from Tc_Timecard_Day

        UPDATE tcd
        SET tcd.Is_Deleted = 1
        FROM #TimecardDetails tc
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tc.timecardHeaderId = tcd.Timecard_Header_Id
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tc.timecardHeaderId
                   AND tch.Batch_Id = @batchId
                   AND tch.Is_Deleted = 0
        WHERE tcd.Is_Deleted = 0
              AND tcd.Timecard_Day_Id NOT IN
                  (
                      SELECT DISTINCT
                             tc.timecardDayId
                      FROM #TimecardDetails tc
                      WHERE ISNULL(tc.timecardDayId, 0) != 0
                  );

        -- Delete records from Tc_Timecard_Gross

        UPDATE tcg
        SET tcg.Is_Deleted = 1
        FROM CapsPay.Tc_Timecard_Gross tcg
            JOIN #TimecardDetails tc
                ON tcg.Timecard_Header_Id = tc.timecardHeaderId
        WHERE tcg.Is_Deleted = 0
              AND tcg.Timecard_Day_Id NOT IN
                  (
                      SELECT DISTINCT
                             tc.timecardDayId
                      FROM #TimecardDetails tc
                      WHERE ISNULL(tc.timecardDayId, 0) != 0
                  );

        -- Delete records from Tc_Expense

        UPDATE tce
        SET tce.Is_Deleted = 1
        FROM CapsPay.Tc_Expense tce
            JOIN #TimecardDetails td
                ON tce.Timecard_Header_Id = td.timecardHeaderId
        WHERE tce.Is_Deleted = 0
              AND tce.Timecard_Expense_Id NOT IN
                  (
                      SELECT DISTINCT
                             tmp_tce.timecardExpenseId
                      FROM #TimecardExpensesDetails tmp_tce
                      WHERE ISNULL(tmp_tce.timecardExpenseId, 0) != 0
                  );

        COMMIT TRANSACTION deletion;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION deletion;
        THROW;
    END CATCH;
END;
