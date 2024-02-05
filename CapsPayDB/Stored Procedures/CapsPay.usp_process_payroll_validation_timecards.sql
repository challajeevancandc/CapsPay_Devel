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
----CapsPay.usp_process_payroll_validation_timecards 40173,1478113,null

--DECLARE @P_Payroll_Input_Id BIGINT = 40170,
     --   @P_Batch_Id BIGINT = 1478113,
     --   @P_User_Id INT;
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @json VARCHAR(MAX) =
            (
                SELECT Payroll_Input
                FROM CapsPay.Payroll_Input WITH (NOLOCK)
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
        unionId VARCHAR(25),
        unionLocalId INT,
        timecardDetailsGridDate VARCHAR(50),
        isValidationFailed BIT NOT NULL
            DEFAULT ((0)),
        timecardMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        timecardDayMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        guaranteeHours DECIMAL(9, 2),
        guaranteeDays INT,
        timecardDetailsprojectLocationId INT,
        clientId INT,
        dayOccupationCode VARCHAR(250),
        dayJobTitle VARCHAR(500) NULL,
        timeIn DECIMAL(4, 2) NULL,
        timeOut DECIMAL(4, 2) NULL,
        meal1TimeOut DECIMAL(4, 2) NULL,
        meal1TimeIn DECIMAL(4, 2) NULL,
        meal2TimeOut DECIMAL(4, 2) NULL,
        meal2TimeIn DECIMAL(4, 2) NULL,
        tk1value VARCHAR(15),
        workStatus VARCHAR(30),
        unPaidTravelHoursFrom DECIMAL(9, 2),
        unPaidTravelHoursTo DECIMAL(9, 2),
        workZone VARCHAR(20),
        travelHours DECIMAL(9, 2),
        isHalfDay BIT NOT NULL
            DEFAULT ((0)),
        hireLocationId INT,
        isWalkingMeal1 BIT NOT NULL
            DEFAULT ((0))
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
        guaranteeDays,
        timecardDetailsprojectLocationId,
        clientId,
        dayOccupationCode,
        dayJobTitle,
        timeIn,
        timeOut,
        meal1TimeOut,
        meal1TimeIn,
        meal2TimeOut,
        meal2TimeIn,
        tk1value,
        workStatus,
        unPaidTravelHoursFrom,
        unPaidTravelHoursTo,
        workZone,
        travelHours,
        isHalfDay,
        hireLocationId,
        isWalkingMeal1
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
           guaranteeDays,
           timecardDetailsprojectLocationId,
           clientId,
           dayOccupationCode,
           dayJobTitle,
           timecardDetailsTimeIn AS timeIn,
           timecardDetailsTimeOut AS [timeOut],
           timecardDetailsMeal1TimeOut AS meal1TimeOut,
           timecardDetailsMeal1TimeIn AS meal1TimeIn,
           timecardDetailsMeal2TimeOut AS meal2TimeOut,
           timecardDetailsMeal2TimeIn AS meal2TimeIn,
           tk1value,
           workStatus,
           unPaidTravelHoursFrom,
           unPaidTravelHoursTo,
           workZone,
           travelHours,
           isHalfDay,
           hireLocationId,
           isWalkingMeal1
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
            timecardHeaderId BIGINT '$.timecardHeaderId',
            timecardTrackingId VARCHAR(100) '$.headerItemId',
            startOfWeek DATE '$.startOfWeek',
            clientId BIGINT '$.clientId',
            projectId BIGINT '$.projectId',
            employee NVARCHAR(MAX) '$.employee' AS JSON,
            timecardDetails NVARCHAR(MAX) '$.timecardDetails' AS JSON,
            projectLocationId VARCHAR(30) '$.projectLocationId',
            rateUnit VARCHAR(5) '$.rateUnit',
            occupation NVARCHAR(MAX) '$.occupation' AS JSON,
            [union] NVARCHAR(MAX) '$.union' AS JSON,
            dealmemo NVARCHAR(MAX) '$.dealMemo' AS JSON,
            guaranteeDays INT '$.guaranteeDays',
            hireLocationId INT '$.hireLocationId'
        )
        CROSS APPLY
        OPENJSON(employee)
        WITH
        (
            eorEmployeeId BIGINT '$.eorEmployeeId',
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
            unionLocalId INT '$.unionLocalId'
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
            timecardDetailsTimecardHeaderId BIGINT '$.timecardHeaderId',
            timecardDetailsGridDate DATE '$.gridDate',
            timecardDetailsprojectLocationId INT '$.projectLocationId',
            timecardDetailsOccupation NVARCHAR(MAX) '$.occupation' AS JSON,
            timecardDetailsTimeIn DECIMAL(18, 2) '$.timeIn',
            timecardDetailsMeal1TimeOut DECIMAL(18, 2) '$.meal1TimeOut',
            timecardDetailsMeal1TimeIn DECIMAL(18, 2) '$.meal1TimeIn',
            timecardDetailsMeal2TimeOut DECIMAL(18, 2) '$.meal2TimeOut',
            timecardDetailsMeal2TimeIn DECIMAL(18, 2) '$.meal2TimeIn',
            timecardDetailsTimeOut DECIMAL(18, 2) '$.timeOut',
            tk1value VARCHAR(20) '$.tk1Value',
            workStatus VARCHAR(30) '$.workStatus',
            unPaidTravelHoursFrom DECIMAL(18, 2) '$.unPaidTravelHoursFrom',
            unPaidTravelHoursTo DECIMAL(18, 2) '$.unPaidTravelHoursTo',
            workZone VARCHAR(20) '$.workZone',
            travelHours DECIMAL(9, 2) '$.travelHours',
            isHalfDay VARCHAR(3) '$.isHalfDay',
            isWalkingMeal1 VARCHAR(3) '$.isWalkingMeal1'
        )
        CROSS APPLY
        OPENJSON(timecardDetailsOccupation)
        WITH
        (
            dayOccupationCode VARCHAR(500) '$.occCode',
            dayJobTitle VARCHAR(1000) '$.occDesc'
        );
    ------Expenses json-------------------
    DROP TABLE IF EXISTS #timecard_expenses_details_gross;
    CREATE TABLE #timecard_expenses_details_gross
    (
        id INT IDENTITY(1, 1),
        sourceTable VARCHAR(50),
        eorEmployeeId INT,
        timecardHeaderId BIGINT,
        timecardExpenseDefId INT NULL,
        timecardExpenseTrackingId VARCHAR(200),
        expenseDate VARCHAR(20),
        isValidationFailed BIT NOT NULL
            DEFAULT ((0)),
        expenseMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        expenseQuantity DECIMAL(32, 6) NULL,
        expenseRate DECIMAL(32, 6) NULL,
        tk1value VARCHAR(15)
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
        expenseRate,
        tk1value
    )
    SELECT 'Timecard Expenses' AS sourceTable,
           eorEmployeeId,
           timecardHeaderId,
           timecardExpenseDefId,
           timecardExpenseTrackingId,
           expenseDate,
           expenseQuantity,
           expenseRate,
           tk1value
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
            expenseDate VARCHAR(20) '$.expenseDate',
            expenseQuantity DECIMAL(32, 6) '$.expenseQuantity',
            expenseRate DECIMAL(32, 6) '$.expenseRate',
            tk1value VARCHAR(20) '$.expenseTK1'
        );
    ---------Seprating gross data into header and day wise------------------
    DROP TABLE IF EXISTS #timecardheader;
    SELECT DISTINCT
           id,
           headersourceTable,
           timecardHeaderId,
           startOfWeek,
           eorEmployeeId,
           batchId,
           projectId,
           CreatedUser,
           CreatedOn,
           timecardTrackingId,
           source,
           projectLocationID,
           rateUnit,
           occupationCode,
           jobtitle,
           negotiationRate,
           unionId,
           unionLocalId,
           isValidationFailed,
           timecardMsgs,
           guaranteeHours,
           guaranteeDays,
           clientId,
           hireLocationId
    INTO #timecardheader
    FROM #timecard_details_gross;

    DROP TABLE IF EXISTS #timecardday;
    SELECT DISTINCT
           id,
           daysourceTable,
           timecardHeaderId,
           eorEmployeeId,
           projectId,
           CreatedUser,
           CreatedOn,
           timecardDayTrackingId,
           timecardDetailsGridDate,
           isValidationFailed,
           timecardDayMsgs,
           projectLocationID,
           timecardDetailsprojectLocationId,
           dayOccupationCode,
           dayJobTitle,
           unionId,
           timeIn,
           timeOut,
           meal1TimeOut,
           meal1TimeIn,
           meal2TimeOut,
           meal2TimeIn,
           tk1value,
           workStatus,
           unionLocalId,
           unPaidTravelHoursFrom,
           unPaidTravelHoursTo,
           workZone,
           travelHours,
           isHalfDay,
           isWalkingMeal1
    INTO #timecardday
    FROM #timecard_details_gross;

    -------------------VALIDATIONS BEGINS----------------------------------------------------------------------
    ------------Project  validation----------

    UPDATE tc
    SET isValidationFailed = 1,
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project details')
    FROM #timecardheader tc
    WHERE ISNULL(tc.projectId, 0) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project details')
    FROM #timecardheader tc
    WHERE timecardMsgs NOT LIKE '%Invalid project details%'
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Cl_Project WITH (NOLOCK)
            INNER JOIN #timecardheader tc
                ON Project_Id = tc.projectId
        WHERE ISNULL(tc.projectId, 0) != 0
    );

    DECLARE @contract_type_id INT =
            (
                SELECT TOP 1
                       proj.Contract_Type_Id
                FROM CapsPay.Cl_Project proj
                    JOIN #timecardheader tcg
                        ON proj.Project_Id = tcg.projectId
                WHERE proj.Is_Deleted = 0
                      AND isValidationFailed != 1
            );

    ------------Project location validation----------
    IF EXISTS
    (
        SELECT 1
        FROM #timecardheader
        WHERE ISNULL(projectLocationID, 0) != 0
              AND isValidationFailed != 1
    )
    BEGIN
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
        FROM #timecardday
        WHERE ISNULL(timecardDetailsprojectLocationId, 0) != 0
        UNION
        SELECT DISTINCT
               projectLocationID
        FROM #timecardheader
        WHERE ISNULL(projectLocationID, 0) != 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
        FROM #timecardheader tc
        WHERE EXISTS
        (
            SELECT 1
            FROM #projectLocationvalidation cl
                LEFT JOIN CapsPay.Cl_Project_Location val WITH (NOLOCK)
                    ON val.Project_Location_Id = cl.projectLocationID
            WHERE val.Is_Deleted = 0
                  AND val.Project_Location_Id IS NULL
        );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'project Location Hided on external portal')
        FROM #timecardheader tc
        WHERE EXISTS
        (
            SELECT 1
            FROM #projectLocationvalidation cl
                JOIN CapsPay.Cl_Project_Location val WITH (NOLOCK)
                    ON val.Project_Location_Id = cl.projectLocationID
                JOIN CapsPay.Su_Location su
                    ON su.Location_Id = val.Location_Id
            WHERE val.Is_Deleted = 0
                  AND su.Is_Deleted = 0
                  AND su.Is_Hide_On_External = 1
        );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
        FROM #timecardheader tc
        WHERE timecardMsgs NOT LIKE '%Invalid project Location details%'
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecardheader tc
                JOIN CapsPay.Cl_Project_Location projloc WITH (NOLOCK)
                    ON tc.projectId = projloc.Project_Id
                       AND projloc.Project_Location_Id = tc.projectLocationID
            WHERE projloc.Is_Deleted = 0
        );
    END;
    ELSE
    BEGIN
        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
        FROM #timecardheader tc
        WHERE timecardMsgs NOT LIKE '%Invalid project Location details%'
              AND ISNULL(tc.projectLocationID, 0) = 0;
    END;


    -------------occupation and job title validation-------------------------------
    IF EXISTS
    (
        SELECT 1
        FROM #timecardheader
        WHERE isValidationFailed != 1
              AND
              (
                  ISNULL(jobtitle, '') != ''
                  OR ISNULL(occupationCode, '') != ''
                  OR ISNULL(projectLocationID, 0) != 0
              )
    )
    BEGIN
        UPDATE tc
        SET tc.clientId = cli.Client_Id
        FROM #timecardheader tc
            JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
                ON tc.projectId = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli WITH (NOLOCK)
                ON cli.Client_Id = proj.Client_Id
                   AND cli.Is_Deleted = 0
        WHERE proj.Is_Deleted = 0
              AND tc.clientId IS NULL;

        DROP TABLE IF EXISTS #unionvalidation;
        SELECT DISTINCT
               schedocc.Description AS jobtitle,
               t2.Union_Id AS unionId,
               schedocc.Schedule_Occupation_Id AS scheduleOccupationId,
               tc.startOfWeek
        INTO #unionvalidation
        FROM #timecardheader tc
            INNER JOIN CapsPay.Cl_Project_Location projloc WITH (NOLOCK)
                ON tc.projectId = projloc.Project_Id
                   AND projloc.Project_Location_Id = tc.projectLocationID
            INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                ON projloc.Location_Id = contworkloc.Location_Id
                   AND contworkloc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
                ON contworkloc.Contract_Id = t1.Contract_Id
                   AND t1.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
                ON t1.Union_Local_Id = t2.Union_Local_Id
                   AND t2.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
                ON co.Contract_Id = t1.Contract_Id
                   AND co.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
                ON s.Union_Contract_Id = t1.Union_Contract_Id
                   AND s.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation schedocc WITH (NOLOCK)
                ON schedocc.Schedule_Id = s.Schedule_Id
                   AND schedocc.Is_Deleted = 0
                   AND schedocc.Is_Active = 1
                   AND
                   (
                       tc.occupationCode = schedocc.Occ_Code
                       OR tc.jobtitle = schedocc.Description
                   )
            LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
                ON cc.Contract_Id = t1.Contract_Id
                   AND cc.Is_Deleted = 0
                   AND cc.Client_Id = tc.clientId
            LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
                ON prc.Contract_Id = t1.Contract_Id
                   AND prc.Is_Deleted = 0
                   AND prc.Project_Id = tc.projectId
            INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
                ON cont_type.Contract_Type_Id = co.Contract_Type_Id
        WHERE t1.Is_Deleted = 0
              AND projloc.Is_Deleted = 0
              AND
              (
                  cc.Contract_Id IS NOT NULL
                  OR prc.Contract_Id IS NOT NULL
              )
              AND (s.Timecard_Type_Id != 5);

        DROP TABLE IF EXISTS #timecardunion;
        SELECT tc.jobtitle,
               tc.unionId
        INTO #timecardunion
        FROM #timecardheader tc
        WHERE ISNULL(tc.jobtitle, '') != ''
              AND ISNULL(tc.unionId, '') != '';

        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(
                                     timecardMsgs,
                                     ' | ',
                                     'No Active Contract Found, check the Work / Hire Location / Union Id / Job combination'
                                 )
        FROM #timecardheader tc
        WHERE timecardMsgs NOT LIKE '%Invalid project Location details%'
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecardunion tc
                JOIN #unionvalidation union_val
                    ON union_val.jobtitle = tc.jobtitle
                       AND union_val.unionId = tc.unionId
        );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Hourly Negotiated Rate Cannot be less than Scale Rate')
        FROM #timecardheader tc
        WHERE ISNULL(negotiationRate, 0) != 0
              AND negotiationRate <
              (
                  SELECT TOP 1
                         scale_Rate.Hourly_Scale_Rate
                  FROM #unionvalidation tcu
                      JOIN CapsPay.Hg_Scale_Rate scale_Rate WITH (NOLOCK)
                          ON scale_Rate.Schedule_Occupation_Id = tcu.scheduleOccupationId
                  WHERE tcu.startOfWeek >= scale_Rate.Effective_Date
                        AND scale_Rate.Is_Deleted = 0
                  ORDER BY scale_Rate.Effective_Date DESC
              );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid start Week for Scale Rate')
        FROM #timecardheader tc
        WHERE ISNULL(startOfWeek, '') != ''
              AND NOT EXISTS
        (
            SELECT 1
            FROM #unionvalidation tcu
                JOIN CapsPay.Hg_Scale_Rate scale_Rate WITH (NOLOCK)
                    ON scale_Rate.Schedule_Occupation_Id = tcu.scheduleOccupationId
            WHERE scale_Rate.Is_Deleted = 0
                  AND tcu.startOfWeek >= scale_Rate.Effective_Date
        );
    END;


    -------------occupation and job title validation for day-------------

    IF EXISTS
    (
        SELECT dayOccupationCode
        FROM #timecardday
        WHERE ISNULL(dayOccupationCode, '') != ''
        UNION ALL
        SELECT dayJobTitle
        FROM #timecardday
        WHERE ISNULL(dayJobTitle, '') != ''
    )
    BEGIN
        DROP TABLE IF EXISTS #unionvalidationday;
        SELECT DISTINCT
               schedocc.Description AS jobtitle,
               t2.Union_Id AS unionId,
               schedocc.Schedule_Occupation_Id AS scheduleOccupationId
        INTO #unionvalidationday
        FROM #timecardday tc
            INNER JOIN CapsPay.Cl_Project_Location projloc WITH (NOLOCK)
                ON tc.projectId = projloc.Project_Id
                   AND projloc.Project_Location_Id = tc.timecardDetailsprojectLocationId
            INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                ON projloc.Location_Id = contworkloc.Location_Id
                   AND contworkloc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
                ON contworkloc.Contract_Id = t1.Contract_Id
                   AND t1.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
                ON t1.Union_Local_Id = t2.Union_Local_Id
                   AND t2.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
                ON co.Contract_Id = t1.Contract_Id
                   AND co.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
                ON s.Union_Contract_Id = t1.Union_Contract_Id
                   AND s.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation schedocc WITH (NOLOCK)
                ON schedocc.Schedule_Id = s.Schedule_Id
                   AND schedocc.Is_Deleted = 0
                   AND schedocc.Is_Active = 1
                   AND
                   (
                       tc.dayOccupationCode = schedocc.Occ_Code
                       OR tc.dayJobTitle = schedocc.Description
                   )
            LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
                ON cc.Contract_Id = t1.Contract_Id
                   AND cc.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
                ON prc.Contract_Id = t1.Contract_Id
                   AND prc.Is_Deleted = 0
                   AND prc.Project_Id = tc.projectId
            INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
                ON cont_type.Contract_Type_Id = co.Contract_Type_Id
        WHERE t1.Is_Deleted = 0
              AND projloc.Is_Deleted = 0
              AND
              (
                  cc.Contract_Id IS NOT NULL
                  OR prc.Contract_Id IS NOT NULL
              )
              AND (s.Timecard_Type_Id != 5);

        DROP TABLE IF EXISTS #timecardunionday;
        SELECT tc.dayJobTitle,
               tc.unionId
        INTO #timecardunionday
        FROM #timecardday tc
        WHERE ISNULL(tc.dayJobTitle, '') != ''
              AND ISNULL(tc.unionId, '') != '';

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard day',
            tc.timecardDayMsgs = CONCAT(
                                           timecardDayMsgs,
                                           ' | ',
                                           'No Active Contract Found, check the Work / Hire Location / Union Id / Job combination'
                                       )
        FROM #timecardday tc
        WHERE timecardDayMsgs NOT LIKE '%Invalid project Location details%'
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecardunionday tc
                JOIN #unionvalidation union_val
                    ON union_val.jobtitle = tc.dayJobTitle
                       AND union_val.unionId = tc.unionId
        );

    END;




    -----------updating timecard header--------------------------------------------------------------------------------------------------------


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Hire Location')
    FROM #timecardheader tc
    WHERE tc.hireLocationId <= 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Batch id')
    FROM #timecardheader tc
    WHERE ISNULL(tc.batchId, 0) <= 0;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid start Week')
    FROM #timecardheader tc
    WHERE ISNULL(tc.startOfWeek, '') = '';

    DROP TABLE IF EXISTS #TimeCardSow;
    CREATE TABLE #TimeCardSow
    (
        Time_Card_Sow VARCHAR(10) NULL,
        clientId INT
    );
    INSERT INTO #TimeCardSow
    (
        Time_Card_Sow,
        clientId
    )
    SELECT DISTINCT
           Time_Card_Sow,
           cl.Client_Id
    FROM CapsPay.Cl_Client cl
        JOIN #timecardheader tc
            ON cl.Client_Id = tc.clientId
    WHERE cl.Is_Deleted = 0
          AND
          (
              cl.Time_Card_Sow = 'SUNONLY'
              OR cl.Time_Card_Sow = 'MONONLY'
          );

    UPDATE #TimeCardSow
    SET Time_Card_Sow = 'Sunday'
    WHERE Time_Card_Sow = 'SUNONLY';

    UPDATE #TimeCardSow
    SET Time_Card_Sow = 'Monday'
    WHERE Time_Card_Sow = 'MONONLY';

    IF EXISTS (SELECT 1 FROM #TimeCardSow)
    BEGIN
        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Start of week entered doesnot fall in client SOW')
        FROM #timecardheader tc
        WHERE ISNULL(tc.startOfWeek, '') != ''
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecardheader tc
                JOIN #TimeCardSow sow
                    ON sow.clientId = tc.clientId
                       AND sow.Time_Card_Sow = DATENAME(dw, tc.startOfWeek)
        );

    END;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Start of week is greater then grid date')
    FROM #timecardheader tc
    WHERE startOfWeek >
    (
        SELECT MIN(timecardDetailsGridDate)FROM #timecardday
    );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid timecard Tracking key details')
    FROM #timecardheader tc
    WHERE ISNULL(tc.timecardTrackingId, '') = '';
    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Rate Unit details')
    FROM #timecardheader tc
    WHERE (
              ISNULL(tc.rateUnit, '') = ''
              OR tc.rateUnit NOT IN ( 'H', 'D', 'W', 'BW', 'SM', 'M', 'Q', 'SA', 'A' )
          );


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid employee Id')
    FROM #timecardheader tc
    WHERE ISNULL(tc.eorEmployeeId, 0) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid occupation details')
    FROM #timecardheader tc
    WHERE ISNULL(tc.occupationCode, '') = ''
          AND ISNULL(tc.jobtitle, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Invalid negotiation Rate')
    FROM #timecardheader tc
    WHERE (
              ISNULL(tc.negotiationRate, 0) <= 0
              OR LEN(tc.negotiationRate) > 14
              OR tc.negotiationRate > 999999999
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Invalid guarantee Hours')
    FROM #timecardheader tc
    WHERE (
              LEN(tc.guaranteeHours) > 7
              OR ISNULL(tc.guaranteeHours, 0) >= 100
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(
                                    tc.timecardMsgs,
                                    ' | ',
                                    'Guaranteed Hours less than 24 are invalid for a week rate unit'
                                )
    FROM #timecardheader tc
    WHERE (
              tc.rateUnit = 'W'
              AND ISNULL(tc.guaranteeHours, 0) < 24
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(
                                    tc.timecardMsgs,
                                    ' | ',
                                    'Guaranteed Hours of 24 or less must be specified for a Day Rate Unit'
                                )
    FROM #timecardheader tc
    WHERE (
              tc.rateUnit = 'D'
              AND
              (
                  ISNULL(tc.guaranteeHours, 0) <= 0
                  OR ISNULL(tc.guaranteeHours, 0) > 24
              )
          );



    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Guaranteed Days must be entered for a Week Rate Unit')
    FROM #timecardheader tc
    WHERE (
              tc.rateUnit = 'W'
              AND ISNULL(tc.guaranteeDays, 0) < 1
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Guaranteed Days cannot be more than 7 for a Week Rate Unit')
    FROM #timecardheader tc
    WHERE (
              tc.rateUnit = 'W'
              AND ISNULL(tc.guaranteeDays, 0) > 7
          );



    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Union details')
    FROM #timecardheader tc
    WHERE ISNULL(tc.unionLocalId, 0) = 0
          AND ISNULL(unionId, '') = '';

    ------------------------ updating timecard day  -------------------------------------------------------------------------------------------------------

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid DayTracking details')
    FROM #timecardday tc
    WHERE ISNULL(tc.timecardDayTrackingId, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Grid Date')
    FROM #timecardday tc
    WHERE ISNULL(tc.timecardDetailsGridDate, '') = '';

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid TIMEIN/TIMEOUT')
    FROM #timecardday tc
    WHERE ISNULL(tc.timeIn, 0) != 0
          AND ISNULL(tc.timeOut, 0) != 0
          AND (tc.timeOut < tc.timeIn);

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid TIMEIN')
    FROM #timecardday tc
    WHERE ISNULL(tc.timeIn, 0) != 0
          AND tc.timeIn > 24;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Please Enter TIMEIN/TIMEOUT')
    FROM #timecardday tc
    WHERE (
              ISNULL(tc.timeIn, 0) = 0
              OR ISNULL(tc.timeOut, 0) = 0
          );
    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid TIMEOUT')
    FROM #timecardday tc
    WHERE ISNULL(tc.timeOut, 0) != 0
          AND tc.timeOut > 99;

    --------------------------------MEAL VALIDATION-----------------------------------------

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL1OUT/MEAL1IN TIMES')
    FROM #timecardday tc
    WHERE (
              ISNULL(tc.meal1TimeIn, 0) != 0
              AND ISNULL(tc.meal1TimeOut, 0) != 0
          )
          AND (tc.meal1TimeIn < tc.meal1TimeOut);


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL1OUT/MEAL1IN TIMES')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%MEAL1OUT/MEAL1IN%'
          AND
          (
              meal1TimeOut > 0
              AND ISNULL(meal1TimeIn, 0) = 0
          )
          OR
          (
              ISNULL(meal1TimeOut, 0) = 0
              AND meal1TimeIn > 0
          )
          OR (meal1TimeOut > meal1TimeIn);

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL1OUT/MEAL1IN TIMES')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%MEAL1OUT/MEAL1IN%'
          AND meal1TimeOut < timeIn
          AND meal1TimeOut != 0;



    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL1OUT/MEAL1IN TIMES')
    FROM #timecardday tc
    WHERE ISNULL(timecardDayMsgs, '') != ''
          AND timecardDayMsgs NOT LIKE '%Invalid MEAL1OUT/MEAL1IN TIMES%'
          AND
          (
              ISNULL(tc.meal1TimeIn, 0) = 0
              AND ISNULL(tc.meal1TimeOut, 0) != 0
          )
          OR
          (
              ISNULL(tc.meal1TimeIn, 0) != 0
              AND ISNULL(tc.meal1TimeOut, 0) = 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL1OUT/MEAL1IN TIMES ')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%MEAL1OUT/MEAL1IN%'
          AND ISNULL(tc.meal1TimeIn, 0) != 0
          AND ISNULL(tc.meal1TimeOut, 0) != 0
          AND
          (
              tc.meal1TimeIn > 99
              OR tc.meal1TimeOut > 99
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL2OUT/MEAL2IN TIMES ')
    FROM #timecardday tc
    WHERE ISNULL(tc.meal2TimeIn, 0) != 0
          AND ISNULL(tc.meal2TimeOut, 0) != 0
          AND (tc.meal2TimeIn < tc.meal2TimeOut);

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid OUT TIME ')
    FROM #timecardday tc
    WHERE (
              meal2TimeOut > 0
              AND ISNULL(timeOut, 0) = 0
              AND (tc.meal1TimeOut > tc.timeOut)
          )
          OR (meal2TimeIn > timeOut)
          OR (meal1TimeIn > timeOut);

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal 1 must be entered for Walking Meals')
    FROM #timecardday tc
    WHERE isWalkingMeal1 = 1
          AND (ISNULL(meal1TimeIn, 0) = 0);

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal 2 must not be entered for Walking Meals')
    FROM #timecardday tc
    WHERE isWalkingMeal1 = 1
          AND ISNULL(meal2TimeIn, 0) > 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal 2 Mismatched In and Out Times')
    FROM #timecardday tc
    WHERE (meal1TimeIn > timeOut)
          OR (meal1TimeIn > timeOut);


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL2OUT/MEAL2IN TIMES')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%Invalid MEAL2OUT/MEAL2IN TIMES'
          AND
          (
              ISNULL(meal2TimeOut, 0) > 0
              AND ISNULL(meal2TimeIn, 0) = 0
          )
          OR
          (
              ISNULL(meal2TimeOut, 0) = 0
              AND ISNULL(meal2TimeIn, 0) > 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL2OUT/MEAL2IN TIMES ')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%Invalid MEAL2OUT/MEAL2IN TIMES'
          AND (meal2TimeOut > meal2TimeIn)
          OR
          (
              meal2TimeOut < timeIn
              AND ISNULL(meal2TimeOut, 0) != 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL2OUT/MEAL2IN TIMES ')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%Invalid MEAL2OUT/MEAL2IN TIMES'
          AND
          (
              meal2TimeOut > 0
              AND meal2TimeIn = 0
          )
          OR
          (
              meal2TimeOut = 0
              AND meal2TimeIn > 0
          );


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL2OUT/MEAL2IN TIMES ')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%Invalid MEAL2OUT/MEAL2IN TIMES'
          AND
          (
              ISNULL(tc.meal2TimeIn, 0) = 0
              AND ISNULL(tc.meal2TimeOut, 0) != 0
          )
          OR
          (
              ISNULL(tc.meal2TimeIn, 0) != 0
              AND ISNULL(tc.meal2TimeOut, 0) = 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meals are out of order on day')
    FROM #timecardday tc
    WHERE (
              timeIn > meal1TimeOut
              AND meal1TimeOut > 0
          )
          OR
          (
              meal1TimeOut > meal2TimeOut
              AND meal2TimeOut > 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'You must not enter times when a Half Day is specified')
    FROM #timecardday tc
    WHERE isHalfDay = 1
          AND
          (
              ISNULL(timeIn, 0) != 0
              OR ISNULL(timeOut, 0) != 0
              OR ISNULL(tc.travelHours, 0) != 0
              OR ISNULL(meal1TimeIn, 0) != 0
              OR ISNULL(meal1TimeOut, 0) != 0
              OR ISNULL(meal2TimeIn, 0) != 0
              OR ISNULL(meal2TimeOut, 0) != 0
              OR ISNULL(unPaidTravelHoursTo, 0) != 0
              OR ISNULL(unPaidTravelHoursFrom, 0) != 0
          );

    ----------------------------------------------------work status validation--------------------------------------------------------------------

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Half day permitted on travel, Idle and Cancelled days only')
    FROM #timecardday tc
    WHERE isHalfDay = 1
          AND
          (
              tc.workStatus != 'IDLE'
              OR tc.workStatus != 'TRVD'
              OR tc.workStatus != 'IDLE'
              OR tc.workStatus != 'CANC'
          );

    IF EXISTS (SELECT 1 FROM #timecardday WHERE ISNULL(workStatus, '') != '')
    BEGIN
        DROP TABLE IF EXISTS #checkworkStatus;
        CREATE TABLE #checkworkStatus
        (
            WorkStatus VARCHAR(20) NULL
        );

        INSERT INTO #checkworkStatus
        SELECT DISTINCT
               su.Work_Status_Desc AS WorkStatus
        FROM CapsPay.Su_Work_Status su WITH (NOLOCK)
            JOIN #timecardday d
                ON d.unionLocalId = su.Union_Local_Id
        WHERE su.Is_Deleted = 0
        UNION ALL
        SELECT DISTINCT
               su.Work_Status_Desc AS WorkStatus
        FROM CapsPay.Su_Work_Status su WITH (NOLOCK)
        WHERE su.Is_Deleted = 0
              AND su.Contract_Type_Id = @contract_type_id;


        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid workstatus')
        FROM #timecardday tc
        WHERE tc.workStatus NOT IN
              (
                  SELECT WorkStatus FROM #checkworkStatus
              );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'You can only use work status like ''HOL'' on Holidays ')
        FROM #timecardday tc
        WHERE timecardDayMsgs NOT LIKE '%Invalid workstatus%'
              AND
              (
                  tc.workStatus LIKE '%IDLE%'
                  OR tc.workStatus LIKE '%canc%'
                  OR tc.workStatus LIKE '%Hol%'
                  OR workStatus = 'HNW'
              )
              AND NOT EXISTS
        (
            SELECT DISTINCT
                   hd.Holiday_Date
            FROM CapsPay.Ax_Union_Holiday uh
                INNER JOIN CapsPay.Ax_Union_Local ul
                    ON uh.Union_Local_Id = ul.Union_Local_Id
                       AND ul.Is_Deleted = 0
                INNER JOIN #timecardday td
                    ON (
                           td.unionId = ul.Union_Id
                           OR td.unionLocalId = ul.Union_Local_Id
                       )
                INNER JOIN CapsPay.Su_Holiday_Date hd
                    ON hd.Holiday_Def_Id = uh.Holiday_Def_Id
                       AND hd.Is_Deleted = 0
                       AND hd.Holiday_Date = td.timecardDetailsGridDate
            WHERE uh.Is_Deleted = 0
        );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'YOU MUST NOT ENTER ANY TIMES ON TRAVEL DAYS')
        FROM #timecardday tc
        WHERE tc.workStatus LIKE '%travel%'
              AND
              (
                  ISNULL(tc.timeIn, 0) != 0
                  OR ISNULL(tc.timeOut, 0) != 0
                  OR ISNULL(tc.meal1TimeIn, 0) != 0
                  OR ISNULL(tc.meal1TimeOut, 0) != 0
              );
    END;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'You must not enter Meals, etc. on Idle/ Cancel/Holiday  days')
    FROM #timecardday tc
    WHERE (
              tc.workStatus LIKE '%IDLE%'
              OR tc.workStatus LIKE '%canc%'
              OR tc.workStatus LIKE '%Hol%'
              OR workStatus = 'HNW'
          )
          AND
          (
              ISNULL(tc.timeIn, 0) != 0
              OR ISNULL(tc.timeOut, 0) != 0
              OR ISNULL(tc.meal1TimeIn, 0) != 0
              OR ISNULL(tc.meal1TimeOut, 0) != 0
              OR ISNULL(tc.meal2TimeIn, 0) != 0
              OR ISNULL(tc.meal2TimeOut, 0) != 0
              OR ISNULL(tc.travelHours, 0) != 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'WORK ZONE MUST EQUAL DISTANT TO USE UNPAID TRAVEL FIELDS')
    FROM #timecardday tc
    WHERE (
              ISNULL(unPaidTravelHoursFrom, 0) != 0
              OR ISNULL(unPaidTravelHoursTo, 0) != 0
          )
          AND workZone != 'DISTANT';

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(
                                    timecardDayMsgs,
                                    ' | ',
                                    'You cannot enter Drive Time on the same work date as Unpaid Travel. Please remove one '
                                )
    FROM #timecardday tc
    WHERE (
              ISNULL(unPaidTravelHoursFrom, 0) != 0
              OR ISNULL(unPaidTravelHoursTo, 0) != 0
          )
          AND ISNULL(travelHours, 0) != 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Tk1value')
    FROM #timecardday tc
    WHERE ISNULL(tk1value, 0) != 0
          AND LEN(tk1value) > 20;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Tk1value')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%Invalid Tk1value%'
          AND ISNULL(tk1value, 0) = 0
          AND EXISTS
    (
        SELECT 1
        FROM #timecardday tcd
            JOIN #timecardheader tch
                ON tch.projectId = tcd.projectId
            INNER JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
                ON tch.projectId = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
                ON proj.Client_Id = cl.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Tracking_Key_Set tks WITH (NOLOCK)
                ON COALESCE(proj.Tracking_Key_Set_Id, cl.Tracking_Key_Set_Id) = tks.Tracking_Key_Set_Id
                   AND tks.Is_Deleted = 0
        WHERE proj.Is_Deleted = 0
              AND
              (
                  tks.Is_Tk1_Req = 1
                  OR tks.Is_Tk2_Req = 1
                  OR tks.Is_Tk3_Req = 1
              )
    );

    --------------------------------------------updating timecard expenses-----------------------------------------------------------------------------------

    UPDATE tc
    SET isValidationFailed = 1,
        tc.expenseMsgs = CONCAT(expenseMsgs, ' | ', 'Invalid Tk1value')
    FROM #timecard_expenses_details_gross tc
    WHERE ISNULL(tk1value, 0) != 0
          AND LEN(tk1value) > 20;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.expenseMsgs = CONCAT(expenseMsgs, ' | ', 'Invalid Tk1value')
    FROM #timecard_expenses_details_gross tc
    WHERE tc.expenseMsgs NOT LIKE '%Invalid Tk1value%'
          AND ISNULL(tk1value, 0) = 0
          AND EXISTS
    (
        SELECT 1
        FROM #timecardday tcd
            JOIN #timecardheader tch
                ON tch.projectId = tcd.projectId
            INNER JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
                ON tch.projectId = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
                ON proj.Client_Id = cl.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Tracking_Key_Set tks WITH (NOLOCK)
                ON COALESCE(proj.Tracking_Key_Set_Id, cl.Tracking_Key_Set_Id) = tks.Tracking_Key_Set_Id
                   AND tks.Is_Deleted = 0
        WHERE proj.Is_Deleted = 0
              AND
              (
                  tks.Is_Tk1_Req = 1
                  OR tks.Is_Tk2_Req = 1
                  OR tks.Is_Tk3_Req = 1
              )
    );

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense defination')
    FROM #timecard_expenses_details_gross tcd
    WHERE ISNULL(tcd.timecardExpenseDefId, 0) = 0;

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense Tracking key details')
    FROM #timecard_expenses_details_gross tcd
    WHERE ISNULL(tcd.timecardExpenseTrackingId, '') = '';

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense date')
    FROM #timecard_expenses_details_gross tcd
    WHERE ISNULL(tcd.expenseDate, '') = '';

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid expenseDate')
    FROM #timecard_expenses_details_gross tcd
    WHERE expenseMsgs NOT LIKE '%Invalid Expense date%'
          AND ISNULL(tcd.expenseDate, '') != ''
          AND TRY_CONVERT(DATE, expenseDate) IS NULL;

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense rate')
    FROM #timecard_expenses_details_gross tcd
    WHERE (
              LEN(tcd.expenseRate) > 14
              OR tcd.expenseRate > 999999999
              OR ISNULL(tcd.expenseRate, 0) = 0
          );

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense Quantity')
    FROM #timecard_expenses_details_gross tcd
    WHERE (
              LEN(tcd.expenseQuantity) > 13
              OR tcd.expenseQuantity > 9999999
              OR ISNULL(tcd.expenseQuantity, 0) = 0
          );



    -------------------------------------Final Result---------------------------------------------------------------------------------------------------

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
        FROM #timecardday tc
        UNION
        SELECT DISTINCT
               'Validation Passed' AS message,
               tc.timecardHeaderId,
               tc.isValidationFailed
        FROM #timecardheader tc
    ) result;


    IF EXISTS (SELECT 1 FROM #result WHERE isValidationFailed = 1)
    BEGIN
        SELECT DISTINCT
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
            FROM #timecardheader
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
            FROM #timecardday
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
