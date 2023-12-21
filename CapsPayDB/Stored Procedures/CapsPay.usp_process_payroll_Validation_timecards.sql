SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_process_payroll_Validation_timecards
(
    @P_Payroll_Input_Id BIGINT,
    @P_Batch_Id BIGINT,
    @P_User_Id INT
)
AS

----CapsPay.usp_process_payroll_Validation_timecards  44362, 1476635,null

--DECLARE @P_Payroll_Input_Id BIGINT = 44706,
      --  @P_Batch_Id BIGINT = 1476417,
       -- @P_User_Id INT;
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

    DROP TABLE IF EXISTS #timecard_details_gross;

    CREATE TABLE #timecard_details_gross
    (
        id INT IDENTITY(1, 1),
        headersourceTable VARCHAR(50),
        daysourceTable VARCHAR(50),
        timecardHeaderId BIGINT,
        startOfWeek DATE,
        eorEmployeeId INT,
        batchId BIGINT,
        projectId INT,
        CreatedUser INT,
        CreatedOn DATETIME NOT NULL
            DEFAULT ((GETDATE())),
        timecardTrackingId VARCHAR(300) NULL,
        timecardDayTrackingId VARCHAR(300) NULL,
        source VARCHAR(200),
        projectLocationID INT,
        rateUnit VARCHAR(10),
        occupationCode VARCHAR(250),
        jobtitle VARCHAR(500),
        negotiationRate DECIMAL(32, 6),
        unionId VARCHAR(50),
        unionLocalId VARCHAR(50),
        timecardDetailsGridDate VARCHAR(50),
        isValidationFailed BIT NOT NULL
            DEFAULT ((0)),
        timecardMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        timecardDayMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        guaranteeHours DECIMAL(9, 2),
        timecardDetailsprojectLocationId INT
    );

    INSERT INTO #timecard_details_gross
    (
        timecardHeaderId,
        startOfWeek,
        eorEmployeeId,
        batchId,
        projectId,
        CreatedUser,
        CreatedOn,
        timecardTrackingId,
        timecardDayTrackingId,
        source,
        projectLocationID,
        rateUnit,
        occupationCode,
        jobtitle,
        negotiationRate,
        unionId,
        unionLocalId,
        timecardDetailsGridDate,
        guaranteeHours,
        timecardDetailsprojectLocationId
    )
    SELECT DISTINCT
           timecardHeaderId AS timecardheaderId,
           startOfWeek,
           eorEmployeeId AS eorEmployeeId,
           @batchId AS batchId,
           projectId AS projectId,
           ISNULL(@updateUser, @P_User_Id) AS CreatedUser,
           GETDATE() AS CreatedOn,
           timecardTrackingId,
           timecardDayTrackingId,
           @source AS source,
           projectLocationId AS projectLocationId,
           IIF(rateUnit IN ( 'HR', 'H' ),
               'H',
               IIF(rateUnit IN ( 'DAY', 'D' ),
                   'D',
                   IIF(rateUnit IN ( 'WEEK', 'W' ),
                       'W',
                       IIF(rateUnit = 'BW',
                           'BW',
                           IIF(rateUnit = 'SM',
                               'SM',
                               IIF(rateUnit = 'M',
                                'M',
                                IIF(rateUnit = 'Q', 'Q', IIF(rateUnit = 'SA', 'SA', IIF(rateUnit = 'A', 'A', NULL))))))))) AS rateUnit,
           occCode AS occupationCode,
           jobtitle AS jobTitle,
           negotiationRate AS negotiationRate,
           unionId AS unionId,
           unionLocalId AS unionlocalId,
           timecardDetailsGridDate,
           guaranteeHours,
           timecardDetailsprojectLocationId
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
            timecardTrackingId VARCHAR(100) '$.headerItemId',
            startOfWeek DATE '$.startOfWeek',
            clientId VARCHAR(200) '$.clientId',
            projectId VARCHAR(200) '$.projectId',
            employee NVARCHAR(MAX) '$.employee' AS JSON,
            timecardDetails NVARCHAR(MAX) '$.timecardDetails' AS JSON,
            projectLocationId VARCHAR(30) '$.projectLocationId',
            rateUnit VARCHAR(3) '$.rateUnit',
            occupation NVARCHAR(MAX) '$.occupation' AS JSON,
            [union] NVARCHAR(MAX) '$.union' AS JSON,
            dealmemo NVARCHAR(MAX) '$.dealMemo' AS JSON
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
        OPENJSON(dealmemo)
        WITH
        (
            negotiationRate DECIMAL(32, 6) '$.negotiationRate',
            guaranteeHours DECIMAL(9, 2) '$.guaranteeHours'
        )
        CROSS APPLY
        OPENJSON([union])
        WITH
        (
            unionId VARCHAR(50) '$.unionId',
            unionLocalId VARCHAR(50) '$.unionLocalId'
        )
        CROSS APPLY
        OPENJSON(occupation)
        WITH
        (
            occCode VARCHAR(200) '$.occCode',
            jobtitle VARCHAR(500) '$.occDesc'
        )
        CROSS APPLY
        OPENJSON(timecardDetails)
        WITH
        (
            timecardDayTrackingId VARCHAR(100) '$.lineItemId',
            timecardDetailsTimecardHeaderId VARCHAR(100) '$.timecardHeaderId',
            timecardDetailsGridDate VARCHAR(50) '$.gridDate',
            timecardDetailsprojectLocationId INT '$.projectLocationId'
        );

    DROP TABLE IF EXISTS #timecard_expenses_details_gross;

    CREATE TABLE #timecard_expenses_details_gross
    (
        id INT IDENTITY(1, 1),
        sourceTable VARCHAR(50),
        eorEmployeeId INT,
        timecardHeaderId BIGINT,
        timecardExpenseDefId VARCHAR(20) NULL,
        timecardExpenseTrackingId VARCHAR(200),
        expenseDate DATE,
        isValidationFailed BIT NOT NULL
            DEFAULT ((0)),
        expenseMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        expenseQuantity DECIMAL(32, 6) NULL,
        expenseRate DECIMAL(32, 6) NULL
    );

    INSERT INTO #timecard_expenses_details_gross
    (
        sourceTable,
        eorEmployeeId,
        timecardHeaderId,
        timecardExpenseDefId,
        timecardExpenseTrackingId,
        expenseDate,
        expenseQuantity,
        expenseRate
    )
    SELECT 'Timecard Expenses' AS sourceTable,
           eorEmployeeId,
           timecardHeaderId,
           timecardExpenseDefId,
           timecardExpenseTrackingId,
           expenseDate,
           expenseQuantity,
           expenseRate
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
            expenses NVARCHAR(MAX) '$.reimbursements' AS JSON,
            employee NVARCHAR(MAX) '$.employee' AS JSON
        )
        CROSS APPLY
        OPENJSON(employee)
        WITH
        (
            eorEmployeeId VARCHAR(20) '$.eorEmployeeId'
        )
        CROSS APPLY
        OPENJSON(expenses)
        WITH
        (
            timecardExpenseTrackingId VARCHAR(200) '$.expenseItemId',
            timecardExpenseDefId VARCHAR(20) '$.expenseDefId',
            expenseDate DATE '$.expenseDate',
            expenseQuantity DECIMAL(32, 6) '$.expenseQuantity',
            expenseRate DECIMAL(32, 6) '$.expenseRate'
        );


    DROP TABLE IF EXISTS #projectLocationvalidation;
    CREATE TABLE #projectLocationvalidation
    (
        id INT IDENTITY(1, 1),
        projectLocationID BIGINT
    );

    INSERT INTO #projectLocationvalidation
    (
        projectLocationID
    )
    SELECT DISTINCT
           timecardDetailsprojectLocationId
    FROM #timecard_details_gross
    WHERE ISNULL(timecardDetailsprojectLocationId, 0) != 0
    UNION
    SELECT DISTINCT
           projectLocationID
    FROM #timecard_details_gross
    WHERE ISNULL(projectLocationID, 0) != 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
    FROM #timecard_details_gross tc
    WHERE EXISTS
    (
        SELECT 1
        FROM #projectLocationvalidation cl
            LEFT JOIN CapsPay.Cl_Project_Location val
                ON val.Project_Location_Id = cl.projectLocationID
        WHERE val.Project_Location_Id IS NULL
    );



    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid start Week')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.startOfWeek, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project details')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.projectId, 0) = 0;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid timecard Tracking key details')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.timecardTrackingId, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.projectLocationID, 0) = 0;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Rate Unit details')
    FROM #timecard_details_gross tc
    WHERE (
              ISNULL(tc.rateUnit, '') = ''
              OR tc.rateUnit NOT IN ( 'H', 'D', 'W', 'BW', 'SM', 'M', 'Q', 'SA', 'A' )
          );


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid employee Id')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.eorEmployeeId, 0) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid occupation details')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.occupationCode, '') = ''
          AND ISNULL(tc.jobtitle, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid negotiation Rate')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.negotiationRate, 0) <= 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid guarantee Hours')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.guaranteeHours, 0) >= 100;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Union details')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.unionLocalId, 0) = 0
          AND ISNULL(unionId, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid DayTracking details')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.timecardDayTrackingId, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Grid Date')
    FROM #timecard_details_gross tc
    WHERE ISNULL(tc.timecardDetailsGridDate, '') = '';


    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense defination')
    FROM #timecard_expenses_details_gross tcd
        JOIN #timecard_details_gross tc
            ON tc.eorEmployeeId = tcd.eorEmployeeId
    WHERE ISNULL(tcd.timecardExpenseDefId, '') = '';

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense Tracking key details')
    FROM #timecard_expenses_details_gross tcd
        JOIN #timecard_details_gross tc
            ON tc.eorEmployeeId = tcd.eorEmployeeId
    WHERE ISNULL(tcd.timecardExpenseTrackingId, '') = '';

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense date')
    FROM #timecard_expenses_details_gross tcd
        JOIN #timecard_details_gross tc
            ON tc.eorEmployeeId = tcd.eorEmployeeId
    WHERE ISNULL(tcd.expenseDate, '') = '';

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense rate')
    FROM #timecard_expenses_details_gross tcd
        JOIN #timecard_details_gross tc
            ON tc.eorEmployeeId = tcd.eorEmployeeId
    WHERE ISNULL(tcd.expenseRate, 0) = 0;

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense Quantity')
    FROM #timecard_expenses_details_gross tcd
        JOIN #timecard_details_gross tc
            ON tc.eorEmployeeId = tcd.eorEmployeeId
    WHERE ISNULL(tcd.expenseQuantity, 0) = 0;

    DROP TABLE IF EXISTS #result;
    SELECT *
    INTO #result
    FROM
    (
        SELECT DISTINCT
               'Validation Passed' AS message,
               tcd.timecardHeaderId,
               tcd.isValidationFailed
        FROM #timecard_expenses_details_gross tcd
        UNION
        SELECT DISTINCT
               'Validation Passed' AS message,
               tc.timecardHeaderId,
               tc.isValidationFailed
        FROM #timecard_details_gross tc
    ) result;


    IF EXISTS (SELECT 1 FROM #result WHERE isValidationFailed = 1)
    BEGIN
        SELECT a.id,
               a.sourceTable,
               a.trackingKeyId AS trackingId,
               a.gridDate,
               a.defaultMsgs,
               a.isValidationFailed,
               a.timecardHeaderId
        FROM
        (
            SELECT DISTINCT
                   id,
                   isValidationFailed,
                   expenseMsgs AS defaultMsgs,
                   'Timecard Expense' AS sourceTable,
                   eorEmployeeId,
                   timecardExpenseTrackingId AS trackingKeyId,
                   expenseDate AS gridDate,
                   timecardHeaderId,
                   expenseRate AS expenseRate,
                   expenseQuantity AS expenseQuantity
            FROM #timecard_expenses_details_gross
            UNION ALL
            SELECT DISTINCT
                   id,
                   isValidationFailed,
                   timecardMsgs AS defaultMsgs,
                   'Timecard Header' AS sourceTable,
                   eorEmployeeId,
                   timecardTrackingId AS trackingKeyId,
                   NULL,
                   timecardHeaderId,
                   NULL AS expenseRate,
                   NULL AS expenseQuantity
            FROM #timecard_details_gross
            UNION ALL
            SELECT DISTINCT
                   id,
                   isValidationFailed,
                   timecardDayMsgs AS defaultMsgs,
                   'Timecard day' AS sourceTable,
                   eorEmployeeId,
                   timecardDayTrackingId AS trackingKeyId,
                   timecardDetailsGridDate AS gridDate,
                   timecardHeaderId,
                   NULL AS expenseRate,
                   NULL AS expenseQuantity
            FROM #timecard_details_gross
        ) a
        WHERE a.isValidationFailed = 1
        ORDER BY a.sourceTable;
    END;
    ELSE
        SELECT DISTINCT
               message,
               timecardHeaderId,
               isValidationFailed
        FROM #result;


END;






