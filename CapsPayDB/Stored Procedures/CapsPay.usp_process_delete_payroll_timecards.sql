SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_process_delete_payroll_timecards
(
    @P_Payroll_Input_Id BIGINT,
    @P_Batch_Id BIGINT,
    @P_User_Id INT
)
AS
--DECLARE @P_Payroll_Input_Id BIGINT = 63310,
--        @P_Batch_Id BIGINT = 1531069,
--        @P_User_Id INT;
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @json VARCHAR(MAX) =
            (
                SELECT Payroll_Input
                FROM CapsPay.Payroll_Input
                WHERE Payroll_Input_Id = @P_Payroll_Input_Id
            );

    DECLARE @batchId INT;
    DECLARE @source VARCHAR(200);
    DECLARE @updateUser INT;

    SELECT @batchId = batchId,
           @source = source,
           @updateUser = updateUser
    FROM
        OPENJSON(@json)
        WITH
        (
            batchId INT '$.batchId',
            PackageTrackingId VARCHAR(200) '$.PackageTrackingId',
            source VARCHAR(200) '$.source',
            updateUser VARCHAR(200) '$.updateUser'
        );

    DROP TABLE IF EXISTS #deletealldayrecords;
    SELECT DISTINCT
           timecardHeaderId,
           timecardTrackingId
    INTO #deletealldayrecords
    FROM
        OPENJSON(@json, '$.tcPayrollInput')
        WITH
        (
            packageHeader NVARCHAR(MAX) '$.packageHeader' AS JSON,
            timecards NVARCHAR(MAX) '$.timecards' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecards)
        WITH
        (
            timecardHeaderId VARCHAR(100) '$.timecardHeaderId',
            timecardTrackingId VARCHAR(100) '$.timecardTrackingId'
        );

    DROP TABLE IF EXISTS #timecard_details;
    CREATE TABLE #timecard_details
    (
        id INT IDENTITY(1, 1),
        timecardHeaderId BIGINT,
        timecardDayId BIGINT,
        startOfWeek DATE,
        ssn VARCHAR(20),
        eorEmployeeId INT,
        firstName VARCHAR(200),
        lastName VARCHAR(200),
        batchId BIGINT,
        clientId INT,
        projectId INT,
        updateUser INT,
        isdeleted BIT NOT NULL
            DEFAULT ((0)),
        updatedOn DATETIME NOT NULL
            DEFAULT ((GETDATE())),
        updatedBy INT,
        timecardTrackingId VARCHAR(300) NULL,
        timecardDayTrackingId VARCHAR(300) NULL,
        source VARCHAR(200)
    );

    INSERT INTO #timecard_details
    (
        timecardHeaderId,
        timecardDayId,
        startOfWeek,
        ssn,
        eorEmployeeId,
        firstName,
        lastName,
        batchId,
        clientId,
        projectId,
        updateUser,
        updatedOn,
        updatedBy,
        timecardTrackingId,
        timecardDayTrackingId,
        source
    )
    SELECT DISTINCT
           timecardHeaderId AS timecardheaderId,
           timecardDetailsTimecardDayId AS timeCardDayId,
           startOfWeek,
           REPLACE(REPLACE(ssn, '-', ''), ' ', '') AS ssn,
           eorEmployeeId AS eorEmployeeId,
           firstName AS firstName,
           lastName AS lastName,
           @batchId AS batchId,
           clientId AS clientId,
           projectId AS projectId,
           ISNULL(@updateUser, @P_User_Id) AS updateUser,
           GETDATE() AS updatedOn,
           ISNULL(@updateUser, @P_User_Id) AS updatedBy,
           timecardTrackingId,
           timecardDayTrackingId,
           @source AS source
    FROM
        OPENJSON(@json, '$.tcPayrollInput')
        WITH
        (
            packageHeader NVARCHAR(MAX) '$.packageHeader' AS JSON,
            timecards NVARCHAR(MAX) '$.timecards' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecards)
        WITH
        (
            timecardHeaderId VARCHAR(100) '$.timecardHeaderId',
            timecardTrackingId VARCHAR(100) '$.timecardTrackingId',
            startOfWeek DATE '$.startOfWeek',
            clientId INT '$.clientId',
            projectId INT '$.projectId',
            employee NVARCHAR(MAX) '$.employee' AS JSON,
            timecardDetails NVARCHAR(MAX) '$.timecardDetails' AS JSON
        )
        CROSS APPLY
        OPENJSON(employee)
        WITH
        (
            eorEmployeeId VARCHAR(20) '$.eorEmployeeId',
            ssn VARCHAR(20) '$.Code',
            firstName VARCHAR(200) '$.firstName',
            lastName VARCHAR(200) '$.lastName'
        )
        CROSS APPLY
        OPENJSON(timecardDetails)
        WITH
        (
            timecardDetailsTimecardDayId BIGINT '$.timecardDayId',
            timecardDayTrackingId VARCHAR(100) '$.timecardDayTrackingId',
            timecardDetailsTimecardHeaderId BIGINT '$.timecardHeaderId',
            timecardDetailsGridDate DATE '$.gridDate'
        );


    DROP TABLE IF EXISTS #timecard_expenses_details;
    CREATE TABLE #timecard_expenses_details
    (
        id INT IDENTITY(1, 1),
        timecardHeaderId BIGINT,
        timecardExpenseId BIGINT NULL,
        timecardexpenseIsDeleted BIT NOT NULL
            DEFAULT ((0)),
    );

    INSERT INTO #timecard_expenses_details
    (
        timecardHeaderId,
        timecardExpenseId
    )
    SELECT timecardHeaderId,
           timecardExpenseId
    FROM
        OPENJSON(@json, '$.tcPayrollInput')
        WITH
        (
            timecards NVARCHAR(MAX) '$.timecards' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecards)
        WITH
        (
            timecardHeaderId BIGINT '$.timecardHeaderId',
            expenses NVARCHAR(MAX) '$.reimbursements' AS JSON
        )
        CROSS APPLY
        OPENJSON(expenses)
        WITH
        (
            timecardExpenseId BIGINT '$.timecardExpenseId'
        );


    BEGIN TRY

        BEGIN TRANSACTION deletion;

        DROP TABLE IF EXISTS #timecard_day;
        SELECT DISTINCT
               timecardDayId
        INTO #timecard_day
        FROM #timecard_details;


        UPDATE tcd
        SET tcd.Is_Deleted = 1
        FROM #timecard_details tc
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tc.timecardHeaderId = tcd.Timecard_Header_Id
        WHERE tcd.Is_Deleted = 0
              AND tcd.Timecard_Day_Id NOT IN
                  (
                      SELECT DISTINCT
                             tc.timecardDayId
                      FROM #timecard_details tc
                      WHERE ISNULL(tc.timecardDayId, 0) != 0
                  );

        UPDATE tcd
        SET tcd.Is_Deleted = 1
        FROM #deletealldayrecords tc
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tc.timecardHeaderId = tcd.Timecard_Header_Id
        WHERE tcd.Is_Deleted = 0
              AND NOT EXISTS
        (
            SELECT 1 FROM #timecard_day
        );

        UPDATE tcg
        SET tcg.Is_Deleted = 1
        FROM CapsPay.Tc_Timecard_Gross tcg
            JOIN #timecard_details tc
                ON tcg.Timecard_Header_Id = tc.timecardHeaderId
        WHERE tcg.Is_Deleted = 0
              AND tcg.Timecard_Day_Id NOT IN
                  (
                      SELECT DISTINCT
                             tc.timecardDayId
                      FROM #timecard_details tc
                      WHERE ISNULL(tc.timecardDayId, 0) != 0
                  );

        ---Deleting expenses if missing from payload-------

        UPDATE tce
        SET tce.Is_Deleted = 1
        FROM #timecard_details tc
            JOIN CapsPay.Tc_Expense tce
                ON tc.timecardHeaderId = tce.Timecard_Header_Id
        WHERE tce.Is_Deleted = 0
              AND tce.Timecard_Expense_Id NOT IN
                  (
                      SELECT DISTINCT
                             timecardExpenseId
                      FROM #timecard_expenses_details tmp_tce
                      WHERE ISNULL(tmp_tce.timecardExpenseId, 0) != 0
                  );

        UPDATE tce
        SET tce.Is_Deleted = 1
        FROM #timecard_details tc
            JOIN CapsPay.Tc_Expense tce
                ON tc.timecardHeaderId = tce.Timecard_Header_Id
        WHERE tce.Is_Deleted = 0
              AND NOT EXISTS
        (
            SELECT 1 FROM #timecard_expenses_details tmp_tce
        );

        COMMIT TRANSACTION deletion;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION deletion;
        THROW;
    END CATCH;
END;