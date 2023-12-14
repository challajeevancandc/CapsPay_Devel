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

    IF OBJECT_ID('tempdb..#timecard_details_gross') IS NOT NULL
        DROP TABLE #timecard_details_gross;

    CREATE TABLE #timecard_details_gross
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

    INSERT INTO #timecard_details_gross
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
        isdeleted,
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
           timecardDetailsIsDeleted AS isdeleted,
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
            clientId VARCHAR(200) '$.clientId',
            projectId VARCHAR(200) '$.projectId',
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
            timecardDetailsTimecardDayId INT '$.timecardDayId',
            timecardDayTrackingId VARCHAR(100) '$.timecardDayTrackingId',
            timecardDetailsTimecardHeaderId VARCHAR(100) '$.timecardHeaderId',
            timecardDetailsGridDate VARCHAR(50) '$.gridDate',
            timecardDetailsIsDeleted VARCHAR(3) '$.isDeleted'
        );


    DROP TABLE IF EXISTS #timecard_expenses_details_gross;

    CREATE TABLE #timecard_expenses_details_gross
    (
        id INT IDENTITY(1, 1),
        timecardHeaderId BIGINT,
        timecardExpenseId VARCHAR(20) NULL,
        timecardexpenseIsDeleted BIT NOT NULL
            DEFAULT ((0)),
    );

    INSERT INTO #timecard_expenses_details_gross
    (
        timecardHeaderId,
        timecardExpenseId,
        timecardexpenseIsDeleted
    )
    SELECT timecardHeaderId,
           timecardExpenseId,
           timecardexpenseIsDeleted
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
            timecardHeaderId VARCHAR(100) '$.timecardHeaderId',
            expenses NVARCHAR(MAX) '$.reimbursements' AS JSON
        )
        CROSS APPLY
        OPENJSON(expenses)
        WITH
        (
            timecardExpenseId VARCHAR(3) '$.timecardExpenseId',
            timecardexpenseIsDeleted VARCHAR(3) '$.isDeleted'
        );



    DROP TABLE IF EXISTS #timecard_details;
    SELECT *
    INTO #timecard_details
    FROM #timecard_details_gross
    WHERE ISNULL(isdeleted, 0) = 1;

    DROP TABLE IF EXISTS #timecard_expenses_details;
    SELECT *
    INTO #timecard_expenses_details
    FROM #timecard_expenses_details_gross
    WHERE ISNULL(timecardexpenseIsDeleted, 0) = 1;

    BEGIN TRY

        BEGIN TRANSACTION deletion;

        UPDATE tcd
        SET tcd.Is_Deleted = tc.isdeleted
        FROM #timecard_details tc
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tc.timecardHeaderId = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tc.timecardDayId
                   AND tcd.Is_Deleted = 0
        WHERE tc.timecardDayId IS NOT NULL
              AND tc.isdeleted = 1;

        DROP TABLE IF EXISTS #timecard_grossdetails;
        SELECT tcg.Timecard_Gross_Id AS timecardGrossId
        INTO #timecard_grossdetails
        FROM #timecard_details tc
            JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tc.timecardHeaderId
                   AND tcg.Timecard_Day_Id = tc.timecardDayId
                   AND tcg.Is_Deleted = 0
        WHERE tc.timecardHeaderId IS NOT NULL
              AND tc.timecardDayId IS NOT NULL
              AND tc.isdeleted = 1;

        UPDATE tcg
        SET tcg.Is_Deleted = 1
        FROM CapsPay.Tc_Timecard_Gross tcg
        WHERE tcg.Timecard_Gross_Id IN
              (
                  SELECT timecardGrossId FROM #timecard_grossdetails
              );

        UPDATE tce
        SET tce.Is_Deleted = tc.timecardexpenseIsDeleted
        FROM CapsPay.Tc_Expense tce
            JOIN #timecard_expenses_details tc
                ON tc.timecardHeaderId = tce.Timecard_Header_Id
                   AND tc.timecardExpenseId = tce.Timecard_Expense_Id
        WHERE tce.Is_Deleted = 0
              AND tc.timecardexpenseIsDeleted = 1;

        COMMIT TRANSACTION deletion;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION deletion;
        THROW;
    END CATCH;
END;