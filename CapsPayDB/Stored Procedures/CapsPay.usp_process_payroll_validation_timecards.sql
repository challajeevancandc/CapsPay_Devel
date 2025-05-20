SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.usp_process_payroll_validation_timecards
    (
        @P_Payroll_Input_Id BIGINT,
        @P_Batch_Id         BIGINT,
        @P_User_Id          INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            DECLARE @json VARCHAR(MAX) =
                        (
                            SELECT
                                Payroll_Input
                            FROM
                                CapsPay.Payroll_Input WITH (NOLOCK)
                            WHERE
                                Payroll_Input_Id = @P_Payroll_Input_Id
                                AND Is_Deleted = 0
                        );

            ------------------inserting header and day level JSON data ------------------------  

            DROP TABLE IF EXISTS #timecard_details;
            CREATE TABLE #timecard_details
                (
                    id                               INT           IDENTITY(1, 1),
                    headersourceTable                VARCHAR(50),
                    daysourceTable                   VARCHAR(50),
                    timecardHeaderId                 BIGINT,
                    startOfWeek                      DATE,
                    eorEmployeeId                    INT,
                    batchId                          BIGINT,
                    projectId                        INT,
                    CreatedUser                      INT,
                    CreatedOn                        DATETIME      NOT NULL
                        DEFAULT ((GETDATE())),
                    timecardTrackingId               VARCHAR(100)  NULL,
                    timecardDayTrackingId            VARCHAR(300)  NULL,
                    source                           VARCHAR(200),
                    projectLocationID                INT,
                    rateUnit                         VARCHAR(10),
                    scheduleOccupationId             INT,
                    occupationCode                   VARCHAR(20),
                    jobTitle                         VARCHAR(255)  NULL,
                    negotiationRate                  DECIMAL(16, 6),
                    unionId                          VARCHAR(20),
                    unionLocalId                     INT,
                    timecardDetailsGridDate          VARCHAR(50),
                    isValidationFailed               BIT           NOT NULL
                        DEFAULT ((0)),
                    timecardMsgs                     VARCHAR(8000) NOT NULL
                        DEFAULT (('')),
                    timecardDayMsgs                  VARCHAR(8000) NOT NULL
                        DEFAULT (('')),
                    guaranteeHours                   DECIMAL(9, 2),
                    guaranteeDays                    INT,
                    timecardDetailsprojectLocationId INT,
                    clientId                         INT,
                    dayScheduleOccupationId          INT,
                    dayOccupationCode                VARCHAR(20),
                    dayJobTitle                      VARCHAR(255)  NULL,
                    timeIn                           DECIMAL(9, 2) NULL,
                    timeOut                          DECIMAL(9, 2) NULL,
                    meal1TimeOut                     DECIMAL(9, 2) NULL,
                    meal1TimeIn                      DECIMAL(9, 2) NULL,
                    meal2TimeOut                     DECIMAL(9, 2) NULL,
                    meal2TimeIn                      DECIMAL(9, 2) NULL,
                    tk1value                         VARCHAR(15),
                    tk2value                         VARCHAR(15),
                    tk3value                         VARCHAR(15),
                    tk4value                         VARCHAR(15),
                    tk5value                         VARCHAR(15),
                    tk6value                         VARCHAR(15),
                    tk7value                         VARCHAR(15),
                    tk8value                         VARCHAR(15),
                    tk9value                         VARCHAR(15),
                    tk10value                        VARCHAR(15),
                    workStatus                       VARCHAR(20),
                    unPaidTravelHoursFrom            DECIMAL(9, 2),
                    unPaidTravelHoursTo              DECIMAL(9, 2),
                    workZone                         VARCHAR(20),
                    travelHours                      DECIMAL(9, 2),
                    isHalfDay                        BIT           NOT NULL
                        DEFAULT ((0)),
                    hireLocationId                   SMALLINT,
                    isWalkingMeal1                   BIT           NOT NULL
                        DEFAULT ((0)),
                    isPayPremiumOt                   BIT           NOT NULL
                        DEFAULT ((0)),
                    employeeTypeId                   SMALLINT,
                    eorId                            TINYINT,
                    isNdb                            BIT           NULL,
                    NDBTimeOut                       DECIMAL(9, 2) NULL,
                    NDBTimeIn                        DECIMAL(9, 2) NULL,
                    contract_type_id                 INT,
                    contract_id                      INT,
                    locationId                       INT,
                    dayLocationId                    INT,
                    isHoliday                        BIT
                );

            INSERT INTO #timecard_details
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
                    jobTitle,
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
                    tk2value,
                    tk3value,
                    tk4value,
                    tk5value,
                    tk6value,
                    tk7value,
                    tk8value,
                    tk9value,
                    tk10value,
                    workStatus,
                    unPaidTravelHoursFrom,
                    unPaidTravelHoursTo,
                    workZone,
                    travelHours,
                    isHalfDay,
                    hireLocationId,
                    isWalkingMeal1,
                    isPayPremiumOt,
                    employeeTypeId,
                    eorId,
                    isNdb,
                    NDBTimeOut,
                    NDBTimeIn,
                    isHoliday
                )
                        SELECT DISTINCT
                               timecardHeaderId                AS timecardheaderId,
                               startOfWeek,
                               eorEmployeeId,
                               batchId                         AS batchId,
                               projectId,
                               updateUser                      AS CreatedUser,
                               GETDATE()                       AS CreatedOn,
                               timecardTrackingId,
                               timecardDayTrackingId,
                               source                          AS source,
                               projectLocationId,
                               rateUnit                        AS rateUnit,
                               occCode                         AS occupationCode,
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
                               dayJobTitle                     AS dayJobTitle,
                               timecardDetailsTimeIn           AS timeIn,
                               timecardDetailsTimeOut          AS [timeOut],
                               timecardDetailsMeal1TimeOut     AS meal1TimeOut,
                               timecardDetailsMeal1TimeIn      AS meal1TimeIn,
                               timecardDetailsMeal2TimeOut     AS meal2TimeOut,
                               timecardDetailsMeal2TimeIn      AS meal2TimeIn,
                               tk1value,
                               tk2value,
                               tk3value,
                               tk4value,
                               tk5value,
                               tk6value,
                               tk7value,
                               tk8value,
                               tk9value,
                               tk10value,
                               workStatus,
                               unPaidTravelHoursFrom,
                               unPaidTravelHoursTo,
                               workZone,
                               travelHours,
                               isHalfDay,
                               hireLocationId,
                               isWalkingMeal1,
                               isPayPremiumOt,
                               employeeTypeId,
                               eorId,
                               isNdb,
                               timecardDetailsNDBTimeOut,
                               timecardDetailsNDBTimeIn,
                               isHoliday                       AS isHoliday
                        FROM
                               OPENJSON(@json, '$.tcPayrollInput')
                                   WITH
                                       (
                                           packageHeader NVARCHAR(MAX) '$.packageHeader' AS JSON,
                                           timecards NVARCHAR(MAX) '$.timecards' AS JSON,
                                           batchId INT '$.batchId',
                                           PackageTrackingId VARCHAR(200) '$.PackageTrackingId',
                                           source VARCHAR(200) '$.source',
                                           updateUser VARCHAR(200) '$.updateUser'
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
                                           hireLocationId INT '$.hireLocationId',
                                           isPayPremiumOt VARCHAR(30) '$.isPayPremiumOt'
                                       )
                            CROSS APPLY
                               OPENJSON(employee)
                                   WITH
                                       (
                                           eorEmployeeId BIGINT '$.eorEmployeeId',
                                           ssn VARCHAR(20) '$.Code',
                                           firstName VARCHAR(50) '$.firstName',
                                           lastName VARCHAR(50) '$.lastName',
                                           employeeTypeId VARCHAR(50) '$.employeeTypeId',
                                           eorId VARCHAR(10) '$.eorId'
                                       )
                            CROSS APPLY
                               OPENJSON(dealmemo)
                                   WITH
                                       (
                                           guaranteeHours DECIMAL(5, 2) '$.guaranteeHours',
                                           negotiationRate DECIMAL(16, 6) '$.negotiationRate'
                                       )
                            CROSS APPLY
                               OPENJSON([union])
                                   WITH
                                       (
                                           unionId VARCHAR(20) '$.unionId',
                                           unionLocalId INT '$.unionLocalId'
                                       )
                            CROSS APPLY
                               OPENJSON(occupation)
                                   WITH
                                       (
                                           occCode VARCHAR(200) '$.occCode',
                                           jobtitle VARCHAR(255) '$.occDesc'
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
                                           timecardDetailsTimeIn DECIMAL(9, 2) '$.timeIn',
                                           timecardDetailsMeal1TimeOut DECIMAL(9, 2) '$.meal1TimeOut',
                                           timecardDetailsMeal1TimeIn DECIMAL(9, 2) '$.meal1TimeIn',
                                           timecardDetailsMeal2TimeOut DECIMAL(9, 2) '$.meal2TimeOut',
                                           timecardDetailsMeal2TimeIn DECIMAL(9, 2) '$.meal2TimeIn',
                                           timecardDetailsTimeOut DECIMAL(9, 2) '$.timeOut',
                                           tk1value VARCHAR(20) '$.tk1Value',
                                           tk2value VARCHAR(20) '$.tk2Value',
                                           tk3value VARCHAR(20) '$.tk3Value',
                                           tk4value VARCHAR(20) '$.tk4Value',
                                           tk5value VARCHAR(20) '$.tk5Value',
                                           tk6value VARCHAR(20) '$.tk6Value',
                                           tk7value VARCHAR(20) '$.tk7Value',
                                           tk8value VARCHAR(20) '$.tk8Value',
                                           tk9value VARCHAR(20) '$.tk9Value',
                                           tk10value VARCHAR(20) '$.tk10Value',
                                           workStatus VARCHAR(30) '$.workStatus',
                                           unPaidTravelHoursFrom DECIMAL(18, 2) '$.unPaidTravelHoursFrom',
                                           unPaidTravelHoursTo DECIMAL(18, 2) '$.unPaidTravelHoursTo',
                                           workZone VARCHAR(20) '$.workZone',
                                           travelHours DECIMAL(9, 2) '$.travelHours',
                                           isHalfDay VARCHAR(3) '$.isHalfDay',
                                           isWalkingMeal1 VARCHAR(3) '$.isWalkingMeal1',
                                           isNdb BIT '$.isNdb',
                                           timecardDetailsNDBTimeOut DECIMAL(9, 2) '$.ndbOut',
                                           timecardDetailsNDBTimeIn DECIMAL(9, 2) '$.ndbIn',
                                           isHoliday BIT '$.isHoliday'
                                       )
                            CROSS APPLY
                               OPENJSON(timecardDetailsOccupation)
                                   WITH
                                       (
                                           dayOccupationCode VARCHAR(500) '$.occCode',
                                           dayJobTitle VARCHAR(255) '$.occDesc'
                                       );

            UPDATE
                tc
            SET
                batchId = ISNULL(batchId, @P_Batch_Id),
                CreatedUser = ISNULL(CreatedUser, @P_User_Id),
                rateUnit = IIF(
                               rateUnit IN (
                                               'HR', 'H'
                                           ),
                               'H',
                               IIF(
                                   rateUnit IN (
                                                   'DAY', 'D'
                                               ),
                                   'D',
                                   IIF(
                                       rateUnit IN (
                                                       'WEEK', 'W'
                                                   ),
                                       'W',
                                       IIF(rateUnit = 'BW',
                                           'BW',
                                           IIF(rateUnit = 'SM',
                                               'SM',
                                               IIF(rateUnit = 'M',
                                                   'M',
                                                   IIF(rateUnit = 'Q',
                                                       'Q',
                                                       IIF(rateUnit = 'SA', 'SA', IIF(rateUnit = 'A', 'A', NULL))))))))),
                dayJobTitle = IIF(ISNULL(dayJobTitle, '') = '', NULL, dayJobTitle),
                isHoliday = ISNULL(isHoliday, 0)
            FROM
                #timecard_details tc;

            UPDATE
                    td
            SET
                    td.clientId = cl.Client_Id
            FROM
                    #timecard_details  td
                INNER JOIN
                    CapsPay.Pa_Batch   pb
                        ON pb.Batch_Id = td.batchId
                INNER JOIN
                    CapsPay.Cl_Project prj
                        ON prj.Project_Id = pb.Project_Id
                INNER JOIN
                    CapsPay.Cl_Client  cl
                        ON cl.Client_Id = prj.Client_Id;

            ------------------------- Expenses json data -------------------  
            DROP TABLE IF EXISTS #timecard_expenses;
            CREATE TABLE #timecard_expenses
                (
                    id                        INT            IDENTITY(1, 1),
                    sourceTable               VARCHAR(50),
                    eorEmployeeId             INT,
                    timecardHeaderId          BIGINT,
                    timecardExpenseDefId      INT            NULL,
                    timecardExpenseTrackingId VARCHAR(200),
                    expenseDate               VARCHAR(20),
                    isValidationFailed        BIT            NOT NULL
                        DEFAULT ((0)),
                    expenseMsgs               VARCHAR(8000)  NOT NULL
                        DEFAULT (('')),
                    expenseQuantity           DECIMAL(13, 4) NULL,
                    expenseRate               DECIMAL(16, 6) NULL,
                    tk1value                  VARCHAR(15),
                    expenseProjectLocationId  INT,
                    rentalDays                VARCHAR(MAX)   NULL
                );

            INSERT INTO #timecard_expenses
                (
                    sourceTable,
                    eorEmployeeId,
                    timecardHeaderId,
                    timecardExpenseDefId,
                    timecardExpenseTrackingId,
                    expenseDate,
                    expenseQuantity,
                    expenseRate,
                    tk1value,
                    expenseProjectLocationId,
                    rentalDays
                )
                        SELECT
                            'Timecard Expenses'      AS sourceTable,
                            eorEmployeeId,
                            timecardHeaderId,
                            timecardExpenseDefId,
                            timecardExpenseTrackingId,
                            expenseDate,
                            expenseQuantity,
                            expenseRate,
                            tk1value,
                            expenseProjectLocationId,
                            (
                                SELECT
                                    '[' + STRING_AGG('"' + rentalDays + '"', ',') + ']'
                                FROM
                                    OPENJSON(rental)
                                        WITH
                                            (
                                                rentalDays VARCHAR(MAX) '$'
                                            )
                            )                        AS rentalDays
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
                                        eorEmployeeId INT '$.eorEmployeeId'
                                    )
                            CROSS APPLY
                            OPENJSON(expenses)
                                WITH
                                    (
                                        timecardExpenseTrackingId VARCHAR(100) '$.expenseItemId',
                                        timecardExpenseDefId VARCHAR(20) '$.expenseDefId',
                                        expenseDate VARCHAR(20) '$.expenseDate',
                                        expenseQuantity DECIMAL(13, 4) '$.expenseQuantity',
                                        expenseRate DECIMAL(16, 6) '$.expenseRate',
                                        tk1value VARCHAR(20) '$.expenseTK1',
                                        expenseProjectLocationId INT '$.projectLocationId',
                                        rental NVARCHAR(MAX) '$.rentalDays' AS JSON
                                    );

            -- Declare cursor
            DECLARE expense_cursor CURSOR FOR
                SELECT
                    id,
                    timecardExpenseDefId,
                    rentalDays
                FROM
                    #timecard_expenses;

            -- Declare variables to hold cursor values
            DECLARE
                @id                   INT,
                @timecardExpenseDefId INT,
                @rentalDays           NVARCHAR(MAX);
            DECLARE
                @expenseQuantity DECIMAL(13, 4),
                @expenseDate     VARCHAR(20);

            -- Open cursor
            OPEN expense_cursor;

            -- Fetch the first row
            FETCH NEXT FROM expense_cursor
            INTO
                @id,
                @timecardExpenseDefId,
                @rentalDays;

            -- Loop through rows
            WHILE @@FETCH_STATUS = 0
                BEGIN
                    IF @timecardExpenseDefId = 7
                        BEGIN
                            -- Calculate expenseQuantity as the number of comma-separated values in rentalDays
                            SET @expenseQuantity =
                                (
                                    SELECT
                                        COUNT(Value)
                                    FROM
                                        OPENJSON(@rentalDays)
                                );

                            -- Calculate expenseDate as the max of rentalDays
                            SET @expenseDate =
                                (
                                    SELECT
                                        MAX(Value)
                                    FROM
                                        OPENJSON(@rentalDays)
                                );

                            -- Update the record
                            UPDATE
                                #timecard_expenses
                            SET
                                expenseQuantity = @expenseQuantity,
                                expenseDate = @expenseDate
                            WHERE
                                id = @id;
                        END;
                    ELSE
                        BEGIN
                            -- Set rentalDays to NULL if timecardExpenseDefId is not 7
                            UPDATE
                                #timecard_expenses
                            SET
                                rentalDays = NULL
                            WHERE
                                id = @id;
                        END;

                    -- Fetch the next row
                    FETCH NEXT FROM expense_cursor
                    INTO
                        @id,
                        @timecardExpenseDefId,
                        @rentalDays;
                END;

            -- Close and deallocate cursor
            CLOSE expense_cursor;
            DEALLOCATE expense_cursor;

            DECLARE @projectId INT =
                        (
                            SELECT TOP 1
                                   tc.projectId
                            FROM
                                   #timecard_details tc
                        );

            DECLARE @contract_type_id INT =
                        (
                            SELECT
                                proj.Contract_Type_Id
                            FROM
                                CapsPay.Cl_Project proj
                            WHERE
                                proj.Is_Deleted = 0
                                AND proj.Project_Id = @projectId
                        );

            UPDATE
                tc
            SET
                tc.contract_type_id = @contract_type_id
            FROM
                #timecard_details tc;

            UPDATE
                    tc
            SET
                    tc.locationId = projloc.Location_Id
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Cl_Project_Location projloc
                        ON tc.projectLocationID = projloc.Project_Location_Id
                           AND projloc.Is_Deleted = 0;

            UPDATE
                    tc
            SET
                    tc.dayLocationId = projloc.Location_Id
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Cl_Project_Location projloc
                        ON tc.timecardDetailsprojectLocationId = projloc.Project_Location_Id
                           AND projloc.Is_Deleted = 0;

            DROP TABLE IF EXISTS #contractDetail;

            CREATE TABLE #contractDetail
                (
                    isNdbAllowed         BIT,
                    unionId              VARCHAR(20),
                    contractId           INT,
                    unionContractId      INT,
                    scheduleOccupationId INT,
                    Description          VARCHAR(250),
                    scheduleId           INT,
                    id                   INT
                );

            INSERT INTO #contractDetail
                (
                    isNdbAllowed,
                    unionId,
                    contractId,
                    unionContractId,
                    scheduleOccupationId,
                    Description,
                    scheduleId,
                    id
                )
                        SELECT  DISTINCT
                                cont.Is_Ndb_Allowed              AS isNdbAllowed,
                                tc.unionId                       AS unionId,
                                cont.Contract_Id                 AS contractId,
                                sched.Union_Contract_Id          AS unionContractId,
                                sched_occ.Schedule_Occupation_Id AS scheduleOccupationId,
                                sched_occ.Description            AS description,
                                sched.Schedule_Id                scheduleId,
                                tc.id
                        FROM
                                #timecard_details                 tc
                            INNER JOIN
                                CapsPay.Ax_Union_Local            un
                                    ON un.Union_Local_Id = tc.unionLocalId
                                       AND un.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Union_Contract         un_cont
                                    ON un_cont.Union_Local_Id = un.Union_Local_Id
                                       AND un_cont.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Contract               cont
                                    ON cont.Contract_Id = un_cont.Contract_Id
                                       AND cont.Is_Deleted = 0
                                       AND cont.Is_Active = 1
                            INNER JOIN
                                CapsPay.Hg_Contract_Type          ct
                                    ON ct.Contract_Type_Id = cont.Contract_Type_Id
                                       AND ct.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule               sched
                                    ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                                       AND sched.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule_Occupation    sched_occ
                                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                                       AND sched_occ.Is_Active = 1
                                       AND sched_occ.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Contract_Work_Location cont_work_loc
                                    ON cont_work_loc.Contract_Id = cont.Contract_Id
                                       AND cont_work_loc.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Client_Contract        cl_cont
                                    ON cl_cont.Contract_Id = cont.Contract_Id
                                       AND cl_cont.Is_Deleted = 0
                                       AND cl_cont.Client_Id = tc.clientId
                            LEFT JOIN
                                CapsPay.Hg_Contract_Hire_Location cont_hloc
                                    ON cont_hloc.Contract_Id = cont.Contract_Id
                                       AND cont_hloc.Is_Deleted = 0
                        WHERE
                                cont_work_loc.Location_Id = tc.locationId
                                AND sched_occ.Occ_Code = tc.occupationCode
                                AND ct.Contract_Type_Id = tc.contract_type_id
                                AND un.Is_Deleted = 0
                                AND
                                    (
                                        cont_hloc.Hire_Location_Id = tc.hireLocationId
                                        OR tc.hireLocationId IS NULL
                                    )
                                AND cl_cont.Contract_Id IS NOT NULL;


            INSERT INTO #contractDetail
                (
                    isNdbAllowed,
                    unionId,
                    contractId,
                    unionContractId,
                    scheduleOccupationId,
                    Description,
                    scheduleId,
                    id
                )
                        SELECT  DISTINCT
                                cont.Is_Ndb_Allowed              AS isNdbAllowed,
                                tc.unionId                       AS unionId,
                                cont.Contract_Id                 AS contractId,
                                sched.Union_Contract_Id          AS unionContractId,
                                sched_occ.Schedule_Occupation_Id AS scheduleOccupationId,
                                sched_occ.Description            AS description,
                                sched.Schedule_Id                scheduleId,
                                tc.id
                        FROM
                                #timecard_details                 tc
                            INNER JOIN
                                CapsPay.Ax_Union_Local            un
                                    ON un.Union_Local_Id = tc.unionLocalId
                                       AND un.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Union_Contract         un_cont
                                    ON un_cont.Union_Local_Id = un.Union_Local_Id
                                       AND un_cont.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Contract               cont
                                    ON cont.Contract_Id = un_cont.Contract_Id
                                       AND cont.Is_Deleted = 0
                                       AND cont.Is_Active = 1
                            INNER JOIN
                                CapsPay.Hg_Contract_Type          ct
                                    ON ct.Contract_Type_Id = cont.Contract_Type_Id
                                       AND ct.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule               sched
                                    ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                                       AND sched.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule_Occupation    sched_occ
                                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                                       AND sched_occ.Is_Active = 1
                                       AND sched_occ.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Contract_Work_Location cont_work_loc
                                    ON cont_work_loc.Contract_Id = cont.Contract_Id
                                       AND cont_work_loc.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Hg_Contract_Hire_Location cont_hloc
                                    ON cont_hloc.Contract_Id = cont.Contract_Id
                                       AND cont_hloc.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Project_Contract       proj_cont
                                    ON proj_cont.Contract_Id = cont.Contract_Id
                                       AND proj_cont.Is_Deleted = 0
                                       AND proj_cont.Project_Id = tc.projectId
                        WHERE
                                cont_work_loc.Location_Id = tc.locationId
                                AND sched_occ.Occ_Code = tc.occupationCode
                                AND ct.Contract_Type_Id = tc.contract_type_id
                                AND un.Is_Deleted = 0
                                AND
                                    (
                                        cont_hloc.Hire_Location_Id = tc.hireLocationId
                                        OR tc.hireLocationId IS NULL
                                    )
                                AND proj_cont.Contract_Id IS NOT NULL
                                AND NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    #contractDetail
                            );
							
            DROP TABLE IF EXISTS #dayContractDetails;

            CREATE TABLE #dayContractDetails
                (
                    isNdbAllowed         BIT,
                    unionId              VARCHAR(20),
                    contractId           INT,
                    unionContractId      INT,
                    scheduleOccupationId INT,
                    Description          VARCHAR(250),
                    scheduleId           INT,
                    id                   INT
                );

            INSERT INTO #dayContractDetails
                (
                    isNdbAllowed,
                    unionId,
                    contractId,
                    unionContractId,
                    scheduleOccupationId,
                    Description,
                    scheduleId,
                    id
                )
                        SELECT  DISTINCT
                                cont.Is_Ndb_Allowed              AS isNdbAllowed,
                                tc.unionId                       AS unionId,
                                cont.Contract_Id                 AS contractId,
                                sched.Union_Contract_Id          AS unionContractId,
                                sched_occ.Schedule_Occupation_Id AS scheduleOccupationId,
                                sched_occ.Description            AS description,
                                sched.Schedule_Id                scheduleId,
                                tc.id
                        FROM
                                #timecard_details                 tc
                            INNER JOIN
                                CapsPay.Ax_Union_Local            un
                                    ON un.Union_Local_Id = tc.unionLocalId
                                       AND un.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Union_Contract         un_cont
                                    ON un_cont.Union_Local_Id = un.Union_Local_Id
                                       AND un_cont.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Contract               cont
                                    ON cont.Contract_Id = un_cont.Contract_Id
                                       AND cont.Is_Deleted = 0
                                       AND cont.Is_Active = 1
                            INNER JOIN
                                CapsPay.Hg_Contract_Type          ct
                                    ON ct.Contract_Type_Id = cont.Contract_Type_Id
                                       AND ct.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule               sched
                                    ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                                       AND sched.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule_Occupation    sched_occ
                                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                                       AND sched_occ.Is_Active = 1
                                       AND sched_occ.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Contract_Work_Location cont_work_loc
                                    ON cont_work_loc.Contract_Id = cont.Contract_Id
                                       AND cont_work_loc.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Client_Contract        cl_cont
                                    ON cl_cont.Contract_Id = cont.Contract_Id
                                       AND cl_cont.Is_Deleted = 0
                                       AND cl_cont.Client_Id = tc.clientId
                            LEFT JOIN
                                CapsPay.Hg_Contract_Hire_Location cont_hloc
                                    ON cont_hloc.Contract_Id = cont.Contract_Id
                                       AND cont_hloc.Is_Deleted = 0
                        WHERE
                                cont_work_loc.Location_Id = tc.dayLocationId
                                AND sched_occ.Occ_Code = tc.dayOccupationCode
                                AND ct.Contract_Type_Id = tc.contract_type_id
                                AND un.Is_Deleted = 0
                                AND
                                    (
                                        cont_hloc.Hire_Location_Id = tc.hireLocationId
                                        OR tc.hireLocationId IS NULL
                                    )
                                AND cl_cont.Contract_Id IS NOT NULL;


            INSERT INTO #dayContractDetails
                (
                    isNdbAllowed,
                    unionId,
                    contractId,
                    unionContractId,
                    scheduleOccupationId,
                    Description,
                    scheduleId,
                    id
                )
                        SELECT  DISTINCT
                                cont.Is_Ndb_Allowed              AS isNdbAllowed,
                                tc.unionId                       AS unionId,
                                cont.Contract_Id                 AS contractId,
                                sched.Union_Contract_Id          AS unionContractId,
                                sched_occ.Schedule_Occupation_Id AS scheduleOccupationId,
                                sched_occ.Description            AS description,
                                sched.Schedule_Id                scheduleId,
                                tc.id
                        FROM
                                #timecard_details                 tc
                            INNER JOIN
                                CapsPay.Ax_Union_Local            un
                                    ON un.Union_Local_Id = tc.unionLocalId
                                       AND un.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Union_Contract         un_cont
                                    ON un_cont.Union_Local_Id = un.Union_Local_Id
                                       AND un_cont.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Contract               cont
                                    ON cont.Contract_Id = un_cont.Contract_Id
                                       AND cont.Is_Deleted = 0
                                       AND cont.Is_Active = 1
                            INNER JOIN
                                CapsPay.Hg_Contract_Type          ct
                                    ON ct.Contract_Type_Id = cont.Contract_Type_Id
                                       AND ct.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule               sched
                                    ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
                                       AND sched.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule_Occupation    sched_occ
                                    ON sched.Schedule_Id = sched_occ.Schedule_Id
                                       AND sched_occ.Is_Active = 1
                                       AND sched_occ.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Contract_Work_Location cont_work_loc
                                    ON cont_work_loc.Contract_Id = cont.Contract_Id
                                       AND cont_work_loc.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Hg_Contract_Hire_Location cont_hloc
                                    ON cont_hloc.Contract_Id = cont.Contract_Id
                                       AND cont_hloc.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Project_Contract       proj_cont
                                    ON proj_cont.Contract_Id = cont.Contract_Id
                                       AND proj_cont.Is_Deleted = 0
                                       AND proj_cont.Project_Id = tc.projectId
                        WHERE
                                cont_work_loc.Location_Id = tc.dayLocationId
                                AND sched_occ.Occ_Code = tc.dayOccupationCode
                                AND ct.Contract_Type_Id = tc.contract_type_id
                                AND un.Is_Deleted = 0
                                AND
                                    (
                                        cont_hloc.Hire_Location_Id = tc.hireLocationId
                                        OR tc.hireLocationId IS NULL
                                    )
                                AND proj_cont.Contract_Id IS NOT NULL
                                AND NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    #dayContractDetails
                            );

            UPDATE
                    tc
            SET
                    tc.contract_id = cd.contractId,
                    tc.jobTitle = cd.Description,
                    tc.scheduleOccupationId = cd.scheduleOccupationId
            FROM
                    #timecard_details tc
                JOIN
                    #contractDetail   cd
                        ON cd.id = tc.id;

            UPDATE
                    tc
            SET
                    tc.dayJobTitle = cd.Description,
                    tc.dayScheduleOccupationId = cd.scheduleOccupationId
            FROM
                    #timecard_details   tc
                JOIN
                    #dayContractDetails cd
                        ON cd.id = tc.id;

            ---------Seprating timecard data into header and day wise------------------  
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
                   jobTitle,
                   negotiationRate,
                   unionId,
                   unionLocalId,
                   isValidationFailed,
                   timecardMsgs,
                   guaranteeHours,
                   guaranteeDays,
                   clientId,
                   hireLocationId,
                   isPayPremiumOt,
                   employeeTypeId,
                   eorId,
                   locationId,
                   contract_type_id,
                   contract_id,
                   scheduleOccupationId
            INTO
                   #timecardheader
            FROM
                   #timecard_details;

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
                   tk2value,
                   tk3value,
                   tk4value,
                   tk5value,
                   tk6value,
                   tk7value,
                   tk8value,
                   tk9value,
                   tk10value,
                   workStatus,
                   unionLocalId,
                   unPaidTravelHoursFrom,
                   unPaidTravelHoursTo,
                   workZone,
                   travelHours,
                   isHalfDay,
                   isWalkingMeal1,
                   isNdb,
                   NDBTimeOut,
                   NDBTimeIn,
                   dayLocationId,
                   contract_type_id,
                   contract_id,
                   CONVERT(BIT, 0)                 AS isErrored,
                   CONVERT(VARCHAR(200), NULL)     AS defaultMsgs,
                   dayScheduleOccupationId,
                   isHoliday
            INTO
                   #timecardday
            FROM
                   #timecard_details;
            --------------------------------------------VALIDATIONS BEGINS----------------------------------------------------------------------  
            ------------Project validation----------  

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project details')
            FROM
                #timecardheader tc
            WHERE
                ISNULL(tc.projectId, 0) = 0;

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(
                                         timecardMsgs, ' | ',
                                         'No Active Contract Found, check the Work / Hire Location / Union Id / Job combination'
                                     )
            FROM
                #timecardheader tc
            WHERE
                (
                    ISNULL(contract_id, 0) = 0
                    OR ISNULL(scheduleOccupationId, 0) = 0
                );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project details')
            FROM
                #timecardheader tc
            WHERE
                isValidationFailed = 0
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Cl_Project proj WITH (NOLOCK)
                    WHERE
                        proj.Project_Id = tc.projectId
                        AND ISNULL(tc.projectId, 0) != 0
                        AND proj.Is_Deleted = 0
                );

            ------------Project location validation----------  
            IF EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecardheader
                    WHERE
                        ISNULL(projectLocationID, 0) != 0
                        AND isValidationFailed != 1
                )
                BEGIN
                    DROP TABLE IF EXISTS #projectLocationvalidation;
                    CREATE TABLE #projectLocationvalidation
                        (
                            id                INT IDENTITY(1, 1),
                            projectLocationID INT
                        );
                    INSERT INTO #projectLocationvalidation
                        (
                            projectLocationID
                        )
                                SELECT DISTINCT
                                       timecardDetailsprojectLocationId
                                FROM
                                       #timecardday
                                WHERE
                                       ISNULL(timecardDetailsprojectLocationId, 0) != 0
                                UNION
                                SELECT DISTINCT
                                       projectLocationID
                                FROM
                                       #timecardheader
                                WHERE
                                       ISNULL(projectLocationID, 0) != 0;
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.headersourceTable = 'Timecard Header',
                            timecardMsgs = CONCAT(timecardMsgs, ' | ', COALESCE(msg, 'Invalid project Location details'))
                    FROM
                            #timecardheader tc
                        LEFT JOIN
                            (
                                SELECT
                                        cl.projectLocationID,
                                        CASE
                                            WHEN val.Project_Location_Id IS NULL
                                                THEN
                                                'Invalid project Location details'
                                            WHEN su.Is_Hide_On_External = 1
                                                THEN
                                                'project Location Hided on external portal'
                                            WHEN val.Country != 'US'
                                                THEN
                                                'NRA Employees with Foreign Location is not allowed'
                                        END AS msg
                                FROM
                                        #projectLocationvalidation  cl
                                    LEFT JOIN
                                        CapsPay.Cl_Project_Location val WITH (NOLOCK)
                                            ON val.Project_Location_Id = cl.projectLocationID
                                    LEFT JOIN
                                        CapsPay.Su_Location         su
                                            ON su.Location_Id = val.Location_Id
                                WHERE
                                        val.Is_Deleted = 0
                            )               AS messages
                                ON tc.projectLocationID = messages.projectLocationID
                    WHERE
                            isValidationFailed != 1
                            AND messages.msg IS NOT NULL;
                    UPDATE
                        tc
                    SET
                        isValidationFailed = 1,
                        tc.headersourceTable = 'Timecard Header',
                        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
                    FROM
                        #timecardheader tc
                    WHERE
                        timecardMsgs NOT LIKE '%Invalid project Location details%'
                        AND NOT EXISTS
                        (
                            SELECT
                                    1
                            FROM
                                    #timecardheader             tc
                                JOIN
                                    CapsPay.Cl_Project_Location projloc WITH (NOLOCK)
                                        ON tc.projectId = projloc.Project_Id
                                           AND projloc.Project_Location_Id = tc.projectLocationID
                            WHERE
                                    projloc.Is_Deleted = 0
                        );
                END;
            ELSE
                BEGIN
                    UPDATE
                        tc
                    SET
                        isValidationFailed = 1,
                        tc.headersourceTable = 'Timecard Header',
                        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
                    FROM
                        #timecardheader tc
                    WHERE
                        timecardMsgs NOT LIKE '%Invalid project Location details%'
                        AND ISNULL(tc.projectLocationID, 0) = 0;
                END;

            -------------occupation and job title validation-------------------------------  
            IF EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecardheader
                    WHERE
                        isValidationFailed != 1
                        AND
                            (
                                ISNULL(jobTitle, '') != ''
                                OR ISNULL(occupationCode, '') != ''
                                OR ISNULL(projectLocationID, 0) != 0
                            )
                )
                BEGIN
                    UPDATE
                            tc
                    SET
                            tc.clientId = cli.Client_Id
                    FROM
                            #timecardheader    tc
                        JOIN
                            CapsPay.Cl_Project proj WITH (NOLOCK)
                                ON tc.projectId = proj.Project_Id
                        INNER JOIN
                            CapsPay.Cl_Client  cli WITH (NOLOCK)
                                ON cli.Client_Id = proj.Client_Id
                                   AND cli.Is_Deleted = 0
                    WHERE
                            proj.Is_Deleted = 0
                            AND tc.clientId IS NULL;

                    /*   IF OBJECT_ID('tempdb..#unionvalidation') IS NOT NULL
                           DROP TABLE #unionvalidation;
       
                       SELECT  DISTINCT
                               schedocc.Description            AS jobtitle,
                               t2.Union_Id                     AS unionId,
                               schedocc.Schedule_Occupation_Id AS scheduleOccupationId,
                               tc.startOfWeek
                       INTO    #unionvalidation
                       FROM
                               #timecardheader                   tc
                           INNER JOIN
                               CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                                   ON tc.locationId = contworkloc.Location_Id
                                      AND contworkloc.Is_Deleted = 0
                           INNER JOIN
                               CapsPay.Hg_Union_Contract         t1 WITH (NOLOCK)
                                   ON contworkloc.Contract_Id = t1.Contract_Id
                                      AND t1.Is_Deleted = 0
                           INNER JOIN
                               CapsPay.Ax_Union_Local            t2 WITH (NOLOCK)
                                   ON t1.Union_Local_Id = t2.Union_Local_Id
                                      AND t2.Is_Deleted = 0
                           INNER JOIN
                               CapsPay.Hg_Contract               co WITH (NOLOCK)
                                   ON co.Contract_Id = t1.Contract_Id
                                      AND co.Is_Deleted = 0
                           INNER JOIN
                               CapsPay.Hg_Schedule               s WITH (NOLOCK)
                                   ON s.Union_Contract_Id = t1.Union_Contract_Id
                                      AND s.Is_Deleted = 0
                           JOIN
                               CapsPay.Hg_Schedule_Occupation    schedocc WITH (NOLOCK)
                                   ON schedocc.Schedule_Id = s.Schedule_Id
                                      AND schedocc.Is_Deleted = 0
                                      AND schedocc.Is_Active = 1
                                      AND
                                          (
                                              tc.occupationCode = schedocc.Occ_Code
                                              OR tc.jobTitle = schedocc.Description
                                          )
                           LEFT OUTER JOIN
                               CapsPay.Cl_Client_Contract        cc WITH (NOLOCK)
                                   ON cc.Contract_Id = t1.Contract_Id
                                      AND cc.Is_Deleted = 0
                                      AND cc.Client_Id = tc.clientId
                           LEFT OUTER JOIN
                               CapsPay.Cl_Project_Contract       prc WITH (NOLOCK)
                                   ON prc.Contract_Id = t1.Contract_Id
                                      AND prc.Is_Deleted = 0
                                      AND prc.Project_Id = tc.projectId
                           INNER JOIN
                               CapsPay.Hg_Contract_Type          cont_type WITH (NOLOCK)
                                   ON cont_type.Contract_Type_Id = co.Contract_Type_Id
                       WHERE
                               t1.Is_Deleted = 0
                               AND
                                   (
                                       cc.Contract_Id IS NOT NULL
                                       OR prc.Contract_Id IS NOT NULL
                                   )
                               AND (s.Timecard_Type_Id != 5);*/

                    IF OBJECT_ID('tempdb..#timecardunion') IS NOT NULL
                        DROP TABLE #timecardunion;

                    SELECT
                        tc.jobTitle,
                        tc.unionId
                    INTO
                        #timecardunion
                    FROM
                        #timecardheader tc
                    WHERE
                        ISNULL(tc.jobTitle, '') != ''
                        AND ISNULL(tc.unionId, '') != '';

                    UPDATE
                        tc
                    SET
                        isValidationFailed = 1,
                        tc.headersourceTable = 'Timecard Header',
                        timecardMsgs = CONCAT(
                                                 timecardMsgs, ' | ',
                                                 'No Active Contract Found, check the Work / Hire Location / Union Id / Job combination'
                                             )
                    FROM
                        #timecardheader tc
                    WHERE
                        timecardMsgs NOT LIKE '%Invalid project Location details%'
                        AND NOT EXISTS
                        (
                            SELECT
                                    1
                            FROM
                                    #timecardunion  tc
                                JOIN
                                    #contractDetail union_val
                                        ON union_val.Description = tc.jobTitle
                                           AND union_val.unionId = tc.unionId
                        );

                    IF OBJECT_ID('tempdb..#Hourly_Scale_Rate') IS NOT NULL
                        DROP TABLE #Hourly_Scale_Rate;

                    SELECT  TOP 1
                            tc.unionId,
                            scale_Rate.Hourly_Scale_Rate,
                            tc.startOfWeek
                    INTO
                            #Hourly_Scale_Rate
                    FROM
                            #timecardheader       tc
                        JOIN
                            CapsPay.Hg_Scale_Rate scale_Rate WITH (NOLOCK)
                                ON scale_Rate.Schedule_Occupation_Id = tc.scheduleOccupationId
                    WHERE
                            tc.startOfWeek >= scale_Rate.Effective_Date
                            AND scale_Rate.Is_Deleted = 0
                    ORDER BY
                            scale_Rate.Effective_Date DESC;

                    UPDATE
                        tc
                    SET
                        isValidationFailed = 1,
                        tc.headersourceTable = 'Timecard Header',
                        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid start Week for Scale Rate')
                    FROM
                        #timecardheader tc
                    WHERE
                        ISNULL(startOfWeek, '') != ''
                        AND NOT EXISTS
                        (
                            SELECT
                                    1
                            FROM
                                    #timecard_details     tcu
                                JOIN
                                    CapsPay.Hg_Scale_Rate scale_Rate WITH (NOLOCK)
                                        ON scale_Rate.Schedule_Occupation_Id = tcu.scheduleOccupationId
                            WHERE
                                    scale_Rate.Is_Deleted = 0
                                    AND tcu.startOfWeek >= scale_Rate.Effective_Date
                        );
                END;

            /* -------------occupation and job title validation for day-------------  
     
             DROP TABLE IF EXISTS #unionvalidationday;
             SELECT  DISTINCT
                     schedocc.Description            AS jobtitle,
                     t2.Union_Id                     AS unionId,
                     schedocc.Schedule_Occupation_Id AS scheduleOccupationId,
                     s.Schedule_Id                   AS scheduleId
             INTO    #unionvalidationday
             FROM
                     #timecardday                      tc
                 JOIN
                     CapsPay.Hg_Contract_Work_Location contworkloc
                         ON tc.dayLocationId = contworkloc.Location_Id
                            AND contworkloc.Is_Deleted = 0
                 JOIN
                     CapsPay.Hg_Union_Contract         t1
                         ON contworkloc.Contract_Id = t1.Contract_Id
                            AND t1.Is_Deleted = 0
                 JOIN
                     CapsPay.Ax_Union_Local            t2
                         ON t1.Union_Local_Id = t2.Union_Local_Id
                            AND t2.Is_Deleted = 0
                 JOIN
                     CapsPay.Hg_Contract               co
                         ON co.Contract_Id = t1.Contract_Id
                            AND co.Is_Deleted = 0
                 JOIN
                     CapsPay.Hg_Schedule               s
                         ON s.Union_Contract_Id = t1.Union_Contract_Id
                            AND s.Is_Deleted = 0
                 JOIN
                     CapsPay.Hg_Schedule_Occupation    schedocc
                         ON schedocc.Schedule_Id = s.Schedule_Id
                            AND schedocc.Is_Deleted = 0
                            AND schedocc.Is_Active = 1
                            AND
                                (
                                    tc.dayOccupationCode = schedocc.Occ_Code
                                    OR tc.dayJobTitle = schedocc.Description
                                )
                 LEFT JOIN
                     CapsPay.Cl_Client_Contract        cc
                         ON cc.Contract_Id = t1.Contract_Id
                            AND cc.Is_Deleted = 0
                 LEFT JOIN
                     CapsPay.Cl_Project_Contract       prc
                         ON prc.Contract_Id = t1.Contract_Id
                            AND prc.Is_Deleted = 0
                            AND prc.Project_Id = tc.projectId
                 JOIN
                     CapsPay.Hg_Contract_Type          cont_type
                         ON cont_type.Contract_Type_Id = co.Contract_Type_Id
             WHERE
                     t1.Is_Deleted = 0
                     AND
                         (
                             cc.Contract_Id IS NOT NULL
                             OR prc.Contract_Id IS NOT NULL
                         )
                     AND (s.Timecard_Type_Id != 5);*/

            -- Check for invalid job titles or union IDs and update accordingly
            IF EXISTS
                (
                    SELECT
                        dayOccupationCode
                    FROM
                        #timecardday
                    WHERE
                        ISNULL(dayOccupationCode, '') != ''
                    UNION ALL
                    SELECT
                        dayJobTitle
                    FROM
                        #timecardday
                    WHERE
                        ISNULL(dayJobTitle, '') != ''
                )
                BEGIN
                    -- Create #timecardunionday table for invalid job titles and union IDs
                    DROP TABLE IF EXISTS #timecardunionday;
                    SELECT
                        tc.dayJobTitle,
                        tc.unionId
                    INTO
                        #timecardunionday
                    FROM
                        #timecardday tc
                    WHERE
                        ISNULL(tc.dayJobTitle, '') != ''
                        AND ISNULL(tc.unionId, '') != '';

                    -- Update #timecardday records with validation failure message
                    UPDATE
                        tc
                    SET
                        isValidationFailed = 1,
                        daysourceTable = 'Timecard day',
                        timecardDayMsgs = CONCAT(
                                                    timecardDayMsgs, ' | ',
                                                    'No Active Contract Found, check the Work / Hire Location / Union Id / Job combination'
                                                )
                    FROM
                        #timecardday tc
                    WHERE
                        timecardDayMsgs NOT LIKE '%Invalid project Location details%'
                        AND NOT EXISTS
                        (
                            SELECT
                                    1
                            FROM
                                    #timecardunionday   tcu
                                JOIN
                                    #dayContractDetails union_val
                                        ON union_val.Description = tcu.dayJobTitle
                                           AND union_val.unionId = tcu.unionId
                        );


						DROP TABLE IF EXISTS #tmp_contract_errors;
					SELECT headerContract.id,
							CONCAT(
									  'EFFECTIVE SCALE RATE NOT FOUND FOR CONTRACT - ', cont.Contract_Name, ', UNION - ',
									  headerContract.unionId, ', CONTRACT TYPE - ' + conttype.Contract_Type, ', OCC - ', schedocc.Occ_Code
								  ) AS contractErrors
								  INTO #tmp_contract_errors
					FROM
							#contractDetail                headerContract
						JOIN
							#dayContractDetails            dayContract
								ON headerContract.id = dayContract.id
						JOIN
							CapsPay.Hg_Contract            cont
								ON headerContract.contractId = cont.Contract_Id
								   AND cont.Is_Deleted = 0
								   AND cont.Is_Active = 1
						JOIN
							CapsPay.Hg_Contract_Type       conttype
								ON conttype.Contract_Type_Id = cont.Contract_Type_Id
								   AND conttype.Is_Deleted = 0
						JOIN
							CapsPay.Hg_Schedule_Occupation schedocc
								ON schedocc.Schedule_Occupation_Id = dayContract.scheduleOccupationId
								   AND schedocc.Is_Deleted = 0
					WHERE
							dayContract.contractId != headerContract.contractId;

                    -- Update #timecardday records with validation failure message
                    UPDATE
                        tc
                    SET
                        isValidationFailed = 1,
                        daysourceTable = 'Timecard day',
                        timecardDayMsgs = cont_error.contractErrors
                    FROM
                        #timecardday tc
						JOIN #tmp_contract_errors cont_error ON cont_error.id = tc.id
                END;




            -----------updating timecard header--------------------------------------------------------------------------------------------------------  

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Batch')
            FROM
                #timecardheader tc
            WHERE
                NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Pa_Batch
                    WHERE
                        Batch_Status IN (
                                            'Open', 'Unclaimed'
                                        )
                        AND Batch_Id = ISNULL(batchId, @P_Batch_Id)
                        AND Is_Deleted = 0
                        AND ISNULL(Batch_Type, '') = 'Crew'
                );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Provided batch is not in same project')
            FROM
                #timecardheader tc
            WHERE
                NOT EXISTS
                (
                    SELECT
                            1
                    FROM
                            #timecard_details tc
                        JOIN
                            CapsPay.Pa_Batch  pb
                                ON pb.Batch_Id = tc.batchId
                                   AND pb.Project_Id = tc.projectId
                    WHERE
                            pb.Is_Deleted = 0
                );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Hire Location')
            FROM
                #timecardheader tc
            WHERE
                tc.hireLocationId <= 0;

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Batch id')
            FROM
                #timecardheader tc
            WHERE
                ISNULL(tc.batchId, 0) <= 0;


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid start Week')
            FROM
                #timecardheader tc
            WHERE
                ISNULL(tc.startOfWeek, '') = '';

            DROP TABLE IF EXISTS #TimeCardSow;
            CREATE TABLE #TimeCardSow
                (
                    Time_Card_Sow VARCHAR(10) NULL,
                    clientId      INT
                );
            INSERT INTO #TimeCardSow
                (
                    Time_Card_Sow,
                    clientId
                )
                        SELECT  DISTINCT
                                CASE
                                    WHEN cl.Time_Card_Sow = 'SUNONLY'
                                        THEN
                                        'Sunday'
                                    WHEN cl.Time_Card_Sow = 'MONONLY'
                                        THEN
                                        'Monday'
                                END AS Time_Card_Sow,
                                cl.Client_Id
                        FROM
                                CapsPay.Cl_Client cl
                            JOIN
                                #timecardheader   tc
                                    ON cl.Client_Id = tc.clientId
                        WHERE
                                cl.Is_Deleted = 0
                                AND cl.Time_Card_Sow IN (
                                                            'SUNONLY', 'MONONLY'
                                                        );

            IF EXISTS
                (
                    SELECT
                        1
                    FROM
                        #TimeCardSow
                )
                BEGIN
                    UPDATE
                        tc
                    SET
                        isValidationFailed = 1,
                        tc.headersourceTable = 'Timecard Header',
                        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Start of week entered does not fall in client SOW')
                    FROM
                        #timecardheader tc
                    WHERE
                        ISNULL(tc.startOfWeek, '') != ''
                        AND NOT EXISTS
                        (
                            SELECT
                                    1
                            FROM
                                    #timecardheader tc
                                JOIN
                                    #TimeCardSow    sow
                                        ON sow.clientId = tc.clientId
                                           AND sow.Time_Card_Sow = DATENAME(dw, tc.startOfWeek)
                        );
                END;


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Start of week is greater than grid date')
            FROM
                #timecardheader tc
            WHERE
                tc.startOfWeek >
                (
                    SELECT
                        MIN(td.timecardDetailsGridDate)
                    FROM
                        #timecardday td
                    WHERE
                        td.eorEmployeeId = tc.eorEmployeeId
                );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid timecard Tracking key details')
            FROM
                #timecardheader tc
            WHERE
                ISNULL(tc.timecardTrackingId, '') = '';
            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Rate Unit details')
            FROM
                #timecardheader tc
            WHERE
                (
                    ISNULL(tc.rateUnit, '') = ''
                    OR tc.rateUnit NOT IN (
                                              'H', 'D', 'W', 'BW', 'SM', 'M', 'Q', 'SA', 'A'
                                          )
                );


            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.headersourceTable = 'Timecard Header',
                    timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid employee Id')
            FROM
                    #timecardheader         tc
                LEFT JOIN
                    CapsPay.Eo_Eor_Employee eor
                        ON tc.eorEmployeeId = eor.Eor_Employee_Id
                           AND eor.Is_Deleted = 0
            WHERE
                    ISNULL(tc.eorEmployeeId, 0) = 0
                    OR eor.Eor_Employee_Id IS NULL;


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid occupation details')
            FROM
                #timecardheader tc
            WHERE
                ISNULL(tc.occupationCode, '') = ''
                AND ISNULL(tc.jobTitle, '') = '';


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Invalid negotiation Rate')
            FROM
                #timecardheader tc
            WHERE
                (
                    ISNULL(tc.negotiationRate, 0) <= 0
                    OR LEN(tc.negotiationRate) > 14
                    OR tc.negotiationRate > 999999999
                );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Invalid guarantee Hours')
            FROM
                #timecardheader tc
            WHERE
                (
                    LEN(tc.guaranteeHours) > 7
                    OR ISNULL(tc.guaranteeHours, 0) >= 100
                );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                tc.timecardMsgs = CONCAT(
                                            tc.timecardMsgs, ' | ',
                                            'Guaranteed Hours less than 24 are invalid for a week rate unit'
                                        )
            FROM
                #timecardheader tc
            WHERE
                (
                    tc.rateUnit = 'W'
                    AND ISNULL(tc.guaranteeHours, 0) < 24
                );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                tc.timecardMsgs = CONCAT(
                                            tc.timecardMsgs, ' | ',
                                            'Guaranteed Hours of 24 or less must be specified for a Day Rate Unit'
                                        )
            FROM
                #timecardheader tc
            WHERE
                (
                    tc.rateUnit = 'D'
                    AND
                        (
                            ISNULL(tc.guaranteeHours, 0) <= 0
                            OR ISNULL(tc.guaranteeHours, 0) > 24
                        )
                );



            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Guaranteed Days must be entered for a Week Rate Unit')
            FROM
                #timecardheader tc
            WHERE
                (
                    tc.rateUnit = 'W'
                    AND ISNULL(tc.guaranteeDays, 0) < 1
                );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                tc.timecardMsgs = CONCAT(
                                            tc.timecardMsgs, ' | ',
                                            'Guaranteed Days cannot be more than 7 for a Week Rate Unit'
                                        )
            FROM
                #timecardheader tc
            WHERE
                (
                    tc.rateUnit = 'W'
                    AND ISNULL(tc.guaranteeDays, 0) > 7
                );



            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                tc.timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Union details')
            FROM
                #timecardheader tc
            WHERE
                ISNULL(tc.unionLocalId, 0) = 0
                AND ISNULL(unionId, '') = '';

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.headersourceTable = 'Timecard Header',
                tc.timecardMsgs = CONCAT(
                                            timecardMsgs, ' | ',
                                            'You can only specify ''Pay Premium OT'' when Guaranteed Hours are 10 or 12. Either uncheck ''Pay Premium OT'' or change the ''Guar Hours'''
                                        )
            FROM
                #timecardheader tc
            WHERE
                tc.isPayPremiumOt = 1
                AND tc.rateUnit != 'W'
                AND ISNULL(@contract_type_id, 0) = 2
                AND
                    (
                        tc.guaranteeHours != 10
                        AND tc.guaranteeHours != 12
                    );

            ------------------------ updating timecard day  -------------------------------------------------------------------------------------------------------  

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid DayTracking details')
            FROM
                #timecardday tc
            WHERE
                ISNULL(tc.timecardDayTrackingId, '') = '';


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Grid Date')
            FROM
                #timecardday tc
            WHERE
                ISNULL(tc.timecardDetailsGridDate, '') = '';

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid IN/OUT TIMES')
            FROM
                #timecardday tc
            WHERE
                ISNULL(tc.timeIn, 0) != 0
                AND (tc.timeOut < tc.timeIn);

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid TIMEIN')
            FROM
                #timecardday tc
            WHERE
                ISNULL(tc.timeIn, 0) != 0
                AND tc.timeIn > 24;


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid TIMEOUT')
            FROM
                #timecardday tc
            WHERE
                ISNULL(tc.timeOut, 0) != 0
                AND tc.timeOut > 99;

            --------------------------------MEAL VALIDATION-----------------------------------------  



            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Meal 1 Out/In times')
            FROM
                #timecardday tc
            WHERE
                timecardDayMsgs NOT LIKE '%MEAL1OUT/MEAL1IN%'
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


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL1OUT/MEAL1IN TIMES ')
            FROM
                #timecardday tc
            WHERE
                timecardDayMsgs NOT LIKE '%MEAL1OUT/MEAL1IN%'
                AND ISNULL(tc.meal1TimeIn, 0) != 0
                AND ISNULL(tc.meal1TimeOut, 0) != 0
                AND
                    (
                        tc.meal1TimeIn > 99
                        OR tc.meal1TimeOut > 99
                    );


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid OUT TIME ')
            FROM
                #timecardday tc
            WHERE
                (
                    meal2TimeOut > 0
                    AND ISNULL(timeOut, 0) = 0
                )
                OR meal1TimeOut > timeOut
                OR meal2TimeIn > timeOut
                OR meal1TimeIn > timeOut;



            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal 1 must be entered for Walking Meals')
            FROM
                #timecardday tc
            WHERE
                isWalkingMeal1 = 1
                AND (ISNULL(meal1TimeIn, 0) = 0);

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal 2 must not be entered for Walking Meals')
            FROM
                #timecardday tc
            WHERE
                isWalkingMeal1 = 1
                AND ISNULL(meal2TimeIn, 0) > 0;

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal timings are greater then out Times')
            FROM
                #timecardday tc
            WHERE
                (
                    (meal1TimeIn > timeOut)
                    OR (meal2TimeIn > timeOut)
                )
                AND ISNULL(meal1TimeIn, 0) != 0
                AND ISNULL(meal2TimeIn, 0) != 0
                AND ISNULL(timeOut, 0) != 0;



            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Meal 2 Out/In times')
            FROM
                #timecardday tc
            WHERE
                (
                    ISNULL(meal2TimeOut, 0) > 0
                    AND ISNULL(meal2TimeIn, 0) = 0
                )
                OR
                    (
                        ISNULL(meal2TimeOut, 0) = 0
                        AND ISNULL(meal2TimeIn, 0) > 0
                    )
                OR (meal2TimeOut > meal2TimeIn)
                OR
                    (
                        meal2TimeOut < timeIn
                        AND ISNULL(meal2TimeOut, 0) != 0
                    );


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meals are out of order on day')
            FROM
                #timecardday tc
            WHERE
                (
                    timeIn > meal1TimeOut
                    AND meal1TimeOut > 0
                )
                OR
                    (
                        meal1TimeOut > meal2TimeOut
                        AND meal2TimeOut > 0
                    );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(
                                            timecardDayMsgs, ' | ',
                                            'You must not enter times when a Half Day is specified'
                                        )
            FROM
                #timecardday tc
            WHERE
                isHalfDay = 1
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

            DROP TABLE IF EXISTS #checkworkStatus;
            CREATE TABLE #checkworkStatus
                (
                    WorkStatus VARCHAR(20) NULL,
                    Statuscode VARCHAR(20) NULL,
                    rowNumber  INT
                );
            --IF EXISTS
            --    (
            --        SELECT
            --            1
            --        FROM
            --            #timecardday
            --        WHERE
            --            ISNULL(workStatus, '') != ''
            --    )
            --    BEGIN


            DECLARE @Union_Local_Id INT =
                        (
                            SELECT DISTINCT
                                   unionLocalId
                            FROM
                                   #timecardday
                        );


            WITH [workStatusData]
            AS (   SELECT  DISTINCT
                           su.Work_Status_Desc AS WorkStatus,
                           su.Work_Status      AS Statuscode,
                           ROW_NUMBER() OVER (PARTITION BY
                                                  su.Work_Status_Desc
                                              ORDER BY
                                                  su.Union_Local_Id DESC
                                             ) AS rowNumber
                   FROM
                           CapsPay.Su_Work_Status   su
                       LEFT JOIN
                           CapsPay.Hg_Contract_Type ct
                               ON su.Contract_Type_Id = ct.Contract_Type_Id
                                  AND ct.Is_Deleted = 0
                       LEFT OUTER JOIN
                           CapsPay.Ax_Union_Local   ul
                               ON su.Union_Local_Id = ul.Union_Local_Id
                                  AND ul.Is_Deleted = 0
                   WHERE
                           su.Is_Deleted = 0
                           AND ct.Contract_Type_Id = @contract_type_id
                           AND
                               (
                                   COALESCE(ul.Union_Local_Id, 0) = @Union_Local_Id
                                   OR
                                       (
                                           COALESCE(ul.Union_Local_Id, 0) != @Union_Local_Id
                                           AND COALESCE(ul.Union_Local_Id, 0) = 0
                                       )
                               )
                           AND su.Is_Hide_From_External_Users = 0)
            INSERT INTO #checkworkStatus
                        SELECT
                            *
                        FROM
                            [workStatusData]
                        WHERE
                            rowNumber = 1;


            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(
                                            timecardDayMsgs, ' | ',
                                            'Half day permitted on travel, Idle and Cancelled days only'
                                        )
            FROM
                #timecardday tc
            WHERE
                isHalfDay = 1
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #checkworkStatus ws
                    WHERE
                        ws.WorkStatus = tc.workStatus
                        AND ws.Statuscode IN (
                                                 'IDLE', 'TRVD', 'CANC'
                                             )
                );

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'You can only enter Set to Hotel Time on worked days')
            FROM
                    #timecardday     tc
                JOIN
                    #checkworkStatus ws
                        ON ws.WorkStatus = tc.workStatus
            WHERE
                    (
                        ISNULL(unPaidTravelHoursFrom, 0) != 0
                        OR ISNULL(unPaidTravelHoursTo, 0) != 0
                    )
                    AND ISNULL(tc.timeIn, 0) = 0
                    AND ISNULL(tc.timeOut, 0) = 0
                    AND ISNULL(tc.meal1TimeIn, 0) = 0
                    AND ISNULL(tc.meal1TimeOut, 0) = 0
                    AND ISNULL(tc.meal2TimeIn, 0) = 0
                    AND ISNULL(tc.meal2TimeOut, 0) = 0
                    AND ISNULL(tc.travelHours, 0) = 0
                    AND ws.Statuscode != 'WORK';

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                timecardDayMsgs, ' | ',
                                                'Guaranteed Hours of 24 or less must be specified for a Half Day Work'
                                            )
            FROM
                    #timecardday     tc
                JOIN
                    #timecardheader  th
                        ON th.eorEmployeeId = tc.eorEmployeeId
                JOIN
                    #checkworkStatus ws
                        ON ws.WorkStatus = tc.workStatus
            WHERE
                    isHalfDay = 1
                    AND
                        (
                            guaranteeHours = 0
                            OR guaranteeHours > 24
                        )
                    AND ws.Statuscode != 'WORK';

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Please enter In/Out times for non exempt employees')
            FROM
                    #timecardday        tc
                JOIN
                    #checkworkStatus    ws
                        ON ws.WorkStatus = tc.workStatus
                JOIN
                    #dayContractDetails union_val
                        ON union_val.unionId = tc.unionId
                JOIN
                    CapsPay.Hg_Schedule sch_occ
                        ON union_val.scheduleId = sch_occ.Schedule_Id
                           AND sch_occ.Is_Deleted = 0
            WHERE
                    ws.Statuscode = 'WORK'
                    AND ISNULL(sch_occ.Is_On_Call_Ind, 0) != 1
                    AND ISNULL(sch_occ.Is_Exempt_Ind, 0) != 1
                    AND
                        (
                            ISNULL(tc.timeIn, 0) = 0
                            OR ISNULL(tc.timeOut, 0) = 0
                        )
                    AND ws.Statuscode != 'CANC'
                    AND ws.Statuscode != 'HOL'
                    AND ws.Statuscode != 'HOLNOPAY'
                    AND ws.Statuscode != 'TRVD';



            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid workstatus')
            FROM
                #timecardday tc
            WHERE
                NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #checkworkStatus ws
                    WHERE
                        ws.WorkStatus = tc.workStatus
                );

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                timecardDayMsgs, ' | ', 'You can only use work status', ' ', tc.workStatus,
                                                ' ', 'on Holidays'
                                            )
            FROM
                    #timecardday     tc
                JOIN
                    #checkworkStatus ws
                        ON ws.WorkStatus = tc.workStatus
            WHERE
                    timecardDayMsgs NOT LIKE '%Invalid workstatus%'
                    AND ws.Statuscode IN (
                                             'HOLPAY', 'HOLNOPAY', 'HOL'
                                         )
                    AND ISNULL(tc.isHoliday, 0) = 0
                    AND NOT EXISTS
                (
                    SELECT  DISTINCT
                            hd.Holiday_Date
                    FROM
                            CapsPay.Ax_Union_Holiday uh
                        INNER JOIN
                            CapsPay.Ax_Union_Local   ul
                                ON uh.Union_Local_Id = ul.Union_Local_Id
                                   AND ul.Is_Deleted = 0
                        INNER JOIN
                            #timecardday             td
                                ON (
                                       td.unionId = ul.Union_Id
                                       OR td.unionLocalId = ul.Union_Local_Id
                                   )
                        INNER JOIN
                            CapsPay.Su_Holiday_Date  hd
                                ON hd.Holiday_Def_Id = uh.Holiday_Def_Id
                                   AND hd.Is_Deleted = 0
                                   AND hd.Holiday_Date = td.timecardDetailsGridDate
                    WHERE
                            uh.Is_Deleted = 0
                );

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'YOU MUST NOT ENTER ANY TIMES ON TRAVEL DAYS')
            FROM
                    #timecardday     tc
                JOIN
                    #checkworkStatus ws
                        ON ws.WorkStatus = tc.workStatus
            WHERE
                    ws.Statuscode = 'TRVD'
                    AND
                        (
                            ISNULL(tc.timeIn, 0) != 0
                            OR ISNULL(tc.timeOut, 0) != 0
                            OR ISNULL(tc.meal1TimeIn, 0) != 0
                            OR ISNULL(tc.meal1TimeOut, 0) != 0
                        );
            --END;
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                timecardDayMsgs, ' | ', 'You must not enter any times on ', ' ',
                                                tc.workStatus, ' ', 'days '
                                            )
            FROM
                    #timecardday     tc
                JOIN
                    #checkworkStatus ws
                        ON ws.WorkStatus = tc.workStatus
            WHERE
                    ws.Statuscode = 'CANC'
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

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                timecardDayMsgs, ' | ', 'You must not enter Meals, etc.', ' ',
                                                tc.workStatus, ' ', 'days '
                                            )
            FROM
                    #timecardday     tc
                JOIN
                    #checkworkStatus ws
                        ON ws.WorkStatus = tc.workStatus
            WHERE
                    tc.workStatus != '7TH AFTER IDLE'
                    AND ws.Statuscode IN (
                                             'HOLPAY', 'HOLNOPAY', 'HOL', 'IDLE'
                                         )
                    AND
                        (
                            ISNULL(tc.meal1TimeIn, 0) != 0
                            OR ISNULL(tc.meal1TimeOut, 0) != 0
                            OR ISNULL(tc.meal2TimeIn, 0) != 0
                            OR ISNULL(tc.meal2TimeOut, 0) != 0
                            OR ISNULL(tc.travelHours, 0) != 0
                        );

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(
                                            timecardDayMsgs, ' | ',
                                            'WORK ZONE MUST EQUAL DISTANT TO USE UNPAID TRAVEL FIELDS'
                                        )
            FROM
                #timecardday tc
            WHERE
                (
                    ISNULL(unPaidTravelHoursFrom, 0) != 0
                    OR ISNULL(unPaidTravelHoursTo, 0) != 0
                )
                AND workZone != 'DISTANT';

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                timecardDayMsgs, ' | ',
                                                'Distant Rate required, update Project Employee and refresh'
                                            )
            FROM
                    #timecardday    tc
                JOIN
                    #timecardheader th
                        ON th.eorEmployeeId = tc.eorEmployeeId
            WHERE
                    ISNULL(tc.workStatus, '') != ''
                    AND th.rateUnit != 'W'
                    AND tc.workZone = 'DISTANT'
                    AND th.negotiationRate = 0
                    AND ISNULL(@contract_type_id, 0) != 2;

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                timecardDayMsgs, ' | ',
                                                'Distant Hours required, update Project Employee and refresh'
                                            )
            FROM
                    #timecardday    tc
                JOIN
                    #timecardheader th
                        ON th.eorEmployeeId = tc.eorEmployeeId
            WHERE
                    ISNULL(th.guaranteeHours, 0) = 0
                    AND ISNULL(tc.workStatus, '') != ''
                    AND th.rateUnit != 'W'
                    AND th.rateUnit = 'D'
                    AND tc.workZone = 'DISTANT'
                    AND ISNULL(@contract_type_id, 0) != 2;

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                timecardDayMsgs, ' | ',
                                                'Distant days required, update Project Employee and refresh'
                                            )
            FROM
                    #timecardday          tc
                JOIN
                    #timecardheader       th
                        ON th.eorEmployeeId = tc.eorEmployeeId
                JOIN
                    #dayContractDetails   u
                        ON u.unionId = th.unionId
                JOIN
                    CapsPay.Em_Occupation o
                        ON o.Schedule_Occupation_Id = u.scheduleOccupationId
            WHERE
                    ISNULL(th.guaranteeDays, 0) = 0
                    AND ISNULL(tc.workStatus, '') != ''
                    AND th.rateUnit = 'W'
                    AND tc.workZone = 'DISTANT'
                    AND ISNULL(@contract_type_id, 0) != 2;



            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(
                                            timecardDayMsgs, ' | ',
                                            'You cannot enter Drive Time on the same work date as Unpaid Travel. Please remove one '
                                        )
            FROM
                #timecardday tc
            WHERE
                (
                    ISNULL(unPaidTravelHoursFrom, 0) != 0
                    OR ISNULL(unPaidTravelHoursTo, 0) != 0
                )
                AND ISNULL(travelHours, 0) != 0;

            UPDATE
                td
            SET
                td.isValidationFailed = 1,
                td.daysourceTable = 'Timecard Day',
                td.timecardDayMsgs = CONCAT(
                                               td.timecardDayMsgs, ' | ',
                                               'You must enter a Crew Call Time  if there is a NDB'
                                           )
            FROM
                #timecardday td
            WHERE
                ISNULL(td.isNdb, 0) = 1
                AND
                    (
                        ISNULL(td.NDBTimeIn, 0.00) = 0.00
                        OR ISNULL(td.NDBTimeOut, 0.00) = 0.00
                    );


            UPDATE
                    td
            SET
                    td.isValidationFailed = 1,
                    td.daysourceTable = 'Timecard Day',
                    td.timecardDayMsgs = CONCAT(td.timecardDayMsgs, ' | ', 'NDB not allowed for this Contract'),
                    td.isNdb = 0,
                    td.NDBTimeIn = 0,
                    td.NDBTimeOut = 0
            FROM
                    #timecardday    td
                JOIN
                    #contractDetail cd
                        ON td.contract_id = cd.contractId
            WHERE
                    ISNULL(td.timeIn, 0.00) != 0.00
                    AND
                        (
                            td.workStatus IS NOT NULL
                            OR td.workStatus != ''
                        )
                    AND ISNULL(cd.isNdbAllowed, 0) = 0
                    AND
                        (
                            ISNULL(td.isNdb, 0) = 1
                            OR
                                (
                                    ISNULL(td.NDBTimeIn, 0.00) != 0.00
                                    OR ISNULL(td.NDBTimeOut, 0.00) != 0.00
                                )
                        );

            ------------------------------------------ Tracking key validation----------------------  

            DROP TABLE IF EXISTS #tracking_keys;
            CREATE TABLE #tracking_keys
                (
                    tk1value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk2value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk3value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk4value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk5value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk6value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk7value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk8value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk9value  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk10value BIT        NOT NULL
                        DEFAULT ((0)),
                    tk1Name   VARCHAR(15),
                    tk2Name   VARCHAR(15),
                    tk3Name   VARCHAR(15),
                    tk4Name   VARCHAR(15),
                    tk5Name   VARCHAR(15),
                    tk6Name   VARCHAR(15),
                    tk7Name   VARCHAR(15),
                    tk8Name   VARCHAR(15),
                    tk9Name   VARCHAR(15),
                    tk10Name  VARCHAR(15),
                    projectId INT,
                    tk1allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk2allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk3allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk4allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk5allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk6allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk7allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk8allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk9allow  BIT        NOT NULL
                        DEFAULT ((0)),
                    tk10allow BIT        NOT NULL
                        DEFAULT ((0))
                );

            INSERT INTO #tracking_keys
                (
                    tk1value,
                    tk2value,
                    tk3value,
                    tk4value,
                    tk5value,
                    tk6value,
                    tk7value,
                    tk8value,
                    tk9value,
                    tk10value,
                    tk1Name,
                    tk2Name,
                    tk3Name,
                    tk4Name,
                    tk5Name,
                    tk6Name,
                    tk7Name,
                    tk8Name,
                    tk9Name,
                    tk10Name,
                    projectId,
                    tk1allow,
                    tk2allow,
                    tk3allow,
                    tk4allow,
                    tk5allow,
                    tk6allow,
                    tk7allow,
                    tk8allow,
                    tk9allow,
                    tk10allow
                )
                        SELECT  DISTINCT
                                tks.Is_Tk1_Req  AS tk1value,
                                tks.Is_Tk2_Req  AS tk2value,
                                tks.Is_Tk3_Req  AS tk3value,
                                tks.Is_Tk4_Req  AS tk4value,
                                tks.Is_Tk5_Req  AS tk5value,
                                tks.Is_Tk6_Req  AS tk6value,
                                tks.Is_Tk7_Req  AS tk7value,
                                tks.Is_Tk8_Req  AS tk8value,
                                tks.Is_Tk9_Req  AS tk9value,
                                tks.Is_Tk10_Req AS tk10value,
                                tks.Tk1_Name,
                                tks.Tk2_Name,
                                tks.Tk3_Name,
                                tks.Tk4_Name,
                                tks.Tk5_Name,
                                tks.Tk6_Name,
                                tks.Tk7_Name,
                                tks.Tk8_Name,
                                tks.Tk9_Name,
                                tks.Tk10_Name,
                                proj.Project_Id,
                                tks.Is_Tk1_Allow,
                                tks.Is_Tk2_Allow,
                                tks.Is_Tk3_Allow,
                                tks.Is_Tk4_Allow,
                                tks.Is_Tk5_Allow,
                                tks.Is_Tk6_Allow,
                                tks.Is_Tk7_Allow,
                                tks.Is_Tk8_Allow,
                                tks.Is_Tk9_Allow,
                                tks.Is_Tk10_Allow
                        FROM
                                #timecardday                tcd
                            JOIN
                                #timecardheader             tch
                                    ON tch.projectId = tcd.projectId
                            INNER JOIN
                                CapsPay.Cl_Project          proj WITH (NOLOCK)
                                    ON proj.Project_Id = tch.projectId
                                       AND proj.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Client           cl WITH (NOLOCK)
                                    ON cl.Client_Id = proj.Client_Id
                                       AND cl.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Su_Tracking_Key_Set tks WITH (NOLOCK)
                                    ON tks.Tracking_Key_Set_Id = COALESCE(
                                                                             proj.Tracking_Key_Set_Id,
                                                                             cl.Tracking_Key_Set_Id
                                                                         )
                                       AND tks.Is_Deleted = 0;

            ------------------------------------------ Tracking key is required----------------------  

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.daysourceTable = 'Timecard Day',
                timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Tracking key maximum length exceeds')
            FROM
                #timecardday tc
            WHERE
                (
                    LEN(tk1value) > 20
                    OR LEN(tk2value) > 20
                    OR LEN(tk3value) > 20
                    OR LEN(tk4value) > 20
                    OR LEN(tk5value) > 20
                    OR LEN(tk6value) > 20
                    OR LEN(tk7value) > 20
                    OR LEN(tk8value) > 20
                    OR LEN(tk9value) > 20
                    OR LEN(tk10value) > 20
                );

            IF OBJECT_ID('tempdb..#checkworkStatus') IS NOT NULL
                BEGIN
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        timecardDayMsgs, ' | ', 'Enter', ' ', tk.tk1Name, ' ',
                                                        'value or remove work status'
                                                    )
                    FROM
                            #timecardday     tc
                        INNER JOIN
                            #tracking_keys   tk
                                ON tc.projectId = tk.projectId
                        JOIN
                            #checkworkStatus ws
                                ON ws.WorkStatus = tc.workStatus
                    WHERE
                            ISNULL(tc.timeOut, 0) = 0
                            AND ws.Statuscode NOT IN (
                                                         'HOL', 'HOLNOPAY', 'HOLPAY'
                                                     )
                            AND tk.tk1allow = 1
                            AND tk.tk1value = 1
                            AND (ISNULL(tc.tk1value, '') = '')
                            AND ws.Statuscode = 'WORK'
                            AND tc.workZone != 'SHOOT';
                END;

            -- For tk2Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk2Name, '') = '', 'Tracking Key', tk.tk2Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk2value, '') != ''
                    AND ISNUMERIC(tc.tk2value) = 0;

            -- For tk3Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk3Name, '') = '', 'Tracking Key', tk.tk3Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk3value, '') != ''
                    AND ISNUMERIC(tc.tk3value) = 0
                    AND CHARINDEX(
                                     IIF(ISNULL(tk.tk3Name, '') = '', 'Tracking Key', tk.tk3Name) + ' must be numeric',
                                     ISNULL(timecardDayMsgs, '')
                                 ) = 0;

            -- For tk4Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk4Name, '') = '', 'Tracking Key', tk.tk4Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk4value, '') != ''
                    AND ISNUMERIC(tc.tk4value) = 0
                    AND CHARINDEX(
                                     IIF(ISNULL(tk.tk4Name, '') = '', 'Tracking Key', tk.tk4Name) + ' must be numeric',
                                     ISNULL(timecardDayMsgs, '')
                                 ) = 0;

            -- For tk5Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk5Name, '') = '', 'Tracking Key', tk.tk5Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk5value, '') != ''
                    AND ISNUMERIC(tc.tk5value) = 0
                    AND CHARINDEX(
                                     IIF(ISNULL(tk.tk5Name, '') = '', 'Tracking Key', tk.tk5Name) + ' must be numeric',
                                     ISNULL(timecardDayMsgs, '')
                                 ) = 0;

            -- For tk6Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk6Name, '') = '', 'Tracking Key', tk.tk6Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk6value, '') != ''
                    AND ISNUMERIC(tc.tk6value) = 0
                    AND CHARINDEX(
                                     IIF(ISNULL(tk.tk6Name, '') = '', 'Tracking Key', tk.tk6Name) + ' must be numeric',
                                     ISNULL(timecardDayMsgs, '')
                                 ) = 0;

            -- For tk7Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk7Name, '') = '', 'Tracking Key', tk.tk7Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk7value, '') != ''
                    AND ISNUMERIC(tc.tk7value) = 0
                    AND CHARINDEX(
                                     IIF(ISNULL(tk.tk7Name, '') = '', 'Tracking Key', tk.tk7Name) + ' must be numeric',
                                     ISNULL(timecardDayMsgs, '')
                                 ) = 0;

            -- For tk8Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk8Name, '') = '', 'Tracking Key', tk.tk8Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk8value, '') != ''
                    AND ISNUMERIC(tc.tk8value) = 0
                    AND CHARINDEX(
                                     IIF(ISNULL(tk.tk8Name, '') = '', 'Tracking Key', tk.tk8Name) + ' must be numeric',
                                     ISNULL(timecardDayMsgs, '')
                                 ) = 0;

            -- For tk9Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk9Name, '') = '', 'Tracking Key', tk.tk9Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk9value, '') != ''
                    AND ISNUMERIC(tc.tk9value) = 0
                    AND CHARINDEX(
                                     IIF(ISNULL(tk.tk9Name, '') = '', 'Tracking Key', tk.tk9Name) + ' must be numeric',
                                     ISNULL(timecardDayMsgs, '')
                                 ) = 0;

            -- For tk10Name
            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.daysourceTable = 'Timecard Day',
                    timecardDayMsgs = CONCAT(
                                                IIF(ISNULL(timecardDayMsgs, '') = '', '', CONCAT(timecardDayMsgs, ' | ')),
                                                IIF(ISNULL(tk.tk10Name, '') = '', 'Tracking Key', tk.tk10Name),
                                                ' must be numeric'
                                            )
            FROM
                    #timecardday   tc
                INNER JOIN
                    #tracking_keys tk
                        ON tc.projectId = tk.projectId
            WHERE
                    ISNULL(tc.tk10value, '') != ''
                    AND ISNUMERIC(tc.tk10value) = 0
                    AND CHARINDEX(
                                     IIF(ISNULL(tk.tk10Name, '') = '', 'Tracking Key', tk.tk10Name) + ' must be numeric',
                                     ISNULL(timecardDayMsgs, '')
                                 ) = 0;





            IF NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecardday
                    WHERE
                        timecardDayMsgs LIKE '%must be numeric%'
                )
                BEGIN
                    -- tk1Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk1Name, '') = '', 'Tracking Key', tk.tk1Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk1value, '') = ''
                            AND tk.tk1value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk1Name, '') = '', 'Tracking Key', tk.tk1Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- tk2Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk2Name, '') = '', 'Tracking Key', tk.tk2Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk2value, 0) = 0
                            AND tk.tk2value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk2Name, '') = '', 'Tracking Key', tk.tk2Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- Repeat the same pattern for the other tracking keys

                    -- tk3Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk3Name, '') = '', 'Tracking Key', tk.tk3Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk3value, 0) = 0
                            AND tk.tk3value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk3Name, '') = '', 'Tracking Key', tk.tk3Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- tk4Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk4Name, '') = '', 'Tracking Key', tk.tk4Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk4value, 0) = 0
                            AND tk.tk4value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk4Name, '') = '', 'Tracking Key', tk.tk4Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- tk5Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk5Name, '') = '', 'Tracking Key', tk.tk5Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk5value, 0) = 0
                            AND tk.tk5value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk5Name, '') = '', 'Tracking Key', tk.tk5Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- tk6Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk6Name, '') = '', 'Tracking Key', tk.tk6Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk6value, 0) = 0
                            AND tk.tk6value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk6Name, '') = '', 'Tracking Key', tk.tk6Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- tk7Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk7Name, '') = '', 'Tracking Key', tk.tk7Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk7value, 0) = 0
                            AND tk.tk7value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk7Name, '') = '', 'Tracking Key', tk.tk7Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- tk8Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk8Name, '') = '', 'Tracking Key', tk.tk8Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk8value, 0) = 0
                            AND tk.tk8value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk8Name, '') = '', 'Tracking Key', tk.tk8Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- tk9Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk9Name, '') = '', 'Tracking Key', tk.tk9Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk9value, 0) = 0
                            AND tk.tk9value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk9Name, '') = '', 'Tracking Key', tk.tk9Name) + ' is required',
                                             ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- tk10Name validation
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk10Name, '') = '', 'Tracking Key', tk.tk10Name),
                                                        ' is required'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk10value, 0) = 0
                            AND tk.tk10value = 1
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk10Name, '') = '', 'Tracking Key', tk.tk10Name)
                                             + ' is required', ISNULL(timecardDayMsgs, '')
                                         ) = 0;



                    ------------------------------------------ Tracking key not allowed-----------  

                    -- For tk1Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk1Name, '') = '', 'Tracking Key', tk.tk1Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk1value, '') != ''
                            AND tk.tk1allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk1Name, '') = '', 'Tracking Key', tk.tk1Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk2Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk2Name, '') = '', 'Tracking Key', tk.tk2Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk2value, '') != ''
                            AND tk.tk2allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk2Name, '') = '', 'Tracking Key', tk.tk2Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk3Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk3Name, '') = '', 'Tracking Key', tk.tk3Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk3value, '') != ''
                            AND tk.tk3allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk3Name, '') = '', 'Tracking Key', tk.tk3Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk4Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk4Name, '') = '', 'Tracking Key', tk.tk4Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk4value, '') != ''
                            AND tk.tk4allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk4Name, '') = '', 'Tracking Key', tk.tk4Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk5Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk5Name, '') = '', 'Tracking Key', tk.tk5Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk5value, '') != ''
                            AND tk.tk5allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk5Name, '') = '', 'Tracking Key', tk.tk5Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk6Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk6Name, '') = '', 'Tracking Key', tk.tk6Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk6value, '') != ''
                            AND tk.tk6allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk6Name, '') = '', 'Tracking Key', tk.tk6Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk7Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk7Name, '') = '', 'Tracking Key', tk.tk7Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk7value, '') != ''
                            AND tk.tk7allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk7Name, '') = '', 'Tracking Key', tk.tk7Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk8Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk8Name, '') = '', 'Tracking Key', tk.tk8Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk8value, '') != ''
                            AND tk.tk8allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk8Name, '') = '', 'Tracking Key', tk.tk8Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk9Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk9Name, '') = '', 'Tracking Key', tk.tk9Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk9value, '') != ''
                            AND tk.tk9allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk9Name, '') = '', 'Tracking Key', tk.tk9Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;

                    -- For tk10Name
                    UPDATE
                            tc
                    SET
                            isValidationFailed = 1,
                            tc.daysourceTable = 'Timecard Day',
                            timecardDayMsgs = CONCAT(
                                                        IIF(ISNULL(timecardDayMsgs, '') = '',
                                                        '',
                                                        CONCAT(timecardDayMsgs, ' | ')),
                                                        IIF(ISNULL(tk.tk10Name, '') = '', 'Tracking Key', tk.tk10Name),
                                                        ' is not allowed'
                                                    )
                    FROM
                            #timecardday   tc
                        INNER JOIN
                            #tracking_keys tk
                                ON tc.projectId = tk.projectId
                    WHERE
                            ISNULL(tc.tk10value, '') != ''
                            AND tk.tk10allow = 0
                            AND CHARINDEX(
                                             IIF(ISNULL(tk.tk10Name, '') = '', 'Tracking Key', tk.tk10Name)
                                             + ' is not allowed', ISNULL(timecardDayMsgs, '')
                                         ) = 0;





                END;

            --------------------------------------------updating timecard expenses-----------------------------------------------------------------------------------  

            UPDATE
                    tc
            SET
                    isValidationFailed = 1,
                    tc.expenseMsgs = CONCAT(tc.expenseMsgs, ' | ', 'Invalid Rental Days')
            FROM
                    #timecard_expenses            tc
                JOIN
                    CapsPay.As_Expense_Definition ed
                        ON tc.timecardExpenseDefId = ed.Expense_Definition_Id
                           AND ed.Is_Deleted = 0
            WHERE
                    tc.timecardExpenseDefId = 7
                    AND ISNULL(tc.rentalDays, '') = '';

            UPDATE
                tc
            SET
                isValidationFailed = 1,
                tc.expenseMsgs = CONCAT(expenseMsgs, ' | ', 'Invalid Tk1value')
            FROM
                #timecard_expenses tc
            WHERE
                ISNULL(tk1value, '') != ''
                AND LEN(tk1value) > 20;

            --  (tk1value is not allowed)
            UPDATE
                    texp
            SET
                    texp.isValidationFailed = 1,
                    texp.expenseMsgs = CONCAT(
                                                 IIF(ISNULL(expenseMsgs, '') = '', '', CONCAT(expenseMsgs, ' | ')),
                                                 'tk1value is not allowed'
                                             )
            FROM
                    #timecardday       tc
                INNER JOIN
                    #tracking_keys     tk
                        ON tc.projectId = tk.projectId
                INNER JOIN
                    #timecard_expenses texp
                        ON texp.eorEmployeeId = tc.eorEmployeeId
            WHERE
                    ISNULL(texp.tk1value, '') != ''
                    AND tk.tk1allow = 0;

            --  (tk1Name is required)
            UPDATE
                    texp
            SET
                    texp.isValidationFailed = 1,
                    texp.expenseMsgs = CONCAT(
                                                 IIF(ISNULL(expenseMsgs, '') = '', '', CONCAT(expenseMsgs, ' | ')),
                                                 IIF(ISNULL(tk.tk1Name, '') = '', 'Tracking Key', tk.tk1Name),
                                                 ' is required'
                                             )
            FROM
                    #timecardday       tc
                INNER JOIN
                    #tracking_keys     tk
                        ON tc.projectId = tk.projectId
                INNER JOIN
                    #timecard_expenses texp
                        ON texp.eorEmployeeId = tc.eorEmployeeId
            WHERE
                    ISNULL(texp.tk1value, '') = ''
                    AND tk.tk1value = 1;


            UPDATE
                tcd
            SET
                tcd.isValidationFailed = 1,
                tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense defination')
            FROM
                #timecard_expenses tcd
            WHERE
                ISNULL(tcd.timecardExpenseDefId, 0) = 0;

            UPDATE
                tcd
            SET
                tcd.isValidationFailed = 1,
                tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense Tracking key details')
            FROM
                #timecard_expenses tcd
            WHERE
                ISNULL(tcd.timecardExpenseTrackingId, '') = '';

            UPDATE
                tcd
            SET
                tcd.isValidationFailed = 1,
                tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense date')
            FROM
                #timecard_expenses tcd
            WHERE
                ISNULL(tcd.expenseDate, '') = '';

            UPDATE
                tcd
            SET
                tcd.isValidationFailed = 1,
                tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid expenseDate')
            FROM
                #timecard_expenses tcd
            WHERE
                expenseMsgs NOT LIKE '%Invalid Expense date%'
                AND ISNULL(tcd.expenseDate, '') != ''
                AND TRY_CONVERT(DATE, expenseDate) IS NULL;

            UPDATE
                tcd
            SET
                tcd.isValidationFailed = 1,
                tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense rate')
            FROM
                #timecard_expenses tcd
            WHERE
                (
                    LEN(tcd.expenseRate) > 14
                    OR tcd.expenseRate > 999999999
                    OR ISNULL(tcd.expenseRate, 0) = 0
                );

            UPDATE
                tcd
            SET
                tcd.isValidationFailed = 1,
                tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense Quantity')
            FROM
                #timecard_expenses tcd
            WHERE
                (
                    LEN(tcd.expenseQuantity) > 13
                    OR tcd.expenseQuantity > 9999999
                    OR ISNULL(tcd.expenseQuantity, 0) = 0
                );

            IF EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_expenses AS te
                    WHERE
                        ISNULL(te.expenseProjectLocationId, 0) != 0
                )
                BEGIN
                    UPDATE
                        te
                    SET
                        te.isValidationFailed = 1,
                        te.expenseMsgs = CONCAT(te.expenseMsgs, ' | ', 'Invalid project Location details')
                    FROM
                        #timecard_expenses AS te
                    WHERE
                        NOT EXISTS
                        (
                            SELECT
                                    1
                            FROM
                                    #timecardheader             AS th
                                INNER JOIN
                                    CapsPay.Cl_Project_Location AS proj_loc
                                        ON th.projectId = proj_loc.Project_Id
                            WHERE
                                    proj_loc.Is_Deleted = 0
                                    AND te.expenseProjectLocationId = proj_loc.Project_Location_Id
                        );
                END;


            -------------------------------------Final Result---------------------------------------------------------------------------------------------------  

            DROP TABLE IF EXISTS #result;
            SELECT
                *
            INTO
                #result
            FROM
                (
                    SELECT DISTINCT
                           'Validation Passed' AS message,
                           tcd.timecardHeaderId,
                           tcd.isValidationFailed
                    FROM
                           #timecard_expenses AS tcd
                    UNION
                    SELECT DISTINCT
                           'Validation Passed' AS message,
                           tc.timecardHeaderId,
                           tc.isValidationFailed
                    FROM
                           #timecardday AS tc
                    UNION
                    SELECT DISTINCT
                           'Validation Passed' AS message,
                           tc.timecardHeaderId,
                           tc.isValidationFailed
                    FROM
                           #timecardheader AS tc
                ) AS result;

            IF EXISTS
                (
                    SELECT
                        1
                    FROM
                        #result
                    WHERE
                        isValidationFailed = 1
                )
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
                                      expenseMsgs               AS defaultMsgs,
                                      'Timecard Expense'        AS sourceTable,
                                      eorEmployeeId,
                                      timecardExpenseTrackingId AS trackingKeyId,
                                      expenseDate               AS gridDate,
                                      timecardHeaderId,
                                      expenseRate,
                                      expenseQuantity
                               FROM
                                      #timecard_expenses
                               UNION ALL
                               SELECT DISTINCT
                                      id,
                                      isValidationFailed,
                                      timecardMsgs       AS defaultMsgs,
                                      'Timecard Header'  AS sourceTable,
                                      eorEmployeeId,
                                      timecardTrackingId AS trackingKeyId,
                                      startOfWeek        AS gridDate,
                                      timecardHeaderId,
                                      NULL,
                                      NULL
                               FROM
                                      #timecardheader
                               UNION ALL
                               SELECT DISTINCT
                                      id,
                                      isValidationFailed,
                                      timecardDayMsgs         AS defaultMsgs,
                                      'Timecard Day'          AS sourceTable,
                                      eorEmployeeId,
                                      timecardDayTrackingId   AS trackingKeyId,
                                      timecardDetailsGridDate AS gridDate,
                                      timecardHeaderId,
                                      NULL,
                                      NULL
                               FROM
                                      #timecardday
                           ) AS a
                    WHERE
                           a.isValidationFailed = 1
                    ORDER BY
                           a.sourceTable,
                           a.gridDate;
                END;
            ELSE
                SELECT DISTINCT
                       message,
                       timecardHeaderId,
                       isValidationFailed
                FROM
                       #result;
        END TRY
        BEGIN CATCH
            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_NUMBER(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        END CATCH;
    END;
